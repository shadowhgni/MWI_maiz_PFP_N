# ==============================================================================
# 01g_rain_2050.R - January-March rainfall now and in 2050 (CHC-CMIP6, SSP2-4.5)
#                   for every maize plot and grid cell (owner decision D2, 2026-12-14)
# ------------------------------------------------------------------------------
# What it does
#   1. Reads, for each day of January-March, the CHC-CMIP6 2050 SSP2-4.5 daily
#      precipitation change factor (Williams et al. 2024, Scientific Data; an
#      ensemble of CMIP6 models applied to CHIRPS), only the Malawi window of the
#      global file (GDAL /vsicurl/, no full download), and caches it as one tif.
#   2. Checks on one real day (config rain2050: check_date) whether the factor
#      multiplies or adds: the CHC "2050" CHIRPS file of that day is compared with
#      the observed CHIRPS of that day times / plus the factor. Stops if neither fits.
#   3. On the same 0.1 deg grid, cells and plot locations as 01f, takes the
#      CHIRPS dekadal rainfall of Jan-Mar of each survey season, applies the mean
#      factor of each dekad's days, and computes for now and for 2050:
#        rain_JFM   total Jan-Mar rainfall (mm, sum of the 9 dekads)
#        dekcv_JFM  coefficient of variation of the 9 dekadal totals (unevenness)
#   Values per cell are for all 5 seasons (scenarios in 03f use a plot's cell in
#   every season); values per plot are for the plot's own season (model in 03f).
# Reads   config.yml (rain2050:, climate:), interim/analysis_plots.rds, survey_covariates.rds,
#         CHIRPS dekadal files (01f), CHC-CMIP6 files over https (first run only)
# Writes  pfpn_compiled/raw/covariates/chc_cmip6/2050_SSP245_delta_precip_MWI_JFM.tif + PROVENANCE.yml
#         pfpn_manuscript/interim/rain_jfm_now_plots.rds (current rain_JFM, dekcv_JFM per plot; written before any download)
#         pfpn_manuscript/interim/rain2050_plots.rds  (plot keys, own season; internal)
#         pfpn_manuscript/interim/rain2050_cells.rds  (cell, x, y, season, now and 2050; internal)
#         pfpn_manuscript/interim/rain2050_factor_JFM.tif (mean Jan-Mar factor, 0.1 deg, for maps)
#         pfpn_manuscript/tables/S_rain2050_by_round.csv; logs/run_log.txt, logs/errors.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/01g_rain_2050.R")
#         first run reads 93 remote files: 91 daily change factors (Jan 31 + Feb 29 + Mar 31 days) plus 2 for the
#         multiply-or-add check (one observed CHIRPS day, one CHC 2050 day), and 1 folder listing page; one request at a
#         time with a 1-second pause (about 3-4 min of pauses plus transfer time; internet needed). Later runs use the cache
#         (< 1 min, no request). Polite-reading settings (CHC rules): GDAL_DISABLE_READDIR_ON_OPEN, CPL_VSIL_CURL_ALLOWED_EXTENSIONS,
#         no parallel reads, no retry of a 404 (logged in logs/errors.csv)
# Needs   install.packages(c("terra", "dplyr", "tidyr", "yaml", "here", "readr", "tibble"))
#         base packages: stats, utils; internet on the first run
# ==============================================================================

rm(list = ls())

