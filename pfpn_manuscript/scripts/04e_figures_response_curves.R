# ==============================================================================
# 04e_figures_response_curves.R - maize yield response to N in three areas under
#                                 rainfall scenarios: now and two 2050 bases (owner test of Fig. 3a, 2026-12-14;
#                                 both 2050 bases, owner 2026-12-20)
# ------------------------------------------------------------------------------
# What it does
#   Figure SR6 (candidate for main Fig. 3a; the owner decides):
#     a  locator map: the three areas (circles of config response: radius_km)
#     b-d  predicted yield (kg/ha) against N rate (0 to the upper end of the N window, config filters: n_window_kg_ha = 300 kg N/ha; owner R4-12) in North, Central
#          and South (log-yield model). Colour = El Nino or not (2016, 2024 vs 2010, 2013, 2019
#          rainfall; grey / dark red as in SR6b, none of the four source colours); line type = basis: now (solid), 2050 SSP2-4.5 rain with the year at 2017
#          (rain_only, dotted) and 2050 SSP2-4.5 rain + the survey-year trend to 2050 (rain_trend,
#          dashed), the bases listed in config response: rain2050_bases (owner 2026-12-20, option C).
#          Lines = mean over the area's plots, bands = 95% interval of model draws (03f).
#          While config rain2050: use_placeholder is true (2050 rainfall not yet read), the 2050 curves are
#          LEFT OUT of SR6 (manuscript) and drawn only in the personal-report copy RC_curves_2050_placeholder
#          (task 9 fix round 1, F2, 2026-12-19: no placeholder-based result in the manuscript).
#   Figure RC_curves_additive (personal report only): the same curves from the model of
#     yield itself (additive year trend), against the manuscript's log-yield curves.
#   Figure SR6b (SI + personal report; round 2 task 6, decision R4): yield vs N now and in 2050 in two forms,
#     rows = exponential (Mitscherlich, k from 03i RV11) and spatial random forest (03p level forest), columns =
#     the three areas; colour = El Nino or not (grey / dark red, none of the four source colours); line type =
#     now (solid) vs 2050 SSP2-4.5 (dashed; 2050 El Nino with each cell's 90th-percentile dekadal CV). Bands =
#     95% model draws (exponential) and spatial-block bootstrap refits (forest). Survey year held at 2024 in both.
# Reads   pfpn_manuscript/tables/RC3_curves.csv, RC3_curves_additive.csv, RC3_n_rug.csv (03f: plots per 5 kg N bin and area, drawn as a rug); RC5_curves_2050_shapes.csv (03q);
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds; config.yml (response:)
# Writes  pfpn_manuscript/figures/supplement/SR6_response_curves.{png,pdf} (+ _data.csv, _areas.gpkg)
#         pfpn_manuscript/figures/report/RC_curves_additive.{png,pdf} (+ _data.csv)
#         pfpn_manuscript/figures/supplement/SR6b_curves_2050_shapes.{png,pdf} (+ _data.csv)
#         pfpn_manuscript/figures/report/RC_curves_2050_placeholder.{png,pdf} (+ _data.csv), only while use_placeholder is true
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04e_figures_response_curves.R")   (seconds), after 03f and 03q
# Needs   install.packages(c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "ragg", "tibble"))
#         base packages: stats, grDevices, grid; font Arial
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "ragg", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
rp  <- cfg$response
p   <- function(...) here::here(...)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
sup_dir <- p(cfg$paths$figures, "supplement"); rep_dir <- p(cfg$paths$figures, "report")
dir.create(rep_dir, showWarnings = FALSE, recursive = TRUE)
ink <- "#191919"; ink2 <- "#666666"; grid_col <- "#e6e6e6"; fam <- "Arial"
theme_pub <- function() {
  ggplot2::theme_classic(base_size = 7, base_family = fam) +
    ggplot2::theme(text = ggplot2::element_text(colour = ink), axis.text = ggplot2::element_text(colour = ink2, size = 6),
                   axis.line = ggplot2::element_line(colour = ink2, linewidth = 0.3), axis.ticks = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                   panel.grid.major.y = ggplot2::element_line(colour = grid_col, linewidth = 0.25),
                   strip.background = ggplot2::element_blank(), strip.text = ggplot2::element_text(face = "bold", size = 7, hjust = 0),
                   legend.text = ggplot2::element_text(size = 6), legend.key.width = grid::unit(6, "mm"),
                   plot.tag = ggplot2::element_text(face = "bold", size = 8))
}
save_fig <- function(g, file, w_mm, h_mm) {
  ggplot2::ggsave(paste0(file, ".png"), g, width = w_mm, height = h_mm, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(paste0(file, ".pdf"), g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  message("written ", file, ".png and .pdf")
}
area_lev <- names(rp$areas)
# colour = El Nino or not; line type = basis (short legend keys naming the 2050 basis, owner 2026-12-20)
en_lab <- c("No El Niño", "El Niño")
# scenario colours, the same in SR6, RC_curves_* and SR6b (round 2 task 7): grey = no El Nino, dark red = El Nino;
# none of the four source colours (IHS, crop-cut, on-farm, on-station), so a colour means one thing across figures
en_col <- stats::setNames(c("#5b5b5b", "#b2182b"), en_lab)
bs_lev <- c("now", "rain_only", "rain_trend")
bs_lab <- c("Now", "2050, SSP2-4.5 rain", "2050, SSP2-4.5 rain + year trend")
bs_lty <- stats::setNames(c("solid", "11", "42"), bs_lab)
prep <- function(x) {   # factor columns for colour (El Nino), line type (basis) and group (scenario)
  x <- dplyr::mutate(x, area = factor(area, area_lev),
                     en = factor(ifelse(grepl("no El Nino$", scenario), en_lab[1], en_lab[2]), en_lab),
                     bas = factor(bs_lab[match(basis, bs_lev)], bs_lab))
  stopifnot(!anyNA(x$area), !anyNA(x$bas), grepl("El Nino$", x$scenario))
  x
}

# ---- a. locator map -------------------------------------------------------------------------------
adm1 <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
ctr <- sf::st_as_sf(tibble::tibble(area = area_lev, lon = vapply(rp$areas, `[`, 0, 1), lat = vapply(rp$areas, `[`, 0, 2)),
                    coords = c("lon", "lat"), crs = 4326)
circ <- sf::st_transform(sf::st_buffer(sf::st_transform(ctr, cfg$climate$model$crs), rp$radius_km * 1000), 4326)
sf::st_write(circ, file.path(sup_dir, "SR6_response_curves_areas.gpkg"), delete_dsn = TRUE, quiet = TRUE)
ga <- ggplot2::ggplot() +
  ggplot2::geom_sf(data = adm1, fill = "#f4f4f4", colour = ink2, linewidth = 0.15) +
  ggplot2::geom_sf(data = circ, fill = NA, colour = ink, linewidth = 0.5) +
  ggplot2::geom_sf_text(data = ctr, ggplot2::aes(label = sub(" \\(.*", "", area)), size = 2.2, family = fam, nudge_x = -0.62, hjust = 1, colour = ink) +
  ggplot2::coord_sf(xlim = c(31.6, 36.0), expand = FALSE, clip = "off") + ggplot2::labs(x = NULL, y = NULL, tag = "a") +
  theme_pub() + ggplot2::theme(axis.line = ggplot2::element_blank(), axis.text = ggplot2::element_blank(), axis.ticks = ggplot2::element_blank(),
                               panel.grid.major.y = ggplot2::element_blank())

# ---- b-d. curves -----------------------------------------------------------------------------------
# form of SR6 (config response: sr6_form; owner DH 2026-12-23): exponential = the Mitscherlich-type curve of 03q (now and 2050 SSP2-4.5,
# survey year held at shapes_year, no trend extrapolated); quadratic = the former figure (03f, with the extrapolated year trend)
sr6 <- rp$sr6_form; if (is.null(sr6) || !sr6 %in% c("exponential", "quadratic")) stop("config response: sr6_form must be exponential or quadratic", call. = FALSE)
if (sr6 == "exponential") {
  cu <- tb("RC5_curves_2050_shapes.csv") |> dplyr::filter(form == "exponential") |>
    dplyr::mutate(area = factor(area, area_lev), en = factor(ifelse(el_nino, en_lab[2], en_lab[1]), en_lab), bas = factor(ifelse(when == "now", bs_lab[1], bs_lab[2]), bs_lab))
  stopifnot(!anyNA(cu$area), nrow(dplyr::distinct(cu, area, scenario)) == 4 * length(area_lev))
} else cu <- prep(tb("RC3_curves.csv"))
# rug of the observed plot N rates (owner R4-12: sparse parts of the 0-300 range stay visible); one tick per plot at its 5-kg bin centre, no plot ids
rug <- tb("RC3_n_rug.csv") |> tidyr::uncount(plots) |> dplyr::mutate(N = N_bin_start + bin_width / 2, area = factor(area, area_lev))
stopifnot(!anyNA(rug$area), max(cu$N) == max(n_grid_seq(cfg)) || sr6 == "exponential")
rug <- dplyr::filter(rug, N <= max(cu$N))
readr::write_csv(tb("RC3_n_rug.csv"), file.path(sup_dir, "SR6_response_curves_rug_data.csv"))
placeholder_2050 <- isTRUE(cfg$rain2050$use_placeholder)
if (placeholder_2050) cu <- dplyr::filter(cu, !grepl("^2050", scenario))   # 2050 rests on today's rainfall: report only
# the future_basis note ("PLACEHOLDER ...") describes the 2050 rows only: dropped when none is drawn
if (!any(grepl("^2050", cu$scenario))) cu <- dplyr::select(cu, -dplyr::any_of("future_basis"))
readr::write_csv(dplyr::select(cu, -en, -bas), file.path(sup_dir, "SR6_response_curves_data.csv"))
gc_ <- ggplot2::ggplot(cu, ggplot2::aes(N, yield, colour = en, fill = en, linetype = bas, group = scenario)) +
  ggplot2::geom_ribbon(ggplot2::aes(ymin = low, ymax = high), alpha = 0.08, colour = NA, show.legend = FALSE) +
  ggplot2::geom_line(linewidth = 0.6) +
  ggplot2::geom_rug(data = rug, ggplot2::aes(x = N), inherit.aes = FALSE, sides = "b", alpha = 0.35, length = ggplot2::unit(1.5, "mm"), colour = ink, linewidth = 0.15) +
  ggplot2::facet_wrap(~area, nrow = 1) +
  ggplot2::scale_colour_manual(values = en_col, name = NULL) + ggplot2::scale_fill_manual(values = en_col, name = NULL, guide = "none") +
  ggplot2::scale_linetype_manual(values = if (sr6 == "exponential") replace(bs_lty, 2, "42") else bs_lty, name = NULL) +
  ggplot2::guides(colour = ggplot2::guide_legend(order = 1), linetype = ggplot2::guide_legend(order = 2, override.aes = list(colour = ink, linewidth = 0.5), keywidth = ggplot2::unit(9, "mm"))) +
  ggplot2::scale_x_continuous(breaks = seq(0, max(n_grid_seq(cfg)), if (max(cu$N) > 150) 100 else 50), expand = ggplot2::expansion(c(0, 0.02))) +
  ggplot2::scale_y_continuous(labels = function(x) format(x, big.mark = ",")) +
  ggplot2::labs(x = "N rate (kg N ha⁻¹)", y = "Predicted maize yield (kg ha⁻¹)", tag = "b") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.spacing.x = ggplot2::unit(4, "mm"))
save_fig(ga + gc_ + patchwork::plot_layout(widths = c(0.28, 1)), file.path(sup_dir, "SR6_response_curves"), 183, 85)
cu_all <- prep(tb("RC3_curves.csv"))
if (placeholder_2050) {   # personal report: the four scenarios, 2050 on the placeholder (today's rainfall + year trend)
  readr::write_csv(cu_all, file.path(rep_dir, "RC_curves_2050_placeholder_data.csv"))
  save_fig(ggplot2::`%+%`(gc_, cu_all) + ggplot2::labs(tag = NULL), file.path(rep_dir, "RC_curves_2050_placeholder"), 183, 75)
}

# ---- personal report: the same curves on the additive yield scale (owner 2026-12-14 16h) --------------
# RC3_curves_additive.csv (03f): yield modelled directly, so the year slope to 2050 is a constant shift in kg/ha
# and curves can go below zero (dotted zero line); the manuscript figure above uses the log scale.
other <- setdiff(c("log", "additive"), rp$curve_scale)
ca <- prep(tb(paste0("RC3_curves_", other, ".csv")))
readr::write_csv(dplyr::select(ca, -en, -bas), file.path(rep_dir, paste0("RC_curves_", other, "_data.csv")))
gt <- suppressMessages(ggplot2::`%+%`(gc_, ca) + ggplot2::scale_linetype_manual(values = bs_lty, name = NULL)) + ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3, linetype = "dotted") + ggplot2::labs(tag = NULL)
save_fig(gt, file.path(rep_dir, paste0("RC_curves_", other)), 183, 75)

