# ==============================================================================
# 03d_weather_retest.R - does weather explain the low 2016 and 2024 rounds?
#                        (owner comments 24, 55, 76 of 2026-12-13)
# ------------------------------------------------------------------------------
# Why: in the main models (03c) every round has its own fixed effect, which
#   absorbs any nationwide shock such as an El Nino drought. Weather can then
#   only act through differences between places within a round. Here every
#   weather index is re-tested (a) with round effects and (b) with a linear
#   time trend instead of round effects, so a national drought can show.
# What it does
#   Candidate indices: the 9 SPI/SPEI/anomaly indices and 3 rainfall totals of
#   01d, plus the dekadal and aridity indices of 01f (dekcv_*, drydek_*, ai_*).
#   W1 Left-out-round prediction (RMSE of log yield and log PFP-N; each round
#      left out in turn): y ~ index + index^2 | district.
#   W2 With round effects (fixest, district FE, IHS weights, SE by EA):
#        y ~ index + index^2 + controls | round + district
#      linear and squared terms, joint Wald p-value, effect of moving from the
#      10th to the 90th percentile of the index (in %).
#   W3 Without round effects (linear time):
#        y ~ t + index + index^2 + controls | district    (each index alone and
#      every pair of indices); the per-year trend with and without weather and
#      the mean residual of each round (the "dip" left after weather).
#   W4 Same as W2/W3 in sdmTMB with the spatial field of 03c, for the main index
#      and the two best indices of W1.
#   W5 Spatial random forest (ranger): log PFP-N and log yield from location
#      (X, Y), year, every weather index and the controls; spatial block
#      cross-validation (k-means blocks, config weather_retest: rf_blocks) and
#      leave-one-round-out; SHAP values (treeshap) on a subsample: importance
#      and the year effect net of weather.
#   controls = tier-1 controls without the climate terms: OM_used,
#   plant_period, seed (config covariates: tier1; GDD removed 2026-12-14).
# Reads   pfpn_manuscript/interim/analysis_plots.rds, survey_covariates.rds,
#         climate_covariates.rds (01d), weather_extra.rds (01f)
# Writes  pfpn_manuscript/tables/W1_loso_all_indices.csv, W2_index_round_fe.csv,
#         W3_index_linear_time.csv, W3_round_residuals.csv, W3_pairs.csv,
#         W4_sdmtmb_weather.csv, W5_rf_cv.csv, W5_rf_shap_importance.csv,
#         W5_rf_shap_year.csv; pfpn_manuscript/interim/w5_shap.rds (figure input,
#         no IDs or coordinates); logs/errors.csv, logs/run_log.txt
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03d_weather_retest.R")   (~15-40 min)
#         first run 00_get_chirps_dekadal.R and 01f_weather_extra.R
# Needs   install.packages(c("sdmTMB", "fmesher", "fixest", "ranger", "treeshap", "terra",
#           "dplyr", "tidyr", "yaml", "here", "readr", "tibble", "purrr"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("sdmTMB", "fmesher", "fixest", "ranger", "treeshap", "terra", "dplyr", "tidyr", "yaml", "here", "readr", "tibble", "purrr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

cfg <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
wr  <- cfg$weather_retest
p   <- function(...) here::here(...)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03d_weather] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "03d_weather_retest.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
set.seed(cfg$seed)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # seed_rate_clean()
t0 <- Sys.time()
key <- c("source", "hhid", "plot_id")
pct <- function(x) 100 * (exp(x) - 1)
el <- function() round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)

# ---- data (same assembly as 03c) ------------------------------------------------------------------
a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
cl <- readRDS(p(cfg$paths$interim, "climate_covariates.rds"))
wx <- readRDS(p(cfg$paths$interim, "weather_extra.rds"))
idx_old <- grep("^(spi|spei|anom|rain_mm)_", names(cl), value = TRUE)
idx_new <- grep("^(dekcv|drydek|ai)_", names(wx), value = TRUE)
idx_all <- c(idx_old, idx_new)
ea <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon))
dist_xy <- ea |> dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
d <- a |> dplyr::filter(!panel, L4) |>
  dplyr::left_join(sv |> dplyr::select(dplyr::all_of(key), plant_period, improved, seed, seed_kg), by = key, relationship = "one-to-one") |>
  dplyr::left_join(cl |> dplyr::select(dplyr::all_of(key), gdd, dplyr::all_of(idx_old)), by = key, relationship = "one-to-one") |>
  dplyr::left_join(wx |> dplyr::select(dplyr::all_of(key), dplyr::all_of(idx_new)), by = key, relationship = "one-to-one") |>
  dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(t = wave - 2010, t10 = t / 10, log_yield = log(yield), ea_w = paste(source, ea_id),
                OM_used = dplyr::coalesce(as.logical(OM_used), FALSE), gdd_100 = gdd / 100,
                plant_period = factor(plant_period), improved = as.logical(improved),
                seed = factor(seed, levels = c("local", "OPV", "hybrid")))
