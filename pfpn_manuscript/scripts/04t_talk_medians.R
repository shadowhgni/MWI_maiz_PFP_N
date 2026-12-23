# ==============================================================================
# 04t_talk_medians.R - talk figures with MEDIANS instead of geometric means
# ------------------------------------------------------------------------------
# What it does (owner 2026-12-23, deck 2026-12-22_16h: "everywhere there is a geometric mean, use median instead")
#   The paper figures stay as they are (geometric means from log models). This script redraws, for talks,
#   the three figures of the deck that showed geometric means:
#   T1  PFP-N by survey wave, Malawi and its three regions: weighted median of the plots of each wave with a 95%
#       cluster-bootstrap interval. Blue = cross-sections, orange = IHPS panel (Malawi only). Symbol: cross = 2010
#       (reference), solid = the median differs from the 2010 median (95% interval of the ratio excludes 1),
#       open = it does not. Dashed = median regression of log PFP-N on year (T_talk_median_trend.csv: % per year, 95%
#       interval). Replaces supplement/Fig3_pfpn_by_wave_trend_lines (geometric means, fitted trend).
#   T2  Change from 2010 (%) in the median of PFP-N, yield and N rate, Malawi cross-sections. Blue = unadjusted
#       (ratio of the wave median to the 2010 median); orange = adjusted: median regression (quantile regression,
#       tau = 0.5) of the log outcome on wave, the tier-1 covariates of 03c (config covariates: tier1) and district
#       effects, IHS weights; exp(wave coefficient) - 1 = change of the conditional median (a median is unchanged by
#       the log transform). Solid = 95% interval excludes 0. Replaces supplement/SR5_controlled_trend (sdmTMB,
#       geometric means; there the spatial field, here district effects, stands for place).
#   T3  N rate, yield and PFP-N by harvest year and source (Fig 3 layout), medians with 95% intervals
#       (columns median, med_low, med_high of F3_by_year.csv, 03m).
#   Intervals: clusters resampled with replacement (EAs within wave for cross-sections; panel households across
#   waves for the panel, so the waves of one household stay together); config talk_medians: B (medians), B_rq
#   (median regression).
# Reads   pfpn_manuscript/params/config.yml; interim/analysis_plots.rds (02), survey_covariates.rds (01c),
#         climate_covariates.rds (01d); tables/F3_by_year.csv (03m, needs the median columns)
# Writes  <talk_medians: out_dir>/T1_pfpn_by_wave_median.{png,pdf,csv}, T2_change_from_2010_median.{png,pdf,csv},
#         T3_by_year_median.{png,pdf,csv}; tables/T_talk_wave_medians.csv, T_talk_median_trend.csv, tables/T_talk_change_median.csv
#         (aggregates only, no household ids or coordinates)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04t_talk_medians.R")
#         e.g. after 03m:  "C:/Program Files/R/R-4.6.1/bin/Rscript.exe" -e "source('pfpn_manuscript/scripts/04t_talk_medians.R')"
#         about 5 minutes on the PC (median-regression bootstrap); progress lines are printed.
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "ragg", "tibble", "purrr", "quantreg", "tidyr"))
#         base packages: grDevices, grid, stats, utils. Font Arial (Windows default). No drive mapping.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "ragg", "tibble", "purrr", "quantreg", "tidyr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), wmedian(), add_log_seed(), drop_orphan_near()
cfg <- load_cfg()
p   <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # NF style, fig_f3(), save_fig_nf()
t0  <- Sys.time()
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [04t_talk_medians] ", ..., " (", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min)")
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
tm  <- cfg$talk_medians
if (is.null(tm$B) || is.null(tm$B_rq) || is.null(tm$out_dir)) stop("config talk_medians: B, B_rq and out_dir must be set", call. = FALSE)
out <- p(tm$out_dir)
VARS <- c(pfp = "PFP-N", yield = "Yield", N_rate = "N rate")
WAVES <- c(2010L, 2013L, 2016L, 2019L, 2024L)

# ---- data: main sample L4 -----------------------------------------------------------------------------------------------------
a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |> dplyr::filter(L4)
cs <- a |> dplyr::filter(!panel) |> dplyr::mutate(cl = paste(wave, ea_id), w = w_cs)
pn <- a |> dplyr::filter(panel, !is.na(w_panel)) |> dplyr::mutate(cl = as.character(panel_case_id), w = w_panel)
stopifnot(nrow(cs) > 0, nrow(pn) > 0, setequal(unique(cs$wave), WAVES), all(cs$w > 0), all(pn$w > 0))
say("L4 cross-section plots ", nrow(cs), ", panel plots ", nrow(pn))

