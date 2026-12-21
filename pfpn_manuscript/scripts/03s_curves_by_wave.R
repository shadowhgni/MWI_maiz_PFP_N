# ==============================================================================
# 03s_curves_by_wave.R - maize yield response to N per survey wave, for Malawi and each region, from every
#                        counterfactual yield model M1-M6 (NF round 4 task 3; owner R4-3 and R4-12, 2026-12-21)
# ------------------------------------------------------------------------------
# What it does
#   The owner asked for yield response curves "1 for the main model, but then 1 per model (including alternatives)",
#   per IHS wave, for Malawi and each region. The models are those of the Fig 8 spatial-model counterfactual, fitted
#   as 03f / 03r fit them (config response: fit_sample = fertilised: fertilised plots with N in filters:
#   n_window_kg_ha, 10-300 kg N/ha, only; owner R4-2):
#     M1  lm: yield ~ N + N2 + R + R2 + CV + NR + NCV + seed_OPV + seed_hybrid + OM_used + log_area + t + region  (baseline)
#     M2  sdmTMB: same fixed part + spatial random field (district locations)
#     M3  M2 + spatially varying N slope;  M4  M3 on EA locations
#     M5  ranger random forest of yield on N, R, CV, seed, OM, log area, t, EA coordinates  (benchmark: no N slope)
#     M6  mgcv GAM: yield ~ s(N, k = 5) + s(R, k = 5) + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + s(Xe, Ye, k = 100)  (main pick)
#     N = plot N rate (kg/ha), N2 = N^2/100, R = Jan-Mar CHIRPS rain (100 mm; 0.1 deg cell, raster), CV = dekadal CV of
#     Jan-Mar rain (cell, raster), NR = N R/100, NCV = N CV/100, seed type, manure and log plot area (plot values),
#     t = (year - 2017)/10, region (plot), X/Y district and Xe/Ye EA locations (km, UTM 36S).
#   1. Fits: the pick of 03f (interim/rc_model_choice.rds, M6) is reused as it is; every other model is read from
#      interim/fits/<id>.rds when that file holds a fit of the same training set (rc_fit_cached(): signature of the
#      training rows, formula, GAM basis sizes, mesh cutoff, forest settings, seed), else fitted here and saved there
#      (03r saves its sensitivity fits there too). Fit time per model in the log and in RC7c.
#   2. Partial dependence (pd_curve()): for each N on the grid 0, 5, ... up to the upper end of filters:
#      n_window_kg_ha (300; n_grid_seq(), owner R4-12), EVERY plot of the 03f sample (fertilised and unfertilised,
#      all five waves) gets that N; the model predicts each plot with every other covariate as observed; the
#      predictions are averaged over the plots of each wave x area (area = Malawi = all plots of the wave, and the
#      regions North, Central, South of the plot table). In R, for one model and one N:
#        mean(rc_predict(id, m, rc_set_n(d[rows of the wave x area, ], N)))
#      Below the lower end of the window (10 kg N/ha) the fitted models never saw a plot: the curve there is an
#      EXTRAPOLATION (column extrapolated); the random forest M5 cannot extrapolate and is flat below its lowest fitted N.
#   3. 95% band of the main model (M6) from parameter draws (config model_ae: nsim): coefficients ~ MVN(coef, Vc)
#      (gam_coef_draws(), the draws of gam_draws()), one set of draws for the whole grid; the group mean of each draw is
#      the group mean of the prediction-matrix rows times the draw (pd_gam_band()). As in 03r, the draws treat plots as
#      independent (no clustering by EA). The other models get no band (mean only).
#   4. Rug data: fertilised plots of the fit sample per wave x area and 5 kg N/ha bin (counts only).
# Reads   <interim>/rc_model_choice.rds (03f: pick, data = 03f sample with column fit), <interim>/fits/<id>.rds (03r or
#         an earlier 03s, optional), <tables>/RC1_model_choice.csv (03f; check of the pick); config response:, filters:,
#         model_ae: nsim, seed
# Writes  <tables>/RC7_curves_by_wave.csv   model, model_label, role (main / sensitivity / baseline / benchmark), wave,
#                                           area, N, mean, low, high (M6 only), plots, extrapolated (N < lower end of the window)
#         <tables>/RC7b_curves_by_wave_rug.csv  wave, area, N_bin_start, bin_width, plots (fertilised plots of the fit sample)
#         <tables>/RC7c_curves_by_wave_fit.csv  model, fit source (03f pick / cache / fitted here), fit minutes, n_fit, settings
#         <interim>/fits/M1.rds ... M6.rds (fits; never committed)
#         logs/run_log.txt, logs/errors.csv
# Run     open R in the project root (PFP_N_MWI/), not as Administrator, then
#           source("pfpn_manuscript/scripts/03s_curves_by_wave.R")      (after 03f and 03r; see run_all.R for the time)
#         or Sys.setenv(PFPN_ONLY = "03s"); source("pfpn_manuscript/scripts/run_all.R")
#         e.g. "C:/Program Files/R/R-4.6.1/bin/Rscript.exe" -e "source('pfpn_manuscript/scripts/03s_curves_by_wave.R')"
# Needs   install.packages(c("dplyr", "readr", "tibble", "here", "yaml", "mgcv", "sdmTMB", "fmesher", "ranger", "rlang"))
#         base packages: stats, utils, tools (tools::toTitleCase)
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "tibble", "here", "yaml", "mgcv", "sdmTMB", "fmesher", "ranger", "rlang")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), rc_*(), pd_*(), gam_coef_draws(), n_grid_seq()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
variant <- attr(cfg, "variant")
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03s_curves_by_wave", if (nzchar(variant)) paste0(" ", variant), "] ", ...)
  message(msg); cat(msg, "\n", file = p(cfg$paths$logs, "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p(cfg$paths$logs, "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit,
                    file = paste0("03s_curves_by_wave.R", if (nzchar(variant)) paste0(" [", variant, "]")), error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
t0 <- Sys.time()
el <- function() round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
rp <- cfg$response
REGIONS <- c("North", "Central", "South")
MODELS <- paste0("M", 1:6)

# ---- 1. the 03f sample and pick, checked against the config ------------------------------------------------------------
o <- readRDS(p(cfg$paths$interim, "rc_model_choice.rds"))
rc1 <- readr::read_csv(p(cfg$paths$tables, "RC1_model_choice.csv"), show_col_types = FALSE)
if (sum(rc1$chosen) != 1 || rc1$model[rc1$chosen] != o$id) stop("rc_model_choice.rds holds ", o$id, " but RC1 chose another model: rerun 03f", call. = FALSE)
fs <- as.character(rp$fit_sample); nwin <- as.numeric(unlist(cfg$filters$n_window_kg_ha))
if (!identical(as.character(o$fit_sample), fs) || (fs == "fertilised" && !identical(as.numeric(o$n_window), nwin)))
  stop("rc_model_choice.rds was fitted with fit_sample = ", o$fit_sample, " but config response: fit_sample = ", fs, ": rerun 03f", call. = FALSE)
d <- o$data                                                                 # 03f sample, every plot (0N included), column fit
reg <- tools::toTitleCase(tolower(as.character(d$region)))                 # NORTH -> North (as Table 1, 03m); the model data keep their coding
if (!all(reg %in% REGIONS)) stop("03f sample: region values other than North, Central, South: ", paste(setdiff(unique(reg), REGIONS), collapse = ", "), call. = FALSE)
train <- rc_train_set(d, fs, nwin)                                          # training rows exactly as 03f / 03r fit them; stops if a 0N plot would reach a fit
if (nrow(train) != o$n_fit) stop("training set has ", nrow(train), " plots, rc_model_choice.rds says ", o$n_fit, ": rerun 03f", call. = FALSE)
grid <- n_grid_seq(cfg)
groups <- pd_groups(d$wave, reg, REGIONS)
nd <- as.data.frame(d[, unique(c(RC_DATA_COLS, "wave"))])                  # prediction table: all plots
say("03f sample ", nrow(d), " plots (", sum(d$N > 0), " fertilised; ", nrow(train), " in the fit sample, fit_sample = ", fs,
    "); grid ", min(grid), "-", max(grid), " kg N/ha step ", rp$n_grid$step, " (", length(grid), " values); ", length(groups), " wave x area groups")

# ---- 2. fits: the 03f pick as it is, the others from interim/fits/ or fitted here --------------------------------------
fit_dir <- p(cfg$paths$interim, "fits")
fits <- list(); fit_info <- list()
for (id in MODELS) {
  r <- tryCatch(rc_fit_cached(id, train, o$formula, cfg, fit_dir, model_in = if (id == o$id) o$model else NULL),
                error = function(e) { log_err("fit", id, conditionMessage(e)); NULL })
  if (is.null(r)) { say("WARNING: fit of ", id, " failed (logs/errors.csv): no curves for it"); next }
  fits[[id]] <- r$model
  src <- if (id == o$id) "03f pick (rc_model_choice.rds)" else if (r$reused) "interim/fits cache (same training set)" else "fitted here"
  fit_info[[id]] <- tibble::tibble(model = id, model_label = RC_LABELS[[id]], fit_source = src, fit_minutes = round(r$minutes, 2),
                                   n_fit = nrow(train), file = sub(paste0("^", p(), "/"), "", r$file))
  say(id, ": ", src, if (!r$reused && id != o$id) paste0(" in ", round(r$minutes, 1), " min"), "; elapsed ", el(), " min")
}
if (!o$id %in% names(fits)) stop("the main model ", o$id, " has no fit", call. = FALSE)
miss_m <- setdiff(MODELS, names(fits))
if (length(miss_m)) say("WARNING: no curves for ", paste(miss_m, collapse = ", "), " (fit failed; logs/errors.csv)")

# ---- 3. partial-dependence curves of every model; 4. the 95% band of M6 from parameter draws ---------------------------
# M6 (GAM): curve and band from the same prediction matrix per N (pd_gam_band(): point = fitted coefficients, band =
# config model_ae: nsim coefficient draws ~ MVN(coef, Vc), gam_coef_draws(), one set of draws for the whole grid; the
# draws treat plots as independent, as in 03r). Every other model: pd_curve(), mean only.
nsim <- cfg$model_ae$nsim
if (is.null(nsim)) stop("config model_ae: nsim is missing", call. = FALSE)
role_of <- function(id) if (id == o$id) "main" else if (id == "M1") "baseline" else if (id %in% RC_NO_SLOPE) "benchmark" else "sensitivity"
curves <- list(); pd_time <- list(); band <- NULL
for (id in names(fits)) {
  tm <- Sys.time()
  cu <- tryCatch({
    if (id == "M6") {
      set.seed(cfg$seed)
      bd <- pd_gam_band(fits[[id]], nd, grid, groups, gam_coef_draws(fits[[id]], nsim))
      band <- tibble::as_tibble(bd) |> dplyr::mutate(model = id)
      bd[, c("group", "N", "mean", "plots")]
    } else pd_curve(id, fits[[id]], nd, grid, groups)
  }, error = function(e) { log_err("curve", id, conditionMessage(e)); NULL })
  if (is.null(cu)) { say("WARNING: curves of ", id, " failed (logs/errors.csv)"); next }
  pd_time[[id]] <- as.numeric(difftime(Sys.time(), tm, units = "mins"))
  curves[[id]] <- tibble::as_tibble(cu) |> dplyr::mutate(model = id)
  say(id, " curves: ", nrow(cu), " points", if (id == "M6") paste0(" with the band of ", nsim, " coefficient draws"), " (", round(pd_time[[id]], 1), " min; elapsed ", el(), " min)")
}
if (!o$id %in% names(curves)) stop("curves of the main model ", o$id, " failed: see logs/errors.csv", call. = FALSE)
if (o$id != "M6") {
  msg <- paste0("main model ", o$id, " is not the GAM M6: the band drawn is that of M6, not of the main model (owner R4-3 asked for the M6 band from gam_draws)")
  log_err("band", o$id, msg); say("WARNING: ", msg)
}

# ---- 5. RC7 table ---------------------------------------------------------------------------------------------------------
gsplit <- do.call(rbind, strsplit(names(groups), "|", fixed = TRUE))
gmap <- tibble::tibble(group = names(groups), wave = as.integer(gsplit[, 1]), area = gsplit[, 2])
rc7 <- dplyr::bind_rows(curves) |>
  dplyr::left_join(gmap, by = "group", relationship = "many-to-one") |>
  dplyr::left_join(if (is.null(band)) tibble::tibble(model = character(), group = character(), N = numeric(), low = numeric(), high = numeric())
                   else dplyr::select(band, model, group, N, low, high), by = c("model", "group", "N"), relationship = "one-to-one") |>
  dplyr::mutate(model_label = unname(RC_LABELS[model]), role = vapply(model, role_of, ""), extrapolated = N < nwin[1],
                area = factor(area, c("Malawi", REGIONS))) |>
  dplyr::arrange(match(model, MODELS), wave, area, N) |>
  dplyr::mutate(area = as.character(area)) |>
  dplyr::select(model, model_label, role, wave, area, N, mean, low, high, plots, extrapolated)
stopifnot(!anyNA(rc7$wave), !anyNA(rc7$area), !anyNA(rc7$mean),
          nrow(rc7) == length(curves) * length(groups) * length(grid),
          max(rc7$N) == nwin[2], !anyNA(rc7$low[rc7$model == "M6"]) || is.null(band))
if (!is.null(band)) {
  out <- rc7 |> dplyr::filter(model == "M6", mean < low | mean > high)
  if (nrow(out)) { msg <- paste(nrow(out), "M6 curve points outside their draw band"); log_err("band", "M6", msg); say("WARNING: ", msg) }
}
# M5 (forest) below the lowest fitted N: flat by construction (it cannot extrapolate); checked, not assumed
if ("M5" %in% rc7$model) {
  lo_n <- min(train$N)
  m5 <- rc7 |> dplyr::filter(model == "M5", N <= lo_n) |> dplyr::summarise(span = diff(range(mean)), .by = c(wave, area))
  say("M5 below the lowest fitted N (", round(lo_n, 1), " kg/ha): largest change of the curve ", signif(max(m5$span), 3), " kg/ha (flat = 0)")
}
tab(rc7, "RC7_curves_by_wave")
rx <- tibble::tibble(wave = d$wave, region = reg, N = d$N)[d$fit, ] |>
  dplyr::mutate(N_bin_start = floor(N / rp$n_grid$step) * rp$n_grid$step)
rug <- dplyr::bind_rows(dplyr::count(rx, wave, N_bin_start, name = "plots") |> dplyr::mutate(area = "Malawi"),
                        dplyr::count(rx, wave, area = region, N_bin_start, name = "plots")) |>
  dplyr::mutate(bin_width = rp$n_grid$step) |> dplyr::select(wave, area, N_bin_start, bin_width, plots) |> dplyr::arrange(wave, area, N_bin_start)
tab(rug, "RC7b_curves_by_wave_rug")
fit_tab <- dplyr::bind_rows(fit_info) |>
  # a model whose fit worked but whose curves failed (logged above) keeps its row, with curve_minutes NA and curves "failed"
  dplyr::mutate(curve_minutes = round(value_or_na(pd_time, model), 2), curves = dplyr::if_else(model %in% names(curves), "ok", "failed"),
                role = vapply(model, role_of, ""),
                fit_sample = fs, n_window = paste(nwin, collapse = "-"), grid = paste0(min(grid), "-", max(grid), " by ", rp$n_grid$step),
                band = dplyr::if_else(model == "M6" & !is.null(band), paste0(nsim, " coefficient draws (gam_coef_draws, pd_gam_band), 2.5/97.5 percentiles of the group mean"), "none"),
                prediction_plots = nrow(d))
tab(fit_tab, "RC7c_curves_by_wave_fit")
m6m <- rc7 |> dplyr::filter(model == o$id, area == "Malawi", N %in% c(0, 100, max(grid)))
say("main model ", o$id, ", Malawi: ", paste(sprintf("%d N=%g %.0f", m6m$wave, m6m$N, m6m$mean), collapse = "; "), " kg/ha")
say("done in ", el(), " min: RC7 ", nrow(rc7), " rows (", length(curves), " models x ", length(groups), " groups x ", length(grid), " N)")

# ------------------------------- END OF SCRIPT --------------------------------
