# ==============================================================================
# 04j_figures_report.R - personal-report figures: option B, Table 1 by region, Fig 7b by region
# ------------------------------------------------------------------------------
# What it does (owner decision D6: option B in the personal report, option C in the paper)
#   OptB_all_regions   rows = North, Central, South; columns = EiA crop cuts, on-farm trials, on-station trials.
#                      Each panel: the source's PFP-N at its tested N rates (points, IQR bars, source colour) against the
#                      PFP-N line (median, IQR band, blue dashed) of IHS plots within match_radius_km (config, 20 km) of that source's sites.
#                      A source absent from a region gives an empty panel that says so (no error).
#   OptB_<Region>      the same for one region (3 panels in a row).
#   Fig7b_<Region>     Fig. 7b (PFP-N against N rate, IHS all plots + IHS near each source + the sources) for one region,
#                      one file per North, Central, South and Malawi (single panel, larger than in the paper).
#   Table1_by_region.csv  Table 1 by region as text ("median (95% CI)"), with the "IHS within 20 km of <source>" row
#                      under each source; RHoMIS and the IFPRI survey appear here only (owner decision D8).
#   Fig8_trials_points_trend  Fig. 8 as drawn on 2026-12-19 before the manuscript went back to reference lines: every dated trial as a point,
#                      a linear trend (bootstrap band) per trial setting, survey methods in blue. Shows that trials from different
#                      studies do not represent the same population over time (owner, 2026-12-19). Plus Fig8_trials_points_trend_four_panels
#                      (one panel per survey method, five since round 2 task 5; moved here from the manuscript supplement).
#   Fig8_rf_ae_level_vs_log  spatial random-forest AE-N per wave (03p, RF1_rf_ae.csv): kg/ha forest (main, as in Fig 8)
#                      next to the log-yield forest with smearing back-transform (check; round 2 task 5).
#   Every figure also has its data csv next to it. No map is drawn here.
# Reads   pfpn_manuscript/tables/F7b_curves.csv, T1_sources_region.csv (03m), H5_agronomic_efficiency.csv, B1_burke_type_ae.csv, RF1_rf_ae.csv (03p),
#         R5_trial_ae_points.csv, R5_trial_ae_trend.csv (03e); pfpn_manuscript/params/config.yml;
#         pfpn_manuscript/scripts/lib_fig_nf.R. No plot-level data.
# Writes  pfpn_manuscript/reports/figures/OptB_*.png/.pdf/.csv, Fig7b_*.png/.pdf/.csv, Table1_by_region.csv
#         (the folder is ignored by git: these figures are for the personal report only)
# Run     open R in the project root (PFP_N_MWI/), not as Administrator, then
#           source("pfpn_manuscript/scripts/04j_figures_report.R")        (about 1 min; after step 03m)
#         or as step 04j of run_all.R.
# Needs   install.packages(c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "ragg", "scales", "tibble", "patchwork"))
#         base packages: grDevices, grid, stats, utils. Font Arial.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "ragg", "scales", "tibble", "patchwork")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))
out_dir <- p(cfg$paths$report_figures); dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
set.seed(cfg$seed)

f7 <- tb("F7b_curves.csv"); t1 <- tb("T1_sources_region.csv")
stopifnot(nrow(f7) > 0, nrow(t1) > 0)
fig_regions <- c("North", "Central", "South")

# ---- option B -------------------------------------------------------------------------------------------------------------------
optb_data <- f7 |> dplyr::filter(drawn, region %in% fig_regions, series != "IHS all")
save_fig_nf(fig_optionB(f7), "OptB_all_regions", out_dir, w_mm = 183, h_mm = 150, data = optb_data)
for (r_ in fig_regions) {
  d_ <- optb_data |> dplyr::filter(region == r_)
  save_fig_nf(fig_optionB(f7, regions = r_), paste0("OptB_", r_), out_dir, w_mm = 183, h_mm = 62, data = d_)
}

