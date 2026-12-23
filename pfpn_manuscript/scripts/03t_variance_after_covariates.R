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
# Reads   interim/analysis_plots.rds, survey_covariates.rds, rain_jfm_now_plots.rds; params/config.yml;
#         SoilGrids SOC/clay/pH (revision: soil_*) and iSDA sand (revision: soil_sand_isda, owner's Spatial_data_repository)
# Writes  tables/RV14_variance_after_covariates.csv, RV14_r2.csv; RV14b_variance_soil_management.csv, RV14b_r2_soil_management.csv,
#         RV14b_coef_soil_management.csv (section 3: soil and management, IHS 2013-2019); RV14c_response_by_class.csv,
#         RV14d_class_tests.csv, RV14e_class_levels.csv (section 4: response to N by class, level and slope tests);
#         RV14h_class_slopes.csv (section 4: slope of each class minus the reference, and the change of the yield gap in % from 30 to
#         100 kg N/ha), RV14i_level_slope_text.csv (levels and slopes side by side as text, for the report);
#         RV14f_all_waves_continuous.csv (section 5: every wave where a variable is asked, continuous forms);
#         RV14g_cf_heterogeneity.csv, RV14g_cf_importance.csv (section 6: causal forest with soil and management, grf)
# Run     open R in the repo root (PFP_N_MWI), then
#           source("pfpn_manuscript/scripts/03t_variance_after_covariates.R")   (~2-5 min on a PC)
# Needs   install.packages(c("here", "dplyr", "tibble", "readr", "lme4", "mgcv", "performance", "terra", "yaml", "grf"))
#         base packages: stats, utils
# ==============================================================================
rm(list = ls())
pkgs <- c("here", "dplyr", "tibble", "readr", "lme4", "mgcv", "performance", "terra", "yaml", "grf")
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

# ---- 4. response to N by soil and management class (owner questions 2026-12-22) --------------------------------
# For each classifier separately: log yield = a_class + b_class log N + V1 covariates + random intercepts, i.e. yield = A N^b
# per class (b = elasticity, % yield per % N). SoilGrids is NOT among the covariates here (only as one classifier, the SOC
# tercile); the sample is the section-3 sample (same plots for every classifier). Three nested ML fits per classifier:
#   A  common curve (no class terms);  B  A + class levels (curves shifted up/down, same slope);  C  B + class-specific slopes.
# Likelihood-ratio tests: B vs A = do the classes differ in level?  C vs B = do they differ in slope (shape)? The slope is
# therefore ESTIMATED per class in C and TESTED, not assumed. Level differences (% vs the reference class, 95% CI) come from
# B. Curves (mean yield, 95% CI) come from C; the spread of single plots within a class is shown as the 10th-90th
# percentile of a new plot's yield = mean x exp(+-1.2816 x sd), sd from the random-effect and residual variances of C
# (wave, district, EA, household and plot together; parameter uncertainty ignored). Fertilised plots only (L4,
# 10-300 kg N/ha): not extrapolated to N = 0. Cross-sectional associations, not causal responses.
e <- e |> dplyr::mutate(
  soc_terc  = factor(dplyr::ntile(soc, 3), labels = c("SOC low", "SOC mid", "SOC high")),
  seed_terc = factor(dplyr::ntile(log_seed, 3), labels = c("seed rate low", "seed rate mid", "seed rate high")),
  weed_n    = factor(dplyr::case_when(weedings_c <= 1 ~ "0-1 weedings", weedings_c == 2 ~ "2 weedings", TRUE ~ "3+ weedings"),
                     levels = c("2 weedings", "0-1 weedings", "3+ weedings")),
  weed_early = factor(dplyr::if_else(weeks_fw <= 2, "first weeding <= 2 weeks", "first weeding > 2 weeks")),
  erosion_c = factor(dplyr::if_else(erosion %in% c("none", "low"), "erosion none/low", paste("erosion", as.character(erosion))),
                     levels = c("erosion none/low", "erosion moderate", "erosion high")))
