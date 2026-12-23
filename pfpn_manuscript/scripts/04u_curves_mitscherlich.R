# ==============================================================================
# 04u_curves_mitscherlich.R - Supplementary Fig. SR6 redrawn with the Mitscherlich
#                             form instead of the quadratic (owner 2026-12-23)
# ------------------------------------------------------------------------------
# What it does
#   Candidate to replace supplement/SR6_response_curves in round 5 (the old figure is kept until then).
#   a    locator map: the three areas (circles of config response: radius_km)
#   b-d  predicted yield against N rate in North, Central and South. Model of 03q (exponential form):
#        log(yield) ~ B + R + R^2 + CV + B x R + B x CV + seed + manure + log(area) + year + spatial field + spatially
#        varying B, with B = 1 - exp(-N / k), k = 100 kg N/ha (03i RV11). Colour = El Nino or not: seasons ending 2016 and
#        2024 against 2010, 2013 and 2019 (config rain2050: el_nino). Line type = now, or 2050 under SSP2-4.5 (2050 El Nino:
#        dekadal CV at the 90th percentile of the cell). Bands: 95% of 300 model draws. Ticks: observed plots, 5-kg bins.
# Reads   tables/RC5_curves_2050_shapes.csv (03q), RC3_n_rug.csv (03f); GADM level 1; params/config.yml
# Writes  figures/report/SR6_response_curves_mitscherlich.{png,pdf,csv}, _areas.gpkg, _rug.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04u_curves_mitscherlich.R")   (seconds; after 03f and 03q)
# Needs   install.packages(c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "ragg"))
#         base packages: grDevices, grid. Font Arial
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "ragg")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg(); rp <- cfg$response
p <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # theme_nf(), save_fig_nf()
out <- p(cfg$paths$figures, "report"); name <- "SR6_response_curves_mitscherlich"
areas <- names(rp$areas); en_lab <- c("No El Ni\u00f1o", "El Ni\u00f1o"); wh_lab <- c("Now", "2050, SSP2-4.5")
cu <- readr::read_csv(p(cfg$paths$tables, "RC5_curves_2050_shapes.csv"), show_col_types = FALSE) |> dplyr::filter(form == "exponential") |>
  dplyr::mutate(area = factor(area, areas), en = factor(ifelse(el_nino, en_lab[2], en_lab[1]), en_lab), wh = factor(ifelse(when == "now", wh_lab[1], wh_lab[2]), wh_lab))
rug <- readr::read_csv(p(cfg$paths$tables, "RC3_n_rug.csv"), show_col_types = FALSE)
stopifnot(!anyNA(cu$area), nrow(dplyr::distinct(cu, area, scenario)) == 4 * length(areas), all(rug$area %in% areas))
readr::write_csv(rug, file.path(out, paste0(name, "_rug.csv")))
rg <- rug |> tidyr::uncount(plots) |> dplyr::mutate(N = N_bin_start + bin_width / 2, area = factor(area, areas))
adm1 <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
ctr <- sf::st_as_sf(data.frame(area = areas, lon = vapply(rp$areas, `[`, 0, 1), lat = vapply(rp$areas, `[`, 0, 2)), coords = c("lon", "lat"), crs = 4326)
circ <- sf::st_transform(sf::st_buffer(sf::st_transform(ctr, cfg$climate$model$crs), rp$radius_km * 1000), 4326)
sf::st_write(circ, file.path(out, paste0(name, "_areas.gpkg")), delete_dsn = TRUE, quiet = TRUE)
ga <- ggplot2::ggplot() + ggplot2::geom_sf(data = adm1, fill = "#f4f4f4", colour = NF$ink2, linewidth = 0.15) +
  ggplot2::geom_sf(data = circ, fill = NA, colour = NF$ink, linewidth = 0.5) +
  ggplot2::geom_sf_text(data = ctr, ggplot2::aes(label = sub(" \\(.*", "", area)), size = 2.2, family = NF$fam, nudge_x = -0.62, hjust = 1, colour = NF$ink) +
  ggplot2::coord_sf(xlim = c(31.6, 36.0), expand = FALSE, clip = "off") + ggplot2::labs(x = NULL, y = NULL, tag = "a") + theme_nf() +
  ggplot2::theme(axis.line = ggplot2::element_blank(), axis.text = ggplot2::element_blank(), axis.ticks = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_blank())
gb <- ggplot2::ggplot(cu, ggplot2::aes(N, yield, colour = en, fill = en, linetype = wh, group = scenario)) +
  ggplot2::geom_ribbon(ggplot2::aes(ymin = low, ymax = high), alpha = 0.08, colour = NA, show.legend = FALSE) + ggplot2::geom_line(linewidth = 0.6) +
  ggplot2::geom_rug(data = rg, ggplot2::aes(x = N), inherit.aes = FALSE, sides = "b", alpha = 0.35, length = grid::unit(1.5, "mm"), colour = NF$ink, linewidth = 0.15) +
  ggplot2::facet_wrap(~area, nrow = 1) +
  ggplot2::scale_colour_manual(values = c("#5b5b5b", "#b2182b"), name = NULL) + ggplot2::scale_fill_manual(values = c("#5b5b5b", "#b2182b"), guide = "none") +
  ggplot2::scale_linetype_manual(values = c("solid", "42"), name = NULL) +
  ggplot2::guides(colour = ggplot2::guide_legend(order = 1), linetype = ggplot2::guide_legend(order = 2, override.aes = list(colour = NF$ink), keywidth = grid::unit(9, "mm"))) +
  ggplot2::scale_x_continuous(breaks = seq(0, 300, 100), expand = ggplot2::expansion(c(0, 0.02))) +
  ggplot2::scale_y_continuous(labels = function(x) format(x, big.mark = ","), limits = c(0, NA), expand = ggplot2::expansion(c(0.02, 0.05))) +
  ggplot2::labs(x = "N rate (kg N ha\u207b\u00b9)", y = "Predicted maize yield (kg ha\u207b\u00b9)", tag = "b") +
  theme_nf() + ggplot2::theme(legend.position = "bottom", panel.spacing.x = grid::unit(4, "mm"))
save_fig_nf(ga + gb + patchwork::plot_layout(widths = c(0.28, 1)), name, out, w_mm = 183, h_mm = 85, data = dplyr::select(cu, -en, -wh))
# ------------------------------- END OF SCRIPT --------------------------------
