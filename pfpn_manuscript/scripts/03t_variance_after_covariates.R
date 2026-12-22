# ==============================================================================
# 03t_variance_after_covariates.R - does the Fig. 5 variance decomposition change once
#                                   the model's covariates and a spatial surface come in?
#                                   (owner question 2026-12-22, personal report)
# ------------------------------------------------------------------------------
# What it does
#   On the Fig. 5 sample (IHS cross-sections, main sample L4, 03_analyses.R H3) it fits three models of
#   log PFP-N, all with the same random intercepts (wave, district, EA, household; plot = residual):
#     V0  null model (= Fig. 5), refitted on the plots with complete covariates so the three are comparable;
#     V1  V0 + the plot covariates of the yield models (03f): log N rate, Jan-Mar rainfall R (100 mm),
#         rainfall unevenness CV, seed class (OPV, hybrid vs local), organic manure, log plot area;
#     V2  two steps: a geo-additive model (mgcv, as M6 but on log PFP-N: s(log N) + s(R) + covariates +
#         wave + smooth spatial surface s(Xe, Ye) on EA locations), then the V0 random intercepts fitted
#         to its residuals. An approximation of "what is left at each level after M6".
#   Note: with log N in the model, log PFP-N = log yield - log N gives the same random-effect variances
#   as a model of log yield (only the log N coefficient moves by 1), so V1/V2 also describe log yield.
#   For V1 it reports the marginal and conditional R2 (Nakagawa et al. 2017, performance::r2_nakagawa):
#   R2m = share explained by the fixed effects, R2c = by fixed + random effects. For V2's first step it
#   reports the GAM's deviance explained.
# Reads   interim/analysis_plots.rds, survey_covariates.rds, rain_jfm_now_plots.rds; params/config.yml
# Writes  tables/RV14_variance_after_covariates.csv, RV14_r2.csv; RV14b_variance_soil_management.csv, RV14b_r2_soil_management.csv,
#         RV14b_coef_soil_management.csv (section 3: soil and management, IHS 2013-2019); RV14c_response_by_class.csv (section 4)
# Run     open R in the repo root (PFP_N_MWI), then
#           source("pfpn_manuscript/scripts/03t_variance_after_covariates.R")   (~2-5 min on a PC)
# Needs   install.packages(c("here", "dplyr", "tibble", "readr", "lme4", "mgcv", "performance", "terra", "yaml"))
#         base packages: stats, utils
# ==============================================================================
rm(list = ls())
pkgs <- c("here", "dplyr", "tibble", "readr", "lme4", "mgcv", "performance", "terra", "yaml")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()
p   <- function(...) here::here(...)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
set.seed(cfg$seed)
key <- c("source", "hhid", "plot_id")

# ---- 1. data: the Fig. 5 sample (cross-sections, L4) with the yield-model covariates --------------
a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))[, c(key, "seed")]
rn <- readRDS(p(cfg$paths$interim, "rain_jfm_now_plots.rds"))[, c(key, "clim_loc", "rain_JFM", "dekcv_JFM")]
dist_xy <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon)) |>
  dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
d <- a |>
  dplyr::filter(!panel, L4) |>
  dplyr::left_join(sv, by = key, relationship = "one-to-one") |>
  dplyr::left_join(rn, by = key, relationship = "one-to-one") |>
  dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(ea_w = paste(source, ea_id), hh_w = paste(source, hhid),
                log_nrate = log(N_rate), R = rain_JFM / 100, CV = dekcv_JFM, log_area = log(area_ha),
                seed = dplyr::coalesce(as.character(seed), dplyr::if_else(as.logical(hybrid) %in% TRUE, "hybrid", "local")),
                seed_OPV = as.numeric(seed == "OPV"), seed_hybrid = as.numeric(seed == "hybrid"),
                OM_used = as.numeric(dplyr::coalesce(as.logical(OM_used), FALSE)), fwave = factor(wave),
                ea_lat = dplyr::if_else(clim_loc %in% "EA", lat, dlat), ea_lon = dplyr::if_else(clim_loc %in% "EA", lon, dlon))
