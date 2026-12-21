# ==============================================================================
# 04k_figures_curves_by_wave.R - personal-report figures of the yield response to N per survey wave, Malawi and each
#                                region (NF round 4 task 3; owner R4-3, R4-12, 2026-12-21)
# ------------------------------------------------------------------------------
# What it does
#   Draws the tables of 03s (RC7) as two figures, panels = survey wave (rows) x area (columns: Malawi, North, Central,
#   South); x = N rate (0 to the upper end of filters: n_window_kg_ha, 300 kg N/ha), y = predicted maize yield (kg/ha),
#   mean over the plots of the wave and area with every plot set to that N (partial dependence):
#     RC7_curves_by_wave_main    the main counterfactual model (03f pick, M6 geo-additive model) with its 95% band from
#                                parameter draws (grey ribbon);
#     RC7_curves_by_wave_models  every model M1-M6 as one line each (colour = model, legend), the M6 band underneath.
#   In both, the part below the lower end of the N window (10 kg N/ha), where the models fitted on fertilised plots only
#   extrapolate, is dashed (legend "Extrapolated") on a light grey strip; the random forest M5 (benchmark) is flat there
#   by construction.
#   A rug on the x axis shows the fertilised plots of the fit sample (one tick per plot at its 5 kg N/ha bin), so sparse
#   parts of the 0-300 range stay visible.
# Reads   <tables>/RC7_curves_by_wave.csv, RC7b_curves_by_wave_rug.csv (03s); config filters:, response:
# Writes  <figures>/report/RC7_curves_by_wave_main.{png,pdf,csv}, RC7_curves_by_wave_models.{png,pdf,csv},
#         RC7_curves_by_wave_rug.csv (the data behind the figures, next to them)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04k_figures_curves_by_wave.R")      (seconds; after 03s)
#         or Sys.setenv(PFPN_ONLY = "04k"); source("pfpn_manuscript/scripts/run_all.R")
# Needs   install.packages(c("dplyr", "readr", "tidyr", "ggplot2", "ragg", "here", "yaml", "tibble", "scales", "patchwork", "sf", "viridisLite"))
#         (the last three for lib_fig_nf.R, which this script sources)
#         base packages: grDevices, grid, stats, utils; font Arial
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "tidyr", "ggplot2", "ragg", "here", "yaml", "tibble", "scales", "patchwork", "sf", "viridisLite")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_fig_nf.R"))      # theme_nf(), save_fig_nf(), NF colours; sources lib_nf_revision.R
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
tb  <- function(f) { fp <- p(cfg$paths$tables, f); if (!file.exists(fp)) stop("table missing: ", fp, " (run 03s)", call. = FALSE); readr::read_csv(fp, show_col_types = FALSE) }
out_dir <- p(cfg$paths$figures, "report")
nwin <- as.numeric(unlist(cfg$filters$n_window_kg_ha))
grid <- n_grid_seq(cfg)
AREAS <- c("Malawi", "North", "Central", "South")

rc7 <- tb("RC7_curves_by_wave.csv")
rug <- tb("RC7b_curves_by_wave_rug.csv")
if (max(rc7$N) != max(grid) || min(rc7$N) != min(grid)) stop("RC7 does not run over the N grid of the config (", min(grid), "-", max(grid), "): rerun 03s", call. = FALSE)
main_id <- unique(rc7$model[rc7$role == "main"])
if (length(main_id) != 1) stop("RC7: expected one main model, found ", paste(main_id, collapse = ", "), call. = FALSE)
if (anyNA(rc7$low[rc7$model == main_id])) stop("RC7: the main model ", main_id, " has no band (03s draws)", call. = FALSE)

# legend labels: short, with the role where it is not a candidate (M1 baseline, M5 benchmark) or the main pick
ROLE_TXT <- c(main = " (main)", baseline = " (baseline)", benchmark = " (benchmark)", sensitivity = "")
SHORT <- c(M1 = "M1 linear model", M2 = "M2 spatial field", M3 = "M3 spatial field + varying N slope",
           M4 = "M4 as M3, EA locations", M5 = "M5 random forest", M6 = "M6 geo-additive model")
mods <- intersect(names(SHORT), unique(rc7$model))
lab_of <- stats::setNames(paste0(SHORT[mods], ROLE_TXT[vapply(mods, function(m) unique(rc7$role[rc7$model == m]), "")]), mods)
# model colours: none of the four source colours of the paper (IHS blue, crop-cut orange, on-farm green, on-station yellow);
# the main model in ink (black); the baseline M1 in muted red, not grey, so it stands apart from the grey M6 band
MOD_COL <- c(M1 = "#d6604d", M2 = "#56b4e9", M3 = "#1b7837", M4 = "#762a83", M5 = "#a6611a", M6 = NF$ink)[mods]
names(MOD_COL) <- lab_of[mods]
RANGE_LAB <- c(paste0("Fitted range (", nwin[1], "\u2013", nwin[2], " kg N ha\u207b\u00b9)"), paste0("Extrapolated (< ", nwin[1], " kg N ha\u207b\u00b9)"))

