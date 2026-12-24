# ==============================================================================
# 04x_fig9_slope_level.R - Fig. 9: do soil and management change the yield without N, or the response to N?
#                          (owner DH 2026-12-24, round 5; replaces the reading of 04w, which had no plot with 0 N)
# ------------------------------------------------------------------------------
# What it does
#   a-c  Fitted yield against N rate per class of farmer-rated soil quality, erosion and seed rate, plots with 0 N included.
#        Straight line, own intercept and own slope per class (model C of 03x), other covariates at the sample mean; band = 95% CI.
#   d    Six factors in farmers' fields, each class against its reference: difference in yield at 0 N (kg/ha), and difference in the
#        response to N (kg grain per kg N). 95% CI = bootstrap over EAs (Wald where the bootstrap was not run).
#   e    The same two quantities in the three trials that cross a practice with N and keep a 0 N plot (03y); 95% CI clustered by place x season.
#   Filled symbol = the 95% CI excludes 0. Farmers' fields: associations, not causal effects.
# Reads   tables/RV18b_slope_level_estimates.csv, RV18d_curves_by_class.csv (03x), RV19_trials_slope_level.csv (03y); params/config.yml
# Writes  figures/Fig9_slope_level.{png,pdf,csv}; figures/report/Fig9_slope_level_talk.png (panels a-c only, larger text for a slide)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04x_fig9_slope_level.R")   (about 20 seconds; after 03x and 03y)
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "scales", "ragg"))
#         base packages: grid, grDevices, stats. Font Arial
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "scales", "ragg")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg(); p <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # theme_nf(), save_fig_nf(), NF
rd <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)

# ---- 1. data -------------------------------------------------------------------------------------------------------------------
FAC <- c("farmer soil quality" = "Soil quality\n(vs good)", "farmer-reported erosion" = "Erosion\n(vs none/low)", "seed rate tercile" = "Seed rate\n(vs low)",
         "number of weedings" = "Weedings\n(vs 2)", "first weeding" = "First weeding\n(vs \u2264 2 weeks)", "SoilGrids SOC tercile (EA)" = "Soil organic C\n(vs low)")
short <- function(x) sub(" weedings$", "", sub("^(erosion|seed rate|SOC|first weeding) ", "", x))
QU <- c("gap at 0 N (kg/ha)" = "Yield without N\n(kg ha\u207b\u00b9)", "slope difference" = "Response to N\n(kg grain per kg N)")
est <- rd("RV18b_slope_level_estimates.csv") |> dplyr::filter(form == "straight line", model == "alone, mixed model", quantity %in% names(QU))
if (all(c("boot_low", "boot_high") %in% names(est))) est <- dplyr::mutate(est, low = dplyr::coalesce(boot_low, low), high = dplyr::coalesce(boot_high, high)) else message("NOTE: no bootstrap CI in RV18b, Wald CI drawn")
if (!all(est$factor %in% names(FAC))) stop("factor names in RV18b not known here: ", paste(setdiff(est$factor, names(FAC)), collapse = ", "), call. = FALSE)
d <- est |> dplyr::transmute(part = "d", factor = factor(FAC[factor], FAC), class = short(class), quantity = factor(QU[quantity], QU), estimate, low, high)
LEV <- c("fair", "poor", "moderate", "mid", "high", "0-1", "3+", "> 2 weeks")
if (!all(d$class %in% LEV)) stop("class names not known here: ", paste(setdiff(d$class, LEV), collapse = ", "), call. = FALSE)
d$class <- factor(d$class, rev(LEV))
TR <- c("Tillage and mulch" = "Tillage\n(vs ridges)", "Gliricidia intercrop" = "Gliricidia\n(vs none)", "P supply" = "P supply\n(vs without P)")
TC <- c("no-till + mulch" = "no-till, mulch", "no-till, no mulch" = "no-till, bare", "Gliricidia" = "intercropped", "with P" = "with P")
e <- rd("RV19_trials_slope_level.csv") |> dplyr::filter(quantity %in% names(QU)) |>
  dplyr::transmute(part = "e", factor = factor(TR[experiment], TR), class = factor(TC[class], rev(TC)), quantity = factor(QU[quantity], QU), estimate, low, high)
stopifnot(!anyNA(e$factor), !anyNA(e$class), nrow(e) == 8, nrow(d) == 20 || nrow(d) == 2 * nrow(dplyr::distinct(d, factor, class)))
cu <- rd("RV18d_curves_by_class.csv") |> dplyr::filter(form == "straight line", factor %in% names(FAC)[1:3]) |> dplyr::mutate(class = short(class))

# ---- 2. panels -----------------------------------------------------------------------------------------------------------------
PC <- list("farmer soil quality" = c(good = "#1b7837", fair = "#d9a400", poor = "#b2182b"), "farmer-reported erosion" = c("none/low" = "#1b7837", moderate = "#d9a400", high = "#b2182b"),
           "seed rate tercile" = c(low = "#9ecae1", mid = "#4292c6", high = "#08306b"))
