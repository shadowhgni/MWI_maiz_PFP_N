# ==============================================================================
# 03l_comparability.R - are unfertilised (0N) and fertilised (>0N) plots comparable on the NEW plot variables?
# ------------------------------------------------------------------------------
# What it does
#   Agronomic efficiency of N (AE) compares fertilised with unfertilised sole-maize plots. That only works if
#   the two kinds of plot look alike in the same places. This script asks it for the plot variables added in
#   the 2026-12-19 revision (seed rate, weedings, weeks to first weeding, soil quality, soil type, erosion, slope,
#   wetland) next to the ones the balancing already uses (plot area, manure, seed type, region).
#   Sample and treatment are exactly those of H5 in 03_analyses.R (lib_nf_revision.R: ae_sample, ae_match,
#   ae_ebal, ae_feols): cross-section sole-maize plots with yield > 0, fertilised (main sample L4, treat = 1)
#   or unfertilised (N_kg = 0, treat = 0).
#   CMP1  standardised mean difference (SMD = difference in means, treated minus control, divided by the pooled
#         unweighted SD) of every covariate (one 0/1 column per level of a factor), in four stages:
#           raw        all plots, no adjustment
#           within_EA  coefficient on treat of  feols(cov ~ treat | ea_w) / pooled SD (plots compared with
#                      neighbours of the same enumeration area and wave); for 2024, which has only district
#                      location, adm2 fixed effects (adm2 x wave) instead
#           PSM        weights of propensity-score matching on the CURRENT set (log_area + OM_used + seed + region),
#                      run wave by wave as in H5, then stacked over the waves of the period
#           ebal       weights of entropy balancing on the same current set, same stacking
#         for two periods: 2010-2019 (waves 2010, 2013, 2016, 2019) and 2024. Band: |SMD| < 0.1 similar,
#         0.1 to 0.25 some difference, >= 0.25 different (config ae$smd_bands). The new covariates are diagnostics
#         only in CMP1; a plot lacking a covariate leaves only that covariate's SMD (count in the table columns
#         n_missing and in logs/errors.csv, never filled in, design D12).
#   CMP2  AE (kg grain per kg N, slope of yield on N rate, 95% CI) per wave and method for two balancing sets:
#           current                       as H5 (all plots)
#           + seed, weeding, soil         current set + log seed rate + weedings + soil quality + erosion, on plots
#                                         with all of them known (2013-2019: 2010 has no weeding, 2024 no soil
#                                         quality)
#           current, same rows as above   the current set on exactly the rows of the extended run, so the two can
#                                         be compared without a change of sample
#         "pooled" = all waves (current set); the pooled extended label names the waves it covers (a wave with fewer than ae$extra_min_controls
#         unfertilised plots knowing every added variable is left out and logged).
#   SR9   love plot of CMP1 (supplement/SR9_love_plot.png and .pdf) and the numbers drawn in SR9_love_plot.csv.
# Reads   pfpn_manuscript/interim/analysis_plots.rds (02), interim/survey_covariates.rds (01c),
#         tables/H5_agronomic_efficiency.csv (cross-check of the current-set AE), params/config.yml
# Writes  pfpn_manuscript/tables/CMP1_balance.csv, tables/CMP2_ae_extra_balance.csv (aggregates only),
#         pfpn_manuscript/supplement/SR9_love_plot.png, .pdf, SR9_love_plot.csv,
#         logs/errors.csv (rows appended: covariate counts missing, a balancing run that failed)
# Run     open R in the project root (PFP_N_MWI/), not as Administrator, run 03_analyses.R first (H5 cross-check), then
#           source("pfpn_manuscript/scripts/03l_comparability.R")     (about 2-5 min)
#         or as step 03l of run_all.R.
#         Test: Rscript -e "testthat::test_file('pfpn_manuscript/tests/testthat/test_lib_nf_revision.R')"
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "tibble", "fixest", "MatchIt", "WeightIt",
#           "ggplot2", "ragg"))
#         base packages: stats, utils, grDevices, grid
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "tibble", "fixest", "MatchIt", "WeightIt", "ggplot2", "ragg")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_nf_revision.R"))
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
t0 <- Sys.time()
bands  <- unlist(cfg$ae$smd_bands)
bounds <- unlist(cfg$covariates$seed_rate_flag_kg_ha)
stopifnot(length(bands) == 2, length(bounds) == 2)
# failures and counts are loud: logs/errors.csv (time,skill,step,unit,file,error) plus a message
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv"); dir.create(dirname(f), showWarnings = FALSE)
  row <- data.frame(time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"), skill = "pfpn_manuscript", step = step, unit = unit,
                    file = "03l_comparability.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f), qmethod = "double")
  message("LOGGED ", step, " ", unit, ": ", msg)
}

