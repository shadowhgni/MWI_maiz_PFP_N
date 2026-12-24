# ==============================================================================
# 03w_zeroN_by_source.R - maize yield on plots with 0 N: crop cuts, on-farm and on-station trials
#                         against IHS plots with 0 N within 20 km (owner 2026-12-23)
# ------------------------------------------------------------------------------
# What it does
#   Same matching as Fig. 1b (03m), for plots WITHOUT mineral N. "0 N" = N rate of mineral fertiliser equal to 0; other inputs
#   (manure, P, Gliricidia intercrop) are allowed in every source, IHS included, and removed in the "strict" rows.
#   1. IHS: the 0 N plots of the response sample (03f: sole maize, cross-sections). Only rounds up to 2019 can be matched
#      (enumeration-area coordinates needed).
#   2. Crop cuts (EiA 2022/23, AIDI 2023/24), on-farm and on-station trials (CAROB): plots with N = 0 and yield > 0.
#   3. For each source: median yield, median of the IHS 0 N plots within match_radius_km of its sites (same region; survey weights),
#      their difference and ratio. 95% CI: cluster bootstrap (site, trial or EA); both sides resampled independently.
# Reads   interim/rc_model_choice.rds (03f), interim/aidi_crop_cuts.rds (01h), pfpn_compiled/pfpn_unified.rds,
#         pfpn_compiled/raw/carob_agronomy/carob_agronomy_latest-cc.csv, GADM level 1; params/config.yml
# Writes  tables/RV17_zeroN_by_source.csv (medians and counts only: no plot, household or coordinate), RV17b_zeroN_by_source_text.csv
#         (the same, estimates and CIs as text for the report)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03w_zeroN_by_source.R")   (about 1 minute; after 01h and 03f)
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here", "sf", "terra"))
#         base packages: stats, tools
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "tibble", "yaml", "here", "sf", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), near_sites(), trial_tid(), wmedian(), boot_median_ci()
cfg <- load_cfg(); p <- function(...) here::here(...)
km <- cfg$match_radius_km; B <- cfg$revision$bootstrap_B; seed <- cfg$seed
CC <- unlist(cfg$sources$crop_cut_labels)

# ---- 1. IHS plots with 0 N ------------------------------------------------------------------------------------------------
ihs <- readRDS(p(cfg$paths$interim, "rc_model_choice.rds"))$data |> dplyr::filter(N == 0) |>
  dplyr::mutate(region = tools::toTitleCase(tolower(region)), cluster = paste(source, ea_id),
                near_ok = wave <= 2019 & geo_level %in% "EA (modified coordinates)" & is.finite(lon) & is.finite(lat))
stopifnot(nrow(ihs) > 0, !anyNA(ihs$w_cs), !anyNA(ihs$region), all(ihs$yield > 0))

# ---- 2. region of a point (as 03m: the region polygon, nearest within 5 km) --------------------------------------------------
key <- function(x) gsub("[^a-z]", "", tolower(x))
g <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
rt <- ihs |> dplyr::distinct(adm2, region) |> dplyr::mutate(k = key(adm2)) |> dplyr::distinct(k, .keep_all = TRUE)
g$region <- rt$region[match(key(g$NAME_1), rt$k)]
if (anyNA(g$region)) stop("GADM districts without a region: ", paste(g$NAME_1[is.na(g$region)], collapse = ", "), call. = FALSE)
g <- g |> dplyr::group_by(region) |> dplyr::summarise(.groups = "drop") |> sf::st_transform(32736)
region_of <- function(lon, lat) {
  out <- rep(NA_character_, length(lon)); has <- is.finite(lon) & is.finite(lat); if (!any(has)) return(out)
  pt <- sf::st_transform(sf::st_as_sf(data.frame(lon = lon[has], lat = lat[has]), coords = c("lon", "lat"), crs = 4326), 32736)
  nf <- sf::st_nearest_feature(pt, g); far <- as.numeric(sf::st_distance(pt, g[nf, ], by_element = TRUE)) > 5000
  out[has] <- ifelse(far, NA_character_, g$region[nf]); out
}

# ---- 3. plots with 0 N of the other sources -----------------------------------------------------------------------------------
eia <- readRDS(p(cfg$paths$unified)) |> dplyr::filter(source == "EiA_2022_survey", crop == cfg$focus_crop, tolower(country) == "malawi") |>
  dplyr::transmute(survey = "eia", N = N_fertilizer, yield, lon = longitude, lat = latitude, year = 2023L)
aidi <- readRDS(p(cfg$paths$interim, "aidi_crop_cuts.rds")) |>
  dplyr::transmute(survey = "aidi", N = N_fertilizer, yield, lon = longitude, lat = latitude, year = 2024L, estimated = yield_estimated)
cc <- dplyr::bind_rows(eia, aidi) |> dplyr::filter(N == 0)
n_y0 <- sum(!(cc$yield > 0)); if (n_y0 > 0) message(n_y0, " crop-cut fields with 0 N and yield 0 left out (03m keeps yield > 0)")
cc <- cc |> dplyr::filter(yield > 0) |> dplyr::mutate(cluster = ifelse(is.finite(lon), paste(round(lon, 3), round(lat, 3)), paste("nosite", dplyr::row_number())))
# suppressWarnings: a few text cells in numeric columns that this script does not use
cr <- suppressWarnings(readr::read_csv(p("pfpn_compiled", "raw", "carob_agronomy", "carob_agronomy_latest-cc.csv"), show_col_types = FALSE, guess_max = 1e5,
        col_select = c(dataset_id, trial_id, country, crop, on_farm, planting_date, N_fertilizer, P_fertilizer, OM_used, intercrops, yield, location, latitude, longitude))) |>
  dplyr::filter(country == "Malawi", crop == "maize", yield > 0, N_fertilizer == 0, on_farm %in% c(TRUE, FALSE), !dataset_id %in% unlist(cfg$carob$zero_n_exclude))
