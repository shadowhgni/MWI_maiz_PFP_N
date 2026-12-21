# ==============================================================================
# 01h_aidi_crop_cuts.R - AIDI 2023/24 maize crop cuts (Malawi) in the columns of the EiA crop cuts
#                        (owner decision R5, 2026-12-20: AIDI joins EiA 2022/23 as one source "Crop-cut surveys")
# ------------------------------------------------------------------------------
# What it does
#   1. Reads the curated AIDI maize file (config aidi: maize_rds; one row per farmer field, planted 2023, harvested
#      2024; Malawi and Zambia), read only, outside the project. Only the columns needed downstream are kept ON READ
#      (a whitelist): farmer name, farmer id, field name, record uuid and every other column are dropped and never
#      printed or written. Coordinates are kept in the interim file only (as the EiA coordinates in pfpn_unified.rds),
#      never printed.
#   2. Keeps Malawi (aidi: country) and maps the columns to those of the EiA rows of pfpn_unified.rds that 03m uses:
#        longitude, latitude (latitude is stored as text: converted to a number), date = harvest date (year 2024, the
#        harvest year, as EiA 2022/23 has year 2023), N_fertilizer = the N rate on the area chosen in aidi: n_area
#        (owner R4-8, 2026-12-21): "reported" = kg N applied / farmer-reported maize field size (maize_field_size_ha),
#        with kg N applied = mineral_n_rate_kg_ha x geotraced area (the file's rate is kg N / geotraced area, checked
#        exactly on every field); "gps" = mineral_n_rate_kg_ha as in the file. The GPS rate is kept as N_rate_gps
#        (interim only) for the sensitivity check. yield = all_gr_yield_kg_ha
#        (dry grain, kg/ha; measured or estimated with a fixed grain-to-cob ratio), yield_estimated =
#        is_gr_yield_corrected == "corrected_value" (FALSE = measured, "original_value"), adm2 = district_gadm.
#   3. Converts the dry grain to aidi$yield_moisture % moisture (12 %), as pfpn_scripts/02.pfpn_compile.R does for EiA
#      (eia_yield_moisture = 12): yield = dry grain / (1 - 0.12). Set yield_moisture: null to keep dry grain.
#   4. Leaves out, in this order, with counts per rule: yield missing, N rate missing, yield > aidi$yield_cap
#      (12,000 kg/ha, on the yield analysed, i.e. AFTER the moisture conversion: dry grain > 10,560 kg/ha at 12 %;
#      fix round 1, 2026-12-20), N rate > aidi$n_cap (1,000 kg N/ha).
#      Not dropped here, the same rules as for EiA are applied in 03m for every source: N rate outside the main-sample
#      window (filters: n_window_kg_ha, 10-300 kg N/ha; this removes the N = 0 fields) and yield 0 (PFP-N geometric
#      mean needs yield > 0; EiA 2022/23 has no zero yield). Their counts are written here as information rows.
# Reads   params/config.yml (aidi:, filters:), the AIDI rds named in aidi: maize_rds (read only)
# Writes  pfpn_manuscript/interim/aidi_crop_cuts.rds (field level, with coordinates; interim only, never committed)
#         pfpn_manuscript/tables/A1_aidi_filter.csv (counts only: rows in, out, left per rule)
#         logs/run_log.txt; logs/errors.csv (one row per rule that drops fields)
# Run     open R in the project root (PFP_N_MWI/), not as Administrator, then
#           source("pfpn_manuscript/scripts/01h_aidi_crop_cuts.R")      (a few seconds)
#         or as step 01h of run_all.R (before 03m, which reads interim/aidi_crop_cuts.rds)
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here"))
#         base packages: stats, utils, tools
#         the OneDrive folder holding the AIDI file must be synced (path in config aidi: maize_rds)
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "tibble", "yaml", "here")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [01h_aidi_crop_cuts] ", ...)
  message(msg); dir.create(p("logs"), showWarnings = FALSE); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv"); dir.create(dirname(f), showWarnings = FALSE)
  row <- data.frame(time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"), skill = "pfpn_manuscript", step = step, unit = unit,
                    file = "01h_aidi_crop_cuts.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f), qmethod = "double")
  message("LOGGED ", step, " ", unit, ": ", msg)
}