# ---- 1. the AE sample of H5, with the new covariates --------------------------------------------------------
new_cols <- c("seed", "seed_kg", "weedings", "weeks_first_weeding", "soil_quality", "soil_type", "erosion", "slope", "wetland")
d <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |>
  dplyr::mutate(ea_w = paste(source, ea_id), log_area = log(area_ha),
                OM_used = dplyr::coalesce(as.logical(OM_used), FALSE))
cs <- d |> dplyr::filter(!panel)
ae_d <- ae_sample(cs, readRDS(p(cfg$paths$interim, "survey_covariates.rds")), keep = new_cols) |>
  add_log_seed(bounds) |>                                   # seed rate outside [5, 100] kg/ha -> NA (owner decision B)
  dplyr::mutate(adm2_w = paste(adm2, wave), tr = treat == 1L,
                soil_quality = factor(soil_quality), erosion = factor(erosion), soil_type = factor(soil_type), slope = factor(slope))
stopifnot(nrow(ae_d) > 0, !anyNA(ae_d$treat), !anyNA(ae_d$ea_w), !anyNA(ae_d$adm2_w))
say("AE sample: ", sum(ae_d$treat), " fertilised, ", sum(ae_d$treat == 0), " unfertilised, waves ",
    paste(sort(unique(ae_d$wave)), collapse = " "))
# cross-check with H5 (same sample by construction): pooled treated / controls
h5f <- p(cfg$paths$tables, "H5_agronomic_efficiency.csv")
h5 <- if (file.exists(h5f)) readr::read_csv(h5f, show_col_types = FALSE) else NULL
if (!is.null(h5)) {
  hp <- h5 |> dplyr::filter(wave == "pooled") |> dplyr::slice(1)
  if (hp$treated != sum(ae_d$treat) || hp$controls != sum(ae_d$treat == 0))
    log_err("sample", "pooled", paste0("AE sample differs from H5: ", sum(ae_d$treat), "/", sum(ae_d$treat == 0), " here vs ",
                                       hp$treated, "/", hp$controls, " in H5_agronomic_efficiency.csv (rerun 03_analyses.R)"))
} else log_err("sample", "H5", "tables/H5_agronomic_efficiency.csv not found: AE cross-check skipped (run 03_analyses.R first)")

# ---- 2. AE by wave and method for one balancing set ---------------------------------------------------------------
ae_row <- function(m, method, set, wave, dat, note = "") {
  ct <- as.numeric(fixest::coeftable(m)["N_rate0", ]); ci <- as.numeric(unlist(stats::confint(m)["N_rate0", ]))
  tibble::tibble(wave = wave, method = method, balancing_set = set, ae = unname(ct[1]), se = unname(ct[2]),
                 ci_low = unname(ci[1]), ci_high = unname(ci[2]), n = stats::nobs(m),
                 treated = sum(dat$treat), controls = sum(dat$treat == 0), note = note)
}
na_row <- function(method, set, wave, dat, note)
  tibble::tibble(wave = wave, method = method, balancing_set = set, ae = NA_real_, se = NA_real_, ci_low = NA_real_,
                 ci_high = NA_real_, n = NA_integer_, treated = sum(dat$treat), controls = sum(dat$treat == 0), note = note)
