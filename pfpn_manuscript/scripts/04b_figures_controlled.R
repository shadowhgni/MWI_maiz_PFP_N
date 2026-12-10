# ==============================================================================
# 04b_figures_controlled.R - figures of the controlled trend (03c_controlled_trend.R)
# ------------------------------------------------------------------------------
# What it does (183 mm wide, 7 pt, same style as 04_figures.R)
#   Fig 7  Controlled trend. Change from 2010 (%, back-transformed from the log
#          model, 95% CI) in PFP-N, yield and N rate at each survey round,
#          Model 1 (sdmTMB: round effects + spatial random field, IHS weights).
#          Blue = no controls, orange = tier 1 controls (rainfall/water stress
#          SPEI Jan-Mar, growing degree days, organic fertiliser, planting
#          month, improved seed), on the same plots. Solid symbol = CI
#          excludes 0; open = it does not. Text = per-year trend (% per year).
#   Fig 8  (a) Local trend of PFP-N (% per year) from Model 2 (spatially
#          varying slope), cells within config svc_map_max_km (60 km) of a field location;
#          (b) per-year trend of PFP-N with controls across estimators and
#          robustness checks (solid = CI excludes 0).
# Reads   pfpn_manuscript/tables/C1_controlled_trend.csv, C2_wave_effects.csv,
#         C5_robustness_controlled.csv; interim/svc_grid.rds;
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds
# Writes  pfpn_manuscript/figures/Fig7_controlled_trend.{png,pdf},
#         Fig8_local_trend_and_checks.{png,pdf}
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04b_figures_controlled.R")   (after 03c)
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork",
#           "sf", "terra", "ragg", "tibble", "scales"))
#         base packages: grDevices, grid, stats. Font Arial (Windows default).
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "ragg", "tibble", "scales")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

cfg <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
p   <- function(...) here::here(...)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
fig_dir <- p(cfg$paths$figures)

col <- c(blue = "#257de0", orange = "#f47230")
ink <- "#191919"; ink2 <- "#666666"; grid_col <- "#e6e6e6"; fam <- "Arial"
theme_pub <- function() {
  ggplot2::theme_classic(base_size = 7, base_family = fam) +
    ggplot2::theme(text = ggplot2::element_text(colour = ink),
                   axis.text = ggplot2::element_text(colour = ink2, size = 6),
                   axis.title = ggplot2::element_text(colour = ink, size = 7),
                   axis.line = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                   axis.ticks = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                   panel.grid.major.y = ggplot2::element_line(colour = grid_col, linewidth = 0.25),
                   strip.background = ggplot2::element_blank(),
                   strip.text = ggplot2::element_text(face = "bold", size = 7, hjust = 0),
                   legend.text = ggplot2::element_text(size = 6, colour = ink),
                   legend.title = ggplot2::element_text(size = 6.5, colour = ink),
                   legend.key.size = grid::unit(3, "mm"),
                   plot.tag = ggplot2::element_text(face = "bold", size = 8))
}
save_fig <- function(g, name, w_mm = 183, h_mm = 90) {
  ggplot2::ggsave(file.path(fig_dir, paste0(name, ".png")), g, width = w_mm, height = h_mm, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(file.path(fig_dir, paste0(name, ".pdf")), g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  message("written ", file.path(fig_dir, paste0(name, ".png")), " and .pdf")
}
spec_lab <- c(uncontrolled = "No controls", `tier 1` = "Controls (tier 1)")
spec_col <- c(`No controls` = col[["blue"]], `Controls (tier 1)` = col[["orange"]])
out_lev <- c("PFP-N", "Yield", "N rate")

# ---- Fig 7 -------------------------------------------------------------------------------------
w <- tb("C2_wave_effects.csv") |>
  dplyr::filter(model == "Model 1 sdmTMB", controls %in% names(spec_lab)) |>
  dplyr::mutate(spec = factor(spec_lab[controls], spec_lab), outcome = factor(outcome, out_lev),
                x = wave + ifelse(spec == spec_lab[["tier 1"]], 0.45, -0.45) * 0.5,
                sig = ifelse(wave == 2010, "reference (2010)", ifelse(ci_high < 0 | ci_low > 0, "CI excludes 0", "CI includes 0")),
                pct_low = ifelse(wave == 2010, NA, pct_low), pct_high = ifelse(wave == 2010, NA, pct_high))
tr <- tb("C1_controlled_trend.csv") |>
  dplyr::filter(model == "Model 1 sdmTMB, spatial field", controls %in% names(spec_lab), quantity == "per-year trend") |>
  dplyr::mutate(spec = factor(spec_lab[controls], spec_lab), outcome = factor(outcome, out_lev),
                txt = sprintf("%s: %+.2f%% per year (%+.2f to %+.2f)", spec, pct, pct_low, pct_high))
lab <- tr |> dplyr::arrange(outcome, spec) |> dplyr::group_by(outcome) |>
  dplyr::mutate(y = max(w$pct_high, na.rm = TRUE) * c(1.50, 1.32)[dplyr::row_number()]) |> dplyr::ungroup()
g7 <- ggplot2::ggplot(w, ggplot2::aes(x, pct, colour = spec)) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = pct_low, ymax = pct_high), width = 0, linewidth = 0.5, na.rm = TRUE) +
  ggplot2::geom_point(ggplot2::aes(shape = sig), size = 1.9, fill = "white", stroke = 0.6) +
  ggplot2::geom_text(data = lab, ggplot2::aes(x = 2009.2, y = y, label = txt, colour = spec), hjust = 0, size = 1.85,
                     family = fam, show.legend = FALSE) +
  ggplot2::facet_wrap(~outcome, nrow = 1) +
  ggplot2::scale_colour_manual(values = spec_col, name = NULL) +
  ggplot2::scale_shape_manual(values = c(`CI excludes 0` = 16, `CI includes 0` = 21, `reference (2010)` = 4), name = NULL) +
  ggplot2::scale_x_continuous(breaks = c(2010, 2013, 2016, 2019, 2024), limits = c(2009, 2025)) +
  ggplot2::labs(x = "Survey year (end of the rainy season, e.g. 2010 = 2009/10)",
                y = "Change from 2010 (%), 95% CI\nsdmTMB with spatial random field") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.spacing.x = ggplot2::unit(4, "mm"))
