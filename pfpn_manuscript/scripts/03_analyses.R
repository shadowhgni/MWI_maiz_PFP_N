# ==============================================================================
# 03_analyses.R - all estimates for the PFP-N manuscripts
# ------------------------------------------------------------------------------
# What it does (H = hypothesis of decisions/2026-12-08_design_decisions.md)
#   H1  trend of PFP-N across survey waves 2010-2024:
#         log_pfp ~ i(wave)          (cross-sections, IHS weights, SE clustered by EA)
#         log_pfp ~ year_t           (linear trend, year_t = year - 2010; % change per year = 100*(exp(b)-1))
#         log_pfp ~ year_t | household lineage (IHPS panel, panel weights)
#   H2  decomposition: the same models for log yield and log N rate
#       (log PFP-N = log yield - log N rate, so the three trends add up)
#   H3  variance decomposition of log PFP-N: wave, district, EA, household, plot
#       (lme4: log_pfp ~ 1 + (1|wave) + (1|district) + (1|EA) + (1|household))
#   ladder  H1 trend on each robustness rung L1-L5, weighted and unweighted, and
#       on sensitivity variants of the main sample: verdict per row
#   H4  source coherence (median PFP-N by data source) and the STOTEN 2022 Fig. 2
#       series: slope per year, leave-one-out slopes
#   H5  agronomic efficiency (AE = extra grain per kg N) on survey plots:
#       fertilised vs unfertilised sole-maize plots made comparable by
#       (a) propensity-score nearest-neighbour matching, (b) entropy balancing;
#       AE = slope of yield on N rate in the balanced sample:
#         yield ~ N_rate + log_area + OM_used + seed | wave + region   (seed: local / OPV / hybrid)
#       compared with trial AE (pfpn_analysis_2/tables/8_aue_estimates.csv)
#   S   heaping of reported quantities; spatial GAM of log PFP-N (supplement)
# Reads   pfpn_manuscript/interim/analysis_plots.rds (02_build_sample.R)
#         pfpn_compiled/pfpn_unified.rds (non-survey sources); interim/aidi_crop_cuts.rds (01h, H4 crop cuts)
#         pfpn_manuscript/params/stoten2022_points.csv, config.yml
#         pfpn_analysis_2/tables/8_aue_estimates.csv (trial AE, 04.pfpn_analysis_2.R)
# Writes  pfpn_manuscript/tables/*.csv (aggregates only), interim/models.rds
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03_analyses.R")   (~5-10 min on a PC)
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "stringr", "tibble",
#           "fixest", "lme4", "mgcv", "MatchIt", "WeightIt", "cobalt", "purrr"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "stringr", "tibble", "fixest", "lme4", "mgcv",
          "MatchIt", "WeightIt", "cobalt", "purrr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # ae_sample, ae_match, ae_ebal, ae_feols (shared with 03l)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
set.seed(cfg$seed)
t0 <- Sys.time()

d <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |>
  dplyr::mutate(year_t = wave - 2010, log_yield = log(yield), log_nrate = log(N_rate),
                ea_w = paste(source, ea_id), hh_w = paste(source, hhid), log_area = log(area_ha),
                OM_used = dplyr::coalesce(as.logical(OM_used), FALSE))
cs <- d |> dplyr::filter(!panel)
pn <- d |> dplyr::filter(panel)
say("plots: ", nrow(d), "; main sample L4 cross-section ", sum(cs$L4), ", panel ", sum(pn$L4))

# Loud failure log for dropped units (e.g. missing weights)
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "03_analyses.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
miss_w <- pn |> dplyr::filter(L4, is.na(w_panel)) |> dplyr::count(source)
if (nrow(miss_w)) {
  for (i in seq_len(nrow(miss_w))) log_err("weights", miss_w$source[i], paste(miss_w$n[i], "main-sample plots without panel weight: excluded from weighted panel models, kept in unweighted"))
  say("WARNING: plots without panel weight (excluded from weighted panel models): ", paste(miss_w$source, miss_w$n, collapse = "; "))
}