# Runs unadjusted (optional), PSM and entropy balancing on dat with the given terms; a failing method is logged
# and written as an NA row (never skipped silently). Returns the rows and the weights (NA where failed).
run_set <- function(dat, wave, set, terms, pooled, unadjusted) {
  rows <- list(); w_psm <- rep(NA_real_, nrow(dat)); w_eb <- rep(NA_real_, nrow(dat))
  if (unadjusted) rows[[1]] <- ae_row(ae_feols(dat, NULL), "unadjusted regression", set, wave, dat)
  set.seed(cfg$seed)
  r <- tryCatch({
    mm <- ae_match(dat, cfg$ae$caliper_sd, pooled, terms)
    w_psm <- mm$weights
    md <- dat |> dplyr::mutate(.w = mm$weights) |> dplyr::filter(.w > 0)
    ae_row(ae_feols(md, ~.w), "propensity-score matching", set, wave, md)
  }, error = function(e) { log_err("PSM", paste(wave, set), conditionMessage(e))
                           na_row("propensity-score matching", set, wave, dat, paste("failed:", conditionMessage(e))) })
  rows[[length(rows) + 1]] <- r
  r <- tryCatch({
    wb <- ae_ebal(dat, pooled, terms)
    w_eb <- wb$weights
    ae_row(ae_feols(dat |> dplyr::mutate(.w = wb$weights), ~.w), "entropy balancing", set, wave, dat)
  }, error = function(e) { log_err("ebal", paste(wave, set), conditionMessage(e))
                           na_row("entropy balancing", set, wave, dat, paste("failed:", conditionMessage(e))) })
  rows[[length(rows) + 1]] <- r
  list(rows = dplyr::bind_rows(rows), w_psm = w_psm, w_ebal = w_eb)
}

waves <- sort(unique(ae_d$wave))
ae_d$w_psm <- NA_real_; ae_d$w_ebal <- NA_real_
cmp2 <- list()
for (w in c(waves, 0L)) {                                    # current set, as H5 (also gives the weights for CMP1)
  i <- if (w == 0) seq_len(nrow(ae_d)) else which(ae_d$wave == w)
  lab <- if (w == 0) "pooled" else as.character(w)
  say("current set, ", lab, " (", length(i), " plots)")
  o <- run_set(ae_d[i, ], lab, "current", ae_terms_base, pooled = (w == 0), unadjusted = TRUE)
  cmp2[[length(cmp2) + 1]] <- o$rows
  if (w != 0) { ae_d$w_psm[i] <- o$w_psm; ae_d$w_ebal[i] <- o$w_ebal }
}

# extended set on the waves that asked all four variables (weeding 2013+, soil quality 2010-2019)
ext_terms <- c(ae_terms_base, "log_seed", "weedings", "soil_quality", "erosion")
ext_waves <- c(2013L, 2016L, 2019L)
ext_set <- "+ seed, weeding, soil"; same_set <- "current, same rows as extended"
for (w in ext_waves) {                                       # count what leaves, by cause (D12: no filling in)
  x <- ae_d[ae_d$wave == w, ]
  miss_by <- vapply(c("log_seed", "weedings", "soil_quality", "erosion"), function(v) sum(is.na(x[[v]])), numeric(1))
  nk <- sum(stats::complete.cases(x[, c("log_seed", "weedings", "soil_quality", "erosion")]))
  log_err("extended set", as.character(w), paste0(nrow(x) - nk, " of ", nrow(x), " plots leave the extended balancing set (missing: ",
                                                  paste(names(miss_by), miss_by, sep = " ", collapse = ", "), "; a plot can lack several)"))
}
ae_x <- ae_d |> dplyr::filter(wave %in% ext_waves, stats::complete.cases(dplyr::pick(dplyr::all_of(c("log_seed", "weedings", "soil_quality", "erosion"))))) |>
  dplyr::mutate(dplyr::across(dplyr::where(is.factor), droplevels))
