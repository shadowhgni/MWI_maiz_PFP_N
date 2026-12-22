# ==============================================================================
# 04h_figures_review_23h.R - figures for the personal report answering the owner's
#                            review of the 20h draft (2026-12-14_23h)
# ------------------------------------------------------------------------------
# What it does (one PNG + PDF per figure, in figures/report/)
#   R23_1  Fig. 7b in three axis versions (owner C73): (a) both axes linear (as now in
#          the manuscript), (b) linear N, log PFP-N (as in the 20h draft), (c) log N,
#          log PFP-N. Lines = median of plots within +/-15% of each N rate, bands = IQR;
#          trials = medians with IQR bars.
#   R23_1b Fig. 7b on linear axes with one national-survey (IHS) curve per survey wave (owner 2026-12-22): one panel per
#          wave (median line, IQR band, all-waves line dashed grey for reference) and a last panel with every wave line
#          and the crop-cut surveys and trials.
#   R23_2  PFP-N of every plot against its N rate (low-alpha cloud) for the national
#          surveys (blue) and crop-cut surveys, EiA + AIDI (green), with the two curves fitted in 03i
#          (RV10): hyperbola PFP = a/N + b (solid) and power PFP = a N^c (dashed).
#   R23_2b As R23_2, both axes linear, with the two curves fitted per IHS wave and per crop-cut survey (EiA 2022/23,
#          AIDI 2023/24; 03i RV10b; owner 2026-12-22): a national surveys by wave, b crop cuts by survey, c all curves.
#   R23_3  Predicted yield response to N in the three areas for three response shapes
#          (quadratic as in the manuscript, linear-plateau, exponential), today's rainfall,
#          no El Nino (blue) and El Nino (orange), 95% bands (03i RV11; SI comment C0).
#   R23_4  Yields of unfertilized and fertilized plots by survey wave on a linear axis
#          (Supplementary Fig. 10 is on a log axis; SI comment C1).
#   R23_5  Variance shares of log PFP-N with nested levels (03i RV9; comment C68).
# Reads   figures/Fig7b_pfp_by_n_rate.csv (04_figures.R); tables/F7b_curves_by_wave.csv (03m); tables/RV9_variance_nested.csv,
#         RV10_pfp_curve_fits.csv, RV10_pfp_curve_lines.csv, RV10b_pfp_curve_fits_by_period.csv, RV10b_pfp_curve_lines_by_period.csv, RV11_shape_curves.csv, RV11_shape_choice.csv;
#         interim/rv10_points.rds and interim/r3_yield_by_group.rds (plot level; not in git)
# Writes  figures/report/R23_1_fig7b_axes.{png,pdf}, R23_1b_fig7b_linear_by_wave.{png,pdf}, R23_2b_pfp_cloud_fits_by_period.{png,pdf} ... R23_5_variance_nested.{png,pdf}, each with _data.csv
#         (summaries only; plot-level points stay in interim/ because of the survey terms of use)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04h_figures_review_23h.R")    (after 03m, 04_figures.R and 03i)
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

