# ==============================================================================
# 04v_fig1_zeroN.R - Fig. 1 (map and source comparison) with the plots that got 0 N added
#                    (owner 2026-12-23; talk slide 5 and personal report)
# ------------------------------------------------------------------------------
# What it does
#   a  map of the sources, as in Fig. 1a (fig_map(), pooled crop cuts).
#   b  as Fig. 1b: median and 95% CI of N rate, yield and PFP-N of each source (filled) and of the IHS plots within 20 km of its
#      sites (open). Circles = plots with N (10-300 kg N/ha, 03m). New: downward triangles = plots with 0 N (03w, rows "all 0 N"), drawn
#      above the circles in the yield panel only, because N rate is 0 and PFP-N (yield / N) does not exist without N.
#   The published Fig. 1 (04_figures.R) is not changed.
# Reads   tables/F1b_dumbbells.csv (03m), tables/RV17_zeroN_by_source.csv (03w), figures/Fig1a_map_layers.gpkg (03m); params/config.yml
# Writes  figures/report/Fig1_data_map_zeroN.{png,pdf,csv} (a and b), Fig1b_zeroN.{png,pdf,csv} (b alone, with its legend)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04v_fig1_zeroN.R")   (about 30 seconds; after 03m and 03w)
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here", "ggplot2", "ggtext", "patchwork", "sf", "scales", "ragg", "viridisLite"))
#         base packages: grDevices, grid, stats. Font Arial
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "tibble", "yaml", "here", "ggplot2", "ggtext", "patchwork", "sf", "scales", "ragg", "viridisLite")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg(); p <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # fig_map(), theme_nf(), save_fig_nf(), F1B_SRC_MAIN, NEAR, NF
out <- p(cfg$paths$figures, "report")

# ---- 1. data: plots with N (03m) and with 0 N (03w) -------------------------------------------------------------------------
keep <- c("source", "variable", "source_plots", "source_median", "source_low", "source_high", "ihs_near_plots", "ihs_near_median", "ihs_near_low", "ihs_near_high")
withN <- readr::read_csv(p(cfg$paths$tables, "F1b_dumbbells.csv"), show_col_types = FALSE) |> dplyr::filter(source %in% F1B_SRC_MAIN) |> dplyr::select(dplyr::all_of(keep))
zero  <- readr::read_csv(p(cfg$paths$tables, "RV17_zeroN_by_source.csv"), show_col_types = FALSE) |>
  dplyr::filter(source %in% F1B_SRC_MAIN, subset == "all 0 N") |> dplyr::select(dplyr::all_of(keep))
stopifnot(nrow(withN) == 3 * length(F1B_SRC_MAIN), nrow(zero) == length(F1B_SRC_MAIN), all(zero$variable == "yield"))
LV <- c("With N", "0 N")
f <- dplyr::bind_rows(dplyr::mutate(withN, plots = LV[1]), dplyr::mutate(zero, plots = LV[2]))

# ---- 2. panel b ------------------------------------------------------------------------------------------------------------------
vl <- c(N_rate = "N rate (kg N ha\u207b\u00b9)", yield = "Maize yield (kg ha\u207b\u00b9)", pfp = "PFP-N (kg kg\u207b\u00b9)")
TY <- c("Source", NEAR)
KEY <- paste0(rep(rev(LV), each = 2), ", ", c("source", NEAR))          # legend, same order as the four lines of a row: 0 N (source, IHS), with N (source, IHS)
dd <- dplyr::bind_rows(
  f |> dplyr::transmute(source, variable, plots, type = TY[1], m = source_median, lo = source_low, hi = source_high),
  f |> dplyr::transmute(source, variable, plots, type = TY[2], m = ihs_near_median, lo = ihs_near_low, hi = ihs_near_high)) |>
  dplyr::mutate(y = c(`0 N Source` = 1.42, `0 N IHS` = 1.20, `With N Source` = 0.86, `With N IHS` = 0.64)[paste(plots, ifelse(type == TY[1], "Source", "IHS"))],
                fill = ifelse(type == TY[1], F1B_COL[source], "white"), source = factor(source, F1B_SRC_MAIN), variable = factor(variable, names(vl), vl),
                key = factor(paste0(plots, ", ", ifelse(type == TY[1], "source", NEAR)), KEY))
