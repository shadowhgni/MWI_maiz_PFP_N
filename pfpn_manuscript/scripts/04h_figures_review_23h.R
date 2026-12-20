# ==============================================================================
# 04h_figures_review_23h.R - figures for the personal report answering the owner's
#                            review of the 20h draft (2026-12-14_23h)
# ------------------------------------------------------------------------------
# What it does (one PNG + PDF per figure, in figures/report/)
#   R23_1  Fig. 7b in three axis versions (owner C73): (a) both axes linear (as now in
#          the manuscript), (b) linear N, log PFP-N (as in the 20h draft), (c) log N,
#          log PFP-N. Lines = median of plots within +/-15% of each N rate, bands = IQR;
#          trials = medians with IQR bars.
#   R23_2  PFP-N of every plot against its N rate (low-alpha cloud) for the national
#          surveys (blue) and crop-cut surveys, EiA + AIDI (green), with the two curves fitted in 03i
#          (RV10): hyperbola PFP = a/N + b (solid) and power PFP = a N^c (dashed).
#   R23_3  Predicted yield response to N in the three areas for three response shapes
#          (quadratic as in the manuscript, linear-plateau, exponential), today's rainfall,
#          no El Nino (blue) and El Nino (orange), 95% bands (03i RV11; SI comment C0).
#   R23_4  Yields of unfertilized and fertilized plots by survey wave on a linear axis
#          (Supplementary Fig. 10 is on a log axis; SI comment C1).
#   R23_5  Variance shares of log PFP-N with nested levels (03i RV9; comment C68).
# Reads   figures/Fig7b_pfp_by_n_rate.csv (04_figures.R); tables/RV9_variance_nested.csv,
#         RV10_pfp_curve_fits.csv, RV10_pfp_curve_lines.csv, RV11_shape_curves.csv, RV11_shape_choice.csv;
#         interim/rv10_points.rds and interim/r3_yield_by_group.rds (plot level; not in git)
# Writes  figures/report/R23_1_fig7b_axes.{png,pdf} ... R23_5_variance_nested.{png,pdf}, each with _data.csv
#         (summaries only; plot-level points stay in interim/ because of the survey terms of use)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04h_figures_review_23h.R")    (after 04_figures.R and 03i)
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg", "scales", "tibble"))
#         base packages: grDevices, grid, stats. Font Arial (Windows default).
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg", "scales", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
out <- p(cfg$paths$figures, "report"); dir.create(out, showWarnings = FALSE, recursive = TRUE)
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
  ggplot2::ggsave(file.path(out, paste0(name, ".png")), g, width = w_mm, height = h_mm, units = "mm", dpi = 300, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(file.path(out, paste0(name, ".pdf")), g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  readr::write_csv(data, file.path(out, paste0(name, "_data.csv")))
  message("written ", file.path(out, paste0(name, ".png")), " (+ .pdf, _data.csv)")
}

# ---- R23_1 Fig. 7b, three axis versions -----------------------------------------------------------
r7 <- readr::read_csv(p(cfg$paths$figures, "Fig7b_pfp_by_n_rate.csv"), show_col_types = FALSE)
src_lv <- c("National surveys (IHS)", "Crop-cut surveys", "On-farm trials", "On-station trials")
# Fig7b_pfp_by_n_rate.csv has the layout of 03m F7b_curves (NF revision 2026-12-19): region, series, kind (line / point ...).
# This personal-review variant draws the Malawi panel only: IHS all (line), crop cuts, on-farm and on-station trials (points).
r7 <- r7 |> dplyr::filter(region == "Malawi", series %in% c("IHS all", "Crop-cut surveys", "On-farm trials", "On-station trials")) |>
  dplyr::mutate(src = factor(dplyr::recode(series, `IHS all` = "National surveys (IHS)", `Crop-cut surveys` = "Crop-cut surveys"), src_lv))
# one colour per source, as in every NF figure (2026-12-20): IHS #257de0, crop-cut surveys #f47230, on-farm #00b894, on-station #f2a600
src_col <- c(`National surveys (IHS)` = "#257de0", `Crop-cut surveys` = "#f47230", `On-farm trials` = "#00b894", `On-station trials` = "#f2a600")
src_shp <- c(`National surveys (IHS)` = 16, `Crop-cut surveys` = 15, `On-farm trials` = 21, `On-station trials` = 24)
panel7 <- function(xlog, ylog, tag) {
  ln <- r7[r7$kind == "line", ]; pt <- r7[r7$src == "Crop-cut surveys", ]; tr <- r7[r7$src %in% c("On-farm trials", "On-station trials"), ]
  g <- ggplot2::ggplot(mapping = ggplot2::aes(N_mid, median, colour = src, fill = src, shape = src)) +
    ggplot2::geom_ribbon(data = ln, ggplot2::aes(ymin = q25, ymax = q75), alpha = 0.15, colour = NA) +
    ggplot2::geom_line(data = ln, linewidth = 0.6) + ggplot2::geom_point(data = pt, size = 1.3) +
    ggplot2::geom_linerange(data = tr, ggplot2::aes(ymin = q25, ymax = q75), linewidth = 0.45) +
    ggplot2::geom_point(data = tr, size = 1.4, fill = "white", stroke = 0.6) +
    ggplot2::scale_colour_manual(values = src_col, name = NULL) + ggplot2::scale_fill_manual(values = src_col, name = NULL) +
    ggplot2::scale_shape_manual(values = src_shp, name = NULL) +
    ggplot2::labs(x = paste0("N rate (kg N ha⁻¹", if (xlog) ", log scale" else "", ")"),
                  y = paste0("PFP-N (kg kg⁻¹", if (ylog) ", log scale" else "", ")"), tag = tag) + theme_pub()
  g <- g + (if (xlog) ggplot2::scale_x_log10(breaks = c(10, 20, 50, 100, 150)) else ggplot2::scale_x_continuous(breaks = seq(0, 150, 25), limits = c(10, 155)))
  g + (if (ylog) ggplot2::scale_y_log10() else ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.03))))
}
g1 <- (panel7(FALSE, FALSE, "a") | panel7(FALSE, TRUE, "b") | panel7(TRUE, TRUE, "c")) +
  patchwork::plot_layout(guides = "collect") & ggplot2::theme(legend.position = "bottom")
