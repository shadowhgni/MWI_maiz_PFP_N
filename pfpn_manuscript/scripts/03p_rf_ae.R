# ==============================================================================
# 03p_rf_ae.R - agronomic efficiency of N (AE-N) per survey wave from a spatial
#               random forest of maize yield (NF round 2, task 5, decision R3;
#               owner 2026-12-20). Fifth method of Fig 8.
# ------------------------------------------------------------------------------
# Why: the four survey methods of Fig 8 (regression, propensity-score matching,
#   entropy balancing, production function) all assume a straight-line (or
#   fixed-form) yield response to N. A random forest ("many decision trees
#   averaged": it finds bends and interactions by itself) gives AE-N without
#   choosing a functional form.
# Model (one forest per scale)
#   yield = f(N, R, CV, seed, OM_used, log_area, year, X, Y) + error
#   R: ranger::ranger(x = dat[, feat], y = dat$yield, num.trees = rf$trees, min.node.size = rf$min_node)
#     N        N rate (kg N/ha), 0 for unfertilised plots; plot value
#     R        total Jan-Mar CHIRPS rainfall (mm) of the season, at the plot's 0.1 deg cell (01g, as 03f); raster
#     CV       coefficient of variation of the nine Jan-Mar dekads (rainfall unevenness), same cell (01g); raster
#     seed     local < OPV < hybrid (integer code), plot value (01c; as H5)
#     OM_used  organic manure used (1/0), plot value
#     log_area log plot area (ha), plot value
#     year     survey year as a number (2010 ... 2024)
#     X, Y     field location (km, UTM 36S): config climate: model: field_location (district = mean of the
#              district's surveyed EA coordinates, every round, as 03c and 03o)
#   Sample: cross-section sole-maize plots with yield > 0 and area known (as ae_sample of H5), but every N rate
#   from 0 to rf_ae$n_max (300) kg N/ha, not only the L4 window (10-300): rf_ae_sample() in lib_nf_revision.R.
#   Unfertilised plots (N = 0) stay in the training sample: they show the forest the yield without N.
#   No survey weights (as the other four Fig 8 methods). Plots with a missing covariate leave (never filled
#   in), counted per wave in logs/errors.csv.
#   Scale (config rf_ae: scale): level = yield in kg/ha (main, Fig 8); log = log yield, back-transformed with
#   Duan's smearing factor (mean of exp(out-of-bag residual)). Both are fitted; the other one is the check
#   (personal report).
# AE-N
#   For every fertilised plot (N > 0): AE = (predicted yield at its own N - predicted yield at N = 0) / N,
#   all other covariates as observed (kg grain per kg N). AE is undefined at N = 0: unfertilised plots get no
#   AE. Estimate per wave = mean over that wave's fertilised plots; "pooled" = all waves.
#   Note: a forest predicts in steps, so a plot with a very small N (e.g. 2 kg/ha) can get a large AE from
#   one split; diagnostics in RF1c (median AE, mean AE over plots in the L4 window, ratio of mean gains).
# 95% CI: spatial-block bootstrap. The rf$blocks k-means blocks of the field locations are drawn with
#   replacement (whole blocks, all their plots), both forests refitted (rf$trees_boot trees; prediction only,
#   no SHAP), AE recomputed; 2.5 and 97.5 percentiles of rf$boot refits. Refits run on rf$workers R processes
#   (seed cfg$seed + refit number in each, so the result does not depend on the number of workers).
#   Test runs: Sys.setenv(PFPN_RF_BOOT = "14") runs only 14 refits and writes the tables to
#   <logs>/03p_test/ (with the variant name in a variant run) instead of tables/; Sys.unsetenv("PFPN_RF_BOOT").
# SHAP dependence of N (main scale): treeshap on rf$shap_n plots, the same number in each survey year;
#   SHAP(N) = how much the plot's N moves its predicted yield away from the average prediction. Used by task 6
#   (2050 forest curve). Saved without any plot ID or coordinate.
# Reads   <interim>/analysis_plots.rds (02), survey_covariates.rds (01c), rain_jfm_now_plots.rds (01g)
# Writes  <tables>/RF1_rf_ae.csv          wave (2010 ... 2024, pooled), estimate, ci_low, ci_high (kg/kg), n
#                                          (fertilised plots), scale (level / log), role (main / check), n_boot, blocks
#         <tables>/RF1c_rf_ae_fit.csv     sample per wave, dropped plots, fit (OOB and spatial-block CV), AE
#                                          diagnostics, settings, run time
#         <tables>/RF1d_rf_ae_boot_draws.csv  every bootstrap refit: AE per wave and scale
#         <tables>/RF2_shap_n.csv         wave, N (kg/ha), shap_N (kg/ha, main scale), scale: one row per SHAP plot
#         <interim>/rf_ae_model.rds       main forests (both scales), feature list, smearing factor, seed coding
#                                          (for task 6; plot-level, never committed)
#         logs/errors.csv (dropped plots, failed refits), logs/run_log.txt; test run: the four tables in <logs>/03p_test/
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03p_rf_ae.R")   (after 01c, 01g, 02; see run_all.R for the time)
#         or Sys.setenv(PFPN_ONLY = "03p"); source("pfpn_manuscript/scripts/run_all.R")
#         Worked example of a test run: Sys.setenv(PFPN_RF_BOOT = "14"); source("pfpn_manuscript/scripts/03p_rf_ae.R")
# Needs   install.packages(c("ranger", "treeshap", "dplyr", "readr", "here", "yaml", "tibble", "terra"))
#         base packages: stats, utils, parallel
# ==============================================================================

