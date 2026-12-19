# ==============================================================================
# 03c_controlled_trend.R - PFP-N trend 2010-2024 controlled for climate, management
#                          and spatial autocorrelation (owner request 2026-12-10, model A)
# ------------------------------------------------------------------------------
# What it does
#   Outcomes y: log PFP-N, log yield, log N rate (log PFP-N = log yield - log N rate).
#   Tier 1 controls (all rounds): clim = main climate index (config climate:
#   main_index, chosen in 01e) and clim^2; gdd = growing degree days planting ->
#   harvest (per 100 degC days); OM_used (organic fertiliser); plant_period
#   (month of planting; half-month is not asked in 2010, so it is a 2013-2024
#   check); seed (local / OPV / hybrid; owner 2026-12-15, was improved = hybrid or OPV);
#   log_seed = log(seed_kg / area_ha) (design D11; owner decision B of 2026-12-19: a rate
#   outside config covariates: seed_rate_flag_kg_ha is set to NA, never capped or
#   imputed, so those plots leave the tier-1 models). Term lists: config covariates: tier1, tier2_extra.
#   Tier 2 controls (2013, 2019, 2024 only): cover_left (crop left in the field
#   before planting, the previous-crop proxy), cultivated_prev (plot cultivated
#   last season), burned (residue or field burned before planting),
#   residue_removed, tillage (ridging / conservation / other), weedings (number of
#   weedings) and weeks_first_weeding (weeks after planting; design D11).
#
#   Model 1 (main inference), sdmTMB with a spatial random field omega(s)
#   (Matern, SPDE mesh, cutoff from config) and IHS cross-section weights:
#       y ~ 0 + factor(wave) + clim + clim^2 + gdd + OM_used + plant_period + seed + omega(s)
#     R: sdmTMB::sdmTMB(y ~ 0 + factor(wave) + ..., data, mesh, spatial = "on", weights = w)
#     Field location (config field_location): district = mean of the district's surveyed
#     EA coordinates, for every round, because 2024 has no EA coordinates (with EA
#     locations the field compared 2024 with other places). Check: EA coordinates,
#     2010-2019 rounds only.
#     Reported: change 2010 -> 2024 (wave contrast) and the per-year trend =
#     least-squares line through the five round effects (a contrast of them), in %.
#     The same model without controls on the same plots shows what the controls change.
#   Model 2 (descriptive map): continuous time with a spatially varying slope,
#     no round fixed effects:
#       y ~ t + controls + omega(s) + zeta(s) * t,   t = (year - 2010) / 10
#     R: sdmTMB::sdmTMB(y ~ t10 + ..., spatial = "on", spatial_varying = ~ 0 + t10)
#     Local slope per year = (b_t + zeta(s)) / 10, mapped on a 0.05 deg grid
#     within svc_map_max_km (config) of a field location.
#   Design checks (fixest, SE clustered by EA): same controls, (a) no district
#     effects, (b) district fixed effects; panel households: y ~ t + controls |
#     household lineage (no spatial field needed: within-household change).
#   Robustness (fixest, per-year trend, controls): rungs L1-L5, S6, S8, EA-located
#     plots only, district-mean climate for every plot, each other climate index,
#     planting half-month instead of month (2013-2024 plots with the half known),
#     no district fixed effects, unweighted.
# Reads   pfpn_manuscript/interim/analysis_plots.rds, survey_covariates.rds (01c),
#         climate_covariates.rds (01d); pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds
# Writes  pfpn_manuscript/tables/C1_controlled_trend.csv     per-year and 2010->2024 change
#         pfpn_manuscript/tables/C2_wave_effects.csv          round effects vs 2010 (figure)
#         pfpn_manuscript/tables/C3_covariate_effects.csv     control coefficients
#         pfpn_manuscript/tables/C4_spatial_parameters.csv    range, field SD, mesh
#         pfpn_manuscript/tables/C5_robustness_controlled.csv
#         pfpn_manuscript/tables/C6_svc_slope_summary.csv     Model 2 map summary
#         pfpn_manuscript/tables/C0_sample_controlled.csv     plots per round and tier
#         pfpn_manuscript/tables/C0b_seed_drops.csv           L4 plots lost per round: unknown seed / seed out of range / other control
#         pfpn_manuscript/interim/controlled_models.rds, svc_grid.rds (internal)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03c_controlled_trend.R")   (~10-25 min on a PC)
# Needs   install.packages(c("sdmTMB", "fmesher", "fixest", "terra", "dplyr", "tidyr",
#           "yaml", "here", "readr", "tibble", "purrr"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("sdmTMB", "fmesher", "fixest", "terra", "dplyr", "tidyr", "yaml", "here", "readr", "tibble", "purrr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