cls <- c(soil_quality = "farmer soil quality", erosion_c = "farmer-reported erosion", seed_terc = "seed rate tercile",
         weed_n = "number of weedings", weed_early = "first weeding", soc_terc = "SoilGrids SOC tercile (EA)")
for (v in names(cls)) e[[v]] <- droplevels(e[[v]])
cov1 <- "R + CV + seed_OPV + seed_hybrid + OM_used + log_area"
xo <- c(R = mean(e$R), CV = mean(e$CV), seed_OPV = mean(e$seed_OPV), seed_hybrid = mean(e$seed_hybrid),
        OM_used = mean(e$OM_used), log_area = mean(e$log_area))
grid_n <- c(25, 50, 100, 150)
n_gap <- c(30, 100)                                       # N rates (kg/ha) between which the change of the gap is given
tests <- list(); levs <- list(); curves <- list(); slopes <- list()
for (v in names(cls)) {
  fit <- function(f) lme4::lmer(stats::as.formula(paste(f, "+", re)), data = e, REML = FALSE)
  mA <- fit(paste("log_yield ~ log_nrate +", cov1))
  mB <- fit(paste("log_yield ~ log_nrate +", v, "+", cov1))
  mC <- fit(paste0("log_yield ~ 0 + ", v, " + ", v, ":log_nrate + ", cov1))
  lr <- function(m1, m0) { s <- 2 * (as.numeric(stats::logLik(m1)) - as.numeric(stats::logLik(m0)))
    df <- attr(stats::logLik(m1), "df") - attr(stats::logLik(m0), "df"); c(chisq = s, df = df, p = stats::pchisq(s, df, lower.tail = FALSE)) }
  tl <- lr(mB, mA); ts <- lr(mC, mB)
  tests[[v]] <- tibble::tibble(classifier = cls[[v]], test = c("level (B vs A)", "slope (C vs B)"),
                               chisq = c(tl[["chisq"]], ts[["chisq"]]), df = c(tl[["df"]], ts[["df"]]), p = c(tl[["p"]], ts[["p"]]),
                               plots = nrow(e))
  bB <- lme4::fixef(mB); sB <- sqrt(diag(as.matrix(stats::vcov(mB)))); lvB <- levels(e[[v]])
  levs[[v]] <- tibble::tibble(classifier = cls[[v]], class = lvB[-1], reference = lvB[1], plots = as.integer(table(e[[v]])[lvB[-1]]),
                              pct_vs_reference = 100 * (exp(bB[paste0(v, lvB[-1])]) - 1),
                              low = 100 * (exp(bB[paste0(v, lvB[-1])] - 1.96 * sB[paste0(v, lvB[-1])]) - 1),
                              high = 100 * (exp(bB[paste0(v, lvB[-1])] + 1.96 * sB[paste0(v, lvB[-1])]) - 1),
                              common_elasticity = unname(bB["log_nrate"]))
  b <- lme4::fixef(mC); V <- as.matrix(stats::vcov(mC))
  sd_tot <- sqrt(sum(as.data.frame(lme4::VarCorr(mC))$vcov))
  # slope of each class minus slope of the reference class (model C), and what it means for the yield gap in %: if the
  # slopes differ by db, the ratio of the two yields changes by the factor (N2 / N1)^db between N1 and N2
  slopes[[v]] <- dplyr::bind_rows(lapply(lvB[-1], function(l) {
    g <- stats::setNames(rep(0, length(b)), names(b)); g[paste0(v, l, ":log_nrate")] <- 1; g[paste0(v, lvB[1], ":log_nrate")] <- -1
    db <- sum(g * b); s <- sqrt(drop(t(g) %*% V %*% g)); f <- function(x) 100 * ((n_gap[2] / n_gap[1])^x - 1)
    tibble::tibble(classifier = cls[[v]], class = l, reference = lvB[1], plots = sum(e[[v]] == l), slope_difference = db,
                   slope_low = db - 1.96 * s, slope_high = db + 1.96 * s, N_from = n_gap[1], N_to = n_gap[2],
                   gap_change_pct = f(db), gap_low = f(db - 1.96 * s), gap_high = f(db + 1.96 * s))
  }))
  curves[[v]] <- dplyr::bind_rows(lapply(levels(e[[v]]), function(l) {
    ia <- paste0(v, l); ib <- paste0(v, l, ":log_nrate")
    dplyr::bind_rows(lapply(grid_n, function(n) {
      g <- stats::setNames(rep(0, length(b)), names(b)); g[ia] <- 1; g[ib] <- log(n); g[names(xo)] <- xo
      est <- sum(g * b); se <- sqrt(drop(t(g) %*% V %*% g))
      tibble::tibble(classifier = cls[[v]], class = l, plots = sum(e[[v]] == l), N = n,
                     yield = exp(est), yield_low = exp(est - 1.96 * se), yield_high = exp(est + 1.96 * se),
                     plot_p10 = exp(est - 1.2816 * sd_tot), plot_p90 = exp(est + 1.2816 * sd_tot),
                     elasticity = unname(b[ib]), elasticity_low = unname(b[ib] - 1.96 * sqrt(V[ib, ib])),
                     elasticity_high = unname(b[ib] + 1.96 * sqrt(V[ib, ib])))
    }))
  }))
  say("class ", v, ": level p = ", signif(tl[["p"]], 2), ", slope p = ", signif(ts[["p"]], 2))
}
tests <- dplyr::bind_rows(tests); levs <- dplyr::bind_rows(levs); curves <- dplyr::bind_rows(curves)
slopes <- dplyr::bind_rows(slopes)
readr::write_csv(slopes, p(cfg$paths$tables, "RV14h_class_slopes.csv"))
# level and slope side by side as text, for the report
ci  <- function(m, l, h, d = 0) { f <- function(x) sub("^-0$", "0", formatC(x, format = "f", digits = d)); paste0(f(m), " (", f(l), " to ", f(h), ")") }
pv  <- function(test_name) { x <- tests[startsWith(tests$test, test_name), ]; x <- x$p[match(levs$classifier, x$classifier)]
  ifelse(x < 0.001, "< 0.001", ifelse(x < 0.01, formatC(x, format = "f", digits = 3), formatC(x, format = "f", digits = 2))) }
