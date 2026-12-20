# =============================================================================
# 03h_review_checks.R - analyses asked for in the owner's comments on draft
# 2026-12-14_09h (comment numbers are those of the Word file)
# -----------------------------------------------------------------------------
# What it does (one table per check, no IDs or coordinates of households):
#   RV1 (comment 80)  medians of N rate, yield and PFP-N per round with 95%
#       bootstrap intervals (EAs resampled within round), and geometric means.
#       Same plots as the national medians of Fig. 2 (L4 cross-sections with
#       a location).
#   RV2 (comment 87)  growing degree days (GDD): how much it varies, how much of
#       it is explained by round, district and planting month (GDD is built
#       from the planting month or half-month and the harvest month, so its
#       ends are known to about +/-15 days), and the controlled trend with and
#       without GDD (sdmTMB Model 1 of 03c: same plots, and the larger sample
#       that is complete without GDD).
#   RV3 (comments 95, 123)  uncertainty of the local time slopes of Fig. 4a:
#       500 draws of the spatial slope field of Model 2 (03c) plus the mean
#       slope; per grid cell the 95% interval, and the mean slope of each
#       region (North, Central, South) with the differences between regions.
#   RV4 (comment 97)  order of the robustness ladder: the four decisions that
#       separate L1 from L5 (H harvest conversion, M measurement corrections
#       and N window, S sole maize, F flagged plots and outliers dropped) are
#       applied in every one of the 24 orders; the trend of all 16 subsets,
#       each order's path, and each decision's average effect over all orders
#       (Shapley value) with its smallest and largest effect.
#   RV5 (comment 98)  grain-to-cob ratio in Malawi farmers' fields from the
#       EiA 2022/23 crop cuts (5 cobs per quadrant: weight of the cobs and of
#       their grain after shelling, both fresh at harvest).
#   RV6 (comment 118) approximate AE in El Nino rounds (2016, 2024) against
#       the other rounds, and an inverse-variance trend across rounds.
#   RV7 (comments 100, 124) PFP-N of the national surveys and of the crop-cut surveys (EiA + AIDI;
#       survey column) within +/-15% of N rates: on a 5 kg grid (lines) and at the rates
#       tested in trials (points aligned with the trials) for Fig. 7b.
#   RV8 (owner, 16h)  year at which the straight line through the published
#       series reaches zero response, with and without the earliest studies.
# Reads:  interim/analysis_plots.rds, interim/survey_covariates.rds,
#         interim/climate_covariates.rds, interim/controlled_models.rds,
#         interim/svc_grid.rds, pfpn_compiled/pfpn_unified.rds, interim/aidi_crop_cuts.rds (01h),
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds,
#         tables/H5_agronomic_efficiency.csv, tables/R4_pfp_by_n_rate.csv,
#         the EiA workbook (config review: eia_survey_xlsx, outside the project)
# Writes: tables/RV8_stoten_line_zero.csv, tables/RV1_median_ci_by_round.csv, RV2_gdd_variation.csv, RV2_controls_missing.csv,
#         RV2_gdd_models.csv, RV3_svc_regions.csv, RV4_ladder_subsets.csv,
#         RV4_ladder_orders.csv, RV4_ladder_shapley.csv,
#         RV5_shelling_eia_malawi.csv, RV6_ae_drought.csv, RV7_pfp_windows.csv;
#         interim/svc_grid_ci.rds (grid cells with intervals, for Fig. 4a and SR7)
# Run:    open R in the project folder (PFP_N_MWI), then
#         source("pfpn_manuscript/scripts/03h_review_checks.R")
#         takes about 10 minutes (three sdmTMB fits and 500 slope draws).
# Needs:  install.packages(c("sdmTMB", "fixest", "terra", "dplyr", "tidyr",
#         "readr", "readxl", "tibble", "purrr", "yaml", "here"))
#         base packages: stats, utils. Runs 02, 03, 03c, 03e first.
#         The EiA workbook must be reachable (OneDrive synced); if it is not,
#         RV5 is skipped loudly (logs/errors.csv) and the rest still runs.
# =============================================================================

rm(list = ls())