rm(list = ls())

pkgs <- c("ranger", "treeshap", "dplyr", "readr", "here", "yaml", "tibble", "terra", "parallel")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), rf_ae_sample(), rf_plot_ae(), wave_mean_ae(), smear_factor(), spatial_blocks(), block_boot_rows(), strat_year_sample()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
variant <- attr(cfg, "variant")
# test run (PFPN_RF_BOOT set): fewer refits, tables to <logs>/03p_test[/<variant>] so that the RF tables are not replaced
boot_env <- Sys.getenv("PFPN_RF_BOOT", "")
out_dir <- if (nzchar(boot_env)) p(cfg$paths$logs, "03p_test", variant) else p(cfg$paths$tables)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
tab <- function(x, f) readr::write_csv(x, file.path(out_dir, paste0(f, ".csv")))
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03p_rf_ae", if (nzchar(variant)) paste0(" ", variant), "] ", ...)
  message(msg); cat(msg, "\n", file = p(cfg$paths$logs, "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p(cfg$paths$logs, "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit,
                    file = paste0("03p_rf_ae.R", if (nzchar(variant)) paste0(" [", variant, "]")), error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
set.seed(cfg$seed)
t0 <- Sys.time()
el <- function() as.numeric(difftime(Sys.time(), t0, units = "mins"))
rf <- cfg$rf; ra <- cfg$rf_ae
need <- c("trees", "min_node", "blocks", "boot", "shap_n", "trees_boot", "workers")
if (!all(need %in% names(rf))) stop("config rf: missing ", paste(setdiff(need, names(rf)), collapse = ", "), call. = FALSE)
if (is.null(ra$n_max) || is.null(ra$scale)) stop("config rf_ae: needs n_max and scale", call. = FALSE)
if (!ra$scale %in% c("level", "log")) stop("config rf_ae: scale must be 'level' or 'log', not '", ra$scale, "'", call. = FALSE)
scales <- c(ra$scale, setdiff(c("level", "log"), ra$scale))   # main first, then the check
key <- c("source", "hhid", "plot_id")

# ---- data: training sample -------------------------------------------------------------------------------------------
a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
rn <- readRDS(p(cfg$paths$interim, "rain_jfm_now_plots.rds"))[, c(key, "clim_loc", "rain_JFM", "dekcv_JFM")]
cs <- a |> dplyr::filter(!panel)
s0 <- rf_ae_sample(cs, sv, ra$n_max)
dr0 <- attr(s0, "dropped")
for (i in seq_len(nrow(dr0))) log_err("rf_ae_sample", dr0$wave[i], paste(dr0$plots[i], "plots out of the forest sample:", dr0$reason[i]))
# field location (as 03c): district mean of the surveyed EA coordinates, or the EA where known (config climate: model: field_location)
ea <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon))
dist_xy <- ea |> dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
d <- s0 |>
  dplyr::left_join(rn, by = key, relationship = "one-to-one") |>
  dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(ea_lat = dplyr::if_else(clim_loc %in% "EA", lat, dlat), ea_lon = dplyr::if_else(clim_loc %in% "EA", lon, dlon))
