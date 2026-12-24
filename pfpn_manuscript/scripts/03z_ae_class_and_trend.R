# ==============================================================================
# 03z_ae_class_and_trend.R - AE-N per soil class, and the PFP-N trend with soil condition in the model
#                            (owner DH 2026-12-24, round 5: Fig. 8 panel by soil class; "do the main models change?")
# ------------------------------------------------------------------------------
# What it does
#   1. AE-N (kg grain per kg N) inside each class of farmer-rated soil quality and erosion, with the regression methods of Fig. 8:
#      unadjusted regression, and regression after entropy balancing (fertilised and unfertilised plots made alike in log area,
#      manure, seed, region and wave), errors clustered by EA. Same sample rules as Fig. 8 (ae_sample(): sole maize, L4 or 0 N).
#      R line: fixest::feols(yield ~ N_rate0 + log_area + OM_used + seed | wave + region, data, weights, cluster = ~ea_w)
#   2. Trend of PFP-N, main model (03c Model 1, sdmTMB) with and without soil quality and erosion, on the SAME plots:
#      2010-2019 (soil quality is not asked in 2024) and 2010-2024 with erosion only.
#      R line: sdmTMB::sdmTMB(log_pfp ~ 0 + factor(wave) + clim + clim2 + ... + soil_quality + erosion, data, mesh, spatial = "on", weights = w)
# Reads   interim/analysis_plots.rds, survey_covariates.rds, climate_covariates.rds; params/config.yml (covariates: tier1, climate: model)
# Writes  tables/RV20_ae_by_class.csv, RV20b_trend_with_soil.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03z_ae_class_and_trend.R")   (a few minutes; after 02, 01c, 01d)
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here", "fixest", "WeightIt", "sdmTMB", "fmesher", "terra"))
#         base packages: stats, parallel
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "tibble", "yaml", "here", "fixest", "WeightIt", "sdmTMB", "fmesher", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), ae_sample(), ae_ebal(), ae_feols(), add_log_seed()
cfg <- load_cfg(); p <- function(...) here::here(...); set.seed(cfg$seed)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
key <- c("source", "hhid", "plot_id")
a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")); sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
soil_f <- function(x) factor(as.character(x), c("good", "fair", "poor"))
eros_f <- function(x) factor(ifelse(x %in% c("none", "low"), "none/low", as.character(x)), c("none/low", "moderate", "high"))

# ---- 1. AE-N per class -----------------------------------------------------------------------------------------------------
cs <- a |> dplyr::filter(!panel) |> dplyr::mutate(log_area = log(area_ha), ea_w = paste(source, ea_id), OM_used = dplyr::coalesce(as.logical(OM_used), FALSE))
s <- ae_sample(cs, sv, keep = c("seed", "soil_quality", "erosion")) |> dplyr::mutate(soil = soil_f(soil_quality), eros = eros_f(erosion))
one_ae <- function(z, fac, cl) {
  z <- as.data.frame(z); eb <- ae_ebal(z, pooled = TRUE)
  dplyr::bind_rows(lapply(list(`unadjusted regression` = rep(1, nrow(z)), `entropy balancing` = eb$weights), function(w) {
    z$w_ <- w; m <- fixest::feols(yield ~ N_rate0 + log_area + OM_used + seed | wave + region, z, weights = ~w_, cluster = ~ea_w, notes = FALSE)
    b <- stats::coef(m)[["N_rate0"]]; se <- fixest::se(m)[["N_rate0"]]; tibble::tibble(ae = b, se = se, ci_low = b - 1.96 * se, ci_high = b + 1.96 * se) }), .id = "method") |>
    dplyr::mutate(factor = fac, class = cl, plots = nrow(z), treated = sum(z$treat == 1), controls = sum(z$treat == 0), waves = paste(sort(unique(z$wave)), collapse = ", "))
}
ae <- dplyr::bind_rows(lapply(c(soil = "soil", eros = "eros"), function(v) {
  z <- s[!is.na(s[[v]]), ]; lab <- c(soil = "farmer soil quality", eros = "farmer-reported erosion")[[v]]
  dplyr::bind_rows(one_ae(z, lab, "all"), lapply(levels(z[[v]]), function(l) one_ae(z[z[[v]] == l, ], lab, l))) }))
readr::write_csv(ae, p(cfg$paths$tables, "RV20_ae_by_class.csv")); print(as.data.frame(ae), digits = 3); say("AE-N per class: done")

# ---- 2. trend with soil condition --------------------------------------------------------------------------------------------
idx <- cfg$climate$main_index; t1 <- unlist(cfg$covariates$tier1)
cl <- readRDS(p(cfg$paths$interim, "climate_covariates.rds"))
dist_xy <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon)) |> dplyr::distinct(adm2, lat, lon) |>
  dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