# a wave with too few unfertilised plots that know every added variable cannot be balanced (2013: the weeding
# question was asked almost only of fertilised plots): logged, written as NA rows, left out of the pooled run
n_ctl <- vapply(ext_waves, function(w) sum(ae_x$wave == w & ae_x$treat == 0), numeric(1))
ok_w <- ext_waves[n_ctl >= cfg$ae$extra_min_controls]
pool_lab <- paste0("pooled ", min(ok_w), "-", max(ok_w))
for (w in setdiff(ext_waves, ok_w)) {
  msg <- paste0("only ", n_ctl[ext_waves == w], " unfertilised plots have every added variable (minimum ", cfg$ae$extra_min_controls,
                "): extended balancing set not estimable; wave left out of the extended runs and of ", pool_lab)
  log_err("extended set", as.character(w), msg)
  dat <- ae_d[ae_d$wave == w, ]
  cmp2[[length(cmp2) + 1]] <- dplyr::bind_rows(na_row("propensity-score matching", ext_set, as.character(w), dat, msg),
                                               na_row("entropy balancing", ext_set, as.character(w), dat, msg))
}
for (w in c(ok_w, 0L)) {
  dat <- if (w == 0) ae_x |> dplyr::filter(wave %in% ok_w) else ae_x |> dplyr::filter(wave == w)
  lab <- if (w == 0) pool_lab else as.character(w)
  say("extended set, ", lab, " (", nrow(dat), " plots)")
  cmp2[[length(cmp2) + 1]] <- run_set(dat, lab, ext_set, ext_terms, pooled = (w == 0), unadjusted = FALSE)$rows
  cmp2[[length(cmp2) + 1]] <- run_set(dat, lab, same_set, ae_terms_base, pooled = (w == 0), unadjusted = TRUE)$rows
}
cmp2 <- dplyr::bind_rows(cmp2) |>
  dplyr::mutate(wave = factor(wave, c(as.character(waves), "pooled", pool_lab)),
                balancing_set = factor(balancing_set, c("current", ext_set, same_set))) |>
  dplyr::arrange(wave, balancing_set, method) |>
  dplyr::mutate(wave = as.character(wave), balancing_set = as.character(balancing_set))
tab(cmp2, "CMP2_ae_extra_balance")
# the current-set rows must equal H5 (same sample, same code)
if (!is.null(h5)) {
  chk <- cmp2 |> dplyr::filter(balancing_set == "current") |>
    dplyr::inner_join(h5 |> dplyr::filter(term == "N_rate0") |> dplyr::transmute(wave, method = model, ae_h5 = estimate),
      by = c("wave", "method"), relationship = "one-to-one")
  bad <- chk |> dplyr::filter(abs(ae - ae_h5) > 1e-6)
  say("current-set AE equals H5 in ", nrow(chk) - nrow(bad), " of ", nrow(chk), " wave x method rows")
  if (nrow(bad) > 0) log_err("H5 cross-check", "AE", paste0(nrow(bad), " current-set AE estimates differ from H5: ",
                                                              paste(bad$wave, bad$method, collapse = "; ")))
}

# ---- 3. CMP1: balance of every covariate, four stages, two periods -------------------------------------------------
covs <- c(log_area = "current", OM_used = "current", seed = "current", region = "current",
          log_seed = "new", weedings = "new", weeks_first_weeding = "new", soil_quality = "new",
          soil_type = "new", erosion = "new", slope = "new", wetland = "new")