cfg <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
p   <- function(...) here::here(...)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03c_controlled] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "03c_controlled_trend.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
set.seed(cfg$seed)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # seed_rate_clean()
t0 <- Sys.time()
key <- c("source", "hhid", "plot_id")
idx <- cfg$climate$main_index
if (is.null(idx)) stop("climate: main_index is not set in config.yml (run 01e first)")
pct <- function(x) 100 * (exp(x) - 1)

# ---- data -------------------------------------------------------------------------------------
a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
cl <- readRDS(p(cfg$paths$interim, "climate_covariates.rds"))
cl_idx <- grep("^(spi|spei|anom)_", names(cl), value = TRUE)
# location used for the spatial field: EA coordinates; otherwise mean of the district's EA coordinates
ea <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon))
dist_xy <- ea |> dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
d <- a |>
  dplyr::left_join(sv |> dplyr::select(dplyr::all_of(key), plant_period, plant_half, improved, seed, seed_kg, weedings, weeks_first_weeding, cover_left, cultivated_prev, residue_fate, burned, tillage),
                   by = key, relationship = "one-to-one") |>
  dplyr::left_join(cl |> dplyr::select(dplyr::all_of(key), season, season_imputed, clim_loc, gdd, dplyr::all_of(cl_idx)),
                   by = key, relationship = "one-to-one") |>
  dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(t = wave - 2010, t10 = t / 10,
                log_yield = log(yield), log_nrate = log(N_rate),
                ea_w = paste(source, ea_id),
                OM_used = dplyr::coalesce(as.logical(OM_used), FALSE),
                clim = .data[[idx]], clim2 = clim^2, gdd_100 = gdd / 100,
                plant_period = factor(plant_period),
                residue_removed = residue_fate %in% "removed",
                tillage = factor(tillage, levels = c("ridging", "conservation", "other")),
                ea_lat = dplyr::if_else(clim_loc == "EA", lat, dlat),
                ea_lon = dplyr::if_else(clim_loc == "EA", lon, dlon))
# seed rate (owner decision B, 2026-12-19): area_ha must be > 0 for every L4 plot (stops otherwise);
# rates outside cfg covariates: seed_rate_flag_kg_ha become NA (never capped or imputed)
a_ok <- !is.na(d$area_ha) & d$area_ha > 0
if (any(d$L4 %in% TRUE & !a_ok)) stop("area_ha is missing or not > 0 for ", sum(d$L4 %in% TRUE & !a_ok), " L4 plots: seed rate cannot be computed", call. = FALSE)
d$seed_rate <- NA_real_
d$seed_rate[a_ok] <- seed_rate_clean(d$seed_kg[a_ok], d$area_ha[a_ok], unlist(cfg$covariates$seed_rate_flag_kg_ha))
d$log_seed <- log(d$seed_rate)
to_km <- function(lon, lat) {
  ok <- !is.na(lon) & !is.na(lat); out <- matrix(NA_real_, length(lon), 2)
  v <- terra::project(terra::vect(cbind(lon[ok], lat[ok]), crs = "EPSG:4326"), cfg$climate$model$crs)
  out[ok, ] <- as.matrix(terra::crds(v)) / 1000; out
}
k_d <- to_km(d$dlon, d$dlat); k_e <- to_km(d$ea_lon, d$ea_lat)
# spatial-field location (config climate: model: field_location): district for all rounds (main), EA where known (check)
fl <- cfg$climate$model$field_location
d$X <- if (fl == "district") k_d[, 1] else k_e[, 1]; d$Y <- if (fl == "district") k_d[, 2] else k_e[, 2]
d$X_ea <- k_e[, 1]; d$Y_ea <- k_e[, 2]