n_all <- nrow(d)
ok <- !is.na(d$ea_lon) & !is.na(d$ea_lat)
xy <- matrix(NA_real_, nrow(d), 2)
v <- terra::project(terra::vect(cbind(d$ea_lon[ok], d$ea_lat[ok]), crs = "EPSG:4326"), cfg$climate$model$crs)
xy[ok, ] <- as.matrix(terra::crds(v)) / 1000
d$Xe <- xy[, 1]; d$Ye <- xy[, 2]
need <- c("log_pfp", "log_nrate", "R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "Xe", "Ye")
d <- d[stats::complete.cases(d[, need]), ]
say("Fig. 5 sample ", n_all, " plots; with complete covariates and location ", nrow(d), " (dropped ", n_all - nrow(d), ")")

# ---- 2. models --------------------------------------------------------------------------------------
re <- "(1 | wave) + (1 | adm2) + (1 | ea_w) + (1 | hh_w)"
lev <- c(wave = "Survey wave", adm2 = "District", ea_w = "Enumeration area", hh_w = "Household", Residual = "Plot and residual")
vc_tab <- function(m, model) {
  vc <- as.data.frame(lme4::VarCorr(m))
  tibble::tibble(model = model, level = unname(lev[vc$grp]), variance = vc$vcov, share_pct = 100 * vc$vcov / sum(vc$vcov))
}
m0 <- lme4::lmer(stats::as.formula(paste("log_pfp ~ 1 +", re)), data = d, REML = TRUE)
m1 <- lme4::lmer(stats::as.formula(paste("log_pfp ~ log_nrate + R + CV + seed_OPV + seed_hybrid + OM_used + log_area +", re)),
                 data = d, REML = TRUE)
say("V0, V1 fitted")
k <- cfg$response$gam
g2 <- mgcv::bam(stats::as.formula(sprintf(
  "log_pfp ~ s(log_nrate, k = %d) + s(R, k = %d) + CV + seed_OPV + seed_hybrid + OM_used + log_area + fwave + s(Xe, Ye, k = %d)",
  as.integer(k$k_N), as.integer(k$k_R), as.integer(k$k_xy))), data = d, method = "fREML", discrete = TRUE)
d$res2 <- stats::residuals(g2)
m2 <- lme4::lmer(stats::as.formula(paste("res2 ~ 1 +", re)), data = d, REML = TRUE)
say("V2 fitted")

lab <- c(V0 = "V0 null model (Fig. 5)", V1 = "V1 + plot covariates", V2 = "V2 + covariates + spatial surface (two-step)")
out <- dplyr::bind_rows(vc_tab(m0, lab[["V0"]]), vc_tab(m1, lab[["V1"]]), vc_tab(m2, lab[["V2"]])) |>
  dplyr::mutate(share_of_V0_total_pct = 100 * variance / sum(variance[model == lab[["V0"]]]), plots = nrow(d))
readr::write_csv(out, p(cfg$paths$tables, "RV14_variance_after_covariates.csv"))

r2 <- performance::r2_nakagawa(m1)
r2_tab <- tibble::tibble(
  model = c(lab[["V0"]], lab[["V1"]], lab[["V1"]], "V2 step 1: geo-additive model of log PFP-N"),
  measure = c("R2 conditional (random effects only)", "R2 marginal (fixed effects)", "R2 conditional (fixed + random)",
              "deviance explained"),
  value = c(as.numeric(performance::r2_nakagawa(m0, tolerance = 0)$R2_conditional), as.numeric(r2$R2_marginal),
            as.numeric(r2$R2_conditional), summary(g2)$dev.expl),
  plots = nrow(d))
readr::write_csv(r2_tab, p(cfg$paths$tables, "RV14_r2.csv"))
print(out, n = 20); print(r2_tab)
say("done: tables/RV14_variance_after_covariates.csv, RV14_r2.csv")

# ---- 3. soil and management (owner question 2026-12-22): IHS 2013, 2016, 2019 ---------------------------
# Farmer-reported soil quality and soil type are not asked in 2024 and weeding not in 2010, so this part uses the
# three waves where everything is asked. Soil: SoilGrids 2.0 0-5 cm SOC, clay, pH read at the EA location (modified
# coordinates, so an EA-level value; district mean where the EA has no location), and the farmer's own description of
# the plot (soil quality good / fair / poor, soil type, erosion, slope, wetland). Management: number of weedings,
# weeks from planting to first weeding, log seed rate (rates outside covariates: seed_rate_flag_kg_ha set to NA,
# owner decision B 2026-12-19), planting period. Models on the SAME plots: V0, V1 (as above), V3 = V1 + soil + management.
sc <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))[, c(key, "soil_quality", "soil_type", "erosion", "slope", "wetland",
                                                                 "weedings", "weeks_first_weeding", "seed_kg", "plant_period")]
