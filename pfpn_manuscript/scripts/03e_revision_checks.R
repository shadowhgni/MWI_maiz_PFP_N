# ==============================================================================
# 03e_revision_checks.R - checks asked for in the owner's review comments
#                         (NF draft 2026-12-10_12h, comments of 2026-12-13)
# ------------------------------------------------------------------------------
# What it does (each block writes one aggregate table; no hhid or GPS written)
#   R1 Sample medians with bootstrapped 95% CI (EA-cluster bootstrap): PFP-N,
#      yield, N rate, plot area, main sample (comment 78).
#   R2 Overlap of the cross-section and panel samples in each round
#      (comment 77): households and plots present in both, identical records.
#   R3 Unfertilised plots (N = 0): share per round and yield distribution
#      next to fertilised plots, the descriptive check of comment 108.
#   R4 PFP-N against N rate (comment 99): surveys binned by N rate; trials
#      at the rates they tested (median and IQR at each tested rate).
#   R5 Agronomic efficiency in trials by season, from the raw CAROB data:
#      within each trial, (yield at N - mean yield at N = 0) / N (comment 102).
#   R6 Survey AE with comparison plots restricted in space and matched on soil
#      (comments 101, 103): soil organic carbon, clay and pH (SoilGrids 0-5 cm,
#      at the EA; district mean of EA values otherwise); five designs:
#        region (as before) | same district | same 0.1 deg cell |
#        control within 50 km | control within 100 km
#      matching = nearest neighbour on the propensity score, caliper 0.2 sd,
#      with replacement; AE = coefficient on N rate in the weighted regression.
#   R7 Maize cropland mask from MapSPAM harvested area (mean of 2010, 2017,
#      2020; owner asked for 2014-2017-2020, no 2014 release on disk): cells with
#      >= maize_mask_min_share of their area in maize (comment 122), for Fig 8a.
# Reads   pfpn_manuscript/interim/analysis_plots.rds (02); pfpn_compiled/pfpn_unified.rds; interim/aidi_crop_cuts.rds (01h, R4 crop cuts);
#         pfpn_compiled/raw/carob_agronomy/carob_agronomy_latest-cc.csv;
#         SoilGrids 30 s rasters (config revision: soil_*); MapSPAM rasters (config revision: spam)
# Writes  pfpn_manuscript/tables/R1_medians_bootstrap.csv ... R6_ae_spatial_soil.csv,
#         R6_ae_balance.csv; pfpn_manuscript/interim/maize_mask.tif (R7);
#         logs/errors.csv, logs/run_log.txt
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03e_revision_checks.R")   (~5-15 min)
# Needs   install.packages(c("dplyr", "tidyr", "fixest", "terra", "readr",
#           "yaml", "here", "tibble", "purrr"))
#         first run 00_get_soilgrids_mwi.R (soil layers)
#         base packages: stats, utils
#         OneDrive folder Spatial_data_repository/spam synced (MapSPAM tifs on this PC)
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "fixest", "terra", "readr", "yaml", "here", "tibble", "purrr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
rv  <- cfg$revision
p   <- function(...) here::here(...)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03e_revision] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "03e_revision_checks.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # trial_year_bins() for R5
set.seed(cfg$seed)
t0 <- Sys.time()
key <- c("source", "hhid", "plot_id")
a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |>
  dplyr::mutate(hh0 = sub("^IHPS_[0-9]{4}:", "", hhid), ea_w = paste(source, ea_id))
m4 <- a |> dplyr::filter(L4)

