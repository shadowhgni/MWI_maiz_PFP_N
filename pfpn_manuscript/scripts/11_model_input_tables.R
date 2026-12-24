# ==============================================================================
# 11_model_input_tables.R - one ready-to-fit input table per main model, and a proof that the models can be refitted from it
#                           (owner DH 2026-12-24: "clearly say where are the tables that enter the models")
# ------------------------------------------------------------------------------
# What it does
#   1. Writes one table per main model, exactly the rows and columns the model uses, to interim/model_inputs/ (.rds and .csv).
#   2. Refits each model from that table alone, with the one-line R call given in column `r_line`.
#   3. Compares the refit with the published result table and stops if they differ.
#   The tables hold household IDs and, for two of them, coordinates: they stay on the PC (interim/ is not in git). Share them
#   only with collaborators who may see the survey data.
# Tables    pfp_trend            maize PFP-N of fertilised plots (main trend, Fig. 3 and 4 and Table of trends)
#           ae_plots             fertilised and unfertilised plots (agronomic efficiency, Fig. 8a)
#           ae_soil_classes      the same with the farmer's rating of soil and erosion (Fig. 8b)
#           yield_response       yield, N rate (0 included), rain, seed (response curves, SR6; AE from the spatial model)
#           slope_level          the same plots with the classes of six soil and management factors (Fig. 9a-d)
#           trials_slope_level   trial plots, practice x N with a 0 N plot (Fig. 9e; no household data)
# Reads     interim/controlled_models.rds (03c), analysis_plots.rds (02), survey_covariates.rds (01c), rc_model_choice.rds (03f),
#           CAROB agronomy, SoilGrids SOC; tables C1, H5, RV18b, RV19, RV20 (published results, for the comparison)
# Writes    interim/model_inputs/<table>.rds and .csv (private); tables/MI_model_inputs.csv (index and comparison, no IDs)
# Run       open R in the project root (PFP_N_MWI/), then
#             source("pfpn_manuscript/scripts/11_model_input_tables.R")      (about 2 min; after 03, 03c, 03f, 03x, 03y, 03z)
#           Example of use:  d <- readRDS("pfpn_manuscript/interim/model_inputs/ae_plots.rds")
#                            fixest::feols(yield ~ N_rate0 + log_area + OM_used + seed | region, d[d$wave == 2010, ], cluster = ~ea_w)
# Needs     install.packages(c("dplyr", "readr", "tibble", "yaml", "here", "fixest", "lme4", "sdmTMB", "mgcv", "terra", "WeightIt"))
#           base packages: stats
# ==============================================================================
rm(list = ls())

pkgs <- c("dplyr", "readr", "tibble", "yaml", "here", "fixest", "lme4", "sdmTMB", "mgcv", "terra", "WeightIt")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), ae_sample(), ae_ebal(), ae_feols()
source(here::here("pfpn_manuscript", "scripts", "lib_slope_level.R"))   # slope_level_data(), trial_slope_sets(), complete_places()
cfg <- load_cfg(); p <- function(...) here::here(...); set.seed(cfg$seed)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
int <- function(f) readRDS(p(cfg$paths$interim, f)); pub <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
out <- p(cfg$paths$interim, "model_inputs"); dir.create(out, showWarnings = FALSE)
key <- c("source", "hhid", "plot_id"); idx <- list()

# writes a table and one row of the index; est = refitted value, ref = published value
put <- function(name, d, figure, model, r_line, script, result, quantity, est, ref, tol) {
  if (!is.null(d)) { d <- as.data.frame(d); d[] <- lapply(d, function(z) if (is.array(z)) as.vector(z) else z); saveRDS(d, file.path(out, paste0(name, ".rds"))); readr::write_csv(d, file.path(out, paste0(name, ".csv"))) }
  else d <- readRDS(file.path(out, paste0(name, ".rds")))
  stopifnot(length(est) == 1, length(ref) == 1, is.finite(est), is.finite(ref))
  idx[[length(idx) + 1]] <<- tibble::tibble(table = name, rows = nrow(d), figure = figure, model = model, r_line = r_line, script = script,
    result_table = result, quantity = quantity, published = ref, refitted = est, same = abs(est - ref) <= tol * max(1, abs(ref)))
  say(name, " | ", quantity, ": published ", signif(ref, 5), ", refitted ", signif(est, 5))
}