rv <- cfg$revision
srs <- lapply(c(soc = rv$soil_soc, clay = rv$soil_clay, ph = rv$soil_ph), function(f) terra::rast(p(f)))
srate <- as.numeric(unlist(cfg$covariates$seed_rate_flag_kg_ha))
e <- d |> dplyr::filter(wave %in% c(2013, 2016, 2019)) |>
  dplyr::left_join(sc, by = key, relationship = "one-to-one")
has_xy <- !is.na(e$lon) & !is.na(e$lat) & e$geo_level %in% "EA (modified coordinates)"
for (s in names(srs)) {
  e[[s]] <- NA_real_
  e[[s]][has_xy] <- terra::extract(srs[[s]], cbind(e$lon, e$lat)[has_xy, , drop = FALSE])[, 1]
  dm <- tapply(e[[s]], e$adm2, mean, na.rm = TRUE)
  e[[s]] <- dplyr::coalesce(e[[s]], unname(dm[e$adm2]))
}
e <- e |> dplyr::mutate(
  seed_rate = seed_kg / area_ha, log_seed = dplyr::if_else(seed_rate >= srate[1] & seed_rate <= srate[2], log(seed_rate), NA_real_),
  weedings_c = pmin(weedings, 4), weeks_fw = pmin(weeks_first_weeding, 10),
  soil_quality = factor(soil_quality, levels = c("good", "fair", "poor")),
  soil_type = factor(soil_type), erosion = factor(erosion), slope = factor(slope), wetland = as.numeric(wetland),
  plant_period = factor(plant_period), soc_10 = soc / 10, log_yield = log(yield))
need3 <- c("soil_quality", "soil_type", "erosion", "slope", "wetland", "weedings_c", "weeks_fw", "log_seed", "plant_period", "soc", "clay", "ph")
n_e <- nrow(e); e <- e[stats::complete.cases(e[, need3]), ]
say("soil/management sample (IHS 2013-2019): ", n_e, " plots, complete ", nrow(e), " (dropped ", n_e - nrow(e), ")")
f1 <- "log_pfp ~ log_nrate + R + CV + seed_OPV + seed_hybrid + OM_used + log_area"
f_soil <- "soil_quality + soil_type + erosion + slope + wetland + soc_10 + clay + ph"
f_mgmt <- "weedings_c + weeks_fw + log_seed + plant_period"
fits3 <- list(
  "V0 null model" = paste("log_pfp ~ 1 +", re),
  "V1 + plot covariates" = paste(f1, "+", re),
  "V3a V1 + soil" = paste(f1, "+", f_soil, "+", re),
  "V3b V1 + management" = paste(f1, "+", f_mgmt, "+", re),
  "V3 V1 + soil + management" = paste(f1, "+", f_soil, "+", f_mgmt, "+", re))