pkgs <- c("sdmTMB", "fixest", "terra", "dplyr", "tidyr", "readr", "readxl", "tibble", "purrr", "yaml", "here")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
rv  <- cfg$review
p   <- function(...) here::here(...)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03h_review] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "03h_review_checks.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
set.seed(cfg$seed)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # seed_rate_clean(), add_log_seed(), seed_drop_counts()
t0 <- Sys.time()
el <- function() round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
pct <- function(x) 100 * (exp(x) - 1)
key <- c("source", "hhid", "plot_id")

a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |>
  dplyr::mutate(year_t = wave - 2010, ea_w = paste(source, ea_id))

# ---- RV1 medians per round with bootstrap intervals (comment 80) ----------------------------------------
m <- a |> dplyr::filter(L4, !panel, !is.na(lat), !is.na(lon))
vars <- c(N_rate = "N rate (kg N/ha)", yield = "yield (kg/ha)", pfp = "PFP-N (kg/kg)")
rv1 <- purrr::map(sort(unique(m$wave)), function(w) {
  x <- m[m$wave == w, ]; eas <- unique(x$ea_w); idx <- split(seq_len(nrow(x)), x$ea_w)
  B <- vapply(seq_len(rv$boot_B), function(b) {
    take <- unlist(idx[sample(eas, length(eas), replace = TRUE)], use.names = FALSE)
    c(vapply(names(vars), function(v) stats::median(x[[v]][take]), 0), vapply(names(vars), function(v) exp(mean(log(x[[v]][take]))), 0))
  }, numeric(2 * length(vars)))
  purrr::map(seq_along(vars), function(j) tibble::tibble(
    wave = w, variable = vars[[j]], plots = nrow(x), eas = length(eas),
    median = stats::median(x[[names(vars)[j]]]), median_low = stats::quantile(B[j, ], .025), median_high = stats::quantile(B[j, ], .975),
    gmean = exp(mean(log(x[[names(vars)[j]]]))), gmean_low = stats::quantile(B[j + length(vars), ], .025), gmean_high = stats::quantile(B[j + length(vars), ], .975),
    pct_plots_at_median = 100 * mean(abs(x[[names(vars)[j]]] - stats::median(x[[names(vars)[j]]])) < 1e-9))) |> dplyr::bind_rows()
}) |> dplyr::bind_rows()
tab(rv1, "RV1_median_ci_by_round")
say("RV1 done (", rv$boot_B, " bootstrap replicates per round); elapsed ", el(), " min")

# ---- data of the controlled models (as in 03c) ------------------------------------------------------------
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
cl <- readRDS(p(cfg$paths$interim, "climate_covariates.rds"))
idx <- cfg$climate$main_index
ea <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon))
dist_xy <- ea |> dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
d <- a |>
  dplyr::left_join(sv |> dplyr::select(dplyr::all_of(key), plant_period, improved, seed, seed_kg), by = key, relationship = "one-to-one") |>
  dplyr::left_join(cl |> dplyr::select(dplyr::all_of(key), clim_loc, gdd, dplyr::all_of(idx)), by = key, relationship = "one-to-one") |>
  dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(OM_used = dplyr::coalesce(as.logical(OM_used), FALSE), clim = .data[[idx]], clim2 = clim^2, gdd_100 = gdd / 100,
                plant_period = factor(plant_period))