ai <- cfg$aidi
if (is.null(ai) || is.null(ai$maize_rds) || !is.numeric(ai$yield_cap) || !is.numeric(ai$n_cap) || is.null(ai$country))
  stop("config aidi: needs maize_rds, country, yield_cap and n_cap", call. = FALSE)
nwin <- unlist(cfg$filters$n_window_kg_ha); stopifnot(length(nwin) == 2)
moist <- ai$yield_moisture                                      # NULL = dry grain as delivered
stopifnot(is.null(moist) || (is.numeric(moist) && moist >= 0 && moist < 100))

# ---- 1. read (only the whitelisted columns survive this step) ------------------------------------------------------------
f_in <- p(ai$maize_rds)
if (!file.exists(f_in)) {
  log_err("read", "AIDI", paste("AIDI file not found (config aidi: maize_rds):", ai$maize_rds))
  stop("AIDI file not found: ", f_in, " (is the OneDrive folder synced?)", call. = FALSE)
}
keep_cols <- c("country", "longitude", "latitude", "district_gadm", "date_harvesting",
               "mineral_n_rate_kg_ha", "all_gr_yield_kg_ha", "is_gr_yield_corrected",
               "plot_geotraced_area_m2", "maize_field_size_ha")   # areas only (the trace itself is not kept)
raw <- as.data.frame(readRDS(f_in))
miss_c <- setdiff(keep_cols, names(raw))
if (length(miss_c) > 0) { log_err("read", "AIDI", paste("columns missing:", paste(miss_c, collapse = ", "))); stop("AIDI columns missing: ", paste(miss_c, collapse = ", "), call. = FALSE) }
pii_like <- grep("name|phone|tel|enum|contact|uuid|_id", names(raw), value = TRUE, ignore.case = TRUE)
n_file <- nrow(raw)
x <- raw[, keep_cols]; rm(raw)                                  # names, ids, phones and all other columns dropped here
stopifnot(!any(pii_like %in% names(x)))
say("read ", n_file, " rows; ", length(keep_cols), " columns kept, ", length(pii_like), " identifier-like columns dropped on read (",
    paste(pii_like, collapse = ", "), ")")

# ---- 2. Malawi, EiA columns ------------------------------------------------------------------------------------------------
x <- x[tolower(trimws(x$country)) == tolower(ai$country), ]
n_mwi <- nrow(x)
if (n_mwi == 0) { log_err("country", "AIDI", paste("no row with country", ai$country)); stop("no AIDI row for ", ai$country, call. = FALSE) }
lat <- suppressWarnings(as.numeric(as.character(x$latitude)))
lon <- suppressWarnings(as.numeric(as.character(x$longitude)))
bad_lat <- sum(!is.na(x$latitude) & nzchar(trimws(as.character(x$latitude))) & is.na(lat))
if (bad_lat > 0) log_err("latitude", "AIDI", paste(bad_lat, "latitudes are text that is not a number: set to missing (field kept, no matching)"))
corr <- as.character(x$is_gr_yield_corrected)
bad_corr <- setdiff(unique(corr[!is.na(corr)]), c("corrected_value", "original_value"))
if (length(bad_corr) > 0) { msg <- paste("is_gr_yield_corrected has unknown values:", paste(bad_corr, collapse = ", ")); log_err("yield_flag", "AIDI", msg); stop(msg, call. = FALSE) }
y <- tibble::tibble(
  program = "AIDI", source = "AIDI_2024_survey", survey = "AIDI 2023/24", crop = "maize", country = "Malawi",
  adm2 = tools::toTitleCase(tolower(as.character(x$district_gadm))),
  latitude = lat, longitude = lon,
  date = as.character(x$date_harvesting),
  N_rate_gps = suppressWarnings(as.numeric(x$mineral_n_rate_kg_ha)),          # kg N / geotraced area, as in the file
  area_gps_ha = suppressWarnings(as.numeric(x$plot_geotraced_area_m2)) / 1e4,
  area_rep_ha = suppressWarnings(as.numeric(x$maize_field_size_ha)),
  yield_dm = suppressWarnings(as.numeric(x$all_gr_yield_kg_ha)),       # dry grain as delivered, kg/ha
  yield_moisture = if (is.null(moist)) 0 else moist,
  yield_estimated = ifelse(is.na(corr), NA, corr == "corrected_value"),
  yield_source = "crop_cut", crop_cut = TRUE)
