# ==============================================================================
# 04e_figures_response_curves.R - maize yield response to N in three areas under
#                                 four rainfall scenarios (owner test of Fig. 3a, 2026-12-14)
# ------------------------------------------------------------------------------
# What it does
#   Figure SR6 (candidate for main Fig. 3a; the owner decides):
#     a  locator map: the three areas (circles of config response: radius_km)
#     b-d  predicted yield (kg/ha) against N rate (0-150 kg N/ha) in North, Central
#          and South: now without El Nino (2010, 2013, 2019 rainfall), now with El
#          Nino (2016, 2024), 2050 without and with El Nino (today's rainfall until
#          CHC-CMIP6 is read, survey-year trend to 2050; log-yield model). Lines = mean over the area's plots,
#          bands = 95% interval of model draws (03f).
#          While config rain2050: use_placeholder is true (2050 rainfall not yet read), the 2050 curves are
#          LEFT OUT of SR6 (manuscript) and drawn only in the personal-report copy RC_curves_2050_placeholder
#          (task 9 fix round 1, F2, 2026-12-19: no placeholder-based result in the manuscript).
#   Figure RC_curves_additive (personal report only): the same curves from the model of
#     yield itself (additive year trend), against the manuscript's log-yield curves.
# Reads   pfpn_manuscript/tables/RC3_curves.csv, RC3_curves_additive.csv (03f);
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds; config.yml (response:)
# Writes  pfpn_manuscript/figures/supplement/SR6_response_curves.{png,pdf} (+ _data.csv, _areas.gpkg)
#         pfpn_manuscript/figures/report/RC_curves_additive.{png,pdf} (+ _data.csv)
#         pfpn_manuscript/figures/report/RC_curves_2050_placeholder.{png,pdf} (+ _data.csv), only while use_placeholder is true
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04e_figures_response_curves.R")   (seconds), after 03f
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "ragg", "tibble"))
#         base packages: stats, grDevices, grid; font Arial
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "ragg", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

cfg <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
rp  <- cfg$response
p   <- function(...) here::here(...)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
sup_dir <- p(cfg$paths$figures, "supplement"); rep_dir <- p(cfg$paths$figures, "report")
dir.create(rep_dir, showWarnings = FALSE, recursive = TRUE)
ink <- "#191919"; ink2 <- "#666666"; grid_col <- "#e6e6e6"; fam <- "Arial"
col <- c(blue = "#257de0", orange = "#f47230")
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
sc_lev <- c("now, no El Nino", "now, El Nino", "2050, no El Nino", "2050, El Nino")
sc_lab <- c("Now, no El Niño", "Now, El Niño", "2050, no El Niño", "2050, El Niño")
sc_col <- stats::setNames(col[c("blue", "orange", "blue", "orange")], sc_lab)
sc_lty <- stats::setNames(c("solid", "solid", "22", "22"), sc_lab)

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
cu <- tb("RC3_curves.csv") |>
  dplyr::mutate(area = factor(area, area_lev), scen = factor(sc_lab[match(scenario, sc_lev)], sc_lab))
stopifnot(!anyNA(cu$scen), !anyNA(cu$area))
cu_all <- cu
placeholder_2050 <- isTRUE(cfg$rain2050$use_placeholder)
if (placeholder_2050) cu <- dplyr::filter(cu, !grepl("^2050", scenario))   # 2050 rests on today's rainfall: report only
# the future_basis note ("PLACEHOLDER ...") describes the 2050 rows only: dropped when none is drawn
if (!any(grepl("^2050", cu$scenario))) cu <- dplyr::select(cu, -dplyr::any_of("future_basis"))
readr::write_csv(cu, file.path(sup_dir, "SR6_response_curves_data.csv"))
gc_ <- ggplot2::ggplot(cu, ggplot2::aes(N, yield, colour = scen, fill = scen, linetype = scen)) +
  ggplot2::geom_ribbon(ggplot2::aes(ymin = low, ymax = high), alpha = 0.10, colour = NA) +
  ggplot2::geom_line(linewidth = 0.6) +
  ggplot2::facet_wrap(~area, nrow = 1) +
  ggplot2::scale_colour_manual(values = sc_col, name = NULL) + ggplot2::scale_fill_manual(values = sc_col, name = NULL) +
  ggplot2::scale_linetype_manual(values = sc_lty, name = NULL) +
  ggplot2::scale_x_continuous(breaks = seq(0, 150, 50), expand = ggplot2::expansion(c(0, 0.02))) +
  ggplot2::scale_y_continuous(labels = function(x) format(x, big.mark = ",")) +
  ggplot2::labs(x = "N rate (kg N ha⁻¹)", y = "Predicted maize yield (kg ha⁻¹)", tag = "b") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.spacing.x = ggplot2::unit(4, "mm"))
save_fig(ga + gc_ + patchwork::plot_layout(widths = c(0.28, 1)), file.path(sup_dir, "SR6_response_curves"), 183, 80)
if (placeholder_2050) {   # personal report: the four scenarios, 2050 on the placeholder (today's rainfall + year trend)
  readr::write_csv(cu_all, file.path(rep_dir, "RC_curves_2050_placeholder_data.csv"))
  save_fig(ggplot2::`%+%`(gc_, cu_all) + ggplot2::labs(tag = NULL), file.path(rep_dir, "RC_curves_2050_placeholder"), 183, 75)
}

# ---- personal report: the same curves on the additive yield scale (owner 2026-12-14 16h) --------------
# RC3_curves_additive.csv (03f): yield modelled directly, so the year slope to 2050 is a constant shift in kg/ha
# and curves can go below zero (dotted zero line); the manuscript figure above uses the log scale.
other <- setdiff(c("log", "additive"), rp$curve_scale)
ca <- tb(paste0("RC3_curves_", other, ".csv")) |>
  dplyr::mutate(area = factor(area, area_lev), scen = factor(sc_lab[match(scenario, sc_lev)], sc_lab))
stopifnot(!anyNA(ca$scen), !anyNA(ca$area))
readr::write_csv(ca, file.path(rep_dir, paste0("RC_curves_", other, "_data.csv")))
gt <- ggplot2::`%+%`(gc_, ca) + ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3, linetype = "dotted") + ggplot2::labs(tag = NULL)
save_fig(gt, file.path(rep_dir, paste0("RC_curves_", other)), 183, 75)
# ------------------------------- END OF SCRIPT --------------------------------