stopifnot(nrow(d) == nrow(s0))
to_km <- function(lon, lat) {
  ok <- !is.na(lon) & !is.na(lat); out <- matrix(NA_real_, length(lon), 2)
  v <- terra::project(terra::vect(cbind(lon[ok], lat[ok]), crs = "EPSG:4326"), cfg$climate$model$crs)
  out[ok, ] <- as.matrix(terra::crds(v)) / 1000; out
}
fl <- cfg$climate$model$field_location
k <- if (fl == "district") to_km(d$dlon, d$dlat) else to_km(d$ea_lon, d$ea_lat)
d$X <- k[, 1]; d$Y <- k[, 2]
d$year <- as.numeric(d$wave)
d$seed <- as.integer(d$seed)            # local 1 < OPV 2 < hybrid 3 (treeshap needs numbers)
d$OM_used <- as.integer(d$OM_used)
feat <- c("N", "rain_JFM", "dekcv_JFM", "seed", "OM_used", "log_area", "year", "X", "Y")
stopifnot(all(feat %in% names(d)))
bad <- !stats::complete.cases(d[, c(feat, "yield")])
nb_cov <- table(d$wave[bad])                 # plots out per wave (empty table when none)
for (w_ in names(nb_cov)) log_err("rf_ae_covariates", w_, paste(nb_cov[[w_]], "plots without rainfall, rainfall CV or location: out of the forest sample (never filled in)"))
if (any(bad)) say("plots without a covariate (out): ", paste(names(nb_cov), as.integer(nb_cov), sep = ": ", collapse = ", "))
d <- d[!bad, ]
x <- as.data.frame(d[, feat]); yl <- d$yield
yrs <- sort(unique(d$year))
if (length(yrs) != 5) stop("forest sample has ", length(yrs), " survey years, expected 5: ", paste(yrs, collapse = ", "), call. = FALSE)
say(nrow(d), " plots (", sum(x$N > 0), " fertilised, ", sum(x$N == 0), " unfertilised; per year ",
    paste(yrs, table(d$year), sep = ": ", collapse = ", "), "); features: ", paste(feat, collapse = ", "))
set.seed(cfg$seed)
block <- spatial_blocks(x$X, x$Y, rf$blocks)
say(length(unique(paste(x$X, x$Y))), " distinct locations in ", rf$blocks, " k-means blocks (plots per block: ",
    paste(as.integer(table(block)), collapse = ", "), ")")

# ---- one fit: forest on one scale, per-plot AE, mean per wave --------------------------------------------------------
# rows = training rows (with repeats in a bootstrap draw); scale = "level" or "log"; returns the forest, smearing
# factor, per-plot AE (rows order) and the wave means (wave_mean_ae: 2010 ... 2024, pooled)
fit_ae <- function(rows, seed, scale, trees, threads = 1) {
  xr <- x[rows, , drop = FALSE]
  yr <- if (scale == "log") log(yl[rows]) else yl[rows]
  m <- ranger::ranger(x = xr, y = yr, num.trees = trees, min.node.size = rf$min_node, seed = seed, num.threads = threads)
  sm <- if (scale == "log") smear_factor(yr, m$predictions) else 1   # m$predictions = out-of-bag predictions
  pr <- function(z) { v <- stats::predict(m, z, num.threads = threads)$predictions; if (scale == "log") exp(v) * sm else v }
  ae <- rf_plot_ae(pr, xr)
  list(m = m, smear = sm, ae = ae, by_wave = wave_mean_ae(ae, xr$year))
}

