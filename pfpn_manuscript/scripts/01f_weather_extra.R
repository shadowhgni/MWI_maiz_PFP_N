# ==============================================================================
# 01f_weather_extra.R - extra weather indices per maize plot: dekadal rainfall
#                       variability and aridity (owner comments, 2026-12-13)
# ------------------------------------------------------------------------------
# What it does
#   Adds, for every plot and its own season, on the same 0.1 deg grid and the
#   same plot locations as 01d (EA cell; else mean of the district's surveyed
#   EA cells; else district centroid):
#     dekcv_<w>   coefficient of variation (sd / mean) of the 10-day (dekadal)
#                 CHIRPS rainfall totals over the window's months (JFM, DJFM);
#                 high = rain arrived unevenly (dry spells between storms)
#     drydek_<w>  number of dry dekads (rain < dry_dekad_mm) in the window
#     ai_<w>      aridity index = rainfall / reference evapotranspiration over
#                 the months (CHIRPS monthly / TerraClimate pet); < 1 = demand
#                 exceeds supply (JFM, NDJFMA = Nov-Apr)
#   Windows and threshold come from config.yml (climate: dek_windows,
#   dry_dekad_mm, aridity_windows).
# Reads   pfpn_manuscript/interim/analysis_plots.rds, survey_covariates.rds (01c)
#         CHIRPS dekadal .tif.gz files (config climate: chirps_dekadal_dir), read
#         through GDAL's /vsigzip/ (no unzipping); CHIRPS monthly and TerraClimate
#         pet as in 01d
# Writes  pfpn_manuscript/interim/weather_extra.rds (plot level, internal)
#         pfpn_manuscript/tables/S_weather_extra_by_round.csv (round means)
#         logs/errors.csv (missing dekads or plots without location), logs/run_log.txt
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/01f_weather_extra.R")   (~3-8 min)
#         e.g. after adding a window in config.yml, re-run this, then 03d.
# Needs   install.packages(c("terra", "dplyr", "tidyr", "yaml", "here", "readr", "tibble"))
#         base packages: stats, utils
#         OneDrive folder Spatial_data_repository/rainfall reachable (synced)
# ==============================================================================

rm(list = ls())