# ---- Fig 7b by region (one panel per file) ---------------------------------------------------------------------------------------
for (r_ in c(fig_regions, "Malawi")) {
  d_ <- f7 |> dplyr::filter(drawn, region == r_)
  save_fig_nf(fig_f7b(f7, panels = r_, nrow = 1, tag = ""), paste0("Fig7b_", r_), out_dir, w_mm = 120, h_mm = 100, data = d_)
}

# ---- Fig 8 with every trial as a point and a trend per setting (personal report) --------------------------------------------------
rf8 <- tb("RF1_rf_ae.csv")
sv8 <- fig8_survey(tb("H5_agronomic_efficiency.csv"), tb("B1_burke_type_ae.csv"), rf8 |> dplyr::filter(role == "main"))
tp8 <- tb("R5_trial_ae_points.csv"); tg8 <- tb("R5_trial_ae_trend.csv")
f8_csv <- dplyr::bind_rows(
  sv8 |> dplyr::transmute(element = "survey estimate and 95% CI", series = as.character(series), year, value = estimate, ci_low, ci_high),
  tp8 |> dplyr::transmute(element = "trial point (one trial)", series = setting, year = harvest_year, value = ae, n_plots, above_y_max),
  tg8 |> dplyr::transmute(element = "trial linear trend and 95% band", series = setting, year, value = fit, ci_low = lo, ci_high = hi))
f8_args <- list(sv = sv8, tp = tp8, tg = tg8, ymin = cfg$fig8_y_min, ymax = cfg$fig8_y_max, trend = isTRUE(cfg$fig8_trial_trend))
save_fig_nf(do.call(fig8_personal, f8_args), "Fig8_trials_points_trend", out_dir, w_mm = 183, h_mm = 85, data = f8_csv)
save_fig_nf(do.call(fig8_personal, c(f8_args, list(four_panel = TRUE))), "Fig8_trials_points_trend_four_panels", out_dir, w_mm = 183, h_mm = 120, data = f8_csv)
# spatial random-forest AE-N on both scales: kg/ha forest (main, Fig 8) and log-yield forest with smearing back-transform (check)
save_fig_nf(fig8_rf_scales(rf8), "Fig8_rf_ae_level_vs_log", out_dir, w_mm = 120, h_mm = 80, data = rf8)

# ---- Table 1 by region as text ---------------------------------------------------------------------------------------------------
fmt <- function(m, lo, hi, d = 0) ifelse(is.na(m), "", ifelse(is.na(lo), sprintf(paste0("%.", d, "f"), m),
                                                              sprintf(paste0("%.", d, "f (%.", d, "f-%.", d, "f)"), m, lo, hi)))
t1_txt <- t1 |> dplyr::transmute(region, source, survey, period, plots, sites, trials, trials_with_zeroN,
                                 `N rate, kg N/ha` = fmt(N_rate_median, N_rate_low, N_rate_high),
                                 `Yield, kg/ha` = fmt(yield_median, yield_low, yield_high),
                                 `PFP-N, kg/kg` = fmt(pfp_median, pfp_low, pfp_high, 1)) |>
  dplyr::mutate(region = factor(region, fig_regions)) |> dplyr::arrange(region)   # source order inside a region is kept from 03m
readr::write_csv(t1_txt |> dplyr::mutate(region = as.character(region)), file.path(out_dir, "Table1_by_region.csv"))
message("written ", file.path(out_dir, "Table1_by_region.csv"), " (", nrow(t1_txt), " rows)")
empty <- tidyr::expand_grid(region = fig_regions, source = FIG_SOURCES) |> dplyr::anti_join(t1 |> dplyr::distinct(region, source), by = c("region", "source"))
for (i in seq_len(nrow(empty))) message("no ", empty$source[i], " in ", empty$region[i], ": empty panel / no series (expected, not an error)")
message("04j done: ", out_dir)
# ------------------------------- END OF SCRIPT --------------------------------