# ---- R23_1b Fig. 7b on linear axes, one IHS curve per survey wave (owner 2026-12-22) -----------------------------
# a-e: one panel per wave, that wave's median line and IQR band, with the all-waves IHS line (grey, dashed) for reference;
# f: every wave's median line together, the all-waves line, and the crop-cut surveys and trials as in R23_1 a. Both axes
# linear; Malawi. One legend for the figure (from panel f); a-e share one y range (survey curves), f has its own (trial IQRs).
r7w <- tb("F7b_curves_by_wave.csv") |> dplyr::filter(region == "Malawi", drawn)
waves <- sort(unique(r7w$wave))
if (length(waves) == 0) stop("F7b_curves_by_wave.csv has no drawn Malawi window: rerun 03m", call. = FALSE)
ref_lab <- "IHS, all waves"
wave_col <- stats::setNames(grDevices::colorRampPalette(c("#9ec5f0", "#0d3f78"))(length(waves)), paste("IHS", waves))
line_col <- c(wave_col, stats::setNames("#9e9e9e", ref_lab))
r7w <- r7w |> dplyr::mutate(wave_lab = factor(paste("IHS", wave), names(wave_col)))
ref <- r7[r7$kind == "line", c("N_mid", "median")] |> dplyr::mutate(wave_lab = ref_lab)
xs <- ggplot2::scale_x_continuous(breaks = seq(0, 150, 25), limits = c(10, 155))
xl <- "N rate (kg N ha⁻¹)"; yl <- "PFP-N (kg kg⁻¹)"
ttl <- ggplot2::theme(plot.title = ggplot2::element_text(size = 7, face = "bold"))
ymax_w <- max(r7w$q75, na.rm = TRUE) * 1.03
panel_w <- function(w, tag) {
  dw <- r7w[r7w$wave == w, ]
  ggplot2::ggplot(dw, ggplot2::aes(N_mid, median)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = q25, ymax = q75), fill = wave_col[[paste("IHS", w)]], alpha = 0.2, colour = NA) +
    ggplot2::geom_line(data = ref, colour = line_col[[ref_lab]], linetype = "22", linewidth = 0.4) +
    ggplot2::geom_line(colour = wave_col[[paste("IHS", w)]], linewidth = 0.6) +
    ggplot2::scale_y_continuous(limits = c(0, ymax_w), expand = ggplot2::expansion(c(0, 0))) +
    ggplot2::labs(x = xl, y = yl, tag = tag, title = paste("IHS", w)) + xs + theme_pub() + ttl
}
tr_of <- r7[r7$src == "On-farm trials", ]; tr_os <- r7[r7$src == "On-station trials", ]; pt <- r7[r7$src == "Crop-cut surveys", ]
pts_src <- c("Crop-cut surveys", "On-farm trials", "On-station trials")
g_all <- ggplot2::ggplot(mapping = ggplot2::aes(N_mid, median)) +
  ggplot2::geom_line(data = ref, ggplot2::aes(linetype = wave_lab, colour = wave_lab), linewidth = 0.4) +
  ggplot2::geom_line(data = r7w, ggplot2::aes(colour = wave_lab, linetype = wave_lab), linewidth = 0.6) +
  ggplot2::geom_linerange(data = tr_of, ggplot2::aes(ymin = q25, ymax = q75), colour = src_col[["On-farm trials"]], linewidth = 0.45) +
  ggplot2::geom_linerange(data = tr_os, ggplot2::aes(ymin = q25, ymax = q75), colour = src_col[["On-station trials"]], linewidth = 0.45) +
  ggplot2::geom_point(data = dplyr::bind_rows(pt, tr_of, tr_os), ggplot2::aes(shape = src, fill = src), colour = "#333333", size = 1.5, stroke = 0.4) +
  ggplot2::scale_colour_manual(values = line_col, breaks = names(line_col), name = NULL) +
  ggplot2::scale_linetype_manual(values = c(stats::setNames(rep("solid", length(waves)), names(wave_col)), stats::setNames("22", ref_lab)),
                                 breaks = names(line_col), name = NULL) +
  ggplot2::scale_shape_manual(values = c(`Crop-cut surveys` = 22, `On-farm trials` = 21, `On-station trials` = 24), breaks = pts_src, name = NULL) +
  ggplot2::scale_fill_manual(values = src_col[pts_src], breaks = pts_src, name = NULL) +
  ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.03))) +
  ggplot2::labs(x = xl, y = yl, tag = letters[length(waves) + 1], title = "All waves and other sources") + xs + theme_pub() + ttl +
  ggplot2::guides(colour = ggplot2::guide_legend(order = 1, nrow = 1), linetype = ggplot2::guide_legend(order = 1, nrow = 1),
                  shape = ggplot2::guide_legend(order = 2, nrow = 1), fill = ggplot2::guide_legend(order = 2, nrow = 1))
g1b <- patchwork::wrap_plots(c(lapply(seq_along(waves), function(i) panel_w(waves[i], letters[i])), list(g_all)), ncol = 3) +
  patchwork::plot_layout(guides = "collect") &
  ggplot2::theme(legend.position = "bottom", legend.box = "vertical", legend.key.width = grid::unit(6, "mm"))
d1b <- dplyr::bind_rows(r7w |> dplyr::transmute(series = as.character(wave_lab), wave, N_mid, n, median, q25, q75),
                        r7 |> dplyr::transmute(series = as.character(src), wave = NA_integer_, N_mid, n, median, q25, q75))