d <- add_log_seed(d, unlist(cfg$covariates$seed_rate_flag_kg_ha))   # decision B 2026-12-19: NA outside bounds; stops if L4 area_ha not > 0
kd <- terra::crds(terra::project(terra::vect(cbind(d$dlon, d$dlat), crs = "EPSG:4326"), cfg$climate$model$crs), df = TRUE) / 1000
stopifnot(nrow(kd) == nrow(d))
d$X <- kd$x; d$Y <- kd$y
t1 <- unlist(cfg$covariates$tier1)
t1_gdd <- union(t1, "gdd_100"); t1_nogdd <- setdiff(t1_gdd, "gdd_100")   # GDD tested whether or not it is in the config
cs <- d |> dplyr::filter(!panel, L4)
cc <- function(x, terms) x |> dplyr::filter(dplyr::if_all(dplyr::all_of(c(terms, "X", "Y")), ~ !is.na(.x))) |> dplyr::mutate(w = w_cs / mean(w_cs))
cs1 <- cc(cs, t1_gdd); cs1b <- cc(cs, t1_nogdd)
say("tier-1 sample ", nrow(cs1), " plots (", nrow(cs) - nrow(cs1), " of ", nrow(cs), " L4 cross-section plots lack a control); without GDD ", nrow(cs1b))
sd_tab <- seed_drop_counts(cs, c(t1_gdd, "X", "Y"), by = "wave")   # by cause: unknown seed / seed out of range / other control
for (i in seq_len(nrow(sd_tab))) log_err("tier1_complete_case", sd_tab$wave[i], seed_drop_message(sd_tab[i, ], unlist(cfg$covariates$seed_rate_flag_kg_ha), "03h tier 1"))
miss_tab <- tibble::tibble(control = c("X", t1_gdd), plots_missing = vapply(c("X", t1_gdd), function(v) sum(is.na(cs[[v]])), 0))
tab(miss_tab, "RV2_controls_missing")

# ---- RV2 growing degree days (comment 87) ---------------------------------------------------------------
g <- cs |> dplyr::filter(!is.na(gdd))
r2 <- function(f) summary(stats::lm(f, g))$r.squared
rv2a <- dplyr::bind_rows(
  g |> dplyr::summarise(plots = dplyr::n(), mean = mean(gdd), sd = stats::sd(gdd), cv_pct = 100 * stats::sd(gdd) / mean(gdd),
                        p10 = stats::quantile(gdd, .1), p90 = stats::quantile(gdd, .9), .by = wave) |> dplyr::arrange(wave) |> dplyr::mutate(wave = as.character(wave)),
  g |> dplyr::summarise(plots = dplyr::n(), mean = mean(gdd), sd = stats::sd(gdd), cv_pct = 100 * stats::sd(gdd) / mean(gdd),
                        p10 = stats::quantile(gdd, .1), p90 = stats::quantile(gdd, .9)) |> dplyr::mutate(wave = "all")) |>
  dplyr::mutate(pct_missing_in_L4 = c(vapply(sort(unique(g$wave)), function(w) 100 * mean(is.na(cs$gdd[cs$wave == w])), 0), 100 * mean(is.na(cs$gdd))),
                r2_round_district = r2(gdd ~ factor(wave) + adm2), r2_round_district_plantmonth = r2(gdd ~ factor(wave) + adm2 + plant_period),
                r2_plantmonth_only = r2(gdd ~ plant_period))
tab(rv2a, "RV2_gdd_variation")
fit_m1 <- function(dat, rhs) {
  mesh <- sdmTMB::make_mesh(dat, c("X", "Y"), cutoff = cfg$climate$model$mesh_cutoff_km)
  sdmTMB::sdmTMB(stats::as.formula(paste("log_pfp ~ 0 + factor(wave) +", paste(rhs, collapse = " + "))), data = dat, mesh = mesh,
                 spatial = "on", weights = dat$w, family = stats::gaussian())
}
trend_of <- function(mod) {        # OLS slope through the round effects (as 03c contr()), per year
  V <- stats::vcov(mod); nm <- grep("^factor\\(wave\\)", colnames(V), value = TRUE)
  b <- sdmTMB::tidy(mod)$estimate[match(nm, sdmTMB::tidy(mod)$term)]; yrs <- as.integer(sub("factor\\(wave\\)", "", nm))
  cy <- (yrs - mean(yrs)) / sum((yrs - mean(yrs))^2); e <- sum(cy * b); s <- sqrt(as.numeric(t(cy) %*% V[nm, nm] %*% cy))
  c(pct = pct(e), low = pct(e - 1.96 * s), high = pct(e + 1.96 * s))
}
specs <- list(list("with GDD (main model until 2026-12-14)", cs1, t1_gdd), list("without GDD, same plots", cs1, t1_nogdd),
              list("without GDD, all plots complete without GDD (main model from 2026-12-14)", cs1b, t1_nogdd))
