# ==============================================================================
# 04z_fig_nue_maps.R - where do farmers reach a given PFP-N or AE-N? District maps for two periods (owner DH 2026-12-24, personal report)
# ------------------------------------------------------------------------------
# What it does
#   a, b  share of IHS plots (%) with PFP-N of at least 20 kg grain per kg N, by district, in 2010 and 2013 (left) and 2016 to 2024 (right).
#   c, d  the same for AE-N of at least 10 kg grain per kg N. Dot = the 95% CI of the district leaves out the national share of that period.
#   Likoma (islands in the lake) is too small to see. Grey = fewer plots than nue_probability: map_min_plots. All other values tested are in tables/RV21d and RV21e.
# Reads   tables/RV21d_nue_probability_district.csv (03za); pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds (districts); params/config.yml
# Writes  figures/report/RV21d_nue_maps.{png,pdf,csv,gpkg} (district values only)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04z_fig_nue_maps.R")   (about 15 seconds; after 03za)
#         Worked example: change AT below to c(`PFP-N` = 30, `AE-N` = 15) for other values listed in config nue_probability: map_pfp, map_ae.
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg", "sf", "terra"))
#         base packages: grDevices, grid. Font Arial
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg", "sf", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg(); p <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # NF, theme_map_nf(), scale_bar_nf(), save_fig_nf()
AT <- c(`PFP-N` = 20, `AE-N` = 10); PER <- c("2010 and 2013", "2016 to 2024")
x <- readr::read_csv(p(cfg$paths$tables, "RV21d_nue_probability_district.csv"), show_col_types = FALSE) |> dplyr::filter(period %in% PER, at == AT[measure])
g <- sf::st_transform(sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds")))), 32736); g$district <- g$NAME_1
stopifnot(nrow(x) > 0, all(x$district %in% g$district)); bb <- sf::st_bbox(g); sb <- scale_bar_nf(bb, g, breaks_km = c(0, 100))
PAL <- list(`PFP-N` = c("#fff5eb", "#fdd0a2", "#fd8d3c", "#d94801", "#7f2704"), `AE-N` = c("#f7fbff", "#c6dbef", "#6baed6", "#2171b5", "#08306b"))
lay <- lapply(names(AT), function(m) lapply(PER, function(k) { d <- dplyr::left_join(g["district"], x[x$measure == m & x$period == k, ], by = "district", relationship = "one-to-one"); d$measure <- m; d$period <- k; d })) |> unlist(recursive = FALSE)
names(lay) <- paste(rep(names(AT), each = 2), rep(PER, 2))
one <- function(m, k, tag, bar) {
  d <- lay[[paste(m, k)]]; pt <- suppressWarnings(sf::st_point_on_surface(d[d$differs %in% TRUE & d$district != "Likoma", ]))
  a <- ggplot2::ggplot(d) + ggplot2::geom_sf(ggplot2::aes(fill = share), colour = "white", linewidth = 0.15) + ggplot2::geom_sf(data = pt, size = 0.7, colour = NF$ink) +
    ggplot2::scale_fill_gradientn(colours = PAL[[m]], limits = range(x$share[x$measure == m]), na.value = "#d9d9d9", name = paste0("Plots with ", m, " \u2265 ", AT[[m]], " (%)"), guide = ggplot2::guide_colourbar(title.position = "top")) +
    ggplot2::labs(subtitle = k, tag = tag) + theme_map_nf() + ggplot2::theme(plot.subtitle = ggplot2::element_text(size = 6.5, hjust = 0.5))
  if (bar) a <- a + sb$layers
  a + ggplot2::coord_sf(xlim = bb[c("xmin", "xmax")], ylim = bb[c("ymin", "ymax")], datum = NA)
}
half <- function(m, tags, bar) patchwork::wrap_plots(one(m, PER[1], tags[1], bar), one(m, PER[2], tags[2], FALSE), guides = "collect") & ggplot2::theme(legend.position = "bottom")
fig <- patchwork::wrap_plots(patchwork::wrap_elements(half("PFP-N", c("a", "b"), TRUE)), patchwork::wrap_elements(half("AE-N", c("c", "d"), FALSE)), nrow = 1)
save_fig_nf(fig, "RV21d_nue_maps", p(cfg$paths$figures, "report"), w_mm = 160, h_mm = 105, data = x)
sf::st_write(do.call(rbind, lay), p(cfg$paths$figures, "report", "RV21d_nue_maps.gpkg"), delete_dsn = TRUE, quiet = TRUE)
# ------------------------------- END OF SCRIPT --------------------------------