ci_tab <- function(m, label, extra = list()) {
  ct <- fixest::coeftable(m); ci <- stats::confint(m)
  tibble::tibble(model = label, term = rownames(ct), estimate = ct[, 1], se = ct[, 2], p = ct[, 4],
                 ci_low = ci[, 1], ci_high = ci[, 2], n = stats::nobs(m), !!!extra)
}
verdict <- function(lo, hi) dplyr::case_when(hi < 0 ~ "decline", lo > 0 ~ "increase", .default = "no significant trend")

# ---- H1/H2: trends -------------------------------------------------------------
outs <- c(log_pfp = "PFP-N", log_yield = "Yield", log_nrate = "N rate")
trend <- purrr::imap(outs, function(lab, y) {
  m <- cs |> dplyr::filter(L4)
  q <- pn |> dplyr::filter(L4)
  f_lev <- stats::as.formula(paste(y, "~ 0 + factor(wave)"))
  f_lin <- stats::as.formula(paste(y, "~ year_t"))
  f_fe  <- stats::as.formula(paste(y, "~ year_t | panel_case_id"))
  f_fei <- stats::as.formula(paste(y, "~ i(wave, ref = 2010) | panel_case_id"))
  list(
    lev_w   = fixest::feols(f_lev, m, weights = ~w_cs, cluster = ~ea_w),
    lin_w   = fixest::feols(f_lin, m, weights = ~w_cs, cluster = ~ea_w),
    lin_u   = fixest::feols(f_lin, m, cluster = ~ea_w),
    plev_w  = fixest::feols(f_lev, q, weights = ~w_panel, cluster = ~panel_case_id),
    fe_w    = fixest::feols(f_fe, q, weights = ~w_panel, cluster = ~panel_case_id),
    fe_u    = fixest::feols(f_fe, q, cluster = ~panel_case_id),
    fei_w   = fixest::feols(f_fei, q, weights = ~w_panel, cluster = ~panel_case_id),
    lev_reg = fixest::feols(f_lev, m, weights = ~w_cs, cluster = ~ea_w, split = ~region))
})
trend_tab <- purrr::imap(trend, function(ms, y) {
  purrr::imap(ms[names(ms) != "lev_reg"], function(m, k) ci_tab(m, k, list(outcome = outs[[y]]))) |> dplyr::bind_rows()
}) |> dplyr::bind_rows() |>
  dplyr::mutate(pct_per_year = dplyr::if_else(term == "year_t", 100 * (exp(estimate) - 1), NA_real_),
                pct_low = dplyr::if_else(term == "year_t", 100 * (exp(ci_low) - 1), NA_real_),
                pct_high = dplyr::if_else(term == "year_t", 100 * (exp(ci_high) - 1), NA_real_),
                verdict = dplyr::if_else(term == "year_t", verdict(ci_low, ci_high), NA_character_))
tab(trend_tab, "H1_trend_models")
# wave levels back-transformed (geometric means, kg/kg), by region too
lev <- purrr::imap(trend, function(ms, y) {
  a <- dplyr::bind_rows(ci_tab(ms$lev_w, "cross-section", list(region = "Malawi")),
                        ci_tab(ms$plev_w, "panel", list(region = "Malawi")))
  r <- purrr::map(seq_along(ms$lev_reg), function(i) {
    ci_tab(ms$lev_reg[[i]], "cross-section", list(region = stringr::str_remove(names(ms$lev_reg)[i], "^sample\\.var: region; sample: ")))
  }) |> dplyr::bind_rows()
  dplyr::bind_rows(a, r) |> dplyr::mutate(outcome = outs[[y]])
}) |> dplyr::bind_rows() |>
  dplyr::mutate(wave = as.integer(stringr::str_extract(term, "\\d{4}")),
                gmean = exp(estimate), gm_low = exp(ci_low), gm_high = exp(ci_high))
tab(lev, "H1_wave_levels")
say("H1/H2 trends done")

