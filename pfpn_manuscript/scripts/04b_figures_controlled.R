# ==============================================================================
# 04b_figures_controlled.R - figures of the controlled trend (03c_controlled_trend.R)
# ------------------------------------------------------------------------------
# What it does (183 mm wide, 7 pt, same style as 04_figures.R)
#   Fig 3  Controlled trend (Fig 7 before the 2026-12-13 renumbering by citation order). Change from 2010 (%, back-transformed from the log
#          model, 95% CI) in PFP-N, yield and N rate at each survey round,
#          Model 1 (sdmTMB: round effects + spatial random field, IHS weights).
#          Blue = unadjusted, orange = covariate-adjusted (tier 1: rainfall/water stress
#          SPEI Jan-Mar, organic fertiliser, planting
#          month, seed type), on the same plots. Solid symbol = CI
#          excludes 0; open = it does not. Text = per-year trend (% per year).
#   Fig 4  (Fig 8 before 2026-12-13) (a) Local trend of PFP-N (% per year) from Model 2 (spatially
#          varying slope), cells within config svc_map_max_km (60 km) of a field location;
#          (b) per-year trend of PFP-N with controls across estimators and
#          robustness checks (solid = CI excludes 0); row "Spatial random forest (SHAP)" = slope of the
#          forest's SHAP value of survey year, 95% spatial-block bootstrap CI (03o, owner decision 2026-12-20, option A).
# Reads   pfpn_manuscript/tables/C1_controlled_trend.csv, C2_wave_effects.csv,
#         C5_robustness_controlled.csv, C7_rf_trend.csv (03o); interim/svc_grid.rds; interim/svc_grid_ci.rds (03h; dots in
#         Fig 4a = cells whose 95% interval excludes 0); interim/maize_mask.tif (03e, R7);
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds
# Writes  pfpn_manuscript/figures/supplement/SR5_controlled_trend.{png,pdf} (main Fig 3 until 2026-12-13),
#         Fig4_local_trend_and_checks.{png,pdf}, Fig4a_local_trend_masked.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04b_figures_controlled.R")   (after 03c and 03o)
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork",
#           "sf", "terra", "ragg", "tibble", "scales"))
#         base packages: grDevices, grid, stats. Font Arial (Windows default).
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "ragg", "tibble", "scales")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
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
# owner 2026-12-15 (comment C64): "unadjusted" vs "covariate-adjusted" instead of no controls / controls
spec_lab <- c(uncontrolled = "Unadjusted", `tier 1` = "Covariate-adjusted")
spec_col <- c(Unadjusted = col[["blue"]], `Covariate-adjusted` = col[["orange"]])
out_lev <- c("PFP-N", "Yield", "N rate")

# ---- Fig 3 (controlled trend) -------------------------------------------------------------------------------------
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

  ggplot2::facet_wrap(~outcome, nrow = 1) +
  ggplot2::scale_colour_manual(values = spec_col, name = NULL) +
  ggplot2::scale_shape_manual(values = c(`CI excludes 0` = 16, `CI includes 0` = 21, `reference (2010)` = 4), name = NULL) +
  ggplot2::scale_x_continuous(breaks = c(2010, 2013, 2016, 2019, 2024), limits = c(2009, 2025)) +
  ggplot2::labs(x = "Survey year", y = "Change from 2010 (%)") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.spacing.x = ggplot2::unit(4, "mm"))
save_fig(g7, "supplement/SR5_controlled_trend", h_mm = 85)   # moved to the Supplement (owner D3, 2026-12-14)

