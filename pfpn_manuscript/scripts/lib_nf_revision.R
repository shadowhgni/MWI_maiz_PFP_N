# ==============================================================================
# lib_nf_revision.R - pure helper functions of the NF revision of 2026-12-19
# ------------------------------------------------------------------------------
# What it does
#   Small tested functions shared by the revision scripts (01c, 03l, 03m, 04, 04j).
#   Functions are added here task by task; only load_cfg() reads a file (and, for a
#   variant, creates the variant's output folders), and only tag_variant_errors() rewrites one (the rows of
#   logs/errors.csv a variant step just appended).
#     load_cfg(variant)            the config: params/config.yml, with params/variants/<variant>.yml laid
#                                  over it when PFPN_VARIANT is set (round 2, 2026-12-20). Every script uses it.
#     seed_to_kg(qty, unit_label)  seed quantity in kg from the LSMS quantity and
#                                  unit label (kilogram, gram, "<n> kg bag").
#     seed_rate_clean(seed_kg, area_ha, bounds)  seed rate kg/ha, NA outside bounds.
#     smd(x, treat, w), pooled_sd, smd_band, expand_cov   standardised mean difference helpers (03l).
#     trial_year_bins(year, trial_id, min_n, width)  year labels for the trial AE series (Fig 8).
#     trial_trend(year, ae, B)  linear trend of trial AE on harvest year with bootstrap band (Fig 8).
#     near_sites, matched_rows, boot_median_ci, wmedian, trial_tid (trial unit shared by 03e and 03m)   sources in the same places, 20 km matching, cluster bootstrap (03m).
#     bind_crop_cuts(u, aidi), CROP_CUT_SOURCES, CROP_CUT_LABEL   EiA + AIDI crop cuts as one source (03, 03e, 03h, 03i; round 2 task 2).
#     spatial_blocks, block_boot_rows, year_trend, pred_ratio_trend, strat_year_sample   spatial random-forest trend (03o; round 2 task 4):
#                                  k-means spatial blocks, block bootstrap rows, per-year trend of a log-scale effect.
#     rf_ae_sample, rf_plot_ae, wave_mean_ae, smear_factor   spatial random-forest AE-N (03p; round 2 task 5): training
#                                  sample (N 0 to n_max), per-plot AE, mean per wave, log-scale smearing factor.
#     rf_ae_features, rf_ae_data, shap_bins   the forest's training table (03p, rebuilt by 03q) and binned SHAP of N
#                                  for the public table RF2_shap_n.csv (round 2 task 6).
#     scenarios_2050_cells(cells, cv_pct)   rain and dekadal-CV scenarios per cell, now / 2050 x El Nino or not,
#                                  2050 El Nino CV = the cell's cv_pct quantile of observed CV (03q; round 2 task 6, R4).
#     panel_plot_key(case_id, hhid, plot_id, wave)   one key per IHPS plot across waves, for the plot random effect of
#                                  RV13 (03i; round 2 task 7, R8).
#     check_l4_cross_section(n, cfg, where), oxcart_label(cfg, short), tag_variant_errors(f, offset, variant)   main or
#                                  variant: expected L4 cross-section count, ox-cart wording, variant tag on new error rows
#                                  (03i, 04g, 03, 04, 05, run_all; round 2 task 8).
#     RC_LABELS, rc_gam_formula, rc_fit, rc_predict, cv_oof, bias_stats, oof_bias_table, RC_TIE_TARGETS, tie_bias,
#     oof_r2, rc_sanity (cross-validated R^2 from the out-of-fold predictions; sdmTMB sanity() flags; final fix I4/I5),
#     text_claims_check(claims, variant, log_fun)   06: stops (main run) or logs a NOTE (variant run) when a claim of
#                                  the manuscript text no longer holds in the tables (round 3 task 4 fix round 1).
#     pick_model, cv_cache_check, RC_COMPLEXITY, pick_curve_model, gam_draws, gam_coef_table   yield-model
#                                  choice of 03f (round 3 task 2, R3-3/R3-4/R3-6): fit and predict M1-M6, spatial-block CV
#                                  with out-of-fold predictions, out-of-fold bias at 0N (RC6), RMSE choice with bias tie-break.
#     rc_set_n, rc_plot_ae, mvn_draws, rc_ae_draws, wave_draw_ci, rc_ae_boot, cf_covariates, cf_ape_by_wave   model-based
#                                  AE-N of Fig 8 (03r; round 3 task 3, R3-5): counterfactual AE of the 03f models with parameter
#                                  draws or block bootstrap, causal-forest average partial effect (grf).
#     RC_DATA_COLS, rc_fit_sig, rc_fit_cached, pd_groups, pd_curve, pd_gam_band, gam_coef_draws, value_or_na   per-wave response
#                                  curves of every counterfactual model (03s; round 4 task 3, R4-3): fit cache interim/fits/,
#                                  partial dependence by wave x area, GAM band from one set of coefficient draws.
#     aidi_trace_checks(trace, area_gps_ha, area_rep_ha, crs, band)   AIDI GPS-trace flags computed in memory (01h; round 4,
#                                  R4-8/R4-9): points, self-crossing (sf::st_is_valid), GPS / reported area ratio; no coordinates out.
#     ae_sample, ae_match, ae_ebal, ae_feols               agronomic-efficiency sample, balancing and outcome model
#                                  (03_analyses.R H5 and 03l both call them).
# Reads   nothing at source time; load_cfg() reads params/config.yml and params/variants/<variant>.yml
# Writes  nothing
# Run     not run on its own: source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))
#         Tests: Rscript -e "testthat::test_file('pfpn_manuscript/tests/testthat/test_lib_nf_revision.R')"
# Needs   yaml and here for load_cfg(); base R only for the seed and smd helpers (testthat for the tests); near_sites() calls sf, trial_tid() dplyr; the ae_* helpers call dplyr, MatchIt,
#         WeightIt and fixest with package prefixes; rc_fit()/rc_predict() call stats, dplyr, sdmTMB, ranger and mgcv; cf_ape_by_wave() calls grf. No rm(): scripts source this file.
# ==============================================================================

# Seed quantity in kg. Unit spellings differ by wave ("5 KG BAG", "5 kg bag",
# "Gram", "GRAM", "3.7 kg bag", "Other (specify)"): matched case-insensitively.
# kilogram -> x1; gram -> /1000; "<number> kg bag" -> x number; anything else
# (other, blank, NA) -> NA, never a guess.
seed_to_kg <- function(qty, unit_label) {
  qty <- as.numeric(qty)
  u <- tolower(trimws(as.character(unit_label)))
  bag <- suppressWarnings(as.numeric(sub("^([0-9.]+) ?kg( bag)?$", "\\1", u)))
  bag[!grepl("^[0-9.]+ ?kg bag$", u)] <- NA_real_
  mult <- ifelse(u %in% "kilogram", 1, ifelse(u %in% "gram", 0.001, bag))
  qty * mult
}
# Seed rate (kg/ha), owner decision B of 2026-12-19: seed_kg / area_ha; a rate
# outside bounds = c(low, high) (inclusive) is set to NA, never capped and never
# imputed, so the plot leaves every model that uses log_seed. area_ha must be
# known and > 0 for every plot passed in (pass the L4 plots): stops otherwise.
seed_rate_clean <- function(seed_kg, area_ha, bounds) {
  if (anyNA(area_ha) || any(area_ha <= 0)) stop("seed_rate_clean: area_ha must be > 0 and known for every plot (",
                                                 sum(is.na(area_ha) | area_ha <= 0), " are not)", call. = FALSE)
  r <- as.numeric(seed_kg) / area_ha
  r[!is.na(r) & (r < bounds[1] | r > bounds[2])] <- NA_real_
  r
}
# Adds seed_rate and log_seed to a plot table d (columns seed_kg, area_ha, L4) by
# seed_rate_clean(); area_ha must be > 0 for every L4 plot (stops otherwise).
# Plots without a usable area (outside L4) get NA. Shared by 03c, 03d and 03h.
add_log_seed <- function(d, bounds) {
  stopifnot(length(bounds) == 2)
  ok <- !is.na(d$area_ha) & d$area_ha > 0
  if (any(d$L4 %in% TRUE & !ok)) stop("area_ha is missing or not > 0 for ", sum(d$L4 %in% TRUE & !ok),
                                      " L4 plots: seed rate cannot be computed", call. = FALSE)
  d$seed_rate <- NA_real_
  d$seed_rate[ok] <- seed_rate_clean(d$seed_kg[ok], d$area_ha[ok], bounds)
  d$log_seed <- log(d$seed_rate)
  d
}

# Plots lost from a model, by cause and by wave (or another column). d has seed_kg and
# seed_rate (add_log_seed); controls = every model term except log_seed plus "X", "Y".
# Hierarchy: unknown_seed (seed_kg NA) > seed_out_of_range (rate set NA) > other controls
# (only counted when the seed rate is fine). Returns one row per `by` value with
# L4_plots (rows of d), dropped_unknown_seed, dropped_seed_out_of_range,
# dropped_other_controls, dropped_any, kept, pct_seed_known.
seed_drop_counts <- function(d, controls, by = "wave") {
  stopifnot(length(controls) >= 1, by %in% names(d))
  miss_other <- Reduce(`|`, lapply(setdiff(controls, "log_seed"), function(v) is.na(d[[v]])))
  why <- ifelse(is.na(d$seed_kg), "unknown_seed", ifelse(is.na(d$seed_rate), "seed_out_of_range",
                ifelse(miss_other, "other_controls", "kept")))
  g <- d[[by]]
  out <- do.call(rbind, lapply(sort(unique(g)), function(k) {
    w <- why[g == k]
    data.frame(k, L4_plots = length(w), dropped_unknown_seed = sum(w == "unknown_seed"),
               dropped_seed_out_of_range = sum(w == "seed_out_of_range"), dropped_other_controls = sum(w == "other_controls"),
               dropped_any = sum(w != "kept"), kept = sum(w == "kept"),
               pct_seed_known = 100 * (1 - sum(w == "unknown_seed") / length(w)))
  }))
  names(out)[1] <- by
  out
}
# One errors.csv message per row of seed_drop_counts(), the same wording in 03c, 03d and 03h.
seed_drop_message <- function(r, bounds, what = "the tier-1 models") {
  paste0(r$dropped_any, " of ", r$L4_plots, " L4 plots out of ", what, ": ", r$dropped_unknown_seed, " unknown seed (seed_kg NA), ",
         r$dropped_seed_out_of_range, " seed rate outside [", paste(bounds, collapse = ", "),
         "] kg/ha (set NA, decision B 2026-12-19), ", r$dropped_other_controls,
         " other controls (counted only when the seed rate is fine)")
}

# ---- Task 4: comparability of unfertilised (0N) and fertilised (>0N) plots (03l) ----------------------------
# Standardised mean difference: (mean of x among treated - mean among controls) / pooled SD, where the means
# are weighted by w (default 1) and the pooled SD sqrt((var_treated + var_controls) / 2) is UNWEIGHTED, so one
# SD is used before and after balancing. treat is logical. Rows with NA in x, treat or w leave. NA if a group
# has fewer than 2 rows. If the SD is 0 (x constant): 0 when the weighted means are equal, else +/-Inf.
smd <- function(x, treat, w = 1) {
  stopifnot(length(x) == length(treat), is.logical(treat))
  w <- rep_len(w, length(x))
  ok <- !is.na(x) & !is.na(treat) & !is.na(w)
  x <- x[ok]; treat <- treat[ok]; w <- w[ok]
  if (sum(treat) < 2 || sum(!treat) < 2) return(NA_real_)
  sp <- sqrt((stats::var(x[treat]) + stats::var(x[!treat])) / 2)
  dm <- sum(w[treat] * x[treat]) / sum(w[treat]) - sum(w[!treat] * x[!treat]) / sum(w[!treat])
  if (sp == 0) return(if (isTRUE(all.equal(dm, 0))) 0 else sign(dm) * Inf)
  dm / sp
}
# Pooled unweighted SD used by smd() (also to scale the within-EA coefficient).
pooled_sd <- function(x, treat) {
  ok <- !is.na(x) & !is.na(treat); x <- x[ok]; treat <- treat[ok]
  if (sum(treat) < 2 || sum(!treat) < 2) return(NA_real_)
  sqrt((stats::var(x[treat]) + stats::var(x[!treat])) / 2)
}
# Band of an SMD with the two cut-offs from config ae$smd_bands: |smd| < b1 similar, < b2 some, else different.
smd_band <- function(s, bands) {
  stopifnot(length(bands) == 2)
  ifelse(is.na(s), NA_character_, ifelse(abs(s) < bands[1], "similar", ifelse(abs(s) < bands[2], "some", "different")))
}
# One 0/1 column per level of a factor or character; a logical gives one column "TRUE"; a numeric stays one
# column named "".
# Returns a named list of numeric vectors; NA stays NA in every column.
expand_cov <- function(x) {
  if (is.logical(x)) return(list(`TRUE` = as.numeric(x)))
  if (is.numeric(x)) return(stats::setNames(list(as.numeric(x)), ""))
  f <- if (is.factor(x)) droplevels(x) else factor(x)
  out <- lapply(levels(f), function(l) ifelse(is.na(f), NA_real_, as.numeric(f == l)))
  stats::setNames(out, levels(f))
}