# ---- R1 medians with EA-cluster bootstrap CI ------------------------------------------------------
# heaping (e.g. 500 kg grain / 23 kg N = 21.74 for one bag of urea) makes the sample median sit on one value
# in every replicate; so the geometric mean (mean of log, back-transformed) with its CI is reported too,
# with the share of plots sitting exactly on the median value
boot_med <- function(dat, v, B = rv$bootstrap_B) {
  cl <- split(seq_len(nrow(dat)), dat$ea_w); x <- dat[[v]]
  stat <- function(z) c(median = stats::median(z, na.rm = TRUE), gmean = exp(mean(log(z[z > 0]), na.rm = TRUE)))
  est <- replicate(B, { idx <- unlist(cl[sample(length(cl), replace = TRUE)], use.names = FALSE); stat(x[idx]) })
  s0 <- stat(x)
  tibble::tibble(variable = v, median = s0[["median"]], median_ci_low = unname(stats::quantile(est["median", ], .025)),
                 median_ci_high = unname(stats::quantile(est["median", ], .975)),
                 gmean = s0[["gmean"]], gmean_ci_low = unname(stats::quantile(est["gmean", ], .025)), gmean_ci_high = unname(stats::quantile(est["gmean", ], .975)),
                 pct_at_median_value = 100 * mean(abs(x - s0[["median"]]) < 1e-9, na.rm = TRUE), plots = sum(!is.na(x)))
}
uniq <- m4 |> dplyr::filter(!(panel & wave == 2013))          # 2013 panel plots duplicate the 2013 cross-section (R2)
r1 <- dplyr::bind_rows(
  purrr::map(c("pfp", "yield", "N_rate", "area_ha"), ~ boot_med(m4, .x)) |> dplyr::bind_rows() |> dplyr::mutate(sample = "main sample as reported (15,185 plots, 2013 panel plots counted twice)"),
  purrr::map(c("pfp", "yield", "N_rate", "area_ha"), ~ boot_med(uniq, .x)) |> dplyr::bind_rows() |> dplyr::mutate(sample = "unique plots (2013 panel duplicates removed)"))
tab(r1, "R1_medians_bootstrap"); say("R1 done")

# ---- R2 cross-section / panel overlap ------------------------------------------------------------
r2 <- purrr::map(sort(unique(a$wave)), function(w) {
  x <- a |> dplyr::filter(wave == w)
  cs_all <- unique(x$hh0[!x$panel]); pn_all <- unique(x$hh0[x$panel])
  x4 <- x |> dplyr::filter(L4)
  sh4 <- intersect(unique(x4$hh0[!x4$panel]), unique(x4$hh0[x4$panel]))
  k <- dplyr::inner_join(x4 |> dplyr::filter(panel, hh0 %in% sh4) |> dplyr::select(hh0, plot_id, harvest_kg, N_kg),
                         x4 |> dplyr::filter(!panel, hh0 %in% sh4) |> dplyr::select(hh0, plot_id, harvest_kg, N_kg),
                         by = c("hh0", "plot_id"), relationship = "one-to-one")
  pn_in_cs_noN <- x |> dplyr::filter(!panel, hh0 %in% pn_all) |> dplyr::summarise(n = dplyr::n(), noN = sum(is.na(N_kg)))
  tibble::tibble(wave = w, cs_households_all = length(cs_all), panel_households_all = length(pn_all),
                 panel_households_also_in_cs = length(intersect(cs_all, pn_all)),
                 cs_records_of_panel_households = pn_in_cs_noN$n, of_which_N_missing = pn_in_cs_noN$noN,
                 L4_households_in_both = length(sh4), L4_plots_in_both = nrow(k),
                 L4_plots_identical = sum(abs(k$harvest_kg.x - k$harvest_kg.y) < 1e-6 & abs(k$N_kg.x - k$N_kg.y) < 1e-6, na.rm = TRUE))
}) |> dplyr::bind_rows()
tab(r2, "R2_cs_panel_overlap")
for (i in which(r2$L4_plots_in_both > 0)) log_err("overlap", r2$wave[i], paste(r2$L4_plots_in_both[i], "main-sample plots appear in both the cross-section and the panel (same records): counted twice in pooled totals"))
for (i in which(r2$of_which_N_missing > 0 & r2$of_which_N_missing == r2$cs_records_of_panel_households[i]))
  log_err("overlap", r2$wave[i], paste(r2$cs_records_of_panel_households[i], "cross-section records of panel households have no fertilizer value: these households are absent from the cross-section main sample"))
say("R2 done")

# ---- R3 unfertilised plots -------------------------------------------------------------------------
base0 <- a |> dplyr::filter(!panel, sole, !is.na(yield), yield > 0, !is.na(area_ha), !is.na(N_kg), (N_kg == 0) | L4) |>
  dplyr::mutate(group = ifelse(N_kg == 0, "unfertilised (N = 0)", "fertilised (main sample)"))
