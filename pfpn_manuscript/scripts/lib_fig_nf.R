# ==============================================================================
# lib_fig_nf.R - shared drawing helpers for the NF revision figures (Fig 1, Fig 3, Fig 7b, SR10, report figures)
# ------------------------------------------------------------------------------
# What it does   Defines (no side effects, nothing is run): the source colours / shapes / line types, the Nature-style
#                theme, save_fig_nf(), a map scale bar with breaks from config fig_scalebar_km placed in the emptiest
#                corner, and one drawing function per figure: fig_map(), fig_dumbbell(), fig_f3(), fig_f7b(),
#                fig_optionB(), fig8_survey(), fig8_main(), fig8_personal(), fig8_rf_scales(). All of them read the Task 6 tables (03m) or the map layers (Fig1a_map_layers.gpkg);
#                none reads plot-level data. Personal report (round 2 task 7): fig5_plot_term() (03i RV13), compare_inputs(),
#                fig2_compare() and fig4a_compare() (main beside a variant, from the Fig. 2 surfaces and the Fig. 4a cells).
# Reads          nothing by itself; used by 04_figures.R, 05_supplement.R and 04j_figures_report.R through
#                source(here::here("pfpn_manuscript", "scripts", "lib_fig_nf.R"))
# Writes         nothing by itself (save_fig_nf() writes PNG 600 dpi, vector PDF and, when `data` is given, the CSV
#                behind the figure)
# Run            not run on its own
# Needs          install.packages(c("dplyr", "ggplot2", "patchwork", "sf", "ragg", "readr", "tibble", "viridisLite", "scales", "yaml", "here"))
#                reads params/config.yml once (match_radius_km for the "IHS within <km> km" labels, fig_scalebar_km)
#                base packages: grDevices, grid, stats, utils. Font Arial (Windows default).
# Colours        IHS #257de0, crop-cut surveys (EiA + AIDI pooled) #f47230, on-farm #00b894, on-station #f2a600 (one per source, everywhere);
#                Fig 1 only (round 3 task 1) splits the crop cuts: EiA 2022/23 #cc79a7 and AIDI 2023/24 #7a0177 (NF_CC; Okabe-Ito reddish purple
#                and a dark purple; CIELAB distance >= 44 to each other and to the four colours above, >= 34 under simulated red-green
#                colour blindness); the pooled "both" row of Fig 1b keeps #f47230.
#                shape and line type are the second cue. RHoMIS and IFPRI are never drawn (owner decision D8).
# ==============================================================================

NF <- list(
  ihs = "#257de0", eia = "#f47230", onfarm = "#00b894", onstation = "#f2a600", ink = "#191919", ink2 = "#666666", grid = "#e6e6e6",
  src = c(`Crop-cut surveys` = "#f47230", `On-farm trials` = "#00b894", `On-station trials` = "#f2a600"),
  shape_src = c(`Crop-cut surveys` = 17, `On-farm trials` = 15, `On-station trials` = 18),          # filled; the open twin (2, 0, 5) = IHS near
  shape_near = c(`Crop-cut surveys` = 2, `On-farm trials` = 0, `On-station trials` = 5),
  shape_map = c(`Crop-cut surveys` = 24, `On-farm trials` = 22, `On-station trials` = 23),         # fill-able twins for the map
  lt_src = c(`Crop-cut surveys` = "solid", `On-farm trials` = "solid", `On-station trials` = "22"),
  fam = "Arial")
FIG_SOURCES <- names(NF$src)
REGIONS_NF <- c("North", "Central", "South")
# labels and scale bar read from config (final fix wave 2026-12-19: no typed distances)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
NF_CFG <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
if (is.null(NF_CFG$match_radius_km) || is.null(NF_CFG$fig_scalebar_km)) stop("config key missing: match_radius_km or fig_scalebar_km", call. = FALSE)
NEAR <- paste0("IHS within ", NF_CFG$match_radius_km, " km")          # e.g. "IHS within 20 km"
SCALEBAR_KM <- as.numeric(unlist(NF_CFG$fig_scalebar_km))                # c(0, 20, 50, 100)
# Fig 1 only (round 3 task 1, owner R3-2): the crop-cut surveys drawn apart; labels from config sources$crop_cut_labels
CC_LAB <- unlist(NF_CFG$sources$crop_cut_labels)
if (!all(c("eia", "aidi", "both") %in% names(CC_LAB)) || anyNA(CC_LAB) || anyDuplicated(CC_LAB) > 0) stop("config key missing or incomplete: sources$crop_cut_labels (eia, aidi, both)", call. = FALSE)
NF_CC <- c(eia = "#cc79a7", aidi = "#7a0177", both = NF$eia)                        # colour of each crop-cut row / map series
CC_COL <- stats::setNames(NF_CC, CC_LAB[names(NF_CC)])
F1B_SRC <- c(CC_LAB[["eia"]], CC_LAB[["aidi"]], CC_LAB[["both"]], "On-farm trials", "On-station trials")   # rows of Fig 1b, top to bottom
F1B_COL <- c(CC_COL, NF$src[c("On-farm trials", "On-station trials")])[F1B_SRC]
MAP_SRC <- c(CC_LAB[["eia"]], CC_LAB[["aidi"]], "On-farm trials", "On-station trials")                    # map symbols of Fig 1a (report version, crop-cut detail)
# round 4 task 1 (owner R4-4): the main-paper Fig 1 draws the crop-cut surveys as ONE source, in the existing "both" colour (#f47230) and the
# triangle shape (the config switch fig1_main_crop_cut says which version the main draft uses, owner R4-11); the personal report keeps the EiA / AIDI / both detail (detail = TRUE in fig_map and fig_dumbbell)
CC_ONE <- CC_LAB[["both"]]                                                                              # "Crop-cut surveys 2022/23 and 2023/24" (owner R4-10, from config)
MAP_SRC_MAIN <- c(CC_ONE, "On-farm trials", "On-station trials")
F1B_SRC_MAIN <- c(CC_LAB[["both"]], "On-farm trials", "On-station trials")                             # rows of the main Fig 1b (pooled row)

theme_nf <- function() {
  ggplot2::theme_classic(base_size = 7, base_family = NF$fam) +
    ggplot2::theme(text = ggplot2::element_text(colour = NF$ink),
                   axis.text = ggplot2::element_text(colour = NF$ink2, size = 6),
                   axis.title = ggplot2::element_text(colour = NF$ink, size = 7),
                   axis.line = ggplot2::element_line(colour = NF$ink2, linewidth = 0.3),
                   axis.ticks = ggplot2::element_line(colour = NF$ink2, linewidth = 0.3),
                   panel.grid.major.y = ggplot2::element_line(colour = NF$grid, linewidth = 0.25),
                   strip.background = ggplot2::element_blank(),
                   strip.text = ggplot2::element_text(face = "plain", size = 7, hjust = 0.5),
                   legend.text = ggplot2::element_text(size = 6, colour = NF$ink),
                   legend.title = ggplot2::element_text(size = 6, colour = NF$ink),
                   legend.key.size = grid::unit(3, "mm"),
                   legend.margin = ggplot2::margin(0, 0, 0, 0),
                   legend.box.spacing = grid::unit(1.5, "mm"),
                   plot.tag = ggplot2::element_text(face = "bold", size = 8),
                   plot.margin = ggplot2::margin(2, 3, 2, 2, "mm"))
}