# ---- Agronomic-efficiency (AE) sample and balancing, shared by 03_analyses.R (H5) and 03l ----------------------
# Terms of the current balancing set (propensity score and entropy balancing).
ae_terms_base <- c("log_area", "OM_used", "seed", "region")
# Sole-maize cross-section plots with yield > 0, fertilised (L4) or unfertilised (N_kg == 0): treat = N_kg > 0.
# cs = non-panel analysis plots (log_area added by the caller); covs = interim/survey_covariates.rds.
# keep = columns of covs to join (must contain "seed": local / OPV / hybrid, a plot without a crop-module match
# gets the hybrid flag of the compile, else local; owner 2026-12-15, comment C46).
ae_sample <- function(cs, covs, keep = "seed") {
  stopifnot("seed" %in% keep)
  cs |>
    dplyr::filter(sole, !is.na(yield), yield > 0, !is.na(area_ha), (N_kg == 0) | L4) |>
    dplyr::mutate(treat = as.integer(N_kg > 0), N_rate0 = dplyr::if_else(treat == 1, N_rate, 0)) |>
    dplyr::filter(!is.na(region), is.finite(log_area)) |>
    dplyr::left_join(covs[, c("source", "hhid", "plot_id", keep)], by = c("source", "hhid", "plot_id"),
                     relationship = "one-to-one") |>
    dplyr::mutate(seed = factor(dplyr::coalesce(as.character(seed), dplyr::if_else(hybrid %in% TRUE, "hybrid", "local")),
                                levels = c("local", "OPV", "hybrid")))
}
# Propensity-score nearest-neighbour matching (logit, caliper in SD of the logit, with replacement; pooled
# runs match exactly on wave). dat has treat and the terms; returns the matchit object.
ae_match <- function(dat, caliper_sd, pooled, terms = ae_terms_base) {
  MatchIt::matchit(stats::reformulate(terms, response = "treat"), data = dat, method = "nearest", distance = "glm",
                   caliper = caliper_sd, std.caliper = TRUE, exact = if (pooled) ~wave else NULL, replace = TRUE)
}
# Entropy balancing to the treated (ATT); pooled runs also balance wave. Returns the weightit object.
ae_ebal <- function(dat, pooled, terms = ae_terms_base) {
  WeightIt::weightit(stats::reformulate(c(terms, if (pooled) "factor(wave)"), response = "treat"),
                     data = dat, method = "ebal", estimand = "ATT")
}
# Outcome model of H5: yield on N rate (slope = AE, kg grain per kg N), clustered by EA.
ae_feols <- function(dat, wts) {
  fixest::feols(yield ~ N_rate0 + log_area + OM_used + seed | wave + region, dat, weights = wts, cluster = ~ea_w)
}
# Year labels for trial series (Task 5). A year with at least min_n distinct trials keeps its own label ("2005").
# Years with fewer trials are pooled in windows of `width` years that start at the earliest still-unpooled
# small year (so 2001, 2002, 2003 -> "2001-2003"); an unknown year stays NA. Windows are not anchored on 1990:
# the test case (2001-2003) fixes the start at the first small year. The label is min-max of the pooled years. A pooled bin that is still below min_n is
# returned with its label; the caller drops it and logs it (the function never deletes rows).
trial_year_bins <- function(year, trial_id, min_n = 10, width = 3) {
  year <- as.integer(year); out <- rep(NA_character_, length(year))
  ok <- !is.na(year)
  n_tr <- tapply(trial_id[ok], year[ok], function(x) length(unique(x)))
  big <- as.integer(names(n_tr)[n_tr >= min_n])
  out[ok & year %in% big] <- as.character(year[ok & year %in% big])
  small <- sort(unique(year[ok & !(year %in% big)]))
  while (length(small) > 0) {
    st <- small[1]
    in_w <- ok & year >= st & year <= st + width - 1 & !(year %in% big)
    r <- range(year[in_w])   # label from the years actually pooled, not from the window
    out[in_w] <- if (r[1] == r[2]) as.character(r[1]) else paste0(r[1], "-", r[2])
    small <- small[small > st + width - 1]
  }
  out
}
# Linear trend of trial AE on harvest year (Fig 8). year and ae are one value per trial. Returns slope (kg/kg per year)
# with a percentile CI from a bootstrap over trials, and the fitted line with its band on the observed year range.
trial_trend <- function(year, ae, B = 1000, n_grid = 40) {
  ok <- is.finite(year) & is.finite(ae); year <- year[ok]; ae <- ae[ok]
  grid <- seq(min(year), max(year), length.out = n_grid)
  fitf <- function(i) { if (length(unique(year[i])) < 2) return(rep(NA_real_, n_grid + 1))
    b <- stats::coef(stats::lm.fit(cbind(1, year[i]), ae[i])); c(b[2], b[1] + b[2] * grid) }
  f0 <- fitf(seq_along(year))
  bs <- vapply(seq_len(B), function(k) fitf(sample.int(length(year), replace = TRUE)), numeric(n_grid + 1))
  q <- function(r, pr) unname(stats::quantile(bs[r, ], pr, na.rm = TRUE))
  list(slope = unname(f0[1]), slope_low = q(1, .025), slope_high = q(1, .975), n = length(year),
       grid = data.frame(year = grid, fit = f0[-1], lo = vapply(2:(n_grid + 1), q, numeric(1), pr = .025),
                         hi = vapply(2:(n_grid + 1), q, numeric(1), pr = .975)))
}
# ---- Task 6 (03m): sources in the same places ---------------------------------------------------------------------
# near_sites(): TRUE for each plot within `km` of at least one site. Both inputs are sf points (any CRS); distances are
# computed in metres in EPSG:32736 (UTM 36S, central Malawi), never in degrees. No sites -> all FALSE.
near_sites <- function(plots_sf, sites_sf, km) {
  if (nrow(plots_sf) == 0) return(logical(0))
  if (nrow(sites_sf) == 0) return(rep(FALSE, nrow(plots_sf)))
  pu <- sf::st_transform(sf::st_geometry(plots_sf), 32736); su <- sf::st_transform(sf::st_geometry(sites_sf), 32736)
  lengths(sf::st_is_within_distance(pu, su, dist = km * 1000)) > 0
}
# matched_rows(): the plots (rows of the sf table) within `km` of at least one site; zero rows if there is no site.
matched_rows <- function(plots, sites, km) plots[near_sites(plots, sites, km), ]
# Weighted median: smallest value whose cumulative weight reaches half of the total.
wmedian <- function(x, w) { o <- order(x); x <- x[o]; cw <- cumsum(w[o]) / sum(w); x[which(cw >= 0.5)[1]] }
# boot_median_ci(): estimate and 95% percentile CI of a median (stat = "median") or geometric mean (stat = "gmean",
# values > 0 only), optionally weighted (w), by a cluster bootstrap: clusters are resampled with replacement, all their
# plots kept. Returns c(median, low, high) (first name is "gmean" for stat = "gmean"). With fewer than two clusters the
# CI is NA (nothing to resample). set.seed(seed) is called inside, so the same call gives the same CI.
boot_median_ci <- function(x, cluster, B = 1000, seed = 1, w = NULL, stat = c("median", "gmean")) {
  stat <- match.arg(stat); nm <- c(if (stat == "median") "median" else "gmean", "low", "high")
  if (is.null(w)) w <- rep(1, length(x))
  ok <- is.finite(x) & is.finite(w) & w > 0 & (stat == "median" | x > 0)
  x <- x[ok]; w <- w[ok]; cluster <- cluster[ok]
  if (length(x) == 0) return(stats::setNames(rep(NA_real_, 3), nm))
  est <- function(xx, ww) if (stat == "gmean") exp(sum(ww * log(xx)) / sum(ww)) else if (all(ww == ww[1])) stats::median(xx) else wmedian(xx, ww)
  e0 <- est(x, w)
  cl <- split(seq_along(x), cluster)
  if (length(cl) < 2) return(stats::setNames(c(e0, NA_real_, NA_real_), nm))
  set.seed(seed)
  bs <- vapply(seq_len(B), function(b) { i <- unlist(cl[sample.int(length(cl), replace = TRUE)], use.names = FALSE); est(x[i], w[i]) }, numeric(1))
  stats::setNames(c(e0, unname(stats::quantile(bs, c(.025, .975)))), nm)
}
# Trial unit shared by 03e (R5) and 03m: data set x place x harvest year. The site is `location`, and where that is missing
# the coordinates rounded to 3 decimals. The place is `trial_id` x site where trial_id GROUPS plots, i.e. within a data set x
# season it has fewer distinct values than rows (final fix wave, 2026-12-19: one trial_id can span farms hundreds of km apart,
# e.g. doi_10.18167_DVN1_DLTQWR, doi_10.7910_DVN_8AJQJJ, doi_10.7910_DVN_GXUNAZ, so the site is always part of the key);
# where trial_id is one value per plot (a plot id, as in doi_10.7910_DVN_NZW56Q and doi_10.25502_egvm-8g12_d) it is ignored
# and the place is the site. The attribute "rule" gives, per row, the rule used
# ("trial_id", "location" or "coordinates").
# setting (optional, CAROB on_farm: TRUE / FALSE / NA): on-farm and on-station plots of the same data set, place and season are
# different fields, so they are different trials (fix round 1 of task 9, 2026-12-19: doi_10.18167_DVN1_DLTQWR place 51, 2009 and
# 2010, had both). 03e and 03m both pass it, so the two scripts count the same trials.
trial_tid <- function(dataset_id, trial_id, location, lat, lon, season, setting = NULL) {
  n <- max(length(dataset_id), length(trial_id), length(location), length(lat), length(season))
  dataset_id <- rep_len(dataset_id, n); trial_id <- rep_len(as.character(trial_id), n); location <- rep_len(as.character(location), n)
  lat <- rep_len(lat, n); lon <- rep_len(lon, n); season <- rep_len(season, n)
  grp <- paste(dataset_id, season)
  n_rows <- stats::ave(seq_along(grp), grp, FUN = length)
  n_ids <- stats::ave(as.character(trial_id), grp, FUN = function(z) length(unique(z[!is.na(z)])))
  use_id <- !is.na(trial_id) & as.numeric(n_ids) < n_rows
  site <- ifelse(!is.na(location), as.character(location), paste(round(lat, 3), round(lon, 3)))
  place <- ifelse(use_id, paste(trial_id, site), site)
  out <- paste(dataset_id, place, season)
  if (!is.null(setting)) {
    setting <- rep_len(setting, n)
    out <- paste(out, ifelse(setting %in% TRUE, "on-farm", ifelse(setting %in% FALSE, "on-station", "setting unknown")))
  }
  attr(out, "rule") <- ifelse(use_id, "trial_id", ifelse(!is.na(location), "location", "coordinates"))
  out
}
# Fig 3: a comparator "IHS near <source>" is drawn only where <source> itself is drawn in the same panel (region). Rows of such
# comparators in a panel without any row of their source are dropped (e.g. IHS near on-station trials where every on-station
# trial bin has < trial_year_min_n trials). f = table with region, series.
drop_orphan_near <- function(f) {
  has <- paste(f$region, f$series)
  near <- startsWith(f$series, "IHS near ")
  src <- sub("^IHS near ", "", f$series)
  f[!(near & !(paste(f$region, src) %in% has)), , drop = FALSE]
}

