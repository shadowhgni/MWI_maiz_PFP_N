# ==============================================================================
# 04c_figures_revision.R - figures for the checks of the 2026-12-13 revision
# ------------------------------------------------------------------------------
# What it does (183 mm wide, 7 pt, same style as 04_figures.R; minimal text in
# the PNG, details in the captions of the reports)
#   SR1 Yields of unfertilised (N = 0) and fertilised plots by round: violin of
#       log yield with median and quartiles (owner comment 108).
#   SR2 Agronomic efficiency with comparison plots restricted in space and
#       matched on soil: estimate and 95% CI by design and round (comments 101-103).
#   SR3 Weather re-test: (a) effect of moving from the 10th to the 90th
#       percentile of each index on PFP-N, with round effects vs linear time;
#       (b) mean residual of each round after the linear-time model, without
#       weather and with the three indices that best close the 2016/2024 dips.
#   SR4 Spatial random forest: (a) SHAP importance (mean |SHAP|) of the top 12
#       features for log PFP-N and log yield; (b) mean SHAP of the year and of all
#       weather indices by round (% effect on the outcome).
#   Each PNG has its data saved next to it (.csv).
# Reads   pfpn_manuscript/tables/R6_ae_spatial_soil.csv, W2_index_round_fe.csv,
#         W3_index_linear_time.csv, W3_round_residuals.csv, W5_rf_shap_importance.csv,
#         W5_rf_shap_year.csv; pfpn_manuscript/interim/r3_yield_by_group.rds (03e)
# Writes  pfpn_manuscript/figures/supplement/SR1_yield_unfertilised.{png,pdf,csv},
#         SR2_ae_spatial.{png,pdf,csv}, SR3_weather_retest.{png,pdf,csv},
#         SR4_rf_shap.{png,pdf,csv}
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04c_figures_revision.R")   (after 03d and 03e)
# Needs   install.packages(c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "patchwork",
#           "ragg", "tibble"))
#         base packages: grDevices, grid, stats. Font Arial (Windows default).
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
fig_dir <- p(cfg$paths$figures, "supplement"); dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)
col <- c(blue = "#257de0", orange = "#f47230", aqua = "#00b894", grey = "#9e9e9e")
ink <- "#191919"; ink2 <- "#666666"; grid_col <- "#e6e6e6"; fam <- "Arial"
theme_pub <- function() {
  ggplot2::theme_classic(base_size = 7, base_family = fam) +
    ggplot2::theme(text = ggplot2::element_text(colour = ink), axis.text = ggplot2::element_text(colour = ink2, size = 6),
                   axis.line = ggplot2::element_line(colour = ink2, linewidth = 0.3), axis.ticks = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                   panel.grid.major.y = ggplot2::element_line(colour = grid_col, linewidth = 0.25),
                   strip.background = ggplot2::element_blank(), strip.text = ggplot2::element_text(face = "bold", size = 7, hjust = 0),
                   legend.text = ggplot2::element_text(size = 6), legend.key.size = grid::unit(3, "mm"),
                   plot.tag = ggplot2::element_text(face = "bold", size = 8))
}
save_fig <- function(g, name, data, w_mm = 183, h_mm = 90) {
  ggplot2::ggsave(file.path(fig_dir, paste0(name, ".png")), g, width = w_mm, height = h_mm, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(file.path(fig_dir, paste0(name, ".pdf")), g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  readr::write_csv(data, file.path(fig_dir, paste0(name, ".csv")))
  message("written ", file.path(fig_dir, paste0(name, ".png")), " (+ .pdf, .csv)")
}
sig_shape <- c(`CI excludes 0` = 16, `CI includes 0` = 21)

# ---- SR1 yields at N = 0 ------------------------------------------------------------------------
y0 <- readRDS(p(cfg$paths$interim, "r3_yield_by_group.rds")) |>
  dplyr::mutate(group = factor(group, c("unfertilised (N = 0)", "fertilised (main sample)"), c("N = 0", "N > 0 (main sample)")),
                wave = factor(wave))
q <- y0 |> dplyr::summarise(q25 = stats::quantile(yield, .25), med = stats::median(yield), q75 = stats::quantile(yield, .75), n = dplyr::n(), .by = c(wave, group))
g1 <- ggplot2::ggplot(y0, ggplot2::aes(wave, yield, fill = group)) +
  ggplot2::geom_violin(scale = "width", colour = NA, alpha = 0.45, position = ggplot2::position_dodge(width = 0.8)) +
  ggplot2::geom_pointrange(data = q, ggplot2::aes(y = med, ymin = q25, ymax = q75, colour = group), size = 0.25, linewidth = 0.5,
                           position = ggplot2::position_dodge(width = 0.8)) +
  ggplot2::scale_y_log10(breaks = c(30, 100, 300, 1000, 3000, 10000)) +
  ggplot2::scale_fill_manual(values = c(`N = 0` = col[["grey"]], `N > 0 (main sample)` = col[["blue"]]), name = NULL) +
  ggplot2::scale_colour_manual(values = c(`N = 0` = ink, `N > 0 (main sample)` = col[["blue"]]), name = NULL) +
  ggplot2::labs(x = "Survey year", y = "Maize yield (kg ha⁻¹, log scale)") +
  theme_pub() + ggplot2::theme(legend.position = "bottom")
save_fig(g1, "SR1_yield_unfertilised", q, h_mm = 75)

# ---- SR2 AE by spatial design -----------------------------------------------------------------
ae <- tb("R6_ae_spatial_soil.csv") |> dplyr::filter(grepl("matched", design)) |>
  dplyr::mutate(design = sub(" \\| matched", "", design),
                design = factor(design, c("region", "district", "cell_0.1deg", "within_50km", "within_100km"),
                                c("Same region", "Same district", "Same 0.1° cell", "Within 50 km", "Within 100 km")),
                wave = factor(wave, c("2010", "2013", "2016", "2019", "2024", "pooled"), c("2010", "2013", "2016", "2019", "2024", "All")))
g2 <- ggplot2::ggplot(ae, ggplot2::aes(wave, estimate, colour = design)) +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = ci_low, ymax = ci_high), width = 0, linewidth = 0.45, position = ggplot2::position_dodge(width = 0.65)) +
  ggplot2::geom_point(size = 1.4, position = ggplot2::position_dodge(width = 0.65)) +
  ggplot2::scale_colour_manual(values = c(col[["blue"]], col[["orange"]], col[["aqua"]], ink, col[["grey"]]), name = NULL) +
  ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.05))) +
  ggplot2::labs(x = "Survey year", y = "Agronomic efficiency of N (kg kg⁻¹)") +
  theme_pub() + ggplot2::theme(legend.position = "bottom")