rv2b <- purrr::map(specs, function(s) {
  mod <- fit_m1(s[[2]], s[[3]]); ok <- tryCatch(sdmTMB::sanity(mod, silent = TRUE)$all_ok, error = function(e) FALSE)
  if (!isTRUE(ok)) log_err("RV2", s[[1]], "sdmTMB sanity() not all ok")
  tr <- trend_of(mod); co <- sdmTMB::tidy(mod, conf.int = TRUE) |> dplyr::filter(term == "gdd_100")
  say("RV2 ", s[[1]], ": trend ", round(tr[1], 2), " %/yr; elapsed ", el(), " min")
  tibble::tibble(model = s[[1]], plots = nrow(s[[2]]), trend_pct_year = tr[1], trend_low = tr[2], trend_high = tr[3], AIC = stats::AIC(mod),
                 gdd_per_100_pct = if (nrow(co)) pct(co$estimate) else NA_real_, gdd_low = if (nrow(co)) pct(co$conf.low) else NA_real_,
                 gdd_high = if (nrow(co)) pct(co$conf.high) else NA_real_, sanity_ok = ok)
}) |> dplyr::bind_rows() |> dplyr::mutate(dAIC_vs_main = AIC - AIC[1])
rv2b$dAIC_vs_main[3] <- NA_real_                       # different plots: AIC not comparable
tab(rv2b, "RV2_gdd_models")
print(as.data.frame(rv2b))

# ---- RV3 uncertainty of the local time slopes (comments 95, 123) -------------------------------------------
cm <- readRDS(p(cfg$paths$interim, "controlled_models.rds")); m2 <- cm$m2
sg <- readRDS(p(cfg$paths$interim, "svc_grid.rds"))
gxy <- terra::crds(terra::project(terra::vect(cbind(sg$lon, sg$lat), crs = "EPSG:4326"), cfg$climate$model$crs), df = TRUE) / 1000
cs_m2 <- m2$data
nd <- tibble::tibble(lon = sg$lon, lat = sg$lat, X = gxy$x, Y = gxy$y, t10 = 0, clim = 0, clim2 = 0, log_seed = mean(cs_m2$log_seed), gdd_100 = mean(cs_m2$gdd_100),
                     OM_used = FALSE, improved = FALSE, seed = factor("local", levels = levels(cs_m2$seed)),
                     plant_period = factor(names(which.max(table(cs_m2$plant_period))), levels = levels(cs_m2$plant_period)))
zs <- stats::predict(m2, newdata = nd, nsim = rv$svc_nsim, sims_var = "zeta_s")
if (is.list(zs) && !is.matrix(zs)) zs <- zs[[1]]
bt <- sdmTMB::tidy(m2) |> dplyr::filter(term == "t10")
bdraw <- stats::rnorm(rv$svc_nsim, bt$estimate, bt$std.error)   # mean slope drawn independently of the field (approximation)
S <- sweep(zs, 2, bdraw, "+") / 10                                # per-year slope on the log scale, cells x draws
mw <- terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds")))
# GADM level 1 is the district in Malawi: districts -> regions with params/mwi_district_region.csv
dreg <- readr::read_csv(p("pfpn_manuscript", "params", "mwi_district_region.csv"), show_col_types = FALSE)
dname <- terra::extract(mw, terra::vect(cbind(sg$lon, sg$lat), crs = "EPSG:4326"))$NAME_1
reg <- c(NORTH = "North", CENTRAL = "Central", SOUTH = "South")[dreg$region[match(gsub(" ", "", tolower(dname)), dreg$key)]]
if (any(!is.na(dname) & is.na(reg))) stop("districts without region in mwi_district_region.csv: ", paste(unique(dname[!is.na(dname) & is.na(reg)]), collapse = ", "))
svc_ci <- sg |> dplyr::mutate(region = reg, pct_low = pct(apply(S, 1, stats::quantile, .025)), pct_high = pct(apply(S, 1, stats::quantile, .975)),
                              p_negative = rowMeans(S < 0),
                              class = dplyr::case_when(pct_high < 0 ~ "decline (95% interval below zero)", pct_low > 0 ~ "increase (95% interval above zero)",
                                                       .default = "interval includes zero"))
