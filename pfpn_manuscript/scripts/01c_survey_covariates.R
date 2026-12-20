# ==============================================================================
# 01c_survey_covariates.R - plot covariates from the LSMS / IHPS questionnaires
# ------------------------------------------------------------------------------
# What it does
#   For every maize plot of the analysis sample, reads from the raw Stata files:
#     Tier 1 (all five rounds)
#       - planting date: month and year of planting the maize (crop module G,
#         ag_g05a/b) and, from 2013 on, the half of the month (plot module D,
#         ag_d35_1b); day 8 = first half, day 23 = second half, day 15 = half
#         unknown (2010). The planting YEAR gives the plot's own rainy season:
#         season_end = planting year + 1 if planted from August on.
#         plant_period = planting month from 1 Oct (before Nov, Nov, Dec, Jan,
#         Feb or later): comparable in all rounds. plant_half = half-month
#         where the half is known (2013-2024 only; NA otherwise), for a check.
#       - harvest date: middle of the harvest start and end months (ag_g12a/b),
#         first occurrence after planting; crop duration = harvest - planting.
#       - improved variety: maize crop code OPV/composite or hybrid, not recycled.
#       - seed (owner 2026-12-15, comment C46): three classes from the maize crop
#         code: hybrid (not recycled), OPV (composite/OPV, recycled or not: OPV
#         seed can be recycled for a few seasons) and local (local maize and
#         recycled hybrid). A plot with several maize rows takes the highest
#         class (hybrid > OPV > local).
#     Tier 2 (2013 onward; residue/burning only where comparable)
#       - cover_left: a crop (mostly pigeon pea) left on the plot at the end of
#         the previous season (ag_d58); cultivated_prev: plot cultivated in the
#         previous season (ag_d57)
#       - residue_fate: retained / removed or grazed / burned (ag_d60) and
#         burned: residue burned or a burning month reported (ag_d61); set NA in
#         rounds not listed in config covariates$residue_rounds
#       - tillage: ridging / conservation (zero or minimum tillage, ripping,
#         planting pits) / other (ag_d62)
#     Revision 2026-12-19 (plan task 1): seed rate, weeding, soil perception
#       - seed_kg: seed planted on the plot, summed over its maize rows (ag_g04a
#         quantity x ag_g04b unit, converted by seed_to_kg() in lib_nf_revision.R);
#         NA if any maize row has no convertible unit. seed_kg_ha = seed_kg / area_ha
#         is computed downstream. Seed rates below / above config
#         covariates$seed_rate_flag_kg_ha are only COUNTED here (tables/S_seed_rate_flags.csv).
#         Owner decision B (DH, 2026-12-19, decisions/2026-12-19_seed_rate_card.md): rates
#         outside the bounds are set to NA downstream, in 03c, 03d and 03h, through
#         add_log_seed() in lib_nf_revision.R (never capped, never imputed).
#       - weedings (ag_d39_1: complete weedings) and weeks_first_weeding (ag_d39_2):
#         asked from 2013 on only.
#       - soil_quality good / fair / poor (ag_d22; not asked in 2024), soil_type
#         sandy / loam (between sandy and clay) / clay / other (ag_d21; not asked in
#         2024), erosion none / low / moderate / high (ag_d23; all four questionnaire
#         levels kept, owner 2026-12-19), slope flat / slight / moderate / steep (ag_d26), wetland (ag_d27).
#       A variable absent from a source's file is NA, with one "not asked" row per
#       source and variable in logs/errors.csv; a label that is not mapped is logged.
#       Missing values are never filled in.
#   Organic manure (OM_used) is already in the analysis file.
# Reads   pfpn_manuscript/params/config.yml, params/survey_covariate_sources.csv
#         pfpn_compiled/raw/lsms/<round folders>/ag_mod_d*.dta, ag_mod_g*.dta
#         pfpn_manuscript/interim/analysis_plots.rds (keys and area_ha)
#         pfpn_manuscript/scripts/lib_nf_revision.R (seed_to_kg)
# Writes  pfpn_manuscript/interim/survey_covariates.rds (plot keys + covariates;
#         NOT in git: household IDs)
#         pfpn_manuscript/tables/S_covariates_by_round.csv (aggregates, L4 plots)
#         pfpn_manuscript/tables/S_seed_rate_flags.csv (aggregates per source, L4 plots)
#         logs/errors.csv (rows appended if a source fails or joins poorly)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/01c_survey_covariates.R")
#         e.g. after 02_build_sample.R; takes about 1 minute.
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "haven", "stringr", "tidyr", "tibble"))
#         base packages: stats, utils. The LSMS zips must be extracted under
#         pfpn_compiled/raw/lsms (done by pfpn_scripts/02.pfpn_compile.R).
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "haven", "stringr", "tidyr", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
cv  <- cfg$covariates
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
err_file <- here::here(cfg$paths$logs, "errors.csv")
log_err <- function(step, unit, msg) {
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit,
                    file = "01c_survey_covariates.R", error = msg)
  utils::write.table(row, err_file, sep = ",", row.names = FALSE, col.names = !file.exists(err_file), append = TRUE)
  warning(unit, ": ", msg, call. = FALSE)
}