# ---- H3: variance decomposition ------------------------------------------------
vd_fit <- function(dat, label) {
  m <- lme4::lmer(log_pfp ~ 1 + (1 | wave) + (1 | adm2) + (1 | ea_w) + (1 | hh_w), data = dat, REML = TRUE)
  vc <- as.data.frame(lme4::VarCorr(m))
  tibble::tibble(sample = label, level = dplyr::recode(vc$grp, wave = "Wave", adm2 = "District", ea_w = "Enumeration area",
                                                       hh_w = "Household", Residual = "Plot (residual)"),
                 variance = vc$vcov, share_pct = 100 * vc$vcov / sum(vc$vcov), plots = nrow(dat))
}
vd <- dplyr::bind_rows(vd_fit(cs |> dplyr::filter(L4), "cross-sections, main sample (L4)"),
                       vd_fit(cs |> dplyr::filter(L5), "cross-sections, strict (L5)"),
                       vd_fit(pn |> dplyr::filter(L4), "IHPS panel, main sample (L4)"))
tab(vd, "H3_variance_decomposition")
say("H3 variance decomposition done")

# ---- Robustness ladder ---------------------------------------------------------
rung_lab <- c(L1 = "L1 as compiled (label units only, any maize plot)",
              L2 = "L2 + harvest conversion (World Bank factors)",
              L3 = "L3 + measurement-error corrections on yield and N rate",
              L4 = paste0("L4 + sole maize only (main; unshelled ox-cart = ", cfg$harvest$oxcart_grain_kg_per_cart, " kg grain per cart, D10)"),
              L5 = "L5 + flagged plots and outliers dropped")
lad_fit <- function(dat, yvar, wvar, fe, label, rung) {
  dat <- dat |> dplyr::mutate(.y = log(.data[[yvar]])) |> dplyr::filter(is.finite(.y))
  if (!is.null(wvar)) dat <- dat |> dplyr::filter(!is.na(.data[[wvar]]))
  f <- if (fe) .y ~ year_t | panel_case_id else .y ~ year_t
  cl <- if (fe) ~panel_case_id else ~ea_w
  m <- if (is.null(wvar)) fixest::feols(f, dat, cluster = cl) else fixest::feols(f, dat, weights = stats::as.formula(paste0("~", wvar)), cluster = cl)
  ci_tab(m, label, list(rung = rung, weighted = !is.null(wvar), design = if (fe) "panel, household FE" else "cross-sections",
                        plots_used = nrow(dat))) |> dplyr::filter(term == "year_t")
}
ladder <- list()
for (r in names(rung_lab)) {
  yv <- switch(r, L1 = "pfp_L1", L2 = "pfp_L2", "pfp")
  for (w in c(TRUE, FALSE)) {
    ladder[[length(ladder) + 1]] <- lad_fit(cs |> dplyr::filter(.data[[r]]), yv, if (w) "w_cs" else NULL, FALSE, rung_lab[[r]], r)
    ladder[[length(ladder) + 1]] <- lad_fit(pn |> dplyr::filter(.data[[r]]), yv, if (w) "w_panel" else NULL, TRUE, rung_lab[[r]], r)
  }
}
sens <- list(
  list("S1 GPS area only (no A2 replacement)", cs |> dplyr::filter(L2, sole, !is.na(pfp), in_nwin_gps), "pfp_gpsonly"),
  list("S2 planted share used (P1 option b)", cs |> dplyr::filter(L2, sole, !is.na(pfp), in_nwin_share), "pfp"),
  list("S3 World Bank factors for all units (H1 a)", cs |> dplyr::filter(L4), "pfp_wball"),
  list("S4 label units only (H1 c)", cs |> dplyr::filter(L4), "pfp_label"),
  list("S7 households with GPS only", cs |> dplyr::filter(L4, !is.na(lat)), "pfp"),
  # ox-cart checks (D10, owner 2026-12-19): same L4 plots, other grain per unshelled ox-cart
  list("A World Bank ox-cart factor x shelling ratio", cs |> dplyr::filter(L4), "pfp_oxA"),
  list(sprintf("%d kg grain per ox-cart", as.integer(cfg$harvest$oxcart_check_kg[[1]])), cs |> dplyr::filter(L4),
       sprintf("pfp_ox%d", as.integer(cfg$harvest$oxcart_check_kg[[1]]))),
  list(sprintf("%d kg grain per ox-cart", as.integer(cfg$harvest$oxcart_check_kg[[2]])), cs |> dplyr::filter(L4),
       sprintf("pfp_ox%d", as.integer(cfg$harvest$oxcart_check_kg[[2]]))))