# ---- crop-cut surveys (round 2, task 2, owner R5, 2026-12-20) ------------------------------------------
# EiA 2022/23 (rows of pfpn_unified.rds, source EiA_2022_survey) and AIDI 2023/24 (01h, interim/aidi_crop_cuts.rds,
# source AIDI_2024_survey) are one source, "Crop-cut surveys". bind_crop_cuts() appends the AIDI rows to the unified
# rows `u` and sets `survey` ("EiA 2022/23", "AIDI 2023/24"; NA for every other source); the calling script then applies
# its own filters to all rows alike. Row count asserted.
CROP_CUT_SOURCES <- c("EiA_2022_survey", "AIDI_2024_survey")
CROP_CUT_LABEL <- "Crop-cut surveys"
bind_crop_cuts <- function(u, aidi) {
  stopifnot(nrow(aidi) > 0, all(aidi$source == "AIDI_2024_survey"), !any(u$source == "AIDI_2024_survey"))
  out <- dplyr::bind_rows(u, aidi)
  out$survey <- c(EiA_2022_survey = "EiA 2022/23", AIDI_2024_survey = "AIDI 2023/24")[out$source]
  names(out$survey) <- NULL
  stopifnot(nrow(out) == nrow(u) + nrow(aidi))
  out
}

# ---- configuration (round 2, task 1, 2026-12-20) ------------------------------------------------
# The one place that reads params/config.yml. Every script calls cfg <- load_cfg().
# variant = "" (default: environment variable PFPN_VARIANT unset or empty) -> the base config.
# variant = "nooxcart" -> base config with params/variants/nooxcart.yml laid over it by
# utils::modifyList (only the keys in the overlay change: the main-sample ox-cart option and the
# OUTPUT folders, so a variant run never writes into the main tables/, figures/, interim/).
# Stops if the variant file is missing, if an overlay key does not exist in the base config (typo
# guard), or if an overlay path equals the base path (a variant must not write over main results).
# The variant name is kept as attr(cfg, "variant") ("" for the base). For a variant, the overlay's
# output folders are created (the only thing load_cfg() writes; the base folders already exist).
# N grid of every yield response curve (owner R4-12): from config response: n_grid$from in steps of n_grid$step up to the upper end of
# filters: n_window_kg_ha, never a typed upper limit
n_grid_seq <- function(cfg) {
  g <- cfg$response$n_grid; w <- as.numeric(unlist(cfg$filters$n_window_kg_ha))
  if (is.null(g$from) || is.null(g$step) || length(w) != 2 || anyNA(w)) stop("config response: n_grid needs from and step, and filters: n_window_kg_ha two values (R4-12)", call. = FALSE)
  seq(as.numeric(g$from), w[2], by = as.numeric(g$step))
}