save_fig(g1, "R23_1_fig7b_axes", r7, h_mm = 75)

# ---- R23_2 plot-level cloud with fitted curves ------------------------------------------------------
pts <- readRDS(p(cfg$paths$interim, "rv10_points.rds"))
lines <- tb("RV10_pfp_curve_lines.csv"); fits <- tb("RV10_pfp_curve_fits.csv")
g_col <- src_col[c("National surveys (IHS)", "Crop-cut surveys")]
ycap <- stats::quantile(pts$pfp, 0.99)
cloud <- function(ylog, tag) {
  ggplot2::ggplot(pts, ggplot2::aes(N_rate, pfp, colour = group)) +
    ggplot2::geom_point(data = pts[pts$group == "National surveys (IHS)", ], size = 0.35, alpha = 0.08, stroke = 0) +
    ggplot2::geom_point(data = pts[pts$group != "National surveys (IHS)", ], size = 0.9, alpha = 0.6, stroke = 0) +   # crop cuts (EiA + AIDI): more opaque
    ggplot2::geom_line(data = lines, ggplot2::aes(linetype = curve), linewidth = 0.7) +
    ggplot2::scale_colour_manual(values = g_col, name = NULL, guide = ggplot2::guide_legend(override.aes = list(alpha = 1, size = 1.5))) +
    ggplot2::scale_linetype_manual(values = c(hyperbola = "solid", power = "22"),
                                   labels = c(hyperbola = "PFP = a/N + b", power = "PFP = a·N^c"), name = NULL) +
    ggplot2::scale_x_continuous(breaks = seq(0, 300, 50), limits = c(0, 160)) +
    (if (ylog) ggplot2::scale_y_log10() else ggplot2::coord_cartesian(ylim = c(0, ycap))) +
    ggplot2::labs(x = "N rate (kg N ha⁻¹)", y = paste0("PFP-N (kg kg⁻¹", if (ylog) ", log scale" else "", ")"), tag = tag) +
    theme_pub() + ggplot2::theme(legend.position = "bottom", legend.key.width = grid::unit(6, "mm"))
}
g2 <- (cloud(FALSE, "a") | cloud(TRUE, "b")) + patchwork::plot_layout(guides = "collect") & ggplot2::theme(legend.position = "bottom")
save_fig(g2, "R23_2_pfp_cloud_fits", fits, h_mm = 85)