for (s in sens) for (w in c(TRUE, FALSE))
  ladder[[length(ladder) + 1]] <- lad_fit(s[[2]], s[[3]], if (w) "w_cs" else NULL, FALSE, s[[1]], "S")
# S6 / S8: unshelled-maize checks (D10, owner 2026-12-19: main = all L4 plots with ox-carts at 200 kg grain; S8 = option B,
# unshelled ox-cart harvests dropped; S6 = all unshelled dropped). Cross-sections and panel, weighted and unweighted.
unsh_checks <- list(
  list("S6 unshelled harvests dropped", function(x) x |> dplyr::filter(L4, !flag_unshelled)),
  list("S8 unshelled ox-cart harvests dropped", function(x) x |> dplyr::filter(L4, !(flag_unshelled & unit_group %in% "ox-cart"))))
for (s in unsh_checks) for (w in c(TRUE, FALSE)) {
  ladder[[length(ladder) + 1]] <- lad_fit(s[[2]](cs), "pfp", if (w) "w_cs" else NULL, FALSE, s[[1]], "S")
  ladder[[length(ladder) + 1]] <- lad_fit(s[[2]](pn), "pfp", if (w) "w_panel" else NULL, TRUE, s[[1]], "S")
}
# S5: shelling ratio for unshelled maize (H2r main = cfg harvest$shelling_ratio); other ratios, cross-sections and panel
for (v in grep("^pfp_sr[0-9]{3}$", names(d), value = TRUE)) {
  lab <- sprintf("S5 shelling ratio %.2f (main %.2f)", as.numeric(sub("pfp_sr", "", v)) / 100, cfg$harvest$shelling_ratio)
  for (w in c(TRUE, FALSE)) {
    ladder[[length(ladder) + 1]] <- lad_fit(cs |> dplyr::filter(L4), v, if (w) "w_cs" else NULL, FALSE, lab, "S5")
    ladder[[length(ladder) + 1]] <- lad_fit(pn |> dplyr::filter(L4), v, if (w) "w_panel" else NULL, TRUE, lab, "S5")
  }
}
ladder <- dplyr::bind_rows(ladder) |>
  dplyr::mutate(pct_per_year = 100 * (exp(estimate) - 1), pct_low = 100 * (exp(ci_low) - 1), pct_high = 100 * (exp(ci_high) - 1),
                verdict = verdict(ci_low, ci_high))
base_n <- sum(d$L1)
ladder <- ladder |> dplyr::mutate(share_of_L1_plots = NA_real_)
lad_n <- tibble::tibble(rung = names(rung_lab), plots = vapply(names(rung_lab), function(r) sum(d[[r]], na.rm = TRUE), numeric(1)),
                        pct_of_L1 = round(100 * plots / base_n, 1))
tab(ladder, "ladder_trend_verdicts")
tab(lad_n, "ladder_plots_per_rung")
say("ladder done: ", paste(unique(ladder$verdict), collapse = ", "))

# ---- H4: sources and the STOTEN series --------------------------------------------
# crop-cut surveys (round 2 task 2, owner R5): EiA 2022/23 + AIDI 2023/24 (01h, interim/aidi_crop_cuts.rds) as one group;
# the same filters as every other source (pfp_n > 0); column survey: "pooled" row, then one row per survey
f_aidi <- p(cfg$paths$interim, "aidi_crop_cuts.rds")
if (!file.exists(f_aidi)) { log_err("H4", "AIDI", paste("not found:", f_aidi)); stop("run 01h_aidi_crop_cuts.R first: ", f_aidi, call. = FALSE) }
u <- readRDS(p(cfg$paths$unified)) |> bind_crop_cuts(readRDS(f_aidi)) |>
  dplyr::filter(crop == cfg$focus_crop, !program %in% c("LSMS_MWI", "LSMS_MWI_IHPS"), !is.na(pfp_n), pfp_n > 0)