pkgs <- c("terra", "dplyr", "tidyr", "yaml", "here", "readr", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
cc  <- cfg$climate; rc <- cfg$rain2050
p   <- function(...) here::here(...)
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [01g_rain_2050] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "01g_rain_2050.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
t0 <- Sys.time(); key <- c("source", "hhid", "plot_id")
bb <- terra::ext(rc$bbox[1], rc$bbox[2], rc$bbox[3], rc$bbox[4])
terra::setGDALconfig("GDAL_HTTP_MAX_RETRY", "5"); terra::setGDALconfig("GDAL_HTTP_RETRY_DELAY", "3")
terra::setGDALconfig("GDAL_HTTP_TIMEOUT", "90"); terra::setGDALconfig("GDAL_HTTP_CONNECTTIMEOUT", "30")   # a dead connection fails instead of hanging
# Polite reading of the Climate Hazards Center server (their rules for remote reads), set BEFORE the first remote file is opened:
# without these two settings GDAL lists the whole remote folder on every open, which doubles the requests.
terra::setGDALconfig("GDAL_DISABLE_READDIR_ON_OPEN", "EMPTY_DIR"); terra::setGDALconfig("CPL_VSIL_CURL_ALLOWED_EXTENSIONS", ".tif,.cog")
Sys.setenv(GDAL_DISABLE_READDIR_ON_OPEN = "EMPTY_DIR", CPL_VSIL_CURL_ALLOWED_EXTENSIONS = ".tif,.cog")
# one request at a time (never parallel), about one per second: pause_s is waited after each remote file in the loops below
pause_s <- 1
read_win <- function(url, tries = 4) {          # Malawi window of a remote global tif (the server sometimes drops a request)
  src <- if (grepl("^/vsi", url)) url else paste0("/vsicurl/", url)
  for (k in seq_len(tries)) {
    r <- tryCatch(terra::rast(src), error = function(e) e)
    if (!inherits(r, "error")) break
    msg <- conditionMessage(r)
    # a missing file (HTTP 404) is not retried: it will not appear by waiting; stop loudly and log it
    if (grepl("404|not found|does not exist|No such file", msg, ignore.case = TRUE)) {
      log_err("remote_404", basename(url), msg)
      stop("remote file not found (HTTP 404), not retried: ", url, call. = FALSE)
    }
    if (k == tries) stop(msg)
    Sys.sleep(20 * k)
  }
  r <- terra::crop(r, bb, snap = "out")
  r[r < -1000] <- NA
  r
}


# ---- 1. grid, cells and plot locations (same rules as 01f) ------------------------------------
chirps <- terra::rast(p(cc$chirps))
pr <- terra::aggregate(chirps[[1]], fact = round(cc$grid_res_deg / terra::res(chirps)[1]), fun = "mean", na.rm = TRUE)
a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")); s <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
stopifnot(!anyDuplicated(a[key]), !anyDuplicated(s[key]))
d <- dplyr::left_join(a[, c(key, "wave", "adm2", "lat", "lon", "geo_level")], s[, c(key, "season_end")], by = key, relationship = "one-to-one")
d$cell_own <- terra::cellFromXY(pr, cbind(d$lon, d$lat))
ea_pts <- !is.na(d$geo_level) & d$geo_level == "EA (modified coordinates)" & !is.na(d$cell_own)
dist_cells <- d[ea_pts, c("adm2", "cell_own")] |> dplyr::distinct() |> dplyr::filter(!is.na(adm2))
d$clim_loc <- dplyr::case_when(ea_pts ~ "EA", !is.na(d$adm2) & d$adm2 %in% dist_cells$adm2 ~ "district EA mean",
                               !is.na(d$cell_own) ~ "district centroid", .default = "none")
d$season <- dplyr::coalesce(as.integer(d$season_end), as.integer(d$wave))
cells <- sort(unique(c(d$cell_own[d$clim_loc %in% c("EA", "district centroid")], dist_cells$cell_own)))
seasons <- sort(unique(d$season)); xy <- terra::xyFromCell(pr, cells)

# ---- 2. dekadal rainfall now (local CHIRPS files) -----------------------------------------------
need <- tidyr::expand_grid(season = seasons, month = rc$months, dek = 1:3) |>
  dplyr::mutate(file = file.path(p(cc$chirps_dekadal_dir), sprintf("chirps-v2.0.%d.%02d.%d.tif.gz", season, month, dek)))
miss_f <- need$file[!file.exists(need$file)]
if (length(miss_f) > 0) { for (f in miss_f) log_err("dekadal_file", basename(f), "missing"); stop(length(miss_f), " dekadal files missing (run 00_get_chirps_dekadal.R)") }
dek_val <- matrix(NA_real_, nrow(need), length(cells))
for (i in seq_len(nrow(need))) {
  r <- terra::crop(terra::rast(paste0("/vsigzip/", need$file[i])), terra::ext(pr), snap = "out")
  r[r < 0] <- NA
  dek_val[i, ] <- terra::extract(terra::resample(r, pr, method = "average"), xy)[, 1]
}
attach_plots <- function(cell_tab, vcols) {     # own season; district EA mean where no EA cell
  own <- d |> dplyr::filter(clim_loc %in% c("EA", "district centroid")) |> dplyr::select(dplyr::all_of(key), season, cell = cell_own) |>
    dplyr::left_join(cell_tab[, c("cell", "season", vcols)], by = c("cell", "season"), relationship = "many-to-one")
  dmean <- dist_cells |> dplyr::inner_join(cell_tab, by = c(cell_own = "cell"), relationship = "many-to-many") |>
    dplyr::summarise(dplyr::across(dplyr::all_of(vcols), mean), .by = c(adm2, season))
  dis <- d |> dplyr::filter(clim_loc == "district EA mean") |> dplyr::select(dplyr::all_of(key), adm2, season) |>
    dplyr::left_join(dmean, by = c("adm2", "season"), relationship = "many-to-one") |> dplyr::mutate(cell = NA_integer_) |> dplyr::select(-adm2)
  out <- dplyr::bind_rows(own, dis)
  stopifnot(!anyDuplicated(out[key]))
  d |> dplyr::select(dplyr::all_of(key), wave, clim_loc) |> dplyr::left_join(out, by = key, relationship = "one-to-one")
}
# current rainfall per plot, written BEFORE the 2050 download so the response-curve model (03f) can be fitted
# even when the CHC server does not answer; the 2050 part below then stops loudly
now_tab <- dplyr::bind_rows(lapply(seasons, function(sn) {
  now <- dek_val[need$season == sn, , drop = FALSE]
  tibble::tibble(cell = cells, season = sn, rain_JFM = colSums(now), dekcv_JFM = apply(now, 2, stats::sd) / colMeans(now))
}))
saveRDS(attach_plots(now_tab, c("rain_JFM", "dekcv_JFM")), p(cfg$paths$interim, "rain_jfm_now_plots.rds"))
say("current Jan-Mar rainfall per plot written: interim/rain_jfm_now_plots.rds")

# ---- placeholder (owner 2026-12-14): while the CHC server is unreachable, 2050 = today's rainfall -------------
if (isTRUE(rc$use_placeholder)) {
  msg <- "PLACEHOLDER: 2050 rainfall = current rainfall (config rain2050: use_placeholder: true); set false and re-run 01g, 03f, 04e when CHC-CMIP6 can be read"
  log_err("rain2050", "placeholder", msg); say(msg)
  cell_tab <- dplyr::mutate(now_tab, x = xy[match(cell, cells), 1], y = xy[match(cell, cells), 2],
                            rain_JFM_2050 = rain_JFM, dekcv_JFM_2050 = dekcv_JFM, el_nino = season %in% rc$el_nino,
                            source_2050 = "placeholder: current rainfall")
  saveRDS(cell_tab, p(cfg$paths$interim, "rain2050_cells.rds"))
  vcols <- c("rain_JFM", "dekcv_JFM", "rain_JFM_2050", "dekcv_JFM_2050")
  out <- attach_plots(cell_tab, vcols); saveRDS(out, p(cfg$paths$interim, "rain2050_plots.rds"))
  summ <- out |> dplyr::semi_join(a[a$L4, key], by = key) |>
    dplyr::summarise(plots = dplyr::n(), dplyr::across(dplyr::all_of(vcols), ~ round(mean(.x, na.rm = TRUE), 3)), .by = wave) |>
    dplyr::mutate(pct_change_rain = 0, factor_op = "none (placeholder: current rainfall)") |> dplyr::arrange(wave)
  readr::write_csv(summ, p(cfg$paths$tables, "S_rain2050_by_round.csv"))
  print(as.data.frame(summ)); say("done (placeholder) in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")
} else {
# ---- 3. change factors for each day of Jan-Mar (cached) ----------------------------------------
days <- tidyr::expand_grid(month = rc$months, day = 1:31) |>
  dplyr::filter(day <= c(31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)[month])
cache <- p(rc$cache)
if (!file.exists(cache)) {
  dir.create(dirname(cache), recursive = TRUE, showWarnings = FALSE)
  # one file per day, so that a re-run resumes where the (unreliable) server stopped answering
  day_dir <- file.path(dirname(cache), "days"); dir.create(day_dir, showWarnings = FALSE)
  lay <- vector("list", nrow(days)); n_remote <- 0L; t_loop <- Sys.time()
  for (i in seq_len(nrow(days))) {
    u <- sprintf(rc$delta_url, days$month[i], days$day[i])
    fd <- file.path(day_dir, sprintf("d%02d.%02d.tif", days$month[i], days$day[i]))
    if (!file.exists(fd)) {
      r <- tryCatch(read_win(u, tries = 6), error = function(e) { log_err("delta_read", basename(u), conditionMessage(e)); NULL })
      if (is.null(r)) stop("could not read ", u, " (logged); ", i - 1, " of ", nrow(days), " days on disk: re-run to resume when the server answers")
      terra::writeRaster(r, fd)
      n_remote <- n_remote + 1L
      Sys.sleep(pause_s)                          # about one request per second, after each remote read (not inside retries)
    }
    lay[[i]] <- terra::rast(fd)
    if (i %% 5 == 0 || i == nrow(days)) {         # progress: file i of N, elapsed, estimated time left (from the files read remotely so far)
      el <- as.numeric(difftime(Sys.time(), t_loop, units = "mins"))
      eta <- if (n_remote > 0) el / n_remote * (sum(!file.exists(file.path(day_dir, sprintf("d%02d.%02d.tif", days$month, days$day))))) else 0
      say("change factors: file ", i, " of ", nrow(days), "; elapsed ", round(el, 1), " min; estimated time left ", round(eta, 1), " min")
    }
  }
  dl <- terra::rast(lay); names(dl) <- sprintf("d%02d.%02d", days$month, days$day)
  terra::writeRaster(dl, cache, overwrite = FALSE)
  writeLines(c(paste0("source: ", dirname(rc$delta_url)), "product: CHC-CMIP6 daily precipitation change factors, 2050, SSP2-4.5 (Williams et al. 2024, Scientific Data)",
               paste0("window: lon ", rc$bbox[1], "..", rc$bbox[2], ", lat ", rc$bbox[3], "..", rc$bbox[4]),
               paste0("layers: ", nrow(days), " days of months ", paste(rc$months, collapse = ","), " (dMM.DD)"),
               paste0("read: ", format(Sys.time()), " by 01g_rain_2050.R")), file.path(dirname(cache), "PROVENANCE.yml"))
  say("cache written: ", rc$cache)
}
dl <- terra::rast(cache)
if (terra::nlyr(dl) != nrow(days)) stop("cache has ", terra::nlyr(dl), " layers, expected ", nrow(days), ": move it to archive/ and re-run")

# ---- 4. does the factor multiply or add? -------------------------------------------------------
cd <- as.Date(rc$check_date); cy <- as.integer(format(cd, "%Y")); cm <- as.integer(format(cd, "%m")); cdd <- as.integer(format(cd, "%d"))
lst <- readLines(sprintf(rc$obs_dir_url, cy), warn = FALSE); Sys.sleep(pause_s)   # 1 request: the year's file list (to find the file name)
obs_f <- regmatches(lst, regexpr(sprintf("[A-Za-z0-9_.-]*%d[._]%02d[._]%02d[A-Za-z0-9_.]*\\.tif(\\.gz)?", cy, cm, cdd), lst))
if (length(obs_f) == 0) stop("no observed CHIRPS file for ", rc$check_date, " in ", sprintf(rc$obs_dir_url, cy))
obs_u <- paste0(sprintf(rc$obs_dir_url, cy), obs_f[1])
obs <- read_win(if (grepl("\\.gz$", obs_u)) paste0("/vsigzip//vsicurl/", obs_u) else obs_u); Sys.sleep(pause_s)
fut <- read_win(sprintf(rc$future_url, cy, cy, cm, cdd))
fac <- dl[[sprintf("d%02d.%02d", cm, cdd)]]
fac <- terra::resample(fac, obs, method = "near"); fut <- terra::resample(fut, obs, method = "near")
v <- stats::na.omit(data.frame(o = terra::values(obs)[, 1], f = terra::values(fut)[, 1], k = terra::values(fac)[, 1]))
v <- v[v$o > 1, ]                                   # rainy pixels only
err_mult <- stats::median(abs(v$f - v$o * v$k)); err_add <- stats::median(abs(v$f - (v$o + v$k)))
say("check ", rc$check_date, " on ", nrow(v), " rainy pixels: median |future - obs x factor| = ", round(err_mult, 3),
    " mm; |future - (obs + factor)| = ", round(err_add, 3), " mm; factor range ", paste(round(range(v$k), 2), collapse = "-"))
if (min(err_mult, err_add) > 0.5) stop("neither multiplication nor addition reproduces the CHC 2050 file (errors ",
                                       round(err_mult, 2), ", ", round(err_add, 2), " mm): check the product before use")
op <- if (err_mult <= err_add) "multiply" else "add"
say("change factor is applied by: ", op)


# mean factor per dekad and cell (0.1 deg)
dl01 <- terra::resample(dl, pr, method = "average")
dek_of <- ifelse(days$day <= 10, 1L, ifelse(days$day <= 20, 2L, 3L))
fac_dek <- tidyr::expand_grid(month = rc$months, dek = 1:3)
fac_val <- t(vapply(seq_len(nrow(fac_dek)), function(i) {
  li <- which(days$month == fac_dek$month[i] & dek_of == fac_dek$dek[i])
  rowMeans(terra::extract(dl01[[li]], xy), na.rm = TRUE)
}, numeric(length(cells))))                                   # dekad x cell
if (anyNA(fac_val)) { nb <- sum(colSums(is.na(fac_val)) > 0); log_err("factor_values", "cells", paste(nb, "cells without a 2050 factor")); say("WARNING: ", nb, " cells without a factor") }
fmap <- terra::app(dl01, mean, na.rm = TRUE)
terra::writeRaster(fmap, p(cfg$paths$interim, "rain2050_factor_JFM.tif"), overwrite = TRUE)

# ---- 5. dekadal rainfall in 2050 ---------------------------------------------------------------
apply_f <- function(x, k) if (op == "multiply") x * k else pmax(x + k * 10, 0)   # additive factor is mm/day -> x 10 days
cell_tab <- dplyr::bind_rows(lapply(seasons, function(sn) {
  now <- dek_val[need$season == sn, , drop = FALSE]
  fut <- apply_f(now, fac_val)
  tibble::tibble(cell = cells, x = xy[, 1], y = xy[, 2], season = sn,
                 rain_JFM = colSums(now), dekcv_JFM = apply(now, 2, stats::sd) / colMeans(now),
                 rain_JFM_2050 = colSums(fut), dekcv_JFM_2050 = apply(fut, 2, stats::sd) / colMeans(fut))
}))
cell_tab$el_nino <- cell_tab$season %in% rc$el_nino
saveRDS(cell_tab, p(cfg$paths$interim, "rain2050_cells.rds"))

# ---- 6. attach to plots ------------------------------------------------------------------------
vcols <- c("rain_JFM", "dekcv_JFM", "rain_JFM_2050", "dekcv_JFM_2050")
out <- attach_plots(cell_tab, vcols)
nmiss <- sum(is.na(out$rain_JFM))
if (nmiss > 0) { log_err("plots", "no rainfall", paste(nmiss, "plots without a location")); say("plots without rainfall (no location): ", nmiss) }
saveRDS(out, p(cfg$paths$interim, "rain2050_plots.rds"))


summ <- out |> dplyr::semi_join(a[a$L4, key], by = key) |>
  dplyr::summarise(plots = dplyr::n(), dplyr::across(dplyr::all_of(vcols), ~ round(mean(.x, na.rm = TRUE), 3)), .by = wave) |>
  dplyr::mutate(pct_change_rain = round(100 * (rain_JFM_2050 / rain_JFM - 1), 1), factor_op = op) |> dplyr::arrange(wave)
readr::write_csv(summ, p(cfg$paths$tables, "S_rain2050_by_round.csv"))
print(as.data.frame(summ))
say("done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")

}   # end of the CHC-CMIP6 branch

# ------------------------------- END OF SCRIPT --------------------------------