periods <- list(`2010-2019` = c(2010L, 2013L, 2016L, 2019L), `2024` = 2024L)
within_ea <- function(x, tr, fe) {                           # coefficient on treat given fe, over the pooled SD
  ok <- !is.na(x)
  if (sum(ok & tr) < 2 || sum(ok & !tr) < 2) return(NA_real_)
  df <- data.frame(x = x[ok], treat = as.integer(tr[ok]), fe = fe[ok])
  m <- tryCatch(fixest::feols(x ~ treat | fe, data = df, notes = FALSE, warn = FALSE), error = function(e) NULL)
  if (is.null(m) || !"treat" %in% names(stats::coef(m))) return(NA_real_)
  b <- unname(stats::coef(m)["treat"]); sp <- pooled_sd(x, tr)
  if (is.na(sp)) NA_real_ else if (sp == 0) (if (abs(b) < 1e-12) 0 else sign(b) * Inf) else b / sp
}
cmp1 <- list()
for (per in names(periods)) {
  dp <- ae_d |> dplyr::filter(wave %in% periods[[per]])
  fe <- if (per == "2024") dp$adm2_w else dp$ea_w
  for (v in names(covs)) {
    n_miss <- sum(is.na(dp[[v]]))
    if (n_miss > 0) {
      by_w <- table(dp$wave[is.na(dp[[v]])])
      log_err("CMP1 missing", paste(v, per), paste0(n_miss, " of ", nrow(dp), " plots lack ", v, " (by wave: ",
              paste(names(by_w), by_w, sep = " ", collapse = ", "), "); they leave only this covariate's SMD"))
    }
    ex <- expand_cov(dp[[v]])
    for (k in seq_along(ex)) {
      lv <- names(ex)[k]; x <- ex[[k]]
      one <- function(stage, s) tibble::tibble(covariate = v, level = lv, group = covs[[v]], stage = stage, period = per, smd = s,
                                               n_used = sum(!is.na(x)), n_missing = n_miss)
      cmp1[[length(cmp1) + 1]] <- dplyr::bind_rows(
        one("raw", smd(x, dp$tr)),
        one("within_EA", within_ea(x, dp$tr, fe)),
        one("PSM", smd(x, dp$tr, dp$w_psm)),
        one("ebal", smd(x, dp$tr, dp$w_ebal)))
    }
  }
}
cmp1 <- dplyr::bind_rows(cmp1) |>
  dplyr::mutate(band = smd_band(smd, bands), stage = factor(stage, c("raw", "within_EA", "PSM", "ebal"))) |>
  dplyr::arrange(period, group, match(covariate, names(covs)), level, stage) |>
  dplyr::mutate(stage = as.character(stage))
tab(cmp1 |> dplyr::select(covariate, level, stage, period, smd, band, group, n_used, n_missing), "CMP1_balance")

# what stays unbalanced after balancing
for (st in c("PSM", "ebal")) for (b in bands) {
  o <- cmp1 |> dplyr::filter(stage == st, !is.na(smd), abs(smd) >= b)
  say("after ", st, ": ", nrow(o), " covariate levels with |SMD| >= ", b,
      if (nrow(o)) paste0(" (", paste0(o$covariate, ifelse(o$level == "", "", paste0(":", o$level)), "[", o$period, "] ",
                                       round(o$smd, 2), collapse = "; "), ")") else "")
}

# ---- 4. SR9 love plot -----------------------------------------------------------------------------------------------
lab_cov <- c(log_area = "Plot area (log ha)", OM_used = "Organic manure used", seed = "Seed type", region = "Region",
             log_seed = "Seed rate (log kg/ha)", weedings = "Weedings (number)", weeks_first_weeding = "Weeks to first weeding",
             soil_quality = "Soil quality", soil_type = "Soil type", erosion = "Erosion", slope = "Slope", wetland = "Wetland (dambo)")