# ---- 1. PFP-N trend (03c) ---------------------------------------------------------------------------------------------------
m <- int("controlled_models.rds")$m1[["log_pfp tier 1"]]; t1 <- unlist(cfg$covariates$tier1)
d <- as.data.frame(m$data)[, intersect(names(m$data), unique(c(key, "wave", "region", "adm2", "ea_id", "log_pfp", "pfp", "yield", "N_rate", all.vars(stats::formula(m)), "w", "X", "Y")))]
f <- stats::formula(m); g <- sdmTMB::sdmTMB(f, data = d, mesh = sdmTMB::make_mesh(d, c("X", "Y"), cutoff = cfg$climate$model$mesh_cutoff_km), spatial = "on", weights = d$w, family = stats::gaussian())
b <- sdmTMB::tidy(g); b <- b[grepl("^factor\\(wave\\)", b$term), ]; yr <- as.numeric(sub("factor\\(wave\\)", "", b$term))
tr <- 100 * (exp(sum((yr - mean(yr)) * b$estimate) / sum((yr - mean(yr))^2)) - 1)
r <- pub("C1_controlled_trend.csv"); r <- r[r$outcome == "PFP-N" & r$controls == "tier 1" & grepl("sdmTMB", r$model) & r$quantity == "per-year trend", ]
put("pfp_trend", d, "Fig. 3, 4", "PFP-N trend: wave effects, covariates, spatial field",
    paste0("sdmTMB::sdmTMB(", paste(deparse(f), collapse = " "), ", data = d, mesh = sdmTMB::make_mesh(d, c(\"X\", \"Y\"), cutoff = ", cfg$climate$model$mesh_cutoff_km, "), spatial = \"on\", weights = d$w); trend = slope of the wave effects on the year"),
    "03c", "C1_controlled_trend.csv", "trend, % per year", tr, r$pct[1], 1e-3)

# ---- 2. agronomic efficiency (03, 03z) ----------------------------------------------------------------------------------------
cs <- int("analysis_plots.rds") |> dplyr::filter(!panel) |> dplyr::mutate(log_area = log(area_ha), ea_w = paste(source, ea_id), OM_used = dplyr::coalesce(as.logical(OM_used), FALSE))
sv <- int("survey_covariates.rds"); cols <- c(key, "wave", "region", "ea_w", "yield", "N_rate0", "treat", "log_area", "area_ha", "OM_used", "seed")
d <- as.data.frame(ae_sample(cs, sv))[, cols]
est <- stats::coef(fixest::feols(yield ~ N_rate0 + log_area + OM_used + seed | region, d[d$wave == 2010, ], cluster = ~ea_w, notes = FALSE))[["N_rate0"]]
h5 <- pub("H5_agronomic_efficiency.csv")
put("ae_plots", d, "Fig. 8a", "AE-N, regression, per wave", "fixest::feols(yield ~ N_rate0 + log_area + OM_used + seed | region, d[d$wave == 2010, ], cluster = ~ea_w)", "03",
    "H5_agronomic_efficiency.csv", "AE-N 2010, kg grain per kg N", est, h5$estimate[h5$wave == 2010 & h5$model == "unadjusted regression"], 1e-6)
d <- as.data.frame(ae_sample(cs, sv, keep = c("seed", "soil_quality", "erosion"))); d$eros <- ifelse(d$erosion %in% c("none", "low"), "none/low", as.character(d$erosion))
z <- d[!is.na(d$soil_quality) & d$soil_quality == "poor", ]; z$w_ <- ae_ebal(z, pooled = TRUE)$weights
est <- stats::coef(fixest::feols(yield ~ N_rate0 + log_area + OM_used + seed | wave + region, z, weights = ~w_, cluster = ~ea_w, notes = FALSE))[["N_rate0"]]
r <- pub("RV20_ae_by_class.csv")
put("ae_soil_classes", d[, c(cols, "soil_quality", "eros", all.vars(stats::reformulate(ae_terms_base))) |> unique()], "Fig. 8b", "AE-N within a soil class, entropy balancing",
    paste0("z <- d[d$soil_quality %in% \"poor\", ]; w <- WeightIt::weightit(", paste(deparse(stats::reformulate(c(ae_terms_base, "factor(wave)"), "treat")), collapse = " "), ", z, method = \"ebal\", estimand = \"ATT\")$weights; fixest::feols(yield ~ N_rate0 + log_area + OM_used + seed | wave + region, z, weights = w, cluster = ~ea_w)"),
    "03z", "RV20_ae_by_class.csv", "AE-N on poor soil, kg grain per kg N", est, r$ae[r$class == "poor" & r$method == "entropy balancing"], 1e-3)