# ---- R23_3 response shapes ---------------------------------------------------------------------------
sc <- tb("RV11_shape_curves.csv"); ch <- tb("RV11_shape_choice.csv")
sc <- sc |> dplyr::mutate(shape_lab = factor(dplyr::case_when(shape == "quadratic" ~ "Quadratic (manuscript)",
                                                              shape == "linear-plateau" ~ sprintf("Linear-plateau (plateau at %g kg N)", k),
                                                              .default = sprintf("Exponential (k = %g kg N)", k))),
                          scenario = factor(scenario, c("now, no El Nino", "now, El Nino"), c("No El Niño", "El Niño")))
sc$shape_lab <- factor(sc$shape_lab, unique(sc$shape_lab[order(match(sc$shape, c("quadratic", "linear-plateau", "exponential")))]))
g3 <- ggplot2::ggplot(sc, ggplot2::aes(N, yield, colour = scenario, fill = scenario)) +
  ggplot2::geom_ribbon(ggplot2::aes(ymin = low, ymax = high), alpha = 0.15, colour = NA) +
  ggplot2::geom_line(linewidth = 0.6) +
  ggplot2::facet_grid(shape_lab ~ area) +
  ggplot2::scale_colour_manual(values = c(`No El Niño` = col[["blue"]], `El Niño` = col[["orange"]]), name = NULL) +
  ggplot2::scale_fill_manual(values = c(`No El Niño` = col[["blue"]], `El Niño` = col[["orange"]]), name = NULL) +
  ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.03))) +
  ggplot2::labs(x = "N rate (kg N ha⁻¹)", y = "Predicted maize yield (kg ha⁻¹)") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", strip.text.y = ggplot2::element_text(size = 6, angle = 0, hjust = 0))
save_fig(g3, "R23_3_response_shapes", sc, h_mm = 120)

# ---- R23_4 yields of unfertilized and fertilized plots, linear axis -----------------------------------
y0 <- readRDS(p(cfg$paths$interim, "r3_yield_by_group.rds")) |>
  dplyr::mutate(group = factor(group, c("unfertilised (N = 0)", "fertilised (main sample)"), c("N = 0", "N > 0 (main sample)")), wave = factor(wave))
q <- y0 |> dplyr::summarise(q25 = stats::quantile(yield, .25), med = stats::median(yield), q75 = stats::quantile(yield, .75), n = dplyr::n(), .by = c(wave, group))
g4 <- ggplot2::ggplot(y0, ggplot2::aes(wave, yield, fill = group)) +
  ggplot2::geom_violin(scale = "width", colour = NA, alpha = 0.45, position = ggplot2::position_dodge(width = 0.8)) +
  ggplot2::geom_pointrange(data = q, ggplot2::aes(y = med, ymin = q25, ymax = q75, colour = group), size = 0.25, linewidth = 0.5,
                           position = ggplot2::position_dodge(width = 0.8)) +
  ggplot2::coord_cartesian(ylim = c(0, stats::quantile(y0$yield, 0.99))) +
  ggplot2::scale_fill_manual(values = c(`N = 0` = col[["grey"]], `N > 0 (main sample)` = col[["blue"]]), name = NULL) +
  ggplot2::scale_colour_manual(values = c(`N = 0` = ink, `N > 0 (main sample)` = col[["blue"]]), name = NULL) +
  ggplot2::labs(x = "Survey year", y = "Maize yield (kg ha⁻¹)") +
  theme_pub() + ggplot2::theme(legend.position = "bottom")
save_fig(g4, "R23_4_yield_unfertilised_linear", q, h_mm = 75)

# ---- R23_5 nested variance decomposition -------------------------------------------------------------
vd <- tb("RV9_variance_nested.csv") |>
  dplyr::mutate(level = factor(level, c("Plot and residual", "Household (within wave)", "Enumeration area (within wave)", "District x wave", "District")),
                sample = factor(sample, rev(unique(sample))))
ramp <- c("#0e3d7e", "#2370cd", "#6aabf1", "#9dc8f7", "#cce3fd")
g5 <- ggplot2::ggplot(vd, ggplot2::aes(share_pct, sample, fill = level)) +
  ggplot2::geom_col(width = 0.6, colour = "white", linewidth = 0.4) +
  ggplot2::scale_fill_manual(values = ramp, name = NULL) +
  ggplot2::scale_x_continuous(expand = ggplot2::expansion(c(0, 0.01)), labels = function(x) paste0(x, "%")) +
  ggplot2::labs(x = "Share of the variance of log PFP-N", y = NULL) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.grid.major.y = ggplot2::element_blank())
save_fig(g5, "R23_5_variance_nested", vd, w_mm = 140, h_mm = 55)

# ------------------------------- END OF SCRIPT --------------------------------
