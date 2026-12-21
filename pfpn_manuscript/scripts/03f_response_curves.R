# ==============================================================================
# 03f_response_curves.R - maize yield response to N in three areas, now and in
#                         2050, with and without El Nino rainfall (owner, 2026-12-14)
# ------------------------------------------------------------------------------
# What it does
#   1. Model choice (decide-by-evidence; owner R3-4, 2026-12-20). Criterion fixed before fitting: lowest
#      mean RMSE of plot yield (kg/ha) in spatially withheld blocks (k-means on field locations, config
#      response: cv_blocks) among the candidates (response: counterfactual_candidates, else curve_candidates; fix round 1 of R4-2: M5 not a candidate with fit_sample = fertilised) with no failed CV block;
#      candidates within response: pick_tol (1%) of that RMSE are tied, and the tie goes to the smallest
#      absolute OUT-OF-FOLD bias at 0N (mean predicted - observed yield on unfertilised plots, each plot
#      predicted by a model fitted without its block). Candidates, all with the same predictors:
#        M1 linear model (OLS) with region effects (baseline, not a candidate)
#        M2 sdmTMB, spatial random field, district locations
#        M3 sdmTMB, spatial field + spatially varying N slope, district locations
#        M4 as M3 with EA locations where known (2024: district)
#        M5 random forest (ranger) with the predictors + coordinates
#        M6 geo-additive model (mgcv, REML; Mkondiwa et al. draft 2026-12-17, owner R3-3):
#           yield = s(N) + s(R) + CV + OPV + hybrid + OM_used + log(area) + t + s(Xe, Ye) + error
#           (smooth N and rainfall responses, smooth spatial surface on EA locations; k in response: gam)
#      FIT SAMPLE (owner R4-2, 2026-12-21; config response: fit_sample): with "fertilised" (main) every CV fit uses only
#      the fertilised plots with N in filters: n_window_kg_ha (10-300 kg N/ha) of the OTHER blocks, and predicts ALL
#      plots of the withheld block; the CV RMSE (choice) is computed on the withheld fertilised plots; the 0N plots are
#      predicted by EXTRAPOLATION of the fitted N response below 10 kg N/ha, so their out-of-fold bias (RC6) is an
#      extrapolation bias from models that saw neither the block nor any 0N plot. The full-sample pick
#      (rc_model_choice.rds) and the sdmTMB sanity fits use the same fit sample. "all" = round 3 (0N plots in the fits).
#      The curve model (b) below is still CHOSEN on this CV RMSE but the curves are FITTED on all plots (round 2/3).
#      Out-of-fold bias table RC6 (owner R3-6): every model x pooled / wave / region x three targets:
#      0N plots; 0N plots reweighted by entropy balancing (WeightIt, ATT) to resemble fertilised plots in
#      R, CV, seed, OM, area, t, region and location; fertilised plots at their observed N.
#      The tie-break target is config response: tie_break_target (0N = owner default; 0N_reweighted; fertilised);
#      RC1 columns pick_if_* show the pick under each target.
#      TWO CHOICES from the same CV (fix round 2, 2026-12-20):
#      (a) prediction pick (above; RC1 chosen, interim/rc_model_choice.rds; Fig 8 model counterfactual, task 3);
#      (b) curve model (RC1 column curve_model; RC2-RC4): the round 2 rule among response: curve_model_candidates
#          (lowest CV RMSE, ties within pick_tol -> lower complexity M1 < ... < M6). The curves exist to show how El
#          Nino and 2050 rainfall change the N response (slope, plateau); M6 has no N x rain or N x CV term, so it
#          cannot show that, and its additive N curve is convex; hence the separate choice.
#      Curves draw from their own fit (M6 works too: coefficient draws from N(coef, Vc) times the GAM prediction
#      matrix; RC2 then lists parametric terms and one row per smooth with edf). Only when the random forest (M5)
#      wins the curve choice do they use the sdmTMB model (M2-M4) with the lowest CV RMSE, or the next one when its
#      draws fail (logged in errors.csv).
#      Predictors (yield in kg/ha; N in kg/ha, 0 for unfertilised plots):
#        yield = b0 + b1 N + b2 N^2 + c1 R + c2 R^2 + c3 CV + d1 N x R + d2 N x CV
#                + e1 OPV + e1h hybrid + e2 OM_used + e3 log(area) + f t + [spatial terms] + error
#        R  = total Jan-Mar CHIRPS rainfall (100 mm), CV = coefficient of variation of the
#        nine Jan-Mar dekads (unevenness), t = (year - 2017) / 10 (linear time; 2017 = centre)
#      c1, c2, c3 shift the intercept (yield at zero N); d1, d2 change the slope and
#      the plateau. This separates mechanism (1) "intercept" from (2) "slope/plateau"
#      of van Ittersum et al. (2025, Global Food Security 45:100857, Fig. 2b).
#   2. With the chosen model, predicted yield ~ N (0 to the upper end of filters: n_window_kg_ha, 300 kg/ha; owner R4-12) for plots within
#      radius_km of three centres (config response: areas), under scenarios that differ ONLY in
#      rainfall at each plot's own 0.1 deg cell and in the year term t:
#        now, no El Nino                 mean of 2010, 2013, 2019 seasons; t = 0 (2017)
#        now, El Nino                    mean of 2016, 2024 seasons; t = 0
#        2050 rain, (no) El Nino         same seasons x CHC-CMIP6 2050 SSP2-4.5 change factors (01g); t = 0
#                                        (basis rain_only: the 2050 rainfall alone)
#        2050 rain + trend, (no) El Nino same 2050 rainfall and t = (trend_year_2050 - 2017)/10
#                                        (basis rain_trend: the model's survey-year trend extrapolated)
#      config response: rain2050_bases lists the 2050 bases drawn (owner 2026-12-20, option C: both).
#      Without that key, the older switch response: future_time_trend keeps its meaning (true =
#      rain_trend only, false = rain_only only). Other covariates as observed on the plots.
#      Uncertainty: draws from the fitted model (config response: nsim), averaged over plots per draw.
#      Two scales (owner 2026-12-14 16h): yield (additive; personal report) and log(yield)
#      (proportional year trend; manuscript), config response: curve_scale.
#   3. Mechanism read-out per area: change El Nino vs no El Nino (and each 2050 basis vs now) in
#      yield at zero N (intercept), in AE-N at 60 kg N/ha (slope) and in maximum yield.
# Reads   interim/analysis_plots.rds, survey_covariates.rds (01c), rain_jfm_now_plots.rds and
#         rain2050_cells.rds (01g); config.yml (response:, rain2050:, climate: model:)
# Writes  tables/RC1_model_choice.csv (spatial CV: rmse, failed_blocks, bias0, bias0_pct, tie, rule, chosen; cv_r2, cv_r2_0N =
#         1 - SSE/SST of the out-of-fold predictions, pooled and 0N plots; sanity_ok, sanity_flags = sdmTMB::sanity() of the
#         full-sample fit of M2-M4, NA / "not applicable" for the other models; final fix 2026-12-21; round 4: cv_r2_fert
#         on fertilised plots, fit_sample, n_fit = plots in the full-sample fit),
#         RC6_oof_bias.csv (out-of-fold bias by model x group x target; column fit_sample), RC3_n_rug.csv (counts of all plots within radius_km
#         of each area centre per N bin, for the rug of SR6), RC2_coefficients.csv, RC3_curves.csv (mean and 95% band
#         by area, scenario, N; column basis = now / rain_only / rain_trend), RC4_mechanisms.csv on the
#         curve_scale; the same with suffix _additive or _log;
#         decisions/2026-12-14_03h_revision_decisions.md (choice row appended);
#         interim/rc_cv.rds (CV RMSE + per-plot out-of-fold predictions, internal), interim/rc_model_choice.rds
#         (the pick refitted on the fit sample: list(id, label, model, data = all plots with column fit, rhs, formula,
#         fit_sample, n_window, n_fit, ...), for 03r),
#         interim/rc_model.rds (curve model, internal); logs/run_log.txt, logs/errors.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03f_response_curves.R")   (about 45-60 min: 10-fold spatial CV of 6 models)
# Needs   install.packages(c("dplyr", "tidyr", "sdmTMB", "fmesher", "ranger", "mgcv", "WeightIt", "terra", "yaml", "here", "readr", "tibble"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "sdmTMB", "fmesher", "ranger", "mgcv", "WeightIt", "terra", "yaml", "here", "readr", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
rp  <- cfg$response; rc <- cfg$rain2050
p   <- function(...) here::here(...)
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03f_response_curves] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "03f_response_curves.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
set.seed(cfg$seed); t0 <- Sys.time(); key <- c("source", "hhid", "plot_id")
el <- function() round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)