t1 <- unlist(cfg$covariates$tier1)                       # model terms from config.yml
t2 <- c(t1, unlist(cfg$covariates$tier2_extra))
stopifnot(all(c(t2, "X", "Y") %in% names(d)))
rhs1 <- paste(t1, collapse = " + "); rhs2 <- paste(t2, collapse = " + ")
cc1 <- function(x) x |> dplyr::filter(dplyr::if_all(dplyr::all_of(c(t1, "X", "Y")), ~ !is.na(.x)))
cs <- d |> dplyr::filter(!panel, L4) ; pn <- d |> dplyr::filter(panel, L4)
cs1 <- cc1(cs) |> dplyr::mutate(w = w_cs / mean(w_cs))
pn1 <- cc1(pn) |> dplyr::filter(!is.na(w_panel))
cs2 <- cs1 |> dplyr::filter(wave %in% cfg$covariates$residue_rounds) |>
  dplyr::filter(dplyr::if_all(dplyr::all_of(t2), ~ !is.na(.x))) |> dplyr::mutate(w = w_cs / mean(w_cs))
samp <- dplyr::bind_rows(
  cs |> dplyr::count(wave, name = "plots") |> dplyr::mutate(sample = "main sample L4, cross-sections"),
  cs1 |> dplyr::count(wave, name = "plots") |> dplyr::mutate(sample = "tier 1 controls complete"),
  cs2 |> dplyr::count(wave, name = "plots") |> dplyr::mutate(sample = "tier 2 controls complete (2013, 2019, 2024)"),
  pn1 |> dplyr::count(wave, name = "plots") |> dplyr::mutate(sample = "panel, tier 1 complete"))
tab(samp, "C0_sample_controlled")
# plots lost from the tier-1 models, per wave, split: seed not known (seed_kg NA) / seed rate out of range (set NA, decision B) /
# another tier-1 control missing (only counted when the seed rate is fine)
seed_state <- function(x) dplyr::case_when(is.na(x$seed_kg) ~ "unknown_seed", is.na(x$seed_rate) ~ "seed_out_of_range", .default = "seed_ok")
lost_all <- cs |> dplyr::anti_join(cs1, by = key) |> dplyr::mutate(why = seed_state(dplyr::pick(dplyr::everything())))
sd_tab <- cs |> dplyr::mutate(why = seed_state(dplyr::pick(dplyr::everything()))) |>
  dplyr::summarise(L4_plots = dplyr::n(), dropped_unknown_seed = sum(why == "unknown_seed"), dropped_seed_out_of_range = sum(why == "seed_out_of_range"),
                   .by = wave) |>
  dplyr::left_join(lost_all |> dplyr::summarise(dropped_other_controls = sum(why == "seed_ok"), dropped_any = dplyr::n(), .by = wave), by = "wave", relationship = "one-to-one") |>
  dplyr::mutate(dplyr::across(c(dropped_other_controls, dropped_any), ~ dplyr::coalesce(.x, 0L)),
                tier1_plots = L4_plots - dropped_any, pct_seed_known = 100 * (1 - dropped_unknown_seed / L4_plots)) |>
  dplyr::arrange(wave)
tab(sd_tab, "C0b_seed_drops")
for (i in seq_len(nrow(sd_tab))) log_err("tier1_complete_case", sd_tab$wave[i],
  paste0(sd_tab$dropped_any[i], " of ", sd_tab$L4_plots[i], " L4 plots out of the tier-1 models: ", sd_tab$dropped_unknown_seed[i], " unknown seed (seed_kg NA), ",
         sd_tab$dropped_seed_out_of_range[i], " seed rate outside [", paste(unlist(cfg$covariates$seed_rate_flag_kg_ha), collapse = ", "),
         "] kg/ha (set NA, decision B 2026-12-19), ", sd_tab$dropped_other_controls[i],
         " other controls (planting date, location; counted only when the seed rate is fine); uncontrolled shown on the same plots"))
say("tier 1: ", nrow(cs1), " of ", nrow(cs), " L4 cross-section plots; tier 2: ", nrow(cs2), "; panel: ", nrow(pn1))