save_fig(g2, "SR2_ae_spatial", ae, h_mm = 75)

# ---- SR3 weather re-test ---------------------------------------------------------------------------
ilab <- function(x) {
  w <- sub("^[a-z_]+?_(JF|JFM|DJFMA|DJFM|NDJFMA)$", "\\1", x)
  w <- c(JF = "Jan-Feb", JFM = "Jan-Mar", DJFMA = "Dec-Apr", DJFM = "Dec-Mar", NDJFMA = "Nov-Apr")[w]
  k <- sub("_(JF|JFM|DJFMA|DJFM|NDJFMA)$", "", x)
  paste(c(spei = "SPEI", spi = "SPI", anom = "Rain anomaly", rain_mm = "Rainfall", dekcv = "Dekadal rain CV",
          drydek = "Dry dekads", ai = "Aridity index")[k], w)
}
e <- dplyr::bind_rows(tb("W2_index_round_fe.csv"), tb("W3_index_linear_time.csv") |> dplyr::filter(index != "none")) |>
  dplyr::filter(outcome == "PFP-N", !is.na(eff_pct)) |>
  dplyr::mutate(lab = ilab(index), sig = ifelse(eff_low > 0 | eff_high < 0, "CI excludes 0", "CI includes 0"),
                design = factor(design, c("round FE + district FE", "linear time + district FE"), c("Wave effects", "Linear time")))
