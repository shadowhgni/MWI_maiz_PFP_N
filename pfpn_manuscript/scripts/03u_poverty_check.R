# ==============================================================================
# 03u_poverty_check.R - does a household poverty (wealth) index improve the yield
#                       and PFP-N models? (owner question 2026-12-23; a CHECK, the
#                       main models are unchanged)
# ------------------------------------------------------------------------------
# What it does
#   Three household wealth measures, each standardised WITHIN survey wave (mean 0, SD 1 over the households of the
#   sample), so waves with different prices and lists are comparable and no poverty line is needed:
#     cons_z     log real consumption per person (World Bank consumption aggregate of each round; food included)
#     nonfood_z  the same without food (food consumption includes the maize the household grew itself)
#     asset_z    asset index: first principal component of owning (yes/no) the durable goods asked in every wave
#                (module L, codes in config poverty_check: asset_codes), items owned by 1-99% of the households
#   CAUTION: consumption is measured after the harvest and includes own maize, so a link with yield runs both ways
#   (reverse causality). The asset index is the cleaner measure: most durables were bought before the season.
#   A. Explanatory power: the V1 mixed model of 03t (Fig. 5 sample: IHS cross-sections, L4), with and without each
#      measure, on the SAME plots:
#        lme4::lmer(log_pfp ~ log_nrate + R + CV + seed_OPV + seed_hybrid + OM_used + log_area + asset_z +
#                   (1 | wave) + (1 | adm2) + (1 | ea_w) + (1 | hh_w))
#      R2 marginal / conditional (Nakagawa), AIC (ML), likelihood-ratio test, % change of PFP-N (= of yield at a given
#      N rate) per 1 SD of wealth, household variance; and wealth x log N (does the response to N change?).
#      Also the official poverty status of the World Bank file, `poor` (consumption per person below the national
#      poverty line; 2013-2024, the 2010 file has no poverty status), in A and B, on the plots of those waves.
#   B. Predictive power: 10-block spatial cross-validation (blocks of 03f), fertilised plots, same plots and folds with
#      and without wealth, for three model types of 03f: M1 linear with regions, M6 geo-additive (here fitted with
#      mgcv::bam, fREML, for speed; both sides of the comparison use it) and M5 random forest. Outcomes: yield (kg/ha)
#      and log PFP-N. Gain = change in RMSE per block (paired), with the 95% t interval over the 10 blocks.
# Reads   interim/analysis_plots.rds, survey_covariates.rds, rain_jfm_now_plots.rds, rc_model_choice.rds (03f: data and
#         covariates), rc_cv.rds (03f: blocks); LSMS zips (config poverty_check: waves), read from a temporary copy
# Writes  tables/RV15_poverty_explain.csv, RV15_poverty_predict.csv, RV15_poverty_coverage.csv, RV15_asset_weights.csv
#         (aggregates only, no household IDs)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03u_poverty_check.R")      (a few minutes on 8 workers; needs 03f)
# Needs   install.packages(c("here", "yaml", "dplyr", "tibble", "readr", "haven", "lme4", "mgcv", "ranger", "performance", "rlang"))
#         base packages: stats, utils, parallel. OneDrive running (the LSMS zips are outside the project folder)
# ==============================================================================
rm(list = ls())
pkgs <- c("here", "yaml", "dplyr", "tibble", "readr", "haven", "lme4", "mgcv", "ranger", "performance", "rlang")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()
pc  <- cfg$poverty_check
if (is.null(pc)) stop("config poverty_check: missing", call. = FALSE)
p   <- function(...) here::here(...)
t0  <- Sys.time()
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ..., "  [", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min]")
set.seed(cfg$seed)
key <- c("source", "hhid", "plot_id")

