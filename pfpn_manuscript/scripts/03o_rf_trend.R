# ==============================================================================
# 03o_rf_trend.R - per-year trend of PFP-N from a spatial random forest
#                  (NF round 2, task 4, decision R2; owner 2026-12-20)
# ------------------------------------------------------------------------------
# Why: the main trend (03c, Model 1) is a linear model on the log scale. A random
#   forest ("many decision trees averaged": it finds non-linear effects and
#   interactions by itself) is a check that the trend does not come from the
#   functional form. A forest has no trend coefficient, so the trend is read from
#   it in two ways (owner decision 2026-12-20):
#   A (main row of Fig 4b) SHAP slope. A SHAP value splits one plot's prediction
#     into a part per covariate (they add up to the prediction minus the average
#     prediction). SHAP(year) = how much the survey year moves that plot's
#     predicted log PFP-N. Weighted mean of SHAP(year) per survey year (IHS
#     weights), least-squares slope of those 5 means on the year (each year
#     counts once, as in 03c); % per year = 100 (exp(slope) - 1).
#   B (check, personal report) prediction ratio. Every plot is predicted at each
#     survey year with its other covariates as observed; per year the log of the
#     weighted mean predicted PFP-N; slope on the year, % per year as above.
# Model
#   Sample and covariates of Model 1 (03c, tier 1, cross-sections, L4), read from
#   the fitted Model 1 object so that the plots are exactly the same:
#     log PFP-N ~ f(year, X, Y, clim, OM_used, plant_period, seed, log_seed)
#     R: ranger::ranger(x = dat[, feat], y = dat$log_pfp, num.trees = rf$trees,
#                       min.node.size = rf$min_node, case.weights = dat$w)
#   year = survey year as a number (2010 ... 2024; Model 1 has one effect per
#   round instead); X, Y = the Model 1 field location (km, district mean of the
#   EA coordinates; every round); clim = main climate index (config climate:
#   main_index), plot or district value; clim2 of Model 1 is left out (a forest
#   bends by itself, a square adds nothing); OM_used, plant_period (month code),
#   seed (local / OPV / hybrid code), log_seed = log seed rate (kg/ha). Terms come
#   from config covariates: tier1. Weights w = IHS cross-section weights / mean.
#   Fit: out-of-bag R2 (each tree tested on the plots it did not see) and
#   spatial-block cross-validation (rf$blocks k-means blocks of the locations).
#   SHAP: treeshap on rf$shap_n plots, the same number drawn in each survey year
#   (so every year's mean SHAP rests on as many plots). treeshap is path-dependent
#   TreeSHAP: it follows the trees' own splits, so when year is correlated with
#   other features (mainly X, Y: the mix of districts differs by round) part of
#   the year effect can be attributed to X, Y and the reverse. Read the SHAP slope
#   as "the part the forest gives to year", not as a causal year effect.
#   Caveats: the forest predicts plot PFP-N poorly (spatial-block CV R2 about
#   0.007, OOB R2 about 0.05, run of 2026-12-20): the trend is read from a model
#   that barely beats the mean. The bootstrap has only rf$blocks (10) blocks built
#   from 28 distinct locations (district field locations), of very uneven size
#   (31 to 2,769 plots), so its CI rests on 10 clusters.
#   95% CI: spatial-block bootstrap. The rf$blocks blocks are drawn with
#   replacement (whole blocks, all their plots), the forest is refitted
#   (rf$trees_boot trees, SHAP on rf$shap_n_boot plots, same number per year, to
#   keep each refit affordable) and both trends recomputed; 2.5 and 97.5
#   percentiles of rf$boot refits. The refits run on rf$workers R processes in
#   parallel (seed cfg$seed + refit number in each, so the result does not
#   depend on the number of workers).
#   Test runs: Sys.setenv(PFPN_RF_BOOT = "14") runs only 14 refits (one batch)
#   and writes the tables to logs/03o_test/ instead of tables/ (the C7 tables
#   are left as they are); Sys.unsetenv("PFPN_RF_BOOT") afterwards.
# Reads   pfpn_manuscript/interim/controlled_models.rds (03c; Model 1 "log_pfp tier 1" and its data),
#         pfpn_manuscript/tables/C0_sample_controlled.csv (03c; plot count check)
# Writes  pfpn_manuscript/tables/C7_rf_trend.csv         method (shap_year = A, prediction_ratio = B),
#                                                        estimate, ci_low, ci_high (% per year), n_plots, n_boot, blocks
#         pfpn_manuscript/tables/C7b_rf_fit.csv          OOB and spatial-block CV fit, settings, run time
#         pfpn_manuscript/tables/C7c_rf_year_effects.csv per survey year: mean SHAP(year) and log mean prediction, with CI
#         pfpn_manuscript/tables/C7d_rf_boot_draws.csv   every bootstrap refit (% per year, A and B)
#         logs/errors.csv (failed refits), logs/run_log.txt; test run (PFPN_RF_BOOT): the four tables in logs/03o_test/
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03o_rf_trend.R")   (after 03c; see config rf and run_all.R for the time)
#         or Sys.setenv(PFPN_ONLY = "03o"); source("pfpn_manuscript/scripts/run_all.R")
# Needs   install.packages(c("ranger", "treeshap", "sdmTMB", "dplyr", "readr", "here", "yaml", "tibble"))
#         (sdmTMB only so that readRDS can read the 03c model objects)
#         base packages: stats, utils, parallel
# ==============================================================================

