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
# Writes  tables/RV14_variance_after_covariates.csv, tables/RV14_r2.csv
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
# ------------------------------- END OF SCRIPT --------------------------------