load_cfg <- function(variant = Sys.getenv("PFPN_VARIANT", ""),
                     base_file = here::here("pfpn_manuscript", "params", "config.yml"),
                     variant_dir = here::here("pfpn_manuscript", "params", "variants")) {
  cfg <- yaml::read_yaml(base_file)
  variant <- trimws(variant)
  if (!nzchar(variant)) { attr(cfg, "variant") <- ""; return(cfg) }
  f <- file.path(variant_dir, paste0(variant, ".yml"))
  if (!file.exists(f)) stop("variant file not found: ", f, " (PFPN_VARIANT = '", variant, "')", call. = FALSE)
  ov <- yaml::read_yaml(f)
  leaves <- function(x, pre = "") unlist(lapply(names(x), function(k)
    if (is.list(x[[k]]) && !is.null(names(x[[k]]))) leaves(x[[k]], paste0(pre, k, "$")) else paste0(pre, k)))
  miss <- setdiff(leaves(ov), leaves(cfg))
  if (length(miss) > 0) stop("variant '", variant, "': overlay keys not in the base config: ", paste(miss, collapse = ", "), call. = FALSE)
  same <- names(ov$paths)[vapply(names(ov$paths), function(k) identical(ov$paths[[k]], cfg$paths[[k]]), logical(1))]
  if (length(same) > 0) stop("variant '", variant, "': paths$", paste(same, collapse = ", paths$"),
                             " the same as the base: a variant must write to its own folders", call. = FALSE)
  out <- utils::modifyList(cfg, ov)
  for (k in names(ov$paths)) dir.create(here::here(out$paths[[k]]), recursive = TRUE, showWarnings = FALSE)   # the variant's own folders
  attr(out, "variant") <- variant
  out
}
# ---- spatial random-forest trend helpers (03o_rf_trend.R; round 2 task 4, 2026-12-20) ----------------------------
# Spatial blocks: k-means on the DISTINCT locations (X, Y), so that all plots at one location share a block;
# returns the block number (1..k) of every row. Uses the R random-number stream: call set.seed() before.
spatial_blocks <- function(X, Y, k, nstart = 20) {
  if (anyNA(X) || anyNA(Y)) stop("spatial_blocks: missing coordinates", call. = FALSE)
  key <- paste(X, Y)
  loc <- data.frame(X = X, Y = Y)[!duplicated(key), ]
  if (nrow(loc) < k) stop("spatial_blocks: ", nrow(loc), " distinct locations, fewer than ", k, " blocks", call. = FALSE)
  km <- stats::kmeans(loc, centers = k, nstart = nstart)
  unname(km$cluster[match(key, paste(loc$X, loc$Y))])
}
# One spatial-block bootstrap draw: as many blocks as there are, drawn with replacement; every plot of a drawn
# block is taken each time the block is drawn. Returns row numbers (with repeats).
block_boot_rows <- function(block) {
  b <- sort(unique(block))
  draw <- b[sample.int(length(b), length(b), replace = TRUE)]
  unlist(lapply(draw, function(k) which(block == k)), use.names = FALSE)
}
# Per-year trend of a log-scale year effect v (e.g. the SHAP value of year, one per plot): weighted mean of v
# in each survey year, then the least-squares slope of those means on the year (each year counts once, as the
# round-effect contrast of 03c). pct = 100 (exp(slope) - 1), % per year.
year_trend <- function(v, year, w = rep(1, length(v))) {
  stopifnot(length(v) == length(year), length(w) == length(v), !anyNA(v), !anyNA(year), all(w >= 0))
  g <- split(seq_along(v), year)
  if (length(g) < 2) stop("year_trend: fewer than two survey years", call. = FALSE)
  m <- vapply(g, function(i) sum(w[i] * v[i]) / sum(w[i]), numeric(1))
  yrs <- as.numeric(names(m))
  slope <- sum((yrs - mean(yrs)) * (m - mean(m))) / sum((yrs - mean(yrs))^2)
  list(by_year = data.frame(year = yrs, mean = unname(m)), slope = slope, pct = 100 * (exp(slope) - 1))
}
# Rows for SHAP drawn stratified by survey year: the same number of rows in every year (n / number of years,
# rounded down; all rows of a year that has fewer), without replacement within a year. Returns row numbers.
strat_year_sample <- function(year, n) {
  g <- split(seq_along(year), year)
  k <- floor(n / length(g))
  if (k < 1) stop("strat_year_sample: n = ", n, " is smaller than the number of years (", length(g), ")", call. = FALSE)
  unlist(lapply(g, function(i) if (length(i) <= k) i else i[sample.int(length(i), k)]), use.names = FALSE)
}
# Prediction-ratio trend: pred = matrix of log-scale predictions, one row per plot and one column per survey
# year (every plot predicted at that year, other covariates as observed). Per year: log of the weighted mean of
# exp(pred) (the mean predicted PFP-N); slope of those logs on the year; pct as above.
pred_ratio_trend <- function(pred, years, w = rep(1, nrow(pred))) {
  stopifnot(is.matrix(pred), ncol(pred) == length(years), length(w) == nrow(pred))
  lm_ <- apply(pred, 2, function(p) log(sum(w * exp(p)) / sum(w)))
  slope <- sum((years - mean(years)) * (lm_ - mean(lm_))) / sum((years - mean(years))^2)
  list(by_year = data.frame(year = years, log_mean = unname(lm_)), slope = slope, pct = 100 * (exp(slope) - 1))
}
# ---- spatial random-forest AE-N helpers (03p_rf_ae.R; round 2 task 5, decision R3, 2026-12-20) -------------------
# Training sample of the forest: the ae_sample() rules (cross-section sole-maize plots, yield > 0, area known) but
# every N rate from 0 to n_max kg N/ha, not only the L4 window. N = N rate (kg N/ha), 0 for unfertilised plots.
# Plots with N use unknown (N_kg NA), fertilised plots (N_kg > 0) without an N rate, and plots above n_max, leave; attr(out, "dropped") counts them per
# wave (columns wave, reason, plots) so that the caller can log them. seed as in ae_sample() (local / OPV / hybrid;
# no crop-module match -> the compile's hybrid flag, else local). OM_used: NA counted as not used (as in 03 and 03f).
rf_ae_sample <- function(cs, covs, n_max, keep = "seed") {
  stopifnot("seed" %in% keep, is.numeric(n_max), length(n_max) == 1, n_max > 0)
  base <- cs |> dplyr::filter(sole, !is.na(yield), yield > 0, !is.na(area_ha), area_ha > 0) |>
    dplyr::mutate(N = dplyr::if_else(N_kg > 0, N_rate, 0))
  why <- ifelse(is.na(base$N_kg), "N use unknown", ifelse(is.na(base$N), "fertilised, N rate unknown",
                ifelse(base$N > n_max, paste0("N rate above ", n_max, " kg/ha"), "kept")))
  dropped <- as.data.frame(table(wave = base$wave[why != "kept"], reason = why[why != "kept"]), stringsAsFactors = FALSE)
  names(dropped)[3] <- "plots"; dropped <- dropped[dropped$plots > 0, , drop = FALSE]
  out <- base[why == "kept", , drop = FALSE] |>
    dplyr::mutate(log_area = log(area_ha), OM_used = dplyr::coalesce(as.logical(OM_used), FALSE)) |>
    dplyr::left_join(covs[, c("source", "hhid", "plot_id", keep)], by = c("source", "hhid", "plot_id"), relationship = "one-to-one") |>
    dplyr::mutate(seed = factor(dplyr::coalesce(as.character(seed), dplyr::if_else(hybrid %in% TRUE, "hybrid", "local")),
                                levels = c("local", "OPV", "hybrid")))
  stopifnot(nrow(out) == sum(why == "kept"))
  attr(out, "dropped") <- dropped
  out
}
# Per-plot AE-N of a fitted model: (prediction at the plot's own N - prediction at N = 0) / N, kg grain per kg N.
# pred = function(newdata) -> predicted yield in kg/ha (already back-transformed); x = feature table with column nvar.
# Plots with N = 0 get NA (AE is undefined without N); only the fertilised rows are predicted.
rf_plot_ae <- function(pred, x, nvar = "N") {
  stopifnot(nvar %in% names(x), !anyNA(x[[nvar]]), all(x[[nvar]] >= 0))
  ae <- rep(NA_real_, nrow(x)); f <- which(x[[nvar]] > 0)
  if (length(f) == 0) return(ae)
  x1 <- x[f, , drop = FALSE]; x0 <- x1; x0[[nvar]] <- 0
  ae[f] <- (pred(x1) - pred(x0)) / x1[[nvar]]
  ae
}
# Mean AE per wave over the fertilised plots (ae not NA), plus a "pooled" row (all waves). Returns wave (character),
# estimate, n (fertilised plots). Unweighted, as the other Fig 8 methods (H5 regression, matching, entropy balancing).
wave_mean_ae <- function(ae, wave) {
  stopifnot(length(ae) == length(wave))
  ok <- !is.na(ae)
  g <- split(ae[ok], wave[ok])
  data.frame(wave = c(names(g), "pooled"), estimate = c(vapply(g, mean, numeric(1)), mean(ae[ok])),
             n = c(lengths(g), sum(ok)), row.names = NULL, stringsAsFactors = FALSE)
}
# Smearing factor (Duan 1983) of a log-scale model: mean of exp(residual), residual = observed log - predicted log.
# Use out-of-bag predictions for a forest (in-sample forest residuals are too small). NA residuals are ignored.
smear_factor <- function(y_log, pred_log) {
  stopifnot(length(y_log) == length(pred_log))
  mean(exp(y_log - pred_log), na.rm = TRUE)
}
# Features of the forest (03p, 03q): the order is the column order of the training table.
rf_ae_features <- c("N", "rain_JFM", "dekcv_JFM", "seed", "OM_used", "log_area", "year", "X", "Y")
# Training table of the AE forest (03p; rebuilt by 03q for its bootstrap): rf_ae_sample() rows, Jan-Mar rain and
# dekadal CV of the plot's own season (rain_jfm_now_plots.rds, 01g), field location X, Y in km (crs) at the district
# (mean of the district's surveyed EA coordinates) or the EA (field_location = "district" / "EA"), year as a number,
# seed coded local 1 < OPV 2 < hybrid 3, OM_used 1/0. Rows with a missing feature leave (never filled in).
# attr "dropped" = rf_ae_sample() drops per wave; attr "dropped_cov" = table of plots without a feature, per wave.
rf_ae_data <- function(a, sv, rn, n_max, crs, field_location) {
  key <- c("source", "hhid", "plot_id")
  stopifnot(field_location %in% c("district", "EA"))
  s0 <- rf_ae_sample(dplyr::filter(a, !panel), sv, n_max)
  ea <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon))
  dist_xy <- ea |> dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
  d <- s0 |>
    dplyr::left_join(rn[, c(key, "clim_loc", "rain_JFM", "dekcv_JFM")], by = key, relationship = "one-to-one") |>
    dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
    dplyr::mutate(ea_lat = dplyr::if_else(clim_loc %in% "EA", lat, dlat), ea_lon = dplyr::if_else(clim_loc %in% "EA", lon, dlon))
  stopifnot(nrow(d) == nrow(s0))
  lon <- if (field_location == "district") d$dlon else d$ea_lon
  lat <- if (field_location == "district") d$dlat else d$ea_lat
  ok <- !is.na(lon) & !is.na(lat); k <- matrix(NA_real_, nrow(d), 2)
  k[ok, ] <- as.matrix(terra::crds(terra::project(terra::vect(cbind(lon[ok], lat[ok]), crs = "EPSG:4326"), crs))) / 1000
  d$X <- k[, 1]; d$Y <- k[, 2]
  d$year <- as.numeric(d$wave)
  d$seed <- as.integer(d$seed)            # factor local < OPV < hybrid -> 1, 2, 3 (treeshap needs numbers)
  d$OM_used <- as.integer(d$OM_used)
  bad <- !stats::complete.cases(d[, c(rf_ae_features, "yield")])
  out <- d[!bad, ]
  attr(out, "dropped") <- attr(s0, "dropped")
  attr(out, "dropped_cov") <- table(d$wave[bad])
  out
}
# SHAP of N binned for a public table: N = 0 its own bin, then (0, w], (w, 2w], ...; per wave and "pooled":
# plots (n), mean and 5% / 95% quantiles of SHAP. shap = data frame with wave, N, shap_N.
# min_n (config rf_ae: shap_bin_min_n): the quantiles of a bin with fewer plots are blank (NA): with 1-4 plots they
# only repeat single plots' values (round 2 task 7); n and the mean are kept. min_n = 1 blanks nothing.
shap_bins <- function(shap, width, min_n = 1) {
  stopifnot(all(c("wave", "N", "shap_N") %in% names(shap)), !anyNA(shap$N), all(shap$N >= 0), width > 0,
            is.numeric(min_n), length(min_n) == 1, min_n >= 1)
  hi <- ifelse(shap$N == 0, 0, ceiling(shap$N / width) * width)
  b <- data.frame(wave = as.character(shap$wave), N_low = pmax(hi - width, 0), N_high = hi, shap_N = shap$shap_N)
  b <- rbind(b, transform(b, wave = "pooled"))
  q <- function(v, pr) unname(stats::quantile(v, pr))
  b |> dplyr::summarise(n = dplyr::n(), shap_mean = mean(shap_N), shap_q05 = q(shap_N, .05), shap_q95 = q(shap_N, .95),
                        .by = c(wave, N_low, N_high)) |>
    dplyr::mutate(shap_q05 = ifelse(n < min_n, NA_real_, shap_q05), shap_q95 = ifelse(n < min_n, NA_real_, shap_q95)) |>
    dplyr::arrange(wave == "pooled", wave, N_high) |> as.data.frame()
}
# Rainfall scenarios per 0.1 deg cell for the 2050 response curves (03q; round 2 task 6, decision R4).
# cells = rain2050_cells.rds (01g): one row per cell and survey season, el_nino TRUE for the El Nino seasons,
# rain_JFM / dekcv_JFM now and *_2050 (SSP2-4.5). Per cell and El Nino group (mean over its seasons):
#   now, no El Nino / now, El Nino      observed rain and CV
#   2050, no El Nino                    2050 rain and 2050 CV
#   2050, El Nino                       2050 rain of the El Nino group; CV = the cv_pct quantile of the cell's
#                                       observed CV over ALL its seasons (higher unevenness)
# Returns cell, scenario, when, el_nino, rain_JFM (mm), dekcv_JFM, seasons (seasons averaged).
scenarios_2050_cells <- function(cells, cv_pct) {
  need <- c("cell", "season", "el_nino", "rain_JFM", "dekcv_JFM", "rain_JFM_2050", "dekcv_JFM_2050")
  if (!all(need %in% names(cells))) stop("scenarios_2050_cells: missing columns ", paste(setdiff(need, names(cells)), collapse = ", "), call. = FALSE)
  stopifnot(is.numeric(cv_pct), length(cv_pct) == 1, cv_pct > 0, cv_pct <= 1, !anyNA(cells[, need]))
  grp <- cells |> dplyr::summarise(rn = mean(rain_JFM), cn = mean(dekcv_JFM), rf = mean(rain_JFM_2050), cf = mean(dekcv_JFM_2050),
                                   seasons = dplyr::n(), .by = c(cell, el_nino))
  both <- grp |> dplyr::count(cell)
  if (any(both$n != 2)) stop("scenarios_2050_cells: ", sum(both$n != 2), " cells lack El Nino or non-El Nino seasons", call. = FALSE)
  cvq <- cells |> dplyr::summarise(cq = unname(stats::quantile(dekcv_JFM, cv_pct)), all_seasons = dplyr::n(), .by = cell)
  g <- dplyr::left_join(grp, cvq, by = "cell", relationship = "many-to-one")
  lab <- function(w, en) paste0(w, ", ", ifelse(en, "El Nino", "no El Nino"))
  out <- rbind(
    data.frame(cell = g$cell, scenario = lab("now", g$el_nino), when = "now", el_nino = g$el_nino, rain_JFM = g$rn, dekcv_JFM = g$cn, seasons = g$seasons),
    data.frame(cell = g$cell, scenario = lab("2050", g$el_nino), when = "2050", el_nino = g$el_nino, rain_JFM = g$rf,
               dekcv_JFM = ifelse(g$el_nino, g$cq, g$cf), seasons = ifelse(g$el_nino, g$all_seasons, g$seasons)))
  out[order(out$cell, out$when != "now", out$el_nino), ]
}
# One key per IHPS panel plot across waves (03i RV13; round 2 task 7, decision R8). A plot is followed across waves by
# its panel case (panel_case_id, the tracked household) and its plot code. When a split-off household keeps the same
# case and the same plot code as another household of the SAME wave, the pair names two different plots and nobody
# can tell which one continues the earlier plot: every record of that case-plot pair then gets a key of its own
# household (hhid, wave-specific), so it is never linked across waves and two plots of one wave never share a key.
panel_plot_key <- function(case_id, hhid, plot_id, wave) {
  n <- length(case_id)
  if (length(hhid) != n || length(plot_id) != n || length(wave) != n) stop("panel_plot_key: arguments of different lengths", call. = FALSE)
  if (anyNA(case_id) || anyNA(hhid) || anyNA(plot_id) || anyNA(wave)) stop("panel_plot_key: missing case, household, plot or wave", call. = FALSE)
  cp <- paste(case_id, plot_id, sep = " | ")
  hh_per_wave <- stats::ave(as.character(hhid), cp, wave, FUN = function(h) length(unique(h)))
  shared <- cp %in% cp[as.integer(hh_per_wave) > 1]
  ifelse(shared, paste("hh", hhid, plot_id, sep = " | "), paste("case", cp, sep = " | "))
}
# ---- variant-aware checks and labels (round 2 task 8, 2026-12-20) --------------------------------------------------
# Expected number of L4 cross-section plots for the active config: harvest$l4_cross_section_plots (11646 in the main
# analysis, 9918 in the nooxcart variant). Stops, naming the script and the variant, when n differs: a changed sample
# must be noticed, and the config updated only if the change is intended. Returns TRUE invisibly.
check_l4_cross_section <- function(n, cfg, where) {
  expected <- cfg$harvest$l4_cross_section_plots
  if (is.null(expected)) stop("config key missing: harvest$l4_cross_section_plots", call. = FALSE)
  v <- attr(cfg, "variant"); v <- if (is.null(v) || !nzchar(v)) "main analysis" else paste0("variant '", v, "'")
  if (!isTRUE(as.numeric(n) == as.numeric(expected)))
    stop(where, ": ", n, " L4 cross-section plots, expected ", expected, " (", v, ", config harvest$l4_cross_section_plots).",
         " The sample changed: check 02_build_sample.R; update the config only if the change is intended", call. = FALSE)
  invisible(TRUE)
}
# How the main sample treats unshelled ox-cart harvests (config harvest$main_sample_oxcart), for labels and notes:
# fixed_grain -> "unshelled ox-cart = 200 kg grain per cart" (the kg from the config), drop -> "unshelled ox-cart
# harvests dropped", wb_factor -> World Bank factor. short = TRUE gives the short form used in figure labels.
oxcart_label <- function(cfg, short = FALSE) {
  o <- cfg$harvest$main_sample_oxcart; kg <- cfg$harvest$oxcart_grain_kg_per_cart
  if (is.null(o) || !o %in% c("fixed_grain", "wb_factor", "drop"))
    stop("unknown harvest$main_sample_oxcart: '", o, "' (fixed_grain, wb_factor or drop)", call. = FALSE)
  switch(o,
         fixed_grain = if (short) paste0(kg, " kg per ox-cart") else paste0("unshelled ox-cart = ", kg, " kg grain per cart"),
         wb_factor   = if (short) "World Bank ox-cart factor" else "unshelled ox-cart = World Bank factor x shelling ratio",
         drop        = if (short) "ox-cart harvests dropped" else "unshelled ox-cart harvests dropped")
}
# Variant tag on error rows (run_all.R, after each step of a variant run): the rows of logs/errors.csv written after
# byte `offset` (the file size before the step) get " [<variant>]" added to their file column, unless they already
# end with it (03p, 03q tag their own rows). Rows before the offset are kept byte for byte. Rows that do not parse as
# the six columns time,skill,step,unit,file,error are left as they are, with a warning. Returns the number of rows
# in the step's part of the file (0 if none or untagged).
tag_variant_errors <- function(f, offset, variant) {
  if (!nzchar(variant) || !file.exists(f) || file.size(f) <= offset) return(0L)
  sz <- file.size(f); bytes <- readBin(f, "raw", sz)
  hdr <- offset == 0                                     # the step created the file: its first line is the header
  txt <- rawToChar(bytes[(offset + 1):sz])
  x <- tryCatch(utils::read.csv(text = txt, header = hdr, colClasses = "character", na.strings = character(0),
                                check.names = FALSE), error = function(e) NULL)
  if (is.null(x) || ncol(x) != 6 || nrow(x) == 0) {
    warning("errors.csv rows of variant '", variant, "' not tagged: they do not have the 6 columns time,skill,step,unit,file,error",
            call. = FALSE)
    return(0L)
  }
  tag <- paste0("[", variant, "]")
  todo <- !endsWith(x[[5]], tag)
  x[[5]][todo] <- trimws(paste(x[[5]][todo], tag))
  con <- file(f, "wb"); writeBin(bytes[seq_len(offset)], con); close(con)
  utils::write.table(x, f, sep = ",", row.names = FALSE, col.names = hdr, append = TRUE, qmethod = "double")
  nrow(x)
}
# ---- response-curve model choice (03f_response_curves.R; round 3 task 2, owner R3-3, R3-4, R3-6, 2026-12-20) ------
# The yield models compared by spatial cross-validation. rhs = the fixed predictors (character), cfg = load_cfg().
#   M1 linear model with region effects; M2 sdmTMB spatial field (district X, Y); M3 M2 + spatially varying N slope;
#   M4 as M3 on EA locations (Xe, Ye); M5 random forest (ranger) with coordinates; M6 geo-additive model (mgcv;
#   Mkondiwa et al. draft 2026-12-17): smooth N and rainfall responses + smooth spatial surface on EA locations,
#   k from config response: gam.
RC_LABELS <- c(M1 = "linear model, region effects", M2 = "sdmTMB, spatial field (district locations)",
               M3 = "sdmTMB, spatial field + spatially varying N slope (district)", M4 = "sdmTMB, spatial field + varying N slope (EA locations)",
               M5 = "random forest (ranger) with coordinates", M6 = "geo-additive model (mgcv, Mkondiwa et al. draft)")