src <- readr::read_csv(here::here(cv$sources), show_col_types = FALSE)

# ---- helpers ------------------------------------------------------------------
key_chr <- function(x) {                       # keys as the compile wrote them
  x <- haven::zap_labels(x)
  if (is.numeric(x)) sprintf("%.0f", x) else trimws(as.character(x))
}
make_key <- function(df, keys) {
  cols <- strsplit(keys, "+", fixed = TRUE)[[1]]
  do.call(paste, c(lapply(cols, \(k) key_chr(df[[k]])), sep = "_"))
}
lab  <- function(x) tolower(as.character(haven::as_factor(x)))      # value labels, lower case
mon  <- function(x) { m <- as.numeric(haven::zap_labels(x)); dplyr::if_else(m %in% 1:12, m, NA_real_) }
yes  <- function(x) { l <- lab(x); dplyr::case_when(grepl("^yes", l) ~ TRUE, grepl("^no", l) ~ FALSE, .default = NA) }
# map free labels to analysis levels; a label that no rule catches is logged (never silently dropped)
map_lab <- function(x, rules, unit, var) {      # rules: named list, level = regex (first match wins, in order)
  l <- lab(x); out <- rep(NA_character_, length(l))
  for (lv in names(rules)) out[is.na(out) & !is.na(l) & grepl(rules[[lv]], l)] <- lv
  bad <- unique(l[!is.na(l) & is.na(out)])
  if (length(bad) > 0) log_err("labels", unit, paste0(var, ": unmapped label(s): ", paste(bad, collapse = " | ")))
  out
}
check_months <- function(x, unit) {            # code 12 must carry a December label
  l <- attr(x, "labels"); if (is.null(l)) return(invisible())
  if (!grepl("dec", tolower(names(l)[l == 12][1]))) log_err("months", unit, "month code 12 is not December")
}

