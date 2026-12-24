# ==============================================================================
# 04za_fig_subsidy_maps.R - where subsidised fertilizer went, by survey wave (owner DH 2026-12-24; personal report only, not in the NF paper or its SI)
# ------------------------------------------------------------------------------
# What it does
#   a  maps, one per survey wave: subsidised fertilizer per farm household in the district divided by the national mean of that wave
#      (1 = the national mean; 2 = twice as much). Grey = fewer households than config subsidy: min_hh_district, or not surveyed.
#   b  subsidised fertilizer per farm household (kg), by region and wave, with 95% CI (bootstrap of enumeration areas).
#   c  share of farm households that bought subsidised fertilizer (%), by region and wave, with 95% CI.
# Reads   tables/RV22_subsidy_region.csv, RV22b_subsidy_district.csv (03zb); pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds; params/config.yml
# Writes  figures/supplement/SR11_subsidy_maps.{png,pdf,csv,gpkg}, SR11_subsidy_maps_regions.csv (district and region values only)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04za_fig_subsidy_maps.R")   (about 15 seconds; after 03zb)
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg", "scales", "sf", "terra"))
#         base packages: grDevices, grid. Font Arial
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg", "scales", "sf", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg(); p <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # NF, theme_nf(), theme_map_nf(), scale_bar_nf(), save_fig_nf()
r <- readr::read_csv(p(cfg$paths$tables, "RV22_subsidy_region.csv"), show_col_types = FALSE)
nat <- r[r$region == "Malawi" & r$measure == "kg_hh", c("wave", "estimate")]; names(nat)[2] <- "national_kg_hh"
d <- readr::read_csv(p(cfg$paths$tables, "RV22b_subsidy_district.csv"), show_col_types = FALSE) |> dplyr::left_join(nat, by = "wave", relationship = "many-to-one") |> dplyr::mutate(ratio = kg_hh / national_kg_hh)
g <- sf::st_transform(sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds")))), 32736); g$district_name <- g$NAME_1
stopifnot(all(d$district_name %in% g$district_name)); bb <- sf::st_bbox(g); W <- sort(unique(d$wave)); sb <- scale_bar_nf(bb, g, breaks_km = c(0, 100))
lay <- lapply(W, function(w) { z <- dplyr::left_join(g["district_name"], d[d$wave == w, c("district_name", "wave", "households", "reach_pct", "kg_hh", "ratio")], by = "district_name", relationship = "one-to-one"); z$wave <- w; z }) |> do.call(what = rbind)
CLS <- c("below 0.5" = "#8c510a", "0.5 to 0.75" = "#d8b365", "0.75 to 1" = "#f6e8c3", "1 to 1.25" = "#c7eae5", "1.25 to 1.5" = "#5ab4ac", "above 1.5" = "#01665e", "no data" = "#d9d9d9")
lay$class <- as.character(cut(lay$ratio, c(-Inf, 0.5, 0.75, 1, 1.25, 1.5, Inf), labels = names(CLS)[1:6])); lay$class[is.na(lay$class)] <- "no data"; lay$class <- factor(lay$class, names(CLS))
one <- function(w) {
  a <- ggplot2::ggplot(lay[lay$wave == w, ]) + ggplot2::geom_sf(ggplot2::aes(fill = class), colour = "white", linewidth = 0.15, show.legend = TRUE) +
    ggplot2::scale_fill_manual(values = CLS, drop = FALSE, name = "Subsidised fertilizer per farm household (national mean = 1)", guide = ggplot2::guide_legend(title.position = "top", nrow = 1)) +
    ggplot2::labs(subtitle = w, tag = if (w == W[1]) "a" else NULL) + theme_map_nf() + ggplot2::theme(plot.subtitle = ggplot2::element_text(size = 6.5, hjust = 0.5, face = "bold"), legend.key.width = grid::unit(4, "mm"))
  if (w == W[1]) a <- a + sb$layers
  a + ggplot2::coord_sf(xlim = bb[c("xmin", "xmax")], ylim = bb[c("ymin", "ymax")], datum = NA)
}
maps <- patchwork::wrap_plots(lapply(W, one), nrow = 1, guides = "collect") & ggplot2::theme(legend.position = "bottom")
COL <- c(North = "#1b9e77", Central = "#7570b3", South = "#d95f02"); q <- r[r$region != "Malawi" & r$measure %in% c("kg_hh", "reach_pct"), ]; q$region <- factor(q$region, names(COL)); q$wave_f <- factor(q$wave, W)
ts <- function(m, y, tag) { dg <- ggplot2::position_dodge(width = 0.45)
  ggplot2::ggplot(q[q$measure == m, ], ggplot2::aes(wave_f, estimate, colour = region)) + ggplot2::geom_linerange(ggplot2::aes(ymin = low, ymax = high), linewidth = 0.5, position = dg) + ggplot2::geom_point(size = 1.5, position = dg) +
    ggplot2::scale_colour_manual(values = COL, name = "Region") + ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.05))) + ggplot2::labs(x = "Survey year", y = y, tag = tag) + theme_nf() }
low <- patchwork::wrap_plots(ts("kg_hh", "Subsidised fertilizer\n(kg per farm household)", "b"), ts("reach_pct", "Farm households with\nsubsidised fertilizer (%)", "c"), nrow = 1, guides = "collect")
save_fig_nf(patchwork::wrap_plots(patchwork::wrap_elements(maps), patchwork::wrap_elements(low), ncol = 1, heights = c(1.55, 1)), "SR11_subsidy_maps", p(cfg$paths$figures, "supplement"), w_mm = 183, h_mm = 150, data = d)
readr::write_csv(dplyr::select(q, -wave_f), p(cfg$paths$figures, "supplement", "SR11_subsidy_maps_regions.csv"))
sf::st_write(lay, p(cfg$paths$figures, "supplement", "SR11_subsidy_maps.gpkg"), delete_dsn = TRUE, quiet = TRUE)
# ------------------------------- END OF SCRIPT --------------------------------