# The M6 formula, written out with the k values of the config (kept as a function so 03f and its tests agree).
rc_gam_formula <- function(k, response = "yield") {
  stats::as.formula(sprintf("%s ~ s(N, k = %d) + s(R, k = %d) + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + s(Xe, Ye, k = %d)",
                            response, as.integer(k$k_N), as.integer(k$k_R), as.integer(k$k_xy)))
}
rc_fit <- function(id, dat, fml, cfg) {
  cut <- cfg$climate$model$mesh_cutoff_km
  switch(id,
    M1 = stats::lm(stats::update(fml, . ~ . + region), dat),
    M2 = sdmTMB::sdmTMB(fml, dat, mesh = sdmTMB::make_mesh(dat, c("X", "Y"), cutoff = cut), spatial = "on"),
    M3 = sdmTMB::sdmTMB(fml, dat, mesh = sdmTMB::make_mesh(dat, c("X", "Y"), cutoff = cut),
                        spatial = "on", spatial_varying = ~ 0 + N),
    M4 = { de <- dplyr::mutate(dat, X = Xe, Y = Ye)
           sdmTMB::sdmTMB(fml, de, mesh = sdmTMB::make_mesh(de, c("X", "Y"), cutoff = cut),
                          spatial = "on", spatial_varying = ~ 0 + N) },
    M5 = ranger::ranger(stats::update(fml, . ~ N + R + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + Xe + Ye), dat,
                        num.trees = cfg$weather_retest$rf_trees, min.node.size = cfg$weather_retest$rf_min_node, seed = cfg$seed),
    M6 = mgcv::gam(rc_gam_formula(cfg$response$gam, response = deparse(fml[[2]])), data = dat, method = "REML"),
    stop("rc_fit: unknown model id '", id, "'", call. = FALSE))
}
# Predictions (on the scale of the fitted response) for new data nd. The model's package is loaded first so that
# its predict method is registered (a later step may read interim/rc_model_choice.rds without loading it).
rc_predict <- function(id, m, nd) {
  pkg <- switch(id, M1 = "stats", M5 = "ranger", M6 = "mgcv", "sdmTMB")
  if (!requireNamespace(pkg, quietly = TRUE)) stop("rc_predict: install.packages('", pkg, "')", call. = FALSE)
  if (id == "M4") nd <- dplyr::mutate(nd, X = Xe, Y = Ye)
  out <- switch(id, M1 = stats::predict(m, nd), M5 = stats::predict(m, nd)$predictions,
                M6 = mgcv::predict.gam(m, nd), stats::predict(m, newdata = nd)$est)
  as.numeric(out)
}
# Fit sample of the yield models of the spatial-model counterfactual (owner R4-2, 2026-12-21; config response:
# fit_sample). "all" = round 3: every plot of the 03f sample (0N plots and fertilised plots) enters the fits.
# "fertilised" = R4-2: only fertilised plots with an N rate inside n_window (filters: n_window_kg_ha, 10-300 kg N/ha)
# enter the fits; yield at N = 0 is then PREDICTED by extrapolating the fitted N response below the lowest fitted N.
# Returns a logical vector, one value per row of dat (TRUE = the row may be used to fit a model).
RC_FIT_SAMPLES <- c("all", "fertilised")
rc_fit_rows <- function(dat, fit_sample, n_window) {
  if (length(fit_sample) != 1 || !fit_sample %in% RC_FIT_SAMPLES)
    stop("config response: fit_sample must be one of ", paste(RC_FIT_SAMPLES, collapse = ", "), "; got '", paste(fit_sample, collapse = ", "), "'", call. = FALSE)
  if (!"N" %in% names(dat) || anyNA(dat$N)) stop("rc_fit_rows: dat needs column N without NA", call. = FALSE)
  if (fit_sample == "all") return(rep(TRUE, nrow(dat)))
  n_window <- as.numeric(unlist(n_window))
  if (length(n_window) != 2 || anyNA(n_window) || n_window[1] <= 0 || n_window[1] > n_window[2])
    stop("rc_fit_rows: n_window must be two N rates (kg/ha), 0 < lower <= upper; got ", paste(n_window, collapse = ", "), call. = FALSE)
  dat$N > 0 & dat$N >= n_window[1] & dat$N <= n_window[2]
}
# Candidates of the Fig 8 counterfactual PICK (fix round 1 of R4-2, controller ruling 2026-12-21). rp = config
# response:. counterfactual_candidates when set, else curve_candidates (round 3). With fit_sample = fertilised the
# zero-N yield must come from a fitted N response ("predicting 0N from their slope", owner R4-2): the random forest
# (M5) has no slope (at N = 0 it returns the yield of the lowest fitted N rates), so it may not be a candidate there;
# it stays in the CV tables as a benchmark and in MA1 as a sensitivity row. Returns the candidate ids.
RC_NO_SLOPE <- "M5"
rc_pick_candidates <- function(rp, fit_sample) {
  # fix round 2 (review minor 4): fit_sample = all reproduces round 3, so it always uses curve_candidates (M2-M6)
  cc <- if (!identical(fit_sample, "all") && !is.null(rp$counterfactual_candidates)) unlist(rp$counterfactual_candidates) else unlist(rp$curve_candidates)
  if (!length(cc)) stop("config response: counterfactual_candidates (or curve_candidates) is empty", call. = FALSE)
  if (!all(cc %in% names(RC_LABELS))) stop("config response: unknown candidate ids ", paste(setdiff(cc, names(RC_LABELS)), collapse = ", "), call. = FALSE)
  if (identical(fit_sample, "fertilised") && any(cc %in% RC_NO_SLOPE))
    stop("config response: with fit_sample = fertilised the counterfactual candidates must have an N slope; remove ",
         paste(intersect(cc, RC_NO_SLOPE), collapse = ", "), " (owner R4-2, fix round 1)", call. = FALSE)
  cc
}
# The training set of a counterfactual yield model: the rows of dat that rc_fit_rows() allows. With fit_sample =
# "fertilised" it fails loudly if a 0N row would reach a fit (review focus 1 of round 4).
rc_train_set <- function(dat, fit_sample, n_window) {
  tr <- dat[rc_fit_rows(dat, fit_sample, n_window), , drop = FALSE]
  if (fit_sample == "fertilised" && any(tr$N <= 0)) stop("rc_train_set: a 0N plot reached the training set", call. = FALSE)
  if (!nrow(tr)) stop("rc_train_set: no plot left to fit (fit_sample = ", fit_sample, ")", call. = FALSE)
  tr
}
# Spatial-block cross-validation with OUT-OF-FOLD predictions. dat has `yield` and `block`; for each block b and model
# id, fit_fun(id, dat[block != b & train, ]) is predicted on ALL plots dat[block == b, ] with pred_fun(id, m, test).
# train (logical, one per row; default all TRUE) restricts the FIT to some plots (round 4, R4-2: fertilised plots in
# the N window, rc_fit_rows()); the withheld block is still predicted in full, so the 0N plots get an out-of-fold
# prediction from a model that saw neither their block nor any 0N plot. rmse = RMSE over the withheld plots that
# are in the fit sample (train TRUE; n_scored of them), so the model choice is scored on the population the model
# is fitted to; n_test = all withheld plots. A failed fit or prediction gives NA for that block (rmse) and its plots
# (pred) and calls on_error(id, b, message): the caller logs it; nothing is dropped silently. on_block(i, n) is
# called after each block (progress lines).
# Returns list(cv = model x block: n_test, n_scored, rmse; oof = one row per plot x model: row (row of dat), block, model, pred).
cv_oof <- function(dat, ids, fit_fun, pred_fun, on_error = function(id, b, msg) NULL, on_block = function(i, n) NULL,
                   train = rep(TRUE, nrow(dat))) {
  if (!all(c("yield", "block") %in% names(dat))) stop("cv_oof: dat needs columns yield and block", call. = FALSE)
  if (anyNA(dat$block)) stop("cv_oof: plots without a block", call. = FALSE)
  if (!is.logical(train) || length(train) != nrow(dat) || anyNA(train)) stop("cv_oof: train must be TRUE/FALSE for every row of dat", call. = FALSE)
  bl <- sort(unique(dat$block)); cv <- list(); oof <- list()
  for (i in seq_along(bl)) {
    b <- bl[i]; te_i <- which(dat$block == b)
    tr <- dat[dat$block != b & train, , drop = FALSE]; te <- dat[te_i, , drop = FALSE]
    sc <- train[te_i]                                   # withheld plots that count in the RMSE
    for (id in ids) {
      pr <- tryCatch({
        m <- fit_fun(id, tr); v <- pred_fun(id, m, te)
        if (length(v) != nrow(te)) stop("prediction has ", length(v), " values for ", nrow(te), " plots")
        if (anyNA(v)) stop(sum(is.na(v)), " predictions are NA")
        v
      }, error = function(e) { on_error(id, b, conditionMessage(e)); rep(NA_real_, nrow(te)) })
      cv[[length(cv) + 1]]   <- data.frame(model = id, block = b, n_test = nrow(te), n_scored = sum(sc),
                                           rmse = if (any(sc)) sqrt(mean((te$yield[sc] - pr[sc])^2)) else NA_real_,
                                           stringsAsFactors = FALSE)
      oof[[length(oof) + 1]] <- data.frame(row = te_i, block = b, model = id, pred = pr, stringsAsFactors = FALSE)
    }
    on_block(i, length(bl))
  }
  list(cv = do.call(rbind, cv), oof = do.call(rbind, oof))
}
# Prediction error of one set of plots: weighted (w) means of observed and predicted yield, bias = mean(pred - obs)
# (positive = the model over-predicts), bias in % of the observed mean, RMSE; ess = effective sample size of the
# weights. Plots without a prediction (failed CV fit) are left out and counted in n_no_pred.
bias_stats <- function(obs, pred, w = rep(1, length(obs))) {
  stopifnot(length(obs) == length(pred), length(w) == length(obs))
  ok <- !is.na(obs) & !is.na(pred) & !is.na(w)
  o <- obs[ok]; p <- pred[ok]; ww <- w[ok]
  if (!length(o) || sum(ww) <= 0) return(data.frame(n = length(o), n_no_pred = sum(!ok), ess = NA_real_, mean_obs = NA_real_,
                                                    mean_pred = NA_real_, bias = NA_real_, bias_pct = NA_real_, rmse = NA_real_))
  wm <- function(x) sum(ww * x) / sum(ww)
  mo <- wm(o); b <- wm(p - o)
  data.frame(n = length(o), n_no_pred = sum(!ok), ess = sum(ww)^2 / sum(ww^2), mean_obs = mo, mean_pred = wm(p),
             bias = b, bias_pct = 100 * b / mo, rmse = sqrt(wm((p - o)^2)))
}
# Out-of-fold bias table (RC6): model x group (pooled, each wave, each region) x target:
#   "0N plots"                                 unfertilised plots, unweighted
#   "0N plots reweighted to fertilised"        unfertilised plots with weights w0 (entropy balancing, ATT)
#   "fertilised plots at observed N"           fertilised plots, unweighted
# oof = cv_oof()$oof; dat = the CV data (yield, N, wave, region; row = its row number); w0 = weight of every row of
# dat (fertilised rows are not used with it). Joins assert one dat row per oof row.
oof_bias_table <- function(oof, dat, w0, groups = c("wave", "region")) {
  stopifnot(length(w0) == nrow(dat))
  info <- data.frame(row = seq_len(nrow(dat)), yield = dat$yield, fert = dat$N > 0, w0 = w0)
  for (g in groups) info[[g]] <- as.character(dat[[g]])
  x <- merge(oof, info, by = "row", all.x = TRUE, sort = FALSE)
  if (nrow(x) != nrow(oof) || anyNA(x$yield)) stop("oof_bias_table: oof rows without a plot of dat", call. = FALSE)
  tg <- list(`0N plots` = list(sel = function(z) !z$fert, w = function(z) rep(1, nrow(z))),
             `0N plots reweighted to fertilised` = list(sel = function(z) !z$fert, w = function(z) z$w0),
             `fertilised plots at observed N` = list(sel = function(z) z$fert, w = function(z) rep(1, nrow(z))))
  out <- list()
  for (mdl in unique(x$model)) {
    xm <- x[x$model == mdl, ]
    grp <- c(list(list(group = "pooled", level = "all", rows = rep(TRUE, nrow(xm)))),
             unlist(lapply(groups, function(g) lapply(sort(unique(xm[[g]])), function(l)
               list(group = g, level = l, rows = xm[[g]] %in% l))), recursive = FALSE))
    for (gg in grp) for (tn in names(tg)) {
      z <- xm[gg$rows, ]; z <- z[tg[[tn]]$sel(z), ]
      # weights: the reweighted target uses the POOLED entropy-balancing weights in every group (no per-group rebalancing)
      out[[length(out) + 1]] <- cbind(data.frame(model = mdl, group = gg$group, level = gg$level, target = tn,
                                                 weights = if (tn == "0N plots reweighted to fertilised") "pooled ebal" else "none",
                                                 stringsAsFactors = FALSE),
                                      bias_stats(z$yield, z$pred, tg[[tn]]$w(z)))
    }
  }
  do.call(rbind, out)
}
# Tie-break targets of the model choice (config response: tie_break_target) and their RC6 target names.
RC_TIE_TARGETS <- c(`0N` = "0N plots", `0N_reweighted` = "0N plots reweighted to fertilised",
                    fertilised = "fertilised plots at observed N")