# each curve split at the lower end of the window: the extrapolated part (N <= lower end) dashed, the fitted part solid;
# the point at the lower end is in both so the two parts join
split_range <- function(x) dplyr::bind_rows(
  x |> dplyr::filter(N <= nwin[1]) |> dplyr::mutate(range = RANGE_LAB[2]),
  x |> dplyr::filter(N >= nwin[1]) |> dplyr::mutate(range = RANGE_LAB[1])) |>
  dplyr::mutate(range = factor(range, RANGE_LAB))
prep <- function(x) dplyr::mutate(x, area = factor(area, AREAS), wave_f = factor(wave), model_f = factor(lab_of[model], lab_of[mods]))
cu <- prep(rc7)
stopifnot(!anyNA(cu$area), !anyNA(cu$model_f))
ru <- rug |> tidyr::uncount(plots) |> dplyr::mutate(N = N_bin_start + bin_width / 2, area = factor(area, AREAS), wave_f = factor(wave))
stopifnot(!anyNA(ru$area))
readr::write_csv(rug, file.path(out_dir, "RC7_curves_by_wave_rug.csv"))

base_plot <- function(dat_lines, band) {
  ggplot2::ggplot() +
    # light strip over the extrapolated range (below the lower end of the N window), so the short dashed part is seen
    ggplot2::annotate("rect", xmin = -Inf, xmax = nwin[1], ymin = -Inf, ymax = Inf, fill = "#ececec", colour = NA) +
    ggplot2::geom_ribbon(data = band, ggplot2::aes(N, ymin = low, ymax = high), fill = "#bdbdbd", alpha = 0.55, colour = NA) +
    ggplot2::geom_rug(data = ru, ggplot2::aes(x = N), sides = "b", alpha = 0.35, length = grid::unit(1.2, "mm"), colour = NF$ink, linewidth = 0.12) +
    ggplot2::facet_grid(wave_f ~ area) +
    ggplot2::scale_linetype_manual(values = stats::setNames(c("solid", "22"), RANGE_LAB), name = NULL, drop = FALSE) +
    ggplot2::scale_x_continuous(breaks = seq(0, max(grid), 100), expand = ggplot2::expansion(c(0, 0.03))) +
    ggplot2::scale_y_continuous(labels = scales::label_comma(), expand = ggplot2::expansion(c(0.02, 0.05))) +
    ggplot2::labs(x = "N rate (kg N ha\u207b\u00b9)", y = "Predicted maize yield (kg ha\u207b\u00b9)") +
    theme_nf() + ggplot2::theme(legend.position = "bottom", legend.box = "vertical", panel.spacing.x = grid::unit(3, "mm"),
                                panel.spacing.y = grid::unit(2.5, "mm"), strip.text = ggplot2::element_text(face = "bold", size = 7))
}
band <- cu |> dplyr::filter(model == main_id)

# ---- main model with its band ------------------------------------------------------------------------------------------
lm_ <- split_range(band)
g1 <- base_plot(lm_, band) +
  ggplot2::geom_line(data = lm_, ggplot2::aes(N, mean, linetype = range, group = interaction(wave_f, area, range)), colour = NF$ink, linewidth = 0.5) +
  ggplot2::guides(linetype = ggplot2::guide_legend(override.aes = list(colour = NF$ink, linewidth = 0.5), keywidth = grid::unit(9, "mm")))
save_fig_nf(g1, "RC7_curves_by_wave_main", out_dir, w_mm = 183, h_mm = 200,
            data = rc7 |> dplyr::filter(model == main_id))

# ---- every model, M6 band underneath -------------------------------------------------------------------------------------
la <- split_range(cu)
g2 <- base_plot(la, band) +
  ggplot2::geom_line(data = la, ggplot2::aes(N, mean, colour = model_f, linetype = range, group = interaction(model_f, wave_f, area, range)),
                     linewidth = 0.4) +
  ggplot2::scale_colour_manual(values = MOD_COL, name = NULL) +
  ggplot2::guides(colour = ggplot2::guide_legend(order = 1, nrow = 2, override.aes = list(linewidth = 0.8)),
                  linetype = ggplot2::guide_legend(order = 2, override.aes = list(colour = NF$ink, linewidth = 0.5), keywidth = grid::unit(9, "mm")))
save_fig_nf(g2, "RC7_curves_by_wave_models", out_dir, w_mm = 183, h_mm = 210, data = rc7)
message("04k: written ", file.path(out_dir, "RC7_curves_by_wave_main"), " and RC7_curves_by_wave_models (.png, .pdf, .csv)")

# ------------------------------- END OF SCRIPT --------------------------------
