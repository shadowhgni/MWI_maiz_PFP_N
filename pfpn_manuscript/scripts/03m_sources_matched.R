# ==============================================================================
# 03m_sources_matched.R - every source next to the national survey (IHS) in the SAME PLACES
# ------------------------------------------------------------------------------
# What it does
#   Compares N rate, maize yield and PFP-N (grain kg per kg N) of each source with IHS plots whose
#   enumeration area (EA) lies within `match_radius_km` (config, 20 km) of at least one site of that source
#   ("nearby IHS"). Space only, not time (design D5). All sources use the same sample rule: maize, N rate inside
#   the main-sample window (filters$n_window_kg_ha, 10-300 kg N/ha), yield > 0, one value per plot (survey plot,
#   crop-cut plot, experimental trial plot). IHS = cross-section main sample L4 (200 kg grain per ox-cart),
#   survey-weighted (w_cs); IHPS = panel L4 (w_panel). Nearby IHS uses EA coordinates of 2010-2019 only (2024 has
#   district locations), so 2024 is in the national and regional rows but never in a "nearby" row.
#   Crop-cut surveys (owner R5, 2026-12-20) = EiA 2022/23 (pfpn_unified.rds, harvest year 2023) and AIDI 2023/24 (01h,
#   interim/aidi_crop_cuts.rds, harvest year 2024) pooled as ONE source in the figures; tables keep a `survey` column.
#   Cluster bootstrap CIs (revision$bootstrap_B replicates): by EA for IHS / IHPS, by site for crop-cut surveys,
#   RHoMIS and the IFPRI survey, by trial for trials (trial = data set x trial/location x harvest year x setting, the
#   key of 03e R5; lib trial_tid).
#   Outputs: tables are aggregates only (no household, plot, trial or site id, no coordinates; the near/far flag of a
#   plot exists in memory only). Coordinates are exported only in figures/Fig1a_map_layers.gpkg, at the precision
#   given there (trial sites 0.01 degree; crop cuts as 0.05-degree cells; IHS as hexagon counts; 2024 district points):
#     T1_sources_national.csv  Table 1: one row per source (IHS, IHPS, RHoMIS, IFPRI, crop-cut surveys, on-farm, on-station);
#                              column survey: "pooled" for the crop-cut row drawn in the figures, then one row per survey
#                              (EiA 2022/23, AIDI 2023/24); NA for the other sources
#     A2_aidi_measured_check.csv  crop-cut surveys: median N rate, yield and PFP-N (95% CI) for all yields, measured only and
#                              ratio-estimated only, by survey and pooled
#     T1_sources_region.csv    the same for North / Central / South, plus "IHS within <km> km of <source>" rows
#                              under each source. A source absent from a region has no rows.
#     F1b_dumbbells.csv        Fig 1b: crop-cut survey EiA 2022/23, crop-cut survey AIDI 2023/24, both crop-cut surveys pooled (labels:
#                              config sources$crop_cut_labels), on-farm, on-station vs their nearby IHS (national pooling)
#     F3_by_year.csv           Fig 3: region x variable x series x year, geometric mean with 95% CI (columns gmean, low, high), and median with 95% CI (median, med_low, med_high; talk figures, 04t)
#                              (Malawi, North, Central, South; IHS survey-weighted; trial years pooled by
#                              trial_year_bins, bins below trial_year_min_n trials dropped and listed in
#                              F3_trial_bins_dropped.csv)
#     F7b_curves.csv           Fig 7b: region x series x N rate, median and IQR of PFP-N (IHS windows of
#                              +/- review$n_window_rel around the N rates of review$n_line_grid; sources at their
#                              tested rates)
#     F7b_curves_by_wave.csv   the IHS line of F7b per survey wave (same windows; owner 2026-12-22, report figure R23_1b)
#     M1_matched_counts.csv    how many IHS plots / EAs lie near each source, by region and wave
#     F1b_dumbbells_2010on.csv Fig 1b check (Supplement SR10): as F1b, but trials dated before 2010 and undated trials
#                              left out, and the nearby-IHS flag recomputed from the sites of the remaining trials
#     figures/Fig1a_map_layers.gpkg  Fig 1a map layers, no household data: "sites" = on-farm and on-station trial sites
#                              (CAROB coordinates rounded to 0.01 degree, ~1 km; source, survey (crop cuts only), harvest year, plots, trials) and crop-cut
#                              surveys (EiA and AIDI) aggregated to cells of fig1_eia_cell_deg (0.05 degree, ~5 km; cell centre, plots summed;
#                              cells with < fig1_eia_min_plots plots dropped, counts pooled and per survey in F1a_eia_cells.csv), "ihs_hex" =
#                              number of IHS EAs (2010-2019) per hexagon (cell size fig1_hex_km, 20 km), "ihs_2024_districts" = 2024 district
#                              locations with plot counts, "regions" = region polygons. No EA point is exported.
#   RHoMIS and IFPRI appear in T1 only (owner decision D8), never in F1b, F3 or F7b.
# Reads   pfpn_manuscript/interim/analysis_plots.rds (02); pfpn_manuscript/interim/aidi_crop_cuts.rds (01h); pfpn_compiled/pfpn_unified.rds;
#         pfpn_compiled/raw/carob_agronomy/carob_agronomy_latest-cc.csv; pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds;
#         pfpn_manuscript/scripts/lib_nf_revision.R; pfpn_manuscript/params/config.yml
# Writes  pfpn_manuscript/tables/T1_sources_national.csv, T1_sources_region.csv, F1b_dumbbells.csv,
#         F3_by_year.csv, F3_trial_bins_dropped.csv, F7b_curves.csv, F7b_curves_by_wave.csv, M1_matched_counts.csv, F1b_dumbbells_2010on.csv,
#         F1a_eia_cells.csv, A2_aidi_measured_check.csv,
#         pfpn_manuscript/figures/Fig1a_map_layers.gpkg;
#         logs/errors.csv (rows appended: dropped rows, bins and sources without a region), logs/run_log.txt
# Run     open R in the project root (PFP_N_MWI/), not as Administrator, then
#           source("pfpn_manuscript/scripts/03m_sources_matched.R")      (about 2 min)
#         or as step 03m of run_all.R. Test: Rscript -e "testthat::test_file('pfpn_manuscript/tests/testthat/test_lib_nf_revision.R')"
# Needs   install.packages(c("dplyr", "tidyr", "readr", "yaml", "here", "tibble", "sf", "terra", "purrr"))
#         base packages: stats, utils, tools
#         run 02_build_sample.R and 01h_aidi_crop_cuts.R first (analysis_plots.rds, aidi_crop_cuts.rds)
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "readr", "yaml", "here", "tibble", "sf", "terra", "purrr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_nf_revision.R"))
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03m_sources_matched] ", ...)
  message(msg); dir.create(p("logs"), showWarnings = FALSE); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv"); dir.create(dirname(f), showWarnings = FALSE)
  row <- data.frame(time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"), skill = "pfpn_manuscript", step = step, unit = unit,
                    file = "03m_sources_matched.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f), qmethod = "double")
  message("LOGGED ", step, " ", unit, ": ", msg)
}
t0 <- Sys.time(); el <- function() round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)

