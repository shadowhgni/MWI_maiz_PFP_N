# ==============================================================================
# 01d_climate_covariates.R - rainfall / water-stress indices and growing degree
#                            days for every maize plot, on a 0.1 deg (~10 km) grid
# ------------------------------------------------------------------------------
# What it does
#   1. Reads CHIRPS v2 monthly rainfall (0.05 deg) and TerraClimate monthly
#      reference evapotranspiration (pet), tmax and tmin (1/24 deg), Jan 1981 -
#      Dec 2025, and brings all four to one 0.1 deg grid (cell means).
#   2. For each grid cell and season (season = year the rains end), computes
#      9 candidate climate indices = 3 indices x 3 windows:
#        spi   Standardised Precipitation Index (gamma fit, SPEI::spi)
#        spei  Standardised Precipitation-Evapotranspiration Index on
#              rainfall - pet (log-logistic fit, SPEI::spei)
#        anom  rainfall anomaly = window rainfall - baseline mean (config climate: baseline), in 100 mm
#      windows JF (Jan-Feb), JFM (Jan-Mar), DJFMA (Dec-Apr), all ending in the
#      season year; distributions fitted on the config climate: baseline period (1981-2020 since 2026-12-15).
#   3. Growing degree days (GDD) of each plot between its own planting and
#      harvest dates (01c): daily rate per month = max(0, (min(tmax, 30) +
#      max(tmin, 10)) / 2 - 10), times the days of that month in the season
#      (monthly approximation: no daily temperature in TerraClimate).
#   4. Location: the plot's EA coordinates (2010-2019, World Bank modified
#      coordinates). Plots without EA coordinates (all 2024 plots have only a
#      district centroid; ~11% of plots have none) get the mean over the cells
#      of all surveyed EA locations of the same district (all rounds); if the
#      district has none, the plot's own district centroid. Each plot carries
#      clim_loc saying which. Season: from 01c; if unknown (86 plots), the
#      round year, flagged season_imputed.
# Reads   pfpn_manuscript/interim/analysis_plots.rds (02_build_sample.R)
#         pfpn_manuscript/interim/survey_covariates.rds (01c)
#         climate files named in config.yml (climate:)
# Writes  pfpn_manuscript/interim/climate_covariates.rds (plot level, internal)
#         pfpn_manuscript/tables/S_climate_by_round.csv (round means, aggregates only)
#         logs/errors.csv (plots with no climate), logs/run_log.txt
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/01d_climate_covariates.R")   (~2-5 min)
#         e.g. after re-downloading CHIRPS, re-run this, then 01e and 03c.
# Needs   install.packages(c("terra", "SPEI", "dplyr", "tidyr", "yaml", "here", "readr", "tibble"))
#         (SPEI may need a user library: it is in %LOCALAPPDATA%/R/win-library/4.6)
#         base packages: stats, utils
#         climate files in pfpn_compiled/raw/covariates (see PROVENANCE.yml there)
# ==============================================================================

rm(list = ls())