stopifnot(cfg$climate$model$field_location == "district")
d <- a |> dplyr::filter(!panel, L4) |>
  dplyr::left_join(sv[, c(key, "plant_period", "seed", "seed_kg", "soil_quality", "erosion")], by = key, relationship = "one-to-one") |>
  dplyr::left_join(cl[, c(key, idx)], by = key, relationship = "one-to-one") |> dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(OM_used = dplyr::coalesce(as.logical(OM_used), FALSE), clim = .data[[idx]], clim2 = clim^2, plant_period = factor(plant_period), soil = soil_f(soil_quality),
                eros = eros_f(erosion), log_nrate = log(N_rate))
d <- add_log_seed(d, unlist(cfg$covariates$seed_rate_flag_kg_ha))
ok <- !is.na(d$dlon); xy <- matrix(NA_real_, nrow(d), 2)
xy[ok, ] <- as.matrix(terra::crds(terra::project(terra::vect(cbind(d$dlon[ok], d$dlat[ok]), crs = "EPSG:4326"), cfg$climate$model$crs))) / 1000
d$X <- xy[, 1]; d$Y <- xy[, 2]; d <- as.data.frame(d)[stats::complete.cases(d[, c(t1, "X", "Y", "w_cs")]), ]
rhs <- paste(t1, collapse = " + ")
runs <- list(list(set = "2010-2019", waves = c(2010, 2013, 2016, 2019), need = c("soil", "eros"), model = "main model", add = ""),
             list(set = "2010-2019", waves = c(2010, 2013, 2016, 2019), need = c("soil", "eros"), model = "main model + soil quality + erosion", add = " + soil + eros"),
             list(set = "2010-2024", waves = c(2010, 2013, 2016, 2019, 2024), need = "eros", model = "main model", add = ""),
             list(set = "2010-2024", waves = c(2010, 2013, 2016, 2019, 2024), need = "eros", model = "main model + erosion", add = " + eros"))
one_tr <- function(r) {
  z <- d[d$wave %in% r$waves & stats::complete.cases(d[, r$need, drop = FALSE]), ]; z$w <- z$w_cs / mean(z$w_cs); z$plant_period <- droplevels(z$plant_period)
  m <- sdmTMB::sdmTMB(stats::as.formula(paste0("log_pfp ~ 0 + factor(wave) + ", rhs, r$add)), data = z, mesh = sdmTMB::make_mesh(z, c("X", "Y"), cutoff = cfg$climate$model$mesh_cutoff_km),
                      spatial = "on", weights = z$w, family = stats::gaussian())
  V <- stats::vcov(m); nm <- grep("^factor\\(wave\\)", colnames(V), value = TRUE); td <- sdmTMB::tidy(m); b <- td$estimate[match(nm, td$term)]; y <- as.integer(sub("factor\\(wave\\)", "", nm))
  k <- (y - mean(y)) / sum((y - mean(y))^2); e <- sum(k * b); s <- sqrt(as.numeric(t(k) %*% V[nm, nm] %*% k)); pc <- function(x) 100 * (exp(x) - 1)
  out <- data.frame(set = r$set, model = r$model, quantity = "trend (% per year)", estimate = pc(e), low = pc(e - 1.96 * s), high = pc(e + 1.96 * s), plots = nrow(z), sanity_ok = isTRUE(sdmTMB::sanity(m, silent = TRUE)$all_ok))
  i <- grep("^(soil|eros)", td$term); if (length(i) > 0) out <- rbind(out, data.frame(set = r$set, model = r$model, quantity = paste0(sub("^soil", "soil quality ", sub("^eros", "erosion ", td$term[i])), " (% of PFP-N)"),
    estimate = pc(td$estimate[i]), low = pc(td$estimate[i] - 1.96 * td$std.error[i]), high = pc(td$estimate[i] + 1.96 * td$std.error[i]), plots = nrow(z), sanity_ok = out$sanity_ok[1]))
  out
}
clu <- parallel::makePSOCKcluster(4); parallel::clusterExport(clu, c("d", "rhs", "cfg")); tr <- do.call(rbind, parallel::parLapplyLB(clu, runs, one_tr)); parallel::stopCluster(clu)
readr::write_csv(tr, p(cfg$paths$tables, "RV20b_trend_with_soil.csv")); print(tr, digits = 3)
if (!all(tr$sanity_ok)) message("NOTE: sdmTMB sanity() not all ok for at least one fit, see column sanity_ok")
say("done")
# ------------------------------- END OF SCRIPT --------------------------------