km    <- cfg$match_radius_km
B     <- cfg$revision$bootstrap_B
nwin  <- unlist(cfg$filters$n_window_kg_ha)
min_n <- cfg$trial_year_min_n
width <- cfg$trial_year_bin_width
rv    <- cfg$review
stopifnot(is.numeric(km), length(nwin) == 2, is.numeric(B))
REGIONS <- c("North", "Central", "South")
VARS <- c(N_rate = "N_rate", yield = "yield", pfp = "pfp")
S_IHS <- "IHS cross-section"; S_IHPS <- "IHPS panel"; S_RH <- "RHoMIS"; S_IF <- "IFPRI survey (CAROB)"
# crop-cut surveys (owner R5, 2026-12-20): EiA 2022/23 and AIDI 2023/24 are ONE source in the figures; the `survey` column
# keeps them apart in the tables (T1 rows per survey, A2 measured-only check)
S_EIA <- "Crop-cut surveys"; S_OF <- "On-farm trials"; S_OS <- "On-station trials"
SV_EIA <- "EiA 2022/23"; SV_AIDI <- "AIDI 2023/24"; SV_POOL <- "pooled"
# labels of the three crop-cut rows of Fig 1b (round 3 task 1, owner R3-2): config sources$crop_cut_labels
CC_LAB <- unlist(cfg$sources$crop_cut_labels)
if (!all(c("eia", "aidi", "both") %in% names(CC_LAB)) || anyNA(CC_LAB) || anyDuplicated(CC_LAB) > 0) {
  log_err("config", "sources", "config sources$crop_cut_labels must hold three different labels: eia, aidi, both"); stop("config sources$crop_cut_labels missing or incomplete", call. = FALSE) }
SRC_ORDER <- c(S_IHS, S_IHPS, S_RH, S_IF, S_EIA, S_OF, S_OS)
NEAR_SRC <- c(S_RH, S_IF, S_EIA, S_OF, S_OS)       # sources that get a "nearby IHS" row in T1
FIG_SRC  <- c(S_EIA, S_OF, S_OS)                   # sources drawn in the figures (D8)
near_lab <- function(s) paste0("IHS within ", km, " km of ", s)

# ---- 1. region of every district (from the IHS plots) and GADM level 1 --------------------------------------------------
key <- function(x) gsub("[^a-z]", "", tolower(x))
a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
reg_tab <- a |> dplyr::filter(!is.na(adm2), !is.na(region)) |> dplyr::distinct(adm2, region) |>
  dplyr::mutate(k = key(adm2), region = tools::toTitleCase(tolower(region))) |> dplyr::distinct(k, .keep_all = TRUE)
gadm <- readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))
gadm <- sf::st_as_sf(if (inherits(gadm, "PackedSpatVector")) terra::unwrap(gadm) else gadm)
gadm$k <- key(gadm$NAME_1)
gadm$region <- reg_tab$region[match(gadm$k, reg_tab$k)]
if (anyNA(gadm$region)) {
  msg <- paste("GADM districts without a region in the IHS plots:", paste(gadm$NAME_1[is.na(gadm$region)], collapse = ", "))
  log_err("district_region", "gadm", msg); stop(msg, call. = FALSE)
}
gadm_r <- gadm |> dplyr::group_by(region) |> dplyr::summarise(.groups = "drop") |> sf::st_transform(32736)
# region of lon/lat points: the region polygon that contains the point (nearest region within 5 km otherwise; farther -> NA, logged)
region_of <- function(lon, lat, adm2 = NA_character_) {
  out <- rep(NA_character_, length(lon)); has <- is.finite(lon) & is.finite(lat)
  if (any(has)) {
    pt <- sf::st_transform(sf::st_as_sf(data.frame(lon = lon[has], lat = lat[has]), coords = c("lon", "lat"), crs = 4326), 32736)
    nf <- sf::st_nearest_feature(pt, gadm_r)
    dist <- as.numeric(sf::st_distance(pt, gadm_r[nf, ], by_element = TRUE))
    r <- gadm_r$region[nf]; r[dist > 5000] <- NA_character_
    out[has] <- r
  }
  nok <- is.na(out) & !is.na(adm2)
  if (any(nok)) out[nok] <- reg_tab$region[match(key(adm2[nok]), reg_tab$k)]
  out
}

# ---- 2. the seven samples in one long table (in memory only) --------------------------------------------------------------
m4 <- a |> dplyr::filter(L4)
mk_ihs <- function(x, label, wcol) x |>
  dplyr::transmute(series = label, region = tools::toTitleCase(tolower(region)), year = as.integer(wave), lon = lon, lat = lat,
                   site = paste(source, ea_id), cluster = paste(source, ea_id), tid = NA_character_,
                   N_rate = N_rate, yield = yield, pfp = pfp, w = .data[[wcol]],
                   near_ok = wave <= 2019 & geo_level %in% "EA (modified coordinates)" & is.finite(lon) & is.finite(lat))