save_fig(g1b, "R23_1b_fig7b_linear_by_wave", d1b, h_mm = 130)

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

# ---- R23_2b the same cloud, both axes linear, one pair of curves per IHS wave and per crop-cut survey (owner 2026-12-22) ----
# a: national surveys (IHS cross-sections), plots faint, curves per wave (blue ramp); b: crop-cut surveys, plots and curves
# per survey (EiA 2022/23, AIDI 2023/24; orange shades); c: every period's curves together, no points. Solid = hyperbola
# PFP = a/N + b, dashed = power PFP = a N^c, both fitted per period in 03i (RV10b). y axis cut at the 99th percentile, as R23_2 a.
lines_p <- tb("RV10b_pfp_curve_lines_by_period.csv"); fits_p <- tb("RV10b_pfp_curve_fits_by_period.csv")
if (!"period" %in% names(pts)) stop("interim/rv10_points.rds has no period column: rerun 03i", call. = FALSE)
per_ihs <- sort(unique(lines_p$period[lines_p$source == "National surveys (IHS)"]))
per_cc  <- sort(unique(lines_p$period[lines_p$source != "National surveys (IHS)"]), decreasing = TRUE)   # "EiA 2022/23" before "AIDI 2023/24"
per_cc  <- per_cc[order(as.integer(sub(".*(\\d{4})/\\d{2}$", "\\1", per_cc)))]                            # by harvest season
per_col <- c(stats::setNames(grDevices::colorRampPalette(c("#9ec5f0", "#0d3f78"))(length(per_ihs)), per_ihs),
             stats::setNames(grDevices::colorRampPalette(c("#f9a66e", "#b5470f"))(length(per_cc)), per_cc))
lines_p <- lines_p |> dplyr::mutate(period = factor(period, names(per_col)))
pts_p <- pts |> dplyr::mutate(period = factor(period, names(per_col)))
lt <- ggplot2::scale_linetype_manual(values = c(hyperbola = "solid", power = "22"),
                                     labels = c(hyperbola = "PFP = a/N + b", power = "PFP = a·N^c"), name = NULL)
xs2 <- ggplot2::scale_x_continuous(breaks = seq(0, 300, 50), limits = c(0, 160))
cloud_p <- function(src, tag, ttl_txt, show_pts = TRUE, colour_legend = FALSE) {   # one colour legend per figure: from panel c (every curve)
  pp <- if (is.null(src)) pts_p[0, ] else pts_p[pts_p$group %in% src, ]
  ll <- if (is.null(src)) lines_p else lines_p[lines_p$source %in% src, ]
  big <- !identical(src, "National surveys (IHS)")
  ggplot2::ggplot(mapping = ggplot2::aes(N_rate, pfp, colour = period)) +
    (if (show_pts) ggplot2::geom_point(data = pp, size = if (big) 0.9 else 0.35, alpha = if (big) 0.5 else 0.08, stroke = 0)) +
    ggplot2::geom_line(data = ll, ggplot2::aes(linetype = curve), linewidth = 0.6) +
    ggplot2::scale_colour_manual(values = per_col, breaks = names(per_col), drop = FALSE, name = NULL,
                                 guide = if (colour_legend) ggplot2::guide_legend(order = 1, nrow = 1, override.aes = list(linetype = "solid")) else "none") +
    lt + xs2 + ggplot2::coord_cartesian(ylim = c(0, ycap)) +
    ggplot2::labs(x = "N rate (kg N ha⁻¹)", y = "PFP-N (kg kg⁻¹)", tag = tag, title = ttl_txt) + theme_pub() +
    ggplot2::theme(plot.title = ggplot2::element_text(size = 7, face = "bold"))
}
g2b <- (cloud_p("National surveys (IHS)", "a", "National surveys (IHS), by wave") |
        cloud_p(setdiff(unique(pts$group), "National surveys (IHS)"), "b", "Crop-cut surveys, by survey") |
        cloud_p(NULL, "c", "All curves", show_pts = FALSE, colour_legend = TRUE)) +
  patchwork::plot_layout(guides = "collect") &
  ggplot2::theme(legend.position = "bottom", legend.box = "vertical", legend.key.width = grid::unit(6, "mm"))
save_fig(g2b, "R23_2b_pfp_cloud_fits_by_period", fits_p, h_mm = 90)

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