# PNG at 600 dpi (RGB), vector PDF; the data behind the figure next to it when given
save_fig_nf <- function(g, name, dir, w_mm = 183, h_mm = 120, data = NULL) {
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  if (!is.null(data)) readr::write_csv(data, file.path(dir, paste0(name, ".csv")))
  png <- file.path(dir, paste0(name, ".png")); pdf <- file.path(dir, paste0(name, ".pdf"))
  ggplot2::ggsave(png, g, width = w_mm, height = h_mm, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(pdf, g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  message(format(Sys.time(), "%H:%M:%S"), " | written ", png, " and .pdf (", w_mm, " x ", h_mm, " mm)")
  invisible(c(png, pdf))
}

# ---- scale bar (map in a metric CRS, here EPSG:32736) with breaks from config fig_scalebar_km (0, 20, 50, 100 km) --------------------------------
# `busy` = an sf object (regions, hexagons, sites) that the bar must avoid; the corner with the least overlap is used.
scale_bar_nf <- function(bb, busy, breaks_km = SCALEBAR_KM, pad_km = 12, h_km = 7, label_pt = 5, exclude = character()) {
  w <- max(breaks_km) * 1000; h <- h_km * 1000; pad <- pad_km * 1000
  lab_h <- 16000                                                        # room for the numbers above the bar
  corners <- list(BL = c(bb[["xmin"]] + pad, bb[["ymin"]] + pad), BR = c(bb[["xmax"]] - pad - w - 14000, bb[["ymin"]] + pad),
                  TL = c(bb[["xmin"]] + pad, bb[["ymax"]] - pad - h - lab_h), TR = c(bb[["xmax"]] - pad - w - 14000, bb[["ymax"]] - pad - h - lab_h))
  corners <- corners[setdiff(names(corners), exclude)]                  # e.g. "TR" is taken by the north arrow
  busy_u <- sf::st_union(sf::st_geometry(busy))
  score <- vapply(corners, function(o) {
    box <- sf::st_as_sfc(sf::st_bbox(c(xmin = o[1] - 4000, xmax = o[1] + w + 22000, ymin = o[2] - 4000, ymax = o[2] + h + lab_h), crs = sf::st_crs(busy)))
    as.numeric(sf::st_area(sf::st_intersection(box, busy_u))) |> sum()
  }, numeric(1))
  best <- names(which.min(score)); o <- corners[[best]]
  x0 <- o[1]; y0 <- o[2]
  nb <- length(breaks_km); stopifnot(nb >= 2, breaks_km[1] == 0, !is.unsorted(breaks_km))
  seg <- data.frame(xmin = x0 + utils::head(breaks_km, -1) * 1000, xmax = x0 + breaks_km[-1] * 1000,
                    fill = rep_len(c("black", "white"), nb - 1))   # alternating segments
  list(corner = best, scores = score,
       layers = list(
         ggplot2::geom_rect(data = seg, ggplot2::aes(xmin = xmin, xmax = xmax, ymin = y0, ymax = y0 + h, fill = NULL),
                            fill = seg$fill, colour = NF$ink, linewidth = 0.25, inherit.aes = FALSE),
         ggplot2::geom_text(data = data.frame(x = x0 + breaks_km * 1000, y = y0 + h + 3500, l = as.character(breaks_km)),
                            ggplot2::aes(x, y, label = l), size = label_pt / ggplot2::.pt, family = NF$fam, colour = NF$ink, vjust = 0, inherit.aes = FALSE),
         ggplot2::geom_text(data = data.frame(x = x0 + w + 3000, y = y0 + h / 2, l = "km"),
                            ggplot2::aes(x, y, label = l), size = label_pt / ggplot2::.pt, family = NF$fam, colour = NF$ink, hjust = 0, vjust = 0.5, inherit.aes = FALSE)),
       table = data.frame(corner = best, x0_m = x0, y0_m = y0, breaks_km = paste(breaks_km, collapse = ", ")))
}

# ---- north arrow (round 4 task 1): arrow plus "N", top right inside the map frame (map in a metric CRS) -----------------------------
# Returns the layers and a one-row table (arrow base/tip and the "N" position, metres) so that tests can check where it sits.
north_arrow_nf <- function(bb, pad_km = 14, len_km = 45, label_pt = 6) {
  x <- bb[["xmax"]] - pad_km * 1000 - 8000; ytop <- bb[["ymax"]] - pad_km * 1000
  y_tip <- ytop - 16000; y_base <- y_tip - len_km * 1000            # "N" sits above the tip
  list(layers = list(
         ggplot2::geom_segment(data = data.frame(x = x, y = y_base, yend = y_tip), ggplot2::aes(x = x, xend = x, y = y, yend = yend), inherit.aes = FALSE,
                               colour = NF$ink, linewidth = 0.5, arrow = grid::arrow(length = grid::unit(1.6, "mm"), type = "closed")),
         ggplot2::geom_text(data = data.frame(x = x, y = y_tip + 2500, l = "N"), ggplot2::aes(x, y, label = l), size = label_pt / ggplot2::.pt,
                            family = NF$fam, fontface = "bold", vjust = 0, hjust = 0.5, colour = NF$ink, inherit.aes = FALSE)),
       table = data.frame(x_m = x, y_base_m = y_base, y_tip_m = y_tip, y_label_m = y_tip + 2500))
}

# ---- Fig 1a: map ------------------------------------------------------------------------------------------------------------
# lay = list(sites, ihs_hex, ihs_2024_districts, regions), read from Fig1a_map_layers.gpkg and transformed to EPSG:32736
fig_map <- function(lay, tag = "a", hex_km, hex_min, detail = TRUE) {
  stopifnot(is.numeric(hex_km), is.numeric(hex_min))
  crs_m <- 32736
  tr <- function(x) sf::st_transform(x, crs_m)
  reg <- tr(lay$regions); hex <- tr(lay$ihs_hex); d24 <- tr(lay$ihs_2024_districts); st <- tr(lay$sites)
  if (!"survey" %in% names(st)) stop("Fig1a_map_layers.gpkg `sites` has no survey column: rerun 03m", call. = FALSE)
  # crop-cut cells are drawn per survey (two colours, one shape); trial sites keep shape by source and fill by harvest year
  # detail = FALSE (main paper): one crop-cut source; detail = TRUE (personal report): EiA and AIDI apart
  map_src <- if (detail) MAP_SRC else MAP_SRC_MAIN
  cc_lab <- if (detail) CC_LAB[c("eia", "aidi")] else CC_ONE
  cc_col <- if (detail) CC_COL[CC_LAB[c("eia", "aidi")]] else stats::setNames(NF_CC[["both"]], CC_ONE)
  st$source <- ifelse(st$series == "Crop-cut surveys",
                      if (detail) ifelse(st$survey %in% "EiA 2022/23", CC_LAB[["eia"]], ifelse(st$survey %in% "AIDI 2023/24", CC_LAB[["aidi"]], NA)) else CC_ONE,
                      st$series)
  if (anyNA(st$source) || !all(st$source %in% map_src)) stop("Fig 1a: sites with a source or survey that is not drawn: ", paste(unique(st$series[is.na(st$source) | !st$source %in% map_src]), collapse = ", "), call. = FALSE)
  st$source <- factor(st$source, map_src)
  st <- st[order(st$harvest_year, na.last = FALSE), ]                       # later years drawn last; unknown year at the bottom
  cc <- st[st$source %in% cc_lab, ]; st <- st[!st$source %in% cc_lab, ]   # crop cuts: own layer on top
  d24$source <- factor("IHS 2024 (district)", c(map_src, "IHS 2024 (district)"))
  bb <- sf::st_bbox(reg)
  sb <- scale_bar_nf(bb, rbind(sf::st_sf(geometry = sf::st_geometry(reg)), sf::st_sf(geometry = sf::st_geometry(hex)), sf::st_sf(geometry = sf::st_geometry(st))), exclude = "TR")
  na_ <- north_arrow_nf(bb)
  yrs <- range(st$harvest_year, na.rm = TRUE)       # colour bar = trial harvest years (crop cuts are coloured by survey)
  lev_all <- c(map_src, "IHS 2024 (district)")
  src_lab <- function(x) sub("^(Crop-cut surveys) (2022)", "\\1\n\\2", sub("^(Crop-cut survey \\w+) ", "\\1\n", x))       # two-line legend keys: a one-line AIDI label would push panel b's legend off the figure
  # hexagon legend: starts at the minimum drawn count (hex_min) and ends at the maximum
  hex_breaks <- sort(unique(round(c(hex_min, pretty(c(hex_min, max(hex$n_eas, hex_min + 1)), 3)))))
  hex_breaks <- hex_breaks[hex_breaks >= hex_min & hex_breaks <= max(hex$n_eas, hex_min + 1)]
  g <- ggplot2::ggplot() +
    ggplot2::geom_sf(data = reg, fill = "#f4f4f4", colour = NF$ink2, linewidth = 0.3) +
    ggplot2::geom_sf(data = hex, ggplot2::aes(alpha = n_eas), fill = NF$ihs, colour = NA) +
    ggplot2::geom_sf(data = reg, fill = NA, colour = NF$ink2, linewidth = 0.3) +
    ggplot2::geom_sf(data = d24, ggplot2::aes(shape = source, colour = source), size = 1.3, stroke = 0.35, fill = NA) +
    ggplot2::geom_sf(data = st, ggplot2::aes(shape = source, fill = harvest_year, colour = source), size = 1.8, stroke = 0.3) +
    ggplot2::geom_sf(data = st[is.na(st$harvest_year), ], ggplot2::aes(shape = source, colour = source), size = 1.8, fill = "grey75", stroke = 0.3, show.legend = FALSE) +
    ggplot2::geom_sf(data = cc, ggplot2::aes(shape = source, colour = source), size = 1.8, stroke = 0.3) +
    ggplot2::scale_alpha_continuous(range = c(0.25, 0.9), limits = c(hex_min, max(hex$n_eas, hex_min + 1)), breaks = hex_breaks, name = paste0("IHS EAs per\n", hex_km, "-km cell"),
                                    guide = ggplot2::guide_legend(order = 3, override.aes = list(fill = NF$ihs, colour = NA, shape = 22, size = 3))) +
    # shape 17 (filled triangle, colour only) for both crop-cut surveys; trials 22 / 23 (fill = harvest year, black outline)
    ggplot2::scale_shape_manual(values = c(stats::setNames(c(rep(17, length(cc_lab)), NF$shape_map[c("On-farm trials", "On-station trials")]), map_src), `IHS 2024 (district)` = 1),
                                breaks = lev_all, limits = lev_all, drop = FALSE, name = "Source", labels = src_lab,
                                guide = ggplot2::guide_legend(order = 1, override.aes = list(fill = c(rep("grey70", length(map_src)), NA), size = 2),
                                                              theme = ggplot2::theme(legend.key.spacing.y = grid::unit(1.2, "mm"), legend.text = ggplot2::element_text(size = 6, lineheight = 0.95)))) +
    ggplot2::scale_colour_manual(values = c(cc_col, stats::setNames(rep("black", 2), c("On-farm trials", "On-station trials")), `IHS 2024 (district)` = NF$ihs), breaks = lev_all, limits = lev_all,
                                 drop = FALSE, name = "Source", labels = src_lab, guide = ggplot2::guide_legend(order = 1)) +
    ggplot2::scale_fill_viridis_c(option = "viridis", limits = yrs, breaks = pretty(yrs, 3), name = "Harvest year", na.value = "grey75",
                                  guide = ggplot2::guide_colourbar(order = 2, barheight = grid::unit(14, "mm"), barwidth = grid::unit(2.5, "mm"), ticks.linewidth = 0.25)) +
    sb$layers +
    na_$layers +                                                              # north arrow, top right (round 4 task 1; the bare "N" at the top left is gone)
    ggplot2::coord_sf(crs = crs_m, datum = 4326, expand = FALSE, xlim = c(bb[["xmin"]], bb[["xmax"]]), ylim = c(bb[["ymin"]], bb[["ymax"]])) +
    ggplot2::scale_x_continuous(breaks = c(33, 34, 35, 36)) + ggplot2::scale_y_continuous(breaks = seq(-17, -10, 2)) +
    ggplot2::labs(x = NULL, y = NULL, tag = tag) +
    theme_nf() + ggplot2::theme(axis.line = ggplot2::element_blank(), panel.grid.major = ggplot2::element_line(colour = "#ececec", linewidth = 0.2),
                                panel.border = ggplot2::element_rect(colour = NF$ink2, fill = NA, linewidth = 0.3))
  attr(g, "scale_bar") <- sb$table
  attr(g, "north_arrow") <- cbind(na_$table, xmin = bb[["xmin"]], xmax = bb[["xmax"]], ymin = bb[["ymin"]], ymax = bb[["ymax"]])
  g
}

# ---- Fig 6a n labels (round 4 task 1): plots behind each ladder estimate (column plots_used of ladder_trend_verdicts.csv) -------------
# One label per row of the cumulative ladder and design; the sensitivity rows (S1-S8, A) carry no label.
ladder_n_labels <- function(lad) {
  stopifnot(all(c("rung", "design", "plots_used") %in% names(lad)))
  out <- lad[lad$rung %in% paste0("L", 1:5), c("label", "design", "rung", "plots_used")]
  if (anyNA(out$plots_used)) stop("Fig 6a: plots_used missing for a ladder rung", call. = FALSE)
  out$n_lab <- paste0("n = ", format(out$plots_used, big.mark = ",", trim = TRUE))   # plain text (tests)
  out
}
# y-axis labels of the ladder rows with the n in a second line: "(*n* = 27,423 | 7,334)", italic n (ggtext markup), each number in its design colour
# (cross-sections first, then the panel). Returns a named character vector: row label -> markdown label.
ladder_y_labels <- function(lad, cols) {
  nl <- ladder_n_labels(lad); nm <- c("Cross-sections", "IHPS panel, household FE")
  stopifnot(all(nm %in% names(cols)))
  fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
  vapply(unique(nl$label), function(l) {
    v <- nl[nl$label == l, ]
    nn <- vapply(nm, function(k) { x <- v$plots_used[v$design == k]; if (length(x) != 1) stop("Fig 6a: ", l, " has no single plots_used for ", k, call. = FALSE); paste0("<span style='color:", cols[[k]], "'>", fmt(x), "</span>") }, "")
    paste0(l, "<br>(*n* = ", nn[[1]], " | ", nn[[2]], ")")
  }, "")
}

# ---- dumbbells: source median vs nearby-IHS median, rows = sources, columns = N rate, yield, PFP-N ------------------------------
# n labels of Fig 1b (round 4 task 1): n source plots and n IHS plots within the radius, read from the table, one pair per source
f1b_n_table <- function(f1b) {
  stopifnot(all(c("source", "source_plots", "ihs_near_plots") %in% names(f1b)))
  n <- dplyr::distinct(f1b[, c("source", "source_plots", "ihs_near_plots")])
  if (anyDuplicated(n$source) > 0) stop("Fig 1b n labels: a source has several plot counts across variables: ", paste(unique(n$source[duplicated(n$source)]), collapse = "; "), call. = FALSE)
  # owner 2026-12-21: sample sizes read (n = 951) with an italic n (Nature style); markdown for ggtext (<br> = new line); `plain` is the same text without markup
  fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
  n$label <- paste0("(*n* = ", fmt(n$source_plots), ")<br>(IHS *n* = ", fmt(n$ihs_near_plots), ")")
  n$plain <- paste0("(n = ", fmt(n$source_plots), ") (IHS n = ", fmt(n$ihs_near_plots), ")")
  n
}

fig_dumbbell <- function(f1b, tag = "b", detail = TRUE) {
  vl <- c(N_rate = "N rate (kg N ha\u207b\u00b9)", yield = "Maize yield (kg ha\u207b\u00b9)", pfp = "PFP-N (kg kg\u207b\u00b9)")
  # rows (round 3 task 1): EiA, AIDI, both crop-cut surveys pooled, on-farm, on-station; labels from config sources$crop_cut_labels
  # detail = FALSE (main paper): the pooled crop-cut row only, drawn as the one crop-cut source
  if (!detail) f1b <- f1b[f1b$source %in% F1B_SRC_MAIN | !f1b$source %in% F1B_SRC, ]
  if (!all(f1b$source %in% F1B_SRC)) stop("Fig 1b: sources not drawn: ", paste(setdiff(unique(f1b$source), F1B_SRC), collapse = "; "), call. = FALSE)
  src_short <- stats::setNames(c("Crop-cut survey\nEiA 2022/23", "Crop-cut survey\nAIDI 2023/24\n(El Ni\u00f1o)", "Crop-cut surveys\n2022/23 and 2023/24", "On-farm\ntrials", "On-station\ntrials"), F1B_SRC)
  src_short <- src_short[intersect(F1B_SRC, f1b$source)]
  nt <- f1b_n_table(f1b); src_short <- gsub("\n", "<br>", src_short, fixed = TRUE)
  src_short <- stats::setNames(paste0(src_short, "<br>", nt$label[match(names(src_short), nt$source)]), names(src_short))   # (n = ...) under each row label, ggtext markup
  dd <- dplyr::bind_rows(
    f1b |> dplyr::transmute(source, variable, type = "Source", m = source_median, lo = source_low, hi = source_high),
    f1b |> dplyr::transmute(source, variable, type = NEAR, m = ihs_near_median, lo = ihs_near_low, hi = ihs_near_high)) |>
    dplyr::mutate(source = factor(source, F1B_SRC), variable = factor(variable, names(vl), vl), type = factor(type, c("Source", NEAR)),
                  fill = ifelse(type == "Source", F1B_COL[as.character(source)], "white"))
  # owner 2026-12-20: the source row and the IHS-within-km row are dodged vertically (source above, IHS below; offset +/- DODGE_1B / 4,
  # the same as position_dodge(width = DODGE_1B) with two groups) so their 95% CIs never overlap. Each facet row holds one source, drawn
  # at y = 1; no connector between the two medians (owner 2026-12-20: only the estimates and their CIs).
  DODGE_1B <- 0.5
  dd <- dd |> dplyr::mutate(y = 1 + ifelse(type == "Source", 1, -1) * DODGE_1B / 4)
  g <- ggplot2::ggplot() +
    ggplot2::geom_linerange(data = dd, ggplot2::aes(xmin = lo, xmax = hi, y = y, colour = source), linewidth = 0.4) +
    ggplot2::geom_point(data = dd, ggplot2::aes(m, y, colour = source, shape = type, fill = fill), size = 2, stroke = 0.6) +
    ggplot2::facet_grid(source ~ variable, scales = "free", switch = "y", labeller = ggplot2::labeller(source = src_short)) +
    ggplot2::scale_colour_manual(values = F1B_COL, guide = "none") + ggplot2::scale_fill_identity() +
    ggplot2::scale_shape_manual(values = stats::setNames(c(21, 21), c("Source", NEAR)), name = "Median and 95% CI",
                                guide = ggplot2::guide_legend(order = 4, override.aes = list(fill = c("grey35", "white"), colour = "grey35", size = 2),
                                                              theme = ggplot2::theme(legend.margin = ggplot2::margin(l = 4, unit = "mm")))) +   # gap from panel a's legends
    ggplot2::scale_y_continuous(limits = c(0.3, 1.7), expand = ggplot2::expansion(0)) + ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0.1, 0.1)), breaks = scales::breaks_pretty(3), labels = scales::label_comma()) +
    ggplot2::labs(x = NULL, y = NULL, tag = tag) +
    theme_nf() + ggplot2::theme(axis.text.y = ggplot2::element_blank(), axis.ticks.y = ggplot2::element_blank(), axis.line.y = ggplot2::element_blank(),
                                strip.placement = "outside", strip.text.y.left = ggtext::element_markdown(angle = 0, hjust = 1, size = 6.5),
                                strip.text.x = ggplot2::element_text(size = 6.5), panel.grid.major.y = ggplot2::element_blank(),
                                panel.grid.major.x = ggplot2::element_line(colour = NF$grid, linewidth = 0.25), panel.spacing = grid::unit(2.5, "mm"))
  attr(g, "row_labels") <- src_short   # the strip text of each row, n included (tests read it)
  g
}