r3 <- base0 |> dplyr::summarise(plots = dplyr::n(), yield_q10 = stats::quantile(yield, .1), yield_q25 = stats::quantile(yield, .25),
                                yield_median = stats::median(yield), yield_q75 = stats::quantile(yield, .75), yield_q90 = stats::quantile(yield, .9),
                                pct_yield_multiple_50kg = 100 * mean(abs(harvest_kg / 50 - round(harvest_kg / 50)) < 1e-6, na.rm = TRUE),
                                pct_OM = 100 * mean(OM_used %in% TRUE), pct_hybrid = 100 * mean(hybrid %in% TRUE),
                                median_area_ha = stats::median(area_ha), .by = c(wave, group)) |>
  dplyr::mutate(pct_of_round = 100 * plots / sum(plots), .by = wave) |> dplyr::arrange(wave, group)
tab(r3, "R3_unfertilised_plots")
saveRDS(base0 |> dplyr::select(wave, group, yield, N_rate), p(cfg$paths$interim, "r3_yield_by_group.rds"))   # for the figure (no IDs)
say("R3 done")

# ---- R4 PFP-N against N rate --------------------------------------------------------------------------
# crop-cut surveys (round 2 task 2, owner R5): EiA 2022/23 + AIDI 2023/24 (01h) as one group, same filters (N > 0, PFP-N finite);
# column survey: "pooled" rows, then one row per survey and bin
f_aidi <- p(cfg$paths$interim, "aidi_crop_cuts.rds")
if (!file.exists(f_aidi)) { log_err("R4", "AIDI", paste("not found:", f_aidi)); stop("run 01h_aidi_crop_cuts.R first: ", f_aidi, call. = FALSE) }
u <- readRDS(p(cfg$paths$unified)) |> bind_crop_cuts(readRDS(f_aidi)) |> dplyr::filter(crop == cfg$focus_crop)
brk <- unlist(rv$n_rate_bins)
surv <- dplyr::bind_rows(
  m4 |> dplyr::filter(!panel) |> dplyr::transmute(group = "National surveys (IHS)", N_rate, pfp),
  u |> dplyr::filter(source == "RHoMIS", N_fertilizer > 0) |> dplyr::transmute(group = "RHoMIS", N_rate = N_fertilizer, pfp = pfp_n),
  u |> dplyr::filter(source == "carob_survey", N_fertilizer > 0) |> dplyr::transmute(group = "Other surveys (CAROB)", N_rate = N_fertilizer, pfp = pfp_n),
  u |> dplyr::filter(source %in% CROP_CUT_SOURCES, N_fertilizer > 0) |> dplyr::transmute(group = CROP_CUT_LABEL, survey, N_rate = N_fertilizer, pfp = pfp_n)) |>
  dplyr::filter(is.finite(pfp), N_rate > 0) |>
  dplyr::mutate(bin = cut(N_rate, brk, include.lowest = TRUE, right = FALSE))
r4_summ <- function(x, by) x |> dplyr::filter(!is.na(bin)) |>
  dplyr::summarise(n = dplyr::n(), N_mid = stats::median(N_rate), median = stats::median(pfp), q25 = stats::quantile(pfp, .25), q75 = stats::quantile(pfp, .75), .by = dplyr::all_of(by))
r4s <- dplyr::bind_rows(
  r4_summ(surv, c("group", "bin")) |> dplyr::mutate(survey = ifelse(group == CROP_CUT_LABEL, "pooled", NA_character_)),
  r4_summ(surv |> dplyr::filter(group == CROP_CUT_LABEL), c("group", "survey", "bin"))) |>
  dplyr::mutate(kind = "survey, binned N rate")
