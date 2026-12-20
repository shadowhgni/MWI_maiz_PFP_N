# ==============================================================================
# 00_get_chirps_dekadal.R - download the CHIRPS v2.0 Africa dekadal rainfall files
#                           needed by 01f_weather_extra.R
# ------------------------------------------------------------------------------
# What it does
#   For every season 2006-2025 and every month of the dekadal windows in
#   config.yml (climate: dek_windows), downloads the three 10-day files
#   chirps-v2.0.YYYY.MM.D.tif.gz (Africa, 0.05 deg, ~4 MB each) from the Climate
#   Hazards Center, skips files already present, retries 3 times, and writes
#   PROVENANCE.yml (source, licence, date, md5 of every file).
#   Why a download: the copies in Spatial_data_repository/rainfall are OneDrive
#   online-only placeholders (owner chose the download, 2026-12-13).
# Reads   config.yml (climate: dek_windows, chirps_dekadal_dir)
# Writes  pfpn_compiled/raw/covariates/chirps_dekadal/*.tif.gz + PROVENANCE.yml
#         logs/errors.csv (files that failed), logs/run_log.txt
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/00_get_chirps_dekadal.R")   (~600 MB, 5-20 min)
# Needs   install.packages(c("yaml", "here", "tidyr", "tools"))  (tools is base)
#         base packages: utils, tools; internet access to data.chc.ucsb.edu
# ==============================================================================

rm(list = ls())

pkgs <- c("yaml", "here", "tidyr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
out_dir <- p(cfg$climate$chirps_dekadal_dir)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
# CHC moved CHIRPS v2.0 from /products/CHIRPS-2.0/ to /products/CHIRPS/v2.0/ in 2026 (old path: HTTP 404)
base_url <- "https://data.chc.ucsb.edu/products/CHIRPS/v2.0/africa_dekad/tifs/"
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [00_chirps_dekadal] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = "download", unit = unit, file = "00_get_chirps_dekadal.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}

ssm <- cfg$covariates$season_start_month
need <- tidyr::expand_grid(season = 2006:2025, month = sort(unique(unlist(cfg$climate$dek_windows))), dek = 1:3)
need$year <- ifelse(need$month >= ssm, need$season - 1L, need$season)
need$file <- sprintf("chirps-v2.0.%d.%02d.%d.tif.gz", need$year, need$month, need$dek)
need <- need[!duplicated(need$file), ]
options(timeout = 600)
t0 <- Sys.time(); failed <- character(0)
for (i in seq_len(nrow(need))) {
  dest <- file.path(out_dir, need$file[i])
  if (file.exists(dest) && file.size(dest) > 1e6) next
  ok <- FALSE
  for (k in 1:3) {
    res <- tryCatch(utils::download.file(paste0(base_url, need$file[i]), dest, mode = "wb", quiet = TRUE), error = function(e) 1L)
    if (identical(res, 0L) && file.size(dest) > 1e6) { ok <- TRUE; break }
    Sys.sleep(5 * k)
  }
  if (!ok) { failed <- c(failed, need$file[i]); log_err(need$file[i], "download failed after 3 tries"); if (file.exists(dest)) file.remove(dest) }
  streak <- if (ok) 0L else (if (exists("streak")) streak else 0L) + 1L
  if (streak >= 3) stop("3 downloads in a row failed (first: ", failed[length(failed) - 2], "): check base_url ", base_url)
  if (i %% 20 == 0 || i == nrow(need)) {
    el <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
    say("file ", i, " of ", nrow(need), "; elapsed ", round(el, 1), " min; est. left ", round(el / i * (nrow(need) - i), 1), " min")
  }
}
got <- list.files(out_dir, pattern = "\\.tif\\.gz$", full.names = TRUE)
yaml::write_yaml(list(source = "Climate Hazards Center, CHIRPS v2.0 Africa dekadal (Funk et al. 2015, Sci. Data 2:150066)",
                      url = base_url, licence = "CC BY 4.0 (CHC data policy)", downloaded = format(Sys.time()),
                      reason = "dekadal rainfall variability for 01f_weather_extra.R (owner comments 2026-12-13)",
                      files = stats::setNames(as.list(unname(tools::md5sum(got))), basename(got))),
                 file.path(out_dir, "PROVENANCE.yml"))
if (length(failed) > 0) stop(length(failed), " files failed (logs/errors.csv); re-run to retry")
say("done: ", length(got), " files in ", out_dir)

# ------------------------------- END OF SCRIPT --------------------------------