ihs  <- mk_ihs(m4 |> dplyr::filter(!panel), S_IHS, "w_cs")
ihps <- mk_ihs(m4 |> dplyr::filter(panel), S_IHPS, "w_panel")
stopifnot(!anyNA(ihs$w), !anyNA(ihs$region))
n_nw <- sum(is.na(ihps$w))
if (n_nw > 0) {
  log_err("ihps_weight", "IHPS", paste(n_nw, "IHPS main-sample plots have no panel weight: left out of every IHPS row (weighted medians need it)"))
  ihps <- ihps |> dplyr::filter(!is.na(w))
}
ihps$near_ok <- FALSE
stopifnot(!anyNA(ihps$region))
stopifnot(nrow(ihs) + nrow(ihps) + n_nw == nrow(m4), sum(m4$panel) == nrow(ihps) + n_nw)   # every L4 plot is in exactly one IHS series

u <- readRDS(p(cfg$paths$unified)) |>
  dplyr::filter(crop == cfg$focus_crop, tolower(country) == "malawi", source %in% c("RHoMIS", "carob_survey", "EiA_2022_survey")) |>
  dplyr::mutate(survey = ifelse(source == "EiA_2022_survey", SV_EIA, NA_character_), yield_estimated = ifelse(source == "EiA_2022_survey", FALSE, NA))
# AIDI 2023/24 crop cuts (01h): same columns as the EiA rows (harvest year 2024, yield at the moisture of EiA, caps applied in 01h)
f_aidi <- p(cfg$paths$interim, "aidi_crop_cuts.rds")
if (!file.exists(f_aidi)) { log_err("aidi", "AIDI", paste("not found:", f_aidi, "- run 01h_aidi_crop_cuts.R first")); stop("run 01h first: ", f_aidi, " not found", call. = FALSE) }
aidi <- readRDS(f_aidi)
stopifnot(all(aidi$source == "AIDI_2024_survey"), all(aidi$survey == SV_AIDI))
n_u <- nrow(u); u <- dplyr::bind_rows(u, aidi); stopifnot(nrow(u) == n_u + nrow(aidi))
yr <- function(d) suppressWarnings(as.integer(substr(as.character(d), 1, 4)))
oth <- u |> dplyr::filter(is.finite(N_fertilizer), N_fertilizer >= nwin[1], N_fertilizer <= nwin[2])
# rows outside the main-sample N window (N missing, 0, < 10 or > 300 kg N/ha): one logged row per source (fix round 1, m3)
out_w <- u |> dplyr::filter(!(is.finite(N_fertilizer) & N_fertilizer >= nwin[1] & N_fertilizer <= nwin[2])) |> dplyr::count(source)
for (i in seq_len(nrow(out_w))) log_err("n_window", out_w$source[i], paste(out_w$n[i], "plots with N rate missing or outside", nwin[1], "-", nwin[2], "kg N/ha left out (main-sample N window)"))
bad_y <- oth |> dplyr::filter(!(is.finite(yield) & yield > 0))
for (s_ in unique(bad_y$source)) log_err("yield_not_positive", s_, paste(sum(bad_y$source == s_), "plots in the N window with yield 0 or missing left out (PFP-N geometric mean needs > 0)"))
oth <- oth |> dplyr::filter(is.finite(yield), yield > 0) |>
  dplyr::transmute(series = c(RHoMIS = S_RH, carob_survey = S_IF, EiA_2022_survey = S_EIA, AIDI_2024_survey = S_EIA)[source],
                   survey, yield_estimated,
                   adm2, year = yr(date), lon = longitude, lat = latitude,
                   site = ifelse(is.finite(longitude), paste(round(longitude, 3), round(latitude, 3)), NA_character_),
                   N_rate = N_fertilizer, yield = yield, pfp = yield / N_fertilizer)
stopifnot(!anyNA(oth$series), !anyNA(oth$survey[oth$series == S_EIA]))
say("crop-cut surveys in the N window with yield > 0: ", paste(names(table(oth$survey)), as.integer(table(oth$survey)), sep = " ", collapse = "; "),
    " (harvest years ", paste(sort(unique(oth$year[oth$series == S_EIA])), collapse = ", "), ")")
oth$region <- region_of(oth$lon, oth$lat, oth$adm2)
oth$cluster <- dplyr::coalesce(oth$site, paste("nosite", seq_len(nrow(oth)))); oth$tid <- NA_character_; oth$w <- NA_real_
oth$near_ok <- FALSE; oth <- oth |> dplyr::select(-adm2)

# trials: raw CAROB, same filters, harvest year and trial key as 03e (R5)
cr <- readr::read_csv(p("pfpn_compiled", "raw", "carob_agronomy", "carob_agronomy_latest-cc.csv"), show_col_types = FALSE, guess_max = 1e5,
                      col_select = c(dataset_id, trial_id, country, crop, on_farm, planting_date, N_fertilizer, yield, adm2, location, latitude, longitude)) |>
  dplyr::filter(country == "Malawi", crop == "maize", !is.na(yield), yield > 0, !is.na(N_fertilizer))
pd  <- as.character(cr$planting_date)
pyr <- suppressWarnings(as.integer(substr(pd, 1, 4)))
pmo <- suppressWarnings(ifelse(grepl("^[0-9]{4}-[0-9]{2}", pd), as.integer(substr(pd, 6, 7)), NA_integer_))
cr$season <- ifelse(!is.na(pmo) & pmo >= cfg$covariates$season_start_month, pyr + 1L, pyr)
cr$tid <- trial_tid(cr$dataset_id, cr$trial_id, cr$location, cr$latitude, cr$longitude, cr$season, setting = cr$on_farm)   # data set x place x season x setting (as 03e)
ctrl_tid <- unique(cr$tid[cr$N_fertilizer == 0 & !cr$dataset_id %in% unlist(cfg$carob$zero_n_exclude)])                    # trials with a zero-N control (as 03e ctrl)
trw <- cr |> dplyr::filter(N_fertilizer >= nwin[1], N_fertilizer <= nwin[2])
out_t <- cr |> dplyr::filter(!(N_fertilizer >= nwin[1] & N_fertilizer <= nwin[2])) |>
  dplyr::count(setting = ifelse(on_farm %in% TRUE, S_OF, ifelse(on_farm %in% FALSE, S_OS, "trials without setting")))