# ---- read one source ------------------------------------------------------------
read_source <- function(r) {
  dir <- here::here(cv$lsms_dir, r$dir)
  d <- haven::read_dta(file.path(dir, r$mod_d))
  g <- haven::read_dta(file.path(dir, r$mod_g))
  check_months(g$ag_g05a, r$source)

  # crop module G: maize rows only
  g <- g |>
    dplyr::mutate(hhid = key_chr(.data[[r$hh_key]]), plot_id = make_key(g, r$g_plot_keys),
                  crop_lab = toupper(lab(.data[[r$g_crop]]))) |>
    dplyr::filter(grepl("MAIZE", crop_lab)) |>
    dplyr::mutate(
      seed_unit = lab(ag_g04b),
      seed_row_kg = seed_to_kg(haven::zap_labels(ag_g04a), seed_unit),
      p_month = mon(ag_g05a),
      p_year  = as.numeric(haven::zap_labels(ag_g05b)),
      p_year  = dplyr::if_else(p_year >= 2005 & p_year <= 2026, p_year, NA_real_),
      h_start = mon(ag_g12a), h_end = mon(ag_g12b),
      improved_row = grepl("HYBRID|COMPOSITE|OPV", crop_lab) & !grepl("RECYCL", crop_lab),
      seed_rank = dplyr::case_when(grepl("HYBRID", crop_lab) & !grepl("RECYCL", crop_lab) ~ 3L,
                                   grepl("COMPOSITE|OPV", crop_lab) ~ 2L, .default = 1L))
  # seed units that seed_to_kg() cannot convert, other than "other (specify)": logged
  odd <- unique(g$seed_unit[!is.na(g$seed_unit) & is.na(seed_to_kg(1, g$seed_unit)) & !grepl("^other", g$seed_unit)])
  if (length(odd) > 0) log_err("labels", r$source, paste0("ag_g04b: unmapped seed unit(s): ", paste(odd, collapse = " | ")))
  gp <- g |>
    dplyr::summarise(
      seed_kg = if (anyNA(seed_row_kg)) NA_real_ else sum(seed_row_kg),      # NA if any maize row has no kg value
      p_month = p_month[which.min(p_year * 12 + p_month)][1],   # earliest maize planting
      p_year  = p_year[which.min(p_year * 12 + p_month)][1],
      h_start = suppressWarnings(min(h_start, na.rm = TRUE)), h_end = suppressWarnings(max(h_end, na.rm = TRUE)),
      improved = any(improved_row), seed_rank = max(seed_rank), n_maize_rows = dplyr::n(), .by = c(hhid, plot_id)) |>
    dplyr::mutate(dplyr::across(c(h_start, h_end), \(x) dplyr::if_else(is.finite(x), x, NA_real_)))

  # plot module D
  has <- function(v) v %in% names(d)
  dp <- tibble::tibble(hhid = key_chr(d[[r$hh_key]]), plot_id = make_key(d, r$d_plot_keys),
    d_month   = if (has("ag_d35_1a")) mon(d$ag_d35_1a) else NA_real_,
    half      = if (has("ag_d35_1b")) dplyr::case_when(grepl("1st|first", lab(d$ag_d35_1b)) ~ 1, grepl("2nd|second", lab(d$ag_d35_1b)) ~ 2) else NA_real_,
    cultivated_prev = if (has("ag_d57")) yes(d$ag_d57) else NA,
    cover_left      = if (has("ag_d58")) yes(d$ag_d58) else NA,
    res_lab   = if (has("ag_d60")) lab(d$ag_d60) else NA_character_,
    burn_month = if (has("ag_d61")) !is.na(mon(d$ag_d61)) else NA,
    till_lab  = if (has("ag_d62")) lab(d$ag_d62) else NA_character_,
    weedings  = if (has("ag_d39_1")) as.numeric(haven::zap_labels(d$ag_d39_1)) else NA_real_,
    weeks_first_weeding = if (has("ag_d39_2")) as.numeric(haven::zap_labels(d$ag_d39_2)) else NA_real_,
    soil_quality = if (has("ag_d22")) map_lab(d$ag_d22, list(good = "^good", fair = "^fair", poor = "^poor"), r$source, "ag_d22") else NA_character_,
    soil_type = if (has("ag_d21")) map_lab(d$ag_d21, list(loam = "^between", sandy = "^sandy", clay = "^clay", other = "^other"), r$source, "ag_d21") else NA_character_,
    erosion = if (has("ag_d23")) map_lab(d$ag_d23, list(none = "^no erosion", low = "^low", moderate = "^moderate", high = "^high"), r$source, "ag_d23") else NA_character_,
    slope = if (has("ag_d26")) map_lab(d$ag_d26, list(flat = "^flat", slight = "^slight", moderate = "^moderate", steep = "^steep"), r$source, "ag_d26") else NA_character_,
    wetland = if (has("ag_d27")) yes(d$ag_d27) else NA)
  for (v in c("ag_d39_1", "ag_d39_2", "ag_d21", "ag_d22", "ag_d23", "ag_d26", "ag_d27"))
    if (!has(v)) log_err("not_asked", r$source, paste(v, "not asked in this source: covariate set to NA"))
  n_dup <- sum(duplicated(dp[c("hhid", "plot_id")]))           # counted before de-duplication
  if (n_dup > 0) log_err("keys", r$source, paste(n_dup, "duplicated plot keys in module D: first row kept"))
  dp <- dp |> dplyr::distinct(hhid, plot_id, .keep_all = TRUE)

  out <- dplyr::left_join(gp, dp, by = c("hhid", "plot_id"), relationship = "one-to-one")
  out$source <- r$source
  # the compile prefixes IHPS household keys with the source name (IHPS_2016:0001-002)
  if (startsWith(r$source, "IHPS")) out$hhid <- paste0(r$source, ":", out$hhid)
  out
}