# boot_wave(): weighted median of `v` per wave and B cluster-bootstrap draws. joint = FALSE: clusters resampled within each
# wave (cross-sections: an EA belongs to one wave); joint = TRUE: one draw of clusters for all waves (panel households).
boot_wave <- function(dat, v, joint, B, seed) {
  dat <- dat[is.finite(dat[[v]]), ]
  waves <- sort(unique(dat$wave))
  est <- vapply(waves, function(w_) { z <- dat[dat$wave == w_, ]; wmedian(z[[v]], z$w) }, numeric(1))
  set.seed(seed)
  if (joint) {
    idx <- split(seq_len(nrow(dat)), dat$cl); ids <- names(idx)
    dr <- vapply(seq_len(B), function(b) { i <- unlist(idx[sample.int(length(ids), replace = TRUE)], use.names = FALSE); z <- dat[i, ]
      vapply(waves, function(w_) { k <- z$wave == w_; wmedian(z[[v]][k], z$w[k]) }, numeric(1)) }, numeric(length(waves)))
  } else {
    dr <- t(vapply(waves, function(w_) { z <- dat[dat$wave == w_, ]; idx <- split(seq_len(nrow(z)), z$cl)
      vapply(seq_len(B), function(b) { i <- unlist(idx[sample.int(length(idx), replace = TRUE)], use.names = FALSE); wmedian(z[[v]][i], z$w[i]) }, numeric(1)) },
      numeric(B)))
  }
  dr <- matrix(dr, nrow = length(waves), dimnames = list(waves, NULL))
  ref <- which(waves == 2010L)
  tibble::tibble(wave = waves, plots = as.integer(table(dat$wave)[as.character(waves)]),
                 median = est, low = apply(dr, 1, stats::quantile, .025), high = apply(dr, 1, stats::quantile, .975),
                 ratio = est / est[ref],
                 ratio_low = apply(sweep(dr, 2, dr[ref, ], "/"), 1, stats::quantile, .025),
                 ratio_high = apply(sweep(dr, 2, dr[ref, ], "/"), 1, stats::quantile, .975))
}

# ---- wave medians: Malawi and regions (cross-sections), Malawi panel ------------------------------------------------------------
REG <- c(NORTH = "North", CENTRAL = "Central", SOUTH = "South")
units <- c(list(list(area = "Malawi", design = "Cross-sections", dat = cs, joint = FALSE),
                list(area = "Malawi", design = "IHPS panel", dat = pn, joint = TRUE)),
           lapply(names(REG), function(r) list(area = REG[[r]], design = "Cross-sections", dat = cs |> dplyr::filter(region == r), joint = FALSE)))
wm <- purrr::map(seq_along(units), function(i) { u <- units[[i]]
  r <- purrr::map(names(VARS), function(v) boot_wave(u$dat, v, u$joint, tm$B, cfg$seed + i) |>
                    dplyr::mutate(area = u$area, design = u$design, variable = VARS[[v]], .before = 1)) |> dplyr::bind_rows()
  say("wave medians: ", u$area, ", ", u$design, " done"); r }) |> dplyr::bind_rows() |>
  dplyr::mutate(differs_from_2010 = wave != 2010L & (ratio_low > 1 | ratio_high < 1))
tab(wm, "T_talk_wave_medians")

# ---- median trend: median regression (tau = 0.5) of log PFP-N on year, IHS weights (dashed lines of T1; owner 2026-12-23) -------
# No covariates and no place effects: the trend of the median plot. slope = 100 (exp(b) - 1) % per year; band-free line, the
# 95% interval of the slope comes from the same cluster bootstrap as the wave medians (EAs within wave; panel households).
tr_fit <- function(z) stats::coef(quantreg::rq(log(pfp) ~ year, tau = 0.5, data = z, weights = w, method = "fn"))
mt <- purrr::map(seq_along(units), function(i) { u <- units[[i]]
  z <- u$dat |> dplyr::filter(is.finite(pfp), pfp > 0) |> dplyr::transmute(pfp, w = w / mean(w), wave, cl, year = wave - 2010)
  b0 <- tr_fit(z); set.seed(cfg$seed + i)
  grp <- if (u$joint) list(split(seq_len(nrow(z)), z$cl)) else lapply(split(seq_len(nrow(z)), z$wave), function(g) split(g, z$cl[g]))
  bb <- vapply(seq_len(tm$B), function(b) tr_fit(z[unlist(lapply(grp, function(g) unlist(g[sample.int(length(g), replace = TRUE)], use.names = FALSE)), use.names = FALSE), ])[[2]], numeric(1))
  say("median trend: ", u$area, ", ", u$design, " done")
  tibble::tibble(area = u$area, design = u$design, plots = nrow(z), intercept = b0[[1]], slope = b0[[2]], pct_per_year = 100 * (exp(b0[[2]]) - 1),
                 pct_low = 100 * (exp(stats::quantile(bb, .025, names = FALSE)) - 1), pct_high = 100 * (exp(stats::quantile(bb, .975, names = FALSE)) - 1)) }) |>
  dplyr::bind_rows()