rm(list = ls())

pkgs <- c("ranger", "treeshap", "sdmTMB", "dplyr", "readr", "here", "yaml", "tibble", "parallel")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), spatial_blocks(), block_boot_rows(), year_trend(), pred_ratio_trend()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
# test run (PFPN_RF_BOOT set): fewer refits, tables to logs/03o_test/ so that the C7 tables are not replaced
boot_env <- Sys.getenv("PFPN_RF_BOOT", "")
out_dir <- if (nzchar(boot_env)) p("logs", "03o_test") else p(cfg$paths$tables)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
tab <- function(x, f) readr::write_csv(x, file.path(out_dir, paste0(f, ".csv")))
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03o_rf_trend] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "03o_rf_trend.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
set.seed(cfg$seed)
t0 <- Sys.time()
el <- function() as.numeric(difftime(Sys.time(), t0, units = "mins"))
rf <- cfg$rf
need <- c("trees", "min_node", "blocks", "boot", "shap_n", "shap_n_boot", "trees_boot", "workers")
if (!all(need %in% names(rf))) stop("config rf: missing ", paste(setdiff(need, names(rf)), collapse = ", "), call. = FALSE)

# ---- data: the Model 1 sample of 03c -------------------------------------------------------------------------
cm <- readRDS(p(cfg$paths$interim, "controlled_models.rds"))
if (!"log_pfp tier 1" %in% names(cm$m1)) stop("controlled_models.rds has no 'log_pfp tier 1' model: re-run 03c", call. = FALSE)
d <- as.data.frame(cm$m1[["log_pfp tier 1"]]$data); rm(cm); invisible(gc())
c0 <- readr::read_csv(p(cfg$paths$tables, "C0_sample_controlled.csv"), show_col_types = FALSE) |>
  dplyr::filter(sample == "tier 1 controls complete")
if (nrow(d) != sum(c0$plots)) stop("Model 1 data has ", nrow(d), " plots, C0_sample_controlled.csv says ", sum(c0$plots), ": re-run 03c", call. = FALSE)
t1 <- unlist(cfg$covariates$tier1)
ctrl <- setdiff(t1, "clim2")                       # the square of the climate index: not needed in a forest
feat <- c("year", "X", "Y", ctrl)
d$year <- as.numeric(d$wave)
stopifnot(all(c(feat, "log_pfp", "w", "wave") %in% names(d)))
# factors and logicals as integer codes (treeshap needs numbers): plant_period in month order, seed local < OPV < hybrid
for (v in ctrl) if (is.factor(d[[v]]) || is.logical(d[[v]])) d[[v]] <- as.integer(d[[v]])
x <- d[, feat]; y <- d$log_pfp; w <- d$w
if (anyNA(x) || anyNA(y) || anyNA(w)) stop("missing values in the Model 1 sample (03c drops them; re-run 03c)", call. = FALSE)
yrs <- sort(unique(d$year))
say(nrow(d), " plots (", paste(yrs, table(d$year), sep = ": ", collapse = ", "), "); features: ", paste(feat, collapse = ", "))
block <- spatial_blocks(d$X, d$Y, rf$blocks)
say(length(unique(paste(d$X, d$Y))), " distinct locations in ", rf$blocks, " k-means blocks (plots per block: ",
    paste(as.integer(table(block)), collapse = ", "), ")")