# Pooled out-of-fold bias of every model for one tie-break target, from the RC6 table (oof_bias_table()):
# model, bias0, bias0_pct (bias0 = the bias used to break ties, whatever the target).
tie_bias <- function(rc6, target) {
  if (length(target) != 1 || !target %in% names(RC_TIE_TARGETS))
    stop("tie_break_target must be one of ", paste(names(RC_TIE_TARGETS), collapse = ", "), "; got '", paste(target, collapse = ", "), "'", call. = FALSE)
  x <- rc6[rc6$group == "pooled" & rc6$target == RC_TIE_TARGETS[[target]], c("model", "bias", "bias_pct")]
  if (anyDuplicated(x$model)) stop("tie_bias: more than one pooled row per model", call. = FALSE)
  data.frame(model = x$model, bias0 = x$bias, bias0_pct = x$bias_pct, stringsAsFactors = FALSE)
}
# Cross-validated R^2 of every model from the out-of-fold predictions (round 3 final fix I5, 2026-12-21):
#   R^2 = 1 - SSE / SST, SSE = sum (y - oof prediction)^2, SST = sum (y - mean y)^2 over the same plots,
# pooled (all plots) and on the 0N plots (SST around the 0N mean). Plots without a prediction (failed CV fit) are
# left out. oof = cv_oof()$oof; dat = the CV data (yield, N). Returns model, cv_r2, cv_r2_0N, cv_r2_fert (round 4:
# fertilised plots, N > 0, SST around their mean; with fit_sample = fertilised this is the population the models are
# fitted to, while cv_r2_0N measures the extrapolation to N = 0).
oof_r2 <- function(oof, dat) {
  info <- data.frame(row = seq_len(nrow(dat)), yield = dat$yield, zeroN = dat$N == 0)
  x <- merge(oof, info, by = "row", all.x = TRUE, sort = FALSE)
  if (nrow(x) != nrow(oof) || anyNA(x$yield)) stop("oof_r2: oof rows without a plot of dat", call. = FALSE)
  r2 <- function(y, p) { ok <- !is.na(p); y <- y[ok]; p <- p[ok]
                         if (length(y) < 2) NA_real_ else 1 - sum((y - p)^2) / sum((y - mean(y))^2) }
  do.call(rbind, lapply(unique(x$model), function(mdl) { z <- x[x$model == mdl, ]
    data.frame(model = mdl, cv_r2 = r2(z$yield, z$pred), cv_r2_0N = r2(z$yield[z$zeroN], z$pred[z$zeroN]),
               cv_r2_fert = r2(z$yield[!z$zeroN], z$pred[!z$zeroN]), stringsAsFactors = FALSE) }))
}
# Convergence checks of a fitted yield model (round 3 final fix I4, 2026-12-21): sdmTMB models (M2-M4) ->
# sdmTMB::sanity(); sanity_ok = all checks passed, sanity_flags = the checks that failed ("" when all passed).
# Other models (lm, GAM, random forest): sanity_ok = NA, sanity_flags = "not applicable (<kind>)".
rc_sanity <- function(id, m) {
  if (!id %in% c("M2", "M3", "M4")) {
    kind <- switch(id, M1 = "linear model", M5 = "random forest", M6 = "mgcv GAM", "not an sdmTMB model")
    return(list(sanity_ok = NA, sanity_flags = paste0("not applicable (", kind, ")")))
  }
  san <- sdmTMB::sanity(m, silent = TRUE)
  bad <- setdiff(names(san)[vapply(san, function(v) isFALSE(v), logical(1))], "all_ok")
  list(sanity_ok = isTRUE(san$all_ok), sanity_flags = paste(bad, collapse = ", "))
}
# Model choice (owner R3-4): among the candidate models with no failed CV block, the lowest mean RMSE wins; models
# within tol (1% = 0.01) of that RMSE are tied and the tie goes to the smallest |out-of-fold bias| of the tie-break
# target (default: 0N plots, pooled, unweighted; `what` names it in the rule text). choice: model, rmse,
# failed_blocks; bias0: model, bias0, bias0_pct (tie_bias()). Returns list(pick, table): table
# = choice + bias0, bias0_pct, rmse_vs_best_pct (vs the best of ALL models), tie, rule, chosen.
pick_model <- function(choice, bias0, candidates, tol = 0.01, what = "bias at 0N") {
  if (anyDuplicated(choice$model) || anyDuplicated(bias0$model)) stop("pick_model: one row per model expected", call. = FALSE)
  tb <- merge(choice, bias0[, c("model", "bias0", "bias0_pct")], by = "model", all.x = TRUE, sort = FALSE)
  if (nrow(tb) != nrow(choice)) stop("pick_model: bias0 join changed the number of models", call. = FALSE)
  ok <- tb$model %in% candidates & tb$failed_blocks == 0 & !is.na(tb$rmse)
  if (!any(ok)) stop("pick_model: no candidate model has a complete cross-validation", call. = FALSE)
  best_c <- min(tb$rmse[ok])
  tb$tie <- ok & tb$rmse <= best_c * (1 + tol)
  ab <- ifelse(is.na(tb$bias0), Inf, abs(tb$bias0))
  tied <- which(tb$tie)
  pick <- tb$model[tied[order(ab[tied], tb$rmse[tied])][1]]
  pct <- paste0(100 * tol, "%")
  # tie-break bias missing for every tied model (e.g. entropy balancing failed): the tie falls to the lowest RMSE,
  # and the rule says so; tie_bias_ok = FALSE lets the caller stop or blank the pick
  no_bias <- length(tied) > 1 && all(is.na(tb$bias0[tied]))
  tb$rule <- ifelse(!tb$model %in% candidates, "not a candidate (baseline)",
             ifelse(tb$failed_blocks > 0 | is.na(tb$rmse), "excluded: failed CV blocks",
             ifelse(!tb$tie, paste0("RMSE more than ", pct, " above the best candidate"),
             ifelse(rep(sum(tb$tie) == 1, nrow(tb)), "lowest CV RMSE (no tie)",
             ifelse(rep(no_bias, nrow(tb)),
                    ifelse(tb$model == pick, paste0("tied within ", pct, "; ", what, " unavailable -> lowest RMSE"),
                           paste0("tied within ", pct, "; ", what, " unavailable; higher RMSE")),
             ifelse(tb$model == pick, paste0("tied within ", pct, " of the best RMSE; smallest |", what, "|"),
                    paste0("tied within ", pct, "; larger |", what, "|")))))))
  tb$chosen <- tb$model == pick
  tb$rmse_vs_best_pct <- round(100 * (tb$rmse / min(tb$rmse, na.rm = TRUE) - 1), 2)
  list(pick = pick, table = tb[order(tb$rmse), ], tie_bias_ok = !no_bias)
}
# Can the cached spatial CV (interim/rc_cv.rds) be reused? Only when the signature (sample size, yield sum, formula,
# blocks, models, model settings) is identical AND the plots are the same, in the same order, with the same yield
# and N, row for row: the cached out-of-fold predictions are attached by row position. cc = the cache (or NULL),
# sig = the current signature, rows = data frame of the plot key + yield + N in the current row order.
# Returns list(ok, reason).
cv_cache_check <- function(cc, sig, rows) {
  norm <- function(x) { x <- as.data.frame(x, stringsAsFactors = FALSE); rownames(x) <- NULL; x }
  if (is.null(cc)) return(list(ok = FALSE, reason = "no cache file"))
  if (is.null(cc$oof) || is.null(cc$rows)) return(list(ok = FALSE, reason = "cache without out-of-fold predictions or plot rows (older format)"))
  if (!identical(cc$sig, sig)) {
    nm <- union(names(sig), names(cc$sig))
    dif <- nm[!vapply(nm, function(k) identical(cc$sig[[k]], sig[[k]]), logical(1))]
    return(list(ok = FALSE, reason = paste0("signature differs in: ", paste(dif, collapse = ", "))))
  }
  if (!identical(norm(cc$rows), norm(rows))) {
    same_set <- nrow(cc$rows) == nrow(rows) && identical(norm(cc$rows)[do.call(order, unname(as.list(norm(cc$rows)))), , drop = FALSE] |> norm(),
                                                         norm(rows)[do.call(order, unname(as.list(norm(rows)))), , drop = FALSE] |> norm())
    return(list(ok = FALSE, reason = if (same_set) "same plots in a different row order" else "plot key, yield or N differ row for row"))
  }
  list(ok = TRUE, reason = "same signature and the same plots in the same order")
}
# Curve-model choice (round 2 rule, kept for the curves by the fix round 2 ruling of 2026-12-20): among
# candidates with a complete CV, the lowest mean RMSE; models within tol of it are tied and the tie goes to the
# lower complexity (M1 < M2 < ... < M6). choice: model, rmse, failed_blocks. Returns the model id.
RC_COMPLEXITY <- c(M1 = 1, M2 = 2, M3 = 3, M4 = 4, M5 = 5, M6 = 6)
pick_curve_model <- function(choice, candidates, tol = 0.01) {
  if (!all(candidates %in% names(RC_COMPLEXITY))) stop("pick_curve_model: unknown candidates ",
    paste(setdiff(candidates, names(RC_COMPLEXITY)), collapse = ", "), call. = FALSE)
  cand <- choice[choice$model %in% candidates & choice$failed_blocks == 0 & !is.na(choice$rmse), ]
  if (!nrow(cand)) stop("pick_curve_model: no curve candidate has a complete cross-validation", call. = FALSE)
  tied <- cand[cand$rmse <= min(cand$rmse) * (1 + tol), ]
  tied$model[order(RC_COMPLEXITY[tied$model], tied$rmse)][1]
}
# Claims the manuscript text makes about the results (round 3 task 4 fix round 1, review I5): a named logical
# vector, TRUE = the claim holds in these tables. In the MAIN run (variant "") any FALSE stops the script loudly,
# because the text would be wrong; in a VARIANT run it prints a NOTE and calls log_fun(msg) (06 writes an
# errors.csv row), so that the variant run finishes. Returns TRUE when every claim holds, FALSE otherwise.
text_claims_check <- function(claims, variant = Sys.getenv("PFPN_VARIANT", ""), log_fun = function(msg) NULL) {
  if (!is.logical(claims) || is.null(names(claims)) || anyNA(claims)) stop("text_claims_check: claims must be a named logical vector without NA", call. = FALSE)
  bad <- names(claims)[!claims]
  if (!length(bad)) return(TRUE)
  msg <- paste0("the manuscript text no longer matches the tables: ", paste(bad, collapse = "; "),
                " - update Results, Methods and captions (drafts/src/NF_analysis_PFPN_Malawi.md)")
  if (!nzchar(variant)) stop(msg, call. = FALSE)
  message("NOTE (variant ", variant, "): ", msg)
  log_fun(msg)
  FALSE
}
# Posterior-style draws of the linear predictor of a GAM (M6 curves, fix round 1): coefficients drawn from a
# multivariate normal with mean coef(m) and the covariance corrected for smoothing-parameter uncertainty
# (vcov(m, unconditional = TRUE), Vc; Vp when Vc is not available), times the prediction matrix of nd
# (predict(type = "lpmatrix")). Returns a matrix nrow(nd) x nsim on the scale of the model's response. Uses the
# R random-number stream: call set.seed() before.
gam_draws <- function(m, nd, nsim) {
  B <- gam_coef_draws(m, nsim)
  X <- mgcv::predict.gam(m, nd, type = "lpmatrix")
  X %*% t(B)
}
# The coefficient draws of gam_draws() alone (nsim x coefficients), so that a caller can reuse ONE set of draws for many
# prediction matrices (03s: the same draws at every N of the curve grid). Same random-number use as gam_draws().
gam_coef_draws <- function(m, nsim) {
  if (!requireNamespace("mgcv", quietly = TRUE)) stop("gam_coef_draws: install.packages('mgcv')", call. = FALSE)
  V <- if (!is.null(m$Vc)) mgcv::vcov.gam(m, unconditional = TRUE) else mgcv::vcov.gam(m)
  b <- stats::coef(m)
  L <- tryCatch(chol(V), error = function(e) stop("gam_draws: covariance not positive definite: ", conditionMessage(e), call. = FALSE))
  matrix(stats::rnorm(nsim * length(b)), nsim) %*% L + matrix(b, nsim, length(b), byrow = TRUE)
}
# Coefficient table of a GAM for RC2: parametric terms (estimate, std.error, Wald 95% conf.low / conf.high, p.value)
# and one row per smooth (edf, p.value), from summary.gam. Same column names as sdmTMB::tidy() where they overlap (06 reads them).
gam_coef_table <- function(m) {
  s <- mgcv::summary.gam(m)
  pt <- s$p.table; st <- s$s.table
  z <- stats::qnorm(0.975)
  rbind(data.frame(term = rownames(pt), type = "parametric", estimate = pt[, 1], std.error = pt[, 2],
                   conf.low = pt[, 1] - z * pt[, 2], conf.high = pt[, 1] + z * pt[, 2], edf = NA_real_,
                   p.value = pt[, 4], stringsAsFactors = FALSE),
        data.frame(term = rownames(st), type = "smooth", estimate = NA_real_, std.error = NA_real_, conf.low = NA_real_,
                   conf.high = NA_real_, edf = st[, "edf"], p.value = st[, "p-value"], stringsAsFactors = FALSE), make.row.names = FALSE)
}
# ---- model-based AE-N (03r_model_ae.R; round 3 task 3, owner R3-5, 2026-12-20) -------------------------------------
# Set the N rate of new data and recompute the predictors built from it in 03f (N2 = N^2 / 100, NR = N R / 100,
# NCV = N CV / 100), so that a counterfactual "same plot at N = 0" changes every N term together. n = one value or one
# per row.
rc_set_n <- function(nd, n) {
  if (!length(n) %in% c(1, nrow(nd))) stop("rc_set_n: n has ", length(n), " values for ", nrow(nd), " rows", call. = FALSE)
  nd$N <- rep_len(n, nrow(nd))
  nd$N2 <- nd$N^2 / 100
  if ("R" %in% names(nd)) nd$NR <- nd$N * nd$R / 100
  if ("CV" %in% names(nd)) nd$NCV <- nd$N * nd$CV / 100
  nd
}
# Per-plot AE-N of a fitted 03f model (point prediction): (prediction at the plot's own N - prediction at N = 0) / N,
# every other covariate as observed, kg grain per kg N. NA for unfertilised plots (N = 0).
rc_plot_ae <- function(id, m, nd) {
  if (!"N" %in% names(nd) || anyNA(nd$N) || any(nd$N < 0)) stop("rc_plot_ae: N missing or negative", call. = FALSE)
  ae <- rep(NA_real_, nrow(nd)); f <- which(nd$N > 0)
  if (!length(f)) return(ae)
  x1 <- rc_set_n(nd[f, , drop = FALSE], nd$N[f]); x0 <- rc_set_n(x1, 0)
  ae[f] <- (rc_predict(id, m, x1) - rc_predict(id, m, x0)) / x1$N
  ae
}
# Draws from a multivariate normal (mean mu, covariance V), one draw per row (no MASS needed).
mvn_draws <- function(mu, V, n) {
  L <- tryCatch(chol(V), error = function(e) stop("mvn_draws: covariance not positive definite: ", conditionMessage(e), call. = FALSE))
  matrix(stats::rnorm(n * length(mu)), n) %*% L + matrix(mu, n, length(mu), byrow = TRUE)
}
# Parameter draws of the per-plot AE-N of a fitted 03f model: a matrix (fertilised plots) x nsim; attr "rows" = their
# rows in nd. The plot at its own N and at N = 0 are predicted with the SAME draw, so the difference carries the
# uncertainty of the N response only through the parameters that touch N.
#   M1 lm: coefficients ~ MVN(coef, vcov) x model matrix; M2-M4 sdmTMB: predict(newdata, nsim) (joint precision of
#   fixed and random effects); M6 GAM: gam_draws() (coefficients ~ MVN(coef, Vc) x lpmatrix). M5 (forest) has no
#   parameter draws: use rc_ae_boot(). Uses the R random-number stream: call set.seed() before.
rc_ae_draws <- function(id, m, nd, nsim) {
  if (!"N" %in% names(nd) || anyNA(nd$N) || any(nd$N < 0)) stop("rc_ae_draws: N missing or negative", call. = FALSE)
  f <- which(nd$N > 0)
  if (!length(f)) stop("rc_ae_draws: no fertilised plot", call. = FALSE)
  x1 <- rc_set_n(nd[f, , drop = FALSE], nd$N[f]); x0 <- rc_set_n(x1, 0)
  both <- rbind(x1, x0); n <- nrow(x1)
  S <- switch(id,
    M1 = { X <- stats::model.matrix(stats::delete.response(stats::terms(m)), both, xlev = m$xlevels)
           X %*% t(mvn_draws(stats::coef(m), stats::vcov(m), nsim)) },
    M2 = , M3 = , M4 = { if (!requireNamespace("sdmTMB", quietly = TRUE)) stop("rc_ae_draws: install.packages('sdmTMB')", call. = FALSE)
                         b2 <- if (id == "M4") dplyr::mutate(both, X = Xe, Y = Ye) else both
                         stats::predict(m, newdata = b2, nsim = nsim) },
    M6 = gam_draws(m, both, nsim),
    M5 = stop("rc_ae_draws: a random forest (M5) has no parameter draws; use rc_ae_boot()", call. = FALSE),
    stop("rc_ae_draws: unknown model id '", id, "'", call. = FALSE))
  S <- as.matrix(S)
  if (nrow(S) != 2 * n || ncol(S) != nsim) stop("rc_ae_draws: draws have ", nrow(S), " x ", ncol(S), ", expected ", 2 * n, " x ", nsim, call. = FALSE)
  out <- (S[seq_len(n), , drop = FALSE] - S[n + seq_len(n), , drop = FALSE]) / x1$N
  attr(out, "rows") <- f
  out
}
# 95% interval of the mean AE per wave (and pooled) from per-plot draws A (plots x draws): the mean over the wave's
# plots of each draw, then its 2.5 and 97.5 percentiles. Returns wave, ci_low, ci_high, draws_mean, n_draws.
wave_draw_ci <- function(A, wave, probs = c(0.025, 0.975)) {
  if (nrow(A) != length(wave)) stop("wave_draw_ci: ", nrow(A), " rows of draws for ", length(wave), " waves", call. = FALSE)
  g <- split(seq_len(nrow(A)), as.character(wave)); g$pooled <- seq_len(nrow(A))
  do.call(rbind, lapply(names(g), function(w) {
    mw <- colMeans(A[g[[w]], , drop = FALSE])
    data.frame(wave = w, ci_low = unname(stats::quantile(mw, probs[1])), ci_high = unname(stats::quantile(mw, probs[2])),
               draws_mean = mean(mw), n_draws = length(mw), stringsAsFactors = FALSE)
  }))
}
# Spatial-block bootstrap of the mean AE per wave for a model without parameter draws (M5; also works for any id):
# blocks drawn with replacement (block_boot_rows()), the model refitted with fit_fun(id, data) on the drawn rows, AE of
# the drawn fertilised plots (rc_plot_ae()), mean per wave (wave_mean_ae()). A failed refit calls on_error(b, message)
# and is left out; on_progress(b, B) after each refit. Seed seed + b in refit b. Returns refit, wave, estimate, n.
rc_ae_boot <- function(id, dat, fit_fun, block, B, seed, on_error = function(b, msg) NULL, on_progress = function(b, B) NULL) {
  if (length(block) != nrow(dat) || anyNA(block)) stop("rc_ae_boot: one block per plot needed", call. = FALSE)
  out <- list()
  for (b in seq_len(B)) {
    set.seed(seed + b)
    r <- block_boot_rows(block)
    out[[b]] <- tryCatch({
      db <- dat[r, , drop = FALSE]; m <- fit_fun(id, db)
      cbind(refit = b, wave_mean_ae(rc_plot_ae(id, m, db), db$wave))
    }, error = function(e) { on_error(b, conditionMessage(e)); NULL })
    on_progress(b, B)
  }
  do.call(rbind, out)
}
# Covariates X of the causal forest, from the forest-method table (rf_ae_data(): seed coded 1 local, 2 OPV, 3 hybrid):
# R (Jan-Mar rain, mm), CV (dekadal CV), seed_OPV, seed_hybrid, OM_used, log_area, year, X, Y (km). Numeric matrix.
cf_covariates <- function(d) {
  need <- c("rain_JFM", "dekcv_JFM", "seed", "OM_used", "log_area", "year", "X", "Y")
  if (!all(need %in% names(d))) stop("cf_covariates: missing ", paste(setdiff(need, names(d)), collapse = ", "), call. = FALSE)
  if (!all(d$seed %in% 1:3)) stop("cf_covariates: seed must be coded 1 (local), 2 (OPV), 3 (hybrid)", call. = FALSE)
  x <- cbind(R = d$rain_JFM, CV = d$dekcv_JFM, seed_OPV = as.numeric(d$seed == 2), seed_hybrid = as.numeric(d$seed == 3),
             OM_used = as.numeric(d$OM_used), log_area = d$log_area, year = as.numeric(d$year), X = d$X, Y = d$Y)
  if (anyNA(x)) stop("cf_covariates: missing values in ", paste(colnames(x)[colSums(is.na(x)) > 0], collapse = ", "), call. = FALSE)
  x
}
# Causal forest AE-N (grf; owner R3-3, R3-5): average partial effect on the fertilised plots (W > 0) of each wave and
# pooled, grf::average_treatment_effect(cf, target.sample = "all", subset = ...) (AIPW). With a continuous W grf fits a
# partially linear model, Y = m(X) + tau(X) (W - e(X)) + error: tau(x) is the slope of a STRAIGHT LINE of yield on N
# among plots similar in X, fitted over their whole N range (the local effect is taken as constant in N). The estimate
# is the average of tau(X) over the subset: not (Y(N) - Y(0)) / N and not a derivative at the plot's own N rate.
# 95% CI = estimate +/- 1.96 SE.
# Returns wave, estimate, se, ci_low, ci_high, plots.
cf_ape_by_wave <- function(cf, wave, W) {
  if (!requireNamespace("grf", quietly = TRUE)) stop("cf_ape_by_wave: install.packages('grf')", call. = FALSE)
  if (length(wave) != length(W)) stop("cf_ape_by_wave: wave and W differ in length", call. = FALSE)
  ws <- c(sort(unique(as.character(wave))), "pooled")
  do.call(rbind, lapply(ws, function(w) {
    s <- W > 0 & (w == "pooled" | as.character(wave) == w)
    a <- grf::average_treatment_effect(cf, target.sample = "all", subset = s)
    data.frame(wave = w, estimate = unname(a[["estimate"]]), se = unname(a[["std.err"]]),
               ci_low = unname(a[["estimate"]] - 1.96 * a[["std.err"]]), ci_high = unname(a[["estimate"]] + 1.96 * a[["std.err"]]),
               plots = sum(s), stringsAsFactors = FALSE)
  }))
}
# ---- per-wave response curves of every counterfactual model (03s; NF round 4 task 3, owner R4-3, 2026-12-21) -----------
# Fit cache of the counterfactual yield models M1-M6 (interim/fits/<id>.rds). A fit is reused only when its signature
# (training rows and their predictor values, model formula, GAM basis sizes, mesh cutoff, forest settings, seed) is
# identical to the one of the training set at hand; otherwise it is refitted and saved again. The cache never decides
# a result: the same fit is obtained either way, only faster.
RC_DATA_COLS <- c("yield", "N", "N2", "R", "R2", "CV", "NR", "NCV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "t",
                  "region", "X", "Y", "Xe", "Ye")