say("reading ", nrow(src), " sources")
cov <- lapply(seq_len(nrow(src)), \(i) {
  r <- src[i, ]
  tryCatch(read_source(r), error = \(e) { log_err("read", r$source, conditionMessage(e)); NULL })
}) |> dplyr::bind_rows()
if (dplyr::n_distinct(cov$source) < nrow(src)) stop("Some sources failed: see logs/errors.csv", call. = FALSE)

# ---- derive covariates ----------------------------------------------------------
dmy <- function(y, m, d) as.Date(sprintf("%04d-%02d-%02d", as.integer(y), as.integer(m), as.integer(d)))
cov <- cov |>
  dplyr::mutate(
    wave = as.integer(stringr::str_extract(source, "20[0-9]{2}")),
    season_end = dplyr::if_else(p_month >= cv$season_start_month, p_year + 1, p_year),
    half_ok = !is.na(half) & !is.na(d_month) & d_month == p_month,
    p_day = dplyr::case_when(half_ok & half == 1 ~ cv$plant_day_half[1], half_ok & half == 2 ~ cv$plant_day_half[2],
                             .default = cv$plant_day_unknown),
    plant_date = dmy(p_year, p_month, p_day),
    # harvest: middle of start and end months, first occurrence after planting
    h_y1 = p_year + (h_start < p_month), h_y2 = h_y1 + (h_end < h_start),
    harvest_date = dmy(h_y1, h_start, 15) + as.numeric(dmy(h_y2, h_end, 15) - dmy(h_y1, h_start, 15)) / 2,
    duration = as.numeric(harvest_date - plant_date),
    duration = dplyr::if_else(duration >= cv$duration_days[1] & duration <= cv$duration_days[2], duration, NA_real_),
    harvest_date = dplyr::if_else(is.na(duration), as.Date(NA), harvest_date),
    # planting period from 1 October; tails pooled.
    # plant_period = month only (comparable in every round: 2010 never asks the half of the month);
    # plant_half   = half-month, only where the half is known and matches the month (2013-2024), else NA
    plant_doy = as.numeric(plant_date - dmy(season_end - 1, 10, 1)),
    plant_period = dplyr::case_when(
      is.na(plant_doy) ~ NA_character_,
      plant_doy < 31 ~ "a_before_Nov", plant_doy < 61 ~ "b_Nov", plant_doy < 92 ~ "c_Dec",
      plant_doy < 123 ~ "d_Jan", .default = "e_Feb_or_later"),
    plant_half = dplyr::case_when(
      is.na(plant_period) ~ NA_character_,
      plant_period %in% c("a_before_Nov", "e_Feb_or_later") ~ plant_period,
      half_ok ~ paste0(plant_period, dplyr::if_else(half == 1, "_1st", "_2nd")),
      .default = NA_character_),
    # tier 2
    residue_fate = dplyr::case_when(grepl("burn", res_lab) ~ "burned", grepl("remov|graz", res_lab) ~ "removed",
                                    grepl("left|spread|cover|incorpor|plough", res_lab) ~ "retained"),
    burned = dplyr::case_when(residue_fate %in% "burned" | burn_month %in% TRUE ~ TRUE,
                              !is.na(residue_fate) | burn_month %in% FALSE ~ FALSE),
    dplyr::across(c(residue_fate, burned), \(x) if (is.logical(x)) dplyr::if_else(wave %in% cv$residue_rounds, x, NA)
                                                 else dplyr::if_else(wave %in% cv$residue_rounds, x, NA_character_)),
    tillage = dplyr::case_when(grepl("zero|minimum|ripping|pit", till_lab) ~ "conservation",
                               grepl("ridg", till_lab) ~ "ridging", !is.na(till_lab) ~ "other"),
    seed = factor(c("local", "OPV", "hybrid")[seed_rank], levels = c("local", "OPV", "hybrid")),
    soil_quality = factor(soil_quality, levels = c("good", "fair", "poor")),
    soil_type = factor(soil_type, levels = c("sandy", "loam", "clay", "other")),
    erosion = factor(erosion, levels = c("none", "low", "moderate", "high")),
    slope = factor(slope, levels = c("flat", "slight", "moderate", "steep"))) |>
  dplyr::select(source, hhid, plot_id, season_end, plant_date, harvest_date, duration, plant_period, plant_half, half_ok,
                improved, seed, n_maize_rows, cultivated_prev, cover_left, residue_fate, burned, tillage,
                seed_kg, weedings, weeks_first_weeding, soil_quality, soil_type, erosion, slope, wetland)