r4t <- u |> dplyr::filter(source == "carob_agronomy", N_fertilizer > 0, is.finite(pfp_n)) |>
  dplyr::mutate(group = ifelse(on_farm %in% TRUE, "On-farm trials", "On-station trials"), N_rate = round(N_fertilizer)) |>
  dplyr::summarise(n = dplyr::n(), median = stats::median(pfp_n), q25 = stats::quantile(pfp_n, .25), q75 = stats::quantile(pfp_n, .75), .by = c(group, N_rate)) |>
  dplyr::filter(n >= rv$min_trial_obs_per_rate) |> dplyr::mutate(N_mid = N_rate, bin = NA, survey = NA_character_, kind = "trial, tested rate")
tab(dplyr::bind_rows(r4s |> dplyr::mutate(bin = as.character(bin)), r4t |> dplyr::mutate(bin = as.character(bin))) |> dplyr::select(kind, group, survey, bin, N_mid, n, median, q25, q75), "R4_pfp_by_n_rate")
say("R4 done")

# ---- R5 trial AE by season (raw CAROB) ------------------------------------------------------------------
cr <- readr::read_csv(p("pfpn_compiled", "raw", "carob_agronomy", "carob_agronomy_latest-cc.csv"), show_col_types = FALSE, guess_max = 1e5,
                      col_select = c(dataset_id, trial_id, country, crop, on_farm, planting_date, harvest_date, N_fertilizer, P_fertilizer, K_fertilizer, yield, location, latitude, longitude)) |>
  dplyr::filter(country == "Malawi", crop == "maize", !is.na(yield), yield > 0, !is.na(N_fertilizer))
# planting_date comes as "YYYY", "YYYY-MM" or "YYYY-MM-DD": read year and month separately
pd  <- as.character(cr$planting_date)
pyr <- suppressWarnings(as.integer(substr(pd, 1, 4)))
pmo <- suppressWarnings(ifelse(grepl("^[0-9]{4}-[0-9]{2}", pd), as.integer(substr(pd, 6, 7)), NA_integer_))
cr$season <- ifelse(!is.na(pmo) & pmo >= cfg$covariates$season_start_month, pyr + 1L, pyr)
# trial unit (lib trial_tid, shared with 03m): data set x place x season x setting (on-farm / on-station); trial_id is used only where
# it groups plots (not a per-plot id)
cr$tid <- trial_tid(cr$dataset_id, cr$trial_id, cr$location, cr$latitude, cr$longitude, cr$season, setting = cr$on_farm)
cr$tid_rule <- attr(cr$tid, "rule")
tab(cr |> dplyr::summarise(rows = dplyr::n(), trials = dplyr::n_distinct(tid), rule = paste(sort(unique(tid_rule)), collapse = " + "), .by = dataset_id) |>
      dplyr::arrange(dataset_id), "R5_trial_unit_by_dataset")
ctrl <- cr |> dplyr::filter(N_fertilizer == 0, !dataset_id %in% unlist(cfg$carob$zero_n_exclude)) |> dplyr::summarise(y0 = mean(yield), n0 = dplyr::n(), .by = tid)
ae_t <- cr |> dplyr::filter(N_fertilizer > 0) |> dplyr::inner_join(ctrl, by = "tid", relationship = "many-to-one") |>
  dplyr::mutate(ae = (yield - y0) / N_fertilizer)
r5 <- ae_t |> dplyr::mutate(setting = ifelse(on_farm %in% TRUE, "on-farm", "on-station"),
                            season_lab = ifelse(is.na(season), "unknown", as.character(season)),
                            el_nino = season %in% unlist(rv$el_nino_seasons)) |>
  dplyr::summarise(trials = dplyr::n_distinct(tid), obs = dplyr::n(), ae_median = stats::median(ae), ae_q25 = stats::quantile(ae, .25), ae_q75 = stats::quantile(ae, .75),
                   ae_mean = mean(ae), .by = c(setting, season_lab, el_nino)) |> dplyr::arrange(setting, season_lab)
r5_el <- ae_t |> dplyr::filter(!is.na(season)) |> dplyr::mutate(el_nino = season %in% unlist(rv$el_nino_seasons)) |>
  dplyr::summarise(trials = dplyr::n_distinct(tid), obs = dplyr::n(), ae_median = stats::median(ae), ae_mean = mean(ae), .by = el_nino) |>
  dplyr::mutate(setting = "all trials", season_lab = ifelse(el_nino, "El Nino seasons", "other seasons"))