rc_fit_sig <- function(train, fml, cfg) {
  if (!requireNamespace("rlang", quietly = TRUE)) stop("rc_fit_sig: install.packages('rlang')", call. = FALSE)
  miss <- setdiff(RC_DATA_COLS, names(train))
  if (length(miss)) stop("rc_fit_sig: training data lacks ", paste(miss, collapse = ", "), call. = FALSE)
  # final review m9: the code of rc_fit() (model definitions) is part of the signature, so an edit of a model invalidates the cached fits
  list(n = nrow(train), data_hash = rlang::hash(as.data.frame(train[, RC_DATA_COLS])), code_hash = rlang::hash(paste(deparse(rc_fit), collapse = "\n")),
       formula = paste(deparse(fml), collapse = " "), gam = cfg$response$gam, mesh_cutoff_km = cfg$climate$model$mesh_cutoff_km,
       rf = cfg$weather_retest[c("rf_trees", "rf_min_node")], seed = cfg$seed, cache_version = 2L)
}
# Returns list(model, reused (TRUE = read from the cache), minutes (fit time; that of the cached fit when reused), file).
# model_in: an already fitted model of the same training set (e.g. the 03f pick) to save instead of refitting.
# The formula gets a small empty environment before the fit: a formula built at the top level of a script carries that
# script's whole environment, which saveRDS() would write into every fit (about 100 MB each in the first 03s run;
# cache_version 2 in rc_fit_sig() refits those). Every variable of the models is a column of `train`, so nothing changes.
rc_fit_cached <- function(id, train, fml, cfg, dir, model_in = NULL) {
  sig <- rc_fit_sig(train, fml, cfg)
  environment(fml) <- new.env(parent = baseenv())
  f <- file.path(dir, paste0(id, ".rds"))
  if (file.exists(f)) {
    old <- readRDS(f)
    if (identical(old$id, id) && identical(old$sig, sig)) return(list(model = old$model, reused = TRUE, minutes = old$minutes, file = f))
  }
  t1 <- Sys.time()
  m <- if (!is.null(model_in)) model_in else rc_fit(id, train, fml, cfg)
  mins <- as.numeric(difftime(Sys.time(), t1, units = "mins"))
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  saveRDS(list(id = id, label = RC_LABELS[[id]], model = m, sig = sig, n_fit = nrow(train), minutes = mins, created = Sys.time(),
               predict = "rc_predict(id, model, newdata) from scripts/lib_nf_revision.R (kg/ha)"), f)
  list(model = m, reused = FALSE, minutes = mins, file = f)
}
# Groups of plots for the per-wave curves: every survey wave x area (area = Malawi, i.e. all plots of the wave, and each
# region). Returns a named list of row indices; names "wave|area". A wave x region with no plot gets no entry.
pd_groups <- function(wave, region, regions = c("North", "Central", "South")) {
  if (length(wave) != length(region)) stop("pd_groups: wave and region differ in length", call. = FALSE)
  out <- list()
  for (w in sort(unique(wave))) {
    out[[paste0(w, "|Malawi")]] <- which(wave == w)
    for (r in regions) { i <- which(wave == w & region %in% r); if (length(i)) out[[paste0(w, "|", r)]] <- i }
  }
  out
}
# Partial-dependence curve of a fitted model: for each N of the grid, every plot of nd gets that N (rc_set_n(): N and
# the predictors built from it), the model predicts every plot, and the predictions are averaged over the plots of each
# group (list of row indices, pd_groups()). Every other covariate stays as observed. pred_fun(id, m, newdata) returns
# one prediction per row (default rc_predict()). Returns data.frame(group, N, mean, plots).
pd_curve <- function(id, m, nd, grid, groups, pred_fun = rc_predict) {
  if (!length(groups) || is.null(names(groups))) stop("pd_curve: groups must be a named list of row indices", call. = FALSE)
  do.call(rbind, lapply(grid, function(n) {
    pr <- pred_fun(id, m, rc_set_n(nd, n))
    if (length(pr) != nrow(nd) || anyNA(pr)) stop("pd_curve: ", id, " gave missing predictions at N = ", n, call. = FALSE)
    data.frame(group = names(groups), N = n, mean = vapply(groups, function(i) mean(pr[i]), numeric(1)),
               plots = lengths(groups), stringsAsFactors = FALSE, row.names = NULL)
  }))
}
# value_or_na(x, keys): the numeric value of each key in the named list or vector x, NA where the key is absent (03s: run
# minutes of the curves of each model, absent when the curves of a fitted model failed). Same length as keys, unnamed.
value_or_na <- function(x, keys) vapply(keys, function(k) if (k %in% names(x) && length(x[[k]]) == 1) as.numeric(x[[k]]) else NA_real_, 0, USE.NAMES = FALSE)