for (i in seq_len(nrow(out_t))) log_err("n_window", out_t$setting[i], paste(out_t$n[i], "trial plots with N rate outside", nwin[1], "-", nwin[2], "kg N/ha left out (main-sample N window; zero-N controls included)"))
unk <- trw |> dplyr::filter(!(on_farm %in% c(TRUE, FALSE)))
if (nrow(unk) > 0) log_err("trial_setting", "carob", paste(nrow(unk), "trial plots in the N window (", dplyr::n_distinct(unk$tid), "trials) have no on-farm / on-station setting: not in Table 1 or the figures"))
trw <- trw |> dplyr::filter(on_farm %in% c(TRUE, FALSE)) |>
  dplyr::transmute(series = ifelse(on_farm, S_OF, S_OS), adm2, year = season, lon = longitude, lat = latitude,
                   site = ifelse(is.finite(longitude), paste(round(longitude, 3), round(latitude, 3)), NA_character_),
                   N_rate = N_fertilizer, yield = yield, pfp = yield / N_fertilizer, tid = tid)
trw$region <- region_of(trw$lon, trw$lat, trw$adm2)
trw$cluster <- trw$tid; trw$w <- NA_real_; trw$near_ok <- FALSE; trw <- trw |> dplyr::select(-adm2)
nl <- sum(!is.finite(trw$lon)); if (nl > 0) log_err("trial_coordinates", "carob", paste(nl, "on-farm / on-station trial plots in the window have no coordinates: in the national rows, not in the matching"))

d <- dplyr::bind_rows(ihs, ihps, oth, trw)
d$series <- factor(d$series, SRC_ORDER)
nr <- d |> dplyr::filter(is.na(region)) |> dplyr::count(series)
for (i in seq_len(nrow(nr))) log_err("no_region", as.character(nr$series[i]), paste(nr$n[i], "plots have no region (no coordinates within 5 km of a district and no district name): in the national rows only"))
say("samples: ", paste(SRC_ORDER, as.integer(table(d$series)), sep = " ", collapse = "; "), " plots in the N window  [", el(), " min]")

# ---- 3. which IHS plots are near which source (flags in memory; per region, sites of that region) ---------------------------
ihs_i <- which(d$series == S_IHS)
near_flags <- function(s_, keep = rep(TRUE, nrow(d))) {     # keep = which rows of the source count as sites
  flag <- rep(FALSE, nrow(d))
  for (r_ in REGIONS) {
    pl_i <- ihs_i[d$near_ok[ihs_i] & d$region[ihs_i] %in% r_]
    st_i <- which(d$series == s_ & keep & d$region %in% r_ & is.finite(d$lon))
    if (length(pl_i) == 0 || length(st_i) == 0) next
    pl <- sf::st_as_sf(d[pl_i, c("lon", "lat")], coords = c("lon", "lat"), crs = 4326)
    st <- sf::st_as_sf(dplyr::distinct(d[st_i, c("lon", "lat")]), coords = c("lon", "lat"), crs = 4326)
    flag[pl_i] <- near_sites(pl, st, km)
  }
  flag
}
near <- lapply(stats::setNames(NEAR_SRC, NEAR_SRC), near_flags)
d_near <- function(s_) d[near[[s_]], ]
say("IHS plots near a source (", km, " km): ", paste(NEAR_SRC, vapply(near, sum, integer(1)), sep = " ", collapse = "; "), "  [", el(), " min]")

# ---- 4. helpers: a summary row from a set of plots --------------------------------------------------------------------------
IHS_SERIES <- c(S_IHS, S_IHPS)
period_of <- function(x) { y <- x$year[!is.na(x$year)]
  if (length(y) == 0) return("year not recorded"); r <- range(y)
  paste0(if (r[1] == r[2]) r[1] else paste0(r[1], "-", r[2]), if (anyNA(x$year)) paste0(" (", sum(is.na(x$year)), " plots without year)") else "") }
boot3 <- function(dat, v, weighted, stat = "median") boot_median_ci(dat[[v]], dat$cluster, B = B, seed = cfg$seed, w = if (weighted) dat$w else NULL, stat = stat)
summ_row <- function(dat, label, region, period = period_of(dat), is_trial = FALSE) {
  wt <- all(dat$series %in% IHS_SERIES)
  out <- tibble::tibble(source = label, region = region, period = period, plots = nrow(dat),
                        sites = dplyr::n_distinct(dat$site[!is.na(dat$site)]),
                        trials = if (is_trial) dplyr::n_distinct(dat$tid) else NA_integer_,
                        trials_with_zeroN = if (is_trial) dplyr::n_distinct(dat$tid[dat$tid %in% ctrl_tid]) else NA_integer_)
  for (v in names(VARS)) {
    r <- boot3(dat, v, wt)
    out[[paste0(v, "_median")]] <- r[[1]]; out[[paste0(v, "_low")]] <- r[["low"]]; out[[paste0(v, "_high")]] <- r[["high"]]
  }
  out
}
cols_first <- c("source", "region", "period", "plots", "sites", "trials", "trials_with_zeroN")