# ---- Fig 1 composed: map (a) + dumbbells (b) + shared legends; detail = FALSE pooled crop cuts, TRUE EiA / AIDI / both (round 4 task 1) ----------
fig1_compose <- function(lay, f1b, hex_km, hex_min, detail) {
  g1a <- fig_map(lay, tag = "a", hex_km = hex_km, hex_min = hex_min, detail = detail)
  g1b <- fig_dumbbell(f1b, tag = "b", detail = detail)
  g <- patchwork::wrap_plots(A = g1a, B = g1b, C = patchwork::guide_area(), design = "AB\nAC", widths = c(0.38, 0.62), heights = c(0.66, 0.34), guides = "collect") &
    ggplot2::theme(legend.position = "right", legend.box = "horizontal", legend.box.just = "top", legend.spacing.x = grid::unit(2, "mm"),
                   legend.justification = c(0, 1))   # owner 2026-12-20: legends pushed left in the guide area (the gap before b's legend is set in fig_dumbbell)
  list(fig = g, map = g1a, f1b_drawn = if (detail) f1b else f1b[!f1b$source %in% CC_LAB[c("eia", "aidi")], ])
}

# ---- Fig 3: N rate, yield, PFP-N (rows) x Malawi, North, Central, South (columns) against harvest year -------------------------
F3_SERIES <- c("IHS all", "IHPS", "IHS near Crop-cut surveys", "IHS near On-farm trials", "IHS near On-station trials", FIG_SOURCES)
F3_LAB <- c(`IHS all` = "IHS, all plots", IHPS = "IHPS panel", `IHS near Crop-cut surveys` = paste(NEAR, "of crop-cut sites"),
            `IHS near On-farm trials` = paste(NEAR, "of on-farm trials"), `IHS near On-station trials` = paste(NEAR, "of on-station trials"),
            `Crop-cut surveys` = "Crop-cut surveys", `On-farm trials` = "On-farm trials", `On-station trials` = "On-station trials")