tab(dplyr::bind_rows(r5, r5_el), "R5_trial_ae_by_season")
nsd <- sum(is.na(cr$season)); if (nsd > 0) log_err("trial_season", "carob", paste(nsd, "Malawi maize trial rows without a planting date: season unknown"))
say("R5 done: ", dplyr::n_distinct(ae_t$tid), " trial-seasons with a zero-N control")

# ---- R5b trial AE by harvest year, bootstrap over trials (Fig 8) -------------------------------------------
# Harvest year = season end year (planting from August on -> next year; trials without a planting date stay undated).
# A "trial" is one data set x place x season x setting (tid, lib trial_tid: place = trial_id x site where trial_id groups plots,
# else the site; site = location, else coordinates to 3 decimals). One setting per tid, so on_farm[1] is that setting. Trial AE = median over its tested N rates of
# (yield - mean zero-N yield) / N. Setting = CAROB on_farm (TRUE on-farm, FALSE on-station, NA unknown, not drawn).
# Years with < trial_year_min_n trials are pooled in trial_year_bin_width-year windows; bins still below the minimum are dropped.
set.seed(cfg$seed)
tr <- ae_t |> dplyr::summarise(ae = stats::median(ae), season = season[1], on_farm = on_farm[1], .by = tid) |>
  dplyr::mutate(setting = dplyr::case_when(on_farm %in% TRUE ~ "on-farm", on_farm %in% FALSE ~ "on-station", TRUE ~ "setting unknown"))
yb <- lapply(c("on-farm", "on-station"), function(s_) {
  d_ <- tr |> dplyr::filter(setting == s_)
  d_$bin <- trial_year_bins(d_$season, d_$tid, min_n = cfg$trial_year_min_n, width = cfg$trial_year_bin_width)
  d_
}) |> dplyr::bind_rows()
bin_mid <- function(b) vapply(strsplit(b, "-"), function(z) mean(as.numeric(z)), numeric(1))
r5y <- yb |> dplyr::filter(!is.na(bin)) |>
  dplyr::summarise(trials = dplyr::n(), ae_median = stats::median(ae), ae_vals = list(ae), .by = c(setting, bin)) |>
  dplyr::mutate(mid_year = bin_mid(bin))
r5y$ci_low <- NA_real_; r5y$ci_high <- NA_real_
for (i in seq_len(nrow(r5y))) {
  v <- r5y$ae_vals[[i]]
  bm <- vapply(seq_len(rv$bootstrap_B), function(b) stats::median(sample(v, length(v), replace = TRUE)), numeric(1))
  r5y$ci_low[i] <- unname(stats::quantile(bm, .025)); r5y$ci_high[i] <- unname(stats::quantile(bm, .975))
}
dropped <- r5y |> dplyr::filter(trials < cfg$trial_year_min_n)
for (i in seq_len(nrow(dropped))) log_err("trial_year_bin", paste(dropped$setting[i], dropped$bin[i]), paste("bin with", dropped$trials[i], "trials (< trial_year_min_n) dropped from Fig 8"))
r5y <- r5y |> dplyr::filter(trials >= cfg$trial_year_min_n) |> dplyr::select(setting, bin, mid_year, trials, ae_median, ci_low, ci_high) |> dplyr::arrange(setting, mid_year)
und <- tr |> dplyr::filter(is.na(season) | setting == "setting unknown") |>
  dplyr::mutate(undated = is.na(season)) |> dplyr::summarise(trials = dplyr::n(), ae_median = stats::median(ae), .by = c(setting, undated)) |>
  dplyr::transmute(setting, bin = ifelse(undated, "undated (not drawn)", "dated, setting unknown (not drawn)"), mid_year = NA_real_, trials, ae_median, ci_low = NA_real_, ci_high = NA_real_)
tab(dplyr::bind_rows(r5y |> dplyr::mutate(bin = as.character(bin)), und), "R5_trial_ae_by_year")
say("R5b done: ", nrow(r5y), " drawn year bins; ", sum(und$trials), " trials not drawn (undated or setting unknown); ", nrow(dropped), " bins dropped (< ", cfg$trial_year_min_n, " trials)")