# ---- join check on the analysis sample -----------------------------------------
ap <- readRDS(here::here(cfg$paths$interim, "analysis_plots.rds"))
chk <- ap |>
  dplyr::filter(L4) |>
  dplyr::select(source, wave, hhid, plot_id, OM_used, hybrid, area_ha) |>
  dplyr::left_join(cov, by = c("source", "hhid", "plot_id"), relationship = "many-to-one") |>
  dplyr::mutate(seed_kg_ha = seed_kg / area_ha)
cover <- chk |>
  dplyr::summarise(n_L4 = dplyr::n(), matched = mean(!is.na(improved)), season_known = mean(!is.na(season_end)),
                   seed_known = mean(!is.na(seed_kg)), .by = c(source))
print(cover, n = Inf)
low <- cover |> dplyr::filter(matched < 0.98)
for (i in seq_len(nrow(low))) log_err("join", low$source[i], sprintf("only %.1f%% of L4 plots matched", 100 * low$matched[i]))

# seed_kg must reach the thresholds of config covariates$seed_join_min per source (stop / log)
lo_seed <- cover |> dplyr::filter(seed_known < cv$seed_join_min[2])
for (i in seq_len(nrow(lo_seed))) log_err("join_seed", lo_seed$source[i], sprintf("only %.1f%% of L4 plots have seed_kg", 100 * lo_seed$seed_known[i]))
if (any(cover$seed_known < cv$seed_join_min[1])) stop("seed_kg known for under ", 100 * cv$seed_join_min[1], "% of L4 plots in: ",
  paste(cover$source[cover$seed_known < cv$seed_join_min[1]], collapse = ", "), " (see logs/errors.csv)", call. = FALSE)

saveRDS(cov, here::here(cfg$paths$interim, "survey_covariates.rds"))