f3_style <- function() {
  src_of <- function(s) sub("^IHS near ", "", s)
  col <- c(`IHS all` = NF$ihs, IHPS = NF$ihs, stats::setNames(NF$src[src_of(F3_SERIES[3:5])], F3_SERIES[3:5]), NF$src)
  shp <- c(`IHS all` = 16, IHPS = 3, stats::setNames(NF$shape_near[src_of(F3_SERIES[3:5])], F3_SERIES[3:5]), NF$shape_src)
  list(col = col[F3_SERIES], shp = shp[F3_SERIES])
}
fig_f3 <- function(f3) {
  vl <- c(N_rate = "N rate (kg N ha\u207b\u00b9)", yield = "Yield (kg ha\u207b\u00b9)", pfp = "PFP-N (kg kg\u207b\u00b9)")
  stl <- f3_style()
  off <- c(`IHS all` = -0.55, IHPS = 0.55, `IHS near Crop-cut surveys` = -0.2, `IHS near On-farm trials` = 0.0, `IHS near On-station trials` = 0.2,
           `Crop-cut surveys` = 0, `On-farm trials` = 0, `On-station trials` = 0)
  dd <- f3 |> dplyr::mutate(series = factor(series, F3_SERIES), x = mid_year + off[as.character(series)],
                            region = factor(region, c("Malawi", REGIONS_NF)), variable = factor(variable, names(vl), vl))
  pres <- intersect(F3_SERIES, as.character(unique(dd$series)))   # series with no drawn point (e.g. on-station trials) get no legend entry
  tag <- data.frame(region = factor("Malawi", levels(dd$region)), variable = factor(vl, vl), l = letters[1:3], x = -Inf, y = Inf)
  xr <- range(dd$mid_year) + c(-1.2, 1.2)
  # every series, trials included (owner 2026-12-20), as a point with its 95% CI bar: no ribbon, no line joining the years
  ggplot2::ggplot(mapping = ggplot2::aes(x, gmean, colour = series, shape = series, fill = series)) +
    ggplot2::geom_linerange(data = dd, ggplot2::aes(ymin = low, ymax = high), linewidth = 0.4, show.legend = FALSE) +
    ggplot2::geom_point(data = dd, size = 1.6, stroke = 0.5) +
    ggplot2::geom_text(data = tag, ggplot2::aes(x = x, y = y, label = l), inherit.aes = FALSE, hjust = -0.4, vjust = 1.4, fontface = "bold", size = 8 / ggplot2::.pt, family = NF$fam) +
    ggplot2::facet_grid(variable ~ region, scales = "free_y", switch = "y", drop = FALSE) +
    ggplot2::scale_colour_manual(values = stl$col, labels = F3_LAB[pres], breaks = pres, name = NULL, drop = TRUE) +
    ggplot2::scale_fill_manual(values = stats::setNames(ifelse(F3_SERIES %in% FIG_SOURCES | F3_SERIES %in% c("IHS all", "IHPS"), stl$col, "white"), F3_SERIES), breaks = pres, guide = "none") +
    ggplot2::scale_shape_manual(values = stl$shp, labels = F3_LAB[pres], breaks = pres, name = NULL, drop = FALSE) +
    ggplot2::scale_x_continuous(breaks = seq(2010, 2024, 5), limits = xr) +
    ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(mult = c(0, 0.06))) +
    ggplot2::labs(x = "Harvest year", y = NULL) +
    ggplot2::guides(colour = ggplot2::guide_legend(ncol = 3, byrow = TRUE), shape = ggplot2::guide_legend(ncol = 3, byrow = TRUE)) +
    theme_nf() + ggplot2::theme(legend.position = "bottom", legend.key.width = grid::unit(4, "mm"), strip.placement = "outside",
                                strip.text.y.left = ggplot2::element_text(angle = 90, size = 7), strip.text.x = ggplot2::element_text(face = "bold", size = 7),
                                panel.spacing.x = grid::unit(2.5, "mm"), panel.spacing.y = grid::unit(2, "mm"),
                                panel.grid.major.x = ggplot2::element_line(colour = NF$grid, linewidth = 0.25))
}