saveRDS(svc_ci, p(cfg$paths$interim, "svc_grid_ci.rds"))
if (anyNA(svc_ci$region)) log_err("RV3", "grid", paste(sum(is.na(svc_ci$region)), "grid cells outside GADM level-1 polygons: left out of regional means"))
regs <- sort(unique(stats::na.omit(svc_ci$region)))
R <- vapply(regs, function(r) colMeans(S[svc_ci$region %in% r, , drop = FALSE]), numeric(ncol(S)))   # draws x regions
one <- function(v, lab) tibble::tibble(quantity = lab, pct_year = pct(stats::median(v)), low = pct(stats::quantile(v, .025)), high = pct(stats::quantile(v, .975)), p_below_zero = mean(v < 0))
rv3 <- dplyr::bind_rows(
  purrr::map(regs, function(r) one(R[, r], paste("mean local slope,", r)) |> dplyr::mutate(cells = sum(svc_ci$region %in% r),
             share_cells_decline = mean(svc_ci$class[svc_ci$region %in% r] == "decline (95% interval below zero)"))),
  purrr::map(utils::combn(regs, 2, simplify = FALSE), function(pr) one(R[, pr[1]] - R[, pr[2]], paste("difference,", pr[1], "minus", pr[2]))) |> dplyr::bind_rows(),
  tibble::tibble(quantity = "all cells", cells = nrow(svc_ci), share_cells_decline = mean(svc_ci$class == "decline (95% interval below zero)"),
                 share_cells_increase = mean(svc_ci$class == "increase (95% interval above zero)")))
tab(rv3, "RV3_svc_regions")
print(as.data.frame(rv3)); say("RV3 done; elapsed ", el(), " min")

# ---- RV4 order of the robustness ladder (comment 97) -----------------------------------------------------
thr <- cfg$filters$outlier_mad_z
cx <- a |> dplyr::filter(!panel)
dec <- c(H = "harvest conversion (World Bank factors)", M = "measurement corrections and N window", S = "sole maize only", F = "flagged plots and outliers dropped")
sub_trend <- function(on) {
  x <- if ("H" %in% on) cx |> dplyr::filter(L2) |> dplyr::mutate(.y = log(pfp_L2)) else cx |> dplyr::filter(L1) |> dplyr::mutate(.y = log(pfp_L1))
  if ("M" %in% on) x <- x |> dplyr::filter(in_nwin, !is.na(yield))
  if ("S" %in% on) x <- x |> dplyr::filter(sole)
  if ("F" %in% on) x <- x |> dplyr::filter(is.na(flag_area), !flag_unshelled, is.na(z) | abs(z) <= thr)
  x <- x |> dplyr::filter(is.finite(.y), !is.na(w_cs))
  mod <- fixest::feols(.y ~ year_t, x, weights = ~w_cs, cluster = ~ea_w, notes = FALSE)
  ct <- fixest::coeftable(mod)["year_t", ]
  tibble::tibble(plots = nrow(x), pct_year = pct(ct[1]), low = pct(ct[1] - 1.96 * ct[2]), high = pct(ct[1] + 1.96 * ct[2]))
}
subsets <- unlist(lapply(0:4, function(k) utils::combn(names(dec), k, simplify = FALSE)), recursive = FALSE)
sub_lab <- function(on) if (length(on)) paste(sort(on), collapse = "+") else "none"
rv4s <- purrr::map(subsets, function(on) sub_trend(on) |> dplyr::mutate(decisions = sub_lab(on), n_decisions = length(on))) |> dplyr::bind_rows()
tab(rv4s, "RV4_ladder_subsets")
val <- stats::setNames(rv4s$pct_year, rv4s$decisions)
# check against the ladder of 03 (L1 = none, L2 = H, L3 = H+M, L4 = H+M+S, L5 = all)
lad <- readr::read_csv(p(cfg$paths$tables, "ladder_trend_verdicts.csv"), show_col_types = FALSE) |>
  dplyr::filter(rung %in% paste0("L", 1:5), weighted, design == "cross-sections")