ms3 <- lapply(fits3, function(f) lme4::lmer(stats::as.formula(f), data = e, REML = TRUE))
v3 <- dplyr::bind_rows(lapply(names(ms3), function(n) vc_tab(ms3[[n]], n)))
v0tot <- sum(v3$variance[v3$model == "V0 null model"])
v3 <- v3 |> dplyr::mutate(share_of_V0_total_pct = 100 * variance / v0tot, plots = nrow(e), waves = "2013, 2016, 2019")
readr::write_csv(v3, p(cfg$paths$tables, "RV14b_variance_soil_management.csv"))
r23 <- dplyr::bind_rows(lapply(names(ms3), function(n) {
  r <- performance::r2_nakagawa(ms3[[n]], tolerance = 0)
  tibble::tibble(model = n, R2_marginal = as.numeric(r$R2_marginal), R2_conditional = as.numeric(r$R2_conditional),
                 AIC_ML = stats::AIC(stats::update(ms3[[n]], REML = FALSE)), plots = nrow(e))
}))
readr::write_csv(r23, p(cfg$paths$tables, "RV14b_r2_soil_management.csv"))
cf3 <- tibble::tibble(term = names(lme4::fixef(ms3[["V3 V1 + soil + management"]])),
  estimate = unname(lme4::fixef(ms3[["V3 V1 + soil + management"]])),
  se = unname(sqrt(diag(as.matrix(stats::vcov(ms3[["V3 V1 + soil + management"]])))))) |>
  dplyr::mutate(low = estimate - 1.96 * se, high = estimate + 1.96 * se, pct_effect = 100 * (exp(estimate) - 1))
readr::write_csv(cf3, p(cfg$paths$tables, "RV14b_coef_soil_management.csv"))
print(v3, n = 30); print(r23)

# ---- 4. response to N by soil and management class (owner question 2026-12-22) --------------------------------
# log yield = a_class + b_class log N + covariates + random intercepts: yield = A N^b, so b is the elasticity (% yield
# per % N) and AE-type gains differ by class through both A and b. Fertilised plots only (L4, 10-300 kg N/ha): the
# curves describe yield over the observed N range and are not extrapolated to N = 0. Classes: farmer soil quality;
# SoilGrids SOC tercile (EA level); timeliness of first weeding (<= 2 weeks vs later). Cross-sectional slopes: plots that
# receive more N also differ in other ways, so b is an association, not a causal response.
e <- e |> dplyr::mutate(soc_terc = factor(dplyr::ntile(soc, 3), labels = c("SOC low", "SOC mid", "SOC high")),
                        weed_early = factor(dplyr::if_else(weeks_fw <= 2, "first weeding <= 2 weeks", "first weeding > 2 weeks")))
cls <- c(soil_quality = "farmer soil quality", soc_terc = "SoilGrids SOC tercile (EA)", weed_early = "first weeding")
grid_n <- c(25, 50, 100, 150)
curves <- dplyr::bind_rows(lapply(names(cls), function(v) {
  f <- stats::as.formula(paste0("log_yield ~ 0 + ", v, " + ", v, ":log_nrate + R + CV + seed_OPV + seed_hybrid + OM_used + log_area + ", re))
  m <- lme4::lmer(f, data = e, REML = TRUE)
  b <- lme4::fixef(m); V <- as.matrix(stats::vcov(m))
  lv <- levels(e[[v]])
  dplyr::bind_rows(lapply(lv, function(l) {
    ia <- paste0(v, l); ib <- paste0(v, l, ":log_nrate")
    # yield at the sample means of the other covariates (geometric mean), random effects at 0
    xo <- c(R = mean(e$R), CV = mean(e$CV), seed_OPV = mean(e$seed_OPV), seed_hybrid = mean(e$seed_hybrid),
            OM_used = mean(e$OM_used), log_area = mean(e$log_area))
    dplyr::bind_rows(lapply(grid_n, function(n) {
      g <- stats::setNames(rep(0, length(b)), names(b)); g[ia] <- 1; g[ib] <- log(n); g[names(xo)] <- xo
      est <- sum(g * b); se <- sqrt(drop(t(g) %*% V %*% g))
      tibble::tibble(classifier = cls[[v]], class = l, plots = sum(e[[v]] == l), N = n,
                     yield = exp(est), yield_low = exp(est - 1.96 * se), yield_high = exp(est + 1.96 * se),
                     elasticity = unname(b[ib]), elasticity_low = unname(b[ib] - 1.96 * sqrt(V[ib, ib])),
                     elasticity_high = unname(b[ib] + 1.96 * sqrt(V[ib, ib])))
    }))
  }))
}))
readr::write_csv(curves, p(cfg$paths$tables, "RV14c_response_by_class.csv"))
print(curves |> dplyr::filter(N %in% c(25, 100)), n = 40)
say("done: tables/RV14b_*.csv, RV14c_response_by_class.csv")
# ------------------------------- END OF SCRIPT --------------------------------