# ---- 1. household wealth per wave, read from the original zips (temporary copy, raw data untouched) ----------------
tmp <- file.path(tempdir(), "poverty"); dir.create(tmp, showWarnings = FALSE)
rd <- function(zip, f, w) {
  if (!file.exists(zip)) stop("LSMS zip not found: ", zip, " (config poverty_check: zip_dir)", call. = FALSE)
  as.data.frame(haven::zap_labels(haven::read_dta(utils::unzip(zip, files = f, exdir = file.path(tmp, w), junkpaths = TRUE))))
}
read_wave <- function(w) {
  s <- pc$waves[[as.character(w)]]; zip <- p(pc$zip_dir, s$zip)
  co <- rd(zip, s$consumption, w); du <- rd(zip, s$durables, w)
  id <- s$id
  if (!is.null(s$roster)) {                                    # household size not in the 2010 file: count members
    ro <- rd(zip, s$roster, w); co$hhsize <- as.numeric(table(ro[[id]])[as.character(co[[id]])])
  }
  poor <- if ("poor" %in% names(co)) as.numeric(co$poor > 0) else NA_real_
  h <- tibble::tibble(wave = w, hhid = as.character(co[[id]]), cons_pc = co$rexpagg / co$hhsize,
                      nonfood_pc = (co$rexpagg - co$rexp_cat011) / co$hhsize, poor = poor)
  stopifnot(!anyDuplicated(h$hhid), all(c("hh_l01", "hh_l02") %in% names(du)))
  du <- du[du$hh_l02 %in% unlist(pc$asset_codes) & du$hh_l01 %in% 1:2, ]
  own <- tapply(du$hh_l01 == 1, list(as.character(du[[id]]), factor(du$hh_l02, unlist(pc$asset_codes))), max)
  own <- as.data.frame(own); names(own) <- paste0("a", names(own)); own$hhid <- rownames(own)
  dplyr::left_join(h, own, by = "hhid", relationship = "one-to-one")
}
waves <- as.integer(names(pc$waves))
hh <- dplyr::bind_rows(lapply(waves, read_wave))
say("household wealth read: ", nrow(hh), " households, waves ", paste(waves, collapse = ", "))

# ---- 2. join to the plots ----------------------------------------------------------------------------------------------
mc <- readRDS(p(cfg$paths$interim, "rc_model_choice.rds"))
d  <- mc$data                                                  # the 03f table: every covariate, fit = fertilised, 10-300 kg N/ha
cc <- readRDS(p(cfg$paths$interim, "rc_cv.rds"))
stopifnot(nrow(cc$rows) == nrow(d), identical(as.character(cc$rows$plot_id), as.character(d$plot_id)))
d$block <- cc$block
d <- d[d$fit, ]
n0 <- nrow(d)
d <- dplyr::left_join(d, hh, by = c("wave", "hhid"), relationship = "many-to-one")
ac <- paste0("a", unlist(pc$asset_codes))
u  <- dplyr::distinct(d, wave, hhid, .keep_all = TRUE)
u  <- u[stats::complete.cases(u[, c("cons_pc", "nonfood_pc", ac)]) & u$cons_pc > 0 & u$nonfood_pc > 0, ]
share <- colMeans(u[, ac]); keep <- names(share)[share >= 0.01 & share <= 0.99]
pca <- stats::prcomp(u[, keep], center = TRUE, scale. = TRUE)
sg <- sign(sum(pca$rotation[, 1]))                             # more items owned = higher index
u$asset <- sg * pca$x[, 1]
zs <- function(x) (x - mean(x)) / stats::sd(x)
u <- u |> dplyr::mutate(cons_z = zs(log(cons_pc)), nonfood_z = zs(log(nonfood_pc)), asset_z = zs(asset), .by = wave)
d <- dplyr::left_join(d, u[, c("wave", "hhid", "cons_z", "nonfood_z", "asset_z")], by = c("wave", "hhid"), relationship = "many-to-one")
cover <- d |> dplyr::summarise(plots = dplyr::n(), with_wealth = sum(!is.na(asset_z)), households = dplyr::n_distinct(hhid[!is.na(asset_z)]),
                               poor_pct = 100 * mean(poor, na.rm = TRUE), .by = wave) |> dplyr::arrange(wave)
readr::write_csv(cover, p(cfg$paths$tables, "RV15_poverty_coverage.csv"))
readr::write_csv(tibble::tibble(code = sub("a", "", keep), item = unlist(pc$asset_names)[sub("a", "", keep)], owned_pct = 100 * share[keep],
                                weight_pc1 = sg * pca$rotation[, 1], pc1_variance_pct = 100 * pca$sdev[1]^2 / sum(pca$sdev^2)),
                 p(cfg$paths$tables, "RV15_asset_weights.csv"))