stopifnot(identical(paste(levs$classifier, levs$class), paste(slopes$classifier, slopes$class)))
readr::write_csv(tibble::tibble(classifier = levs$classifier, comparison = paste(levs$class, "vs", levs$reference), plots = levs$plots,
                                level_gap_pct = ci(levs$pct_vs_reference, levs$low, levs$high), p_level = pv("level"),
                                gap_change_pct = ci(slopes$gap_change_pct, slopes$gap_low, slopes$gap_high), p_slope = pv("slope")),
                 p(cfg$paths$tables, "RV14i_level_slope_text.csv"))
readr::write_csv(curves, p(cfg$paths$tables, "RV14c_response_by_class.csv"))
readr::write_csv(tests, p(cfg$paths$tables, "RV14d_class_tests.csv"))
readr::write_csv(levs, p(cfg$paths$tables, "RV14e_class_levels.csv"))
print(tests, n = 20); print(levs, n = 20)
print(curves |> dplyr::filter(N == 100) |> dplyr::select(classifier, class, plots, yield, yield_low, yield_high, plot_p10, plot_p90, elasticity), n = 30)
say("done: tables/RV14b_*.csv, RV14c_response_by_class.csv, RV14d_class_tests.csv, RV14e_class_levels.csv")
# ---- 5. every wave where a variable is asked, and continuous forms (owner questions 2026-12-22) ------------------------
# Section 4 used IHS 2013-2019 for every classifier (the waves where ALL variables are asked). Here each variable gets all
# the waves where IT is asked: soil quality 2010-2019 (not asked in 2024), weeding 2013-2024 (not asked in 2010), erosion,
# seed rate and SoilGrids SOC 2010-2024. Continuous variables enter as continuous terms (centred on the sample mean), with
# the same three nested models: A  log_yield ~ log_nrate + covariates; B  A + x; C  B + x:log_nrate (does the elasticity
# change with x?). Categorical ones (soil quality, erosion) as in section 4. Likelihood-ratio tests, ML fits.
ea2 <- d |> dplyr::left_join(sc, by = key, relationship = "one-to-one")
hx <- !is.na(ea2$lon) & !is.na(ea2$lat) & ea2$geo_level %in% "EA (modified coordinates)"
for (s in names(srs)) {
  ea2[[s]] <- NA_real_
  ea2[[s]][hx] <- terra::extract(srs[[s]], cbind(ea2$lon, ea2$lat)[hx, , drop = FALSE])[, 1]
  dm <- tapply(ea2[[s]], ea2$adm2, mean, na.rm = TRUE)
  ea2[[s]] <- dplyr::coalesce(ea2[[s]], unname(dm[ea2$adm2]))
}
# iSDA total sand 0-20 cm (%, 30 arc-sec; revision: soil_sand_isda) at the EA location, district mean where none
sand_r <- terra::rast(p(rv$soil_sand_isda))
ea2$sand <- NA_real_
ea2$sand[hx] <- terra::extract(sand_r, cbind(ea2$lon, ea2$lat)[hx, , drop = FALSE])[, 1]
ea2$sand <- dplyr::coalesce(ea2$sand, unname(tapply(ea2$sand, ea2$adm2, mean, na.rm = TRUE)[ea2$adm2]))
ea2 <- ea2 |> dplyr::mutate(
  seed_rate = seed_kg / area_ha, log_seed = dplyr::if_else(seed_rate >= srate[1] & seed_rate <= srate[2], log(seed_rate), NA_real_),
  weedings_c = pmin(weedings, 4), weeks_fw = pmin(weeks_first_weeding, 10), soc_10 = soc / 10, clay_10 = clay / 10, sand_10 = sand / 10, log_yield = log(yield),
  soil_quality = factor(soil_quality, levels = c("good", "fair", "poor")),
  erosion_c = factor(dplyr::if_else(erosion %in% c("none", "low"), "erosion none/low", paste("erosion", as.character(erosion))),
                     levels = c("erosion none/low", "erosion moderate", "erosion high")))
