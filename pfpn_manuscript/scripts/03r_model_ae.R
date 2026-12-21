# ==============================================================================
# 03r_model_ae.R - agronomic efficiency of N (AE-N) per survey wave from the chosen
#                  yield model (spatial-model counterfactual) and from a causal
#                  forest (NF round 3, task 3; owner R3-3, R3-5, 2026-12-20).
#                  Fig 8 methods "Spatial-model counterfactual" and "Causal forest".
# ------------------------------------------------------------------------------
# Why: Fig 8 compares AE-N estimates that rest on different assumptions. The production function leaves Fig 8
#   (its table B1 stays, SI robustness); two methods come in:
# 1. Spatial-model counterfactual (owner R3-5). The yield model chosen by 03f (spatial-block CV RMSE, ties broken by
#    the out-of-fold bias at 0N: interim/rc_model_choice.rds, M6 in round 3 and in round 4 with fit_sample = fertilised, see RC1; M5 is never a candidate under fertilised) predicts each fertilised
#    plot twice: at its own N and at N = 0, every other covariate as observed:
#      AE_i = [yhat_i(N_i) - yhat_i(0)] / N_i      (kg grain per kg N)
#    Estimate per wave = mean of AE_i over the wave's fertilised plots; "pooled" = all waves. Unweighted (as the other
#    Fig 8 methods). Sample = the 03f sample (cross-section sole-maize plots, L4 window for fertilised plots + all
#    unfertilised plots with yield and area; counts in logs/run_log.txt and MA1c_model_ae_fit.csv).
#    NOTE (review I2, 2026-12-20): with M6 as the pick the counterfactual is nearly FLAT across waves by construction:
#    M6 has one smooth s(N) and no N x time, N x weather or N x location term, so a plot's AE depends on its N rate
#    only, and the waves differ only through their N distributions. The pick follows the owner's tie-break rule
#    (response: tie_break_target); the MA1 sensitivity rows give M2-M5 (M2-M4 have N x rain / N x CV terms, M3/M4 a
#    spatially varying N slope). MA1 column note states it per model.
#    Final fix (2026-12-21, review I2-I4): survey year enters M1-M4 and M6 only additively (no N x year term), so none
#    of them can show a change of the N response over time (M5, the forest, has year as a covariate); the draw CI of
#    the chosen model treats plots as independent (no clustering by EA), so it is likely too narrow next to the
#    EA-clustered CIs of the other methods; MA1 note says both. MA1 sanity_ok / sanity_flags = sdmTMB::sanity() of each
#    refit (M2-M4; NA, "not applicable" for lm, GAM, forest).
#    FIT SAMPLE (owner R4-2, 2026-12-21, Fig 8 option C; config response: fit_sample). fertilised (main): the pick (as
#    fitted by 03f) and every sensitivity refit are fitted on the fertilised plots with N in filters: n_window_kg_ha
#    (10-300 kg N/ha) ONLY; yhat_i(0) is then an EXTRAPOLATION of the fitted N response below 10 kg N/ha, so AE-N
#    depends on the model's functional form between 0 and 10 kg N/ha. The 0N plots never enter a fit; they are the
#    out-of-sample check of that extrapolation (03f RC6, 0N bias). all = round 3 (0N plots in the fits). The causal
#    forest (part 2) is NOT changed: it uses the observed 0N plots. MA1 column fit_sample; MA1c settings rows.
#    The 03f models (R: rc_fit() in lib_nf_revision.R; all with the same predictors):
#      fixed part  yield ~ N + N2 + R + R2 + CV + NR + NCV + seed_OPV + seed_hybrid + OM_used + log_area + t
#                  N = N rate (kg/ha, plot), N2 = N^2/100, R = Jan-Mar CHIRPS rain (100 mm, plot's 0.1 deg cell, raster),
#                  CV = dekadal CV of Jan-Mar rain (cell, raster), NR = N R/100, NCV = N CV/100, seed and manure (plot),
#                  log_area = log plot area (ha), t = (year - 2017)/10
#      M2  sdmTMB::sdmTMB(fixed, data, mesh = make_mesh(data, c("X", "Y"), cutoff), spatial = "on")   (district locations)
#      M3  M2 + spatial_varying = ~ 0 + N (the N slope varies in space)
#      M4  M3 on EA locations (Xe, Ye)
#      M5  ranger::ranger(yield ~ N + R + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + Xe + Ye)
#      M6  mgcv::gam(yield ~ s(N, k = 5) + s(R, k = 5) + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + s(Xe, Ye, k = 100), method = "REML")
#    For the counterfactual, N, N2, NR and NCV are all set from the new N (rc_set_n()).
#    95% CI of the chosen model: config model_ae: nsim parameter draws, the plot at its own N and at 0 with the same
#    draw, mean per wave per draw, 2.5 / 97.5 percentiles: sdmTMB predict(nsim =); GAM coefficients ~ MVN(coef, Vc) x
#    prediction matrix (gam_draws()). If the pick is M5 (no parameters): spatial-block bootstrap (config rf: blocks,
#    boot; k-means blocks of the EA locations), the forest refitted on each draw.
#    Sensitivity (controller ruling, 2026-12-20): the pick depends on config response: tie_break_target (0N -> M6,
#    0N_reweighted -> M3, fertilised -> M2; RC1 pick_if_*), so every candidate model (response: curve_candidates) also
#    gets its POINT estimate per wave and pooled, refitted on the full 03f sample (role = "sensitivity", no CI).
# 2. Causal forest (grf; owner R3-3, from the Mkondiwa et al. draft):
#      R: grf::causal_forest(X, Y = yield, W = N, clusters = EA, num.trees = model_ae: cf_trees, seed = cfg$seed)
#    on the sample of the forest method (03p: rf_ae_data(), N from 0 to rf_ae: n_max = 300 kg/ha, no survey weights);
#    X = R (Jan-Mar rain, mm, raster), CV (dekadal CV, raster), seed_OPV, seed_hybrid, OM_used, log_area (plot values),
#    year, X, Y (field location, km; district mean of EA coordinates, config climate: model: field_location).
#    Clusters = enumeration areas (source + ea_id, as the regression of 03). Per wave and pooled:
#      grf::average_treatment_effect(cf, target.sample = "all", subset = wave == w & N > 0)
#    ESTIMAND: with a continuous treatment, grf fits a partially linear model, Y = m(X) + tau(X) (N - e(X)) + error, and
#    estimates the AVERAGE PARTIAL EFFECT: the average, over the fertilised plots, of tau(X), the local linear slope of
#    yield on N among plots similar in X (the local effect is taken as constant in N, fitted over the neighbours' whole
#    N range, 0-300). It is NOT (Y(N) - Y(0)) / N and NOT the marginal effect at the plot's own rate; column estimand of
#    CF1 says so. 95% CI = +/- 1.96 SE. It may differ from the counterfactual through (a) the straight-line-in-N assumption,
#    (b) its identification of the effect of N (from differences in N among plots with similar covariates, rather than
#    from one response fitted to the fertilised plots, config response: fit_sample) and (c) the sample (forest sample: N 0-300 incl. N < 10; 03f: 0 N or the
#    L4 window). These three reasons are not tested (as in the text and CF1).
#    Sample sizes of both methods: logs/run_log.txt and MA1c (not typed here: they differ in the variant runs).
# Reads   <interim>/rc_model_choice.rds (03f), <tables>/RC1_model_choice.csv (03f), <interim>/analysis_plots.rds (02),
#         survey_covariates.rds (01c), rain_jfm_now_plots.rds (01g); config model_ae:, response:, rf:, rf_ae:
# Writes  <tables>/MA1_model_ae.csv   method, model, model_label, wave (2010 ... 2024, pooled), estimate, ci_low, ci_high
#                                     (kg/kg), plots (fertilised), ci_method, role (main = chosen model with CI;
#                                     sensitivity = other candidates, point only), tie_break_target, fit_sample, draws_mean, n_draws,
#                                     sanity_ok, sanity_flags (sdmTMB::sanity() of the refit; NA for other models),
#                                     note (what can make the model's AE-N differ between waves; CI caveat on the main row)
#         <tables>/CF1_causal_forest_ae.csv   same columns (role = main) + se, estimand, trees, clusters
#         <tables>/MA1c_model_ae_fit.csv  settings, run times, causal-forest calibration test, AE diagnostics
#         <interim>/MA1_plot_ae.rds   per-plot AE of every candidate (key, wave, N, model, ae; never committed)
#         <interim>/fits/<id>.rds     the full-sample fit of every candidate (round 4 task 3; reused by 03s; never committed)
#         <interim>/CF1_plot_cate.rds per-plot conditional partial effect of the causal forest (never committed)
#         logs/errors.csv (failed refits, dropped plots), logs/run_log.txt
# Run     open R in the project root (PFP_N_MWI/), not as Administrator, then
#           source("pfpn_manuscript/scripts/03r_model_ae.R")   (after 03f and 03p; see run_all.R for the time)
#         or Sys.setenv(PFPN_ONLY = "03r"); source("pfpn_manuscript/scripts/run_all.R")
# Needs   install.packages(c("grf", "mgcv", "sdmTMB", "ranger", "dplyr", "readr", "tibble", "here", "yaml", "terra"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("grf", "mgcv", "sdmTMB", "ranger", "dplyr", "readr", "tibble", "here", "yaml", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), rc_*(), wave_mean_ae(), rf_ae_data(), cf_*()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
variant <- attr(cfg, "variant")
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03r_model_ae", if (nzchar(variant)) paste0(" ", variant), "] ", ...)
  message(msg); cat(msg, "\n", file = p(cfg$paths$logs, "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p(cfg$paths$logs, "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit,
                    file = paste0("03r_model_ae.R", if (nzchar(variant)) paste0(" [", variant, "]")), error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
set.seed(cfg$seed)
t0 <- Sys.time()
el <- function() round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
ma <- cfg$model_ae; rp <- cfg$response
if (is.null(ma$nsim) || is.null(ma$cf_trees)) stop("config model_ae: needs nsim and cf_trees", call. = FALSE)
tbt <- if (is.null(rp$tie_break_target)) "0N" else as.character(rp$tie_break_target)
cands <- unlist(rp$curve_candidates)
M_LAB <- "Spatial-model counterfactual"; CF_LAB <- "Causal forest"

# ---- 1. the chosen model of 03f, and a check that it is current ----------------------------------------------------
o <- readRDS(p(cfg$paths$interim, "rc_model_choice.rds"))
rc1 <- readr::read_csv(p(cfg$paths$tables, "RC1_model_choice.csv"), show_col_types = FALSE)
if (sum(rc1$chosen) != 1 || rc1$model[rc1$chosen] != o$id)
  stop("rc_model_choice.rds holds ", o$id, " but RC1_model_choice.csv chose ", paste(rc1$model[rc1$chosen], collapse = ", "), ": rerun 03f", call. = FALSE)
if (!identical(as.character(o$tie_break_target), tbt))
  stop("rc_model_choice.rds was chosen with tie_break_target = ", o$tie_break_target, " but config response: tie_break_target = ", tbt,
       ": rerun 03f first", call. = FALSE)
if (!o$id %in% cands) stop("chosen model ", o$id, " is not in config response: curve_candidates (the models with an MA1 row)", call. = FALSE)
# fit sample (owner R4-2, 2026-12-21; config response: fit_sample): the pick was fitted by 03f on it, and every
# sensitivity refit below uses the same one (rc_train_set() inside fit_one); a mismatch with the config stops here
if (is.null(rp$fit_sample)) stop("config response: fit_sample is missing (all or fertilised; owner R4-2)", call. = FALSE)
fs <- as.character(rp$fit_sample); nwin <- as.numeric(unlist(cfg$filters$n_window_kg_ha))
if (!identical(as.character(o$fit_sample), fs) || (fs == "fertilised" && !identical(as.numeric(o$n_window), nwin)))
  stop("rc_model_choice.rds was fitted with fit_sample = ", paste(o$fit_sample, collapse = ""), " (window ", paste(o$n_window, collapse = "-"),
       ") but config response: fit_sample = ", fs, " (window ", paste(nwin, collapse = "-"), "): rerun 03f first", call. = FALSE)
if (!"fit_sample" %in% names(rc1) || !identical(unique(rc1$fit_sample), fs)) stop("RC1_model_choice.csv has no fit_sample = ", fs, ": rerun 03f", call. = FALSE)
d <- o$data
need <- c("yield", "N", "R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "t", "wave", "X", "Y", "Xe", "Ye", o$key)
if (!all(need %in% names(d))) stop("rc_model_choice.rds data lacks ", paste(setdiff(need, names(d)), collapse = ", "), call. = FALSE)
if (anyNA(d[, setdiff(need, o$key)])) stop("rc_model_choice.rds data has missing predictors", call. = FALSE)
fert <- d$N > 0
# candidates of the pick (fix round 1 of R4-2): M5 has no N slope and is a sensitivity row only with fit_sample = fertilised
pc <- rc_pick_candidates(rp, fs)
if (!o$id %in% pc) stop("chosen model ", o$id, " is not a counterfactual candidate (", paste(pc, collapse = ", "), "): rerun 03f", call. = FALSE)
n_fit <- sum(rc_fit_rows(d, fs, nwin))
if (!identical(as.numeric(n_fit), as.numeric(o$n_fit))) stop("rc_model_choice.rds: ", o$n_fit, " plots in the fit but ", n_fit, " by the config: rerun 03f", call. = FALSE)
yrs <- sort(unique(d$wave))
if (length(yrs) != 5) stop("03f sample has ", length(yrs), " survey years, expected 5", call. = FALSE)
say("chosen model ", o$id, " (", o$label, "; tie_break_target ", tbt, "); 03f sample ", nrow(d), " plots, ", sum(fert),
    " fertilised (per year ", paste(yrs, table(d$wave[fert]), sep = ": ", collapse = ", "), "); models fitted on ", n_fit,
    " plots (fit_sample = ", fs, if (fs == "fertilised") paste0("; yield at N = 0 extrapolated below ", nwin[1], " kg N/ha"), ")")

# ---- 2. point AE of every candidate (the chosen model as fitted by 03f; the others refitted on the same fit sample) ----
# fit_one fits on the fit sample of whatever data it gets (also the bootstrap draws of M5): no 0N plot reaches a fit
# when fit_sample = fertilised (rc_train_set() stops if one would); predictions (own N and N = 0) use the full data
fit_one <- function(id, dat) rc_fit(id, rc_train_set(dat, fs, nwin), o$formula, cfg)
# round 4 task 3 (2026-12-21): every full-sample fit is saved to <interim>/fits/<id>.rds (rc_fit_cached(): reused when the
# training set, formula and settings are identical, else refitted and saved), so that 03s and later runs reuse them
fit_dir <- p(cfg$paths$interim, "fits")
train_full <- rc_train_set(d, fs, nwin)
pt <- list(); plot_ae <- list(); fit_time <- c(); san_of <- list()
for (id in cands) {
  tm <- Sys.time()
  m <- tryCatch(rc_fit_cached(id, train_full, o$formula, cfg, fit_dir, model_in = if (id == o$id) o$model else NULL)$model,
                error = function(e) { log_err("refit", id, conditionMessage(e)); NULL })
  if (is.null(m)) { say("WARNING: refit of ", id, " failed (logs/errors.csv); no sensitivity row"); next }
  san_of[[id]] <- rc_sanity(id, m)               # sdmTMB::sanity() for M2-M4; NA / "not applicable" for lm, GAM, forest
  if (identical(san_of[[id]]$sanity_ok, FALSE)) { # as in 03f: logged and shown in MA1 (sanity_ok, sanity_flags); the point estimate is kept
    log_err("refit", id, paste("sdmTMB sanity check not all ok:", san_of[[id]]$sanity_flags))
    say("WARNING: sanity() not all ok for ", id, ": ", san_of[[id]]$sanity_flags)
  }
  ae <- tryCatch(rc_plot_ae(id, m, d), error = function(e) { log_err("ae", id, conditionMessage(e)); NULL })
  if (is.null(ae) || anyNA(ae[fert])) { say("WARNING: AE of ", id, " failed or has NA (logs/errors.csv)"); if (!is.null(ae)) log_err("ae", id, "NA AE"); next }
  fit_time[[id]] <- as.numeric(difftime(Sys.time(), tm, units = "mins"))
  pt[[id]] <- wave_mean_ae(ae, d$wave)
  plot_ae[[id]] <- tibble::tibble(d[fert, o$key], wave = d$wave[fert], N = d$N[fert], model = id, ae = ae[fert])
  if (id == o$id) m_pick <- m
  bw <- pt[[id]]
  say(id, if (id == o$id) " (chosen)" else " (sensitivity)", ": AE-N ", paste(bw$wave, sprintf("%.1f", bw$estimate), collapse = ", "),
      " kg/kg (", round(fit_time[[id]], 1), " min; elapsed ", el(), " min)")
}
if (!o$id %in% names(pt)) stop("AE of the chosen model ", o$id, " failed: see logs/errors.csv", call. = FALSE)
miss_c <- setdiff(cands, names(pt))
if (length(miss_c)) say("WARNING: sensitivity rows missing for ", paste(miss_c, collapse = ", "), " (logs/errors.csv)")

# ---- 3. 95% CI of the chosen model ------------------------------------------------------------------------------------------
tc <- Sys.time()
if (o$id == "M5") {
  set.seed(cfg$seed)
  block <- spatial_blocks(d$Xe, d$Ye, cfg$rf$blocks)
  say("chosen model is the random forest: spatial-block bootstrap, ", cfg$rf$boot, " refits on ", cfg$rf$blocks, " blocks ...")
  bt <- rc_ae_boot(o$id, d, fit_one, block, cfg$rf$boot, cfg$seed,
                   on_error = function(b, msg) log_err("bootstrap", paste("refit", b), msg),
                   on_progress = function(b, B) if (b %% 10 == 0) say("refit ", b, " of ", B, "; elapsed ", el(), " min; about ",
                                                                      round(as.numeric(difftime(Sys.time(), tc, units = "mins")) / b * (B - b), 1), " min left"))
  nok <- length(unique(bt$refit))
  if (nok < 0.9 * cfg$rf$boot) stop(cfg$rf$boot - nok, " of ", cfg$rf$boot, " bootstrap refits failed: see logs/errors.csv", call. = FALSE)
  ci <- bt |> dplyr::summarise(ci_low = unname(stats::quantile(estimate, .025)), ci_high = unname(stats::quantile(estimate, .975)),
                               draws_mean = mean(estimate), n_draws = dplyr::n(), .by = wave)
  ci_method <- paste0("spatial-block bootstrap (", nok, " refits, ", cfg$rf$blocks, " k-means blocks of EA locations), 2.5/97.5 percentiles")
} else {
  set.seed(cfg$seed)
  say("parameter draws of ", o$id, ": ", ma$nsim, " draws x ", 2 * sum(fert), " predictions ...")
  A <- tryCatch(rc_ae_draws(o$id, m_pick, d, ma$nsim), error = function(e) {
    msg <- paste0("parameter draws of ", o$id, " failed: ", conditionMessage(e),
                  " (sdmTMB: a non-positive-definite joint precision, see sanity() hessian_ok; no CI without draws)")
    log_err("ci", o$id, msg); stop(msg, call. = FALSE) })
  stopifnot(identical(attr(A, "rows"), which(fert)))
  ci <- wave_draw_ci(A, d$wave[fert])
  ci_method <- paste0(ma$nsim, " parameter draws (", if (o$id == "M6") "GAM coefficients ~ MVN(coef, Vc) x lpmatrix" else if (o$id == "M1") "coefficients ~ MVN(coef, vcov)" else "sdmTMB predict(nsim), joint precision",
                      "), mean per wave per draw, 2.5/97.5 percentiles")
  rm(A)
}
t_ci <- as.numeric(difftime(Sys.time(), tc, units = "mins"))
say("CI done (", round(t_ci, 1), " min)")

# ---- 4. MA1 table ----------------------------------------------------------------------------------------------------------
lab_of <- function(id) RC_LABELS[[id]]
# what can make a model's AE-N differ between waves (review I2): read with the per-wave rows
# final fix (2026-12-21, review I2): survey year enters M1-M4 and M6 only additively (t; no N x year term), so their
# AE-N compares LEVELS and cannot show a change of the N response over time; the random forest (M5) has year among
# its covariates and could. Review I3: the draw CI of the chosen model treats plots as independent (no EA clustering).
NO_NT <- "survey year enters only additively (no N x year term), so AE-N cannot show a change of the N response over time"
MA_NOTE <- c(M1 = paste0("N x rain and N x CV terms: AE-N varies with the wave's N distribution and rainfall; ", NO_NT),
             M2 = paste0("N x rain and N x CV terms: AE-N varies with the wave's N distribution and rainfall; ", NO_NT),
             M3 = paste0("N x rain, N x CV and a spatially varying N slope: AE-N varies with N, rainfall and location; ", NO_NT),
             M4 = paste0("N x rain, N x CV and a spatially varying N slope (EA locations): AE-N varies with N, rainfall and location; ", NO_NT),
             M5 = if (fs == "fertilised") "random forest: its AE-N is biased low; benchmark only, not a candidate for the pick (fix round 1 of R4-2); AE-N can vary with every covariate, survey year included" else "random forest: AE-N can vary with every covariate, survey year included",
             M6 = paste0("no N x time, N x weather or N x location term: AE-N differs between waves only through each wave's N distribution; ", NO_NT))
# fix round 2 (review minor 2): a model without an N slope (RC_NO_SLOPE, the forest) gets its own prefix, since it does
# not extrapolate: at N = 0 it returns the yield of the lowest-N fertilised plots
fs_note <- function(id) {
  if (fs != "fertilised") return("fitted on all plots, 0N plots included; ")
  if (id %in% RC_NO_SLOPE) return(paste0("fitted on fertilised plots only (N ", nwin[1], "-", nwin[2], " kg/ha); no N slope, so no extrapolation below the lowest fitted N (",
                                         nwin[1], " kg N/ha): at N = 0 it returns the yield of the lowest-N fertilised plots; "))
  paste0("fitted on fertilised plots only (N ", nwin[1], "-", nwin[2], " kg/ha); 0N predicted by extrapolation below the lowest fitted N (", nwin[1], " kg N/ha); ")
}
CI_NOTE <- "; CI from coefficient draws that treat plots as independent (no clustering by EA): likely too narrow next to the EA-clustered intervals of the other Fig 8 methods"
ma1 <- dplyr::bind_rows(lapply(names(pt), function(id) {
  x <- tibble::as_tibble(pt[[id]]) |> dplyr::rename(plots = n) |>
    dplyr::mutate(method = M_LAB, model = id, model_label = lab_of(id), role = if (id == o$id) "main" else "sensitivity")
  if (id == o$id) dplyr::left_join(x, ci, by = "wave", relationship = "one-to-one") |> dplyr::mutate(ci_method = ci_method)
  else dplyr::mutate(x, ci_low = NA_real_, ci_high = NA_real_, draws_mean = NA_real_, n_draws = NA_integer_, ci_method = "")
})) |>
  dplyr::mutate(tie_break_target = tbt, fit_sample = fs,
                note = paste0(vapply(model, fs_note, ""), unname(MA_NOTE[model]), dplyr::if_else(role == "main" & model != "M5", CI_NOTE, "")),
                sanity_ok = vapply(model, function(id) san_of[[id]]$sanity_ok, logical(1)),
                sanity_flags = vapply(model, function(id) san_of[[id]]$sanity_flags, "")) |>
  dplyr::select(method, model, model_label, wave, estimate, ci_low, ci_high, plots, ci_method, role, tie_break_target, fit_sample, draws_mean, n_draws,
                sanity_ok, sanity_flags, note) |>
  dplyr::arrange(role != "main", model, wave == "pooled", wave)
mm <- ma1 |> dplyr::filter(role == "main")
stopifnot(nrow(mm) == length(yrs) + 1, !anyNA(mm$ci_low), !anyNA(mm$ci_high), all(mm$plots > 0))
outside <- mm |> dplyr::filter(estimate < ci_low | estimate > ci_high)
if (nrow(outside)) { msg <- paste("point estimate outside its draw interval:", paste(outside$wave, collapse = ", "))
                     log_err("ci", o$id, msg); say("WARNING: ", msg) }
tab(ma1, "MA1_model_ae")
saveRDS(dplyr::bind_rows(plot_ae), p(cfg$paths$interim, "MA1_plot_ae.rds"))

# ---- 5. causal forest ----------------------------------------------------------------------------------------------------
tf <- Sys.time()
a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
rn <- readRDS(p(cfg$paths$interim, "rain_jfm_now_plots.rds"))
dc <- rf_ae_data(a, sv, rn, cfg$rf_ae$n_max, cfg$climate$model$crs, cfg$climate$model$field_location)
dr0 <- attr(dc, "dropped"); nb_cov <- attr(dc, "dropped_cov")
for (i in seq_len(nrow(dr0))) log_err("cf_sample", dr0$wave[i], paste(dr0$plots[i], "plots out of the causal-forest sample:", dr0$reason[i]))
for (w_ in names(nb_cov)) log_err("cf_covariates", w_, paste(nb_cov[[w_]], "plots without rainfall, rainfall CV or location: out of the causal-forest sample (never filled in)"))
if (anyNA(dc$ea_id)) stop("causal-forest sample: plots without an EA id", call. = FALSE)
Xc <- cf_covariates(dc)
cl <- as.integer(factor(paste(dc$source, dc$ea_id)))
if (length(unique(dc$year)) != 5) stop("causal-forest sample has ", length(unique(dc$year)), " survey years, expected 5", call. = FALSE)
say("causal forest: ", nrow(dc), " plots (", sum(dc$N > 0), " fertilised), ", max(cl), " EA clusters, ", ma$cf_trees, " trees ...")
cf <- grf::causal_forest(Xc, Y = dc$yield, W = dc$N, clusters = cl, num.trees = ma$cf_trees, seed = cfg$seed)
cf1 <- cf_ape_by_wave(cf, dc$year, dc$N)
cal <- grf::test_calibration(cf)
t_cf <- as.numeric(difftime(Sys.time(), tf, units = "mins"))
cf1 <- tibble::as_tibble(cf1) |>
  dplyr::mutate(method = CF_LAB, model = "grf::causal_forest", model_label = "causal forest (grf), W = N rate, clusters = EA",
                ci_method = "estimate +/- 1.96 SE (grf AIPW, clusters = EA)", role = "main",
                estimand = "average partial effect: mean over fertilised plots of the local linear slope of yield on N given X (not (Y(N) - Y(0))/N, not the slope at the own rate)", trees = ma$cf_trees, clusters = max(cl)) |>
  dplyr::select(method, model, model_label, wave, estimate, ci_low, ci_high, plots, ci_method, role, se, estimand, trees, clusters)
stopifnot(nrow(cf1) == length(yrs) + 1, !anyNA(cf1$estimate), !anyNA(cf1$ci_low))
tab(cf1, "CF1_causal_forest_ae")
cate <- stats::predict(cf)$predictions
saveRDS(tibble::tibble(dc[, o$key], wave = dc$wave, N = dc$N, cate = as.numeric(cate)), p(cfg$paths$interim, "CF1_plot_cate.rds"))
say("causal forest done (", round(t_cf, 1), " min): APE ", paste(cf1$wave, sprintf("%.1f (%.1f to %.1f)", cf1$estimate, cf1$ci_low, cf1$ci_high), collapse = "; "))

# ---- 6. fit table: settings, run times, diagnostics --------------------------------------------------------------------------
pa <- dplyr::bind_rows(plot_ae)
fit_tab <- dplyr::bind_rows(
  tibble::tibble(part = "settings", model = o$id, measure = c("chosen model", "tie_break_target", "03f sample plots", "fertilised plots", "parameter draws (nsim)",
                                                              "fit_sample", "plots in the model fits", "lowest fitted N (kg/ha)"),
                 value = c(o$id, tbt, nrow(d), sum(fert), ma$nsim, fs, n_fit, min(d$N[rc_fit_rows(d, fs, nwin)]))),
  tibble::tibble(part = "run time (min)", model = names(fit_time), measure = "refit (chosen: as fitted by 03f) and point AE", value = format(round(unlist(fit_time), 2))),
  tibble::tibble(part = "run time (min)", model = o$id, measure = "CI", value = format(round(t_ci, 2))),
  dplyr::bind_rows(lapply(names(pt), function(id) {
    x <- pa[pa$model == id, ]
    tibble::tibble(part = "AE diagnostics, pooled", model = id,
                   measure = c("median AE (kg/kg)", "ratio of mean gain to mean N (kg/kg)", "share of plots with AE < 0"),
                   value = format(round(c(stats::median(x$ae), sum(x$ae * x$N) / sum(x$N), mean(x$ae < 0)), 3)))
  })),
  tibble::tibble(part = "causal forest", model = "grf::causal_forest",
                 measure = c("plots", "fertilised plots", "EA clusters", "trees", "mean.forest.prediction (estimate)", "mean.forest.prediction (SE)",
                             "differential.forest.prediction (estimate)", "differential.forest.prediction (SE)", "run time (min)"),
                 value = format(c(nrow(dc), sum(dc$N > 0), max(cl), ma$cf_trees, round(cal[1, 1], 3), round(cal[1, 2], 3), round(cal[2, 1], 3), round(cal[2, 2], 3), round(t_cf, 2)),
                                trim = TRUE)))
tab(fit_tab, "MA1c_model_ae_fit")
print(as.data.frame(ma1 |> dplyr::select(model, role, wave, estimate, ci_low, ci_high, plots)), digits = 3)
print(as.data.frame(cf1 |> dplyr::select(wave, estimate, ci_low, ci_high, plots)), digits = 3)
say("done in ", el(), " min; spatial-model counterfactual (", o$id, ") pooled ", sprintf("%.1f (%.1f to %.1f)", mm$estimate[mm$wave == "pooled"],
    mm$ci_low[mm$wave == "pooled"], mm$ci_high[mm$wave == "pooled"]), "; causal forest pooled ",
    sprintf("%.1f (%.1f to %.1f)", cf1$estimate[cf1$wave == "pooled"], cf1$ci_low[cf1$wave == "pooled"], cf1$ci_high[cf1$wave == "pooled"]))

# ------------------------------- END OF SCRIPT --------------------------------