# ---- 3. yield response to N (03f) ----------------------------------------------------------------------------------------------
rc <- int("rc_model_choice.rds"); d <- as.data.frame(rc$data); d <- d[, intersect(names(d), unique(c(key, "wave", "region", "adm2", "ea_id", "yield", "N", all.vars(rc$gam_formula), "N2", "R2", "NR", "NCV", "X", "Y", "fit", "area_ha")))]
f <- stats::as.formula(paste(deparse(rc$gam_formula), collapse = " ")); g <- mgcv::gam(f, data = d[d$fit, ], method = "REML"); stopifnot(sum(d$fit) == rc$n_fit)
for (k in c("CV", "seed_hybrid")) put("yield_response", if (k == "CV") d, "SR6, Fig. 8a", paste0("yield response to N, chosen model ", rc$id, ", fitted on the fertilised plots (fit = TRUE)"),
  paste0("mgcv::gam(", paste(trimws(deparse(f)), collapse = " "), ", data = d[d$fit, ], method = \"REML\")"), "03f", "interim/rc_model_choice.rds (saved model)", paste("coefficient of", k, "(kg/ha)"),
  stats::coef(g)[[k]], stats::coef(rc$model)[[k]], 1e-3)

# ---- 4. level or slope by class (03x) and trials (03y) ----------------------------------------------------------------------------
cv <- "R + CV + seed_OPV + seed_hybrid + OM_used + log_area + (1 | wave) + (1 | adm2) + (1 | ea_w) + (1 | hh_w)"
d <- slope_level_data(cfg, key); d <- d[stats::complete.cases(d[, c("R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "adm2")]), ]
g <- lme4::lmer(stats::as.formula(paste("yield ~ N * soil +", cv)), d[!is.na(d$soil), ], REML = FALSE, control = lme4::lmerControl(calc.derivs = FALSE, check.conv.singular = "ignore"))
r <- pub("RV18b_slope_level_estimates.csv"); r <- r[r$factor == "farmer soil quality" & r$model == "alone, mixed model" & r$form == "straight line" & grepl("poor", r$class), ]
rl <- paste0("lme4::lmer(yield ~ N * soil + ", cv, ", d, REML = FALSE)"); keepc <- setdiff(names(d), c("lat", "lon"))
put("slope_level", d[, keepc], "Fig. 9a-d", "level and slope by class (model C); soil can be replaced by eros, seedr, weed, early, socc", rl, "03x", "RV18b_slope_level_estimates.csv",
    "gap at 0 N, poor against good soil, kg/ha", lme4::fixef(g)[["soilpoor"]], r$estimate[r$quantity == "gap at 0 N (kg/ha)"], 1e-3)
put("slope_level", NULL, "Fig. 9a-d", "the same", rl, "03x", "RV18b_slope_level_estimates.csv", "slope difference, poor against good soil", lme4::fixef(g)[["N:soilpoor"]], r$estimate[r$quantity == "slope difference"], 1e-3)
S <- trial_slope_sets()
d <- dplyr::bind_rows(lapply(names(S), function(s) { z <- as.data.frame(S[[s]]$d); z$practice <- stats::relevel(factor(z$practice), ref = S[[s]]$ref)
  complete_places(z) |> dplyr::transmute(experiment = s, reference = S[[s]]$ref, place, practice = as.character(practice), N, yield) }))
z <- d[d$experiment == "Gliricidia intercrop", ]; z$practice <- stats::relevel(factor(z$practice), ref = "no Gliricidia")
r <- pub("RV19_trials_slope_level.csv")
put("trials_slope_level", d, "Fig. 9e", "level and slope in trials", "z <- d[d$experiment == \"Gliricidia intercrop\", ]; fixest::feols(yield ~ N * practice | place, z, cluster = ~place)", "03y", "RV19_trials_slope_level.csv",
    "gap at 0 N, with against without Gliricidia, kg/ha", stats::coef(fixest::feols(yield ~ N * relevel(factor(practice), ref = "no Gliricidia") | place, z, cluster = ~place, notes = FALSE))[2] |> unname(),
    r$estimate[r$class == "Gliricidia" & r$quantity == "gap at 0 N (kg/ha)"], 1e-6)

idx <- dplyr::bind_rows(idx); readr::write_csv(idx, p(cfg$paths$tables, "MI_model_inputs.csv"))
if (!all(idx$same)) stop("refit differs from the published result: ", paste(unique(idx$table[!idx$same]), collapse = ", "), call. = FALSE)
say("all ", nrow(idx), " refits give the published numbers; tables in ", out)
# ------------------------------- END OF SCRIPT --------------------------------