# seed rate (owner decision B, 2026-12-19; same rule as 03c): area_ha must be > 0 for every L4 plot; rates outside
# cfg covariates: seed_rate_flag_kg_ha become NA, so those plots leave this model too
a_ok <- !is.na(d$area_ha) & d$area_ha > 0
if (any(d$L4 %in% TRUE & !a_ok)) stop("area_ha is missing or not > 0 for ", sum(d$L4 %in% TRUE & !a_ok), " L4 plots: seed rate cannot be computed", call. = FALSE)
d$log_seed <- NA_real_
d$log_seed[a_ok] <- log(seed_rate_clean(d$seed_kg[a_ok], d$area_ha[a_ok], unlist(cfg$covariates$seed_rate_flag_kg_ha)))
km <- terra::project(terra::vect(cbind(d$dlon, d$dlat), crs = "EPSG:4326"), cfg$climate$model$crs)
d$X <- terra::crds(km)[, 1] / 1000; d$Y <- terra::crds(km)[, 2] / 1000
ctrl <- setdiff(unlist(cfg$covariates$tier1), c("clim", "clim2"))
need <- c(ctrl, idx_all, "X", "Y", "log_pfp", "log_yield")
dd <- d |> dplyr::filter(dplyr::if_all(dplyr::all_of(need), ~ !is.na(.x))) |> dplyr::mutate(w = w_cs / mean(w_cs))
lost <- d |> dplyr::anti_join(dd, by = key) |> dplyr::count(wave)
for (i in seq_len(nrow(lost))) log_err("complete_case", lost$wave[i], paste(lost$n[i], "L4 cross-section plots lack a control or a weather index: out of 03d"))
say("sample: ", nrow(dd), " of ", nrow(d), " L4 cross-section plots; ", length(idx_all), " indices")
# standardise indices (sd units) so coefficients are comparable; keep raw for percentiles
for (v in idx_all) {
  dd[[paste0("z_", v)]] <- (dd[[v]] - mean(dd[[v]])) / stats::sd(dd[[v]])
  dd[[paste0("q_", v)]] <- dd[[paste0("z_", v)]]^2          # squared term as a column (fixest renames I(x^2))
}
rhs_c <- paste(ctrl, collapse = " + ")
outs <- c(log_pfp = "PFP-N", log_yield = "Yield")
round_means <- dd |> dplyr::summarise(dplyr::across(dplyr::all_of(idx_all), mean), plots = dplyr::n(), .by = wave) |> dplyr::arrange(wave)
tab(round_means, "W0_index_round_means")

# ---- W1 left-out-round prediction ----------------------------------------------------------------------
w1 <- purrr::map(names(outs), function(y) purrr::map(c("none", idx_all), function(v) {
  f <- if (v == "none") stats::as.formula(paste(y, "~ 1 | adm2")) else stats::as.formula(paste0(y, " ~ z_", v, " + q_", v, " | adm2"))
  e <- purrr::map(sort(unique(dd$wave)), function(w) {
    tr <- dd[dd$wave != w, ]; te <- dd[dd$wave == w & dd$adm2 %in% tr$adm2, ]
    m <- fixest::feols(f, tr, notes = FALSE, warn = FALSE)
    pr <- stats::predict(m, newdata = te)
    tibble::tibble(wave = w, se = (te[[y]] - pr)^2, n = nrow(te), bias = mean(te[[y]] - pr, na.rm = TRUE))
  }) |> dplyr::bind_rows()
  tibble::tibble(outcome = outs[[y]], index = v, rmse = sqrt(mean(e$se, na.rm = TRUE)),
                 bias_2016 = e$bias[e$wave == 2016][1], bias_2024 = e$bias[e$wave == 2024][1])
}) |> dplyr::bind_rows()) |> dplyr::bind_rows() |>
  dplyr::mutate(rmse_gain_pct = 100 * (rmse[index == "none"] - rmse) / rmse[index == "none"], .by = outcome) |>
  dplyr::arrange(outcome, rmse)