pkgs <- c("terra", "dplyr", "tidyr", "yaml", "here", "readr", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
cc  <- cfg$climate
p   <- function(...) here::here(...)
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [01f_weather_extra] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "01f_weather_extra.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
t0 <- Sys.time()
key <- c("source", "hhid", "plot_id")

# ---- 1. grid template and plot locations (same rules as 01d) -------------------------------
months <- seq(as.Date(cc$first_month), by = "month", length.out = 540)
chirps <- terra::rast(p(cc$chirps))
fact <- round(cc$grid_res_deg / terra::res(chirps)[1])
pr  <- terra::aggregate(chirps, fact = fact, fun = "mean", na.rm = TRUE)     # 0.1 deg monthly rainfall
pet <- terra::resample(terra::rast(p(sprintf(cc$terraclimate, "pet"))), pr, method = "average")
if (terra::nlyr(pr) != 540 || terra::nlyr(pet) != 540) stop("monthly grids do not have 540 layers")

a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
s <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
stopifnot(!anyDuplicated(a[key]), !anyDuplicated(s[key]))
d <- dplyr::left_join(a[, c(key, "wave", "adm2", "lat", "lon", "geo_level")],
                      s[, c(key, "season_end")], by = key, relationship = "one-to-one")
d$cell_own <- terra::cellFromXY(pr, cbind(d$lon, d$lat))
ea_pts <- !is.na(d$geo_level) & d$geo_level == "EA (modified coordinates)" & !is.na(d$cell_own)
dist_cells <- d[ea_pts, c("adm2", "cell_own")] |> dplyr::distinct() |> dplyr::filter(!is.na(adm2))
d$clim_loc <- dplyr::case_when(ea_pts ~ "EA",
                               !is.na(d$adm2) & d$adm2 %in% dist_cells$adm2 ~ "district EA mean",
                               !is.na(d$cell_own) ~ "district centroid",
                               .default = "none")
d$season <- dplyr::coalesce(as.integer(d$season_end), as.integer(d$wave))
cells <- sort(unique(c(d$cell_own[d$clim_loc %in% c("EA", "district centroid")], dist_cells$cell_own)))
seasons <- sort(unique(d$season))
xy <- terra::xyFromCell(pr, cells)
say("cells: ", length(cells), "; seasons: ", paste(seasons, collapse = ", "))

# ---- 2. dekadal rainfall at the cells --------------------------------------------------------
# a dekad of season s: months >= 8 belong to calendar year s - 1
dek_months <- sort(unique(unlist(cc$dek_windows)))
need <- tidyr::expand_grid(season = seasons, month = dek_months, dek = 1:3) |>
  dplyr::mutate(year = ifelse(month >= cfg$covariates$season_start_month, season - 1L, season),
                file = file.path(p(cc$chirps_dekadal_dir), sprintf("chirps-v2.0.%d.%02d.%d.tif.gz", year, month, dek)))
miss_f <- need$file[!file.exists(need$file)]
if (length(miss_f) > 0) {
  for (f in miss_f) log_err("dekadal_file", basename(f), "CHIRPS dekadal file missing")
  stop(length(miss_f), " dekadal files missing (listed in logs/errors.csv); first: ", basename(miss_f[1]))
}
# template in 0.05 deg covering the 0.1 deg grid; aggregate each dekad to the 0.1 deg cells
ext <- terra::ext(pr)
dek_val <- matrix(NA_real_, nrow(need), length(cells))
for (i in seq_len(nrow(need))) {
  r <- terra::rast(paste0("/vsigzip/", need$file[i]))
  r <- terra::crop(r, ext, snap = "out")
  r[r < 0] <- NA                                            # CHIRPS no-data is -9999
  r <- terra::resample(r, pr[[1]], method = "average")
  dek_val[i, ] <- terra::extract(r, xy)[, 1]
  if (i %% 25 == 0 || i == nrow(need)) say("dekads read: ", i, " of ", nrow(need),
                                           "; elapsed ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")
}
if (anyNA(dek_val)) {
  nb <- sum(colSums(is.na(dek_val)) > 0)
  log_err("dekadal_values", "cells", paste(nb, "cells with a missing dekad (lake edge?)"))
  say("WARNING: ", nb, " cells with a missing dekad")
}

dk <- list()
for (w in names(cc$dek_windows)) {
  rows_w <- need$month %in% cc$dek_windows[[w]]
  for (sn in seasons) {
    m <- dek_val[rows_w & need$season == sn, , drop = FALSE]
    dk[[length(dk) + 1]] <- tibble::tibble(cell = cells, season = sn, window = w,
                                           dekcv = apply(m, 2, stats::sd) / colMeans(m),
                                           drydek = colSums(m < cc$dry_dekad_mm))
  }
}
dk <- dplyr::bind_rows(dk) |>
  tidyr::pivot_wider(id_cols = c(cell, season), names_from = window, values_from = c(dekcv, drydek))

# ---- 3. aridity index (monthly rainfall / pet) -------------------------------------------------
P   <- t(as.matrix(terra::extract(pr, xy)));  PET <- t(as.matrix(terra::extract(pet, xy)))   # month x cell
yrs <- as.integer(format(months, "%Y")); mos <- as.integer(format(months, "%m"))
ai <- list()
for (w in names(cc$aridity_windows)) {
  mw <- cc$aridity_windows[[w]]
  for (sn in seasons) {
    rr <- which(mos %in% mw & ((mos < cfg$covariates$season_start_month & yrs == sn) | (mos >= cfg$covariates$season_start_month & yrs == sn - 1)))
    if (length(rr) != length(mw)) { log_err("aridity", paste(w, sn), "months outside the climate file"); next }
    ai[[length(ai) + 1]] <- tibble::tibble(cell = cells, season = sn, window = w,
                                           ai = colSums(P[rr, , drop = FALSE]) / colSums(PET[rr, , drop = FALSE]))
  }
}
ai <- dplyr::bind_rows(ai) |> tidyr::pivot_wider(id_cols = c(cell, season), names_from = window, values_from = ai, names_prefix = "ai_")
idx_w <- dplyr::full_join(dk, ai, by = c("cell", "season"), relationship = "one-to-one")
icols <- setdiff(names(idx_w), c("cell", "season"))

# ---- 4. attach to plots (EA cell, district EA mean, centroid) ---------------------------------
own <- d |> dplyr::filter(clim_loc %in% c("EA", "district centroid")) |>
  dplyr::select(dplyr::all_of(key), season, cell = cell_own) |>
  dplyr::left_join(idx_w, by = c("cell", "season"), relationship = "many-to-one") |> dplyr::select(-cell)
dmean <- dist_cells |> dplyr::inner_join(idx_w, by = c(cell_own = "cell"), relationship = "many-to-many") |>
  dplyr::summarise(dplyr::across(dplyr::all_of(icols), mean), .by = c(adm2, season))
dis <- d |> dplyr::filter(clim_loc == "district EA mean") |>
  dplyr::select(dplyr::all_of(key), adm2, season) |>
  dplyr::left_join(dmean, by = c("adm2", "season"), relationship = "many-to-one") |> dplyr::select(-adm2)
out <- dplyr::bind_rows(own, dis) |> dplyr::select(-season)
stopifnot(!anyDuplicated(out[key]))
out <- d |> dplyr::select(dplyr::all_of(key), wave) |> dplyr::left_join(out, by = key, relationship = "one-to-one")
saveRDS(out, p(cfg$paths$interim, "weather_extra.rds"))

summ <- out |> dplyr::semi_join(a[a$L4, key], by = key) |>
  dplyr::summarise(plots = dplyr::n(), dplyr::across(dplyr::all_of(icols), ~ round(mean(.x, na.rm = TRUE), 3)),
                   pct_missing = round(100 * mean(is.na(.data[[icols[1]]])), 1), .by = wave) |> dplyr::arrange(wave)
readr::write_csv(summ, p(cfg$paths$tables, "S_weather_extra_by_round.csv"))
print(as.data.frame(summ))
say("done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")

# ------------------------------- END OF SCRIPT --------------------------------