tab(mt, "T_talk_median_trend")
print(as.data.frame(mt))

# ---- T1: PFP-N by wave (medians) ------------------------------------------------------------------------------------------------
t1 <- wm |> dplyr::filter(variable == "PFP-N") |>
  dplyr::mutate(area = factor(area, c("Malawi", REGIONS_NF)), design = factor(design, c("Cross-sections", "IHPS panel")),
                x = wave + ifelse(design == "IHPS panel", 0.45, 0),
                shape = dplyr::case_when(wave == 2010L ~ "reference (2010)", differs_from_2010 ~ "differs from 2010",
                                         .default = "does not differ from 2010"))
tl <- mt |> tidyr::expand_grid(wave = seq(2010, 2024, 0.5)) |>
  dplyr::mutate(median = exp(intercept + slope * (wave - 2010)), x = wave + ifelse(design == "IHPS panel", 0.45, 0),
                area = factor(area, levels(t1$area)), design = factor(design, levels(t1$design)))
g1 <- ggplot2::ggplot(t1, ggplot2::aes(x, median, colour = design)) +
  ggplot2::geom_line(data = tl, ggplot2::aes(linetype = "median regression"), linewidth = 0.5) +
  ggplot2::scale_linetype_manual(values = c(`median regression` = "42"), name = NULL) +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = low, ymax = high), width = 0, linewidth = 0.5) +
  ggplot2::geom_point(ggplot2::aes(shape = shape), size = 2, fill = "white", stroke = 0.6) +
  ggplot2::facet_wrap(~area, nrow = 1) +
  ggplot2::scale_colour_manual(values = c(`Cross-sections` = "#257de0", `IHPS panel` = "#f47230"), name = NULL) +
  ggplot2::scale_shape_manual(values = c(`differs from 2010` = 16, `does not differ from 2010` = 21, `reference (2010)` = 4), name = NULL) +
  ggplot2::scale_x_continuous(breaks = WAVES, limits = c(2009, 2025)) +
  ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.05))) +
  ggplot2::labs(x = "Survey year", y = "Median PFP-N (kg kg\u207b\u00b9)") +
  theme_nf() + ggplot2::theme(legend.position = "bottom", panel.spacing.x = grid::unit(4, "mm"))
save_fig_nf(g1, "T1_pfpn_by_wave_median", out, w_mm = 183, h_mm = 80, data = t1)

# ---- T2: change from 2010 in the median, unadjusted and adjusted (median regression) -----------------------------------------
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
clm <- readRDS(p(cfg$paths$interim, "climate_covariates.rds"))
key <- c("source", "hhid", "plot_id")
idx <- cfg$climate$main_index
if (is.null(idx)) stop("climate: main_index is not set in config.yml", call. = FALSE)
t1v <- unlist(cfg$covariates$tier1)
d2 <- cs |>
  dplyr::left_join(sv |> dplyr::select(dplyr::all_of(key), plant_period, seed, seed_kg), by = key, relationship = "one-to-one") |>
  dplyr::left_join(clm |> dplyr::select(dplyr::all_of(key), dplyr::all_of(idx)), by = key, relationship = "one-to-one") |>
  dplyr::mutate(OM_used = dplyr::coalesce(as.logical(OM_used), FALSE), clim = .data[[idx]], clim2 = clim^2,
                plant_period = factor(plant_period), wave_f = stats::relevel(factor(wave), "2010"), adm2 = factor(adm2))
