# ==============================================================================
# 03v_curve_forms.R - which functional form for maize yield ~ N rate?
#                     (owner question 2026-12-23: SR6 should not use a quadratic)
# ------------------------------------------------------------------------------
# What it does
#   Compares seven shapes B(N) of the yield response to N, each on two scales, with the same covariates, plots and
#   spatial folds (03f sample: IHS cross-sections, unfertilised and fertilised sole maize; blocks of 03f):
#     quadratic N + N^2 | exponential (Mitscherlich) 1 - exp(-N/k) | hyperbola N/(N + k) | linear-plateau min(N, k)/k |
#     square root sqrt(N) + N | power N^k | linear N
#     scale "kg": yield ~ B + B x R + B x CV + covariates + s(Xe, Ye)       (additive, a true Mitscherlich in kg/ha)
#     scale "log": log(yield) ~ the same                                  (multiplicative; curves back-transformed, smearing)
#     R: mgcv::bam(yield ~ B1 + BR1 + BC1 + R + R2 + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + region + s(Xe, Ye, k = 60))
#   k is chosen INSIDE every training fold (highest likelihood on a grid), so the CV error is honest; the table also gives
#   k on all plots and whether it sits at the end of its grid (k_at_edge: the data do not show where the curve flattens).
#   Criteria: CV RMSE of yield (kg/ha) on all plots and on fertilised plots, then the shape: does the average curve fall
#   anywhere between 0 and 300 kg N/ha (falls = TRUE is not credible at these rates)?
# Reads   interim/rc_model_choice.rds, rc_cv.rds (03f); params/config.yml (curve_forms:)
# Writes  tables/RV16_curve_forms.csv (one row per scale x form), RV16_curve_forms_curves.csv (average curve, 0-300 kg N/ha)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03v_curve_forms.R")       (about 1-2 minutes on 7 workers; needs 03f)
# Needs   install.packages(c("here", "yaml", "dplyr", "readr", "mgcv")); base packages: stats, parallel
# ==============================================================================
rm(list = ls())
pkgs <- c("here", "yaml", "dplyr", "readr", "mgcv")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg(); cf <- cfg$curve_forms
if (is.null(cf)) stop("config curve_forms: missing", call. = FALSE)
p <- function(...) here::here(...)
d <- readRDS(p(cfg$paths$interim, "rc_model_choice.rds"))$data
cc <- readRDS(p(cfg$paths$interim, "rc_cv.rds"))
stopifnot(nrow(cc$rows) == nrow(d), identical(as.character(cc$rows$plot_id), as.character(d$plot_id)))
d$block <- cc$block; d$log_yield <- log(d$yield)
d <- as.data.frame(d)[, c("yield", "log_yield", "N", "R", "R2", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "t", "region", "Xe", "Ye", "block")]
BF <- list(quadratic = function(N, k) cbind(N / 100, (N / 100)^2), `exponential (Mitscherlich)` = function(N, k) cbind(1 - exp(-N / k)),
           hyperbola = function(N, k) cbind(N / (N + k)), `linear-plateau` = function(N, k) cbind(pmin(N, k) / k),
           `square root` = function(N, k) cbind(sqrt(N / 100), N / 100), power = function(N, k) cbind((N / 100)^k), linear = function(N, k) cbind(N / 100))
KG <- list(quadratic = NA, `exponential (Mitscherlich)` = c(20, 30, 40, 60, 80, 100, 130, 170, 230, 300, 400, 600), hyperbola = c(20, 40, 70, 100, 150, 220, 300, 450, 700, 1000),
           `linear-plateau` = c(40, 60, 80, 100, 120, 140, 160, 180, 200, 230, 260), `square root` = NA, power = seq(0.2, 1.2, 0.1), linear = NA)
one <- function(j) {
  mk <- function(x, k) { b <- BF[[j$f]](x$N, k); for (i in seq_len(ncol(b))) { x[[paste0("B", i)]] <- b[, i]; x[[paste0("BR", i)]] <- b[, i] * x$R; x[[paste0("BC", i)]] <- b[, i] * x$CV }; x }
  nb <- ncol(BF[[j$f]](1:2, 50)); y <- if (j$s == "kg") "yield" else "log_yield"
  f0 <- paste(y, "~", paste0(c("B", "BR", "BC"), rep(seq_len(nb), each = 3), collapse = " + "), "+ R + R2 + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + region")
  best_k <- function(x) { g <- KG[[j$f]]; if (length(g) == 1) return(g); g[which.max(vapply(g, function(k) as.numeric(stats::logLik(stats::lm(stats::as.formula(f0), mk(x, k)))), 0))] }
  fit <- function(x, k) mgcv::bam(stats::as.formula(paste0(f0, " + s(Xe, Ye, k = ", k_xy, ")")), data = mk(x, k), method = "fREML", discrete = TRUE)
  pred <- function(m, x, k) { v <- as.numeric(stats::predict(m, mk(x, k))); if (j$s == "log") exp(v) * mean(exp(stats::residuals(m))) else v }
  P <- numeric(nrow(d))
  for (b in sort(unique(d$block))) { tr <- d[d$block != b, ]; k <- best_k(tr); P[d$block == b] <- pred(fit(tr, k), d[d$block == b, ], k) }
  k <- best_k(d); m <- fit(d, k); N <- seq(0, 300, 10); g <- d[rep(1, length(N)), ]; g$N <- N
  for (v in c("R", "CV", "R2", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "t")) g[[v]] <- mean(d[[v]])
  cu <- pred(m, g, k); rm_ <- function(i) sqrt(mean((d$yield[i] - P[i])^2))
  list(tab = data.frame(scale = j$s, form = j$f, k = k, k_at_edge = length(KG[[j$f]]) > 1 && k %in% range(KG[[j$f]]), rmse = rm_(TRUE), rmse_fertilised = rm_(d$N > 0), rmse_0N = rm_(d$N == 0),
                        bias_0N = mean((P - d$yield)[d$N == 0]), cv_r2 = 1 - sum((d$yield - P)^2) / sum((d$yield - mean(d$yield))^2),
                        AIC_yield_scale = stats::AIC(m) + if (j$s == "log") 2 * sum(d$log_yield) else 0, falls = any(diff(cu) < 0), N_at_max = N[which.max(cu)], plots = nrow(d)),
       cur = data.frame(scale = j$s, form = j$f, N = N, yield = cu))
}
jobs <- unlist(lapply(names(BF), function(f) lapply(c("kg", "log"), function(s) list(f = f, s = s))), recursive = FALSE)
k_xy <- as.integer(cf$k_xy)
wenv <- new.env(parent = globalenv()); for (v in c("d", "BF", "KG", "k_xy")) assign(v, get(v), envir = wenv)
environment(one) <- wenv
cl <- parallel::makePSOCKcluster(max(1, min(cf$workers, parallel::detectCores() - 2)))
res <- tryCatch(parallel::parLapplyLB(cl, jobs, one, chunk.size = 1), finally = parallel::stopCluster(cl))
tb <- dplyr::bind_rows(lapply(res, `[[`, "tab")) |> dplyr::arrange(rmse) |> dplyr::mutate(rmse_vs_best_pct = 100 * (rmse / min(rmse) - 1), .after = rmse)
readr::write_csv(tb, p(cfg$paths$tables, "RV16_curve_forms.csv"))
readr::write_csv(dplyr::bind_rows(lapply(res, `[[`, "cur")), p(cfg$paths$tables, "RV16_curve_forms_curves.csv"))
options(width = 200); print(tb, digits = 5)
# ------------------------------- END OF SCRIPT --------------------------------