# ---- one fit: forest, SHAP trend (A), prediction-ratio trend (B) ------------------------------------------------
# rows = the plots used (with repeats in a bootstrap draw); seed = the refit's own seed
# trees, shap_n: forest size and SHAP plots (same number per survey year, strat_year_sample)
fit_one <- function(rows, seed, threads = 1, trees = rf$trees, shap_n = rf$shap_n) {
  set.seed(seed)
  xr <- x[rows, , drop = FALSE]; yr <- y[rows]; wr <- w[rows]
  m <- ranger::ranger(x = xr, y = yr, num.trees = trees, min.node.size = rf$min_node, case.weights = wr,
                      seed = seed, num.threads = threads)
  s <- strat_year_sample(xr$year, shap_n)
  uni <- treeshap::ranger.unify(m, xr)
  sh <- treeshap::treeshap(uni, xr[s, , drop = FALSE], verbose = FALSE)$shaps
  a <- year_trend(sh$year, xr$year[s], wr[s])
  pm <- vapply(yrs, function(yy) { z <- xr; z$year <- yy; stats::predict(m, z, num.threads = threads)$predictions }, numeric(nrow(xr)))
  b <- pred_ratio_trend(pm, yrs, wr)
  list(m = m, a = a, b = b, shap = sh, s = s)
}

# ---- main fit -----------------------------------------------------------------------------------------------------
say("main fit (", rf$trees, " trees, SHAP on ", rf$shap_n, " plots) ...")
tm <- Sys.time()
main <- fit_one(seq_len(nrow(d)), cfg$seed, threads = max(1, rf$workers))
t_main <- as.numeric(difftime(Sys.time(), tm, units = "mins"))
say("main fit done in ", round(t_main, 1), " min: OOB R2 ", round(main$m$r.squared, 3),
    "; trend A (SHAP) ", sprintf("%+.2f", main$a$pct), " %/yr; trend B (prediction ratio) ", sprintf("%+.2f", main$b$pct), " %/yr")
# spatial-block cross-validation: each block predicted by a forest fitted on the other blocks
cvp <- rep(NA_real_, nrow(d))
for (k in sort(unique(block))) {
  tr <- block != k
  mk <- ranger::ranger(x = x[tr, ], y = y[tr], num.trees = rf$trees, min.node.size = rf$min_node, case.weights = w[tr],
                       seed = cfg$seed, num.threads = max(1, rf$workers))
  cvp[!tr] <- stats::predict(mk, x[!tr, ], num.threads = max(1, rf$workers))$predictions
}
r2 <- function(o, pr) 1 - sum((o - pr)^2) / sum((o - mean(o))^2)
fit_tab <- tibble::tibble(
  measure = c("OOB R2", "OOB RMSE (log PFP-N)", "spatial-block CV R2", "spatial-block CV RMSE (log PFP-N)"),
  value = c(main$m$r.squared, sqrt(main$m$prediction.error), r2(y, cvp), sqrt(mean((y - cvp)^2))))
say("spatial-block CV R2 ", round(r2(y, cvp), 3), " (", round(el(), 1), " min)")

# ---- spatial-block bootstrap ----------------------------------------------------------------------------------------
B <- rf$boot
if (nzchar(boot_env)) {
  B <- suppressWarnings(as.integer(boot_env))
  if (is.na(B) || B < 2) stop("PFPN_RF_BOOT = '", boot_env, "' is not a whole number >= 2", call. = FALSE)
  say("TEST RUN: PFPN_RF_BOOT = ", B, " refits instead of config rf: boot = ", rf$boot, "; tables go to ", out_dir)
}
nw <- max(1, min(rf$workers, B))
say("bootstrap: ", B, " refits on ", nw, " parallel workers (whole spatial blocks drawn with replacement; ",
    rf$trees_boot, " trees, SHAP on ", rf$shap_n_boot, " plots per refit)")