# ---- 5. T1 national and by region ----------------------------------------------------------------------------------------------
say("T1 ...")
# `survey`: NA for every source but the crop-cut surveys, which get a pooled row (survey = "pooled", the one drawn in the
# figures) followed by one row per survey (EiA 2022/23, AIDI 2023/24)
src_rows <- function(x, s_, r_) {
  rows <- list(summ_row(x, s_, r_, is_trial = s_ %in% c(S_OF, S_OS)) |> dplyr::mutate(survey = if (s_ == S_EIA) SV_POOL else NA_character_, .after = source))
  if (s_ == S_EIA) for (sv in c(SV_EIA, SV_AIDI)) { xs <- x |> dplyr::filter(survey == sv)
    if (nrow(xs) > 0) rows[[length(rows) + 1]] <- summ_row(xs, s_, r_) |> dplyr::mutate(survey = sv, .after = source) }
  rows
}
t1n <- purrr::map(SRC_ORDER, function(s_) { x <- d |> dplyr::filter(series == s_)
  if (nrow(x) == 0) return(NULL); dplyr::bind_rows(src_rows(x, s_, "Malawi")) }) |> dplyr::bind_rows()
tab(t1n |> dplyr::select(-region), "T1_sources_national")
t1r <- purrr::map(REGIONS, function(r_) purrr::map(SRC_ORDER, function(s_) {
  x <- d |> dplyr::filter(series == s_, region %in% r_)
  if (nrow(x) == 0) return(NULL)                                       # absent source: no rows
  rows <- src_rows(x, s_, r_)
  if (s_ %in% NEAR_SRC) { y <- d_near(s_) |> dplyr::filter(region %in% r_)
    if (nrow(y) > 0) rows[[length(rows) + 1]] <- summ_row(y, near_lab(s_), r_) |> dplyr::mutate(survey = NA_character_, .after = source) }
  dplyr::bind_rows(rows) }) |> dplyr::bind_rows()) |> dplyr::bind_rows()
tab(t1r, "T1_sources_region")
cc_n <- t1n |> dplyr::filter(source == S_EIA)
stopifnot(sum(cc_n$plots[cc_n$survey != SV_POOL]) == cc_n$plots[cc_n$survey == SV_POOL])   # the two surveys add up to the pooled row
say("T1 crop-cut surveys (plots, median yield kg/ha, median PFP-N): ", paste(cc_n$survey, cc_n$plots, round(cc_n$yield_median), round(cc_n$pfp_median, 1), collapse = "; "))

# ---- 5b. A2: measured-only check of the crop-cut yields (AIDI: some yields estimated with a fixed grain-to-cob ratio) ------
# EiA 2022/23 yields are all weighed (yield_estimated = FALSE); AIDI rows with is_gr_yield_corrected = corrected_value are estimated
a2 <- purrr::map(c(SV_EIA, SV_AIDI, SV_POOL), function(sv) {
  x <- d |> dplyr::filter(series == S_EIA, sv == SV_POOL | survey == sv)
  sub <- list(`all yields` = x, `measured only` = x |> dplyr::filter(yield_estimated %in% FALSE),
              `estimated only (grain-to-cob ratio)` = x |> dplyr::filter(yield_estimated %in% TRUE))
  purrr::imap(sub, function(z, nm) { if (nrow(z) == 0) return(NULL)
    yy <- boot3(z, "yield", FALSE); pp <- boot3(z, "pfp", FALSE); nn <- boot3(z, "N_rate", FALSE)
    tibble::tibble(survey = sv, subset = nm, plots = nrow(z), sites = dplyr::n_distinct(z$site[!is.na(z$site)]),
                   N_rate_median = nn[[1]], yield_median = yy[[1]], yield_low = yy[["low"]], yield_high = yy[["high"]],
                   pfp_median = pp[[1]], pfp_low = pp[["low"]], pfp_high = pp[["high"]]) }) |> dplyr::bind_rows()
}) |> dplyr::bind_rows()
tab(a2, "A2_aidi_measured_check")
say("A2 measured-only check: ", paste(a2$survey, a2$subset, a2$plots, round(a2$yield_median), round(a2$pfp_median, 1), sep = " ", collapse = " | "))
say("T1 done: ", nrow(t1n), " national rows, ", nrow(t1r), " regional rows  [", el(), " min]")

# ---- 6. M1 counts of what is near what -----------------------------------------------------------------------------------------
m1 <- purrr::map(NEAR_SRC, function(s_) {
  yy <- d_near(s_)
  src <- d |> dplyr::filter(series == s_) |> dplyr::summarise(source_plots = dplyr::n(), source_sites = dplyr::n_distinct(site[!is.na(site)]), .by = region)
  nn <- yy |> dplyr::summarise(ihs_plots_near = dplyr::n(), ihs_eas_near = dplyr::n_distinct(site), .by = c(region, year))
  all_w <- tidyr::expand_grid(region = REGIONS, year = c(2010L, 2013L, 2016L, 2019L)) |>
    dplyr::left_join(nn, by = c("region", "year"), relationship = "one-to-one") |>
    dplyr::left_join(src, by = "region", relationship = "many-to-one")
  all_w |> dplyr::mutate(source = s_, ihs_plots_near = dplyr::coalesce(ihs_plots_near, 0L), ihs_eas_near = dplyr::coalesce(ihs_eas_near, 0L),
                         source_plots = dplyr::coalesce(source_plots, 0L), source_sites = dplyr::coalesce(source_sites, 0L))
}) |> dplyr::bind_rows() |>
  dplyr::mutate(ihs_plots_eligible = vapply(seq_len(dplyr::n()), function(i) sum(d$series == S_IHS & d$near_ok & d$region %in% region[i] & d$year == year[i]), integer(1))) |>
  dplyr::select(source, region, wave = year, source_plots, source_sites, ihs_plots_eligible, ihs_plots_near, ihs_eas_near)
tab(m1, "M1_matched_counts")

# ---- 7. F1b dumbbells (national pooling) -----------------------------------------------------------------------------------------
say("F1b ...")
# Crop-cut rows (round 3 task 1): EiA 2022/23, AIDI 2023/24 and both pooled (the pooled row is the one of rounds 1-2, unchanged), each against
# the IHS plots within `km` km of ITS OWN sites; labels from config sources$crop_cut_labels. Trials: one row each, as before.
F1B_UNITS <- list(list(lab = CC_LAB[["eia"]], s = S_EIA, sv = SV_EIA), list(lab = CC_LAB[["aidi"]], s = S_EIA, sv = SV_AIDI),
                  list(lab = CC_LAB[["both"]], s = S_EIA, sv = NULL), list(lab = S_OF, s = S_OF, sv = NULL), list(lab = S_OS, s = S_OS, sv = NULL))