tab(w1, "W1_loso_all_indices"); say("W1 done (", el(), " min)")

# ---- W2 with round effects / W3 linear time ------------------------------------------------------------
eff <- function(m, v, dat) {                     # effect of 10th -> 90th percentile of the raw index, in %
  q <- stats::quantile(dat[[v]], c(.1, .9)); z <- (q - mean(dat[[v]])) / stats::sd(dat[[v]])
  nm <- c(paste0("z_", v), paste0("q_", v))
  if (!all(nm %in% names(stats::coef(m)))) return(c(eff_pct = NA_real_, eff_low = NA_real_, eff_high = NA_real_))
  b <- stats::coef(m)[nm]; V <- stats::vcov(m)[nm, nm]
  g <- c(z[2] - z[1], z[2]^2 - z[1]^2); e <- sum(g * b); s <- sqrt(as.numeric(t(g) %*% V %*% g))
  c(eff_pct = pct(e), eff_low = pct(e - 1.96 * s), eff_high = pct(e + 1.96 * s))
}
fit_one <- function(y, v, fe_round) {
  f <- stats::as.formula(paste0(y, " ~ ", if (!fe_round) "t + " else "", "z_", v, " + q_", v, " + ", rhs_c,
                                " | ", if (fe_round) "wave + adm2" else "adm2"))
  m <- fixest::feols(f, dd, weights = ~w, cluster = ~ea_w, notes = FALSE, warn = FALSE)
  ct <- fixest::coeftable(m)
  g <- function(term, col) if (term %in% rownames(ct)) ct[term, col] else NA_real_     # NA when dropped as collinear
  dropped <- setdiff(c(paste0("z_", v), paste0("q_", v)), rownames(ct))
  if (length(dropped)) log_err("W2_W3_collinear", paste(y, v, if (fe_round) "roundFE" else "linear"), paste("dropped as collinear:", paste(dropped, collapse = ", ")))
  wt <- tryCatch(fixest::wald(m, keep = paste0("^[zq]_", v, "$"), print = FALSE)$p, error = function(e) NA_real_)
  out <- tibble::tibble(outcome = outs[[y]], index = v, design = if (fe_round) "round FE + district FE" else "linear time + district FE",
                        b_lin = g(paste0("z_", v), 1), p_lin = g(paste0("z_", v), 4),
                        b_sq = g(paste0("q_", v), 1), p_sq = g(paste0("q_", v), 4),
                        p_joint = wt, dropped = paste(dropped, collapse = ", "), !!!as.list(eff(m, v, dd)), n = stats::nobs(m))
  if (!fe_round) out <- out |> dplyr::mutate(trend_pct = pct(ct["t", 1]), trend_low = pct(ct["t", 1] - 1.96 * ct["t", 2]), trend_high = pct(ct["t", 1] + 1.96 * ct["t", 2]))
  list(tab = out, model = m)
}
w2 <- list(); w3 <- list(); res_w <- list()
for (y in names(outs)) {
  m0 <- fixest::feols(stats::as.formula(paste0(y, " ~ t + ", rhs_c, " | adm2")), dd, weights = ~w, cluster = ~ea_w, notes = FALSE)
  ct0 <- fixest::coeftable(m0)
  w3[[length(w3) + 1]] <- tibble::tibble(outcome = outs[[y]], index = "none", design = "linear time + district FE",
                                         trend_pct = pct(ct0["t", 1]), trend_low = pct(ct0["t", 1] - 1.96 * ct0["t", 2]), trend_high = pct(ct0["t", 1] + 1.96 * ct0["t", 2]), n = stats::nobs(m0))
  res_w[[length(res_w) + 1]] <- tibble::tibble(outcome = outs[[y]], index = "none", wave = dd$wave, r = stats::resid(m0)) |>
    dplyr::summarise(mean_resid_pct = pct(mean(r)), .by = c(outcome, index, wave))
  for (v in idx_all) {
    a2 <- fit_one(y, v, TRUE); a3 <- fit_one(y, v, FALSE)
    w2[[length(w2) + 1]] <- a2$tab; w3[[length(w3) + 1]] <- a3$tab
    res_w[[length(res_w) + 1]] <- tibble::tibble(outcome = outs[[y]], index = v, wave = dd$wave, r = stats::resid(a3$model)) |>
      dplyr::summarise(mean_resid_pct = pct(mean(r)), .by = c(outcome, index, wave))
  }
}
w2 <- dplyr::bind_rows(w2); w3 <- dplyr::bind_rows(w3)
res_w <- dplyr::bind_rows(res_w) |> tidyr::pivot_wider(names_from = wave, values_from = mean_resid_pct, names_prefix = "resid_")
tab(w2, "W2_index_round_fe"); tab(w3, "W3_index_linear_time"); tab(res_w, "W3_round_residuals")
# pairs (linear time): every pair of indices, linear terms + squares
pr_list <- utils::combn(idx_all, 2, simplify = FALSE)
w3p <- purrr::map(names(outs), function(y) purrr::map(pr_list, function(pp) {
  f <- stats::as.formula(paste0(y, " ~ t + z_", pp[1], " + q_", pp[1], " + z_", pp[2], " + q_", pp[2], " + ", rhs_c, " | adm2"))
  m <- fixest::feols(f, dd, weights = ~w, cluster = ~ea_w, notes = FALSE, warn = FALSE)
  ct <- fixest::coeftable(m); r <- stats::resid(m)
  tibble::tibble(outcome = outs[[y]], index_1 = pp[1], index_2 = pp[2],
                 p_joint_1 = fixest::wald(m, keep = paste0("^[zq]_", pp[1], "$"), print = FALSE)$p,
                 p_joint_2 = fixest::wald(m, keep = paste0("^[zq]_", pp[2], "$"), print = FALSE)$p,
                 trend_pct = pct(ct["t", 1]), trend_low = pct(ct["t", 1] - 1.96 * ct["t", 2]), trend_high = pct(ct["t", 1] + 1.96 * ct["t", 2]),
                 resid_2016 = pct(mean(r[dd$wave == 2016])), resid_2024 = pct(mean(r[dd$wave == 2024])), r2_within = fixest::r2(m, "wr2"))
}) |> dplyr::bind_rows()) |> dplyr::bind_rows() |> dplyr::arrange(outcome, abs(resid_2016) + abs(resid_2024))
tab(w3p, "W3_pairs"); say("W2/W3 done: ", length(pr_list), " pairs (", el(), " min)")