pd <- as.character(cr$planting_date); yr <- suppressWarnings(as.integer(substr(pd, 1, 4))); mo <- suppressWarnings(as.integer(substr(pd, 6, 7)))
season <- ifelse(!is.na(mo) & mo >= cfg$covariates$season_start_month, yr + 1L, yr)
tr <- cr |> dplyr::transmute(on_farm, yield, lon = longitude, lat = latitude, year = season,
                             cluster = trial_tid(dataset_id, trial_id, location, latitude, longitude, season, setting = on_farm),
                             other_input = (P_fertilizer > 0) %in% TRUE | OM_used %in% TRUE | intercrops %in% "Gliricidia")
sets <- list(list(CC[["eia"]], "all 0 N", cc |> dplyr::filter(survey == "eia")), list(CC[["aidi"]], "all 0 N", cc |> dplyr::filter(survey == "aidi")),
             list(CC[["aidi"]], "measured yields only", cc |> dplyr::filter(survey == "aidi", estimated %in% FALSE)), list(CC[["both"]], "all 0 N", cc),
             list("On-farm trials", "all 0 N", tr |> dplyr::filter(on_farm)), list("On-farm trials", "strict", tr |> dplyr::filter(on_farm, !other_input)),
             list("On-station trials", "all 0 N", tr |> dplyr::filter(!on_farm)), list("On-station trials", "strict", tr |> dplyr::filter(!on_farm, !other_input)))

# ---- 4. source against the IHS plots within km of its sites -----------------------------------------------------------------------
draws <- function(x, cl, w) { i <- split(seq_along(x), cl); stopifnot(length(i) > 1)
  vapply(seq_len(B), function(b) { k <- unlist(i[sample.int(length(i), replace = TRUE)], use.names = FALSE); if (is.null(w)) stats::median(x[k]) else wmedian(x[k], w[k]) }, numeric(1)) }
q <- function(z) unname(stats::quantile(z, c(.025, .975)))
one <- function(label, subset, x) {
  stopifnot(nrow(x) > 0)
  x$region <- region_of(x$lon, x$lat); near <- rep(FALSE, nrow(ihs))
  for (r_ in unique(stats::na.omit(x$region))) {
    i <- which(ihs$near_ok & ihs$region == r_); st <- dplyr::distinct(x[x$region %in% r_, c("lon", "lat")])
    if (length(i) > 0) near[i] <- near_sites(sf::st_as_sf(as.data.frame(ihs[i, c("lon", "lat")]), coords = c("lon", "lat"), crs = 4326),
                                             sf::st_as_sf(as.data.frame(st), coords = c("lon", "lat"), crs = 4326), km)
  }
  h <- ihs[near, ]
  a <- boot_median_ci(x$yield, x$cluster, B = B, seed = seed); b <- boot_median_ci(h$yield, h$cluster, B = B, seed = seed, w = h$w_cs)
  set.seed(seed); da <- draws(x$yield, x$cluster, NULL); db <- draws(h$yield, h$cluster, h$w_cs)
  tibble::tibble(source = label, subset, variable = "yield", harvest_years = paste(range(x$year, na.rm = TRUE), collapse = "-"), source_plots = nrow(x), source_clusters = dplyr::n_distinct(x$cluster),
                 source_median = a[[1]], source_low = a[[2]], source_high = a[[3]], ihs_near_plots = nrow(h), ihs_near_eas = dplyr::n_distinct(h$cluster),
                 ihs_near_median = b[[1]], ihs_near_low = b[[2]], ihs_near_high = b[[3]], difference = a[[1]] - b[[1]], difference_low = q(da - db)[1], difference_high = q(da - db)[2],
                 ratio = a[[1]] / b[[1]], ratio_low = q(da / db)[1], ratio_high = q(da / db)[2])
}
res <- dplyr::bind_rows(lapply(sets, function(s) { message(format(Sys.time(), "%H:%M:%S"), " | ", s[[1]], " (", s[[2]], ")"); one(s[[1]], s[[2]], s[[3]]) }))
stopifnot(!anyNA(res), res$source_plots[res$source == CC[["both"]]] == sum(res$source_plots[res$source %in% CC[c("eia", "aidi")] & res$subset == "all 0 N"]))
readr::write_csv(res, p(cfg$paths$tables, "RV17_zeroN_by_source.csv"))
# the same rows with "median (95% CI)" as text, for the report
ci <- function(m, l, h, d = 0) { f <- function(v) formatC(v, format = "f", digits = d, big.mark = ","); paste0(f(m), " (", f(l), " to ", f(h), ")") }
readr::write_csv(with(res, tibble::tibble(source, subset, plots = source_plots, yield = ci(source_median, source_low, source_high), ihs_plots = ihs_near_plots,
                      ihs_yield = ci(ihs_near_median, ihs_near_low, ihs_near_high), difference = ci(difference, difference_low, difference_high), ratio = ci(ratio, ratio_low, ratio_high, 1))),
                 p(cfg$paths$tables, "RV17b_zeroN_by_source_text.csv"))
print(as.data.frame(res[, c(1:2, 5, 7:10, 12:20)]), digits = 4)
# ------------------------------- END OF SCRIPT --------------------------------