# ---- Fig 7b: PFP-N against N rate, one panel per region ------------------------------------------------------------------------
fig_f7b <- function(f7, panels = c("North", "Central", "South", "Malawi"), nrow = 2, tag = "b", legend = TRUE, y_max = NA_real_) {
  f7 <- f7 |> dplyr::filter(drawn, region %in% panels) |> dplyr::mutate(region = factor(region, panels))
  ser <- c("IHS all", "IHS near Crop-cut surveys", "IHS near On-farm trials", "IHS near On-station trials", FIG_SOURCES)
  lab <- c(`IHS all` = "IHS, all plots", `IHS near Crop-cut surveys` = paste(NEAR, "of crop-cut sites"), `IHS near On-farm trials` = paste(NEAR, "of on-farm trials"),
           `IHS near On-station trials` = paste(NEAR, "of on-station trials"), `Crop-cut surveys` = "Crop-cut surveys", `On-farm trials` = "On-farm trials", `On-station trials` = "On-station trials")
  src_of <- function(s) sub("^IHS near ", "", s)
  col <- c(`IHS all` = NF$ihs, stats::setNames(NF$src[src_of(ser[2:4])], ser[2:4]), NF$src)[ser]
  shp <- c(`IHS all` = NA, stats::setNames(rep(NA, 3), ser[2:4]), NF$shape_src)[ser]
  # owner 2026-12-20: one dash pattern per "IHS near" line: crop-cut "22", on-farm "13", on-station "42"
  lt  <- c(`IHS all` = "solid", stats::setNames(c("22", "13", "42"), ser[2:4]), stats::setNames(rep("blank", 3), FIG_SOURCES))[ser]
  f7$series <- factor(f7$series, ser)
  pres <- intersect(ser, as.character(unique(f7$series)))   # legend lists only the series drawn in these panels
  ln <- f7 |> dplyr::filter(kind == "line"); pt <- f7 |> dplyr::filter(grepl("^point", kind))
  ggplot2::ggplot(mapping = ggplot2::aes(N_mid, median, colour = series, fill = series, shape = series)) +
    ggplot2::geom_ribbon(data = ln, ggplot2::aes(ymin = q25, ymax = q75, group = series), alpha = 0.06, colour = NA, show.legend = FALSE) +   # owner 2026-12-20: lighter
    ggplot2::geom_line(data = ln, ggplot2::aes(linetype = series), linewidth = 0.5) +
    ggplot2::geom_linerange(data = pt, ggplot2::aes(ymin = q25, ymax = q75), linewidth = 0.4, show.legend = FALSE) +
    ggplot2::geom_point(data = pt, size = 1.7) +
    ggplot2::facet_wrap(~region, nrow = nrow, drop = FALSE) +
    ggplot2::scale_colour_manual(values = col, labels = lab[pres], breaks = pres, name = NULL, drop = FALSE) +
    ggplot2::scale_fill_manual(values = col, breaks = pres, guide = "none") +
    ggplot2::scale_shape_manual(values = shp, labels = lab[pres], breaks = pres, name = NULL, na.value = NA, drop = FALSE) +
    ggplot2::scale_linetype_manual(values = lt, labels = lab[pres], breaks = pres, name = NULL, drop = FALSE) +
    ggplot2::scale_x_continuous(breaks = seq(0, 150, 50), limits = c(10, 155)) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(c(0, 0.03))) +
    ggplot2::coord_cartesian(ylim = c(0, y_max)) +                 # a cap cuts the drawing only; no row is dropped
    ggplot2::labs(x = "N rate (kg N ha\u207b\u00b9)", y = "PFP-N (kg kg\u207b\u00b9)", tag = tag) +
    ggplot2::guides(colour = ggplot2::guide_legend(ncol = 2, byrow = TRUE, override.aes = list(linewidth = 0.5))) +
    theme_nf() + ggplot2::theme(legend.position = if (legend) "bottom" else "none", legend.key.width = grid::unit(6, "mm"),
                                strip.text = ggplot2::element_text(face = "bold", size = 7, hjust = 0), panel.spacing = grid::unit(3, "mm"),
                                panel.grid.major.x = ggplot2::element_line(colour = NF$grid, linewidth = 0.25))
}

# ---- personal report, option B: one panel per source, the source's PFP-N line against its nearby IHS line (per region) ----------
fig_optionB <- function(f7, regions = REGIONS_NF) {
  f7 <- f7 |> dplyr::filter(drawn)
  g <- tidyr::expand_grid(region = regions, source = FIG_SOURCES)
  ln <- dplyr::inner_join(g, f7 |> dplyr::filter(kind == "line", grepl("^IHS near", series)) |> dplyr::mutate(source = sub("^IHS near ", "", series)),
                          by = c("region", "source"), relationship = "one-to-many") |> dplyr::mutate(what = NEAR)
  pt <- dplyr::inner_join(g, f7 |> dplyr::filter(grepl("^point", kind)) |> dplyr::mutate(source = series), by = c("region", "source"), relationship = "one-to-many") |> dplyr::mutate(what = "Source")
  has <- g |> dplyr::mutate(has = paste(region, source) %in% c(paste(pt$region, pt$source), paste(ln$region, ln$source)))
  fx <- function(x) dplyr::mutate(x, region = factor(region, regions), source = factor(source, FIG_SOURCES))
  ln <- fx(ln); pt <- fx(pt)
  emp <- fx(has |> dplyr::filter(!has)) |> dplyr::mutate(N_mid = 85, median = 0, lab = "no data in region")
  ggplot2::ggplot(mapping = ggplot2::aes(N_mid, median)) +
    ggplot2::geom_ribbon(data = ln, ggplot2::aes(ymin = q25, ymax = q75), fill = NF$ihs, alpha = 0.15) +
    ggplot2::geom_line(data = ln, ggplot2::aes(linetype = what, colour = what), linewidth = 0.5) +
    ggplot2::geom_linerange(data = pt, ggplot2::aes(ymin = q25, ymax = q75, colour = source), linewidth = 0.4) +
    ggplot2::geom_point(data = pt, ggplot2::aes(colour = source, shape = source), size = 1.8) +
    ggplot2::geom_text(data = emp, ggplot2::aes(label = lab), size = 6 / ggplot2::.pt, family = NF$fam, colour = NF$ink2, vjust = -1) +
    ggplot2::facet_grid(region ~ source, drop = FALSE) +
    ggplot2::scale_colour_manual(values = c(NF$src, stats::setNames(NF$ihs, NEAR)), breaks = c(FIG_SOURCES, NEAR), limits = c(FIG_SOURCES, NEAR), drop = FALSE, name = NULL,
                                 guide = ggplot2::guide_legend(override.aes = list(linetype = c("blank", "blank", "blank", "22"), shape = c(unname(NF$shape_src), NA)))) +
    ggplot2::scale_shape_manual(values = NF$shape_src, guide = "none") +
    ggplot2::scale_linetype_manual(values = stats::setNames("22", NEAR), guide = "none") +
    ggplot2::scale_x_continuous(breaks = seq(0, 150, 50), limits = c(10, 155)) + ggplot2::scale_y_continuous(limits = c(0, NA)) +
    ggplot2::labs(x = "N rate (kg N ha\u207b\u00b9)", y = "PFP-N (kg kg\u207b\u00b9)") +
    theme_nf() + ggplot2::theme(legend.position = "bottom", legend.key.width = grid::unit(6, "mm"), strip.text = ggplot2::element_text(face = "bold", size = 7),
                                panel.grid.major.x = ggplot2::element_line(colour = NF$grid, linewidth = 0.25))
}
# ---- Fig 8: agronomic efficiency of N (AE) -----------------------------------------------------------------------------------
# Survey methods: one colour each (colour-blind-safe, none equal to a source colour). Fig 8 (fig8_main) draws them as points +
# error bars dodged per wave; F8_LT / F8_SH are the second cue in the personal-report version (fig8_personal).
# Round 3 task 3 (owner R3-5, 2026-12-20): the production function (Burke-type) left Fig 8 (table B1 stays, SI robustness); its
# Okabe-Ito #CC79A7 is now EiA 2022/23 in Fig 1 and is not reused. Two methods came in, the spatial-model counterfactual (03r, MA1)
# and the causal forest (03r, CF1). Their colours, #6D2202 (dark brown) and #3D05B4 (deep indigo), were picked by a grid search
# over HCL colours (L 20-70) maximising the smallest CIELAB distance (CIE76) to the four kept method colours (#0072B2, #D55E00,
# #009E73, #56B4E9), the three source colours (NF$src) and the trial-line grey #666666, and to each other, in normal vision and
# under simulated deuteranopia and protanopia (colorspace::deutan / protan): smallest distance 36.7 (brown vs the others, protan),
# 39.4 / 40.2 (deutan), 42.1 / 76.1 (normal); the two new colours are >= 36.7 apart in all three. (Okabe-Ito has no colour
# left: orange #E69F00 is close to on-station #f2a600, yellow #F0E442 too light, black reads as ink.)
# Spatial random forest (round 2 task 5): Okabe-Ito sky blue #56B4E9.
F8_LEV <- c("unadjusted regression", "propensity-score matching", "entropy balancing", "spatial-model counterfactual", "spatial random forest", "causal forest")
F8_LAB <- c("Regression", "Propensity-score matching", "Entropy balancing", "Spatial-model counterfactual", "Spatial random forest", "Causal forest")
F8_COL <- stats::setNames(c("#0072B2", "#D55E00", "#009E73", "#6D2202", "#56B4E9", "#3D05B4"), F8_LAB)
F8_LT  <- stats::setNames(c("solid", "22", "dotted", "dotdash", "longdash", "twodash"), F8_LAB)
F8_SH  <- stats::setNames(c(16, 17, 15, 18, 4, 8), F8_LAB)