d2 <- add_log_seed(d2, unlist(cfg$covariates$seed_rate_flag_kg_ha))
stopifnot(all(t1v %in% names(d2)))
d2 <- d2 |> dplyr::filter(dplyr::if_all(dplyr::all_of(t1v), ~ !is.na(.x))) |> dplyr::mutate(w = w / mean(w))
say("adjusted median regression: ", nrow(d2), " plots with every tier-1 covariate (03c tier-1 sample)")
rq_fit <- function(dat, v) {
  f <- stats::as.formula(paste0("log(", v, ") ~ wave_f + ", paste(t1v, collapse = " + "), " + adm2"))
  b <- stats::coef(quantreg::rq(f, tau = 0.5, data = dat[dat[[v]] > 0, ], weights = w, method = "fn"))
  b[paste0("wave_f", WAVES[-1])]
}
adj <- purrr::map(names(VARS), function(v) {
  b0 <- rq_fit(d2, v)
  set.seed(cfg$seed)
  grp <- split(seq_len(nrow(d2)), d2$wave)
  bb <- vapply(seq_len(tm$B_rq), function(b) {
    i <- unlist(lapply(grp, function(g) { cl <- split(g, d2$cl[g]); unlist(cl[sample.int(length(cl), replace = TRUE)], use.names = FALSE) }), use.names = FALSE)
    z <- d2[i, ]; z$adm2 <- droplevels(z$adm2); z$plant_period <- droplevels(z$plant_period)
    out_b <- tryCatch(rq_fit(z, v), error = function(e) rep(NA_real_, length(WAVES) - 1))
    if (b %% 50 == 0) say(VARS[[v]], ": bootstrap ", b, " of ", tm$B_rq)
    out_b }, numeric(length(WAVES) - 1))
  nfail <- sum(!stats::complete.cases(t(bb)))
  if (nfail > 0) cat(format(Sys.time()), ",pfpn_manuscript,04t_rq_boot,", VARS[[v]], ",04t_talk_medians.R,", nfail, " bootstrap fits failed\n",
                     sep = "", file = p("logs", "errors.csv"), append = TRUE)
  tibble::tibble(variable = VARS[[v]], controls = "adjusted (median regression)", wave = WAVES[-1], plots = nrow(d2),
                 pct = 100 * (exp(b0) - 1), pct_low = 100 * (exp(apply(bb, 1, stats::quantile, .025, na.rm = TRUE)) - 1),
                 pct_high = 100 * (exp(apply(bb, 1, stats::quantile, .975, na.rm = TRUE)) - 1), failed_boots = nfail)
}) |> dplyr::bind_rows()
una <- wm |> dplyr::filter(area == "Malawi", design == "Cross-sections", wave != 2010L) |>
  dplyr::transmute(variable, controls = "unadjusted (ratio of medians)", wave, plots,
                   pct = 100 * (ratio - 1), pct_low = 100 * (ratio_low - 1), pct_high = 100 * (ratio_high - 1), failed_boots = 0L)
t2 <- dplyr::bind_rows(una, adj) |> dplyr::mutate(sig = pct_low > 0 | pct_high < 0)
tab(t2, "T_talk_change_median")
t2p <- t2 |> dplyr::mutate(variable = factor(variable, c("PFP-N", "Yield", "N rate")),
                           controls = factor(controls, c("unadjusted (ratio of medians)", "adjusted (median regression)"), c("Unadjusted", "Covariate-adjusted")),
                           x = wave + ifelse(controls == "Unadjusted", -0.35, 0.35),
                           shape = ifelse(sig, "95% CI excludes 0", "95% CI includes 0"))
g2 <- ggplot2::ggplot(t2p, ggplot2::aes(x, pct, colour = controls)) +
  ggplot2::geom_hline(yintercept = 0, colour = NF$ink2, linewidth = 0.3) +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = pct_low, ymax = pct_high), width = 0, linewidth = 0.5) +
  ggplot2::geom_point(ggplot2::aes(shape = shape), size = 2, fill = "white", stroke = 0.6) +
  ggplot2::facet_wrap(~variable, nrow = 1) +
  ggplot2::scale_colour_manual(values = c(Unadjusted = "#257de0", `Covariate-adjusted` = "#f47230"), name = NULL) +
  ggplot2::scale_shape_manual(values = c(`95% CI excludes 0` = 16, `95% CI includes 0` = 21), name = NULL) +
  ggplot2::scale_x_continuous(breaks = WAVES[-1], limits = c(2011.5, 2025.5)) +
  ggplot2::labs(x = "Survey year", y = "Change in the median from 2010 (%)") +
  theme_nf() + ggplot2::theme(legend.position = "bottom", panel.spacing.x = grid::unit(4, "mm"))
save_fig_nf(g2, "T2_change_from_2010_median", out, w_mm = 183, h_mm = 80, data = t2)

# ---- T3: Fig 3 layout with medians ---------------------------------------------------------------------------------------------
f3 <- readr::read_csv(p(cfg$paths$tables, "F3_by_year.csv"), show_col_types = FALSE)
if (!all(c("median", "med_low", "med_high") %in% names(f3))) stop("F3_by_year.csv has no median columns: rerun 03m_sources_matched.R first", call. = FALSE)
f3 <- drop_orphan_near(f3) |> dplyr::select(-gmean, -low, -high) |> dplyr::rename(gmean = median, low = med_low, high = med_high)   # fig_f3() draws columns gmean/low/high
save_fig_nf(fig_f3(f3), "T3_by_year_median", out, w_mm = 183, h_mm = 150, data = f3 |> dplyr::rename(median = gmean, med_low = low, med_high = high))
say("done")
# ------------------------------- END OF SCRIPT --------------------------------