chk <- tibble::tibble(rung = paste0("L", 1:5), subset = c("none", "H", "H+M", "H+M+S", "F+H+M+S"))
chk$here <- val[chk$subset]; chk$ladder <- lad$pct_per_year[match(chk$rung, lad$rung)]
print(as.data.frame(chk))
if (any(abs(chk$here - chk$ladder) > 0.05, na.rm = TRUE)) log_err("RV4", "ladder", "subset trends differ from ladder_trend_verdicts.csv by more than 0.05 points: see RV4_ladder_subsets.csv")
perm <- function(v) if (length(v) <= 1) list(v) else do.call(c, lapply(seq_along(v), function(i) lapply(perm(v[-i]), function(r) c(v[i], r))))
ords <- perm(names(dec))
rv4o <- purrr::imap(ords, function(o, i) tibble::tibble(order_id = i, order = paste(o, collapse = " > "), step = 0:4,
                                                         added = c("none", o), decisions = vapply(0:4, function(k) sub_lab(o[seq_len(k)]), ""),
                                                         pct_year = val[vapply(0:4, function(k) sub_lab(o[seq_len(k)]), "")],
                                                         main_order = paste(o, collapse = "") == "HMSF")) |> dplyr::bind_rows()
tab(rv4o, "RV4_ladder_orders")
marg <- rv4o |> dplyr::filter(step > 0) |> dplyr::group_by(order_id) |> dplyr::mutate(effect = pct_year - dplyr::lag(pct_year, default = val[["none"]])) |> dplyr::ungroup()
rv4sh <- marg |> dplyr::summarise(shapley_pct_points = mean(effect), min_effect = min(effect), max_effect = max(effect),
                                  effect_in_main_order = effect[main_order][1], .by = added) |>
  dplyr::mutate(decision = dec[added], start_none = val[["none"]], end_all = val[["F+H+M+S"]])
tab(rv4sh, "RV4_ladder_shapley")
print(as.data.frame(rv4sh)); say("RV4 done; elapsed ", el(), " min")

# ---- RV5 grain-to-cob ratio in Malawi (EiA 2022/23 crop cuts; comment 98) ---------------------------------
ef <- p(rv$eia_survey_xlsx)
if (!file.exists(ef)) {
  log_err("RV5", "EiA workbook", paste("not found:", ef, "- RV5 skipped"))
  say("WARNING: EiA workbook not found, RV5 skipped (see logs/errors.csv)")
} else {
  x <- suppressMessages(readxl::read_excel(ef, sheet = "raw_survey_data"))
  x <- x[x$country %in% rv$eia_country, ]
  z <- purrr::map(1:3, function(i) tibble::tibble(farm = seq_len(nrow(x)), district = x$district,
          cobs_kg = suppressWarnings(as.numeric(x[[paste0("cobs_5freshwt_kg_q", i)]])),
          grain_rec = suppressWarnings(as.numeric(x[[paste0("shelledcobs_freshwt_g_q", i)]])))) |> dplyr::bind_rows() |>
    dplyr::filter(is.finite(cobs_kg), cobs_kg > 0, is.finite(grain_rec), grain_rec > 0) |>
    # the form asks grams, but most entries are kilograms (0.3-1.5 for five cobs of 0.5-2.4 kg): values below 10 read as kg
    dplyr::mutate(grain_kg = ifelse(grain_rec < 10, grain_rec, grain_rec / 1000), ratio = grain_kg / cobs_kg)
  ok <- z |> dplyr::filter(ratio <= 1)
  bmed <- replicate(rv$boot_B, { f <- sample(unique(ok$farm), replace = TRUE); stats::median(unlist(lapply(f, function(k) ok$ratio[ok$farm == k]))) })
  rv5 <- tibble::tibble(source = "EiA 2022/23 crop cuts, Malawi (5 cobs per quadrant, fresh weights at harvest)",
                        districts = paste(sort(unique(ok$district)), collapse = ", "), farms = dplyr::n_distinct(ok$farm), samples = nrow(ok),
                        samples_grain_in_kg = sum(z$grain_rec < 10), samples_ratio_above_1_dropped = sum(z$ratio > 1),
                        median = stats::median(ok$ratio), q25 = stats::quantile(ok$ratio, .25), q75 = stats::quantile(ok$ratio, .75),
                        median_low = stats::quantile(bmed, .025), median_high = stats::quantile(bmed, .975),
                        note = "air-dry grain weights not recorded (all zero); cob = dehusked ear as weighed in the field")
  tab(rv5, "RV5_shelling_eia_malawi"); print(as.data.frame(rv5))
  # owner 2026-12-15 (comments C4, C84): the Malawi EiA ratios replace the Zambian evidence; per-sample ratios
  # (district and ratio only, no farm or household identifiers) for Supplementary Fig. (FigS3) and a summary by district
  tab(ok |> dplyr::transmute(district = tools::toTitleCase(tolower(district)), ratio), "RV5_shelling_eia_samples")
  rv5d <- ok |> dplyr::mutate(district = tools::toTitleCase(tolower(district))) |>
    dplyr::summarise(farms = dplyr::n_distinct(farm), samples = dplyr::n(), median = stats::median(ratio),
                     q25 = stats::quantile(ratio, .25), q75 = stats::quantile(ratio, .75), .by = district) |>
    dplyr::arrange(district)
  tab(rv5d, "RV5_shelling_eia_by_district"); print(as.data.frame(rv5d))
}