src <- dplyr::bind_rows(
  d |> dplyr::filter(L4, !panel) |> dplyr::transmute(group = "National surveys (IHS, farmer-reported)", pfp),
  u |> dplyr::filter(source == "RHoMIS") |> dplyr::transmute(group = "RHoMIS (farmer-reported)", pfp = pfp_n),
  u |> dplyr::filter(source == "carob_survey") |> dplyr::transmute(group = "Other surveys (carob)", pfp = pfp_n),
  u |> dplyr::filter(source %in% CROP_CUT_SOURCES) |> dplyr::transmute(group = CROP_CUT_LABEL, survey, pfp = pfp_n),
  u |> dplyr::filter(source == "carob_agronomy", on_farm %in% TRUE) |> dplyr::transmute(group = "On-farm trials (carob)", pfp = pfp_n),
  u |> dplyr::filter(source == "carob_agronomy", on_farm %in% FALSE) |> dplyr::transmute(group = "On-station trials (carob)", pfp = pfp_n))
boot_med <- function(x, B = 1000) stats::quantile(replicate(B, stats::median(sample(x, replace = TRUE))), c(.025, .975))
# the random-number stream after H4 must not depend on the number of crop-cut rows: state saved here, restored below
rng_state <- .Random.seed
h4_summ <- function(x, by) x |> dplyr::filter(is.finite(pfp)) |>
  dplyr::summarise(n = dplyr::n(), median = stats::median(pfp), q25 = stats::quantile(pfp, .25), q75 = stats::quantile(pfp, .75),
                   ci_low = boot_med(pfp)[1], ci_high = boot_med(pfp)[2], .by = dplyr::all_of(by))
src_tab <- dplyr::bind_rows(
  h4_summ(src, "group") |> dplyr::mutate(survey = ifelse(group == CROP_CUT_LABEL, "pooled", NA_character_), .after = group),
  h4_summ(src |> dplyr::filter(group == CROP_CUT_LABEL), c("group", "survey"))) |>
  dplyr::mutate(o = match(group, unique(src$group))) |> dplyr::arrange(o, !is.na(survey) & survey != "pooled") |> dplyr::select(-o)
assign(".Random.seed", rng_state, envir = globalenv())
tab(src_tab, "H4_pfp_by_source")

st <- readr::read_csv(p(cfg$paths$stoten_points), show_col_types = FALSE) |>
  dplyr::mutate(mid = (period_start + period_end) / 2,
                point = dplyr::coalesce(response_point, (response_low + response_high) / 2))
slope <- function(s) { m <- stats::lm(point ~ mid, s); c(slope_per_year = unname(stats::coef(m)[2]), r2 = summary(m)$r.squared, n = nrow(s)) }
loo <- dplyr::bind_rows(
  tibble::as_tibble_row(c(dropped = "none", slope(st))),
  purrr::map(seq_len(nrow(st)), function(i) tibble::as_tibble_row(c(dropped = st$study[i], slope(st[-i, ])))) |> dplyr::bind_rows(),
  tibble::as_tibble_row(c(dropped = "all crop-cut / soil-test studies (Burke et al.)", slope(st[st$measurement == "farmer-reported", ]))))
tab(loo, "H4_stoten_slope_leave_one_out")
say("H4 done")