# ---- W4 sdmTMB with the spatial field --------------------------------------------------------------------
best <- w1 |> dplyr::filter(outcome == "Yield", index != "none") |> dplyr::slice_head(n = 2) |> dplyr::pull(index)
w4_idx <- unique(c(cfg$climate$main_index, best))
mesh <- sdmTMB::make_mesh(dd, c("X", "Y"), cutoff = cfg$climate$model$mesh_cutoff_km)
w4 <- list()
for (y in names(outs)) for (v in w4_idx) for (fr in c(TRUE, FALSE)) {
  f <- stats::as.formula(paste0(y, " ~ ", if (fr) "0 + factor(wave)" else "t", " + z_", v, " + q_", v, " + ", rhs_c))
  m <- tryCatch(sdmTMB::sdmTMB(f, data = dd, mesh = mesh, spatial = "on", weights = dd$w, family = stats::gaussian()),
                error = function(e) { log_err("W4_sdmtmb", paste(y, v, fr), conditionMessage(e)); NULL })
  if (is.null(m)) next
  td <- sdmTMB::tidy(m, conf.int = TRUE)
  w4[[length(w4) + 1]] <- td |> dplyr::filter(term %in% c(paste0("z_", v), paste0("q_", v), "t")) |>
    dplyr::mutate(outcome = outs[[y]], index = v, design = if (fr) "round FE + spatial field" else "linear time + spatial field",
                  pct = dplyr::if_else(term == "t", pct(estimate), NA_real_), pct_low = dplyr::if_else(term == "t", pct(conf.low), NA_real_),
                  pct_high = dplyr::if_else(term == "t", pct(conf.high), NA_real_), sanity = sdmTMB::sanity(m, silent = TRUE)$all_ok)
  say("W4 ", outs[[y]], " ", v, if (fr) " round FE" else " linear time", " (", el(), " min)")
}
tab(dplyr::bind_rows(w4), "W4_sdmtmb_weather")