spec5 <- list(
  list(v = "soil_quality", lab = "farmer soil quality", kind = "class", waves = c(2010, 2013, 2016, 2019)),
  list(v = "erosion_c", lab = "farmer-reported erosion", kind = "class", waves = c(2010, 2013, 2016, 2019, 2024)),
  list(v = "log_seed", lab = "log seed rate (kg/ha)", kind = "continuous", waves = c(2010, 2013, 2016, 2019, 2024)),
  list(v = "weedings_c", lab = "number of weedings", kind = "continuous", waves = c(2013, 2016, 2019, 2024)),
  list(v = "weeks_fw", lab = "weeks to first weeding", kind = "continuous", waves = c(2013, 2016, 2019, 2024)),
  list(v = "soc_10", lab = "SoilGrids SOC (per 10 g/kg, EA)", kind = "continuous", waves = c(2010, 2013, 2016, 2019, 2024)),
  list(v = "clay_10", lab = "SoilGrids clay (per 10 percentage points, EA)", kind = "continuous", waves = c(2010, 2013, 2016, 2019, 2024)),
  list(v = "ph", lab = "SoilGrids pH in water (per unit, EA)", kind = "continuous", waves = c(2010, 2013, 2016, 2019, 2024)),
  list(v = "sand_10", lab = "iSDA sand 0-20 cm (per 10 percentage points, EA; clay + silt = 100 - sand)", kind = "continuous", waves = c(2010, 2013, 2016, 2019, 2024)))