# survey AE series: ae = H5 table (regression, matching, entropy balancing), rf = RF1_rf_ae table (03p) already restricted to ONE
# scale (role == "main"), ma = MA1_model_ae table (03r) restricted to the chosen model (role == "main"), cf = CF1_causal_forest_ae
# table (03r); returns source, series (factor), year, estimate, ci_low, ci_high
fig8_survey <- function(ae, rf, ma, cf) {
  if (dplyr::n_distinct(rf$scale) != 1) stop("fig8_survey: rf must hold one scale (filter role == 'main'), has ", paste(unique(rf$scale), collapse = ", "), call. = FALSE)
  if (nrow(ma) > 0 && (any(ma$role != "main") || dplyr::n_distinct(ma$model) != 1))
    stop("fig8_survey: ma must hold the chosen model only (filter role == 'main'), has models ", paste(unique(ma$model), collapse = ", "), call. = FALSE)
  one <- function(x, lev) x |> dplyr::filter(wave != "pooled") |>        # lev: F8_LEV name (MA1 / CF1 have their own `model` column)
    dplyr::transmute(model = lev, wave = as.character(wave), estimate, ci_low, ci_high)
  sv <- ae |> dplyr::filter(!grepl("trials", wave), wave != "pooled") |> dplyr::select(model, wave, estimate, ci_low, ci_high) |>
    dplyr::bind_rows(one(ma, "spatial-model counterfactual"), one(rf, "spatial random forest"), one(cf, "causal forest")) |>
    dplyr::mutate(series = factor(F8_LAB[match(model, F8_LEV)], F8_LAB), year = as.numeric(wave), source = "Surveys (IHS)") |>
    dplyr::select(source, series, year, estimate, ci_low, ci_high) |> dplyr::arrange(series, year)
  # every method of F8_LAB has exactly one estimate per survey wave (5 waves): the expected count follows F8_LAB, so a
  # missing method fails here (deferred finding T3-m1) instead of silently leaving Fig 8
  miss <- setdiff(F8_LAB, as.character(unique(sv$series)))
  if (length(miss) > 0) stop("fig8_survey: no estimates for ", paste(miss, collapse = ", "), call. = FALSE)
  stopifnot(!anyNA(sv$series), nrow(sv) == length(F8_LAB) * 5, all(table(sv$series) == 5), dplyr::n_distinct(sv$year) == 5)
  sv
}

# manuscript Fig 8: survey methods in colour; trials as horizontal reference lines (on-farm dotted, on-station dashed), each with its 95% CI
# band: on-farm darker grey, on-station lighter grey (final fix wave 2026-12-19: distinguishable where they overlap), both in the trial legend
# ref = rows setting, n, median, ci_low, ci_high (pooled over all trials with a zero-N control, bootstrap over trials)
# survey methods (owner 2026-12-20, back to the pre-revision display): a point and a 95% CI bar per method and wave, dodged inside each
# wave (position_dodge(width = 0.8) for the six methods since round 3 task 3, 0.7 before; discrete wave axis), filled symbol when the CI excludes 0 and open (white fill) when it includes 0;
# no ribbon, no line joining the waves. xlim is kept in the signature for callers but the wave axis is discrete.
fig8_main <- function(sv, ref, xlim = c(2009, 2025), tag = NULL) {
  ref <- ref |> dplyr::mutate(setting = factor(setting, c("on-farm", "on-station")),
                              lab = factor(sprintf("%s (n = %s)", ifelse(setting == "on-farm", "On-farm trials", "On-station trials"), format(n, big.mark = ",", trim = TRUE))))
  ref <- ref |> dplyr::arrange(setting); ref$lab <- factor(as.character(ref$lab), as.character(ref$lab))
  lt <- c(F8_LT, stats::setNames(c("13", "42")[seq_len(nrow(ref))], levels(ref$lab)))   # one linetype scale; its legend lists the trial lines only
  band <- stats::setNames(c("grey15", "grey85")[seq_len(nrow(ref))], levels(ref$lab))       # on-farm darker, on-station lighter
  leg <- "Trials (median, 95% CI)"   # same title and breaks for fill and linetype -> one merged legend
  sv <- sv |> dplyr::mutate(wave = factor(year, sort(unique(year))), series = droplevels(series),
                            ci = factor(ifelse(ci_low > 0 | ci_high < 0, "95% CI excludes 0", "95% CI includes 0"), c("95% CI excludes 0", "95% CI includes 0")))
  dg <- ggplot2::position_dodge(width = 0.8)
  ggplot2::ggplot(sv, ggplot2::aes(wave, estimate)) +
    ggplot2::geom_rect(data = ref, ggplot2::aes(xmin = -Inf, xmax = Inf, ymin = ci_low, ymax = ci_high, fill = lab), inherit.aes = FALSE, alpha = 0.3) +
    ggplot2::geom_hline(data = ref, ggplot2::aes(yintercept = median, linetype = lab), colour = NF$ink2, linewidth = 0.4) +
    ggplot2::scale_linetype_manual(values = lt, breaks = levels(ref$lab), name = leg, guide = ggplot2::guide_legend(order = 2, override.aes = list(colour = NF$ink2, linewidth = 0.4))) +
    ggplot2::geom_hline(yintercept = 0, colour = NF$ink2, linewidth = 0.25) +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = ci_low, ymax = ci_high, colour = series, group = series), width = 0, linewidth = 0.5, position = dg) +
    ggplot2::geom_point(ggplot2::aes(colour = series, group = series, shape = ci), fill = "white", size = 1.8, stroke = 0.6, position = dg) +
    ggplot2::scale_colour_manual(values = F8_COL[levels(sv$series)], name = "Farmers' fields (IHS)",
                                 guide = ggplot2::guide_legend(order = 1, override.aes = list(shape = 16, linetype = "blank"))) +
    # legend lists only the symbol kinds drawn (ggplot2 4 draws an unused level's key empty)
    ggplot2::scale_shape_manual(values = c(`95% CI excludes 0` = 16, `95% CI includes 0` = 21), drop = TRUE, name = NULL,
                                guide = ggplot2::guide_legend(order = 3, override.aes = list(colour = NF$ink2, fill = "white", size = 1.8, stroke = 0.6))) +
    ggplot2::scale_fill_manual(values = band, breaks = levels(ref$lab), name = leg, guide = ggplot2::guide_legend(order = 2)) +
    ggplot2::scale_x_discrete() +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(c(0.02, 0.05))) +
    ggplot2::labs(x = "Harvest year", y = expression("Agronomic efficiency of N (kg kg"^-1*")"), tag = tag) +
    theme_nf() + ggplot2::theme(legend.position = "right", legend.key.width = grid::unit(8, "mm"), legend.title = ggplot2::element_text(size = 6.5))
}

# Fig 8b (round 5, owner DH 2026-12-24): AE-N inside each class of farmer-rated soil quality and erosion, all waves pooled.
# x = RV20_ae_by_class table (03z): factor, class, method, ae, ci_low, ci_high
fig8_class <- function(x, tag = NULL) {
  FL <- c("farmer soil quality" = "Soil quality", "farmer-reported erosion" = "Erosion"); ML <- c("unadjusted regression" = F8_LAB[1], "entropy balancing" = F8_LAB[3])
  x <- x |> dplyr::filter(class != "all") |> dplyr::mutate(factor = factor(FL[factor], FL), series = factor(ML[method], ML), class = factor(class, c("good", "fair", "poor", "none/low", "moderate", "high")))
  stopifnot(!anyNA(x$factor), !anyNA(x$series), !anyNA(x$class), nrow(x) == 12)
  dg <- ggplot2::position_dodge(width = 0.5)
  ggplot2::ggplot(x, ggplot2::aes(class, ae, colour = series, group = series)) + ggplot2::geom_errorbar(ggplot2::aes(ymin = ci_low, ymax = ci_high), width = 0, linewidth = 0.5, position = dg) +
    ggplot2::geom_point(size = 1.8, position = dg) + ggplot2::facet_wrap(~factor, scales = "free_x") + ggplot2::scale_colour_manual(values = F8_COL[ML], guide = "none") +
    ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.06))) +
    ggplot2::labs(x = "Farmer's rating of the plot", y = expression("Agronomic efficiency of N (kg kg"^-1*")"), tag = tag) + theme_nf()
}