# ---- helpers: contrasts of round effects ---------------------------------------------------------
# b, V: effects of each round (first = reference 0 allowed); yrs: the round years
contr <- function(b, V, yrs, label) {
  cy <- (yrs - mean(yrs)) / sum((yrs - mean(yrs))^2)            # OLS slope weights through round effects
  cn <- c(-1, rep(0, length(yrs) - 2), 1)                         # last minus first round
  one <- function(cv, q) { e <- sum(cv * b); s <- sqrt(as.numeric(t(cv) %*% V %*% cv))
    tibble::tibble(quantity = q, estimate = e, se = s, ci_low = e - 1.96 * s, ci_high = e + 1.96 * s) }
  dplyr::bind_rows(one(cy, "per-year trend"), one(cn, sprintf("change %d to %d", yrs[1], yrs[length(yrs)]))) |>
    dplyr::mutate(model = label, pct = pct(estimate), pct_low = pct(ci_low), pct_high = pct(ci_high))
}
wave_b_sdm <- function(m) {
  V <- stats::vcov(m); nm <- grep("^factor\\(wave\\)", colnames(V), value = TRUE)
  b <- sdmTMB::tidy(m)$estimate[match(nm, sdmTMB::tidy(m)$term)]
  list(b = b, V = V[nm, nm], yrs = as.integer(sub("factor\\(wave\\)", "", nm)))
}
wave_b_fx <- function(m, yrs) {           # fixest, factor wave_f with first round as reference: pad reference with 0
  nm <- paste0("wave_f", yrs[-1]); b <- c(0, stats::coef(m)[nm]); V0 <- stats::vcov(m)[nm, nm]
  V <- matrix(0, length(yrs), length(yrs)); V[-1, -1] <- V0
  list(b = b, V = V, yrs = yrs)
}
verdict <- function(lo, hi) dplyr::case_when(hi < 0 ~ "decline", lo > 0 ~ "increase", .default = "no significant trend")

# ---- Model 1: sdmTMB, round fixed effects + spatial field --------------------------------------------
outs <- c(log_pfp = "PFP-N", log_yield = "Yield", log_nrate = "N rate")
fit_sdm <- function(dat, y, rhs, sample_lab = "tier 1 sample") {
  mesh <- sdmTMB::make_mesh(dat, c("X", "Y"), cutoff = cfg$climate$model$mesh_cutoff_km)
  f <- stats::as.formula(paste(y, "~ 0 + factor(wave)", if (nchar(rhs)) paste("+", rhs) else ""))
  m <- sdmTMB::sdmTMB(f, data = dat, mesh = mesh, spatial = "on", weights = dat$w, family = stats::gaussian())
  chk <- tryCatch(sdmTMB::sanity(m, silent = TRUE)$all_ok, error = function(e) FALSE)
  if (!isTRUE(chk)) log_err("sdmTMB_sanity", paste(y, if (nchar(rhs)) "controlled" else "uncontrolled", sample_lab), "sanity() not all ok: estimates of this fit are not used in the text")
  attr(m, "sanity_ok") <- chk
  m
}
m1 <- list(); res <- list(); wfx <- list()
for (y in names(outs)) for (spec in c("uncontrolled", "tier 1")) {
  rhs <- if (spec == "uncontrolled") "" else rhs1
  m <- fit_sdm(cs1, y, rhs); m1[[paste(y, spec)]] <- m
  wb <- wave_b_sdm(m)
  # effects relative to the first round: bd = L b, Vd = L V L'
  L <- rbind(0, cbind(-1, diag(length(wb$b) - 1))); Vd <- L %*% wb$V %*% t(L); bd <- as.numeric(L %*% wb$b)
  res[[length(res) + 1]] <- contr(bd, Vd, wb$yrs, "Model 1 sdmTMB, spatial field") |>
    dplyr::mutate(outcome = outs[[y]], controls = spec, plots = nrow(cs1), sanity_ok = attr(m, "sanity_ok"))
  wfx[[length(wfx) + 1]] <- tibble::tibble(outcome = outs[[y]], controls = spec, model = "Model 1 sdmTMB", wave = wb$yrs,
                                           estimate = bd, se = sqrt(diag(Vd)), ci_low = bd - 1.96 * sqrt(diag(Vd)), ci_high = bd + 1.96 * sqrt(diag(Vd)))
  say("Model 1 ", y, " ", spec, " done (sanity ", attr(m, "sanity_ok"), ")")
}
# same plots, tier 1 without log_seed (what the seed rate changes; D11)
rhs1_nols <- paste(setdiff(t1, "log_seed"), collapse = " + ")
m <- fit_sdm(cs1, "log_pfp", rhs1_nols, "tier 1 without log_seed, same plots")
wb <- wave_b_sdm(m); L <- rbind(0, cbind(-1, diag(length(wb$b) - 1))); Vd <- L %*% wb$V %*% t(L); bd <- as.numeric(L %*% wb$b)
res[[length(res) + 1]] <- contr(bd, Vd, wb$yrs, "Model 1 sdmTMB, spatial field") |>
  dplyr::mutate(outcome = "PFP-N", controls = "tier 1 without log_seed (same plots)", plots = nrow(cs1), sanity_ok = attr(m, "sanity_ok"))