# ---- R5c per-trial AE points and linear trend per setting (Fig 8, owner 2026-12-19) --------------------------
# One point per dated trial (no coordinates, no farmer ids), one trend of AE on harvest year per setting with a
# bootstrap-over-trials band, and a summary row per setting (dated, undated, year range, slope, points above fig8_y_max).
pts <- ae_t |> dplyr::summarise(ae = stats::median(ae), n_plots = dplyr::n(), season = season[1], on_farm = on_farm[1], .by = tid) |>
  dplyr::mutate(setting = dplyr::case_when(on_farm %in% TRUE ~ "on-farm", on_farm %in% FALSE ~ "on-station", TRUE ~ "setting unknown"),
                above_y_max = ae > cfg$fig8_y_max) |>
  dplyr::transmute(setting, harvest_year = season, ae, n_plots, above_y_max)
tab(pts |> dplyr::filter(!is.na(harvest_year), setting != "setting unknown") |> dplyr::arrange(setting, harvest_year), "R5_trial_ae_points")
set.seed(cfg$seed)
tt <- lapply(c("on-farm", "on-station"), function(s_) {
  d_ <- pts |> dplyr::filter(setting == s_, !is.na(harvest_year))
  t_ <- trial_trend(d_$harvest_year, d_$ae, B = rv$bootstrap_B)
  list(grid = dplyr::mutate(t_$grid, setting = s_),
       sum = tibble::tibble(setting = s_, dated_trials = nrow(d_), undated_trials = sum(pts$setting == s_ & is.na(pts$harvest_year)),
                            first_year = min(d_$harvest_year), last_year = max(d_$harvest_year),
                            ae_median = stats::median(d_$ae), slope_per_year = t_$slope, slope_ci_low = t_$slope_low, slope_ci_high = t_$slope_high,
                            points_above_y_max = sum(d_$above_y_max), fig8_y_max = cfg$fig8_y_max))
})
tab(dplyr::bind_rows(lapply(tt, `[[`, "grid")), "R5_trial_ae_trend")
r5s <- dplyr::bind_rows(lapply(tt, `[[`, "sum"))
# pooled reference per setting (manuscript Fig 8): median trial AE over ALL trials of the setting with a zero-N control (dated or
# not), 95% CI by bootstrap over trials (trial unit = trial_tid, commit b4806c7). Trials of unknown setting are not included.
set.seed(cfg$seed)
pool <- lapply(c("on-farm", "on-station"), function(s_) {
  v_ <- pts$ae[pts$setting == s_]
  bm <- vapply(seq_len(rv$bootstrap_B), function(b) stats::median(sample(v_, length(v_), replace = TRUE)), numeric(1))
  tibble::tibble(setting = s_, pooled_trials = length(v_), pooled_median = stats::median(v_),
                 pooled_ci_low = unname(stats::quantile(bm, .025)), pooled_ci_high = unname(stats::quantile(bm, .975)))
}) |> dplyr::bind_rows()
r5s <- dplyr::left_join(r5s, pool, by = "setting", relationship = "one-to-one")
r5s <- dplyr::bind_rows(r5s, tibble::tibble(setting = "setting unknown", dated_trials = sum(pts$setting == "setting unknown" & !is.na(pts$harvest_year)),
                                            undated_trials = sum(pts$setting == "setting unknown" & is.na(pts$harvest_year))))
tab(r5s, "R5_trial_ae_summary")
say("R5c done: ", paste(r5s$setting, r5s$dated_trials, "dated /", r5s$undated_trials, "undated", collapse = "; "))

# ---- R6 survey AE: spatially restricted controls, soil covariates -------------------------------------------
soil <- c(soc = rv$soil_soc, clay = rv$soil_clay, ph = rv$soil_ph)
srs <- lapply(soil, function(f) terra::rast(p(f)))
ae <- a |> dplyr::filter(!panel, sole, !is.na(yield), yield > 0, !is.na(area_ha), !is.na(N_kg), (N_kg == 0) | L4, !is.na(region)) |>
  dplyr::mutate(treat = as.integer(N_kg > 0), N_rate0 = dplyr::if_else(treat == 1, N_rate, 0), log_area = log(area_ha),
                OM_used = dplyr::coalesce(as.logical(OM_used), FALSE), hybrid = dplyr::coalesce(as.logical(hybrid), FALSE),
                has_ea = geo_level %in% "EA (modified coordinates)" & !is.na(lat) & !is.na(lon))