f1b_make <- function(only_from = NULL) purrr::map(F1B_UNITS, function(u_) {
  s_ <- u_$s
  keep <- d$series == s_ & (if (is.null(only_from) || s_ == S_EIA) TRUE else (!is.na(d$year) & d$year >= only_from))
  if (!is.null(u_$sv)) keep <- keep & d$survey %in% u_$sv
  x <- d[keep, ]
  y <- if (is.null(only_from) && is.null(u_$sv)) d_near(s_) else d[near_flags(s_, keep), ]
  if (nrow(x) == 0) { log_err("f1b", u_$lab, "no plots: row missing from F1b_dumbbells"); return(NULL) }
  purrr::map(names(VARS), function(v) {
    a_ <- boot3(x, v, FALSE); b_ <- if (nrow(y) > 0) boot3(y, v, TRUE) else c(NA_real_, NA_real_, NA_real_)
    tibble::tibble(source = u_$lab, variable = v, source_plots = nrow(x), source_median = a_[[1]], source_low = a_[["low"]], source_high = a_[["high"]],
                   ihs_near_plots = nrow(y), ihs_near_median = b_[[1]], ihs_near_low = b_[[2]], ihs_near_high = b_[[3]])
  }) |> dplyr::bind_rows() }) |> dplyr::bind_rows()
f1b <- f1b_make(); tab(f1b, "F1b_dumbbells")
stopifnot(setequal(f1b$source, c(CC_LAB[["eia"]], CC_LAB[["aidi"]], CC_LAB[["both"]], S_OF, S_OS)),
          sum(f1b$source_plots[f1b$variable == "pfp" & f1b$source %in% CC_LAB[c("eia", "aidi")]]) == f1b$source_plots[f1b$variable == "pfp" & f1b$source == CC_LAB[["both"]]])
f1b10 <- f1b_make(only_from = 2010L); tab(f1b10, "F1b_dumbbells_2010on")

# ---- 8. F3 by harvest year: geometric mean with CI --------------------------------------------------------------------------------
say("F3 ...")
PANELS <- c("Malawi", REGIONS)
in_panel <- function(x, r_) if (r_ == "Malawi") x else x |> dplyr::filter(region %in% r_)
gm_rows <- function(dat, panel, series, year_lab, mid_year, weighted) {
  # geometric mean (paper Fig 3) and median (talk figures, 04t; owner 2026-12-23: "use median instead" in the deck), same clusters and seed
  purrr::map(names(VARS), function(v) { r <- boot3(dat, v, weighted, "gmean"); m <- boot3(dat, v, weighted, "median")
    tibble::tibble(region = panel, variable = v, series = series, year = year_lab, mid_year = mid_year, plots = nrow(dat),
                   clusters = dplyr::n_distinct(dat$cluster), gmean = r[[1]], low = r[["low"]], high = r[["high"]],
                   median = m[[1]], med_low = m[["low"]], med_high = m[["high"]]) }) |> dplyr::bind_rows()
}
f3 <- list(); dropped <- list(); k <- 0
present <- function(s_, panel) nrow(in_panel(d |> dplyr::filter(series == s_), panel)) > 0
for (panel in PANELS) {
  # IHS all and IHS near each source present in the panel: one point per wave
  ser <- list(list(S_IHS, "IHS all", in_panel(d |> dplyr::filter(series == S_IHS), panel)))
  if (panel == "Malawi") ser <- c(ser, list(list(S_IHPS, "IHPS", d |> dplyr::filter(series == S_IHPS))))
  for (s_ in FIG_SRC) if (present(s_, panel)) ser <- c(ser, list(list(s_, paste("IHS near", s_), in_panel(d_near(s_), panel))))
  for (sx in ser) { x <- sx[[3]]
    for (w_ in sort(unique(x$year))) { k <- k + 1; f3[[k]] <- gm_rows(x |> dplyr::filter(year == w_), panel, sx[[2]], as.character(w_), w_, TRUE) } }
  # crop-cut surveys: one point per harvest year (EiA 2023, AIDI 2024); trials: yearly or pooled bins (>= min_n trials), undated trials not drawn
  x <- in_panel(d |> dplyr::filter(series == S_EIA), panel)
  for (w_ in sort(unique(x$year))) { k <- k + 1; f3[[k]] <- gm_rows(x |> dplyr::filter(year == w_), panel, S_EIA, as.character(w_), w_, FALSE) }
  for (s_ in c(S_OF, S_OS)) {
    x <- in_panel(d |> dplyr::filter(series == s_), panel); if (nrow(x) == 0) next
    x$bin <- trial_year_bins(x$year, x$tid, min_n = min_n, width = width)
    ntr <- tapply(x$tid[!is.na(x$bin)], x$bin[!is.na(x$bin)], function(z) length(unique(z)))
    und <- x |> dplyr::filter(is.na(bin))
    dropped[[length(dropped) + 1]] <- tibble::tibble(region = panel, series = s_, bin = c(names(ntr), "undated"),
      trials = c(as.integer(ntr), dplyr::n_distinct(und$tid)), plots = c(as.integer(table(x$bin[!is.na(x$bin)])[names(ntr)]), nrow(und)),
      drawn = c(as.integer(ntr) >= min_n, FALSE))
    for (b_ in names(ntr)[ntr >= min_n]) {
      yy <- x |> dplyr::filter(bin %in% b_); mid <- mean(as.numeric(strsplit(b_, "-")[[1]]))
      k <- k + 1; f3[[k]] <- gm_rows(yy, panel, s_, b_, mid, FALSE) }
  }
  say("F3 panel ", panel, " done  [", el(), " min]")
}
f3 <- dplyr::bind_rows(f3) |> dplyr::mutate(region = factor(region, PANELS)) |> dplyr::arrange(region, variable, series, mid_year) |> dplyr::mutate(region = as.character(region))
tab(f3, "F3_by_year")
f3d <- dplyr::bind_rows(dropped) |> dplyr::arrange(region, series, bin)
tab(f3d, "F3_trial_bins_dropped")
for (i in which(!f3d$drawn & f3d$bin != "undated")) log_err("trial_year_bin", paste(f3d$region[i], f3d$series[i], f3d$bin[i]), paste("bin with", f3d$trials[i], "trials (< trial_year_min_n) not drawn in Fig 3"))
nund <- f3d |> dplyr::filter(bin == "undated", region == "Malawi", trials > 0)
for (i in seq_len(nrow(nund))) log_err("trial_year", nund$series[i], paste(nund$trials[i], "trials (", nund$plots[i], "plots) have no planting date: not drawn in Fig 3 (in Table 1 and Fig 1b)"))

