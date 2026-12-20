# ==============================================================================
# 04f_figures_review.R - supplementary figures for the owner's comments on draft
# 2026-12-14_09h (183 mm wide, 7 pt, same style as 04_figures.R)
# ------------------------------------------------------------------------------
# What it does
#   SR7  Local trend of PFP-N by region (comments 95, 123). (a) Mean of the
#        local slopes of Fig. 4a in each region (North, Central, South), median
#        and 95% interval of 500 draws; (b) differences between regions. Solid
#        symbol = interval excludes zero, open = it includes zero.
#   SR8  Order of the robustness ladder (comment 97). (a) Trend of PFP-N after
#        each step for all 24 orders of the four decisions (grey) and for the
#        order used in the paper (black); (b) effect of each decision: average
#        over all orders (Shapley value, point) and smallest to largest effect
#        (bar).
# Reads   pfpn_manuscript/tables/RV3_svc_regions.csv, RV4_ladder_orders.csv,
#         RV4_ladder_shapley.csv (from 03h_review_checks.R)
# Writes  pfpn_manuscript/figures/supplement/SR7_local_trend_regions.{png,pdf},
#         SR8_ladder_orders.{png,pdf}, and the data behind each (_data.csv)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04f_figures_review.R")   (after 03h)
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg"))
#         base packages: grDevices, grid, stats. Font Arial (Windows default).
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
sup <- p(cfg$paths$figures, "supplement"); dir.create(sup, showWarnings = FALSE, recursive = TRUE)
ink <- "#191919"; ink2 <- "#666666"; grid_col <- "#e6e6e6"; fam <- "Arial"
col <- c(blue = "#257de0", orange = "#f47230", aqua = "#00b894")
theme_pub <- function() {
  ggplot2::theme_classic(base_size = 7, base_family = fam) +
    ggplot2::theme(text = ggplot2::element_text(colour = ink), axis.text = ggplot2::element_text(colour = ink2, size = 6),
                   axis.title = ggplot2::element_text(colour = ink, size = 7), axis.line = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                   axis.ticks = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                   panel.grid.major.x = ggplot2::element_line(colour = grid_col, linewidth = 0.25),
                   legend.text = ggplot2::element_text(size = 6, colour = ink), legend.key.size = grid::unit(3, "mm"),
                   plot.tag = ggplot2::element_text(face = "bold", size = 8))
}
save_fig <- function(g, name, w_mm = 183, h_mm = 75) {
  ggplot2::ggsave(file.path(sup, paste0(name, ".png")), g, width = w_mm, height = h_mm, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(file.path(sup, paste0(name, ".pdf")), g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  message("written ", file.path(sup, paste0(name, ".png")), " and .pdf")
}

# ---- SR7 local trend by region ----------------------------------------------------------------------------
r3 <- tb("RV3_svc_regions.csv") |> dplyr::filter(!is.na(pct_year)) |>
  dplyr::mutate(panel = ifelse(grepl("^mean local slope", quantity), "Mean local trend", "Difference between regions"),
                lab = sub("^mean local slope, ", "", sub("^difference, ", "", quantity)),
                sig = ifelse(high < 0 | low > 0, "95% interval excludes 0", "95% interval includes 0"))
stopifnot(nrow(r3) == 6)
readr::write_csv(r3, file.path(sup, "SR7_local_trend_regions_data.csv"))
# one faceted plot so that the two panels share a single legend; panel letters as strip labels
r3 <- r3 |> dplyr::mutate(sig = factor(sig, c("95% interval excludes 0", "95% interval includes 0")),
                          lab = sub(" minus ", " − ", lab),
                          panel = factor(ifelse(panel == "Mean local trend", "a  Mean local trend (% per year)",
                                                "b  Difference between regions (percentage points per year)"),
                                         c("a  Mean local trend (% per year)", "b  Difference between regions (percentage points per year)")))
r3$lab <- factor(r3$lab, rev(unique(r3$lab)))
g7 <- ggplot2::ggplot(r3, ggplot2::aes(pct_year, lab)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_errorbar(ggplot2::aes(xmin = low, xmax = high), width = 0, linewidth = 0.5, colour = ink, orientation = "y") +
  ggplot2::geom_point(ggplot2::aes(shape = sig), size = 1.8, fill = "white", stroke = 0.6, colour = ink) +
  ggplot2::scale_shape_manual(values = c(`95% interval excludes 0` = 16, `95% interval includes 0` = 21), name = NULL, drop = FALSE) +
  ggplot2::facet_wrap(~panel, scales = "free") +
  ggplot2::labs(x = NULL, y = NULL) + theme_pub() +
  ggplot2::theme(legend.position = "bottom", strip.background = ggplot2::element_blank(),
                 strip.text = ggplot2::element_text(face = "bold", size = 7, hjust = 0))
save_fig(g7, "SR7_local_trend_regions", h_mm = 60)

# ---- SR8 order of the ladder ----------------------------------------------------------------------------------
lab4 <- c(none = "Label units only", H = "H conversion factors", M = "M error corrections", S = "S sole maize", F = "F flags and outliers")
o <- tb("RV4_ladder_orders.csv")
sh <- tb("RV4_ladder_shapley.csv") |> dplyr::mutate(lab = factor(lab4[added], rev(lab4[c("H", "M", "S", "F")])))
readr::write_csv(o, file.path(sup, "SR8_ladder_orders_data.csv"))
g8a <- ggplot2::ggplot(o, ggplot2::aes(step, pct_year, group = order_id)) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_line(data = dplyr::filter(o, !main_order), colour = "#bdbdbd", linewidth = 0.35) +
  ggplot2::geom_line(data = dplyr::filter(o, main_order), colour = ink, linewidth = 0.7) +
  ggplot2::geom_point(data = dplyr::filter(o, main_order), colour = ink, size = 1.4) +
  ggplot2::scale_x_continuous(breaks = 0:4, labels = c("0 (L1)", "1", "2", "3", "4 (L5)")) +
  ggplot2::labs(x = "Decisions added", y = "Trend in PFP-N (% per year)", tag = "a") +
  theme_pub() + ggplot2::theme(panel.grid.major.x = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_line(colour = grid_col, linewidth = 0.25))
pts8 <- dplyr::bind_rows(dplyr::transmute(sh, lab, x = shapley_pct_points, kind = "Average over 24 orders"),
                         dplyr::transmute(sh, lab, x = effect_in_main_order, kind = "Order used in the paper"))
g8b <- ggplot2::ggplot(sh, ggplot2::aes(y = lab)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_errorbarh(ggplot2::aes(xmin = min_effect, xmax = max_effect), height = 0, linewidth = 0.5, colour = "#bdbdbd") +
  ggplot2::geom_point(data = pts8, ggplot2::aes(x = x, shape = kind, colour = kind), size = 1.8, stroke = 0.7) +
  ggplot2::scale_shape_manual(values = c(`Average over 24 orders` = 16, `Order used in the paper` = 4), name = NULL) +
  ggplot2::scale_colour_manual(values = c(`Average over 24 orders` = ink, `Order used in the paper` = col[["orange"]]), name = NULL) +
  ggplot2::labs(x = "Effect on the trend (percentage points per year)", y = NULL, tag = "b") +
  theme_pub() + ggplot2::theme(legend.position = "bottom")
save_fig(g8a + g8b + patchwork::plot_layout(widths = c(1, 1.1)), "SR8_ladder_orders", h_mm = 65)

# ------------------------------- END OF SCRIPT --------------------------------