say("Model 1 PFP-N tier 1 without log_seed (same plots) done")
# tier 2 (2013, 2019, 2024)
for (y in names(outs)) for (spec in c("uncontrolled", "tier 2")) {
  rhs <- if (spec == "uncontrolled") "" else rhs2
  m <- fit_sdm(cs2, y, rhs, "tier 2 sample (2013-2024)"); m1[[paste(y, spec, "(2013-2024 rounds)")]] <- m
  wb <- wave_b_sdm(m)
  L <- rbind(0, cbind(-1, diag(length(wb$b) - 1))); Vd <- L %*% wb$V %*% t(L); bd <- wb$b - wb$b[1]
  res[[length(res) + 1]] <- contr(bd, Vd, wb$yrs, "Model 1 sdmTMB, spatial field") |>
    dplyr::mutate(outcome = outs[[y]], controls = paste(spec, "(2013-2024 rounds)"), plots = nrow(cs2), sanity_ok = attr(m, "sanity_ok"))
  wfx[[length(wfx) + 1]] <- tibble::tibble(outcome = outs[[y]], controls = paste(spec, "(2013-2024 rounds)"), model = "Model 1 sdmTMB", wave = wb$yrs,
                                           estimate = bd, se = sqrt(diag(Vd)), ci_low = bd - 1.96 * sqrt(diag(Vd)), ci_high = bd + 1.96 * sqrt(diag(Vd)))
  say("Model 1 tier 2 ", y, " ", spec, " done")
}
# check: spatial field on EA coordinates, rounds with EA coordinates only (2010-2019), PFP-N
cs_ea <- cs1 |> dplyr::filter(clim_loc == "EA") |> dplyr::mutate(X = X_ea, Y = Y_ea, w = w_cs / mean(w_cs))
for (spec in c("uncontrolled", "tier 1")) {
  m <- fit_sdm(cs_ea, "log_pfp", if (spec == "uncontrolled") "" else rhs1, "EA field check (2010-2019)"); m1[[paste("log_pfp", spec, "(EA field, 2010-2019)")]] <- m
  wb <- wave_b_sdm(m)
  L <- rbind(0, cbind(-1, diag(length(wb$b) - 1))); Vd <- L %*% wb$V %*% t(L); bd <- as.numeric(L %*% wb$b)
  res[[length(res) + 1]] <- contr(bd, Vd, wb$yrs, "Model 1 sdmTMB, spatial field on EA coordinates") |>
    dplyr::mutate(outcome = "PFP-N", controls = paste(spec, "(2010-2019 rounds, EA located)"), plots = nrow(cs_ea), sanity_ok = attr(m, "sanity_ok"))
  say("Model 1 EA-field check ", spec, " done")
}
# same plots (2010-2019, EA located) with the field at district locations, as in the main model (owner comment C69,
# 2026-12-15): isolates the effect of the field location from the effect of dropping 2024
cs_ead <- cs1 |> dplyr::filter(clim_loc == "EA") |> dplyr::mutate(w = w_cs / mean(w_cs))
for (spec in c("uncontrolled", "tier 1")) {
  m <- fit_sdm(cs_ead, "log_pfp", if (spec == "uncontrolled") "" else rhs1, "district field, EA-located plots (2010-2019)")
  wb <- wave_b_sdm(m)
  L <- rbind(0, cbind(-1, diag(length(wb$b) - 1))); Vd <- L %*% wb$V %*% t(L); bd <- as.numeric(L %*% wb$b)
  res[[length(res) + 1]] <- contr(bd, Vd, wb$yrs, "Model 1 sdmTMB, spatial field on district locations") |>
    dplyr::mutate(outcome = "PFP-N", controls = paste(spec, "(2010-2019 rounds, EA located)"), plots = nrow(cs_ead), sanity_ok = attr(m, "sanity_ok"))
  say("Model 1 district-field check on EA-located plots ", spec, " done")
}
# covariate effects and spatial parameters
cov_tab <- purrr::imap(m1, function(m, k) sdmTMB::tidy(m, conf.int = TRUE) |> dplyr::filter(!grepl("^factor\\(wave\\)", term)) |>
                         dplyr::mutate(fit = k)) |> dplyr::bind_rows()