cap1 <- function(s) paste0(toupper(substring(s, 1, 1)), tolower(substring(s, 2)))
cmp1$label <- ifelse(cmp1$level %in% c("", "TRUE"), lab_cov[cmp1$covariate], paste0(lab_cov[cmp1$covariate], ": ", cap1(cmp1$level)))
lv_order <- unique(cmp1$label[order(match(cmp1$covariate, names(covs)), cmp1$level)])
xlim <- c(-1, 1)
love <- cmp1 |>
  dplyr::filter(!is.na(smd)) |>
  dplyr::mutate(smd_plotted = pmax(pmin(smd, xlim[2]), xlim[1]), clipped = abs(smd) > xlim[2],
                label = factor(label, rev(lv_order)),
                stage = factor(stage, c("raw", "within_EA", "PSM", "ebal"),
                               c("Raw", "Within EA", "Matched (PSM)", "Entropy-balanced")),
                group = factor(group, c("current", "new"), c("Balancing set", "Added variables")))
fig_dir <- p(cfg$paths$supplement); dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)
readr::write_csv(love |> dplyr::transmute(period, group, covariate, level, label = as.character(label), stage = as.character(stage),
                                          smd, smd_plotted, clipped, band, n_used, n_missing), file.path(fig_dir, "SR9_love_plot.csv"))
ink <- "#191919"; ink2 <- "#666666"
stage_col <- c(Raw = "#000000", `Within EA` = "#0072B2", `Matched (PSM)` = "#D55E00", `Entropy-balanced` = "#009E73")  # Okabe-Ito
stage_shp <- c(Raw = 16, `Within EA` = 15, `Matched (PSM)` = 17, `Entropy-balanced` = 18)
thr <- data.frame(xintercept = c(-bands, bands), `|SMD|` = factor(rep(as.character(bands), 2)), check.names = FALSE)
g <- ggplot2::ggplot(love, ggplot2::aes(smd_plotted, label, colour = stage, shape = stage)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_vline(data = thr, ggplot2::aes(xintercept = xintercept, linetype = `|SMD|`), colour = ink2, linewidth = 0.25) +
  ggplot2::geom_point(position = ggplot2::position_dodge(width = 0.7), size = 1.1, stroke = 0.25) +
  ggplot2::facet_grid(group ~ period, scales = "free_y", space = "free_y") +
  ggplot2::scale_colour_manual(values = stage_col, name = "Stage") +
  ggplot2::scale_shape_manual(values = stage_shp, name = "Stage") +
  ggplot2::scale_linetype_manual(values = c("dotted", "dashed"), name = "|SMD| threshold") +
  ggplot2::scale_x_continuous(limits = xlim, breaks = seq(-1, 1, 0.5)) +
  ggplot2::labs(x = "Standardised mean difference (fertilised minus unfertilised)", y = NULL) +
  ggplot2::theme_classic(base_size = 7, base_family = "Arial") +
  ggplot2::theme(text = ggplot2::element_text(colour = ink),
                 axis.text = ggplot2::element_text(colour = ink2, size = 6), axis.title = ggplot2::element_text(colour = ink, size = 7),
                 axis.line = ggplot2::element_line(colour = ink2, linewidth = 0.3), axis.ticks = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                 panel.grid.major.y = ggplot2::element_line(colour = "#e6e6e6", linewidth = 0.25),
                 strip.background = ggplot2::element_blank(), strip.text = ggplot2::element_text(face = "bold", size = 7, hjust = 0),
                 legend.position = "bottom", legend.box = "horizontal", legend.text = ggplot2::element_text(size = 6, colour = ink),
                 legend.title = ggplot2::element_text(size = 6.5, colour = ink), legend.key.size = grid::unit(3, "mm"))
png_f <- file.path(fig_dir, "SR9_love_plot.png"); pdf_f <- file.path(fig_dir, "SR9_love_plot.pdf")
ggplot2::ggsave(png_f, g, width = 183, height = 190, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
ggplot2::ggsave(pdf_f, g, width = 183, height = 190, units = "mm", device = grDevices::cairo_pdf, bg = "white")
say("written ", png_f, " and .pdf; ", sum(love$clipped), " of ", nrow(love), " points lie beyond |SMD| = ", xlim[2], " and are drawn at the edge")
say("03l done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")

# ------------------------------- END OF SCRIPT --------------------------------
