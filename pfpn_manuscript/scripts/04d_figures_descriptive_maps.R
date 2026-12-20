# ==============================================================================
# 04d_figures_descriptive_maps.R - Fig. 2: where N rates, yields and PFP-N were
#                                  high or low in each survey round (owner D3, 2026-12-14)
# ------------------------------------------------------------------------------
# What it does
#   For each survey round (rows: 2010, 2013, 2016, 2019, 2024) and each variable
#   (columns: N rate, maize yield, PFP-N), a map of the median on main-sample
#   cross-section plots (L4), smoothed in space with a thin-plate spline (TPS):
#     1. median of the plots of each enumeration area (EA; 2024: of each district,
#        because the 2024 round gives district locations only)
#     2. TPS fitted to log(median) at the EA (or district) locations, weighted by the
#        number of plots, smoothing chosen by generalised cross-validation (fields::Tps)
#     3. surface predicted on a 0.05 deg grid, back-transformed (exp), shown only
#        inside Malawi's land border, inside the maize mask (03e, R7) and within
#        60 km of a surveyed location
#   One colour scale per variable for all rounds (so rounds can be compared), one
#   legend per column, a scale bar once. The round labels (years) sit in their own narrow column on the left,
#   left-aligned exactly under the panel tag "a" (owner 2026-12-20).
# Reads   pfpn_manuscript/interim/analysis_plots.rds, interim/maize_mask.tif (03e);
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds; config.yml
# Writes  pfpn_manuscript/figures/Fig2_descriptive_maps.{png,pdf}
#         pfpn_manuscript/figures/Fig2_descriptive_maps_<variable>.tif (5 layers each: the surfaces drawn)
#         pfpn_manuscript/figures/Fig2_descriptive_maps_medians.csv (national median per round; no locations)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04d_figures_descriptive_maps.R")   (about 1 min)
# Needs   install.packages(c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra",
#                            "fields", "ragg", "tibble", "scales"))
#         base packages: stats, utils, grDevices, grid; font Arial
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "fields", "ragg", "tibble", "scales")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
fig_dir <- p(cfg$paths$figures)
ink <- "#191919"; ink2 <- "#666666"; fam <- "Arial"
theme_map <- function() {
  ggplot2::theme_void(base_size = 7, base_family = fam) +
    ggplot2::theme(text = ggplot2::element_text(colour = ink),
                   strip.text = ggplot2::element_text(face = "bold", size = 7, hjust = 0.5, margin = ggplot2::margin(b = 1)),
                   plot.title = ggplot2::element_text(face = "bold", size = 7, hjust = 0.5),
                   legend.position = "bottom", legend.title = ggplot2::element_text(size = 6.5, colour = ink, hjust = 0.5),
                   legend.text = ggplot2::element_text(size = 6, colour = ink),
                   legend.key.width = grid::unit(6, "mm"), legend.key.height = grid::unit(2, "mm"),
                   plot.tag = ggplot2::element_text(face = "bold", size = 8))
}

# ---- 1. medians per EA (2024: per district) ------------------------------------------------
a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
m <- a |> dplyr::filter(L4, !panel, !is.na(lat), !is.na(lon))
dist_xy <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat)) |>
  dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
m <- m |> dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(unit = ifelse(wave == 2024, paste("d", adm2), paste("e", source, ea_id)),
                ulat = ifelse(wave == 2024, dlat, lat), ulon = ifelse(wave == 2024, dlon, lon)) |>
  dplyr::filter(!is.na(ulat))
vars <- c(N_rate = "N rate (kg N ha⁻¹)", yield = "Maize yield (kg ha⁻¹)", pfp = "PFP-N (kg kg⁻¹)")
med <- m |> dplyr::summarise(dplyr::across(dplyr::all_of(names(vars)), stats::median), n = dplyr::n(),
                             lat = mean(ulat), lon = mean(ulon), .by = c(wave, unit))
readr::write_csv(m |> dplyr::summarise(dplyr::across(dplyr::all_of(names(vars)), stats::median), plots = dplyr::n(), units = dplyr::n_distinct(unit), .by = wave) |>
                   dplyr::arrange(wave), file.path(fig_dir, "Fig2_descriptive_maps_medians.csv"))

# ---- 2. TPS surfaces on a 0.05 deg grid, inside the maize mask -------------------------------
adm1 <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
mask <- terra::rast(p(cfg$paths$interim, "maize_mask.tif"))
g <- terra::rast(terra::ext(terra::vect(adm1)), resolution = 0.05, crs = "EPSG:4326")
gm <- terra::resample(mask, g, method = "near")
# owner comment 122 (2026-12-14): the MapSPAM mask reaches into Zambia, Mozambique and Lake Malawi; keep only cells
# whose centre lies inside Malawi's land border so that colours sit inside the district borders drawn on top
gm <- terra::mask(gm, terra::vect(adm1))
gp <- terra::as.data.frame(gm, xy = TRUE, na.rm = TRUE)[, c("x", "y")]
loc_all <- unique(med[, c("lon", "lat")])
near <- function(px, py, lx, ly) vapply(seq_along(px), function(i) min(sqrt(((lx - px[i]) * 111 * cos(py[i] * pi / 180))^2 + ((ly - py[i]) * 111)^2)), numeric(1))
gp <- gp[near(gp$x, gp$y, loc_all$lon, loc_all$lat) <= 60, ]
surf <- list()
for (v in names(vars)) for (w in sort(unique(med$wave))) {
  s <- med[med$wave == w & is.finite(med[[v]]) & med[[v]] > 0, ]
  tp <- fields::Tps(cbind(s$lon, s$lat), log(s[[v]]), weights = s$n, miles = FALSE)
  surf[[length(surf) + 1]] <- tibble::tibble(var = v, wave = w, x = gp$x, y = gp$y,
                                             value = exp(as.vector(stats::predict(tp, cbind(gp$x, gp$y)))))
  message(v, " ", w, ": ", nrow(s), " locations, effective df ", round(tp$eff.df, 1))
}
surf <- dplyr::bind_rows(surf)
for (v in names(vars)) {                          # the surfaces drawn, as rasters next to the figure
  rr <- lapply(sort(unique(surf$wave)), function(w) {
    s <- surf[surf$var == v & surf$wave == w, ]
    r <- terra::rast(g); r[terra::cellFromXY(g, cbind(s$x, s$y))] <- s$value; names(r) <- paste0(v, "_", w); r
  })
  terra::writeRaster(terra::rast(rr), file.path(fig_dir, paste0("Fig2_descriptive_maps_", v, ".tif")), overwrite = TRUE)
}