tab(cov_tab, "C3_covariate_effects")
sp_tab <- purrr::imap(m1, function(m, k) sdmTMB::tidy(m, effects = "ran_pars", conf.int = TRUE) |>
                        dplyr::mutate(fit = k, mesh_nodes = m$spde$n_s, plots = nrow(m$data))) |> dplyr::bind_rows()
tab(sp_tab, "C4_spatial_parameters")

# ---- design checks: fixest ----------------------------------------------------------------------------
fx_lin <- function(dat, y, rhs, fe = NULL, wv = "w_cs", cl = ~ea_w) {
  f <- stats::as.formula(paste(y, "~ t", if (nchar(rhs)) paste("+", rhs) else "", if (!is.null(fe)) paste("|", fe) else ""))
  m <- fixest::feols(f, dat, weights = stats::as.formula(paste0("~", wv)), cluster = cl, notes = FALSE)
  ct <- fixest::coeftable(m)["t", ]
  tibble::tibble(quantity = "per-year trend", estimate = ct[1], se = ct[2], ci_low = ct[1] - 1.96 * ct[2], ci_high = ct[1] + 1.96 * ct[2], plots = stats::nobs(m))
}
fx_wave <- function(dat, y, rhs, fe = NULL) {
  yrs <- sort(unique(dat$wave))
  dat$wave_f <- factor(dat$wave, levels = yrs)
  f <- stats::as.formula(paste(y, "~ wave_f", if (nchar(rhs)) paste("+", rhs) else "", if (!is.null(fe)) paste("|", fe) else ""))
  m <- fixest::feols(f, dat, weights = ~w_cs, cluster = ~ea_w, notes = FALSE)
  wb <- wave_b_fx(m, yrs); list(m = m, wb = wb)
}
for (y in names(outs)) for (spec in c("uncontrolled", "tier 1")) for (fe in list(NULL, "adm2")) {
  rhs <- if (spec == "uncontrolled") "" else rhs1
  lab <- paste0("fixest", if (is.null(fe)) ", no district effects" else ", district fixed effects")
  fw <- fx_wave(cs1, y, rhs, fe)
  res[[length(res) + 1]] <- contr(fw$wb$b, fw$wb$V, fw$wb$yrs, lab) |> dplyr::mutate(outcome = outs[[y]], controls = spec, plots = stats::nobs(fw$m))
  wfx[[length(wfx) + 1]] <- tibble::tibble(outcome = outs[[y]], controls = spec, model = lab, wave = fw$wb$yrs, estimate = fw$wb$b,
                                           se = sqrt(diag(fw$wb$V)), ci_low = fw$wb$b - 1.96 * sqrt(diag(fw$wb$V)), ci_high = fw$wb$b + 1.96 * sqrt(diag(fw$wb$V)))
  # linear time as a continuous regressor (direct per-year slope)
  res[[length(res) + 1]] <- fx_lin(cs1, y, rhs, fe) |> dplyr::mutate(model = paste(lab, "(continuous year)"), outcome = outs[[y]], controls = spec)
  # panel households
  if (is.null(fe)) res[[length(res) + 1]] <- fx_lin(pn1, y, rhs, "panel_case_id", "w_panel", ~panel_case_id) |>
    dplyr::mutate(model = "fixest panel, household fixed effects (continuous year)", outcome = outs[[y]], controls = spec)
}
for (y in names(outs)) for (spec in c("uncontrolled", "tier 2")) {
  rhs <- if (spec == "uncontrolled") "" else rhs2
  fw <- fx_wave(cs2, y, rhs, "adm2")
  res[[length(res) + 1]] <- contr(fw$wb$b, fw$wb$V, fw$wb$yrs, "fixest, district fixed effects") |>
    dplyr::mutate(outcome = outs[[y]], controls = paste(spec, "(2013-2024 rounds)"), plots = stats::nobs(fw$m))
}
say("fixest design checks done")