TI <- c("farmer soil quality" = "Soil quality", "farmer-reported erosion" = "Erosion", "seed rate tercile" = "Seed rate")
ymax <- max(cu$high)
curve <- function(v, tag, bs = 7) {
  z <- cu[cu$factor == v, ]; miss <- setdiff(z$class, names(PC[[v]])); if (length(miss) > 0) stop("curve class not known: ", paste(miss, collapse = ", "), call. = FALSE)
  z$class <- factor(z$class, names(PC[[v]]))
  ggplot2::ggplot(z, ggplot2::aes(N, yield, colour = class, fill = class)) + ggplot2::geom_ribbon(ggplot2::aes(ymin = low, ymax = high), alpha = 0.13, colour = NA) +
    ggplot2::geom_line(linewidth = 0.7) + ggplot2::scale_colour_manual(values = PC[[v]], name = TI[[v]]) + ggplot2::scale_fill_manual(values = PC[[v]], name = TI[[v]]) +
    ggplot2::scale_x_continuous(breaks = c(0, 50, 100, 150), expand = ggplot2::expansion(c(0.01, 0.03))) +
    ggplot2::scale_y_continuous(labels = scales::label_comma(), limits = c(0, ymax), expand = ggplot2::expansion(c(0, 0.03))) +
    ggplot2::labs(x = "N rate (kg N ha\u207b\u00b9)", y = if (tag == "a") "Maize yield (kg ha\u207b\u00b9)" else NULL, tag = tag) + theme_nf() +
    ggplot2::theme(legend.position = "inside", legend.position.inside = c(0.03, 0.99), legend.justification = c(0, 1), legend.background = ggplot2::element_blank())
}
forest <- function(z, tag, leg) ggplot2::ggplot(z, ggplot2::aes(estimate, class)) + ggplot2::geom_vline(xintercept = 0, colour = NF$ink2, linewidth = 0.3) +
  ggplot2::geom_linerange(ggplot2::aes(xmin = low, xmax = high), colour = "#3b4a5a", linewidth = 0.45) +
  ggplot2::geom_point(ggplot2::aes(fill = factor(ifelse(low > 0 | high < 0, "Excludes 0", "Includes 0"), c("Excludes 0", "Includes 0"))), shape = 21, colour = "#3b4a5a", size = 1.8, stroke = 0.6, show.legend = TRUE) +
  ggplot2::facet_grid(factor ~ quantity, scales = "free", space = "free_y", switch = "y") +
  ggplot2::scale_fill_manual(values = c("Excludes 0" = "#3b4a5a", "Includes 0" = "white"), name = "95% CI", drop = FALSE) +
  ggplot2::scale_x_continuous(breaks = scales::breaks_extended(4), labels = scales::label_comma()) + ggplot2::labs(x = NULL, y = NULL, tag = tag) + theme_nf() +
  ggplot2::theme(strip.placement = "outside", strip.text.y.left = ggplot2::element_text(angle = 0, hjust = 1, size = 6), legend.position = if (leg) "bottom" else "none",
                 panel.spacing.x = grid::unit(4, "mm"), panel.spacing.y = grid::unit(1.2, "mm"), panel.grid.major.y = ggplot2::element_blank(),
                 panel.grid.major.x = ggplot2::element_line(colour = NF$grid, linewidth = 0.25))
top <- patchwork::wrap_plots(curve(names(FAC)[1], "a"), curve(names(FAC)[2], "b"), curve(names(FAC)[3], "c"), nrow = 1)
bottom <- patchwork::wrap_plots(forest(d, "d", TRUE), forest(e, "e", FALSE), nrow = 1, widths = c(1, 1))
save_fig_nf(patchwork::wrap_plots(patchwork::wrap_elements(full = top), patchwork::wrap_elements(full = bottom), ncol = 1, heights = c(0.42, 0.58)), "Fig9_slope_level", p(cfg$paths$figures), w_mm = 183, h_mm = 150,
            data = dplyr::bind_rows(cu |> dplyr::transmute(part = "a-c", factor, class, quantity = "fitted yield (kg/ha)", N, estimate = yield, low, high),
                                    dplyr::bind_rows(d, e) |> dplyr::mutate(dplyr::across(c(factor, class, quantity), function(v) gsub("\n", " ", as.character(v))))))
dir.create(p(cfg$paths$figures, "report"), showWarnings = FALSE)
ggplot2::ggsave(p(cfg$paths$figures, "report", "Fig9_slope_level_talk.png"), top, width = 150, height = 62, units = "mm", dpi = 500, bg = "white", device = ragg::agg_png)
# ------------------------------- END OF SCRIPT --------------------------------