# ---- RV6 AE in El Nino rounds (comment 118) ------------------------------------------------------------------
h5 <- readr::read_csv(p(cfg$paths$tables, "H5_agronomic_efficiency.csv"), show_col_types = FALSE) |>
  dplyr::filter(grepl("^[0-9]{4}$", wave)) |> dplyr::mutate(wave = as.integer(wave), el_nino = wave %in% cfg$rain2050$el_nino)
rv6 <- h5 |> dplyr::group_by(model) |> dplyr::group_modify(function(x, k) {
  wi <- 1 / x$se^2; en <- x$el_nino
  m_en <- stats::weighted.mean(x$estimate[en], wi[en]); m_ot <- stats::weighted.mean(x$estimate[!en], wi[!en])
  s_d <- sqrt(1 / sum(wi[en]) + 1 / sum(wi[!en]))
  fit <- stats::lm(estimate ~ wave, x, weights = wi); ct <- summary(fit)$coefficients["wave", ]
  tibble::tibble(ae_el_nino = m_en, ae_other = m_ot, difference = m_en - m_ot, diff_low = m_en - m_ot - 1.96 * s_d, diff_high = m_en - m_ot + 1.96 * s_d,
                 ae_2010 = x$estimate[x$wave == 2010], ae_2024 = x$estimate[x$wave == 2024],
                 trend_per_year = ct[1], trend_low = ct[1] - 1.96 * ct[2], trend_high = ct[1] + 1.96 * ct[2])
}) |> dplyr::ungroup()
tab(rv6, "RV6_ae_drought"); print(as.data.frame(rv6))

# ---- RV7 PFP-N at comparable N rates (comments 100, 124) ------------------------------------------------------
# crop-cut surveys (round 2 task 2, owner R5): EiA 2022/23 + AIDI 2023/24 (01h) as one group, same filters; column survey:
# "pooled" rows (used by the text and figures), then the same windows for each survey
f_aidi <- p(cfg$paths$interim, "aidi_crop_cuts.rds")
if (!file.exists(f_aidi)) { log_err("RV7", "AIDI", paste("not found:", f_aidi)); stop("run 01h_aidi_crop_cuts.R first: ", f_aidi, call. = FALSE) }
u <- readRDS(p(cfg$paths$unified)) |> bind_crop_cuts(readRDS(f_aidi)) |> dplyr::filter(crop == cfg$focus_crop)
pts <- dplyr::bind_rows(
  a |> dplyr::filter(L4, !panel) |> dplyr::transmute(group = "National surveys (IHS)", N_rate, pfp),
  u |> dplyr::filter(source %in% CROP_CUT_SOURCES, N_fertilizer > 0) |> dplyr::transmute(group = CROP_CUT_LABEL, survey, N_rate = N_fertilizer, pfp = pfp_n)) |>
  dplyr::filter(is.finite(pfp), is.finite(N_rate), N_rate > 0)