# personal report: every dated trial as a point, one linear trend per setting (bootstrap band), survey methods in blue (shape/line
# type only); four_panel = one panel per survey method (six since round 3 task 3; the argument and file names are kept) with the trial points and trends repeated in each. tp = R5_trial_ae_points,
# tg = R5_trial_ae_trend.
fig8_personal <- function(sv, tp, tg, ymin = -2, ymax = 80, trend = TRUE, four_panel = FALSE, xlim = c(1993, 2024)) {
  tl <- c("On-farm trials", "On-station trials")
  fx <- function(d) dplyr::mutate(d, series = factor(ifelse(setting == "on-farm", tl[1], tl[2]), tl))
  tp <- fx(tp); tg <- fx(tg)
  lev <- c(F8_LAB, tl)
  colv <- stats::setNames(c(rep(NF$ihs, length(F8_LAB)), NF$onfarm, NF$onstation), lev)
  ltv <- stats::setNames(c(unname(F8_LT), "solid", "solid"), lev)
  shv <- stats::setNames(c(unname(F8_SH), 16, 16), lev)
  sv <- sv |> dplyr::mutate(series = factor(as.character(series), lev))
  rep_ <- function(d) d
  if (four_panel) {
    sv <- dplyr::bind_rows(lapply(seq_along(F8_LAB), function(i) sv |> dplyr::filter(series == F8_LAB[i]) |> dplyr::mutate(panel = paste0(letters[i], "  ", F8_LAB[i])))) |>
      dplyr::mutate(panel = factor(panel, unique(panel)))
    rep_ <- function(d) dplyr::bind_rows(lapply(levels(sv$panel), function(pn) dplyr::mutate(d, panel = factor(pn, levels(sv$panel)))))
  }
  g <- ggplot2::ggplot(sv, ggplot2::aes(year, estimate)) +
    ggplot2::geom_hline(yintercept = 0, colour = NF$ink2, linewidth = 0.25) +
    ggplot2::geom_point(data = rep_(tp), ggplot2::aes(x = harvest_year, y = ae, colour = series), shape = 16, size = 0.8, alpha = 0.5, show.legend = FALSE)
  if (trend) g <- g +
    ggplot2::geom_ribbon(data = rep_(tg), ggplot2::aes(x = year, y = fit, ymin = lo, ymax = hi, fill = series, group = series), alpha = 0.12, colour = NA) +
    ggplot2::geom_line(data = rep_(tg), ggplot2::aes(x = year, y = fit, colour = series, linetype = series), linewidth = 0.5)
  g <- g +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = ci_low, ymax = ci_high, fill = series, group = series), alpha = 0.12, colour = NA) +
    ggplot2::geom_line(ggplot2::aes(colour = series, linetype = series), linewidth = 0.5) +
    ggplot2::geom_point(ggplot2::aes(colour = series, shape = series), size = 1.4) +
    ggplot2::scale_colour_manual(values = colv, breaks = lev, limits = lev, name = NULL,
                                 guide = ggplot2::guide_legend(nrow = if (four_panel) 2 else NULL, byrow = TRUE,
                                                               override.aes = list(shape = c(unname(F8_SH), NA, NA), linetype = unname(ltv), linewidth = 0.5, alpha = 1))) +
    ggplot2::scale_fill_manual(values = colv, guide = "none") + ggplot2::scale_linetype_manual(values = ltv, guide = "none") + ggplot2::scale_shape_manual(values = shv, guide = "none") +
    ggplot2::scale_x_continuous(limits = xlim, breaks = seq(1995, 2024, 5), expand = ggplot2::expansion(c(0.01, 0.02))) +
    ggplot2::scale_y_continuous(breaks = seq(0, ymax, 20), expand = ggplot2::expansion(c(0, 0.02))) +
    ggplot2::coord_cartesian(ylim = c(ymin, ymax)) +
    ggplot2::labs(x = "Harvest year", y = expression("Agronomic efficiency of N (kg kg"^-1*")")) +
    theme_nf() + ggplot2::theme(legend.key.width = grid::unit(8, "mm"), legend.position = if (four_panel) "bottom" else "right",
                                strip.text = ggplot2::element_text(face = "bold", size = 7, hjust = 0), panel.spacing = grid::unit(4, "mm"))
  if (four_panel) g <- g + ggplot2::facet_wrap(~panel, nrow = 2)
  g
}

# personal report (round 2 task 5): spatial random-forest AE-N per wave on both scales, the main (kg/ha forest) and the check
# (log-yield forest, smearing back-transform); points + 95% bootstrap CI bars dodged per wave, filled when the CI excludes 0.
# rf = RF1_rf_ae table (03p), all rows (both scales, waves and pooled).
fig8_rf_scales <- function(rf) {
  lab <- c(level = "Yield (kg/ha) forest", log = "Log-yield forest, back-transformed")
  d <- rf |> dplyr::mutate(wave = factor(wave, c(sort(setdiff(unique(wave), "pooled")), "pooled")),
                           what = factor(paste0(lab[scale], ifelse(role == "main", " (main)", " (check)")),
                                         paste0(lab[c(rf$scale[rf$role == "main"][1], rf$scale[rf$role == "check"][1])], c(" (main)", " (check)"))),
                           ci = factor(ifelse(ci_low > 0 | ci_high < 0, "95% CI excludes 0", "95% CI includes 0"), c("95% CI excludes 0", "95% CI includes 0")))
  stopifnot(!anyNA(d$what), !anyNA(d$wave))
  dg <- ggplot2::position_dodge(width = 0.5)
  ggplot2::ggplot(d, ggplot2::aes(wave, estimate, colour = what, group = what)) +
    ggplot2::geom_hline(yintercept = 0, colour = NF$ink2, linewidth = 0.25) +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = ci_low, ymax = ci_high), width = 0, linewidth = 0.5, position = dg) +
    ggplot2::geom_point(ggplot2::aes(shape = ci), fill = "white", size = 1.8, stroke = 0.6, position = dg) +
    ggplot2::scale_colour_manual(values = stats::setNames(c(F8_COL[["Spatial random forest"]], NF$ink2), levels(d$what)), name = NULL,
                                 guide = ggplot2::guide_legend(order = 1, override.aes = list(shape = 16))) +
    ggplot2::scale_shape_manual(values = c(`95% CI excludes 0` = 16, `95% CI includes 0` = 21), drop = TRUE, name = NULL,
                                guide = ggplot2::guide_legend(order = 2, override.aes = list(colour = NF$ink2))) +
    ggplot2::labs(x = "Harvest year", y = expression("Agronomic efficiency of N (kg kg"^-1*")")) +
    theme_nf() + ggplot2::theme(legend.position = "bottom")
}
# ---- personal report, round 2 task 7 (decisions R6, R8): Fig 5 with a plot term, Fig 2 and Fig 4a beside a variant ------------
# Fig. 5 colours (04_figures.R blue ramp), plus the plot level between residual and household
VD_LEV <- c("Residual", "Plot", "Household", "Enumeration area", "District", "Wave")
VD_COL <- stats::setNames(c("#0e3d7e", "#1757ac", "#2370cd", "#6aabf1", "#9dc8f7", "#cce3fd"), VD_LEV)
# Fig. 5 for the IHPS panel without and with a plot random intercept (03i, RV13_panel_plot_variance.csv): one bar per model
fig5_plot_term <- function(rv13) {
  mod_lab <- c("Fig 5 levels" = "Fig. 5 levels", "Fig 5 levels + plot" = "+ plot",
               "Fig 5 levels + plot (RV9 key, check)" = "+ plot, simple key (check)")
  d <- rv13 |> dplyr::mutate(model = factor(mod_lab[model], rev(mod_lab)), level = factor(level, VD_LEV))
  if (anyNA(d$model) || anyNA(d$level)) stop("fig5_plot_term: unknown model or level in RV13", call. = FALSE)
  ggplot2::ggplot(d, ggplot2::aes(share_pct, model, fill = level)) +
    ggplot2::geom_col(width = 0.6, colour = "white", linewidth = 0.4) +
    ggplot2::geom_text(ggplot2::aes(label = ifelse(share_pct >= 3, sprintf("%.0f%%", share_pct), ""), colour = as.integer(level) <= 3,
                                    group = level),   # group = level: labels stack in the same order as the bars
                       position = ggplot2::position_stack(vjust = 0.5), size = 2, family = NF$fam, show.legend = FALSE) +
    ggplot2::scale_colour_manual(values = c(`TRUE` = "white", `FALSE` = NF$ink), guide = "none") +
    ggplot2::scale_fill_manual(values = VD_COL, name = "Level", drop = TRUE) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(c(0, 0.01)), labels = function(x) paste0(x, "%")) +
    ggplot2::labs(x = "Share of the variance of log PFP-N, IHPS panel", y = NULL) +
    theme_nf() + ggplot2::theme(legend.position = "bottom", panel.grid.major.y = ggplot2::element_blank())
}