save_fig(g7, "Fig7_controlled_trend", h_mm = 85)

# ---- Fig 8 -------------------------------------------------------------------------------------
adm1 <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
svc <- readRDS(p(cfg$paths$interim, "svc_grid.rds"))
lim <- max(abs(stats::quantile(svc$pct_year, c(.02, .98))))
g8a <- ggplot2::ggplot() +
  ggplot2::geom_raster(data = svc, ggplot2::aes(lon, lat, fill = pct_year)) +
  ggplot2::geom_sf(data = adm1, fill = NA, colour = ink2, linewidth = 0.15) +
  ggplot2::scale_fill_gradient2(low = "#b2182b", mid = "#f2f2f2", high = "#2166ac", midpoint = 0, limits = c(-lim, lim),
                                oob = scales::squish, name = "Local trend\nof PFP-N\n(% per year)") +
  ggplot2::scale_x_continuous(breaks = c(33, 34, 35, 36)) +
  ggplot2::coord_sf(expand = FALSE) + ggplot2::labs(x = NULL, y = NULL, tag = "a") +
  theme_pub() + ggplot2::theme(axis.line = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_blank(),
                               legend.position = "inside", legend.position.inside = c(0.02, 0.02), legend.justification = c(0, 0))
c1 <- tb("C1_controlled_trend.csv") |> dplyr::filter(outcome == "PFP-N", quantity %in% c("per-year trend", "per-year trend (mean of local slopes)")) |>
  dplyr::mutate(model = ifelse(grepl("2013-2024", controls), paste(model, "(2013-2024 rounds)"), model)) |>
  dplyr::transmute(row = paste0(model, " | ", controls), controls, pct, pct_low, pct_high, group = "Estimator")
c5 <- tb("C5_robustness_controlled.csv") |>
  dplyr::mutate(check = ifelse(check == "no district fixed effects", "district fixed effects removed", paste(check, "(district FE)"))) |>
  dplyr::transmute(row = paste0(check, " | ", controls), controls, pct, pct_low, pct_high, group = "Robustness (fixest)")
fb <- dplyr::bind_rows(c1, c5) |>
  dplyr::mutate(spec = ifelse(grepl("^uncontrolled", controls), "No controls", ifelse(grepl("tier 2", controls), "Controls (tier 2, 2013-2024)", "Controls (tier 1)")),
                sig = ifelse(pct_high < 0 | pct_low > 0, "CI excludes 0", "CI includes 0"),
                lab = sub(" \\| .*$", "", row)) |>
  dplyr::filter(spec != "No controls" | group == "Estimator")
fb$lab <- factor(paste(fb$group, fb$lab, sep = ": "), levels = rev(unique(paste(fb$group, fb$lab, sep = ": "))))
g8b <- ggplot2::ggplot(fb, ggplot2::aes(pct, lab, colour = spec)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_errorbarh(ggplot2::aes(xmin = pct_low, xmax = pct_high), height = 0, linewidth = 0.45,
                          position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::geom_point(ggplot2::aes(shape = sig), size = 1.5, fill = "white", stroke = 0.5, position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::scale_colour_manual(values = c(`No controls` = col[["blue"]], `Controls (tier 1)` = col[["orange"]],
                                          `Controls (tier 2, 2013-2024)` = "#00b894"), name = NULL) +
  ggplot2::scale_shape_manual(values = c(`CI excludes 0` = 16, `CI includes 0` = 21), name = NULL) +
  ggplot2::labs(x = "Trend of PFP-N (% per year), 95% CI", y = NULL, tag = "b") +
  ggplot2::guides(colour = ggplot2::guide_legend(nrow = 2)) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", legend.box = "vertical", legend.justification = "right", panel.grid.major.y = ggplot2::element_blank(),
                               axis.text.y = ggplot2::element_text(size = 5.2))
save_fig(g8a + g8b + patchwork::plot_layout(widths = c(0.55, 1)), "Fig8_local_trend_and_checks", h_mm = 140)

# ------------------------------- END OF SCRIPT --------------------------------
