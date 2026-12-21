# ==============================================================================
# 04j_figures_report.R - personal-report figures: option B, Table 1 by region, Fig 7b by region, Fig 5 with a plot
#                         term, Fig 2 and Fig 4a beside the no-ox-cart variant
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
#                      (one panel per survey method, six since round 3 task 3; moved here from the manuscript supplement).
#   Fig8_rf_ae_level_vs_log  spatial random-forest AE-N per wave (03p, RF1_rf_ae.csv): kg/ha forest (main, as in Fig 8)
#                      next to the log-yield forest with smearing back-transform (check; round 2 task 5).
#   Fig5_ihps_plot_term  Fig. 5 for the IHPS panel without and with a plot random intercept (03i, RV13; round 2 task 7, R8):
#                      one bar per model (Fig. 5 levels; + plot; + plot with the simple key of RV9, check).
#   Fig2_main_vs_<variant>   Fig. 2 (median N rate, yield, PFP-N maps by round) for the main analysis beside the variant
#                      named in config report_compare_variant (nooxcart: ox-cart harvests dropped; round 2 task 7, R6): for each
#                      variable two map columns sharing one colour scale (set by the main maps, as Fig. 2). Drawn from the
#                      surfaces 04d saved (Fig2_descriptive_maps_<var>.tif) in the main and the variant figures folders.
#   Fig4a_main_vs_<variant>  Fig. 4a (local trend of PFP-N) for the main analysis beside the variant, one colour scale
#                      (set by the main map), from Fig4a_local_trend_masked.csv (04b) in both figures folders.
#                      Both comparison figures are drawn in the main run only. If the variant outputs are missing, the
#                      variant panels say "NOT RUN" in red and the gap is logged to logs/errors.csv (the main maps are never
#                      shown twice); run the variant (run_all.R, PFPN_VARIANT), then this script again.
#   Every figure also has its data csv next to it. No map is drawn here.
# Reads   pfpn_manuscript/tables/F7b_curves.csv, T1_sources_region.csv (03m), H5_agronomic_efficiency.csv, RF1_rf_ae.csv (03p), MA1_model_ae.csv, CF1_causal_forest_ae.csv (03r),
#         R5_trial_ae_points.csv, R5_trial_ae_trend.csv (03e), RV13_panel_plot_variance.csv (03i);
#         figures/Fig2_descriptive_maps_<var>.tif (04d) and figures/Fig4a_local_trend_masked.csv (04b), in the main figures
#         folder and in the variant's (params/variants/<report_compare_variant>.yml, paths: figures);
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds; pfpn_manuscript/params/config.yml;
#         pfpn_manuscript/scripts/lib_fig_nf.R. No plot-level data.
# Writes  pfpn_manuscript/reports/figures/OptB_*.png/.pdf/.csv, Fig7b_*.png/.pdf/.csv, Table1_by_region.csv,
#         Fig5_ihps_plot_term.{png,pdf,csv}, Fig2_main_vs_<variant>.{png,pdf} + Fig2_main_vs_<variant>_<var>.tif (the surfaces
#         drawn, one layer per version and round), Fig4a_main_vs_<variant>.{png,pdf,csv}; logs/errors.csv (missing variant outputs)
#         (the folder is ignored by git: these figures are for the personal report only)
# Run     open R in the project root (PFP_N_MWI/), not as Administrator, then
#           source("pfpn_manuscript/scripts/04j_figures_report.R")        (about 1 min; after 03i, 03m, 03p, 04b, 04d)
#         or as step 04j of run_all.R.
# Needs   install.packages(c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "ragg", "scales", "tibble", "patchwork", "sf", "terra"))
#         base packages: grDevices, grid, stats, utils. Font Arial.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "ragg", "scales", "tibble", "patchwork", "sf", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
tb  <- function(f) {   # a missing input table stops the script, naming the file (main and variant runs alike)
  fp <- p(cfg$paths$tables, f)
  if (!file.exists(fp)) stop("table missing: ", fp, " (run the step that writes it; RV13_panel_plot_variance.csv: 03i)", call. = FALSE)
  readr::read_csv(fp, show_col_types = FALSE)
}
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))
out_dir <- p(cfg$paths$report_figures); dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
set.seed(cfg$seed)
log_err <- function(step, unit, msg) {   # loud failure log (logs/errors.csv)
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "04j_figures_report.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}

f7 <- tb("F7b_curves.csv"); t1 <- tb("T1_sources_region.csv")
stopifnot(nrow(f7) > 0, nrow(t1) > 0)
fig_regions <- c("North", "Central", "South")

# ---- Fig 1 with the crop-cut detail (round 4 task 1, R4-4): EiA 2022/23, AIDI 2023/24 and both pooled; the main paper draws one crop-cut source ----
gp_ <- p(cfg$paths$figures, "Fig1a_map_layers.gpkg")
if (!file.exists(gp_)) stop("map layers missing: ", gp_, " (run 03m)", call. = FALSE)
lay1 <- stats::setNames(lapply(c("sites", "ihs_hex", "ihs_2024_districts", "regions"), function(l) sf::st_read(gp_, layer = l, quiet = TRUE)),
                        c("sites", "ihs_hex", "ihs_2024_districts", "regions"))
f1b_ <- tb("F1b_dumbbells.csv")
g1r <- patchwork::wrap_plots(A = fig_map(lay1, tag = "a", hex_km = cfg$fig1_hex_km, hex_min = cfg$fig1_hex_min_eas, detail = TRUE),
                             B = fig_dumbbell(f1b_, tag = "b", detail = TRUE), C = patchwork::guide_area(), design = "AB\nAC", widths = c(0.38, 0.62), heights = c(0.66, 0.34), guides = "collect") &
  ggplot2::theme(legend.position = "right", legend.box = "horizontal", legend.box.just = "top", legend.spacing.x = grid::unit(2, "mm"), legend.justification = c(0, 1))
save_fig_nf(g1r, "Fig1_data_map_cropcut_detail", out_dir, w_mm = 183, h_mm = 165, data = f1b_)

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
sv8 <- fig8_survey(tb("H5_agronomic_efficiency.csv"), rf8 |> dplyr::filter(role == "main"), tb("MA1_model_ae.csv") |> dplyr::filter(role == "main"),
                   tb("CF1_causal_forest_ae.csv"))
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

# ---- Fig 5 for the IHPS panel with a plot random intercept (03i RV13; round 2 task 7, R8) ----------------------------------------
rv13 <- tb("RV13_panel_plot_variance.csv")
stopifnot(nrow(rv13) > 0, all(c("model", "level", "share_pct") %in% names(rv13)))
save_fig_nf(fig5_plot_term(rv13), "Fig5_ihps_plot_term", out_dir, w_mm = 150, h_mm = 55, data = rv13)

# ---- Fig 2 and Fig 4a: main analysis beside a variant (config report_compare_variant; round 2 task 7, R6) ------------------------
cv <- cfg$report_compare_variant
if (is.null(cv) || !nzchar(cv)) stop("config key missing: report_compare_variant", call. = FALSE)
if (nzchar(attr(cfg, "variant"))) {
  message("variant run ('", attr(cfg, "variant"), "'): the main-vs-variant figures are drawn in the main run only")
} else {
  vcfg <- load_cfg(cv)                       # the variant's folders (params/variants/<cv>.yml)
  vers <- unname(c("Main", c(nooxcart = "No ox-cart")[cv])); if (is.na(vers[2])) vers[2] <- cv   # column labels
  adm1 <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
  ins <- compare_inputs(c(paste0("Fig2_descriptive_maps_", names(FIG2_VARS), ".tif"), "Fig4a_local_trend_masked.csv"),
                        p(cfg$paths$figures), p(vcfg$paths$figures))
  if (!all(ins$main_ok)) stop("main figure data missing (run 04b and 04d first): ", paste(ins$main[!ins$main_ok], collapse = "; "), call. = FALSE)
  for (i in which(!ins$variant_ok)) log_err("main_vs_variant", cv, paste0("variant output missing, its panels marked NOT RUN: ", ins$variant[i]))
  if (any(!ins$variant_ok)) message("WARNING: ", sum(!ins$variant_ok), " variant files missing (logged to logs/errors.csv); run the variant '", cv,
                                    "' (run_all.R with PFPN_VARIANT), then 04j again")
  for (i in which(ins$variant_ok)) message("  variant ", ins$file[i], " written ", format(file.mtime(ins$variant[i]), "%Y-%m-%d %H:%M"),
                                           " (main ", format(file.mtime(ins$main[i]), "%Y-%m-%d %H:%M"), ")")
  # Fig 2: surfaces of 04d (one layer per round, named <var>_<wave>), both versions
  f2 <- ins[grepl("^Fig2_", ins$file), ]
  surf <- list(); miss2 <- if (all(f2$variant_ok)) character(0) else vers[2]
  for (i in seq_len(nrow(f2))) {
    v <- sub("^Fig2_descriptive_maps_(.*)\\.tif$", "\\1", f2$file[i])
    paths <- c(f2$main[i], if (f2$variant_ok[i] && length(miss2) == 0) f2$variant[i])
    rr <- lapply(seq_along(paths), function(j) {
      r <- terra::rast(paths[j]); names(r) <- paste0(c("main", cv)[j], "_", names(r)); r })
    terra::writeRaster(terra::rast(rr), file.path(out_dir, paste0("Fig2_main_vs_", cv, "_", v, ".tif")), overwrite = TRUE)
    for (j in seq_along(rr)) for (k in names(rr[[j]])) {
      df <- terra::as.data.frame(rr[[j]][[k]], xy = TRUE, na.rm = TRUE)
      surf[[length(surf) + 1]] <- data.frame(var = v, wave = as.integer(sub(".*_", "", k)), x = df$x, y = df$y, value = df[[3]], version = vers[j])
    }
  }
  surf <- dplyr::bind_rows(surf)
  stopifnot(setequal(unique(surf$var), names(FIG2_VARS)))
  g2 <- fig2_compare(surf, adm1, vers, missing = miss2)
  ggplot2::ggsave(file.path(out_dir, paste0("Fig2_main_vs_", cv, ".png")), g2, width = 183, height = 215, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(file.path(out_dir, paste0("Fig2_main_vs_", cv, ".pdf")), g2, width = 183, height = 215, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  message("written ", file.path(out_dir, paste0("Fig2_main_vs_", cv, ".png")), " and .pdf", if (length(miss2)) " (variant panels NOT RUN)")
  # Fig 4a: masked local-trend cells of 04b, both versions
  f4 <- ins[ins$file == "Fig4a_local_trend_masked.csv", ]
  miss4 <- if (f4$variant_ok) character(0) else vers[2]
  svc <- dplyr::bind_rows(readr::read_csv(f4$main, show_col_types = FALSE) |> dplyr::mutate(version = vers[1]),
                          if (f4$variant_ok) readr::read_csv(f4$variant, show_col_types = FALSE) |> dplyr::mutate(version = vers[2]))
  save_fig_nf(fig4a_compare(svc, adm1, vers, missing = miss4), paste0("Fig4a_main_vs_", cv), out_dir, w_mm = 150, h_mm = 120, data = svc)
}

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
