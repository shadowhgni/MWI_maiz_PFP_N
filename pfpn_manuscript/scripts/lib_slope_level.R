# ==============================================================================
# lib_slope_level.R - functions that build the input tables of the level-or-slope tests (functions only, nothing runs here)
# ------------------------------------------------------------------------------
# Used by   03x_slope_level_tests.R, 03y_trials_slope_level.R, 11_model_input_tables.R (source() after lib_nf_revision.R)
# Functions slope_level_data()   farmers' plots with 0 N and with N, the covariates and the classes of the six factors
#           trial_slope_sets()   the three CAROB data sets that cross a practice with N and keep a 0 N plot
#           complete_places()    the places x seasons that have every practice with and without N
# Needs     packages dplyr, terra, readr, here (checked by the scripts that source this file)
# ==============================================================================

slope_level_data <- function(cfg, key = c("source", "hhid", "plot_id")) {
  p <- function(...) here::here(...)
  sc <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))[, c(key, "soil_quality", "erosion", "weedings", "weeks_first_weeding", "seed_kg")]
  srate <- as.numeric(unlist(cfg$covariates$seed_rate_flag_kg_ha))          # rates outside -> NA (owner decision B 2026-12-19)
  d <- readRDS(p(cfg$paths$interim, "rc_model_choice.rds"))$data
  d <- d[, intersect(names(d), c(key, "wave", "adm2", "ea_id", "yield", "N", "area_ha", "R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "lat", "lon", "geo_level"))]
  n0 <- nrow(d)
  d <- dplyr::left_join(d, sc, by = key, relationship = "one-to-one"); stopifnot(nrow(d) == n0, all(d$yield > 0), !anyNA(d$N))
  has_xy <- !is.na(d$lon) & !is.na(d$lat) & d$geo_level %in% "EA (modified coordinates)"
  d$soc <- NA_real_
  d$soc[has_xy] <- terra::extract(terra::rast(p(cfg$revision$soil_soc)), cbind(d$lon, d$lat)[has_xy, , drop = FALSE])[, 1]
  d$soc <- dplyr::coalesce(d$soc, unname(tapply(d$soc, d$adm2, mean, na.rm = TRUE)[d$adm2]))      # district mean where the EA has no location
  terc <- function(x) factor(dplyr::ntile(x, 3), labels = c("low", "mid", "high"))
  d <- d |> dplyr::mutate(
    ea_w = paste(source, ea_id), hh_w = paste(source, hhid), fert = as.numeric(N > 0), lN = ifelse(N > 0, log(pmax(N, 1e-6) / 60), 0), log_yield = log(yield),
    seed_rate = seed_kg / area_ha, seed_rate = ifelse(seed_rate >= srate[1] & seed_rate <= srate[2], seed_rate, NA),
    soil = factor(as.character(soil_quality), c("good", "fair", "poor")),
    eros = factor(ifelse(erosion %in% c("none", "low"), "none/low", as.character(erosion)), c("none/low", "moderate", "high")),
    seedr = terc(seed_rate),
    weed = factor(ifelse(is.na(weedings), NA, ifelse(weedings <= 1, "0-1", ifelse(weedings == 2, "2", "3+"))), c("2", "0-1", "3+")),
    early = factor(ifelse(is.na(weeks_first_weeding), NA, ifelse(weeks_first_weeding <= 2, "<= 2 weeks", "> 2 weeks")), c("<= 2 weeks", "> 2 weeks")),
    socc = terc(soc)) |> as.data.frame()
  attr(d, "n_all") <- n0
  d
}

trial_slope_sets <- function() {
  p <- function(...) here::here(...)
  # suppressWarnings: a few text cells in numeric columns that this script does not use
  x <- suppressWarnings(readr::read_csv(p("pfpn_compiled", "raw", "carob_agronomy", "carob_agronomy_latest-cc.csv"), show_col_types = FALSE, guess_max = 1e5,
         col_select = c(dataset_id, trial_id, country, crop, location, latitude, longitude, planting_date, treatment, intercrops, land_prep_method, N_fertilizer, P_fertilizer, yield))) |>
    dplyr::filter(country == "Malawi", crop == "maize", yield > 0, !is.na(N_fertilizer)) |> dplyr::mutate(year = substr(as.character(planting_date), 1, 4), N = N_fertilizer)
  till <- x |> dplyr::filter(dataset_id == "doi_10.18167_DVN1_DLTQWR", trial_id %in% c("51", "81")) |>
    dplyr::mutate(practice = ifelse(land_prep_method == "ridge tillage", "ridge tillage", ifelse(treatment == "NT+M-IR", "no-till + mulch", "no-till, no mulch")), place = paste(trial_id, location, year)) |>
    dplyr::distinct(place, practice, N, yield)
  glir <- x |> dplyr::filter(dataset_id == "doi_10.34725_DVN_25746") |> dplyr::mutate(practice = ifelse(intercrops == "Gliricidia", "Gliricidia", "no Gliricidia"), place = year)
  omis <- x |> dplyr::filter(dataset_id == "doi_10.25502_20180814_0923_HJ", treatment %in% c("Control", "PK", "NK", "NPK")) |>
    dplyr::mutate(practice = ifelse(treatment %in% c("PK", "NPK"), "with P", "without P"), place = paste(dataset_id, trial_id, location, latitude, longitude, year))
  stopifnot(all(omis$N[omis$treatment %in% c("Control", "PK")] == 0), all(omis$N[omis$treatment %in% c("NK", "NPK")] > 0),
            all((omis$P_fertilizer > 0) == (omis$practice == "with P")))
  sets <- list("Tillage and mulch" = list(d = till, ref = "ridge tillage"), "Gliricidia intercrop" = list(d = glir, ref = "no Gliricidia"), "P supply" = list(d = omis, ref = "without P"))
  sets
}

# keep the places that have every practice with and without N, so that each comparison is made in the same field and season
complete_places <- function(z) {
  full <- table(z$place, paste(z$practice, z$N > 0)); keep <- rownames(full)[rowSums(full > 0) == 2 * nlevels(z$practice)]
  n_all <- length(unique(z$place)); z <- z[z$place %in% keep, ]; attr(z, "n_all") <- n_all
  z
}
# ------------------------------- END OF SCRIPT --------------------------------