# ---- main fits (both scales), out-of-bag and spatial-block CV fit ---------------------------------------------------------
main <- list(); fit_rows <- list()
r2 <- function(o, pr) 1 - sum((o - pr)^2) / sum((o - mean(o))^2)
for (sc in scales) {
  tm <- Sys.time()
  main[[sc]] <- fit_ae(seq_len(nrow(x)), cfg$seed, sc, rf$trees, threads = max(1, rf$workers))
  oob_kg <- if (sc == "log") exp(main[[sc]]$m$predictions) * main[[sc]]$smear else main[[sc]]$m$predictions
  cvp <- rep(NA_real_, nrow(x))
  for (kk in sort(unique(block))) {
    tr <- block != kk
    yt <- if (sc == "log") log(yl[tr]) else yl[tr]
    mk <- ranger::ranger(x = x[tr, ], y = yt, num.trees = rf$trees, min.node.size = rf$min_node, seed = cfg$seed, num.threads = max(1, rf$workers))
    pk <- stats::predict(mk, x[!tr, ], num.threads = max(1, rf$workers))$predictions
    cvp[!tr] <- if (sc == "log") exp(pk) * smear_factor(yt, mk$predictions) else pk
  }
  fit_rows[[sc]] <- tibble::tibble(scale = sc, measure = c("OOB R2 (yield, kg/ha)", "OOB RMSE (kg/ha)", "spatial-block CV R2 (yield, kg/ha)",
                                                          "spatial-block CV RMSE (kg/ha)", "smearing factor", "main fit and CV (min)"),
                                   value = c(r2(yl, oob_kg), sqrt(mean((yl - oob_kg)^2)), r2(yl, cvp), sqrt(mean((yl - cvp)^2)),
                                             main[[sc]]$smear, as.numeric(difftime(Sys.time(), tm, units = "mins"))))
  bw <- main[[sc]]$by_wave
  say(sc, " scale: OOB R2 ", round(r2(yl, oob_kg), 3), ", spatial-block CV R2 ", round(r2(yl, cvp), 3), "; AE-N ",
      paste(bw$wave, sprintf("%.1f", bw$estimate), sep = " ", collapse = ", "), " kg/kg (", round(el(), 1), " min)")
}

# ---- SHAP dependence of N (main scale) -------------------------------------------------------------------------------------
say("SHAP of N on ", rf$shap_n, " plots (same number per survey year), ", ra$scale, " scale ...")
set.seed(cfg$seed)
s_sh <- strat_year_sample(x$year, rf$shap_n)
uni <- treeshap::ranger.unify(main[[ra$scale]]$m, x)
sh <- treeshap::treeshap(uni, x[s_sh, , drop = FALSE], verbose = FALSE)$shaps
shap_n <- tibble::tibble(wave = as.integer(x$year[s_sh]), N = x$N[s_sh], shap_N = sh$N,
                         scale = ra$scale, unit = if (ra$scale == "log") "log yield" else "kg/ha") |>
  dplyr::arrange(wave, N)
say("SHAP done (", round(el(), 1), " min): mean SHAP(N) at N = 0 ", round(mean(shap_n$shap_N[shap_n$N == 0]), 1),
    ", at N > 0 ", round(mean(shap_n$shap_N[shap_n$N > 0]), 1))
saveRDS(list(forest = lapply(main, `[[`, "m"), smear = vapply(main, `[[`, numeric(1), "smear"), features = feat,
             main_scale = ra$scale, seed_codes = c(local = 1L, OPV = 2L, hybrid = 3L), field_location = fl,
             n_plots = nrow(x), made = format(Sys.time())),
        p(cfg$paths$interim, "rf_ae_model.rds"))