# N rate on the area chosen in aidi: n_area (owner R4-8): kg N applied = file rate x geotraced area, divided by the
# reported maize field size; a field with N = 0 stays 0; a missing or non-positive reported size gives NA (n_missing rule)
n_area <- if (is.null(ai$n_area)) "gps" else ai$n_area
if (!n_area %in% c("gps", "reported")) stop("config aidi: n_area must be gps or reported", call. = FALSE)
y$N_fertilizer <- if (n_area == "gps") y$N_rate_gps else
  ifelse(y$N_rate_gps %in% 0, 0, ifelse(is.finite(y$area_rep_ha) & y$area_rep_ha > 0, y$N_rate_gps * y$area_gps_ha / y$area_rep_ha, NA_real_))
say("N rate on the ", n_area, " area (aidi: n_area); median of N > 0: GPS ", round(stats::median(y$N_rate_gps[y$N_rate_gps > 0], na.rm = TRUE), 1),
    ", reported ", round(stats::median((y$N_rate_gps * y$area_gps_ha / y$area_rep_ha)[y$N_rate_gps > 0], na.rm = TRUE), 1), " kg N/ha")
# moisture basis of the yield analysed (as EiA); the yield cap below is applied to this value
y$yield <- if (is.null(moist)) y$yield_dm else y$yield_dm / (1 - moist / 100)
yrs <- unique(substr(y$date, 1, 4))
if (!identical(sort(yrs[!is.na(yrs)]), "2024")) log_err("harvest_year", "AIDI", paste("harvest years other than 2024:", paste(yrs, collapse = ", ")))

# ---- 3. rules, in order, with counts --------------------------------------------------------------------------------------
# A1 columns: rows_in / rows_out / rows_left for the rules that remove fields here; rows_counted for information rows
# (fields kept here and counted, e.g. those the 03m rules will leave out, as for EiA)
cnt <- list(
  tibble::tibble(step = "file", rule = "rows in the AIDI file (Malawi and Zambia)", action = "read", rows_in = n_file, rows_out = 0L, rows_left = n_file),
  tibble::tibble(step = "country", rule = paste("country =", ai$country, "(other countries left out)"), action = "left out", rows_in = n_file, rows_out = n_file - n_mwi, rows_left = n_mwi))
rule <- function(dat, drop, step, label) {
  n_out <- sum(drop)
  cnt[[length(cnt) + 1]] <<- tibble::tibble(step = step, rule = label, action = "left out", rows_in = nrow(dat), rows_out = n_out, rows_left = nrow(dat) - n_out)
  if (n_out > 0) log_err(step, "AIDI", paste(n_out, "Malawi fields left out:", label))
  dat[!drop, ]
}
y <- rule(y, is.na(y$yield_dm), "yield_missing", "grain yield missing")
y <- rule(y, is.na(y$N_fertilizer), "n_missing", if (n_area == "reported") "mineral N rate missing, or reported maize field size missing / zero (aidi: n_area = reported)" else "mineral N rate missing")
n_cap_dm_only <- sum(y$yield_dm <= ai$yield_cap & y$yield > ai$yield_cap, na.rm = TRUE)   # out only because the cap is on the converted yield
y <- rule(y, y$yield > ai$yield_cap, "yield_cap", paste0("grain yield > ", ai$yield_cap, " kg/ha at ", if (is.null(moist)) "dry matter" else paste0(moist, " % moisture"),
                                                         " (aidi: yield_cap; ", n_cap_dm_only, " of them have dry grain <= ", ai$yield_cap, ")"))
