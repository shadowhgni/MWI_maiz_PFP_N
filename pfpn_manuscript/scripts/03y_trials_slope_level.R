# ==============================================================================
# 03y_trials_slope_level.R - in trials where a practice is crossed with N (0 N included): does the practice change the
#                            yield level, the response to N, or both? (owner DH 2026-12-24, round 5)
# ------------------------------------------------------------------------------
# What it does
#   Second test of 03x on experiments, where the practice was assigned to plots and not chosen by the farmer. CAROB data sets of
#   Malawi in which the same practice was grown with 0 N and with N in the same place and season:
#     1. tillage and mulch (doi_10.18167_DVN1_DLTQWR, trials 51 and 81): ridge tillage, no-till, no-till + mulch, at 0 and 69 kg N/ha.
#        The file repeats the ridge-tillage plot under two treatment codes with the same yield: each is used once.
#     2. Gliricidia intercrop (doi_10.34725_DVN_25746, Makoka, 1993-2005): 0 and 92 kg N/ha without, 0 and 46 with Gliricidia (half the
#        N rate and half the P), so the two slopes come from different N ranges.
#     3. P supply (nutrient omission, doi_10.25502_20180814_0923_HJ): control, PK, NK, NPK; N 0 or 100, P 0 or 30 kg/ha.
#        K: absent in the control, present in the other three.
#        The sister set doi_10.25502_20180814_1554_HJ is left out: its NK and NP plots are coded with 0 N, against their names.
#   Not used: manure and pigeon pea in the HJ files describe the history of the field (they vary between fields, not between plots).
#   Model, per experiment: yield ~ N * practice + fixed effect of place x season; standard errors clustered by place x season.
#   R line: fixest::feols(yield ~ N * practice | place_season, data, cluster = ~place_season)
#   Joint F test of the practice levels (gap at 0 N) and of the N x practice terms (slope); also AIC of models A, B, D, C (see 03x).
# Reads   pfpn_compiled/raw/carob_agronomy/carob_agronomy_latest-cc.csv; params/config.yml
# Writes  tables/RV19_trials_slope_level.csv, RV19b_trials_means.csv, RV19c_trials_text.csv (means only, no plot or coordinate)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03y_trials_slope_level.R")   (a few seconds)
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here", "fixest"))
#         base packages: stats
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "tibble", "yaml", "here", "fixest")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
source(here::here("pfpn_manuscript", "scripts", "lib_slope_level.R"))   # trial_slope_sets(), complete_places()
cfg <- load_cfg(); p <- function(...) here::here(...)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))

# ---- 1. data -------------------------------------------------------------------------------------------------------------
sets <- trial_slope_sets()                                               # lib_slope_level.R

# ---- 2. models --------------------------------------------------------------------------------------------------------------
res <- list(); means <- list()
for (s in names(sets)) {
  z <- as.data.frame(sets[[s]]$d); z$practice <- stats::relevel(factor(z$practice), ref = sets[[s]]$ref); lv <- levels(z$practice)[-1]
  z <- complete_places(z); keep <- unique(z$place); n_all <- attr(z, "n_all")
  message(s, ": ", length(keep), " of ", n_all, " places x seasons complete, ", nrow(z), " plots")
  m <- fixest::feols(yield ~ N * practice | place, z, cluster = ~place, notes = FALSE); b <- stats::coef(m); ct <- stats::confint(m)
  lt <- paste0("practice", lv); st <- paste0("N:practice", lv); stopifnot(all(c("N", lt, st) %in% names(b)))
  wt <- function(k) fixest::wald(m, keep = k, print = FALSE)$p
  aic <- vapply(list(A = yield ~ N | place, B = yield ~ N + practice | place, D = yield ~ N + N:practice | place, C = yield ~ N * practice | place), function(f) stats::AIC(fixest::feols(f, z, notes = FALSE)), numeric(1))
  one <- function(tm, q, cl, pj) { i <- match(tm, names(b)); tibble::tibble(experiment = s, class = cl, reference = sets[[s]]$ref, quantity = q, estimate = unname(b[i]), low = ct[i, 1], high = ct[i, 2], p_joint = pj) }
  res[[s]] <- dplyr::bind_rows(one("N", "slope of the reference", sets[[s]]$ref, NA), one(lt, "gap at 0 N (kg/ha)", lv, wt("^practice")), one(st, "slope difference", lv, wt("^N:practice"))) |>
    dplyr::mutate(plots = nrow(z), places_seasons = length(keep), best_model = names(aic)[which.min(aic)], dAIC_A = aic[["A"]] - min(aic), dAIC_B = aic[["B"]] - min(aic), dAIC_D = aic[["D"]] - min(aic), dAIC_C = aic[["C"]] - min(aic))
  means[[s]] <- z |> dplyr::summarise(plots = dplyr::n(), places_seasons = dplyr::n_distinct(place), yield_mean = mean(yield), yield_se = stats::sd(yield) / sqrt(dplyr::n()), .by = c(practice, N)) |> dplyr::mutate(experiment = s, .before = 1) |> dplyr::arrange(practice, N)
}
res <- dplyr::bind_rows(res); means <- dplyr::bind_rows(means)
tab(res, "RV19_trials_slope_level"); tab(means, "RV19b_trials_means")
f <- function(v, d) sub("^-(0(\\.0+)?)$", "\\1", formatC(v, format = "f", digits = d, big.mark = ",")); ci <- function(e, d) paste0(f(e$estimate, d), " (", f(e$low, d), " to ", f(e$high, d), ")")
pv <- function(z) ifelse(z < 0.001, "< 0.001", ifelse(z < 0.01, formatC(z, format = "f", digits = 3), formatC(z, format = "f", digits = 2)))
g <- res[res$quantity == "gap at 0 N (kg/ha)", ]; h <- res[res$quantity == "slope difference", ]; r <- res[res$quantity == "slope of the reference", ]; stopifnot(identical(g$class, h$class))
tab(tibble::tibble(experiment = g$experiment, comparison = paste(g$class, "vs", g$reference), plots = g$plots, places_seasons = g$places_seasons, gap_0N_kg_ha = ci(g, 0), p_level = pv(g$p_joint),
  slope_reference = f(r$estimate[match(g$experiment, r$experiment)], 1), slope_difference = ci(h, 1), p_slope = pv(h$p_joint), best_model = g$best_model), "RV19c_trials_text")
print(as.data.frame(means), digits = 4); print(as.data.frame(res), digits = 3)
# ------------------------------- END OF SCRIPT --------------------------------