# ---- spatial-block bootstrap ----------------------------------------------------------------------------------------------
B <- rf$boot
if (nzchar(boot_env)) {
  B <- suppressWarnings(as.integer(boot_env))
  if (is.na(B) || B < 2) stop("PFPN_RF_BOOT = '", boot_env, "' is not a whole number >= 2", call. = FALSE)
  say("TEST RUN: PFPN_RF_BOOT = ", B, " refits instead of config rf: boot = ", rf$boot, "; tables go to ", out_dir)
}
nw <- max(1, min(rf$workers, B))
say("bootstrap: ", B, " refits on ", nw, " parallel workers (whole spatial blocks drawn with replacement; ",
    rf$trees_boot, " trees per forest, both scales, prediction only)")
draw_rows <- lapply(seq_len(B), function(b) { set.seed(cfg$seed + b); block_boot_rows(block) })
wenv <- new.env(parent = globalenv())   # the workers get only what a refit needs
for (v in c("x", "yl", "rf", "cfg", "draw_rows", "scales")) assign(v, get(v), envir = wenv)
for (f in c("fit_ae", "rf_plot_ae", "wave_mean_ae", "smear_factor")) { fn <- get(f); environment(fn) <- wenv; assign(f, fn, envir = wenv) }
boot_one <- function(b) {
  tryCatch({
    out <- lapply(scales, function(sc) { r <- fit_ae(draw_rows[[b]], cfg$seed + b, sc, rf$trees_boot, threads = 1)$by_wave; r$scale <- sc; r })
    list(b = b, ok = TRUE, tab = do.call(rbind, out), err = "")
  }, error = function(e) list(b = b, ok = FALSE, tab = NULL, err = conditionMessage(e)))
}
environment(boot_one) <- wenv
cl <- parallel::makePSOCKcluster(nw)
bt <- list(); tb0 <- Sys.time()
tryCatch({
  for (st in seq(1, B, by = nw)) {          # one batch = one refit per worker; a progress line after each batch
    ids <- st:min(B, st + nw - 1)
    bt <- c(bt, parallel::parLapply(cl, ids, boot_one))
    done <- length(bt); eb <- as.numeric(difftime(Sys.time(), tb0, units = "mins"))
    say("refit ", done, " of ", B, "; elapsed ", round(eb, 1), " min; estimated time left ", round(eb / done * (B - done), 1), " min")
  }
}, finally = parallel::stopCluster(cl))
t_boot <- as.numeric(difftime(Sys.time(), tb0, units = "mins"))
bad_b <- Filter(function(r) !r$ok, bt)
for (r in bad_b) log_err("rf_ae_bootstrap", paste("refit", r$b), r$err)
if (length(bad_b) > 0) say("WARNING: ", length(bad_b), " of ", B, " refits failed (logs/errors.csv); CIs use the others")
okb <- Filter(function(r) r$ok, bt)
if (length(okb) < 0.9 * B) stop(length(bad_b), " of ", B, " bootstrap refits failed: see logs/errors.csv", call. = FALSE)
draws <- dplyr::bind_rows(lapply(okb, function(r) dplyr::mutate(tibble::as_tibble(r$tab), refit = r$b))) |>
  dplyr::select(refit, scale, wave, estimate, n)
# every refit has every wave (a block draw that misses a whole wave would be a failure, not a silent gap)
nw_draw <- draws |> dplyr::count(refit, scale)
if (any(nw_draw$n != length(yrs) + 1)) stop("some bootstrap refits lack a wave: ", sum(nw_draw$n != length(yrs) + 1), " refit x scale", call. = FALSE)

# ---- tables -------------------------------------------------------------------------------------------------------------------
q <- function(v, pr) unname(stats::quantile(v, pr, na.rm = TRUE))
ci <- draws |> dplyr::summarise(ci_low = q(estimate, .025), ci_high = q(estimate, .975), n_boot = dplyr::n(), .by = c(scale, wave))
rf1 <- dplyr::bind_rows(lapply(scales, function(sc) dplyr::mutate(main[[sc]]$by_wave, scale = sc))) |>
  dplyr::left_join(ci, by = c("scale", "wave"), relationship = "one-to-one") |>
  dplyr::mutate(role = ifelse(scale == ra$scale, "main", "check"), blocks = rf$blocks) |>
  dplyr::select(wave, estimate, ci_low, ci_high, n, scale, role, n_boot, blocks)