# ---- Fig 4 (local trend and checks) -------------------------------------------------------------------------------------
adm1 <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
svc <- readRDS(p(cfg$paths$interim, "svc_grid.rds"))
# maize mask (owner comment 122): keep cells where MapSPAM maize harvested area >= revision: maize_mask_min_share
# of the cell (mean of MapSPAM 2010, 2017, 2020; written by 03e_revision_checks.R, R7)
mask <- terra::rast(p(cfg$paths$interim, "maize_mask.tif"))
n0 <- nrow(svc)
svc <- svc[!is.na(terra::extract(mask, as.matrix(svc[, c("lon", "lat")]))[, 1]), ]
message("Fig 8a: ", nrow(svc), " of ", n0, " cells inside the maize mask")
# 95% interval of each cell's local trend (03h, RV3; owner comments 95, 123): dots on cells whose interval excludes
# zero, on every second cell in each direction so that the colour stays readable
ci <- readRDS(p(cfg$paths$interim, "svc_grid_ci.rds"))
svc <- svc |> dplyr::left_join(ci |> dplyr::select(lon, lat, pct_low, pct_high, class), by = c("lon", "lat"), relationship = "one-to-one")
if (anyNA(svc$class)) stop("svc_grid_ci.rds does not match svc_grid.rds: re-run 03h_review_checks.R after 03c")
readr::write_csv(svc[, c("lon", "lat", "pct_year", "pct_low", "pct_high", "class")], file.path(fig_dir, "Fig4a_local_trend_masked.csv"))   # data behind the panel
ix <- round((svc$lon - min(svc$lon)) / 0.05); iy <- round((svc$lat - min(svc$lat)) / 0.05)
dots <- svc[svc$class != "interval includes zero" & ix %% 2 == 0 & iy %% 2 == 0, ] |> dplyr::mutate(key = "95% interval excludes 0")
lim <- max(abs(stats::quantile(svc$pct_year, c(.02, .98))))
g8a <- ggplot2::ggplot() +
  ggplot2::geom_raster(data = svc, ggplot2::aes(lon, lat, fill = pct_year)) +
  ggplot2::geom_sf(data = adm1, fill = NA, colour = ink2, linewidth = 0.15) +
  ggplot2::geom_point(data = dots, ggplot2::aes(lon, lat, shape = key), size = 0.12, colour = ink) +
  ggplot2::scale_shape_manual(values = c(`95% interval excludes 0` = 16), name = NULL,
                              guide = ggplot2::guide_legend(override.aes = list(size = 0.8), order = 2)) +
  ggplot2::scale_fill_gradient2(low = "#b2182b", mid = "#f2f2f2", high = "#2166ac", midpoint = 0, limits = c(-lim, lim),
                                oob = scales::squish, name = "Local trend\nof PFP-N\n(% per year)", guide = ggplot2::guide_colourbar(order = 1)) +
  ggplot2::scale_x_continuous(breaks = c(33, 34, 35, 36)) +
  ggplot2::coord_sf(expand = FALSE) + ggplot2::labs(x = NULL, y = NULL, tag = "a") +
  theme_pub() + ggplot2::theme(axis.line = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_blank(),
                               legend.position = "inside", legend.position.inside = c(0.02, 0.02), legend.justification = c(0, 0))
# short row labels; full definitions are in the figure caption
est_lab <- c("Model 1 sdmTMB, spatial field" = "Spatial model (main)",
             "Model 1 sdmTMB, spatial field (2013-2024 rounds)" = "Spatial model, 2013-2024",
             "Model 1 sdmTMB, spatial field on EA coordinates" = "Spatial model, EA field, 2010-2019",
             "Model 1 sdmTMB, spatial field on district locations" = "Spatial model, district field, 2010-2019 (same plots)",
             "fixest, district fixed effects" = "Wave effects, district FE",
             "fixest, district fixed effects (2013-2024 rounds)" = "Wave effects, district FE, 2013-2024",
             "fixest, district fixed effects (continuous year)" = "Linear year, district FE",
             "fixest, no district effects" = "Wave effects, no district FE",
             "fixest, no district effects (continuous year)" = "Linear year, no district FE",
             "fixest panel, household fixed effects (continuous year)" = "Panel, household FE",
             "Model 2 sdmTMB, spatially varying slope" = "Varying-slope model, mean")
idx_lab <- function(x) { x <- sub("^climate index ", "", x)
  w <- c(JF = "Jan-Feb", JFM = "Jan-Mar", DJFMA = "Dec-Apr")[sub("^.*_", "", x)]
  paste(c(spei = "SPEI", spi = "SPI", anom = "Rain anomaly")[sub("_.*$", "", x)], w) }
rob_lab <- function(x) dplyr::case_when(
  grepl("^rung L1", x) ~ "L1 (label units)", grepl("^rung L2", x) ~ "L2 (+ conversion factors)",
  grepl("^rung L3", x) ~ "L3 (+ error corrections)", grepl("^rung L4", x) ~ "L4 (+ sole maize; main)",
  grepl("^rung L5", x) ~ "L5 (+ flags and outliers dropped)", grepl("^S6", x) ~ "S6 (no unshelled)",
  grepl("^S8", x) ~ "S8 (no ox-cart cobs)", grepl("EA coordinates", x) ~ "EA-located plots",
  grepl("^planting month", x) ~ "Planting month, 2013-2024", grepl("half-month known", x) ~ "Planting half-month, 2013-2024",
  grepl("half unknown", x) ~ "Planting half-month, all waves", grepl("district-mean", x) ~ "District-mean weather",
  x == "no district fixed effects" ~ "No district FE", x == "unweighted" ~ "Unweighted",
  grepl("without log_seed", x) ~ "Without seed rate (same plots)",
  grepl("^climate index", x) ~ idx_lab(x), .default = x)