y <- rule(y, y$N_fertilizer > ai$n_cap, "n_cap", paste0("N rate > ", ai$n_cap, " kg N/ha (aidi: n_cap)"))
n_kept <- nrow(y)
info <- function(step, label, n, action = "counted (kept here; 03m applies this rule to every source, EiA included)")
  tibble::tibble(step = step, rule = label, action = action, rows_in = n_kept, rows_counted = as.integer(n))
in_win <- y$N_fertilizer >= nwin[1] & y$N_fertilizer <= nwin[2]
in_s <- in_win & y$yield_dm > 0
cnt <- c(cnt, list(
  info("n_zero", "N rate = 0 (outside the main-sample N window)", sum(y$N_fertilizer == 0)),
  info("n_window", paste0("N rate outside ", nwin[1], "-", nwin[2], " kg N/ha (filters: n_window_kg_ha), zeros included"), sum(!in_win)),
  info("yield_zero", "grain yield = 0 (03m keeps yield > 0)", sum(y$yield_dm <= 0)),
  info("yield_zero_in_window", "grain yield = 0 among fields in the N window (logged again by 03m as yield_not_positive)", sum(in_win & y$yield_dm <= 0)),
  info("in_03m_sample", "fields in the N window with yield > 0: enter 03m", sum(in_s), "counted"),
  info("in_03m_measured", "of which grain yield measured (is_gr_yield_corrected = original_value)", sum(in_s & y$yield_estimated %in% FALSE), "counted"),
  info("in_03m_estimated", "of which grain yield estimated with the grain-to-cob ratio (corrected_value)", sum(in_s & y$yield_estimated %in% TRUE), "counted"),
  info("no_coordinates", "no coordinates (region from the district name; not in the 20-km matching or the map)", sum(!is.finite(y$latitude) | !is.finite(y$longitude)), "counted")))
a1 <- dplyr::bind_rows(cnt) |> dplyr::select(step, rule, action, rows_in, rows_out, rows_left, rows_counted)
readr::write_csv(a1, p(cfg$paths$tables, "A1_aidi_filter.csv"))

# ---- 4. PFP-N, write ---------------------------------------------------------------------------------------------------------
y$pfp_n <- ifelse(y$N_fertilizer > 0, y$yield / y$N_fertilizer, NA_real_)
stopifnot(nrow(y) == n_kept, !anyNA(y$yield), !anyNA(y$N_fertilizer), all(y$yield <= ai$yield_cap), all(y$N_fertilizer <= ai$n_cap))
dir.create(p(cfg$paths$interim), showWarnings = FALSE, recursive = TRUE)
saveRDS(y, p(cfg$paths$interim, "aidi_crop_cuts.rds"))
say("Malawi ", n_mwi, " fields -> ", n_kept, " kept after the caps (", paste(a1$step[a1$action == "left out"], a1$rows_out[a1$action == "left out"], sep = " ", collapse = "; "),
    "); in the 03m sample (N ", nwin[1], "-", nwin[2], ", yield > 0): ", sum(in_win & y$yield_dm > 0),
    "; yield moisture ", if (is.null(moist)) "dry grain as delivered" else paste0(moist, " %"),
    "; median yield (kept) ", round(stats::median(y$yield)), " kg/ha")
# ------------------------------- END OF SCRIPT --------------------------------