res5 <- list()
for (sp in spec5) {
  x <- ea2 |> dplyr::filter(wave %in% sp$waves, !is.na(.data[[sp$v]]))
  if (sp$kind == "class") x[[sp$v]] <- droplevels(x[[sp$v]]) else x[[sp$v]] <- x[[sp$v]] - mean(x[[sp$v]])
  fit <- function(f) lme4::lmer(stats::as.formula(paste(f, "+", re)), data = x, REML = FALSE)
  mA <- fit(paste("log_yield ~ log_nrate +", cov1))
  mB <- fit(paste("log_yield ~ log_nrate +", sp$v, "+", cov1))
  mC <- fit(paste("log_yield ~ log_nrate +", sp$v, "+", sp$v, ":log_nrate +", cov1))
  lr <- function(m1, m0) { s <- 2 * (as.numeric(stats::logLik(m1)) - as.numeric(stats::logLik(m0)))
    df <- attr(stats::logLik(m1), "df") - attr(stats::logLik(m0), "df"); c(s, df, stats::pchisq(s, df, lower.tail = FALSE)) }
  tl <- lr(mB, mA); ts <- lr(mC, mB)
  bB <- lme4::fixef(mB); sB <- sqrt(diag(as.matrix(stats::vcov(mB))))
  bC <- lme4::fixef(mC); sC <- sqrt(diag(as.matrix(stats::vcov(mC))))
  tB <- grep(paste0("^", sp$v), names(bB), value = TRUE)
  tC <- grep(paste0(":", sp$v, "|", sp$v, ".*:log_nrate|^log_nrate:"), names(bC), value = TRUE)
  res5[[sp$v]] <- dplyr::bind_rows(
    tibble::tibble(variable = sp$lab, kind = sp$kind, waves = paste(sp$waves, collapse = ", "), plots = nrow(x),
                   part = "level (model B)", term = tB, estimate = unname(bB[tB]),
                   pct = 100 * (exp(unname(bB[tB])) - 1), pct_low = 100 * (exp(unname(bB[tB] - 1.96 * sB[tB])) - 1),
                   pct_high = 100 * (exp(unname(bB[tB] + 1.96 * sB[tB])) - 1), lr_chisq = tl[1], lr_df = tl[2], lr_p = tl[3]),
    tibble::tibble(variable = sp$lab, kind = sp$kind, waves = paste(sp$waves, collapse = ", "), plots = nrow(x),
                   part = "slope change (model C, x:log N)", term = tC, estimate = unname(bC[tC]),
                   pct = NA_real_, pct_low = unname(bC[tC] - 1.96 * sC[tC]), pct_high = unname(bC[tC] + 1.96 * sC[tC]),
                   lr_chisq = ts[1], lr_df = ts[2], lr_p = ts[3]),
    tibble::tibble(variable = sp$lab, kind = sp$kind, waves = paste(sp$waves, collapse = ", "), plots = nrow(x),
                   part = "common elasticity (model B)", term = "log_nrate", estimate = unname(bB["log_nrate"]),
                   pct = NA_real_, pct_low = unname(bB["log_nrate"] - 1.96 * sB["log_nrate"]),
                   pct_high = unname(bB["log_nrate"] + 1.96 * sB["log_nrate"]), lr_chisq = NA_real_, lr_df = NA_real_, lr_p = NA_real_))
  say("all waves, ", sp$v, " (", nrow(x), " plots): level p = ", signif(tl[3], 2), ", slope p = ", signif(ts[3], 2))
}
res5 <- dplyr::bind_rows(res5)
readr::write_csv(res5, p(cfg$paths$tables, "RV14f_all_waves_continuous.csv"))
print(res5 |> dplyr::select(variable, plots, part, term, estimate, pct, pct_low, pct_high, lr_p), n = 40, width = 200)
say("done: tables/RV14f_all_waves_continuous.csv")
# ---- 6. causal forest with soil and management (owner question 2026-12-22: does the forest support sections 3-5?) ------
# The Fig. 8 causal forest (03r) has only rainfall, its CV, seed type, manure, log area, year and location as covariates,
# so it cannot speak to soil quality, erosion, seed rate or weeding. Here the same forest (grf::causal_forest, Y = yield,
# W = N rate, clusters = EA; sample of rf_ae_data(): plots with 0-300 kg N/ha, 0N plots included) is refitted on IHS
# 2013-2019 with those variables added to X. Then: (a) grf::best_linear_projection of the plot-level effect of N (kg grain
# per kg N) on the soil and management variables, i.e. does the response to N change with them (the forest analogue of
# the slope tests); (b) grf::variable_importance (share of splits) of every covariate. grf handles missing X values.
dcf <- rf_ae_data(a, readRDS(p(cfg$paths$interim, "survey_covariates.rds")), readRDS(p(cfg$paths$interim, "rain_jfm_now_plots.rds")),
                  cfg$rf_ae$n_max, cfg$climate$model$crs, cfg$climate$model$field_location)