# ---- Model 2: spatially varying slope (map) -------------------------------------------------------------
mesh2 <- sdmTMB::make_mesh(cs1, c("X", "Y"), cutoff = cfg$climate$model$mesh_cutoff_km)
m2 <- sdmTMB::sdmTMB(stats::as.formula(paste("log_pfp ~ t10 +", rhs1)), data = cs1, mesh = mesh2, spatial = "on",
                     spatial_varying = ~ 0 + t10, weights = cs1$w, family = stats::gaussian())
ok2 <- tryCatch(sdmTMB::sanity(m2, silent = TRUE)$all_ok, error = function(e) FALSE)
if (!isTRUE(ok2)) log_err("sdmTMB_sanity", "Model 2 svc", "sanity() not all ok")
b_t <- sdmTMB::tidy(m2, conf.int = TRUE) |> dplyr::filter(term == "t10")
res[[length(res) + 1]] <- tibble::tibble(quantity = "per-year trend (mean of local slopes)", estimate = b_t$estimate / 10, se = b_t$std.error / 10,
                                         ci_low = b_t$conf.low / 10, ci_high = b_t$conf.high / 10, model = "Model 2 sdmTMB, spatially varying slope",
                                         outcome = "PFP-N", controls = "tier 1", plots = nrow(cs1), sanity_ok = ok2)
mw <- terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds")))
g <- terra::rast(terra::ext(mw), resolution = 0.05, crs = "EPSG:4326")
gp <- terra::as.data.frame(terra::mask(terra::init(g, 1), mw), xy = TRUE)[, c("x", "y")]
gxy <- terra::crds(terra::project(terra::vect(as.matrix(gp), crs = "EPSG:4326"), cfg$climate$model$crs), df = TRUE) / 1000
loc <- unique(cs1[, c("X", "Y")])
nn <- vapply(seq_len(nrow(gxy)), function(i) min(sqrt((loc$X - gxy$x[i])^2 + (loc$Y - gxy$y[i])^2)), numeric(1))
keep <- nn <= cfg$climate$model$svc_map_max_km
nd <- tibble::tibble(lon = gp$x[keep], lat = gp$y[keep], X = gxy$x[keep], Y = gxy$y[keep], t10 = 0,
                     clim = 0, clim2 = 0, log_seed = mean(cs1$log_seed), gdd_100 = mean(cs1$gdd_100), OM_used = FALSE, improved = FALSE, seed = factor("local", levels = levels(cs1$seed)),
                     plant_period = factor(names(which.max(table(cs1$plant_period))), levels = levels(cs1$plant_period)))
pr <- stats::predict(m2, newdata = nd)
zcol <- grep("^zeta_s", names(pr), value = TRUE)[1]
svc <- nd |> dplyr::mutate(slope_year = (b_t$estimate + pr[[zcol]]) / 10, pct_year = pct(slope_year))
saveRDS(svc |> dplyr::select(lon, lat, slope_year, pct_year), p(cfg$paths$interim, "svc_grid.rds"))
svc_sum <- tibble::tibble(grid_cells = nrow(svc), median_pct_year = stats::median(svc$pct_year),
                          p10_pct_year = stats::quantile(svc$pct_year, .1), p90_pct_year = stats::quantile(svc$pct_year, .9),
                          share_cells_negative = mean(svc$slope_year < 0), sd_zeta_per_year = sdmTMB::tidy(m2, effects = "ran_pars") |>
                            dplyr::filter(term == "sigma_Z") |> dplyr::pull(estimate) / 10, sanity_ok = ok2)
tab(svc_sum, "C6_svc_slope_summary")
say("Model 2 done: median local trend ", round(svc_sum$median_pct_year, 2), " %/yr")

