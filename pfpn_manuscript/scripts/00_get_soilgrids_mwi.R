# ==============================================================================
# 00_get_soilgrids_mwi.R - SoilGrids 2.0 topsoil layers for Malawi only
# ------------------------------------------------------------------------------
# What it does
#   Reads the global SoilGrids 2.0 virtual rasters (0-5 cm mean: soil organic
#   carbon, clay, pH in water) straight from the ISRIC server through GDAL's
#   /vsicurl/ (only the Malawi tiles are transferred), reprojects them to
#   WGS84 at ~1 km (0.008333 deg), converts to usual units and writes one GeoTIFF
#   each, plus PROVENANCE.yml.
#   Units after conversion: soc g/kg (stored dg/kg / 10), clay % (g/kg / 10),
#   ph pH units (pH*10 / 10).
#   Why: the global 30 s copies in pfpn_compiled/raw/covariates/geodata are
#   OneDrive online-only (2026-12-13) and the agronomic-efficiency check (03e, R6)
#   needs soil at the survey locations.
# Reads   https://files.isric.org/soilgrids/latest/data/<var>/<var>_0-5cm_mean.vrt
# Writes  pfpn_compiled/raw/covariates/soilgrids_mwi/{soc,clay,phh2o}_0-5cm_mwi.tif,
#         PROVENANCE.yml; logs/run_log.txt
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/00_get_soilgrids_mwi.R")   (~2-10 min, ~10 MB)
# Needs   install.packages(c("terra", "yaml", "here"))
#         base packages: tools; internet access to files.isric.org
# ==============================================================================

rm(list = ls())

pkgs <- c("terra", "yaml", "here")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

p <- function(...) here::here(...)
out_dir <- p("pfpn_compiled", "raw", "covariates", "soilgrids_mwi")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [00_soilgrids] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
terra::setGDALconfig("GDAL_HTTP_TIMEOUT", "120")
tmpl <- terra::rast(terra::ext(32.5, 36.0, -17.2, -9.3), resolution = 1 / 120, crs = "EPSG:4326")
vars <- c(soc = 10, clay = 10, phh2o = 10)          # divisor to usual units
for (v in names(vars)) {
  src <- terra::rast(sprintf("/vsicurl/https://files.isric.org/soilgrids/latest/data/%s/%s_0-5cm_mean.vrt", v, v))
  box <- terra::project(terra::as.polygons(terra::ext(tmpl), crs = "EPSG:4326"), terra::crs(src))
  r <- terra::crop(src, terra::ext(box) + 2000)
  r <- terra::project(r, tmpl, method = "average") / vars[[v]]
  names(r) <- v
  terra::writeRaster(r, file.path(out_dir, sprintf("%s_0-5cm_mwi.tif", v)), overwrite = TRUE)
  say(v, ": mean ", round(terra::global(r, "mean", na.rm = TRUE)[1, 1], 2))
}
got <- list.files(out_dir, pattern = "\\.tif$", full.names = TRUE)
yaml::write_yaml(list(source = "ISRIC SoilGrids 2.0 (Poggio et al. 2021, SOIL 7:217-240), 0-5 cm mean",
                      url = "https://files.isric.org/soilgrids/latest/data/", licence = "CC BY 4.0",
                      downloaded = format(Sys.time()), processing = "cropped to Malawi, projected to EPSG:4326 at 1/120 deg (average); soc g/kg, clay %, phh2o pH",
                      files = stats::setNames(as.list(unname(tools::md5sum(got))), basename(got))),
                 file.path(out_dir, "PROVENANCE.yml"))
say("done")

# ------------------------------- END OF SCRIPT --------------------------------