# ---- SR6b: 2050 curves in two forms, exponential (Mitscherlich) vs spatial random forest (round 2 task 6, R4) -------
# RC5_curves_2050_shapes.csv (03q): rows = form, columns = area; colour = El Nino or not, line type = now vs 2050
# (2050 El Nino with the cell's 90th-percentile dekadal CV); bands: model draws (exponential), spatial-block
# bootstrap refits (forest). Year held at 2024 in both forms (column year_held). Scenario colours are not any of
# the four source colours (IHS, crop-cut, on-farm, on-station).
s6 <- tb("RC5_curves_2050_shapes.csv")
form_lab <- c(exponential = "Exponential (Mitscherlich)", `random forest` = "Spatial random forest")
sb_col <- en_col
wh_lab <- c("Now", "2050, SSP2-4.5")
s6 <- dplyr::mutate(s6, area = factor(area, area_lev), form_f = factor(form_lab[form], form_lab),
                    en = factor(ifelse(el_nino, en_lab[2], en_lab[1]), en_lab),
                    wh = factor(ifelse(when == "now", wh_lab[1], wh_lab[2]), wh_lab))
stopifnot(!anyNA(s6$area), !anyNA(s6$form_f), !anyNA(s6$wh), nrow(dplyr::distinct(s6, form, area, scenario)) == 2 * length(area_lev) * 4)
readr::write_csv(dplyr::select(s6, -form_f, -en, -wh), file.path(sup_dir, "SR6b_curves_2050_shapes_data.csv"))
g6 <- ggplot2::ggplot(s6, ggplot2::aes(N, yield, colour = en, fill = en, linetype = wh, group = scenario)) +
  ggplot2::geom_ribbon(ggplot2::aes(ymin = low, ymax = high), alpha = 0.10, colour = NA, show.legend = FALSE) +
  ggplot2::geom_line(linewidth = 0.6) +
  ggplot2::facet_grid(form_f ~ area) +
  ggplot2::scale_colour_manual(values = sb_col, name = NULL) + ggplot2::scale_fill_manual(values = sb_col, guide = "none") +
  ggplot2::scale_linetype_manual(values = stats::setNames(c("solid", "42"), wh_lab), name = NULL) +
  ggplot2::guides(colour = ggplot2::guide_legend(order = 1), linetype = ggplot2::guide_legend(order = 2, override.aes = list(colour = ink, linewidth = 0.5), keywidth = ggplot2::unit(9, "mm"))) +
  ggplot2::scale_x_continuous(breaks = seq(0, 150, 50), expand = ggplot2::expansion(c(0, 0.02))) +
  ggplot2::scale_y_continuous(labels = function(x) format(x, big.mark = ",")) +
  ggplot2::labs(x = "N rate (kg N ha⁻¹)", y = "Predicted maize yield (kg ha⁻¹)") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.spacing = ggplot2::unit(4, "mm"),
                               strip.text.y = ggplot2::element_text(face = "bold", size = 7, angle = -90))
save_fig(g6, file.path(sup_dir, "SR6b_curves_2050_shapes"), 183, 120)
# ------------------------------- END OF SCRIPT --------------------------------