# ---- 9. F7b curves: PFP-N against N rate, median and IQR -----------------------------------------------------------------------------
say("F7b ...")
gr <- seq(rv$n_line_grid[1], rv$n_line_grid[2], by = rv$n_line_grid[3])
win <- function(x, centres) purrr::map(centres, function(c0) { z <- x$pfp[is.finite(x$pfp) & abs(x$N_rate / c0 - 1) <= rv$n_window_rel]
  tibble::tibble(N_mid = c0, n = length(z), median = if (length(z)) stats::median(z) else NA_real_,
                 q25 = if (length(z)) unname(stats::quantile(z, .25)) else NA_real_, q75 = if (length(z)) unname(stats::quantile(z, .75)) else NA_real_) }) |> dplyr::bind_rows()
# tested rates of the trials (rounded to kg N/ha) with at least min_trial_obs_per_rate plots, per panel; crop-cut surveys are read in windows at the pooled trial rates
tested <- function(x) { z <- x |> dplyr::mutate(N_mid = round(N_rate)) |>
    dplyr::summarise(n = dplyr::n(), median = stats::median(pfp), q25 = unname(stats::quantile(pfp, .25)), q75 = unname(stats::quantile(pfp, .75)), .by = N_mid)
  dplyr::arrange(z, N_mid) }
trial_all <- d |> dplyr::filter(series %in% c(S_OF, S_OS))
trial_rates <- sort(unique(tested(trial_all) |> dplyr::filter(n >= cfg$revision$min_trial_obs_per_rate) |> dplyr::pull(N_mid)))
f7 <- list()
for (panel in PANELS) {
  add <- function(series, kind, tbl) f7[[length(f7) + 1]] <<- dplyr::mutate(tbl, region = panel, series = series, kind = kind, .before = 1)
  add("IHS all", "line", win(in_panel(d |> dplyr::filter(series == S_IHS), panel), gr))
  for (s_ in FIG_SRC) if (present(s_, panel)) {
    add(paste("IHS near", s_), "line", win(in_panel(d_near(s_), panel), gr))
    x <- in_panel(d |> dplyr::filter(series == s_), panel)
    if (s_ == S_EIA) add(s_, "point (window at tested rate)", win(x, trial_rates))
    else add(s_, "point (tested rate)", tested(x) |> dplyr::filter(n >= cfg$revision$min_trial_obs_per_rate))
  }
}
f7 <- dplyr::bind_rows(f7) |> dplyr::mutate(drawn = n >= rv$min_plots_window | grepl("tested rate\\)$", kind) & n >= cfg$revision$min_trial_obs_per_rate)
tab(f7 |> dplyr::select(region, series, kind, N_mid, n, median, q25, q75, drawn), "F7b_curves")
# 9a. the same IHS line per survey wave (owner 2026-12-22: Fig. 7b on linear axes, one curve per wave; report figure R23_1b in 04h)
ihs_waves <- sort(unique(d$year[d$series == S_IHS]))
f7w <- list()
for (panel in PANELS) for (y_ in ihs_waves)
  f7w[[length(f7w) + 1]] <- dplyr::mutate(win(in_panel(d |> dplyr::filter(series == S_IHS, year == y_), panel), gr),
                                          region = panel, series = "IHS all", wave = y_, .before = 1)
f7w <- dplyr::bind_rows(f7w) |> dplyr::mutate(drawn = n >= rv$min_plots_window)
tab(f7w |> dplyr::select(region, series, wave, N_mid, n, median, q25, q75, drawn), "F7b_curves_by_wave")
say("F7b by wave: IHS waves ", paste(ihs_waves, collapse = ", "), "; ", sum(f7w$drawn), " of ", nrow(f7w), " windows drawn (>= ", rv$min_plots_window, " plots)")

# ---- 9b. Fig 1a map layers (no household data, no EA points) ---------------------------------------------------------------------------------
say("Fig 1a layers ...")
# trial sites (CAROB, published coordinates): rounded to 0.01 degree
site_tab <- d |> dplyr::filter(series %in% c(S_OF, S_OS), is.finite(lon), is.finite(lat)) |>
  dplyr::mutate(lon = round(lon, 2), lat = round(lat, 2), tid_ = tid) |>
  dplyr::summarise(plots = dplyr::n(), trials = dplyr::n_distinct(tid_[!is.na(tid_)]), .by = c(series, region, lon, lat, year))
# EiA crop cuts are farmers' fields (privacy, final fix wave 2026-12-19): cells of fig1_eia_cell_deg, plots summed, cells with
# fewer than fig1_eia_min_plots plots dropped from the layer and the figure
cell <- cfg$fig1_eia_cell_deg; eia_min <- cfg$fig1_eia_min_plots; stopifnot(is.numeric(cell), cell > 0, is.numeric(eia_min), eia_min >= 1)
eia_raw <- d |> dplyr::filter(series == S_EIA, is.finite(lon), is.finite(lat))
eia_pts <- eia_raw |> dplyr::distinct(lon2 = round(lon, 2), lat2 = round(lat, 2))
# Crop-cut surveys (EiA 2022/23 and AIDI 2023/24, owner R5): one layer, cells per harvest year (a cell holds plots of one survey),
# the same privacy rule for both. Names "eia_*" = both surveys pooled (kept for the text keys); "cc_<survey>_*" = per survey.
cell_of <- function(z) z |> dplyr::mutate(lon = (floor(lon / cell) + 0.5) * cell, lat = (floor(lat / cell) + 0.5) * cell) |>
  dplyr::summarise(plots = dplyr::n(), trials = 0L, region = names(which.max(table(region))), .by = c(series, survey, lon, lat, year))