# ---- 1. data: cross-section sole-maize plots, fertilised (main sample) + unfertilised --------
a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))[, c(key, "improved", "seed")]
rn <- readRDS(p(cfg$paths$interim, "rain_jfm_now_plots.rds"))[, c(key, "clim_loc", "cell", "rain_JFM", "dekcv_JFM")]
ea <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon))
dist_xy <- ea |> dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
d <- a |>
  dplyr::filter(!panel, sole, !is.na(yield), yield > 0, !is.na(area_ha), area_ha > 0, (N_kg == 0) | L4) |>
  dplyr::left_join(sv, by = key, relationship = "one-to-one") |>
  dplyr::left_join(rn, by = key, relationship = "one-to-one") |>
  dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(N = dplyr::if_else(N_kg > 0, N_rate, 0), N2 = N^2 / 100, R = rain_JFM / 100, R2 = R^2, CV = dekcv_JFM,
                NR = N * R / 100, NCV = N * CV / 100, t = (wave - 2017) / 10,
                improved = as.numeric(dplyr::coalesce(as.logical(improved), as.logical(hybrid), FALSE)),
                # seed classes (owner 2026-12-15, comment C46); unmatched plots: hybrid flag of the compile, else local
                seed = dplyr::coalesce(as.character(seed), dplyr::if_else(as.logical(hybrid) %in% TRUE, "hybrid", "local")),
                seed_OPV = as.numeric(seed == "OPV"), seed_hybrid = as.numeric(seed == "hybrid"),
                OM_used = as.numeric(dplyr::coalesce(as.logical(OM_used), FALSE)), log_area = log(area_ha),
                region = factor(region),
                ea_lat = dplyr::if_else(clim_loc %in% "EA", lat, dlat), ea_lon = dplyr::if_else(clim_loc %in% "EA", lon, dlon))