e$lab <- factor(e$lab, levels = rev(sort(unique(e$lab))))
g3a <- ggplot2::ggplot(e, ggplot2::aes(eff_pct, lab, colour = design, shape = sig)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_errorbar(ggplot2::aes(xmin = eff_low, xmax = eff_high), width = 0, linewidth = 0.4, orientation = "y",
                         position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::geom_point(size = 1.3, fill = "white", stroke = 0.5, position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::scale_colour_manual(values = c(`Wave effects` = col[["blue"]], `Linear time` = col[["orange"]]), name = NULL) +
  ggplot2::scale_shape_manual(values = sig_shape, name = NULL) +
  ggplot2::labs(x = "Change in PFP-N, 10th to 90th percentile of the index (%)", y = NULL, tag = "a") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", legend.box = "vertical", panel.grid.major.y = ggplot2::element_blank())
rr <- tb("W3_round_residuals.csv") |> dplyr::filter(outcome == "PFP-N")
best3 <- rr |> dplyr::filter(index != "none") |> dplyr::mutate(gap = abs(resid_2016) + abs(resid_2024)) |>
  dplyr::slice_min(gap, n = 3) |> dplyr::pull(index)
rl <- rr |> dplyr::filter(index %in% c("none", best3)) |>
  tidyr::pivot_longer(dplyr::starts_with("resid_"), names_to = "wave", values_to = "resid", names_prefix = "resid_") |>
  dplyr::mutate(lab = ifelse(index == "none", "No weather", ilab(index)), wave = as.integer(wave),
                lab = factor(lab, c("No weather", ilab(best3))))
g3b <- ggplot2::ggplot(rl, ggplot2::aes(wave, resid, colour = lab, shape = lab)) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_point(size = 1.6, position = ggplot2::position_dodge(width = 0.9)) +
  ggplot2::scale_colour_manual(values = c(ink, col[["blue"]], col[["orange"]], col[["aqua"]]), name = NULL) +
  ggplot2::scale_shape_manual(values = c(4, 16, 17, 15), name = NULL) +
  ggplot2::scale_x_continuous(breaks = c(2010, 2013, 2016, 2019, 2024)) +
  ggplot2::labs(x = "Survey year", y = "Mean residual of the wave (%)", tag = "b") +
  ggplot2::guides(colour = ggplot2::guide_legend(ncol = 1)) +
  theme_pub() + ggplot2::theme(legend.position = "bottom")
save_fig(g3a + g3b + patchwork::plot_layout(widths = c(1.2, 1)), "SR3_weather_retest",
         dplyr::bind_rows(e |> dplyr::mutate(panel = "a", lab = as.character(lab)), rl |> dplyr::mutate(panel = "b", lab = as.character(lab))), h_mm = 130)

# ---- SR4 spatial random forest + SHAP -------------------------------------------------------------
flab <- function(x) dplyr::case_when(x == "wave" ~ "Survey year", x == "X" ~ "Easting", x == "Y" ~ "Northing",
                                     x == "gdd_100" ~ "Growing degree days", x == "OM_used" ~ "Organic fertilizer",
                                     x == "plant_period" ~ "Planting month", x == "improved" ~ "Improved seed", x == "seed" ~ "Seed type", .default = ilab(x))
si <- tb("W5_rf_shap_importance.csv") |> dplyr::group_by(outcome) |> dplyr::slice_max(mean_abs_shap, n = 12) |> dplyr::ungroup() |>
  dplyr::mutate(lab = flab(feature))
g4a <- ggplot2::ggplot(si, ggplot2::aes(mean_abs_shap, stats::reorder(paste(lab, outcome, sep = "___"), mean_abs_shap))) +
  ggplot2::geom_col(fill = col[["blue"]], width = 0.7) +
  ggplot2::facet_wrap(~outcome, scales = "free_y") +
  ggplot2::scale_y_discrete(labels = function(x) sub("___.*$", "", x)) +
  ggplot2::labs(x = "Mean |SHAP| (log scale units)", y = NULL, tag = "a") +
  theme_pub() + ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
sy <- tb("W5_rf_shap_year.csv") |> tidyr::pivot_longer(c(year_effect_pct, weather_effect_pct), names_to = "part", values_to = "pct") |>
  dplyr::mutate(part = factor(part, c("year_effect_pct", "weather_effect_pct"), c("Survey year", "All weather indices")))
g4b <- ggplot2::ggplot(sy, ggplot2::aes(wave, pct, colour = part, shape = part)) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_point(size = 1.6) +
  ggplot2::facet_wrap(~outcome) +
  ggplot2::scale_colour_manual(values = c(`Survey year` = col[["orange"]], `All weather indices` = col[["aqua"]]), name = NULL) +
  ggplot2::scale_shape_manual(values = c(16, 17), name = NULL) +
  ggplot2::scale_x_continuous(breaks = c(2010, 2013, 2016, 2019, 2024)) +
  ggplot2::labs(x = "Survey year", y = "Mean SHAP effect (%)", tag = "b") +
  theme_pub() + ggplot2::theme(legend.position = "bottom")
save_fig(g4a / g4b + patchwork::plot_layout(heights = c(1.3, 1)), "SR4_rf_shap",
         dplyr::bind_rows(si |> dplyr::mutate(panel = "a"), sy |> dplyr::mutate(panel = "b", part = as.character(part))), h_mm = 150)

# ------------------------------- END OF SCRIPT --------------------------------