num <- function(x) format(x, big.mark = ",", trim = TRUE)
n_of <- function(tb, s) { r <- tb[match(s, tb$source), ]; paste0("*n* = ", num(r$source_plots), "<br>(IHS *n* = ", num(r$ihs_near_plots), ")") }
rows <- stats::setNames(paste0(c("Crop-cut surveys<br>2022/23 and 2023/24", "On-farm trials", "On-station trials"),
                               "<br>0 N: ", n_of(zero, F1B_SRC_MAIN), "<br>With N: ", n_of(withN[withN$variable == "yield", ], F1B_SRC_MAIN)), F1B_SRC_MAIN)
gb <- ggplot2::ggplot(dd) +
  ggplot2::geom_linerange(ggplot2::aes(xmin = lo, xmax = hi, y = y, colour = source), linewidth = 0.4) +
  ggplot2::geom_point(ggplot2::aes(m, y, colour = source, shape = key, fill = fill, size = plots), stroke = 0.6) +
  ggplot2::facet_grid(source ~ variable, scales = "free", switch = "y", labeller = ggplot2::labeller(source = rows)) +
  ggplot2::scale_colour_manual(values = F1B_COL, guide = "none") + ggplot2::scale_fill_identity() +
  ggplot2::scale_size_manual(values = stats::setNames(c(1.8, 1.4), LV), guide = "none") +
  ggplot2::scale_shape_manual(values = stats::setNames(c(25, 25, 21, 21), KEY), name = "Median and 95% CI",
                              guide = ggplot2::guide_legend(order = 4, override.aes = list(fill = c("grey35", "white", "grey35", "white"), colour = "grey35", size = c(1.4, 1.4, 1.8, 1.8)))) +
  ggplot2::scale_y_continuous(limits = c(0.4, 1.65), expand = ggplot2::expansion(0)) +
  ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0.1, 0.1)), breaks = scales::breaks_pretty(3), labels = scales::label_comma()) +
  ggplot2::labs(x = NULL, y = NULL) + theme_nf() +
  ggplot2::theme(axis.text.y = ggplot2::element_blank(), axis.ticks.y = ggplot2::element_blank(), axis.line.y = ggplot2::element_blank(), strip.placement = "outside",
                 strip.text.y.left = ggtext::element_markdown(angle = 0, hjust = 1, size = 6.2), strip.text.x = ggplot2::element_text(size = 6.5),
                 panel.grid.major.y = ggplot2::element_blank(), panel.grid.major.x = ggplot2::element_line(colour = NF$grid, linewidth = 0.25), panel.spacing = grid::unit(2.5, "mm"))

# ---- 3. b alone, then a and b --------------------------------------------------------------------------------------------------------
save_fig_nf(gb + ggplot2::theme(legend.position = "bottom") + ggplot2::guides(shape = ggplot2::guide_legend(nrow = 2, override.aes = list(fill = c("grey35", "white", "grey35", "white"), colour = "grey35", size = c(1.4, 1.4, 1.8, 1.8)))), "Fig1b_zeroN", out, w_mm = 125, h_mm = 95, data = f)
gp <- p(cfg$paths$figures, "Fig1a_map_layers.gpkg"); ly <- c("sites", "ihs_hex", "ihs_2024_districts", "regions")
lay <- stats::setNames(lapply(ly, function(l) sf::st_read(gp, layer = l, quiet = TRUE)), ly)
ga <- fig_map(lay, tag = "a", hex_km = cfg$fig1_hex_km, hex_min = cfg$fig1_hex_min_eas, detail = FALSE)
g <- patchwork::wrap_plots(A = ga, B = gb + ggplot2::labs(tag = "b"), C = patchwork::guide_area(), design = "AB\nAC", widths = c(0.38, 0.62), heights = c(0.66, 0.34), guides = "collect") &
  ggplot2::theme(legend.position = "right", legend.box = "horizontal", legend.box.just = "top", legend.spacing.x = grid::unit(2, "mm"), legend.justification = c(0, 1))
save_fig_nf(g, "Fig1_data_map_zeroN", out, w_mm = 183, h_mm = 165, data = f)
# ------------------------------- END OF SCRIPT --------------------------------