to_km <- function(lon, lat) {
  ok <- !is.na(lon) & !is.na(lat); out <- matrix(NA_real_, length(lon), 2)
  v <- terra::project(terra::vect(cbind(lon[ok], lat[ok]), crs = "EPSG:4326"), cfg$climate$model$crs)
  out[ok, ] <- as.matrix(terra::crds(v)) / 1000; out
}
k_d <- to_km(d$dlon, d$dlat); k_e <- to_km(d$ea_lon, d$ea_lat)
d$X <- k_d[, 1]; d$Y <- k_d[, 2]; d$Xe <- k_e[, 1]; d$Ye <- k_e[, 2]
need <- c("yield", "N", "R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "X", "Y", "Xe", "Ye", "region")
bad <- !stats::complete.cases(d[, need])
if (any(bad)) { log_err("sample", "incomplete", paste(sum(bad), "plots without rainfall or location: excluded")); say("excluded (no rainfall / location): ", sum(bad)) }
d <- d[!bad, ]
say("sample: ", nrow(d), " plots (", sum(d$N > 0), " fertilised, ", sum(d$N == 0), " unfertilised), rounds ", paste(sort(unique(d$wave)), collapse = ", "))
# fit sample of the PREDICTION models (owner R4-2, 2026-12-21; config response: fit_sample). fertilised = only the
# fertilised plots with N in filters: n_window_kg_ha enter the CV fits and the full-sample fits of the pick (and of the
# sdmTMB sanity checks); every plot, 0N included, is still PREDICTED (0N by extrapolation below the window). The
# response curves (RC2-RC4, section 4) keep the round 2/3 definition: fitted on ALL plots of d.
if (is.null(rp$fit_sample)) stop("config response: fit_sample is missing (all or fertilised; owner R4-2)", call. = FALSE)
fs <- as.character(rp$fit_sample)
nwin <- as.numeric(unlist(cfg$filters$n_window_kg_ha))
d$fit <- rc_fit_rows(d, fs, nwin)
n_out_win <- sum(d$N > 0 & !d$fit)
if (fs == "fertilised" && n_out_win > 0) {
  msg <- paste(n_out_win, "fertilised plots outside filters: n_window_kg_ha are predicted but not fitted")
  log_err("sample", "fit_sample", msg); say("WARNING: ", msg)
}
say("fit sample (response: fit_sample = ", fs, "): ", sum(d$fit), " plots fitted (", sum(d$fit & d$N == 0), " of them 0N); ",
    if (fs == "fertilised") paste0("yield at N = 0 predicted by extrapolation below ", nwin[1], " kg N/ha") else "0N plots in the fits (round 3)")

rhs <- "N + N2 + R + R2 + CV + NR + NCV + seed_OPV + seed_hybrid + OM_used + log_area + t"
f_fix <- stats::as.formula(paste("yield ~", rhs))

# models M1-M6: rc_fit() / rc_predict() / RC_LABELS in lib_nf_revision.R (also used by later steps on rc_model_choice.rds)
fit_one  <- function(id, dat, fml = f_fix) rc_fit(id, dat, fml, cfg)
pred_one <- function(id, m, nd) rc_predict(id, m, nd)
labs <- RC_LABELS
if (!all(rp$curve_candidates %in% names(labs))) stop("config response: curve_candidates has unknown ids: ",
  paste(setdiff(rp$curve_candidates, names(labs)), collapse = ", "), call. = FALSE)
# candidates of the counterfactual pick (fix round 1 of R4-2): response: counterfactual_candidates (M2-M4, M6 with
# fit_sample = fertilised; the forest M5 has no N slope and stays as a benchmark row), else curve_candidates
pc <- rc_pick_candidates(rp, fs)
say("counterfactual pick candidates: ", paste(pc, collapse = ", "), " (fit_sample = ", fs, ")")
tol <- if (is.null(rp$pick_tol)) 0.01 else rp$pick_tol

# ---- 2. spatial cross-validation with out-of-fold predictions ------------------------------------
# Each block is withheld in turn; every model is fitted on the OTHER blocks only and predicts the withheld plots.
# cv = RMSE per model x block; oof = one prediction per plot x model (per-plot: interim only, never committed).
loc <- unique(d[, c("Xe", "Ye")])
km <- stats::kmeans(loc, centers = rp$cv_blocks, nstart = 20)
d$block <- km$cluster[match(paste(d$Xe, d$Ye), paste(loc$Xe, loc$Ye))]
cv_cache <- p(cfg$paths$interim, "rc_cv.rds")     # the CV is the slow part: reused when sample, formula and models are unchanged
sig <- list(n = nrow(d), yield_sum = sum(d$yield), rhs = rhs, blocks = rp$cv_blocks, models = names(labs),
            gam = rp$gam, mesh_cutoff_km = cfg$climate$model$mesh_cutoff_km, rf_trees = cfg$weather_retest$rf_trees,
            rf_min_node = cfg$weather_retest$rf_min_node, seed = cfg$seed, oof = "v2",
            # round 4 (R4-2): the fit sample changes every out-of-fold prediction, so it is part of the signature
            fit_sample = fs, n_window = if (fs == "fertilised") nwin else NULL,
            # fingerprint of every column of the model data (predictors, coordinates, key), so a covariate that changes
            # with the same sample size, yield sum and N cannot reuse stale out-of-fold predictions (final review minor 6)
            data_hash = rlang::hash(as.data.frame(d[, setdiff(names(d), c("block", "fit"))])))
cv_rows <- as.data.frame(d[, c(key, "yield", "N")])   # plots in row order: the cached predictions are attached by position
cached <- FALSE
chk <- cv_cache_check(if (file.exists(cv_cache)) readRDS(cv_cache) else NULL, sig, cv_rows)
if (chk$ok) {
  cc_ <- readRDS(cv_cache); cv <- cc_$cv; oof <- cc_$oof; d$block <- cc_$block; cached <- TRUE
  say("spatial CV reused from interim/rc_cv.rds (", chk$reason, ")")
} else {
  say("spatial CV recomputed: ", chk$reason)
  if (file.exists(cv_cache)) log_err("cv", "cache", paste("interim/rc_cv.rds not reused:", chk$reason))
}
if (!cached) {
  res <- cv_oof(d, names(labs), fit_one, pred_one, train = d$fit,   # fits on the fit sample of the other blocks only (R4-2)
                on_error = function(id, b, msg) { log_err("cv", paste(id, "block", b), msg); say("WARNING: CV fit failed: ", id, " block ", b, ": ", msg) },
                on_block = function(i, n) say("CV block ", i, " of ", n, " done (", length(labs), " models); elapsed ", el(),
                                              " min; about ", round(el() / i * (n - i), 0), " min left"))
  cv <- res$cv; oof <- res$oof
  saveRDS(list(sig = sig, cv = cv, oof = oof, block = d$block, key = d[, key], rows = cv_rows), cv_cache)
}
stopifnot(nrow(oof) == nrow(d) * length(labs), !anyDuplicated(oof[, c("row", "model")]),
          all(oof$block == d$block[oof$row]))                    # one out-of-fold prediction per plot and model

# ---- 2b. out-of-fold bias (owner R3-6): 0N plots, 0N plots reweighted to fertilised plots, fertilised plots --------
# Entropy balancing (ATT): the 0N plots get weights so that their covariate means equal those of the fertilised plots.
d$fert <- as.integer(d$N > 0)
w0 <- tryCatch({
  W <- WeightIt::weightit(fert ~ R + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + region + Xe + Ye,
                          data = d, method = "ebal", estimand = "ATT")
  W$weights
}, error = function(e) { log_err("bias", "ebal", conditionMessage(e)); say("WARNING: entropy balancing failed: ", conditionMessage(e)); rep(NA_real_, nrow(d)) })
if (!anyNA(w0)) {
  bal <- vapply(c("R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "t", "Xe", "Ye"),
                function(v) smd(d[[v]], d$fert == 1, w0), numeric(1))
  say("entropy balancing of 0N plots to fertilised plots: max |SMD| after weighting ", signif(max(abs(bal)), 2),
      "; effective n of the 0N plots ", round(sum(w0[d$fert == 0])^2 / sum(w0[d$fert == 0]^2)), " of ", sum(d$fert == 0))
  if (max(abs(bal)) > 0.05) log_err("bias", "ebal", paste("max |SMD| after weighting", signif(max(abs(bal)), 2)))
}
# With fit_sample = fertilised the "0N plots" targets are EXTRAPOLATION biases: the models never saw a 0N plot.
rc6 <- oof_bias_table(oof, d, w0 = w0, groups = c("wave", "region")) |>
  dplyr::mutate(label = labs[model], candidate = model %in% pc, .after = model) |>
  dplyr::mutate(fit_sample = fs)
readr::write_csv(rc6, p(cfg$paths$tables, "RC6_oof_bias.csv"))
tbt <- if (is.null(rp$tie_break_target)) "0N" else as.character(rp$tie_break_target)
bias0 <- tie_bias(rc6, tbt)            # fails loudly on an unknown tie_break_target
stopifnot(nrow(bias0) == length(labs))
print(as.data.frame(rc6 |> dplyr::filter(group == "pooled") |> dplyr::select(model, target, n, mean_obs, mean_pred, bias, bias_pct, rmse)), digits = 4)

# ---- 2c. choice (owner R3-4): lowest mean CV RMSE among candidates without failed blocks; ties within pick_tol
#          -> smallest |out-of-fold bias| of the tie-break target (response: tie_break_target; default 0N plots, pooled,
#          unweighted). RC1 also shows the pick under each other target (pick_if_*). ------------------------------------
tie_what <- c(`0N` = "bias at 0N", `0N_reweighted` = "bias at 0N reweighted to fertilised", fertilised = "bias on fertilised plots")
choice <- cv |> dplyr::summarise(rmse = mean(rmse), failed_blocks = sum(is.na(rmse)), .by = model)
if (any(choice$failed_blocks > 0)) {
  fb <- choice$model[choice$failed_blocks > 0]
  say("WARNING: some CV fits failed (see logs/errors.csv); excluded from the choice: ", paste(fb, collapse = ", "))
  log_err("choice", paste(fb, collapse = ", "), "excluded from the model choice: failed CV blocks (RC1 failed_blocks)")
}
pk <- pick_model(choice, bias0, candidates = pc, tol = tol, what = tie_what[[tbt]])
if (!pk$tie_bias_ok) {
  msg <- paste0("tie-break target ", tbt, ": out-of-fold bias missing for every tied model (see logs/errors.csv, e.g. entropy balancing)")
  log_err("choice", tbt, msg); stop(msg, call. = FALSE)
}
pick <- pk$pick
alt <- vapply(names(RC_TIE_TARGETS), function(tg) {         # NA when that target's bias is missing for every tied model
  a <- pick_model(choice, tie_bias(rc6, tg), candidates = pc, tol = tol)
  if (a$tie_bias_ok) a$pick else NA_character_ }, "")
choice <- pk$table |> dplyr::mutate(label = labs[model], candidate = model %in% pc, .after = model) |>
  dplyr::mutate(bias0 = round(bias0, 1), bias0_pct = round(bias0_pct, 2), tie_break_target = tbt,
                pick_if_0N = alt[["0N"]], pick_if_0N_reweighted = alt[["0N_reweighted"]], pick_if_fertilised = alt[["fertilised"]],
                # fix round 1 of R4-2: a model left out of the pick for having no N slope is a benchmark, not a baseline
                rule = dplyr::if_else(model %in% RC_NO_SLOPE & !candidate & fs == "fertilised", "not a candidate: no N slope, cannot extrapolate to N = 0 (benchmark; fix round 1 of R4-2)", rule))
# curve model (fix round 2, 2026-12-20): its own choice, round 2 rule, among response: curve_model_candidates
# (lowest CV RMSE; within pick_tol -> lower complexity). M6 has no N x rain or N x CV term, so it cannot show how
# El Nino or 2050 rainfall changes the N response, which is what the curves are for.
curve_cands <- if (is.null(rp$curve_model_candidates)) stop("config response: curve_model_candidates is missing", call. = FALSE) else unlist(rp$curve_model_candidates)
curve_pick <- pick_curve_model(choice, curve_cands, tol = tol)
choice$curve_model <- curve_pick
# round 4 (R4-2): the CV RMSE now comes from fits on the fit sample, so the curve model (round 2 rule on that RMSE) may
# change; it is never forced: a change from the previous RC1 is said and logged (review focus 2)
rc1_old <- p(cfg$paths$tables, "RC1_model_choice.csv")
if (file.exists(rc1_old)) {
  old <- readr::read_csv(rc1_old, show_col_types = FALSE)
  old_cm <- if ("curve_model" %in% names(old)) unique(old$curve_model) else NA_character_
  old_fs <- if ("fit_sample" %in% names(old)) unique(old$fit_sample) else "all"
  if (length(old_cm) == 1 && !is.na(old_cm) && old_cm != curve_pick) {
    msg <- paste0("curve model (RC2-RC4) changed from ", old_cm, " (previous RC1, fit_sample = ", old_fs, ") to ", curve_pick,
                  " (fit_sample = ", fs, "): round 2 rule on the new CV RMSE, not forced")
    log_err("choice", "curve_model", msg); say("NOTE: ", msg)
  }
}
choice$fit_sample <- fs; choice$n_fit <- sum(d$fit)
# absolute predictive skill (final fix I5, 2026-12-21): cross-validated R^2 = 1 - SSE/SST from the stored out-of-fold
# predictions (no refit), pooled and on the 0N plots (oof_r2() in the lib)
r2 <- oof_r2(oof, d)
choice <- dplyr::left_join(choice, r2, by = "model", relationship = "one-to-one")
stopifnot(!anyNA(choice$cv_r2))
# convergence (final fix I4): every sdmTMB candidate refitted on the full fit sample (response: fit_sample), sdmTMB::sanity(); other models NA,
# "not applicable". The fits are kept so the pick is not refitted twice below.
full_fit <- list(); san_rows <- list()
for (id in choice$model) {
  if (!id %in% c("M2", "M3", "M4")) { san_rows[[id]] <- data.frame(model = id, rc_sanity(id, NULL), stringsAsFactors = FALSE); next }
  m <- tryCatch(fit_one(id, rc_train_set(d, fs, nwin)), error = function(e) { log_err("fit", paste(id, "full sample"), conditionMessage(e)); NULL })
  if (is.null(m)) { san_rows[[id]] <- data.frame(model = id, sanity_ok = FALSE, sanity_flags = "full-sample fit failed", stringsAsFactors = FALSE); next }
  full_fit[[id]] <- m
  s_ <- rc_sanity(id, m)
  if (!isTRUE(s_$sanity_ok)) { log_err("fit", paste(id, "full sample"), paste("sdmTMB sanity check not all ok:", s_$sanity_flags))
                               say("WARNING: sanity() not all ok for ", id, " (full sample): ", s_$sanity_flags) }
  san_rows[[id]] <- data.frame(model = id, s_, stringsAsFactors = FALSE)
}
choice <- dplyr::left_join(choice, do.call(rbind, san_rows), by = "model", relationship = "one-to-one")
say("cross-validated R2 (pooled / 0N plots): ", paste(sprintf("%s %.3f / %.3f", choice$model, choice$cv_r2, choice$cv_r2_0N), collapse = "; "),
    "; elapsed ", el(), " min")
readr::write_csv(choice, p(cfg$paths$tables, "RC1_model_choice.csv"))
print(as.data.frame(choice))
say("chosen: ", pick, " (", labs[[pick]], "); rule: ", choice$rule[choice$chosen], "; pick by tie-break target: ",
    paste(names(alt), alt, sep = " -> ", collapse = ", "))
if (length(unique(alt)) > 1) say("NOTE: the tie-break target changes the pick (RC1 pick_if_*); config response: tie_break_target = ", tbt)
# decision rows (only when the CV was recomputed AND the same rows are not already in the log): the prediction pick
# and the curve model are two choices; an identical choice is not appended twice to the owner's decision log
dec_rows <- sprintf("| R3-T2 | Prediction model (Fig 8 counterfactual, interim/rc_model_choice.rds) | %s (candidates %s) | %s | lowest spatial-block CV RMSE; ties within %s%% -> smallest absolute out-of-fold %s (tie_break_target = %s; owner R3-4); fit sample %s (owner R4-2); RC1_model_choice.csv, RC6_oof_bias.csv | `response: cv_blocks, counterfactual_candidates, pick_tol, tie_break_target, fit_sample, gam` |\n| R3-T2b | Response-curve model (RC2-RC4) | %s | %s | lowest spatial-block CV RMSE; ties within %s%% -> lower complexity (round 2 rule; M6 has no N x weather terms); CV fit sample %s; curves fitted on all plots; RC1 column curve_model | `response: curve_model_candidates, pick_tol` |\n",
            paste(names(labs), collapse = ", "), paste(pc, collapse = ", "), pick, 100 * tol, tie_what[[tbt]], tbt, fs,
            paste(curve_cands, collapse = ", "), curve_pick, 100 * tol, fs)
dec_file <- p(cfg$paths$decisions_out, "2026-12-14_03h_revision_decisions.md")   # a variant appends to its own copy
dec_old <- if (file.exists(dec_file)) gsub("\r", "", paste(readLines(dec_file, warn = FALSE), collapse = "\n")) else ""
if (!cached && !grepl(sub("\n$", "", dec_rows), dec_old, fixed = TRUE)) cat(dec_rows, file = dec_file, append = TRUE)
if (!cached && grepl(sub("\n$", "", dec_rows), dec_old, fixed = TRUE)) say("decision rows R3-T2/R3-T2b already in the log: not appended again")

# the pick refitted on the full sample, self-describing, for later steps (Fig 8 model counterfactual, round 3 task 3)
# (round 4, R4-2: fitted on the fit sample only; `data` keeps every plot of d, 0N included, with column fit)
m_pick <- if (!is.null(full_fit[[pick]])) full_fit[[pick]] else tryCatch(fit_one(pick, rc_train_set(d, fs, nwin)), error = function(e) { log_err("fit", pick, conditionMessage(e)); stop("refit of the chosen model ", pick, " failed: ", conditionMessage(e), call. = FALSE) })
saveRDS(list(id = pick, label = labs[[pick]], model = m_pick, data = d, key = key, rhs = rhs, formula = f_fix,
             fit_sample = fs, n_window = nwin, n_fit = sum(d$fit),
             gam_formula = if (pick == "M6") rc_gam_formula(rp$gam) else NULL,
             predict = "rc_predict(id, model, newdata) from scripts/lib_nf_revision.R (kg/ha)",
             cv_rmse = choice$rmse[choice$chosen], bias0 = choice$bias0[choice$chosen], tie_break_target = tbt,
             rule = choice$rule[choice$chosen], created = Sys.time()),
        p(cfg$paths$interim, "rc_model_choice.rds"))
say("interim/rc_model_choice.rds: ", pick, " refitted on ", sum(d$fit), " of ", nrow(d), " plots (fit_sample = ", fs, ")")

# curves draw from their own fit (M1-M4; M6 also works: coefficient draws x prediction matrix, gam_draws()). Only a
# random forest (M5) gives no parameter draws: then the sdmTMB model with the lowest CV RMSE is used, or the next one
# if its draws fail; every switch is said and logged.
sdm_order <- choice |> dplyr::filter(model %in% c("M2", "M3", "M4"), failed_blocks == 0) |> dplyr::arrange(rmse) |> dplyr::pull(model)
curve_try <- if (curve_pick == "M5") sdm_order else curve_pick
if (!length(curve_try)) stop("no sdmTMB model with a complete CV for the curves", call. = FALSE)
curve_id <- curve_try[1]
if (curve_pick == "M5") {
  say(labs[[curve_pick]], " chosen for the curves; curves and intervals use the best sdmTMB model ", curve_id, " (parameter draws needed)")
  log_err("curves", "model", paste(curve_pick, "chosen by CV for the curves; curves from", curve_id))
}
say("curves from ", curve_id, " (curve_model_candidates); prediction pick ", pick)
# ---- 3. scenarios ------------------------------------------------------------------------------------
if (!file.exists(p(cfg$paths$interim, "rain2050_cells.rds"))) {
  log_err("curves", "rain2050_cells.rds", "missing: run 01g_rain_2050.R when the CHC server answers")
  stop("model chosen (RC1 written); curves need interim/rain2050_cells.rds from 01g_rain_2050.R")
}
cells <- readRDS(p(cfg$paths$interim, "rain2050_cells.rds"))
# placeholder (owner 2026-12-14): while CHC-CMIP6 cannot be read, 2050 rainfall = today's.
# owner 2026-12-14 15h: the 2050 scenarios keep the present coefficients and add the survey-year slope up to
# config response: trend_year_2050 (response: future_time_trend).
# owner 2026-12-20 (option C): both 2050 bases, listed in config response: rain2050_bases.
ph <- "source_2050" %in% names(cells) && any(grepl("placeholder", cells$source_2050))
bases <- if (is.null(rp$rain2050_bases)) { if (isTRUE(rp$future_time_trend)) "rain_trend" else "rain_only" } else unlist(rp$rain2050_bases)
if (!length(bases) || !all(bases %in% c("rain_only", "rain_trend"))) stop("config response: rain2050_bases must list rain_only and/or rain_trend", call. = FALSE)
src <- if (ph) "PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read)" else "CHC-CMIP6 2050 SSP2-4.5 rainfall"
if (ph) { log_err("curves", "2050", src); say(src) }
basis_def <- tibble::tibble(basis = c("now", "rain_only", "rain_trend"), label = c("now", "2050 rain", "2050 rain + trend"),
                            when = c("now", "2050", "2050"), t = c(0, 0, (rp$trend_year_2050 - 2017) / 10),
                            future_basis = c("observed rainfall, year at 2017", paste0(src, ", year at 2017"),
                                             paste0(src, ", year trend extrapolated to ", rp$trend_year_2050)))
sc_def <- tidyr::expand_grid(basis_def |> dplyr::filter(basis %in% c("now", bases)), el_nino = c(FALSE, TRUE)) |>
  dplyr::mutate(scenario = paste0(label, ", ", ifelse(el_nino, "El Nino", "no El Nino")))
scen_cell <- dplyr::bind_rows(
  cells |> dplyr::summarise(R = mean(rain_JFM) / 100, CV = mean(dekcv_JFM), .by = c(cell, el_nino)) |> dplyr::mutate(when = "now"),
  cells |> dplyr::summarise(R = mean(rain_JFM_2050) / 100, CV = mean(dekcv_JFM_2050), .by = c(cell, el_nino)) |> dplyr::mutate(when = "2050")) |>
  dplyr::inner_join(sc_def[, c("when", "el_nino", "scenario", "t")], by = c("when", "el_nino"), relationship = "many-to-many")
stopifnot(!anyDuplicated(scen_cell[, c("cell", "scenario")]))
centres <- tibble::tibble(area = names(rp$areas), lon = vapply(rp$areas, `[`, 0, 1), lat = vapply(rp$areas, `[`, 0, 2))
ck <- to_km(centres$lon, centres$lat)
ngrid <- n_grid_seq(cfg)   # 0 to the upper end of filters: n_window_kg_ha (owner R4-12)
# where the plots lie on the N axis, per area (plots within radius_km of the centre): counts per 5 kg N/ha bin, for the rug of the curve figure (no plot ids, no coordinates)
rug_rows <- lapply(seq_len(nrow(centres)), function(i) {
  inn <- sqrt((d$Xe[!is.na(d$cell)] - ck[i, 1])^2 + (d$Ye[!is.na(d$cell)] - ck[i, 2])^2) <= rp$radius_km
  nn <- d$N[!is.na(d$cell)][inn]
  tibble::tibble(area = centres$area[i], N_bin_start = floor(nn / rp$n_grid$step) * rp$n_grid$step) |> dplyr::count(area, N_bin_start, name = "plots")
})
readr::write_csv(dplyr::bind_rows(rug_rows) |> dplyr::mutate(bin_width = rp$n_grid$step), p(cfg$paths$tables, "RC3_n_rug.csv"))
plots_cell <- d |> dplyr::filter(!is.na(cell))
MASS_free_mvn <- function(mu, V, n) { L <- chol(V); matrix(stats::rnorm(n * length(mu)), n) %*% L + matrix(mu, n, length(mu), byrow = TRUE) }
sc_list <- sc_def$scenario

# ---- 4. curves on two scales (owner 2026-12-14 16h) ----------------------------------------------------------
# additive: yield (kg/ha) is modelled directly; the year slope is a constant shift in kg/ha, so a long
#           extrapolation can give yields below zero (kept, flagged and logged).
# log:      the same predictors for log(yield); the year slope is a proportional change, yields stay positive.
#           Back-transformed per plot as exp(eta + phi^2 / 2) (mean of a log-normal), then averaged over plots
#           (phi = residual SD of log(yield); M6: sqrt of the GAM scale estimate).
# config response: curve_scale = the scale of the manuscript figure (files RC2-RC4 without suffix); the other
# scale is written with the suffix _additive or _log (personal report).
run_scale <- function(sc) {
  set.seed(cfg$seed)
  fml <- if (sc == "log") stats::update(f_fix, log(yield) ~ .) else f_fix
  m <- fit_one(curve_id, d, fml)
  suf <- if (sc == rp$curve_scale) "" else paste0("_", sc)
  saveRDS(m, p(cfg$paths$interim, paste0("rc_model", suf, ".rds")))
  if (curve_id == "M6") {                         # GAM: parametric terms with SE + one row per smooth (edf, p)
    co <- gam_coef_table(m)
    phi <- if (sc == "log") sqrt(m$sig2) else 0   # residual SD of log(yield)
  } else if (curve_id != "M1") {
    san <- sdmTMB::sanity(m)
    if (!isTRUE(san$all_ok)) { log_err("fit", paste(curve_id, sc), "sdmTMB sanity check not all ok"); say("WARNING: sanity() not all ok for ", curve_id, " (", sc, ")") }
    co <- sdmTMB::tidy(m, conf.int = TRUE)
    phi <- if (sc == "log") sdmTMB::tidy(m, effects = "ran_pars") |> dplyr::filter(term == "phi") |> dplyr::pull(estimate) else 0
  } else {
    co <- tibble::tibble(term = names(stats::coef(m)), estimate = unname(stats::coef(m)), std.error = sqrt(diag(stats::vcov(m))))
    phi <- if (sc == "log") stats::sigma(m) else 0
  }
  readr::write_csv(dplyr::mutate(co, model = curve_id, scale = sc), p(cfg$paths$tables, paste0("RC2_coefficients", suf, ".csv")))
  draws_curve <- function(nd, ids, sims) {   # mean over plots of each draw, per id (scenario x N), on the kg/ha scale
    if (curve_id == "M1") {
      X <- stats::model.matrix(stats::delete.response(stats::terms(m)), nd, xlev = m$xlevels)
      S <- X %*% t(MASS_free_mvn(stats::coef(m), stats::vcov(m), sims))
    } else if (curve_id == "M6") {
      S <- gam_draws(m, nd, sims)               # coefficients ~ MVN(coef, Vc) x lpmatrix
    } else {
      nd2 <- if (curve_id == "M4") dplyr::mutate(nd, X = Xe, Y = Ye) else nd
      S <- stats::predict(m, newdata = nd2, nsim = sims)
    }
    if (sc == "log") S <- exp(S + phi^2 / 2)
    rowsum(S, ids) / as.vector(table(ids)[rownames(rowsum(S, ids))])
  }
  curves <- list(); mech <- list()
  for (i in seq_len(nrow(centres))) {
    inn <- sqrt((plots_cell$Xe - ck[i, 1])^2 + (plots_cell$Ye - ck[i, 2])^2) <= rp$radius_km
    pa <- plots_cell[inn, ]
    if (nrow(pa) < 50) { log_err("area", centres$area[i], paste("only", nrow(pa), "plots within radius")); say("WARNING: ", centres$area[i], " has only ", nrow(pa), " plots") }
    if (nrow(pa) > 400) pa <- pa[sample(nrow(pa), 400), ]
    base <- pa |> dplyr::select(cell, seed_OPV, seed_hybrid, OM_used, log_area, region, X, Y, Xe, Ye)
    nd <- tidyr::expand_grid(base |> dplyr::mutate(pid = dplyr::row_number()), scenario = sc_list, N = ngrid) |>
      dplyr::left_join(scen_cell[, c("cell", "scenario", "R", "CV", "t")], by = c("cell", "scenario"), relationship = "many-to-one") |>
      dplyr::mutate(N2 = N^2 / 100, R2 = R^2, NR = N * R / 100, NCV = N * CV / 100)
    if (anyNA(nd$R)) { log_err("scenario", centres$area[i], "cells without scenario rainfall"); nd <- nd[!is.na(nd$R), ] }
    S <- draws_curve(nd, paste(nd$scenario, nd$N, sep = "|"), rp$nsim)
    rid <- do.call(rbind, strsplit(rownames(S), "|", fixed = TRUE))
    curves[[i]] <- tibble::tibble(area = centres$area[i], scenario = rid[, 1], N = as.numeric(rid[, 2]),
                                  yield = rowMeans(S), low = apply(S, 1, stats::quantile, .025), high = apply(S, 1, stats::quantile, .975),
                                  plots = nrow(pa))
    get <- function(s, n) S[paste(s, n, sep = "|"), ]
    met <- function(s) list(y0 = get(s, 0), ae60 = (get(s, 60) - get(s, 0)) / 60,
                            ymax = apply(S[startsWith(rownames(S), paste0(s, "|")), ], 2, max))
    comp <- c(list(c("now, El Nino", "now, no El Nino")),
              lapply(sc_def$scenario[sc_def$basis != "now"], function(s) c(s, sub("^2050 rain( \\+ trend)?", "now", s))))
    for (cp in comp) {
      A <- met(cp[1]); Bm <- met(cp[2])
      for (mm in c("y0", "ae60", "ymax")) {
        dlt <- A[[mm]] - Bm[[mm]]
        mech[[length(mech) + 1]] <- tibble::tibble(area = centres$area[i], contrast = paste(cp[1], "vs", cp[2]),
                                                   basis = sc_def$basis[match(cp[1], sc_def$scenario)],
                                                   metric = c(y0 = "yield at zero N (intercept, kg/ha)", ae60 = "AE-N at 60 kg N/ha (slope, kg/kg)",
                                                              ymax = paste0("maximum yield 0-", max(ngrid), " kg N (plateau, kg/ha)"))[[mm]],
                                                   difference = mean(dlt), low = stats::quantile(dlt, .025), high = stats::quantile(dlt, .975))
      }
    }
    say(sc, " scale, ", centres$area[i], ": ", nrow(pa), " plots; curves done; elapsed ", el(), " min")
  }
  mech <- dplyr::bind_rows(mech) |> dplyr::mutate(ci_excludes_0 = low > 0 | high < 0, scale = sc)
  curves <- dplyr::bind_rows(curves) |> dplyr::mutate(below_zero = yield < 0, scale = sc)
  if (any(curves$below_zero)) {
    nz <- curves |> dplyr::filter(below_zero) |> dplyr::summarise(n_max = max(N), .by = c(area, scenario))
    msg <- paste0(sc, " scale: predicted yield < 0 (year trend to ", rp$trend_year_2050, "): ",
                  paste0(nz$area, " / ", nz$scenario, " up to N = ", nz$n_max, collapse = "; "))
    log_err("curves", "2050", msg); say("WARNING: ", msg)
  }
  curves <- dplyr::left_join(curves, sc_def[, c("scenario", "basis", "future_basis")], by = "scenario", relationship = "many-to-one")
  mech <- dplyr::left_join(mech, sc_def[, c("basis", "future_basis")] |> dplyr::distinct(), by = "basis", relationship = "many-to-one")
  stopifnot(!anyNA(curves$basis), !anyNA(mech$future_basis))
  readr::write_csv(curves, p(cfg$paths$tables, paste0("RC3_curves", suf, ".csv")))
  readr::write_csv(mech, p(cfg$paths$tables, paste0("RC4_mechanisms", suf, ".csv")))
  print(as.data.frame(mech), digits = 3)
}
if (!rp$curve_scale %in% c("log", "additive")) stop("config response: curve_scale must be log or additive", call. = FALSE)
curves_ok <- FALSE
for (cid in curve_try) {
  if (cid != curve_id) {
    msg <- paste0("curves from ", curve_id, " failed; next sdmTMB model in CV-RMSE order: ", cid)
    say("WARNING: ", msg); log_err("curves", "model", msg)
  }
  curve_id <- cid
  curves_ok <- tryCatch({ for (sc in c(rp$curve_scale, setdiff(c("log", "additive"), rp$curve_scale))) run_scale(sc); TRUE },
                        error = function(e) { log_err("curves", curve_id, conditionMessage(e))
                                              say("WARNING: curves from ", curve_id, " failed: ", conditionMessage(e)); FALSE })
  if (curves_ok) break
}
if (!curves_ok) stop(if (length(curve_try) > 1) paste0("curves failed with every sdmTMB model tried (", paste(curve_try, collapse = ", "), ")")
                     else paste0("curves failed with the curve model ", curve_try), "; see logs/errors.csv", call. = FALSE)
say("curves (RC2-RC4) from ", curve_id, " (", labs[[curve_id]], ")")
say("done in ", el(), " min")
# ------------------------------- END OF SCRIPT --------------------------------