# 95% band of the partial-dependence curve of a GAM (M6) from parameter draws: B = gam_coef_draws(m, nsim) (one set of
# draws for the whole grid). The prediction is linear in the coefficients, so the group mean of a draw is the group mean
# of the prediction-matrix rows times the draw. The point curve (mean = group mean of the prediction at the fitted
# coefficients, identical to pd_curve() for a GAM) comes from the same prediction matrix, so the GAM is predicted once
# per N. Speed: the full prediction matrix of 16 642 plots takes ~10 s per N (the thin-plate spatial basis), so it is built
# once at the first grid value; the columns that change with N are found by comparing it with the matrices at the middle and
# the last grid value. If those columns are the same in every row (N enters alone, no interaction with a plot covariate: the case of M6),
# their group mean at another N is the matrix of one plot at that N, which is exact; otherwise every N gets the full matrix.
# Returns data.frame(group, N, mean, plots, low, high, draws_mean, n_draws).
pd_gam_band <- function(m, nd, grid, groups, B, probs = c(0.025, 0.975)) {
  b <- stats::coef(m)
  lp <- function(x) mgcv::predict.gam(m, x, type = "lpmatrix")
  gmean <- function(X) t(vapply(groups, function(i) colMeans(X[i, , drop = FALSE]), numeric(ncol(X))))
  # final review m7: the N-dependent columns are found by comparing THREE grid values (first, middle, last), so a column that
  # happens to be equal at the two ends but differs in between (e.g. (N - 150)^2 * R on 0-300) is still seen as N-dependent
  X0 <- lp(rc_set_n(nd, grid[1])); X1 <- lp(rc_set_n(nd, grid[length(grid)])); Xm <- lp(rc_set_n(nd, grid[ceiling(length(grid) / 2)]))
  ncol_n <- which(colSums(abs(X1 - X0)) > 0 | colSums(abs(Xm - X0)) > 0)
  n_only <- length(ncol_n) > 0 && all(apply(X0[, ncol_n, drop = FALSE], 2, function(v) max(v) - min(v)) < 1e-12) &&
    all(apply(X1[, ncol_n, drop = FALSE], 2, function(v) max(v) - min(v)) < 1e-12) &&
    all(apply(Xm[, ncol_n, drop = FALSE], 2, function(v) max(v) - min(v)) < 1e-12)
  Xg0 <- gmean(X0); rm(X1, Xm)
  do.call(rbind, lapply(grid, function(n) {
    if (n_only) { Xg <- Xg0; Xg[, ncol_n] <- matrix(lp(rc_set_n(nd[1, , drop = FALSE], n))[1, ncol_n], nrow(Xg), length(ncol_n), byrow = TRUE) }
    else Xg <- gmean(lp(rc_set_n(nd, n)))
    S <- Xg %*% t(B)
    data.frame(group = names(groups), N = n, mean = as.numeric(Xg %*% b), plots = lengths(groups),
               low = apply(S, 1, stats::quantile, probs[1]), high = apply(S, 1, stats::quantile, probs[2]),
               draws_mean = rowMeans(S), n_draws = ncol(S), stringsAsFactors = FALSE, row.names = NULL)
  }))
}

# ---- AIDI GPS-trace checks (01h; NF round 4 task 3, owner R4-8/R4-9, 2026-12-21) -------------------------------------
# The geotraced boundary of an AIDI field is an ODK geoshape string: points "lat lon altitude accuracy" separated by
# ";". aidi_trace_checks() reads each trace IN MEMORY, builds the polygon in a metric CRS and returns per-field flags
# only (no coordinate leaves the function):
#   trace_points          points in the trace (closing point not counted twice)
#   trace_ok              the trace gives a polygon (>= 3 distinct points, every point two numbers)
#   trace_self_crossing   the boundary crosses itself (sf::st_is_valid FALSE with a self-intersection reason); NA if not trace_ok
#   trace_invalid_other   invalid for another reason (e.g. repeated points); NA if not trace_ok
#   area_ratio            GPS area / farmer-reported area (NA when either is missing or not positive)
#   area_disagree         area_ratio outside band (default 0.5-2: GPS area under half or over twice the reported area)
aidi_trace_checks <- function(trace, area_gps_ha, area_rep_ha, crs, band = c(0.5, 2)) {
  if (!requireNamespace("sf", quietly = TRUE)) stop("aidi_trace_checks: install.packages('sf')", call. = FALSE)
  n <- length(trace)
  if (length(area_gps_ha) != n || length(area_rep_ha) != n) stop("aidi_trace_checks: trace and areas differ in length", call. = FALSE)
  band <- as.numeric(unlist(band)); if (length(band) != 2 || !(band[1] < band[2])) stop("aidi_trace_checks: band must be two numbers, low < high", call. = FALSE)
  pts <- rep(NA_integer_, n); ok <- rep(FALSE, n); geoms <- vector("list", n)
  for (k in seq_len(n)) {
    s <- trace[k]
    if (is.na(s) || !nzchar(trimws(s))) next
    p <- strsplit(trimws(unlist(strsplit(as.character(s), ";", fixed = TRUE))), "\\s+")
    p <- p[lengths(p) > 0 & vapply(p, function(v) nzchar(v[1]), logical(1))]
    xy <- suppressWarnings(t(vapply(p, function(v) as.numeric(v[1:2]), numeric(2))))
    if (!length(p) || anyNA(xy)) next
    if (nrow(xy) > 1 && all(xy[1, ] == xy[nrow(xy), ])) xy <- xy[-nrow(xy), , drop = FALSE]   # closing point given
    pts[k] <- nrow(xy)
    if (nrow(unique(xy)) < 3) next
    ok[k] <- TRUE
    geoms[[k]] <- sf::st_polygon(list(rbind(xy[, 2:1], xy[1, 2:1])))     # (lon, lat), ring closed
  }
  self <- rep(NA, n); other <- rep(NA, n)
  if (any(ok)) {
    g <- sf::st_transform(sf::st_sfc(geoms[ok], crs = 4326), crs)
    rs <- sf::st_is_valid(g, reason = TRUE)
    self[ok] <- grepl("Self-intersection", rs, ignore.case = TRUE)
    other[ok] <- rs != "Valid Geometry" & !self[ok]
  }
  ratio <- ifelse(is.finite(area_gps_ha) & area_gps_ha > 0 & is.finite(area_rep_ha) & area_rep_ha > 0, area_gps_ha / area_rep_ha, NA_real_)
  data.frame(trace_points = pts, trace_ok = ok, trace_self_crossing = self, trace_invalid_other = other,
             area_ratio = ratio, area_disagree = ifelse(is.na(ratio), NA, ratio < band[1] | ratio > band[2]))
}
# ------------------------------- END OF SCRIPT --------------------------------