# ---- 3. figure: 5 rows (rounds) x 3 columns (variables) --------------------------------------
pal <- list(N_rate = c("#f7fbff", "#c6dbef", "#6baed6", "#2171b5", "#08306b"),
            yield  = c("#f7fcf5", "#c7e9c0", "#74c476", "#238b45", "#00441b"),
            pfp    = c("#fff5eb", "#fdd0a2", "#fd8d3c", "#d94801", "#7f2704"))
bb <- sf::st_bbox(adm1)
col_plot <- function(v, tag) {
  s <- surf[surf$var == v, ]; s$wave_f <- factor(s$wave)
  lim <- stats::quantile(s$value, c(.02, .98))
  brk <- pretty(lim, n = 3); brk <- brk[brk >= lim[1] & brk <= lim[2]]
  gg <- ggplot2::ggplot() +
    ggplot2::geom_raster(data = s, ggplot2::aes(x, y, fill = value)) +
    ggplot2::geom_sf(data = adm1, fill = NA, colour = ink2, linewidth = 0.12) +
    ggplot2::facet_wrap(~wave_f, ncol = 1) +
    ggplot2::scale_fill_gradientn(colours = pal[[v]], limits = lim, oob = scales::squish, name = vars[[v]], breaks = brk, labels = scales::label_comma(),
                                  guide = ggplot2::guide_colourbar(title.position = "top")) +
    ggplot2::coord_sf(xlim = c(bb[["xmin"]], bb[["xmax"]]), ylim = c(bb[["ymin"]], bb[["ymax"]]), expand = FALSE) +
    ggplot2::labs(tag = tag) + theme_map() +
    ggplot2::theme(strip.text = ggplot2::element_blank(),   # the round labels are drawn in their own column (yr_col below)
                   plot.tag.position = c(0, 1), plot.tag = ggplot2::element_text(face = "bold", size = 8, hjust = 0, vjust = 1))   # same tag placement as yr_col
  gg
}
# round labels (owner 2026-12-20): a narrow text column left of the maps; its tag "a" and the years share the same left edge
# (tag at the plot's top-left corner, hjust = 0; years at x = 0 of a panel that starts at the plot's left edge). One facet per round,
# same panel spacing as the maps, so each year sits at the height of its map row.
yr_col <- function(waves, tag) {
  w <- data.frame(wave_f = factor(waves))
  ggplot2::ggplot(w) +
    ggplot2::geom_text(ggplot2::aes(x = 0, y = 0, label = wave_f), hjust = 0, fontface = "bold", size = 7 / ggplot2::.pt, family = fam, colour = ink) +
    ggplot2::facet_wrap(~wave_f, ncol = 1) +
    ggplot2::scale_x_continuous(limits = c(0, 1), expand = ggplot2::expansion(0)) + ggplot2::scale_y_continuous(limits = c(-1, 1)) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(tag = tag) + theme_map() +
    ggplot2::theme(strip.text = ggplot2::element_blank(), plot.margin = ggplot2::margin(5.5, 0, 5.5, 0),
                   plot.tag.position = c(0, 1), plot.tag = ggplot2::element_text(face = "bold", size = 8, hjust = 0, vjust = 1))
}
# scale bar (100 km) in the empty south-west corner of the last N-rate panel
sb_lat <- bb[["ymin"]] + 0.35; sb_lon <- bb[["xmin"]] + 0.1; km100 <- 100 / (111 * cos(sb_lat * pi / 180))
p1 <- col_plot("N_rate", NULL) +
  ggplot2::geom_segment(data = data.frame(wave_f = factor(2024)), ggplot2::aes(x = sb_lon, xend = sb_lon + km100, y = sb_lat, yend = sb_lat),
                        linewidth = 0.6, colour = ink, inherit.aes = FALSE) +
  ggplot2::geom_text(data = data.frame(wave_f = factor(2024)), ggplot2::aes(x = sb_lon + km100 / 2, y = sb_lat + 0.25, label = "100 km"),
                     size = 2, family = fam, colour = ink, inherit.aes = FALSE)
g2 <- (yr_col(sort(unique(surf$wave)), "a") | p1 | col_plot("yield", "b") | col_plot("pfp", "c")) + patchwork::plot_layout(widths = c(0.2, 1, 1, 1))
ggplot2::ggsave(file.path(fig_dir, "Fig2_descriptive_maps.png"), g2, width = 120, height = 230, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
ggplot2::ggsave(file.path(fig_dir, "Fig2_descriptive_maps.pdf"), g2, width = 120, height = 230, units = "mm", device = grDevices::cairo_pdf, bg = "white")
message("written ", file.path(fig_dir, "Fig2_descriptive_maps.png"), " and .pdf")

# ------------------------------- END OF SCRIPT --------------------------------