# ---- H5: agronomic efficiency (PSM and entropy balancing) ----------------------
# sample, matching, entropy balancing and the outcome model are in lib_nf_revision.R (ae_sample, ae_match, ae_ebal,
# ae_feols), shared with 03l_comparability.R; seed type: owner 2026-12-15, comment C46 (01c runs before this step)
ae_d <- ae_sample(cs, readRDS(p(cfg$paths$interim, "survey_covariates.rds")))
say("AE sample: ", sum(ae_d$treat), " fertilised, ", sum(ae_d$treat == 0), " unfertilised")
ae_fit <- function(dat, wts, label) {
  ci_tab(ae_feols(dat, wts), label) |> dplyr::filter(term == "N_rate0")
}
ae_res <- list(); bal <- list()
for (w in c(sort(unique(ae_d$wave)), 0L)) {
  dat <- if (w == 0) ae_d else ae_d |> dplyr::filter(wave == w)
  lab_w <- if (w == 0) "pooled" else as.character(w)
  mm <- ae_match(dat, cfg$ae$caliper_sd, pooled = (w == 0))
  md <- dat |> dplyr::mutate(.w = mm$weights) |> dplyr::filter(.w > 0)
  wb <- ae_ebal(dat, pooled = (w == 0))
  ed <- dat |> dplyr::mutate(.w = wb$weights)
  ae_res[[length(ae_res) + 1]] <- dplyr::bind_rows(
    ae_fit(dat, NULL, "unadjusted regression") , ae_fit(md, ~.w, "propensity-score matching"), ae_fit(ed, ~.w, "entropy balancing")) |>
    dplyr::mutate(wave = lab_w, treated = sum(dat$treat), controls = sum(dat$treat == 0))
  b1 <- cobalt::bal.tab(mm, un = TRUE)$Balance; b2 <- cobalt::bal.tab(wb, un = TRUE)$Balance
  bal[[length(bal) + 1]] <- dplyr::bind_rows(
    tibble::tibble(wave = lab_w, method = "PSM", covariate = rownames(b1), smd_before = b1$Diff.Un, smd_after = b1$Diff.Adj),
    tibble::tibble(wave = lab_w, method = "entropy balancing", covariate = rownames(b2), smd_before = b2$Diff.Un, smd_after = b2$Diff.Adj))
}
ae_tab <- dplyr::bind_rows(ae_res)
trial_ae <- readr::read_csv(p("pfpn_analysis_2", "tables", "8_aue_estimates.csv"), show_col_types = FALSE) |>
  dplyr::filter(stringr::str_detect(estimate_of, "trials")) |>
  dplyr::transmute(model = estimate_of, estimate = median_aue, ci_low = median_ci_low, ci_high = median_ci_high, n, wave = "trials (no year)")
tab(dplyr::bind_rows(ae_tab, trial_ae), "H5_agronomic_efficiency")
tab(dplyr::bind_rows(bal), "H5_balance")
say("H5 done")

# ---- S: heaping and spatial GAM ----------------------------------------------------
m4 <- d |> dplyr::filter(L4)
heap <- m4 |>
  dplyr::summarise(plots = dplyr::n(),
                   pct_N_multiple_11.5kg = 100 * mean(abs(N_kg / 11.5 - round(N_kg / 11.5)) < 1e-6),
                   pct_harvest_multiple_50kg = 100 * mean(abs(harvest_kg / 50 - round(harvest_kg / 50)) < 1e-6),
                   pct_pfp_on_top5_values = 100 * sum(sort(table(round(pfp, 2)), decreasing = TRUE)[1:5]) / dplyr::n(),
                   top_values = paste(names(sort(table(round(pfp, 2)), decreasing = TRUE)[1:5]), collapse = "; "),
                   .by = source)
tab(heap, "S_heaping")

g_d <- cs |> dplyr::filter(L4, !is.na(lat), !is.na(lon)) |> dplyr::mutate(ea_f = factor(ea_w), wave_f = factor(wave))
gam <- mgcv::bam(log_pfp ~ wave_f + s(lon, lat, k = 80) + s(ea_f, bs = "re"), data = g_d, family = mgcv::scat(),
                 method = "fREML", discrete = TRUE)
gs <- summary(gam)
tab(tibble::tibble(term = c(rownames(gs$p.table), rownames(gs$s.table)),
                   estimate_or_edf = c(gs$p.table[, 1], gs$s.table[, 1]),
                   se_or_refdf = c(gs$p.table[, 2], gs$s.table[, 2]),
                   p = c(gs$p.table[, 4], gs$s.table[, 4]), dev_expl = gs$dev.expl, n = nrow(g_d)), "S_gam_spatial")
saveRDS(list(trend = trend, gam = gam), p(cfg$paths$interim, "models.rds"))
say("all analyses done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")

# ------------------------------- END OF SCRIPT --------------------------------