draw_rows <- lapply(seq_len(B), function(b) { set.seed(cfg$seed + b); block_boot_rows(block) })
# the workers get a small environment with only what a refit needs (not the main forest or the models of 03c)
wenv <- new.env(parent = globalenv())
for (v in c("x", "y", "w", "yrs", "rf", "cfg", "draw_rows")) assign(v, get(v), envir = wenv)
for (f in c("fit_one", "year_trend", "pred_ratio_trend", "strat_year_sample")) { fn <- get(f); environment(fn) <- wenv; assign(f, fn, envir = wenv) }
boot_one <- function(b) {
  tryCatch({
    f <- fit_one(draw_rows[[b]], cfg$seed + b, threads = 1, trees = rf$trees_boot, shap_n = rf$shap_n_boot)
    list(b = b, ok = TRUE, a = f$a$pct, b_pct = f$b$pct, a_year = f$a$by_year$mean, b_year = f$b$by_year$log_mean, n = length(draw_rows[[b]]), err = "")
  }, error = function(e) list(b = b, ok = FALSE, a = NA_real_, b_pct = NA_real_, a_year = rep(NA_real_, length(yrs)),
                              b_year = rep(NA_real_, length(yrs)), n = length(draw_rows[[b]]), err = conditionMessage(e)))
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
bad <- Filter(function(r) !r$ok, bt)
for (r in bad) log_err("rf_bootstrap", paste("refit", r$b), r$err)
if (length(bad) > 0) say("WARNING: ", length(bad), " of ", B, " refits failed (logs/errors.csv); CIs use the ", B - length(bad), " others")
okb <- Filter(function(r) r$ok, bt)
if (length(okb) < 0.9 * B) stop(length(bad), " of ", B, " bootstrap refits failed: see logs/errors.csv", call. = FALSE)
dr <- tibble::tibble(refit = vapply(okb, `[[`, numeric(1), "b"), plots = vapply(okb, `[[`, numeric(1), "n"),
                     shap_year_pct = vapply(okb, `[[`, numeric(1), "a"), prediction_ratio_pct = vapply(okb, `[[`, numeric(1), "b_pct"))
q <- function(v, pr) unname(stats::quantile(v, pr, na.rm = TRUE))

# ---- tables -----------------------------------------------------------------------------------------------------------
c7 <- tibble::tibble(method = c("shap_year", "prediction_ratio"),
                     estimate = c(main$a$pct, main$b$pct),
                     ci_low = c(q(dr$shap_year_pct, .025), q(dr$prediction_ratio_pct, .025)),
                     ci_high = c(q(dr$shap_year_pct, .975), q(dr$prediction_ratio_pct, .975)),
                     n_plots = nrow(d), n_boot = nrow(dr), blocks = rf$blocks)
tab(c7, "C7_rf_trend")
fit_tab <- dplyr::bind_rows(fit_tab, tibble::tibble(
  measure = c("plots", "distinct locations", "trees", "min node size", "SHAP plots (main fit)", "trees per bootstrap refit",
              "SHAP plots per bootstrap refit", "blocks", "bootstrap refits requested", "bootstrap refits used", "parallel workers",
              "main fit (min)", "bootstrap (min)", "whole script (min)"),
  value = c(nrow(d), length(unique(paste(d$X, d$Y))), rf$trees, rf$min_node, length(main$s), rf$trees_boot, rf$shap_n_boot,
            rf$blocks, B, nrow(dr), nw, t_main, as.numeric(difftime(Sys.time(), tb0, units = "mins")), el())))
tab(fit_tab, "C7b_rf_fit")
ay <- do.call(rbind, lapply(okb, `[[`, "a_year")); by <- do.call(rbind, lapply(okb, `[[`, "b_year"))
ye <- tibble::tibble(year = yrs,
                     shap_year_mean = main$a$by_year$mean, shap_low = apply(ay, 2, q, .025), shap_high = apply(ay, 2, q, .975),
                     pred_log_mean = main$b$by_year$log_mean, pred_low = apply(by, 2, q, .025), pred_high = apply(by, 2, q, .975),
                     shap_plots = as.integer(table(factor(x$year[main$s], levels = yrs))))
tab(ye, "C7c_rf_year_effects")
tab(dr, "C7d_rf_boot_draws")
print(as.data.frame(c7))
say("done in ", round(el(), 1), " min: A ", sprintf("%+.2f (%+.2f to %+.2f)", c7$estimate[1], c7$ci_low[1], c7$ci_high[1]),
    " %/yr; B ", sprintf("%+.2f (%+.2f to %+.2f)", c7$estimate[2], c7$ci_low[2], c7$ci_high[2]), " %/yr")

# ------------------------------- END OF SCRIPT --------------------------------
