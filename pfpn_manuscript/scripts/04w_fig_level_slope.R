# ==============================================================================
# 04w_fig_level_slope.R - do soil and management move the level of the response to N, or its slope?
#                         (owner 2026-12-23; talk slide 13 and personal report section 9d)
# ------------------------------------------------------------------------------
# What it does
#   a  Yield against N rate by the farmer's rating of the soil, both axes on a log scale: with yield = A x N^b the lines are straight,
#      A sets their height (level) and b their slope. Parallel lines = same % response to N. Line = mean yield, band = 95% CI (model C of 03t).
#   b  Six soil and management factors, each class against its reference class. Left: yield gap at the same N rate (%, model B).
#      Right: how much that gap changes from 30 to 100 kg N/ha (%, model C). Zero = same slope. Filled = the 95% CI excludes 0.
#   Fertilised IHS plots 2013-2019 (10-300 kg N/ha). Associations, not causal effects.
# Reads   tables/RV14c_response_by_class.csv, RV14e_class_levels.csv, RV14h_class_slopes.csv (03t); params/config.yml
# Writes  figures/report/R23_6_level_slope.{png,pdf,csv} (report) and R23_6_level_slope_talk.png (same graph, larger text for a slide)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04w_fig_level_slope.R")   (about 15 seconds; after 03t)
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here", "ggplot2", "patchwork", "scales", "ragg"))
#         base packages: grid, grDevices. Font Arial
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "tibble", "yaml", "here", "ggplot2", "patchwork", "scales", "ragg")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg(); p <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # theme_nf(), NF
rd  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
out <- function(f) p(cfg$paths$figures, "report", f)

# ---- 1. data -------------------------------------------------------------------------------------------------------------------
curves <- rd("RV14c_response_by_class.csv") |> dplyr::filter(classifier == "farmer soil quality") |>
  dplyr::mutate(class = factor(class, c("good", "fair", "poor")))
lev <- rd("RV14e_class_levels.csv"); slo <- rd("RV14h_class_slopes.csv")
stopifnot(nrow(curves) == 12, nrow(lev) == nrow(slo), dplyr::n_distinct(slo$N_from, slo$N_to) == 1)
PAN <- c("Gap in yield level,\nsame N rate (%)", paste0("Change in the gap from\n", slo$N_from[1], " to ", slo$N_to[1], " kg N ha\u207b\u00b9 (%)"))
FAC <- c("farmer soil quality" = "Soil quality\n(vs good)", "farmer-reported erosion" = "Erosion\n(vs none/low)", "seed rate tercile" = "Seed rate\n(vs low)",
         "number of weedings" = "Weedings\n(vs 2)", "first weeding" = "First weeding\n(vs \u2264 2 weeks)", "SoilGrids SOC tercile (EA)" = "Soil organic C\n(vs low)")
short <- function(x) sub(" weedings$", "", sub("^(erosion|seed rate|SOC|first weeding) ", "", x))
d <- dplyr::bind_rows(
  lev |> dplyr::transmute(classifier, class, reference, plots, panel = PAN[1], estimate = pct_vs_reference, low, high),
  slo |> dplyr::transmute(classifier, class, reference, plots, panel = PAN[2], estimate = gap_change_pct, low = gap_low, high = gap_high)) |>
  dplyr::mutate(factor = factor(FAC[classifier], FAC), panel = factor(panel, PAN),
                label = factor(short(class), rev(c("fair", "moderate", "mid", "0-1", "3+", "> 2 weeks", "poor", "high"))),
                ci95 = ifelse(low > 0 | high < 0, "Excludes 0", "Includes 0"))
stopifnot(!anyNA(d$factor), !anyNA(d$label))

# ---- 2. figure -----------------------------------------------------------------------------------------------------------------
COL <- c(good = "#1b7837", fair = "#d9a400", poor = "#b2182b"); INK <- "#3b4a5a"
draw <- function(strip_size) {
  a <- ggplot2::ggplot(curves, ggplot2::aes(N, yield, colour = class, fill = class)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = yield_low, ymax = yield_high), alpha = 0.12, colour = NA) + ggplot2::geom_line(linewidth = 0.7) +
    ggplot2::scale_x_log10(breaks = c(25, 50, 100, 150)) + ggplot2::scale_y_log10(breaks = c(500, 750, 1000, 1500), labels = scales::label_comma()) +
    ggplot2::scale_colour_manual(values = COL, name = "Soil quality") + ggplot2::scale_fill_manual(values = COL, name = "Soil quality") +
    ggplot2::labs(x = "N rate (kg N ha\u207b\u00b9)", y = "Maize yield (kg ha\u207b\u00b9)", tag = "a") + theme_nf() +
    ggplot2::theme(legend.position = "bottom", legend.title.position = "top")
  b <- ggplot2::ggplot(d, ggplot2::aes(estimate, label)) + ggplot2::geom_vline(xintercept = 0, colour = NF$ink2, linewidth = 0.3) +
    ggplot2::geom_linerange(ggplot2::aes(xmin = low, xmax = high), colour = INK, linewidth = 0.45) +
    ggplot2::geom_point(ggplot2::aes(fill = ci95), shape = 21, colour = INK, size = 1.9, stroke = 0.6) +
    ggplot2::facet_grid(factor ~ panel, scales = "free_y", space = "free_y", switch = "y") +
    ggplot2::scale_fill_manual(values = c("Excludes 0" = INK, "Includes 0" = "white"), name = "95% CI") +
    ggplot2::labs(x = NULL, y = NULL, tag = "b") + theme_nf() +
    ggplot2::theme(strip.placement = "outside", strip.text.y.left = ggplot2::element_text(angle = 0, hjust = 1, size = strip_size), legend.position = "bottom",
                   legend.title.position = "top", panel.spacing.x = grid::unit(4, "mm"), panel.grid.major.y = ggplot2::element_blank(),
                   panel.grid.major.x = ggplot2::element_line(colour = NF$grid, linewidth = 0.25))
  patchwork::wrap_plots(a, b, widths = c(0.36, 0.64))
}
ggplot2::ggsave(out("R23_6_level_slope.png"), draw(6.3), width = 183, height = 98, units = "mm", dpi = 400, bg = "white", device = ragg::agg_png)
ggplot2::ggsave(out("R23_6_level_slope.pdf"), draw(6.3), width = 183, height = 98, units = "mm", bg = "white", device = grDevices::cairo_pdf)
ggplot2::ggsave(out("R23_6_level_slope_talk.png"), draw(6.3), width = 150, height = 96, units = "mm", dpi = 500, bg = "white", device = ragg::agg_png)
readr::write_csv(dplyr::bind_rows(
  curves |> dplyr::transmute(part = "a", factor = classifier, class = as.character(class), reference = NA, plots, x = "yield (kg/ha)", N, estimate = yield, low = yield_low, high = yield_high),
  d |> dplyr::transmute(part = "b", factor = classifier, class, reference, plots, x = gsub("\n", " ", as.character(panel)), N = NA, estimate, low, high)),
  out("R23_6_level_slope.csv"))
message("written: ", out("R23_6_level_slope.png"))
# ------------------------------- END OF SCRIPT --------------------------------