# seed type (owner 2026-12-15, comment C46): local / OPV / hybrid from 01c; unmatched plots: compile hybrid flag, else local
ae <- ae |> dplyr::left_join(readRDS(p(cfg$paths$interim, "survey_covariates.rds"))[, c(key, "seed")], by = key, relationship = "one-to-one") |>
  dplyr::mutate(seed = dplyr::coalesce(as.character(seed), dplyr::if_else(hybrid, "hybrid", "local")),
                seed_OPV = as.numeric(seed == "OPV"), seed_hybrid = as.numeric(seed == "hybrid"))
xy <- cbind(ae$lon, ae$lat)
for (s in names(srs)) {                                # a coordinate matrix returns one value column (no ID)
  ok <- ae$has_ea; ae[[s]] <- NA_real_
  ae[[s]][ok] <- terra::extract(srs[[s]], xy[ok, , drop = FALSE])[, 1]
}
dm <- ae |> dplyr::filter(has_ea) |> dplyr::summarise(dplyr::across(dplyr::all_of(names(srs)), ~ mean(.x, na.rm = TRUE), .names = "{.col}_d"), .by = adm2)
ae <- ae |> dplyr::left_join(dm, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(soc = dplyr::coalesce(soc, soc_d), clay = dplyr::coalesce(clay, clay_d), ph = dplyr::coalesce(ph, ph_d)) |>
  dplyr::filter(!is.na(soc), !is.na(clay), !is.na(ph))
ae$X <- NA_real_; ae$Y <- NA_real_
if (any(ae$has_ea)) { k <- as.matrix(terra::crds(terra::project(terra::vect(cbind(ae$lon[ae$has_ea], ae$lat[ae$has_ea]), crs = "EPSG:4326"), cfg$climate$model$crs))) / 1000
  ae$X[ae$has_ea] <- k[, 1]; ae$Y[ae$has_ea] <- k[, 2] }
grd <- terra::rast(terra::ext(32.5, 36.0, -17.2, -9.3), resolution = cfg$climate$grid_res_deg)
ae$cell <- ifelse(ae$has_ea, terra::cellFromXY(grd, cbind(ae$lon, ae$lat)), NA_integer_)
say("R6 AE sample: ", sum(ae$treat), " fertilised, ", sum(ae$treat == 0), " unfertilised; with EA location: ", sum(ae$has_ea))

ps_f <- treat ~ log_area + OM_used + seed_OPV + seed_hybrid + soc + clay + ph
fit_ae <- function(dat, wts, design, w_lab) {
  m <- fixest::feols(yield ~ N_rate0 + log_area + OM_used + seed_OPV + seed_hybrid + soc + clay + ph | wave + region, dat, weights = wts, cluster = ~ea_w)
  ct <- fixest::coeftable(m); ci <- stats::confint(m)
  tibble::tibble(design = design, wave = w_lab, estimate = ct["N_rate0", 1], ci_low = ci["N_rate0", 1], ci_high = ci["N_rate0", 2],
                 treated_used = sum(dat$treat == 1 & (if (is.null(wts)) TRUE else dat$.w > 0)),
                 controls_used = sum(dat$treat == 0 & (if (is.null(wts)) TRUE else dat$.w > 0)))
}
# nearest-neighbour on the propensity score among allowed controls (with replacement, caliper in sd of the logit)
nn_match <- function(dat, allowed) {
  ps <- stats::glm(ps_f, data = dat, family = stats::binomial())
  lp <- stats::predict(ps, type = "link"); cal <- rv$ae_caliper_sd * stats::sd(lp)
  ti <- which(dat$treat == 1); ci_ <- which(dat$treat == 0)
  w <- numeric(nrow(dat))
  for (i in ti) {
    cand <- ci_[allowed(i, ci_)]
    if (!length(cand)) next
    dd <- abs(lp[cand] - lp[i]); j <- which.min(dd)
    if (dd[j] <= cal) { w[i] <- w[i] + 1; w[cand[j]] <- w[cand[j]] + 1 }
  }
  w[ti] <- pmin(w[ti], 1); w
}
designs <- list(
  region   = list(need_ea = FALSE, allowed = function(dat) function(i, c) dat$region[c] == dat$region[i]),
  district = list(need_ea = FALSE, allowed = function(dat) function(i, c) dat$adm2[c] %in% dat$adm2[i]),
  cell_0.1deg = list(need_ea = TRUE, allowed = function(dat) function(i, c) dat$cell[c] %in% dat$cell[i]),
  within_50km = list(need_ea = TRUE, allowed = function(dat) function(i, c) sqrt((dat$X[c] - dat$X[i])^2 + (dat$Y[c] - dat$Y[i])^2) <= 50),
  within_100km = list(need_ea = TRUE, allowed = function(dat) function(i, c) sqrt((dat$X[c] - dat$X[i])^2 + (dat$Y[c] - dat$Y[i])^2) <= 100))
res <- list(); bal <- list()
for (dn in names(designs)) {
  for (w in c(sort(unique(ae$wave)), 0L)) {
    dat <- if (w == 0) ae else ae |> dplyr::filter(wave == w)
    if (designs[[dn]]$need_ea) dat <- dat |> dplyr::filter(has_ea)
    if (sum(dat$treat) < 30 || sum(dat$treat == 0) < 30) { log_err("ae_design", paste(dn, w), "fewer than 30 treated or control plots: not estimated"); next }
    w_lab <- if (w == 0) "pooled" else as.character(w)
    al <- designs[[dn]]$allowed(dat)
    allowed <- if (w == 0) function(i, c) al(i, c) & dat$wave[c] == dat$wave[i] else al
    dat$.w <- nn_match(dat, allowed)
    md <- dat |> dplyr::filter(.w > 0)
    res[[length(res) + 1]] <- dplyr::bind_rows(fit_ae(dat, NULL, paste(dn, "| unadjusted"), w_lab),
                                               fit_ae(md, ~.w, paste(dn, "| matched"), w_lab))
    smd <- function(x, t, wt) { m1 <- stats::weighted.mean(x[t == 1], wt[t == 1]); m0 <- stats::weighted.mean(x[t == 0], wt[t == 0]); (m1 - m0) / stats::sd(x[t == 1]) }
    covs <- c("log_area", "OM_used", "seed_OPV", "seed_hybrid", "soc", "clay", "ph")
    bal[[length(bal) + 1]] <- tibble::tibble(design = dn, wave = w_lab, covariate = covs,
      smd_before = vapply(covs, function(cv) smd(as.numeric(dat[[cv]]), dat$treat, rep(1, nrow(dat))), numeric(1)),
      smd_after = vapply(covs, function(cv) smd(as.numeric(md[[cv]]), md$treat, md$.w), numeric(1)))
  }
  say("R6 design ", dn, " done")
}
tab(dplyr::bind_rows(res), "R6_ae_spatial_soil"); tab(dplyr::bind_rows(bal), "R6_ae_balance")

# ---- R7 maize cropland mask (MapSPAM) ----------------------------------------------------------------------
sp <- lapply(unlist(rv$spam), function(f) terra::crop(terra::rast(f), terra::ext(32.5, 36.0, -17.2, -9.3)))
spm <- terra::app(terra::rast(sp), mean, na.rm = TRUE)                       # mean maize harvested area, ha per cell
cell_ha <- terra::cellSize(spm, unit = "ha")
mask <- terra::ifel(spm / cell_ha >= rv$maize_mask_min_share, 1, NA)
terra::writeRaster(mask, p(cfg$paths$interim, "maize_mask.tif"), overwrite = TRUE)
say("R7 maize mask: ", sum(!is.na(terra::values(mask))), " of ", sum(!is.na(terra::values(spm))), " MapSPAM cells kept")
say("done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")

# ------------------------------- END OF SCRIPT --------------------------------