stopifnot(nrow(rf1) == 2 * (length(yrs) + 1), !anyNA(rf1$ci_low))
tab(rf1, "RF1_rf_ae")
# diagnostics (main fits): median AE, mean AE over the plots in the L4 N window, ratio of mean gains (sum gain / sum N)
nwin <- unlist(cfg$filters$n_window_kg_ha)
diag_ <- dplyr::bind_rows(lapply(scales, function(sc) {
  ae <- main[[sc]]$ae; f <- !is.na(ae)
  dplyr::bind_rows(lapply(c(as.character(yrs), "pooled"), function(w_) {
    i <- f & (if (w_ == "pooled") TRUE else x$year == as.numeric(w_))
    iw <- i & x$N >= nwin[1] & x$N <= nwin[2]
    tibble::tibble(scale = sc, wave = w_, measure = c("median AE (kg/kg)", paste0("mean AE, N in [", nwin[1], ", ", nwin[2], "] (kg/kg)"),
                                                     paste0("plots with N in [", nwin[1], ", ", nwin[2], "]"), "ratio of mean gain to mean N (kg/kg)",
                                                     "plots with N below the window"),
                   value = c(stats::median(ae[i]), mean(ae[iw]), sum(iw), sum(ae[i] * x$N[i]) / sum(x$N[i]), sum(i & x$N < nwin[1])))
  }))
}))
samp <- dplyr::bind_rows(
  tibble::tibble(scale = "both", wave = as.character(yrs), measure = "training plots", value = as.numeric(table(x$year))),
  tibble::tibble(scale = "both", wave = as.character(yrs), measure = "fertilised plots (AE)", value = as.numeric(table(x$year[x$N > 0]))),
  tibble::tibble(scale = "both", wave = as.character(yrs), measure = "unfertilised plots", value = as.numeric(table(factor(x$year[x$N == 0], yrs)))),
  if (nrow(dr0) > 0) tibble::tibble(scale = "both", wave = as.character(dr0$wave), measure = paste("dropped:", dr0$reason), value = dr0$plots),
  if (length(nb_cov) > 0) tibble::tibble(scale = "both", wave = names(nb_cov), measure = "dropped: missing rainfall, CV or location", value = as.numeric(nb_cov)))
fit_tab <- dplyr::bind_rows(
  samp,
  dplyr::bind_rows(fit_rows) |> dplyr::mutate(wave = "all"),
  diag_,
  tibble::tibble(scale = "both", wave = "all",
                 measure = c("distinct locations", "trees", "min node size", "trees per bootstrap refit", "blocks", "SHAP plots",
                             "bootstrap refits requested", "bootstrap refits used", "parallel workers", "bootstrap (min)", "whole script (min)"),
                 value = c(length(unique(paste(x$X, x$Y))), rf$trees, rf$min_node, rf$trees_boot, rf$blocks, length(s_sh),
                           B, length(okb), nw, t_boot, el()))) |>
  dplyr::select(scale, wave, measure, value)
tab(fit_tab, "RF1c_rf_ae_fit")
tab(draws, "RF1d_rf_ae_boot_draws")
tab(shap_n, "RF2_shap_n")
print(as.data.frame(rf1))
m1 <- rf1[rf1$role == "main", ]
say("done in ", round(el(), 1), " min (bootstrap ", round(t_boot, 1), " min, ", round(t_boot / B * nw, 2), " min per refit per worker); AE-N (",
    ra$scale, "): ", paste(sprintf("%s %.1f (%.1f to %.1f)", m1$wave, m1$estimate, m1$ci_low, m1$ci_high), collapse = "; "))

# ------------------------------- END OF SCRIPT --------------------------------