print(as.data.frame(cover))
if (any(cover$with_wealth < 0.95 * cover$plots)) stop("a wave has wealth for < 95% of its plots: check the household key", call. = FALSE)
d <- d[!is.na(d$asset_z), ]
d <- dplyr::mutate(d, log_nrate = log(N), ea_w = paste(source, ea_id), hh_w = paste(source, hhid), region = factor(region))
say("sample: ", nrow(d), " of ", n0, " plots; correlations asset-consumption ", round(stats::cor(d$asset_z, d$cons_z), 2),
    ", asset-log N ", round(stats::cor(d$asset_z, d$log_nrate), 2), ", consumption-log N ", round(stats::cor(d$cons_z, d$log_nrate), 2))

# ---- 3. all fits as one job list on parallel workers ---------------------------------------------------------------------
base <- "log_nrate + R + CV + seed_OPV + seed_hybrid + OM_used + log_area"
re   <- "(1 | wave) + (1 | adm2) + (1 | ea_w) + (1 | hh_w)"
W    <- c("cons_z", "nonfood_z", "asset_z")
ex <- list(c("base", "", "all"), c("cons_z", "cons_z", "all"), c("nonfood_z", "nonfood_z", "all"), c("asset_z", "asset_z", "all"),
           c("asset_z x log N", "asset_z * log_nrate", "all"), c("cons_z x log N", "cons_z * log_nrate", "all"),
           c("base (waves with poverty status)", "", "poor"), c("poor", "poor", "poor"))
cvw <- data.frame(w = c("none", W, "none", "poor"), smp = c(rep("all waves", 4), rep("2013-2024", 2)))
jobs <- c(lapply(ex, function(e) list(kind = "explain", name = e[1], add = e[2], smp = e[3])),
          unlist(lapply(sort(unique(d$block)), function(b) unlist(lapply(c("yield", "log_pfp"), function(y)
            lapply(seq_len(nrow(cvw)), function(i) list(kind = "cv", b = b, y = y, w = cvw$w[i], smp = cvw$smp[i]))), recursive = FALSE)), recursive = FALSE))
gk <- cfg$response$gam; rfs <- cfg$weather_retest
one <- function(j) {
  if (j$kind == "explain") {
    x <- if (j$smp == "poor") d[!is.na(d$poor), ] else d
    f <- paste("log_pfp ~", base, if (nzchar(j$add)) paste("+", j$add) else "", "+", re)
    m <- lme4::lmer(stats::as.formula(f), data = x, REML = TRUE); ml <- stats::update(m, REML = FALSE)
    r <- performance::r2_nakagawa(m, tolerance = 0); v <- as.data.frame(lme4::VarCorr(m))
    b <- lme4::fixef(m); s <- sqrt(diag(as.matrix(stats::vcov(m))))
    tk <- if (!nzchar(j$add)) NA_character_ else if (grepl("*", j$add, fixed = TRUE)) grep(":", names(b), value = TRUE) else j$add
    return(data.frame(model = j$name, sample = j$smp, plots = nrow(x), term = tk, estimate = unname(b[tk]), se = unname(s[tk]),
                      R2_marginal = as.numeric(r$R2_marginal), R2_conditional = as.numeric(r$R2_conditional), logLik_ml = as.numeric(stats::logLik(ml)),
                      AIC_ml = stats::AIC(ml), var_household = v$vcov[v$grp == "hh_w"], var_total_random = sum(v$vcov), elasticity_N = 1 + unname(b["log_nrate"])))
  }
  x <- if (j$smp == "2013-2024") d[!is.na(d$poor), ] else d
  tr <- x[x$block != j$b, ]; te <- x[x$block == j$b, ]; out <- list(); w <- j$w
  {
    a1 <- if (w == "none") "" else paste("+", w); as_ <- if (w == "none") "" else if (w == "poor") "+ poor" else sprintf("+ s(%s, k = 5)", w)
    ff <- list(M1 = paste(j$y, "~ N + N2 + R + R2 + CV + NR + NCV + seed_OPV + seed_hybrid + OM_used + log_area + t + region", a1),
               M6 = sprintf("%s ~ s(N, k = %d) + s(R, k = %d) + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + s(Xe, Ye, k = %d) %s", j$y,
                            as.integer(gk$k_N), as.integer(gk$k_R), as.integer(gk$k_xy), as_),
               M5 = paste(j$y, "~ N + R + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + Xe + Ye", a1))
    pr <- list(M1 = stats::predict(stats::lm(stats::as.formula(ff$M1), tr), te),
               M6 = as.numeric(stats::predict(mgcv::bam(stats::as.formula(ff$M6), data = tr, method = "fREML", discrete = TRUE), te)),
               M5 = stats::predict(ranger::ranger(stats::as.formula(ff$M5), tr, num.trees = rfs$rf_trees, min.node.size = rfs$rf_min_node,
                                                  seed = cfg$seed, num.threads = 1), te)$predictions)
    for (id in names(pr)) out[[length(out) + 1]] <- data.frame(sample = j$smp, outcome = j$y, block = j$b, wealth = w, model = id, n = nrow(te),
      sse = sum((te[[j$y]] - pr[[id]])^2), sst = sum((te[[j$y]] - mean(x[[j$y]]))^2))
  }
  do.call(rbind, out)
}
nw <- max(1, min(pc$workers, parallel::detectCores() - 2, length(jobs)))
wenv <- new.env(parent = globalenv())
for (v in c("d", "base", "re", "W", "gk", "rfs", "cfg")) assign(v, get(v), envir = wenv)
environment(one) <- wenv
cl <- parallel::makePSOCKcluster(nw)
res <- tryCatch(parallel::parLapplyLB(cl, jobs, one, chunk.size = 1), finally = parallel::stopCluster(cl))
say(length(jobs), " jobs done on ", nw, " workers")
kind <- vapply(jobs, `[[`, "", "kind")