trial_rates <- readr::read_csv(p(cfg$paths$tables, "R4_pfp_by_n_rate.csv"), show_col_types = FALSE) |>
  dplyr::filter(kind == "trial, tested rate") |> dplyr::pull(N_mid) |> unique() |> sort()
win <- function(centres, kind, x = pts, by = "group") purrr::map(centres, function(c0) x |> dplyr::filter(abs(N_rate / c0 - 1) <= rv$n_window_rel) |>
  dplyr::summarise(n = dplyr::n(), median = stats::median(pfp), q25 = stats::quantile(pfp, .25), q75 = stats::quantile(pfp, .75), .by = dplyr::all_of(by)) |>
  dplyr::mutate(N_centre = c0, kind = kind)) |> dplyr::bind_rows()
gr <- seq(rv$n_line_grid[1], rv$n_line_grid[2], by = rv$n_line_grid[3])
cc_pts <- pts |> dplyr::filter(group == CROP_CUT_LABEL)
rv7 <- dplyr::bind_rows(
  dplyr::bind_rows(win(gr, "grid (line)"), win(trial_rates, "trial rate (point)")) |>
    dplyr::mutate(survey = ifelse(group == CROP_CUT_LABEL, "pooled", NA_character_)),
  win(gr, "grid (line)", cc_pts, c("group", "survey")), win(trial_rates, "trial rate (point)", cc_pts, c("group", "survey"))) |>
  dplyr::mutate(drawn = n >= rv$min_plots_window) |> dplyr::relocate(survey, .after = group) |> dplyr::arrange(group, survey, kind, N_centre)
tab(rv7, "RV7_pfp_windows")
say("RV7 done: trial rates ", paste(trial_rates, collapse = ", "))
say("done in ", el(), " min")

# ---- RV8 when the published straight line reaches zero (owner, 2026-12-14 16h) --------------------------------
# The published series (params/stoten2022_points.csv; points as in 03_analyses.R H4: middle year of each study
# period, point estimate or midpoint of the range) is fitted with a straight line, as in the synthesis, for all
# seven points and with the earliest studies removed. For each line: the year at which it reaches zero response
# (fertilizer N would add no grain), with a 95% interval from 10,000 draws of the two line coefficients, and the
# value the line predicts for 2024, to compare with the AE measured in this study in 2024.
st8 <- readr::read_csv(p(cfg$paths$stoten_points), show_col_types = FALSE) |>
  dplyr::mutate(mid = (period_start + period_end) / 2, point = dplyr::coalesce(response_point, (response_low + response_high) / 2))
subs8 <- list(`all seven points` = character(0),
              `without Wiyo & Feyen` = "Wiyo & Feyen",
              `without Wiyo & Feyen, Chibwana et al. and Holden & Lunduka` = c("Wiyo & Feyen", "Chibwana et al.", "Holden & Lunduka"))
rv8 <- purrr::map_dfr(names(subs8), function(nm) {
  s <- st8[!st8$study %in% subs8[[nm]], ]
  m <- stats::lm(point ~ mid, s); b <- stats::coef(m); V <- stats::vcov(m)
  B <- matrix(stats::rnorm(2e4), ncol = 2) %*% chol(V) + matrix(b, 1e4, 2, byrow = TRUE)
  x0 <- -B[, 1] / B[, 2]; x0 <- x0[B[, 2] < 0]          # draws with a declining line only
  tibble::tibble(points = nm, n = nrow(s), slope_per_year = b[[2]], slope_low = stats::confint(m)[2, 1], slope_high = stats::confint(m)[2, 2],
                 year_zero = -b[[1]] / b[[2]], year_zero_low = stats::quantile(x0, .025), year_zero_high = stats::quantile(x0, .975),
                 line_2024 = b[[1]] + b[[2]] * 2024, share_draws_declining = mean(B[, 2] < 0))
})
tab(rv8, "RV8_stoten_line_zero")
print(as.data.frame(rv8), digits = 4)
say("RV8 done")

# ------------------------------- END OF SCRIPT --------------------------------