pkgs <- c("terra", "SPEI", "dplyr", "tidyr", "yaml", "here", "readr", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
cc  <- cfg$climate
p   <- function(...) here::here(...)
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [01d_climate] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "01d_climate_covariates.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
t0 <- Sys.time()

# ---- 1. climate grids on 0.1 deg ----------------------------------------------------
months <- seq(as.Date(cc$first_month), by = "month", length.out = 540)
chirps <- terra::rast(p(cc$chirps))
if (terra::nlyr(chirps) != length(months)) stop("CHIRPS has ", terra::nlyr(chirps), " layers, expected ", length(months))
fact <- round(cc$grid_res_deg / terra::res(chirps)[1])
pr <- terra::aggregate(chirps, fact = fact, fun = "mean", na.rm = TRUE)          # 0.1 deg template
tc <- lapply(c(pet = "pet", tmax = "tmax", tmin = "tmin"), function(v) {
  r <- terra::rast(p(sprintf(cc$terraclimate, v)))
  if (terra::nlyr(r) != length(months)) stop("TerraClimate ", v, " has ", terra::nlyr(r), " layers, expected ", length(months))
  if (!identical(format(terra::time(r)[c(1, 540)], "%Y-%m"), format(months[c(1, 540)], "%Y-%m"))) stop("TerraClimate ", v, " time axis differs")
  terra::resample(r, pr, method = "average")
})
say("grids: ", paste(dim(pr), collapse = " x "), " at ", cc$grid_res_deg, " deg; months ", format(months[1]), " to ", format(months[540]))

# ---- 2. plot locations -------------------------------------------------------------------
a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
s <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
key <- c("source", "hhid", "plot_id")
stopifnot(!anyDuplicated(a[key]), !anyDuplicated(s[key]))
d <- dplyr::left_join(a[, c(key, "wave", "adm2", "lat", "lon", "geo_level")],
                      s[, c(key, "season_end", "plant_date", "harvest_date", "duration")],
                      by = key, relationship = "one-to-one")
d$cell_own <- terra::cellFromXY(pr, cbind(d$lon, d$lat))
ea_pts <- !is.na(d$geo_level) & d$geo_level == "EA (modified coordinates)" & !is.na(d$cell_own)
# district -> cells of surveyed EA locations (all rounds)
dist_cells <- d[ea_pts, c("adm2", "cell_own")] |> dplyr::distinct() |> dplyr::filter(!is.na(adm2))
d$clim_loc <- dplyr::case_when(ea_pts ~ "EA",
                               !is.na(d$adm2) & d$adm2 %in% dist_cells$adm2 ~ "district EA mean",
                               !is.na(d$cell_own) ~ "district centroid",
                               .default = "none")
say("plot locations: ", paste(names(table(d$clim_loc)), table(d$clim_loc), collapse = "; "))
nol <- d |> dplyr::filter(clim_loc == "none") |> dplyr::count(source)
for (i in seq_len(nrow(nol))) log_err("location", nol$source[i], paste(nol$n[i], "plots with no EA, district or centroid location: no climate"))
d$season_imputed <- is.na(d$season_end)
d$season <- dplyr::coalesce(as.integer(d$season_end), as.integer(d$wave))

# the cells actually needed
cells <- sort(unique(c(d$cell_own[d$clim_loc %in% c("EA", "district centroid")], dist_cells$cell_own)))
say("grid cells needed: ", length(cells))
ex <- function(r) { m <- terra::extract(r, cells); m <- as.matrix(m); dimnames(m) <- NULL; t(m) }   # month x cell
P <- ex(pr); PET <- ex(tc$pet); TX <- ex(tc$tmax); TN <- ex(tc$tmin)
if (anyNA(P) || anyNA(PET) || anyNA(TX) || anyNA(TN)) {
  bad <- which(colSums(is.na(P) | is.na(PET) | is.na(TX) | is.na(TN)) > 0)
  log_err("grid", "cells", paste(length(bad), "cells with missing monthly values (lake edge?)"))
  say("WARNING: ", length(bad), " cells with missing values; indices for those may be NA")
}

# ---- 3. indices per cell x season ----------------------------------------------------------
yrs <- as.integer(format(months, "%Y")); mos <- as.integer(format(months, "%m"))
tsm <- function(x) stats::ts(x, start = c(1981, 1), frequency = 12)
bl <- cc$baseline
idx <- list()
for (w in names(cc$windows)) {
  endm <- cc$windows[[w]][1]; k <- cc$windows[[w]][2]
  rows <- which(mos == endm)
  sp  <- suppressWarnings(SPEI::spi(tsm(P), scale = k, ref.start = c(bl[1], 1), ref.end = c(bl[2], 12), na.rm = TRUE, verbose = FALSE))$fitted
  se  <- suppressWarnings(SPEI::spei(tsm(P - PET), scale = k, ref.start = c(bl[1], 1), ref.end = c(bl[2], 12), na.rm = TRUE, verbose = FALSE))$fitted
  tot <- stats::filter(P, rep(1, k), sides = 1)                        # rolling k-month sum (month x cell)
  tot <- matrix(tot, nrow = nrow(P))
  in_bl <- rows[yrs[rows] >= bl[1] & yrs[rows] <= bl[2]]
  # a window that starts before January 1981 (e.g. DJFMA of the 1981 season needs December 1980,
  # before CHIRPS starts) is incomplete (NA) and left out of the baseline mean
  nrm <- colMeans(tot[in_bl, , drop = FALSE], na.rm = TRUE)
  for (r in rows) idx[[length(idx) + 1]] <- tibble::tibble(
    cell = cells, season = yrs[r], window = w,
    spi = as.numeric(sp[r, ]), spei = as.numeric(se[r, ]), anom = (tot[r, ] - nrm) / 100, rain_mm = tot[r, ])
  say("window ", w, " done")
}
idx <- dplyr::bind_rows(idx)
idx_w <- idx |> tidyr::pivot_wider(id_cols = c(cell, season), names_from = window, values_from = c(spi, spei, anom, rain_mm))
icols <- setdiff(names(idx_w), c("cell", "season"))

# ---- 4. attach to plots ------------------------------------------------------------------------
own <- d |> dplyr::filter(clim_loc %in% c("EA", "district centroid")) |>
  dplyr::select(dplyr::all_of(key), season, cell = cell_own) |>
  dplyr::left_join(idx_w, by = c("cell", "season"), relationship = "many-to-one")
dmean <- dist_cells |> dplyr::inner_join(idx_w, by = c(cell_own = "cell"), relationship = "many-to-many") |>
  dplyr::summarise(dplyr::across(dplyr::all_of(icols), mean), .by = c(adm2, season))
dis <- d |> dplyr::filter(clim_loc == "district EA mean") |>
  dplyr::select(dplyr::all_of(key), adm2, season) |>
  dplyr::left_join(dmean, by = c("adm2", "season"), relationship = "many-to-one")
cl <- dplyr::bind_rows(own |> dplyr::select(-cell), dis |> dplyr::select(-adm2))
stopifnot(!anyDuplicated(cl[key]))

# ---- 5. GDD between planting and harvest ----------------------------------------------------------
rate <- TX                                                                                    # keeps the month x cell shape
rate[] <- pmax(0, (pmin(TX, cc$gdd_cap_c) + pmax(TN, cc$gdd_base_c)) / 2 - cc$gdd_base_c)   # degC per day
col_of <- match(d$cell_own, cells)
gdd_plot <- function(pd, hd, cols) {
  if (is.na(pd) || is.na(hd) || hd <= pd || length(cols) == 0 || anyNA(cols)) return(NA_real_)
  days <- seq(pd, hd - 1, by = "day")
  ym <- table(format(days, "%Y-%m"))
  rr <- match(names(ym), format(months, "%Y-%m"))
  if (anyNA(rr)) return(NA_real_)
  sum(as.numeric(ym) * rowMeans(rate[rr, cols, drop = FALSE]))
}
dc_list <- split(match(dist_cells$cell_own, cells), dist_cells$adm2)
d$gdd <- vapply(seq_len(nrow(d)), function(i) {
  cols <- switch(d$clim_loc[i], "EA" = col_of[i], "district centroid" = col_of[i],
                 "district EA mean" = dc_list[[d$adm2[i]]], integer(0))
  gdd_plot(d$plant_date[i], d$harvest_date[i], cols)
}, numeric(1))
say("GDD done: ", sum(!is.na(d$gdd)), " of ", nrow(d), " plots (missing = planting or harvest date unknown)")

out <- d |> dplyr::select(dplyr::all_of(key), wave, season, season_imputed, clim_loc, gdd) |>
  dplyr::left_join(cl |> dplyr::select(-season), by = key, relationship = "one-to-one")
saveRDS(out, p(cfg$paths$interim, "climate_covariates.rds"))

# ---- 6. round summary (aggregates only; main-sample L4 plots) ---------------------------------------
summ <- out |> dplyr::semi_join(a[a$L4, key], by = key) |>
  dplyr::summarise(plots = dplyr::n(),
                   pct_EA = 100 * mean(clim_loc == "EA"), pct_district_mean = 100 * mean(clim_loc == "district EA mean"),
                   pct_centroid = 100 * mean(clim_loc == "district centroid"), pct_none = 100 * mean(clim_loc == "none"),
                   pct_season_imputed = 100 * mean(season_imputed),
                   dplyr::across(c(dplyr::starts_with("spi_"), dplyr::starts_with("spei_"), dplyr::starts_with("anom_"), dplyr::starts_with("rain_mm_"), gdd),
                                 ~ mean(.x, na.rm = TRUE)),
                   pct_gdd_missing = 100 * mean(is.na(gdd)), .by = wave) |>
  dplyr::arrange(wave) |> dplyr::mutate(dplyr::across(-c(wave, plots), ~ round(.x, 2)))
readr::write_csv(summ, p(cfg$paths$tables, "S_climate_by_round.csv"))
print(as.data.frame(summ))
say("done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min; ", nrow(out), " plots")

# ------------------------------- END OF SCRIPT --------------------------------