# ---- 4. tables ---------------------------------------------------------------------------------------------------------------
E <- dplyr::bind_rows(res[kind == "explain"])
ref <- c("cons_z" = "base", "nonfood_z" = "base", "asset_z" = "base", "asset_z x log N" = "asset_z", "cons_z x log N" = "cons_z",
         "poor" = "base (waves with poverty status)")
i <- match(ref[E$model], E$model)
E <- E |> dplyr::mutate(pct_effect = 100 * (exp(estimate) - 1), pct_low = 100 * (exp(estimate - 1.96 * se) - 1), pct_high = 100 * (exp(estimate + 1.96 * se) - 1),
                        compared_with = unname(ref[model]), dR2_marginal = R2_marginal - R2_marginal[i], dR2_conditional = R2_conditional - R2_conditional[i],
                        dAIC = AIC_ml - AIC_ml[i], lr_chisq = 2 * (logLik_ml - logLik_ml[i]), lr_p = stats::pchisq(lr_chisq, 1, lower.tail = FALSE),
                        household_var_change_pct = 100 * (var_household / var_household[i] - 1))
readr::write_csv(E, p(cfg$paths$tables, "RV15_poverty_explain.csv"))
P <- dplyr::bind_rows(res[kind == "cv"]) |> dplyr::mutate(rmse = sqrt(sse / n))
P0 <- P[P$wealth == "none", c("sample", "outcome", "block", "model", "rmse")]; names(P0)[5] <- "rmse0"
Q <- dplyr::left_join(P, P0, by = c("sample", "outcome", "block", "model"), relationship = "many-to-one") |>
  dplyr::summarise(plots = sum(n), blocks = dplyr::n(), rmse_pooled = sqrt(sum(sse) / sum(n)), cv_r2 = 1 - sum(sse) / sum(sst),
                   d_rmse_pct = 100 * mean(rmse / rmse0 - 1), se_ = 100 * stats::sd(rmse / rmse0 - 1) / sqrt(dplyr::n()), blocks_better = sum(rmse < rmse0),
                   .by = c(sample, outcome, model, wealth)) |>
  dplyr::mutate(d_low = d_rmse_pct - stats::qt(.975, blocks - 1) * se_, d_high = d_rmse_pct + stats::qt(.975, blocks - 1) * se_,
                d_cv_r2 = cv_r2 - cv_r2[wealth == "none"], .by = c(sample, outcome, model)) |>
  dplyr::select(-se_) |> dplyr::arrange(sample, outcome, model, match(wealth, c("none", W, "poor")))
readr::write_csv(Q, p(cfg$paths$tables, "RV15_poverty_predict.csv"))
options(width = 200)
print(E[, c("model", "plots", "pct_effect", "pct_low", "pct_high", "estimate", "R2_marginal", "R2_conditional", "dR2_marginal", "dAIC", "lr_p", "household_var_change_pct", "elasticity_N")], digits = 3)
print(as.data.frame(Q), digits = 3)
say("done: tables/RV15_poverty_*.csv, RV15_asset_weights.csv")
# ------------------------------- END OF SCRIPT --------------------------------