eia_cells <- cell_of(eia_raw)
eia_keep <- eia_cells |> dplyr::filter(plots >= eia_min)
stopifnot(all(eia_keep$plots >= eia_min))
sv_rows <- purrr::map(c(eia = SV_EIA, aidi = SV_AIDI), function(sv) { z <- eia_raw |> dplyr::filter(survey == sv); cz <- cell_of(z); kz <- cz |> dplyr::filter(plots >= eia_min)
  c(plots = nrow(z), cells = nrow(cz), cells_kept = nrow(kz), plots_dropped = sum(cz$plots) - sum(kz$plots)) })
tab(tibble::tibble(
  name  = c("eia_points_001deg", "eia_plots", "eia_cells", "eia_cells_kept", "eia_cells_dropped", "eia_plots_dropped", "eia_cell_deg", "eia_min_plots",
            paste0("cc_", rep(names(sv_rows), each = 4), "_", names(sv_rows[[1]]))),
  value = c(nrow(eia_pts), nrow(eia_raw), nrow(eia_cells), nrow(eia_keep), nrow(eia_cells) - nrow(eia_keep),
            sum(eia_cells$plots) - sum(eia_keep$plots), cell, eia_min, unlist(sv_rows, use.names = FALSE))), "F1a_eia_cells")
say("Fig 1a crop-cut surveys: ", nrow(eia_pts), " points at 0.01 deg -> ", nrow(eia_cells), " cells of ", cell, " deg; ", nrow(eia_cells) - nrow(eia_keep),
    " cells (", sum(eia_cells$plots) - sum(eia_keep$plots), " plots) with < ", eia_min, " plots dropped; per survey (plots, cells, kept, plots dropped): ",
    paste(names(sv_rows), vapply(sv_rows, paste, character(1), collapse = "/"), collapse = "; "))
site_tab <- dplyr::bind_rows(site_tab, eia_keep) |>
  dplyr::mutate(series = as.character(series)) |> dplyr::arrange(series, year, lon, lat)
stopifnot(nrow(site_tab) > 0, !anyNA(site_tab$series))
sites_sf <- sf::st_as_sf(site_tab |> dplyr::rename(harvest_year = year), coords = c("lon", "lat"), crs = 4326, remove = FALSE)
ea_pts <- d |> dplyr::filter(series == S_IHS, near_ok) |> dplyr::distinct(site, lon, lat)
ea_u <- sf::st_transform(sf::st_as_sf(ea_pts, coords = c("lon", "lat"), crs = 4326), 32736)
hexg <- sf::st_sf(geometry = sf::st_make_grid(sf::st_union(sf::st_buffer(gadm_r, 20000)), cellsize = cfg$fig1_hex_km * 1000, square = FALSE))
hexg$n_eas <- lengths(sf::st_intersects(hexg, ea_u))
hexg <- hexg[hexg$n_eas > 0, ]
# privacy margin (owner 2026-12-19): cells with fewer than fig1_hex_min_eas EAs are not exported or drawn
hex_min <- cfg$fig1_hex_min_eas; stopifnot(is.numeric(hex_min), hex_min >= 1)
n_hex_all <- nrow(hexg); n_hex_sup <- sum(hexg$n_eas < hex_min); n_ea_sup <- sum(hexg$n_eas[hexg$n_eas < hex_min])
hexg <- hexg[hexg$n_eas >= hex_min, ]
say("Fig 1a hexagons: ", n_hex_sup, " of ", n_hex_all, " cells with < ", hex_min, " EAs suppressed (", n_ea_sup, " EAs), ", nrow(hexg), " drawn")
dist24 <- a |> dplyr::filter(wave == 2024, is.finite(lon), is.finite(lat)) |>
  dplyr::mutate(lon = round(lon, 2), lat = round(lat, 2)) |> dplyr::count(lon, lat, name = "plots")
d24_sf <- sf::st_as_sf(dist24, coords = c("lon", "lat"), crs = 4326, remove = FALSE)
lay <- p(cfg$paths$figures, "Fig1a_map_layers.gpkg"); if (file.exists(lay)) file.remove(lay)
sf::st_write(sites_sf, lay, layer = "sites", quiet = TRUE)
sf::st_write(sf::st_transform(hexg, 4326), lay, layer = "ihs_hex", quiet = TRUE)
sf::st_write(d24_sf, lay, layer = "ihs_2024_districts", quiet = TRUE)
sf::st_write(sf::st_transform(gadm_r, 4326), lay, layer = "regions", quiet = TRUE)
say("Fig 1a layers: ", nrow(sites_sf), " site-year rows, ", nrow(hexg), " hexagons (", sum(hexg$n_eas), " EAs), ", nrow(d24_sf), " district locations  [", el(), " min]")

# ---- 10. printouts for the run log ------------------------------------------------------------------------------------------------------
say("F3 rows per region x series: ", paste(utils::capture.output(print(as.data.frame(table(f3$region, f3$series)) |> dplyr::filter(Freq > 0), row.names = FALSE)), collapse = " | "))
say("F7b drawn rows per region x series: ", paste(utils::capture.output(print(as.data.frame(table(f7$region[f7$drawn], f7$series[f7$drawn])) |> dplyr::filter(Freq > 0), row.names = FALSE)), collapse = " | "))
say("03m done in ", el(), " min")
# ------------------------------- END OF SCRIPT --------------------------------