# ---- W5 spatial random forest + SHAP -------------------------------------------------------------------------
feat <- c("X", "Y", "wave", idx_all, ctrl)        # controls from config covariates: tier1 (owner 2026-12-14: GDD removed, comment 87)
rf_dat <- dd |> dplyr::mutate(OM_used = as.integer(OM_used), improved = as.integer(improved), seed = as.integer(seed), plant_period = as.integer(plant_period))
blk <- stats::kmeans(unique(rf_dat[, c("X", "Y")]), centers = wr$rf_blocks, nstart = 20)
bk <- tibble::tibble(X = unique(rf_dat[, c("X", "Y")])$X, Y = unique(rf_dat[, c("X", "Y")])$Y, block = blk$cluster)
rf_dat <- rf_dat |> dplyr::left_join(bk, by = c("X", "Y"), relationship = "many-to-one")
cv_rf <- function(y, folds, fset) {
  pr <- rep(NA_real_, nrow(rf_dat))
  for (k in sort(unique(folds))) {
    tr <- folds != k
    m <- ranger::ranger(x = rf_dat[tr, fset], y = rf_dat[[y]][tr], num.trees = wr$rf_trees, min.node.size = wr$rf_min_node, seed = cfg$seed, num.threads = 4)
    pr[!tr] <- stats::predict(m, rf_dat[!tr, fset])$predictions
  }
  c(rmse = sqrt(mean((rf_dat[[y]] - pr)^2)), r2 = 1 - sum((rf_dat[[y]] - pr)^2) / sum((rf_dat[[y]] - mean(rf_dat[[y]]))^2))
}
w5cv <- list()
for (y in names(outs)) for (fs in list(all = feat, no_weather = setdiff(feat, idx_all), no_year = setdiff(feat, "wave"))) {
  nm <- names(which(vapply(list(all = feat, no_weather = setdiff(feat, idx_all), no_year = setdiff(feat, "wave")), identical, logical(1), fs)))
  w5cv[[length(w5cv) + 1]] <- tibble::tibble(outcome = outs[[y]], features = nm,
                                             cv = c("spatial blocks", "leave one round out"),
                                             rmse = c(cv_rf(y, rf_dat$block, fs)["rmse"], if (nm == "no_year") NA else cv_rf(y, rf_dat$wave, fs)["rmse"]),
                                             r2 = c(cv_rf(y, rf_dat$block, fs)["r2"], if (nm == "no_year") NA else cv_rf(y, rf_dat$wave, fs)["r2"]))
  say("W5 CV ", outs[[y]], " ", nm, " (", el(), " min)")
}
tab(dplyr::bind_rows(w5cv), "W5_rf_cv")
shap_imp <- list(); shap_year <- list(); shap_keep <- list()
for (y in names(outs)) {
  m <- ranger::ranger(x = rf_dat[, feat], y = rf_dat[[y]], num.trees = wr$rf_trees, min.node.size = wr$rf_min_node, seed = cfg$seed, num.threads = 4)
  sub <- rf_dat[sample(nrow(rf_dat), min(wr$shap_n, nrow(rf_dat))), ]
  uni <- treeshap::ranger.unify(m, as.data.frame(rf_dat[, feat]))
  sh <- treeshap::treeshap(uni, as.data.frame(sub[, feat]), verbose = FALSE)$shaps
  shap_imp[[y]] <- tibble::tibble(outcome = outs[[y]], feature = names(sh), mean_abs_shap = colMeans(abs(sh))) |> dplyr::arrange(dplyr::desc(mean_abs_shap))
  shap_year[[y]] <- tibble::tibble(outcome = outs[[y]], wave = sub$wave, shap_year = sh$wave, shap_weather = rowSums(sh[, idx_all])) |>
    dplyr::summarise(year_effect_pct = pct(mean(shap_year)), weather_effect_pct = pct(mean(shap_weather)), n = dplyr::n(), .by = c(outcome, wave)) |> dplyr::arrange(wave)
  shap_keep[[y]] <- list(outcome = outs[[y]], shap = sh, x = sub[, setdiff(feat, c("X", "Y"))])   # no coordinates kept
  say("W5 SHAP ", outs[[y]], " (", el(), " min)")
}
tab(dplyr::bind_rows(shap_imp), "W5_rf_shap_importance"); tab(dplyr::bind_rows(shap_year), "W5_rf_shap_year")
saveRDS(shap_keep, p(cfg$paths$interim, "w5_shap.rds"))
say("done in ", el(), " min")

# ------------------------------- END OF SCRIPT --------------------------------