# Inputs of a main-vs-variant figure: for each file, its path in the main and in the variant folder and whether it is there.
# A variant file that is missing is NEVER replaced by the main one (that would show the main results twice).
compare_inputs <- function(files, main_dir, variant_dir) {
  stopifnot(length(files) > 0, length(main_dir) == 1, length(variant_dir) == 1, main_dir != variant_dir)
  data.frame(file = files, main = file.path(main_dir, files), variant = file.path(variant_dir, files),
             main_ok = file.exists(file.path(main_dir, files)), variant_ok = file.exists(file.path(variant_dir, files)),
             stringsAsFactors = FALSE)
}

FIG2_VARS <- c(N_rate = "N rate (kg N ha⁻¹)", yield = "Maize yield (kg ha⁻¹)", pfp = "PFP-N (kg kg⁻¹)")
FIG2_PAL <- list(N_rate = c("#f7fbff", "#c6dbef", "#6baed6", "#2171b5", "#08306b"),     # as 04d (Fig. 2)
                 yield  = c("#f7fcf5", "#c7e9c0", "#74c476", "#238b45", "#00441b"),
                 pfp    = c("#fff5eb", "#fdd0a2", "#fd8d3c", "#d94801", "#7f2704"))
theme_map_nf <- function() {
  ggplot2::theme_void(base_size = 7, base_family = NF$fam) +
    ggplot2::theme(text = ggplot2::element_text(colour = NF$ink),
                   strip.text = ggplot2::element_text(face = "bold", size = 6.5, margin = ggplot2::margin(1, 1, 1, 1)),
                   legend.position = "bottom", legend.title = ggplot2::element_text(size = 6.5, hjust = 0.5),
                   legend.text = ggplot2::element_text(size = 6), legend.key.width = grid::unit(6, "mm"),
                   legend.key.height = grid::unit(2, "mm"), plot.tag = ggplot2::element_text(face = "bold", size = 8))
}
# Note drawn in a panel whose version has no data (missing variant outputs): never left looking like a real empty map
missing_note <- function(missing, versions, row_var, row_val, bb) {
  if (length(missing) == 0) return(NULL)
  d <- data.frame(version = factor(missing, versions), x = mean(bb[c("xmin", "xmax")]), y = mean(bb[c("ymin", "ymax")]),
                  label = "NOT RUN\n(variant outputs\nmissing)")
  d[[row_var]] <- row_val
  ggplot2::geom_text(data = d, ggplot2::aes(x, y, label = label), size = 1.8, family = NF$fam, colour = "#b2182b", fontface = "bold",
                     lineheight = 0.9, inherit.aes = FALSE)
}
# Fig. 2 beside a variant: for each variable (N rate, yield, PFP-N) two map columns (versions), rows = survey rounds.
# surf = var, wave, x, y, value, version (the surfaces of 04d, Fig2_descriptive_maps_<var>.tif); versions = column labels,
# the first = main: it sets each variable's colour limits (2-98% of its values, as Fig. 2), so both columns share one scale.
fig2_compare <- function(surf, adm1, versions, missing = character(0)) {
  stopifnot(all(c("var", "wave", "x", "y", "value", "version") %in% names(surf)), all(surf$version %in% versions),
            all(missing %in% versions), !versions[1] %in% missing, all(names(FIG2_VARS) %in% surf$var))
  bb <- sf::st_bbox(adm1); waves <- sort(unique(surf$wave))
  sb_lat <- bb[["ymin"]] + 0.35; sb_lon <- bb[["xmin"]] + 0.1; km100 <- 100 / (111 * cos(sb_lat * pi / 180))
  cols <- lapply(seq_along(FIG2_VARS), function(i) {
    v <- names(FIG2_VARS)[i]
    s <- surf[surf$var == v, ]; s$version <- factor(s$version, versions); s$wave_f <- factor(s$wave, waves)
    lim <- stats::quantile(s$value[s$version == versions[1]], c(.02, .98))
    brk <- pretty(lim, n = 3); brk <- brk[brk >= lim[1] & brk <= lim[2]]
    g <- ggplot2::ggplot() +
      ggplot2::geom_raster(data = s, ggplot2::aes(x, y, fill = value)) +
      ggplot2::geom_sf(data = adm1, fill = NA, colour = NF$ink2, linewidth = 0.12) +
      missing_note(missing, versions, "wave_f", factor(waves[1], waves), bb) +
      ggplot2::facet_grid(wave_f ~ version, drop = FALSE, switch = "y") +
      ggplot2::scale_fill_gradientn(colours = FIG2_PAL[[v]], limits = lim, oob = scales::squish, name = FIG2_VARS[[v]], breaks = brk,
                                    labels = scales::label_comma(), guide = ggplot2::guide_colourbar(title.position = "top")) +
      ggplot2::coord_sf(xlim = c(bb[["xmin"]], bb[["xmax"]]), ylim = c(bb[["ymin"]], bb[["ymax"]]), expand = FALSE) +
      theme_map_nf() +
      ggplot2::theme(strip.text.y.left = if (i == 1) ggplot2::element_text(face = "bold", size = 7, angle = 0) else ggplot2::element_blank(),
                     panel.spacing.x = grid::unit(0.5, "mm"))
    if (i == 1) {   # scale bar (100 km) once, in the empty south-west corner of the last main N-rate panel
      at <- data.frame(version = factor(versions[1], versions), wave_f = factor(max(waves), waves))
      g <- g + ggplot2::geom_segment(data = at, ggplot2::aes(x = sb_lon, xend = sb_lon + km100, y = sb_lat, yend = sb_lat),
                                     linewidth = 0.5, colour = NF$ink, inherit.aes = FALSE) +
        ggplot2::geom_text(data = at, ggplot2::aes(x = sb_lon + km100 / 2, y = sb_lat + 0.3, label = "100 km"),
                           size = 1.7, family = NF$fam, colour = NF$ink, inherit.aes = FALSE)
    }
    g
  })
  patchwork::wrap_plots(cols, nrow = 1)
}
# Fig. 4a beside a variant: local trend of PFP-N (% per year), one map per version. svc = the rows of
# Fig4a_local_trend_masked.csv (04b: lon, lat, pct_year, class) with a version column. Colour limits from the first
# version (main), as in Fig. 4a (+/- the larger of |2%| and |98%| quantiles); dots = cells whose 95% interval excludes 0,
# every second cell in each direction (as 04b).
fig4a_compare <- function(svc, adm1, versions, missing = character(0)) {
  stopifnot(all(c("lon", "lat", "pct_year", "class", "version") %in% names(svc)), all(svc$version %in% versions),
            all(missing %in% versions), !versions[1] %in% missing)
  svc$version <- factor(svc$version, versions)
  lim <- max(abs(stats::quantile(svc$pct_year[svc$version == versions[1]], c(.02, .98))))
  dots <- svc |> dplyr::mutate(ix = round((lon - min(lon)) / 0.05), iy = round((lat - min(lat)) / 0.05), .by = version) |>
    dplyr::filter(class != "interval includes zero", ix %% 2 == 0, iy %% 2 == 0) |> dplyr::mutate(key = "95% interval excludes 0")
  bb <- sf::st_bbox(adm1)
  ggplot2::ggplot() +
    ggplot2::geom_raster(data = svc, ggplot2::aes(lon, lat, fill = pct_year)) +
    ggplot2::geom_sf(data = adm1, fill = NA, colour = NF$ink2, linewidth = 0.15) +
    ggplot2::geom_point(data = dots, ggplot2::aes(lon, lat, shape = key), size = 0.12, colour = NF$ink) +
    missing_note(missing, versions, "version", factor(missing, versions), bb) +
    ggplot2::facet_wrap(~version, nrow = 1, drop = FALSE) +
    ggplot2::scale_shape_manual(values = c(`95% interval excludes 0` = 16), name = NULL,
                                guide = ggplot2::guide_legend(override.aes = list(size = 0.8), order = 2)) +
    ggplot2::scale_fill_gradient2(low = "#b2182b", mid = "#f2f2f2", high = "#2166ac", midpoint = 0, limits = c(-lim, lim),
                                  oob = scales::squish, name = "Local trend\nof PFP-N\n(% per year)", guide = ggplot2::guide_colourbar(order = 1)) +
    ggplot2::scale_x_continuous(breaks = c(33, 34, 35, 36)) +
    ggplot2::coord_sf(xlim = c(bb[["xmin"]], bb[["xmax"]]), ylim = c(bb[["ymin"]], bb[["ymax"]]), expand = FALSE) +
    ggplot2::labs(x = NULL, y = NULL) +
    theme_nf() + ggplot2::theme(axis.line = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_blank(),
                                strip.text = ggplot2::element_text(face = "bold", size = 7), legend.position = "right")
}
# ------------------------------- END OF SCRIPT --------------------------------