dcf <- dcf[dcf$year %in% c(2013, 2016, 2019), ] |>
  dplyr::left_join(ea2[, c(key, "soil_quality", "erosion_c", "log_seed", "weedings_c", "weeks_fw", "soc_10")], by = key, relationship = "one-to-one")
x6 <- cbind(cf_covariates(dcf),
            soil_fair = as.numeric(dcf$soil_quality == "fair"), soil_poor = as.numeric(dcf$soil_quality == "poor"),
            erosion_moderate = as.numeric(dcf$erosion_c == "erosion moderate"), erosion_high = as.numeric(dcf$erosion_c == "erosion high"),
            log_seed = dcf$log_seed, weedings = dcf$weedings_c, weeks_fw = dcf$weeks_fw, soc_10 = dcf$soc_10)
cl6 <- as.integer(factor(paste(dcf$source, dcf$ea_id)))
say("causal forest 2013-2019 with soil and management: ", nrow(dcf), " plots (", sum(dcf$N > 0), " fertilised), ", max(cl6), " EAs")
cf6 <- grf::causal_forest(x6, Y = dcf$yield, W = dcf$N, clusters = cl6, num.trees = cfg$model_ae$cf_trees, seed = cfg$seed)
hv <- c("soil_fair", "soil_poor", "erosion_moderate", "erosion_high", "log_seed", "weedings", "weeks_fw", "soc_10")
ok6 <- stats::complete.cases(x6[, hv])
A6 <- scale(x6[ok6, hv], center = TRUE, scale = FALSE)
blp <- grf::best_linear_projection(cf6, A6, subset = ok6)
blp_t <- tibble::tibble(term = rownames(blp), estimate = blp[, 1], se = blp[, 2], p = blp[, 4]) |>
  dplyr::mutate(low = estimate - 1.96 * se, high = estimate + 1.96 * se, plots = sum(ok6),
                meaning = dplyr::if_else(term == "(Intercept)", "average effect of N (kg grain per kg N) at the sample means",
                                         "change in the effect of N (kg/kg) per unit of the variable (dummies: vs reference)"))
readr::write_csv(blp_t, p(cfg$paths$tables, "RV14g_cf_heterogeneity.csv"))
vi <- tibble::tibble(covariate = colnames(x6), importance = as.numeric(grf::variable_importance(cf6))) |> dplyr::arrange(dplyr::desc(importance))
readr::write_csv(vi, p(cfg$paths$tables, "RV14g_cf_importance.csv"))
print(blp_t, width = 200); print(vi)
say("done: tables/RV14g_cf_heterogeneity.csv, RV14g_cf_importance.csv")
# ------------------------------- END OF SCRIPT --------------------------------