c1 <- tb("C1_controlled_trend.csv") |> dplyr::filter(outcome == "PFP-N", quantity %in% c("per-year trend", "per-year trend (mean of local slopes)")) |>
  dplyr::mutate(model = ifelse(grepl("2013-2024", controls), paste(model, "(2013-2024 rounds)"), model),
                lab = unname(est_lab[model]),
                # the no-seed refit of the main model is its own row, not a second point on the main row (fix round 1, F5)
                lab = ifelse(grepl("without log_seed", controls), "Spatial model, without seed rate", lab)) |>
  dplyr::transmute(lab, controls, pct, pct_low, pct_high, group = "Estimators")
# spatial random forest (03o; round 2 task 4): owner decision 2026-12-20, option A = slope of the SHAP value of
# survey year (% per year), 95% CI from the spatial-block bootstrap; covariates as Model 1, so drawn as covariate-adjusted
c7 <- tb("C7_rf_trend.csv") |> dplyr::filter(method == "shap_year")
if (nrow(c7) != 1) stop("C7_rf_trend.csv: expected one shap_year row, found ", nrow(c7), " (run 03o_rf_trend.R)")
c1 <- dplyr::bind_rows(c1, tibble::tibble(lab = "Spatial random forest (SHAP)", controls = "tier 1", pct = c7$estimate,
                                          pct_low = c7$ci_low, pct_high = c7$ci_high, group = "Estimators"))
stopifnot(!anyNA(c1$lab))
# one point per row label and colour (no duplicate main point)
stopifnot(!anyDuplicated(paste(c1$lab, ifelse(grepl("^uncontrolled", c1$controls), "u", "a"))))
c5 <- tb("C5_robustness_controlled.csv") |>
  # owner 2026-12-15 (comment C43): the planting half-month is not used (2010 lacks it; checks dropped from the figure)
  dplyr::filter(!grepl("half-month|half unknown", check)) |>
  dplyr::transmute(lab = rob_lab(check), controls, pct, pct_low, pct_high, group = "Checks (district FE)")
fb <- dplyr::bind_rows(c1, c5) |>
  # owner 2026-12-15 (comments C53, C64): tier 2 covariates no longer reported (list deleted from Methods)
  dplyr::filter(!grepl("tier 2", controls)) |>
  dplyr::mutate(spec = ifelse(grepl("^uncontrolled", controls), "Unadjusted", "Covariate-adjusted"),
                sig = ifelse(pct_high < 0 | pct_low > 0, "CI excludes 0", "CI includes 0"),
                group = factor(group, c("Estimators", "Checks (district FE)"))) |>
  dplyr::filter(spec != "Unadjusted" | group == "Estimators")
fb$lab <- factor(fb$lab, levels = rev(unique(fb$lab)))
g8b <- ggplot2::ggplot(fb, ggplot2::aes(pct, lab, colour = spec)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_errorbarh(ggplot2::aes(xmin = pct_low, xmax = pct_high), height = 0, linewidth = 0.45,
                          position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::geom_point(ggplot2::aes(shape = sig), size = 1.5, fill = "white", stroke = 0.5, position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::scale_colour_manual(values = spec_col, name = NULL) +
  ggplot2::scale_shape_manual(values = c(`CI excludes 0` = 16, `CI includes 0` = 21), name = NULL) +
  ggplot2::facet_grid(group ~ ., scales = "free_y", space = "free_y") +
  ggplot2::labs(x = "Trend in PFP-N (% per year)", y = NULL, tag = "b") +
  ggplot2::guides(colour = ggplot2::guide_legend(nrow = 2)) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", legend.box = "vertical", legend.justification = "right", panel.grid.major.y = ggplot2::element_blank(),
                               axis.text.y = ggplot2::element_text(size = 6), strip.text.y = ggplot2::element_text(size = 6, face = "bold", angle = 0, hjust = 0))
save_fig(g8a + g8b + patchwork::plot_layout(widths = c(0.8, 1)), "Fig4_local_trend_and_checks", h_mm = 140)

# ------------------------------- END OF SCRIPT --------------------------------