# ---- aggregate table by round (L4 plots) ---------------------------------------
pc <- function(x) round(100 * mean(x, na.rm = TRUE), 1)
tab <- chk |>
  dplyr::summarise(
    n_plots = dplyr::n(),
    pct_matched = pc(!is.na(improved)),
    pct_season_is_round = pc(season_end[!is.na(season_end)] == wave[!is.na(season_end)]),
    pct_season_round_minus1 = pc(season_end[!is.na(season_end)] == wave[!is.na(season_end)] - 1),
    pct_season_other = pc(!season_end[!is.na(season_end)] %in% (wave[1] - 0:1)),
    pct_season_unknown = pc(is.na(season_end)),
    pct_OM_used = pc(OM_used), pct_improved = pc(improved),
    pct_seed_hybrid = pc(seed == "hybrid"), pct_seed_OPV = pc(seed == "OPV"), pct_seed_local = pc(seed == "local"),
    pct_half_month_known = pc(half_ok),
    median_plant_doy_from_1Oct = stats::median(as.numeric(plant_date - as.Date(sprintf("%d-10-01", season_end - 1))), na.rm = TRUE),
    median_duration_days = stats::median(duration, na.rm = TRUE), pct_duration_known = pc(!is.na(duration)),
    pct_cover_left = pc(cover_left), pct_cultivated_prev = pc(cultivated_prev),
    pct_burned = pc(burned), pct_residue_removed = pc(residue_fate == "removed"),
    pct_conservation_tillage = pc(tillage == "conservation"),
    pct_seed_known = pc(!is.na(seed_kg)),
    median_seed_kg_ha = round(stats::median(seed_kg_ha, na.rm = TRUE), 2),
    pct_seed_below_5 = pc(seed_kg_ha[!is.na(seed_kg_ha)] < cv$seed_rate_flag_kg_ha[1]),
    pct_seed_above_100 = pc(seed_kg_ha[!is.na(seed_kg_ha)] > cv$seed_rate_flag_kg_ha[2]),
    pct_weeded_2plus = pc(weedings[!is.na(weedings)] >= 2),
    median_weeks_first_weeding = stats::median(weeks_first_weeding, na.rm = TRUE),
    pct_soil_good = pc(soil_quality[!is.na(soil_quality)] == "good"), pct_soil_fair = pc(soil_quality[!is.na(soil_quality)] == "fair"),
    pct_soil_poor = pc(soil_quality[!is.na(soil_quality)] == "poor"),
    pct_erosion_none = pc(erosion[!is.na(erosion)] == "none"), pct_erosion_low = pc(erosion[!is.na(erosion)] == "low"),
    pct_erosion_moderate = pc(erosion[!is.na(erosion)] == "moderate"),
    pct_erosion_high = pc(erosion[!is.na(erosion)] == "high"),
    .by = wave) |>
  dplyr::arrange(wave)
readr::write_csv(tab, here::here(cfg$paths$tables, "S_covariates_by_round.csv"))
print(as.data.frame(tab))

# seed-rate flags per source (aggregates only; input of decisions/2026-12-19_seed_rate_card.md). Nothing is cleaned.
flags <- chk |>
  dplyr::filter(!is.na(seed_kg_ha)) |>
  dplyr::summarise(
    n_known = dplyr::n(),
    n_below = sum(seed_kg_ha < cv$seed_rate_flag_kg_ha[1]), pct_below = pc(seed_kg_ha < cv$seed_rate_flag_kg_ha[1]),
    n_above = sum(seed_kg_ha > cv$seed_rate_flag_kg_ha[2]), pct_above = pc(seed_kg_ha > cv$seed_rate_flag_kg_ha[2]),
    p05 = stats::quantile(seed_kg_ha, 0.05), p25 = stats::quantile(seed_kg_ha, 0.25), median = stats::median(seed_kg_ha),
    p75 = stats::quantile(seed_kg_ha, 0.75), p95 = stats::quantile(seed_kg_ha, 0.95),
    .by = c(source, wave)) |>
  dplyr::mutate(dplyr::across(c(p05, p25, median, p75, p95), \(x) signif(x, 3))) |>
  dplyr::arrange(source)
readr::write_csv(flags, here::here(cfg$paths$tables, "S_seed_rate_flags.csv"))
print(as.data.frame(flags))
say("done: ", nrow(cov), " maize plots with covariates")
# ------------------------------- END OF SCRIPT --------------------------------