# ---- robustness with controls (fixest, district FE, per-year trend, PFP-N) ------------------------------------
rob <- list()
add_rob <- function(dat, yv, label, rhs = rhs1, wv = "w_cs", fe = "adm2", cl = ~ea_w) {
  dat <- dat |> dplyr::mutate(.y = log(.data[[yv]])) |> dplyr::filter(is.finite(.y), !is.na(.data[[wv]]))
  for (spec in c("uncontrolled", "tier 1")) {
    r <- tryCatch(fx_lin(dat, ".y", if (spec == "uncontrolled") "" else rhs, fe, wv, cl), error = function(e) { log_err("robustness", label, conditionMessage(e)); NULL })
    if (!is.null(r)) rob[[length(rob) + 1]] <<- r |> dplyr::mutate(check = label, controls = spec)
  }
}
dl <- d |> dplyr::filter(!panel) |> cc1()
rung <- c(L1 = "pfp_L1", L2 = "pfp_L2", L3 = "pfp", L4 = "pfp", L5 = "pfp")
for (r in names(rung)) add_rob(dl |> dplyr::filter(.data[[r]] %in% TRUE), rung[[r]], paste("rung", r, if (r == "L4") "(main)" else ""))
add_rob(cs1, "pfp", "tier 1 without log_seed (same plots)", rhs = rhs1_nols)
add_rob(cs1 |> dplyr::filter(!flag_unshelled), "pfp", "S6 unshelled harvests dropped")
add_rob(cs1 |> dplyr::filter(!(flag_unshelled & unit_group %in% "ox-cart")), "pfp", "S8 unshelled ox-cart harvests dropped")
add_rob(cs1 |> dplyr::filter(clim_loc == "EA"), "pfp", "plots with EA coordinates only (no 2024)")
# half-month of planting instead of month: only 2013-2024 plots whose half is known (2010 never asks it)
dh <- cs1 |> dplyr::filter(wave >= 2013, !is.na(plant_half)) |> dplyr::mutate(plant_half = factor(plant_half))
add_rob(dh, "pfp", "planting month, 2013-2024 plots with half-month known")
add_rob(dh, "pfp", "planting half-month, 2013-2024 plots with half-month known", rhs = sub("plant_period", "plant_half", rhs1, fixed = TRUE))
# owner's requested half-month control on all rounds: half where known, else "<month>_half_unknown" (all 2010 plots and later plots with no valid half)
du <- cs1 |> dplyr::mutate(plant_half_u = factor(ifelse(is.na(plant_half), paste0(as.character(plant_period), "_half_unknown"), plant_half)))
add_rob(du, "pfp", "planting half-month, half unknown as own level (all rounds)", rhs = sub("plant_period", "plant_half_u", rhs1, fixed = TRUE))
dm <- cs1 |> dplyr::mutate(clim = stats::ave(clim, adm2, season, FUN = mean), clim2 = clim^2)
add_rob(dm, "pfp", "district-mean climate for every plot")
add_rob(cs1, "pfp", "no district fixed effects", fe = NULL)
add_rob(cs1 |> dplyr::mutate(w_one = 1), "pfp", "unweighted", wv = "w_one")
for (ix in cfg$climate$robust_indices) {
  di <- cs1 |> dplyr::mutate(clim = .data[[ix]], clim2 = clim^2) |> dplyr::filter(!is.na(clim))
  add_rob(di, "pfp", paste("climate index", ix))
}
rob <- dplyr::bind_rows(rob) |> dplyr::mutate(pct = pct(estimate), pct_low = pct(ci_low), pct_high = pct(ci_high), verdict = verdict(ci_low, ci_high))
tab(rob, "C5_robustness_controlled")
say("robustness done: ", paste(names(table(rob$verdict)), table(rob$verdict), collapse = "; "))

res <- dplyr::bind_rows(res) |> dplyr::mutate(verdict = verdict(ci_low, ci_high), pct = pct(estimate), pct_low = pct(ci_low), pct_high = pct(ci_high)) |>
  dplyr::relocate(outcome, controls, model, quantity)
tab(res, "C1_controlled_trend")
tab(dplyr::bind_rows(wfx) |> dplyr::mutate(pct = pct(estimate), pct_low = pct(ci_low), pct_high = pct(ci_high)), "C2_wave_effects")
saveRDS(list(m1 = m1, m2 = m2), p(cfg$paths$interim, "controlled_models.rds"))
print(as.data.frame(res |> dplyr::filter(outcome == "PFP-N") |> dplyr::select(controls, model, quantity, pct, pct_low, pct_high, plots)))
say("all done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")

# ------------------------------- END OF SCRIPT --------------------------------
