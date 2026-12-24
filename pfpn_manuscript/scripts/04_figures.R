# ==============================================================================
# 04_figures.R - the six main figures of the PFP-N manuscripts (PNG + PDF)
# ------------------------------------------------------------------------------
# What it does (one file per figure, 183 mm wide = Nature double column, 7 pt)
#   Fig 1  Where the data come from (NF revision 2026-12-19). (a) map: IHS EAs as hexagon (cfg fig1_hex_km, 20 km)
#          counts, 2024 district locations (open circles), EiA / on-farm / on-station sites
#          (shape = source, colour = harvest year), region borders, scale bar with breaks at
#          0, 20, 50, 100 km in the emptiest corner; (b) dumbbells of N rate, yield and PFP-N:
#          each source against IHS within 20 km, the two rows dodged vertically so their 95% CIs do not
#          overlap; panel a's legends left in the guide area, panel b's legend after a gap (owner 2026-12-20).
#          Layers: figures/Fig1a_map_layers.gpkg (03m).
#   Fig 3  N rate, yield, PFP-N (rows) x Malawi, North, Central, South (columns) against harvest
#          year, all sources (F3_by_year.csv from 03m), every series (trials included) as points with
#          95% CI bars, no ribbons or lines (owner 2026-12-20). The earlier Fig 3 (PFP-N by wave with
#          trend text) is kept as supplement/Fig3_pfpn_by_wave_trend_lines.
#   Fig 2  No robust decline. PFP-N by survey wave (geometric mean, 95% CI),
#          Malawi and its three regions; cross-sections (blue) and IHPS panel
#          (orange, Malawi only); dashed line = fitted log-linear trend with 95%
#          band; text = % change per year. Solid symbol: wave differs from 2010
#          (95% CI of the difference excludes 0); open: it does not.
#   Fig 5  Where the variation is. Share of the variance of log PFP-N at each
#          level (plot, household, EA, district, wave), three samples.
#   Fig 6  The verdict depends on data choices. (a) Trend in PFP-N (% per year,
#          95% CI) along the cumulative robustness ladder L1-L5 and the
#          sensitivity rungs S1-S7; solid = CI excludes 0. (b) Trend against the
#          shelling ratio used for unshelled maize (full rebuild per ratio),
#          cross-sections and panel; solid vertical line = ratio used (config);
#          dotted = ratio implied by the survey itself (no shaded range since 2026-12-20).
#   Fig 7  Mixing sources. (a) The published Malawi series redrawn from Burke et
#          al. 2022 (STOTEN, Fig. 2 points; vertical bars = ranges reported)
#          with the IHS wave means of this study; (b) PFP-N against N rate:
#          national surveys and crop cuts as lines with interquartile bands
#          (plots within +/-15% of each rate), points at the rates tested in
#          trials, trials as points with interquartile bars (linear N axis); bands alpha 0.06;
#          the three "IHS within 20 km" lines dashed "22" (crop cuts), "13" (on-farm), "42" (on-station).
#   Fig 8  Agronomic efficiency of N (AE, extra kg grain per kg N) in farmers' fields by wave,
#          one colour per survey method (six since round 3 task 3: regression, PSM, entropy balancing, spatial-model counterfactual, spatial random forest, causal forest), points + 95% CI bars dodged inside each wave (solid = CI
#          excludes 0, open = includes 0; no line joining waves), with the trial values as reference
#          lines: on-farm trials dotted, on-station trials dashed, each the median with its 95% CI
#          band. The points + trend version (trial points by year) is in 04j (personal report).
# Reads   pfpn_manuscript/params/config.yml, params/stoten2022_points.csv, scripts/lib_fig_nf.R
#         tables F1b_dumbbells, F3_by_year, F7b_curves and figures/Fig1a_map_layers.gpkg (03m)
#         pfpn_manuscript/tables/*.csv (from 03_analyses.R, 03b_shelling_sensitivity.R;
#         R4_pfp_by_n_rate.csv from 03e_revision_checks.R and RV7_pfp_windows.csv
#         from 03h_review_checks.R for Fig 7b; RF1_rf_ae.csv from 03p_rf_ae.R, MA1_model_ae.csv and CF1_causal_forest_ae.csv from 03r_model_ae.R for Fig 8)
#         pfpn_manuscript/interim/analysis_plots.rds (plot level, from 02; not in git)
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds (GADM 4.1 level 1)
# Writes  pfpn_manuscript/figures/Fig1_data_map.{png,pdf} ... Fig8_agronomic_efficiency.{png,pdf} (Figs 3-4 in 04b; numbers follow first citation, 2026-12-13)
#         pfpn_manuscript/tables/Fig2_wave_contrasts.csv (numbers behind Fig 2)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04_figures.R")
#         after 02_build_sample.R, 03_analyses.R and 03b_shelling_sensitivity.R.
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "ggtext", "patchwork",
#                            "sf", "terra", "ragg", "scales", "fixest", "tibble", "stringr", "tidyr", "viridisLite", "patchwork"))
#         base packages: grDevices, stats, utils. Font Arial (Windows default).
# Colours fixed categorical order of the dataviz reference palette (blue, orange,
#         aqua, yellow, magenta); sequential = one blue ramp. Palette validator not
#         run on this PC (Node.js absent); the reference palette is documented as passing.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "ggtext", "patchwork", "sf", "terra", "ragg", "scales",
          "fixest", "tibble", "stringr", "tidyr", "viridisLite")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
set.seed(cfg$seed)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
fig_dir <- p(cfg$paths$figures)
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))      # NF revision figure helpers (Figs 1, 3, 7b)
source(p("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # drop_orphan_near() for Fig 3

# ---- Style --------------------------------------------------------------------
col <- c(blue = "#257de0", orange = "#f47230", aqua = "#00b894", yellow = "#f2a600", magenta = "#ee7fac")
ink <- "#191919"; ink2 <- "#666666"; grid_col <- "#e6e6e6"
blue_ramp <- c("#cce3fd", "#9dc8f7", "#6aabf1", "#338ced", "#2370cd", "#1757ac", "#0e3d7e")
fam <- "Arial"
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
                   plot.tag = ggplot2::element_text(face = "bold", size = 8),
                   plot.title = ggplot2::element_text(size = 7.5, face = "bold"))
}
save_fig <- function(g, name, w_mm = 183, h_mm = 110, data = NULL, dir = fig_dir) {
  if (!is.null(data)) readr::write_csv(data, file.path(dir, paste0(name, ".csv")))   # the series behind the figure
  fig_dir <- dir
  png <- file.path(fig_dir, paste0(name, ".png")); pdf <- file.path(fig_dir, paste0(name, ".pdf"))
  ggplot2::ggsave(png, g, width = w_mm, height = h_mm, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(pdf, g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  say("written ", png, " and .pdf")
}
wave_lab <- c(`2010` = "2010", `2013` = "2013", `2016` = "2016",
              `2019` = "2019", `2024` = "2024")
pct_txt <- function(e, lo, hi) sprintf("%+.2f%% per year (%+.2f to %+.2f)", e, lo, hi)

# ---- Data ---------------------------------------------------------------------
d  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |> dplyr::filter(L4) |>
  dplyr::mutate(year_t = wave - 2010, ea_w = paste(wave, ea_id), wave_f = factor(wave))
cs <- d |> dplyr::filter(!panel)
pn <- d |> dplyr::filter(panel, !is.na(w_panel))
stopifnot(nrow(cs) > 0, nrow(pn) > 0, dplyr::n_distinct(cs$wave) == 5)

# ==============================================================================
# Fig 1 - where the data come from (NF revision 2026-12-19, design option C): (a) map, (b) dumbbells
#   (round 3 task 1: crop-cut surveys drawn apart in a, one colour each, and as three rows in b: EiA 2022/23, AIDI 2023/24, both)
#   a: Fig1a_map_layers.gpkg (03m: sites of EiA and AIDI crop cuts, on-farm and on-station trials, IHS EAs as hexagon counts (cfg fig1_hex_km, 20 km, cells < 3 EAs hidden),
#      2024 district locations, regions; no household data). b: F1b_dumbbells.csv (03m).
# ==============================================================================
lay <- list(sites = sf::st_read(p(cfg$paths$figures, "Fig1a_map_layers.gpkg"), layer = "sites", quiet = TRUE),
            ihs_hex = sf::st_read(p(cfg$paths$figures, "Fig1a_map_layers.gpkg"), layer = "ihs_hex", quiet = TRUE),
            ihs_2024_districts = sf::st_read(p(cfg$paths$figures, "Fig1a_map_layers.gpkg"), layer = "ihs_2024_districts", quiet = TRUE),
            regions = sf::st_read(p(cfg$paths$figures, "Fig1a_map_layers.gpkg"), layer = "regions", quiet = TRUE))
# round 4 task 1: the main-paper version is chosen by config fig1_main_crop_cut (owner R4-11): pooled (default) = crop-cut surveys as ONE source;
# detail = EiA 2022/23 and AIDI 2023/24 apart and pooled. 04j writes both versions to reports/figures (Fig1_data_map_cropcut_pooled / _detail)
f1b <- tb("F1b_dumbbells.csv")
mode1 <- cfg$fig1_main_crop_cut
if (is.null(mode1) || !mode1 %in% c("pooled", "detail")) stop("config fig1_main_crop_cut must be pooled or detail (owner R4-11)", call. = FALSE)
f1 <- fig1_compose(lay, f1b, hex_km = cfg$fig1_hex_km, hex_min = cfg$fig1_hex_min_eas, detail = identical(mode1, "detail"))
save_fig_nf(f1$fig, "Fig1_data_map", fig_dir, w_mm = 183, h_mm = 165, data = f1$f1b_drawn)   # the csv holds the rows drawn
sb <- attr(f1$map, "scale_bar"); say("Fig 1 (main version: ", mode1, "); 1a scale bar placed in corner ", sb$corner, " (breaks ", sb$breaks_km, " km); north arrow top right")
# the Fig 1b numbers are saved above (Fig1_data_map.csv); the map layers stay in Fig1a_map_layers.gpkg next to the PNG

# ==============================================================================
# Fig 2 - PFP-N by wave, Malawi and regions, cross-sections and panel
# ==============================================================================
lev <- function(dat, w, cl, fe = FALSE) {
  m  <- fixest::feols(stats::as.formula("log_pfp ~ 0 + wave_f"), dat, weights = w, cluster = cl, notes = FALSE)
  ci <- stats::confint(m)
  lv <- tibble::tibble(wave = as.integer(sub("wave_f", "", names(stats::coef(m)))), gm = exp(stats::coef(m)),
                       lo = exp(ci[, 1]), hi = exp(ci[, 2]))
  # difference from 2010 (fixed effects for the panel)
  f2 <- if (fe) "log_pfp ~ i(wave_f, ref = '2010') | panel_case_id" else "log_pfp ~ i(wave_f, ref = '2010')"
  m2 <- fixest::feols(stats::as.formula(f2), dat, weights = w, cluster = cl, notes = FALSE)
  c2 <- stats::confint(m2); k <- grep("wave_f::", names(stats::coef(m2)))
  df <- tibble::tibble(wave = as.integer(sub(".*::", "", names(stats::coef(m2))[k])),
                       diff_lo = c2[k, 1], diff_hi = c2[k, 2])
  lt <- fixest::feols(stats::as.formula(if (fe) "log_pfp ~ year_t | panel_case_id" else "log_pfp ~ year_t"),
                      dat, weights = w, cluster = cl, notes = FALSE)
  b  <- stats::coef(lt)[["year_t"]]; bc <- unlist(stats::confint(lt)["year_t", ])
  lv |> dplyr::left_join(df, by = "wave", relationship = "one-to-one") |>
    dplyr::mutate(sig = wave == 2010 | (diff_hi < 0 | diff_lo > 0),
                  trend = pct_txt(100 * (exp(b) - 1), 100 * (exp(bc[[1]]) - 1), 100 * (exp(bc[[2]]) - 1)),
                  b = b, b_lo = bc[[1]], b_hi = bc[[2]], n = stats::nobs(lt))
}
regs <- c("NORTH", "CENTRAL", "SOUTH")
f2 <- dplyr::bind_rows(
  lev(cs, ~w_cs, ~ea_w) |> dplyr::mutate(area = "Malawi", design = "Cross-sections"),
  lev(pn, ~w_panel, ~panel_case_id, fe = FALSE) |> dplyr::mutate(area = "Malawi", design = "IHPS panel"),
  dplyr::bind_rows(lapply(regs, function(r) lev(cs |> dplyr::filter(region == r), ~w_cs, ~ea_w) |>
                            dplyr::mutate(area = tools::toTitleCase(tolower(r)), design = "Cross-sections"))))
# panel trend text uses the household fixed-effects model (within-household change)
pfe <- lev(pn, ~w_panel, ~panel_case_id, fe = TRUE)
f2 <- f2 |> dplyr::mutate(trend = ifelse(design == "IHPS panel", pfe$trend[1], trend),
                          sig = ifelse(design == "IHPS panel", pfe$sig[match(wave, pfe$wave)], sig))
readr::write_csv(f2, p(cfg$paths$tables, "Fig2_wave_contrasts.csv"))
f2 <- f2 |> dplyr::mutate(area = factor(area, c("Malawi", "North", "Central", "South")),
                          design = factor(design, c("Cross-sections", "IHPS panel")),
                          x = wave + ifelse(design == "IHPS panel", 0.45, 0),
                          shape = dplyr::case_when(wave == 2010 ~ "reference (2010)", sig ~ "differs from 2010", .default = "does not differ from 2010"))
# fitted trend line (cross-sections): gm(2010) scaled by exp(b * year_t), with slope band
tr <- f2 |> dplyr::filter(design == "Cross-sections") |>
  dplyr::group_by(area) |>
  dplyr::reframe(wave = seq(2010, 2024, 0.5), base = exp(mean(log(gm)) - b[1] * mean(c(2010, 2013, 2016, 2019, 2024) - 2010)),
                 fit = base * exp(b[1] * (wave - 2010))) |>
  dplyr::ungroup()
lab2 <- f2 |> dplyr::distinct(area, design, trend) |>
  dplyr::mutate(y = ifelse(design == "Cross-sections", 55, 46.5), x = 2009.3,
                txt = paste0(ifelse(design == "Cross-sections", "Trend, cross-sections:
", "Trend, panel (household FE):
"), trend))
g2 <- ggplot2::ggplot(f2, ggplot2::aes(x, gm, colour = design)) +
  ggplot2::geom_line(data = tr, ggplot2::aes(wave, fit), inherit.aes = FALSE, colour = col[["blue"]], linetype = "22", linewidth = 0.4) +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = lo, ymax = hi), width = 0, linewidth = 0.5) +
  ggplot2::geom_point(ggplot2::aes(shape = shape), size = 2, fill = "white", stroke = 0.6) +
  ggplot2::facet_wrap(~area, nrow = 1) +
  ggplot2::scale_colour_manual(values = c(`Cross-sections` = col[["blue"]], `IHPS panel` = col[["orange"]]), name = NULL) +
  ggplot2::scale_shape_manual(values = c(`differs from 2010` = 16, `does not differ from 2010` = 21, `reference (2010)` = 4), name = NULL) +
  ggplot2::scale_x_continuous(breaks = c(2010, 2013, 2016, 2019, 2024), limits = c(2009, 2025)) +
  ggplot2::scale_y_continuous(limits = c(0, 36), expand = ggplot2::expansion(c(0, 0.02))) +
  ggplot2::labs(x = "Survey year", y = "PFP-N (kg kg⁻¹)") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.spacing.x = ggplot2::unit(4, "mm"))
# the former Fig 3 (PFP-N by wave with fitted trend text) is kept in the supplement folder; Fig 3 is redrawn below (design 4.4)
dir.create(file.path(fig_dir, "supplement"), showWarnings = FALSE)
save_fig(g2, "Fig3_pfpn_by_wave_trend_lines", h_mm = 80, dir = file.path(fig_dir, "supplement"))

# ---- Fig 3 (NF revision): N rate, yield, PFP-N (rows) x Malawi, North, Central, South (columns), harvest year on x --------------
f3 <- tb("F3_by_year.csv")
# a "IHS within 20 km of <source>" comparator is drawn only where <source> itself is drawn in that column (lib drop_orphan_near)
f3_n0 <- nrow(f3); f3 <- drop_orphan_near(f3)
say("Fig 3: ", f3_n0 - nrow(f3), " rows of nearby-IHS comparators dropped (their source is not drawn in that column)")
save_fig_nf(fig_f3(f3), "Fig3_pfpn_by_wave", fig_dir, w_mm = 183, h_mm = 150, data = f3)

# ==============================================================================
# Fig 5 - variance decomposition
# ==============================================================================
vd <- tb("H3_variance_decomposition.csv") |>
  # each plot is observed once, so the plot level cannot be separated from residual error (owner C68, 2026-12-14_23h)
  dplyr::mutate(level = factor(level, c("Plot (residual)", "Household", "Enumeration area", "District", "Wave"),
                               c("Plot and residual", "Household", "Enumeration area", "District", "Survey wave")),
                sample = factor(sample, rev(unique(sample))))
g3 <- ggplot2::ggplot(vd, ggplot2::aes(share_pct, sample, fill = level)) +
  ggplot2::geom_col(width = 0.6, colour = "white", linewidth = 0.4) +
  ggplot2::geom_text(ggplot2::aes(label = ifelse(share_pct >= 5, sprintf("%.0f%%", share_pct), "")),
                     position = ggplot2::position_stack(vjust = 0.5), size = 2, family = fam,
                     colour = ifelse(as.integer(vd$level) <= 2, "white", ink)) +
  # legend in two rows: on one row "Survey wave" was clipped at the right edge (round 2 task 9)
  ggplot2::scale_fill_manual(values = blue_ramp[c(7, 5, 3, 2, 1)], name = "Level",
                             guide = ggplot2::guide_legend(nrow = 2, byrow = TRUE)) +
  ggplot2::scale_x_continuous(expand = ggplot2::expansion(c(0, 0.01)), labels = function(x) paste0(x, "%")) +
  ggplot2::labs(x = "Share of the variance of log PFP-N", y = NULL) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.grid.major.y = ggplot2::element_blank(),
                               plot.margin = ggplot2::margin(4, 8, 4, 4, "mm"))
save_fig(g3, "Fig5_variance_decomposition", w_mm = 120, h_mm = 60)

# ==============================================================================
# Fig 6 - ladder and shelling sensitivity
# ==============================================================================
lad <- tb("ladder_trend_verdicts.csv") |> dplyr::filter(weighted) |>
  dplyr::mutate(design = ifelse(grepl("panel", design), "IHPS panel, household FE", "Cross-sections"),
                # short labels; full definitions are in the figure caption
                label = dplyr::case_when(
                  startsWith(model, "L1") ~ "L1 (label units)", startsWith(model, "L2") ~ "L2 (+ conversion factors)",
                  startsWith(model, "L3") ~ "L3 (+ error corrections)", startsWith(model, "L4") ~ paste0("L4 (+ sole maize; main, ", oxcart_label(cfg, short = TRUE), ")"),
                  startsWith(model, "L5") ~ "L5 (+ flags and outliers dropped)", startsWith(model, "S1") ~ "S1 (GPS area)",
                  startsWith(model, "S2") ~ "S2 (planted share)", startsWith(model, "S3") ~ "S3 (factors, all units)",
                  startsWith(model, "S4") ~ "S4 (label units)", startsWith(model, "S7") ~ "S7 (GPS households)",
                  startsWith(model, "S6") ~ "S6 (no unshelled)", startsWith(model, "S8") ~ "S8 (no unshelled ox-cart; B)",
                  startsWith(model, "A World Bank ox-cart") ~ "A (World Bank ox-cart factor)",
                  startsWith(model, "S5") ~ sub("^S5 shelling ratio ([0-9.]+).*$", "S5 (shelling \\1)", model),
                  .default = model),
                grp = dplyr::case_when(rung %in% paste0("L", 1:5) ~ "Cumulative ladder",
                                       .default = "Sensitivity on the main sample (L4)"),
                sig = pct_low > 0 | pct_high < 0)
ord <- unique(lad$label)
# n plots per ladder rung in the y label (round 4 task 1, R4-5; owner 2026-12-21: "(n = ...)", italic n): blue = cross-sections, orange = IHPS panel plots,
# the numbers of the weighted fits drawn in this panel (ggtext markup)
ylab_md <- ladder_y_labels(lad, cols = c(`Cross-sections` = col[["blue"]], `IHPS panel, household FE` = col[["orange"]]))
lad <- lad |> dplyr::mutate(label = factor(label, rev(ord)),
                            fillsig = ifelse(sig, "95% CI excludes 0", "95% CI includes 0"))
g4a <- ggplot2::ggplot(lad, ggplot2::aes(pct_per_year, label, colour = design)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_errorbarh(ggplot2::aes(xmin = pct_low, xmax = pct_high), height = 0, linewidth = 0.45,
                          position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::geom_point(ggplot2::aes(shape = fillsig), size = 1.7, fill = "white", stroke = 0.6,
                      position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::facet_wrap(~grp, ncol = 1, scales = "free_y", space = "free_y") +
  ggplot2::scale_y_discrete(labels = function(x) ifelse(x %in% names(ylab_md), unname(ylab_md[x]), x)) +
  ggplot2::scale_colour_manual(values = c(`Cross-sections` = col[["blue"]], `IHPS panel, household FE` = col[["orange"]]), name = NULL) +
  ggplot2::scale_shape_manual(values = c(`95% CI excludes 0` = 16, `95% CI includes 0` = 21), name = NULL) +
  ggplot2::labs(x = "Trend in PFP-N (% per year, 95% CI)", y = NULL, tag = "a") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", legend.box = "vertical", axis.text.y = ggtext::element_markdown(lineheight = 1.05),
                               strip.text = ggplot2::element_text(hjust = 0, size = 6, face = "bold"),
                               panel.grid.major.y = ggplot2::element_blank())
ss  <- tb("S_shelling_sensitivity.csv") |> dplyr::filter(weighted, sample != "all unshelled harvests dropped") |>
  dplyr::mutate(sample = factor(sample, c("all L4 plots", "unshelled ox-cart harvests dropped")),
                # 03b estimates are per decade: convert to per year (b / 10)
                pct_per_year = 100 * (exp(estimate / 10) - 1), pct_low = 100 * (exp(ci_low / 10) - 1), pct_high = 100 * (exp(ci_high / 10) - 1))
imp <- tb("S_unshelled_implied_ratio.csv") |> dplyr::filter(unshelled_unit == "all units")
# owner 2026-12-20: the grey interquartile band of the crop-cut grain-to-cob ratio (RV5) is no longer drawn; the ratio used (solid)
# and the ratio implied by the survey (dotted) stay
g4b <- ggplot2::ggplot(ss, ggplot2::aes(shelling_ratio, pct_per_year, colour = design, fill = design, linetype = sample)) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_vline(xintercept = cfg$harvest$shelling_ratio, colour = ink, linewidth = 0.3) +
  ggplot2::geom_vline(xintercept = imp$implied_grain_per_wb_cob, colour = ink2, linewidth = 0.3, linetype = "13") +

  ggplot2::geom_ribbon(data = ss |> dplyr::filter(sample == "all L4 plots"),
                       ggplot2::aes(ymin = pct_low, ymax = pct_high), alpha = 0.15, colour = NA) +
  ggplot2::geom_line(linewidth = 0.6) +
  ggplot2::scale_colour_manual(values = c(`cross-sections` = col[["blue"]], `IHPS panel, household FE` = col[["orange"]]),
                               labels = c("Cross-sections", "IHPS panel, household FE"), name = NULL) +
  ggplot2::scale_fill_manual(values = c(`cross-sections` = col[["blue"]], `IHPS panel, household FE` = col[["orange"]]),
                             guide = "none") +
  ggplot2::scale_linetype_manual(values = c(`all L4 plots` = "solid", `unshelled ox-cart harvests dropped` = "22"),
                                 labels = c("All plots (band = 95% CI)", "Ox-cart cobs dropped"), name = NULL) +
  ggplot2::labs(x = "Shelling ratio (kg grain kg⁻¹ cobs)", y = "Trend in PFP-N (% per year)", tag = "b") +
  ggplot2::guides(colour = ggplot2::guide_legend(ncol = 1), linetype = ggplot2::guide_legend(ncol = 1)) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", legend.box = "vertical", legend.key.width = ggplot2::unit(5, "mm"),
                               plot.margin = ggplot2::margin(2, 4, 2, 2, "mm"))
save_fig(g4a + g4b + patchwork::plot_layout(widths = c(1.3, 1)), "Fig6_robustness_ladder", h_mm = 130)

# ==============================================================================
# Fig 7 - mixing sources
# ==============================================================================
st <- readr::read_csv(p(cfg$paths$stoten_points), show_col_types = FALSE) |>
  dplyr::mutate(xmid = (period_start + period_end) / 2,
                y = dplyr::coalesce(response_point, (response_low + response_high) / 2))
# our series: PFP-N (average product) and AE (extra grain per kg N over unfertilised plots, unadjusted), the
# latter being the same kind of quantity as most published points (owner comment 97, 2026-12-13)
ser_lab <- c(pub = "Published studies (Burke et al. 2022, Fig. 2)", pfp = "This study, PFP-N (IHS)", ae = "This study, approximate AE-N (IHS)")
ihs <- f2 |> dplyr::filter(area == "Malawi", design == "Cross-sections") |>
  dplyr::transmute(xmid = wave - 0.6, y = gm, lo, hi, series = ser_lab[["pfp"]])
aes_ <- tb("H5_agronomic_efficiency.csv") |> dplyr::filter(model == "unadjusted regression", grepl("^[0-9]{4}$", wave)) |>
  dplyr::transmute(xmid = as.numeric(wave) - 0.4, y = estimate, lo = ci_low, hi = ci_high, series = ser_lab[["ae"]])
ours <- dplyr::bind_rows(ihs, aes_) |> dplyr::mutate(series = factor(series, ser_lab))
g5a <- ggplot2::ggplot() +
  ggplot2::geom_segment(data = st |> dplyr::filter(!is.na(response_low)),
                        ggplot2::aes(x = xmid, xend = xmid, y = response_low, yend = response_high), colour = ink2, linewidth = 0.5) +
  ggplot2::geom_segment(data = st, ggplot2::aes(x = period_start, xend = period_end, y = y, yend = y), colour = ink2, linewidth = 0.3) +
  ggplot2::geom_point(data = st |> dplyr::mutate(series = factor(ser_lab[["pub"]], ser_lab)), ggplot2::aes(xmid, y, shape = series, colour = series), size = 1.6) +
  ggplot2::geom_errorbar(data = ours, ggplot2::aes(x = xmid, ymin = lo, ymax = hi, colour = series), width = 0, linewidth = 0.5) +
  ggplot2::geom_point(data = ours, ggplot2::aes(xmid, y, shape = series, colour = series), size = 1.8) +
  ggplot2::scale_colour_manual(values = stats::setNames(c(ink, col[["blue"]], col[["orange"]]), ser_lab), name = NULL) +
  ggplot2::scale_shape_manual(values = stats::setNames(c(16, 17, 18), ser_lab), name = NULL) +
  ggplot2::scale_x_continuous(breaks = seq(1985, 2025, 10)) +
  ggplot2::labs(x = "Season (end year)", y = "Maize response to N (kg kg⁻¹)", tag = "a") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", legend.direction = "vertical")
# (b) PFP-N against N rate, four panels (owner decision D7): North, Central, South, Malawi; both axes linear; IQR ribbons, no
# scatter. IHS lines and sources at their tested rates come from 03m (F7b_curves.csv): IHS = all plots in the region; dashed =
# IHS within 20 km of that source's sites; points and IQR bars = the source at its tested rates.
f7 <- tb("F7b_curves.csv")
readr::write_csv(f7 |> dplyr::filter(drawn), p(cfg$paths$figures, "Fig7b_pfp_by_n_rate.csv"))   # data behind the panels
g5b <- fig_f7b(f7, tag = "b", y_max = cfg$fig7b_y_max)
f7d <- f7 |> dplyr::filter(drawn)
say("Fig 7b y axis capped at ", cfg$fig7b_y_max, ": ", sum(f7d$q75 > cfg$fig7b_y_max, na.rm = TRUE), " upper band/bar ends and ",
    sum(f7d$median > cfg$fig7b_y_max, na.rm = TRUE), " medians of ", nrow(f7d), " drawn rows are above it (", paste(unique(f7d$series[f7d$q75 > cfg$fig7b_y_max]), collapse = ", "), ")")
loo <- tb("H4_stoten_slope_leave_one_out.csv") |>
  dplyr::filter(dropped != "all crop-cut / soil-test studies (Burke et al.)") |>
  dplyr::mutate(dropped = ifelse(dropped == "none", "none (all 7 points)", paste("without", dropped)),
                dropped = factor(dropped, rev(dropped)))
g5c <- ggplot2::ggplot(loo, ggplot2::aes(slope_per_year, dropped)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_segment(ggplot2::aes(x = 0, xend = slope_per_year, yend = dropped), colour = "#bdbdbd", linewidth = 0.4) +
  ggplot2::geom_point(colour = ink, size = 1.6) +
  ggplot2::labs(x = "Slope of the published series\n(kg kg⁻¹ yr⁻¹)", y = NULL, tag = "c") +
  theme_pub() + ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
# panel c (leave-one-out slopes) removed (owner D1, 2026-12-14); numbers stay in H4_stoten_slope_leave_one_out.csv
g5a <- g5a + ggplot2::guides(colour = ggplot2::guide_legend(ncol = 1), shape = ggplot2::guide_legend(ncol = 1))
save_fig_nf((g5a | g5b) + patchwork::plot_layout(widths = c(1, 1.7)), "Fig7_mixing_sources", fig_dir, w_mm = 183, h_mm = 120)

# ==============================================================================
# Fig 8 - agronomic efficiency (owner 2026-12-19): survey methods in colour (regression, PSM, entropy balancing, spatial-model
# counterfactual of the 03f pick (03r, MA1 role main), spatial random forest of 03p on the config rf_ae: scale (round 2 task 5),
# causal forest (03r, CF1; average partial effect)); the production function left Fig 8 in round 3 (owner R3-5; B1 stays in the SI),
# trials as horizontal reference lines (on-farm dotted, on-station dashed) with their 95% CI bands. The version with every dated
# trial as a point and a linear trend per setting is drawn by 04j into reports/figures (personal report).
# ==============================================================================
sv <- fig8_survey(tb("H5_agronomic_efficiency.csv"), tb("RF1_rf_ae.csv") |> dplyr::filter(role == "main"),
                  tb("MA1_model_ae.csv") |> dplyr::filter(role == "main"), tb("CF1_causal_forest_ae.csv"))
r5s <- tb("R5_trial_ae_summary.csv") |> dplyr::filter(setting %in% c("on-farm", "on-station"))
stopifnot(nrow(r5s) == 2, !anyNA(r5s$pooled_median))
ref <- r5s |> dplyr::transmute(setting, n = pooled_trials, median = pooled_median, ci_low = pooled_ci_low, ci_high = pooled_ci_high)
ae_cl <- tb("RV20_ae_by_class.csv")   # 03z: AE-N per class of soil quality and erosion (panel b, round 5)
g8 <- patchwork::wrap_plots(fig8_main(sv, ref, xlim = unlist(cfg$fig8_x_range), tag = "a"), fig8_class(ae_cl, tag = "b"), ncol = 1, heights = c(1, 0.75))
f8_csv <- dplyr::bind_rows(
  sv |> dplyr::transmute(element = "survey estimate and 95% CI", series = as.character(series), year, value = estimate, ci_low, ci_high, n_trials = NA_real_),
  ref |> dplyr::transmute(element = "trial reference line (median over all trials with a zero-N control) and 95% CI", series = paste(setting, "trials"), year = NA_real_,
                          value = median, ci_low, ci_high, n_trials = n),
  ae_cl |> dplyr::filter(class != "all") |> dplyr::transmute(element = paste0("panel b, ", factor, ": ", class), series = method, year = NA_real_, value = ae, ci_low, ci_high, n_trials = NA_real_))
save_fig_nf(g8, "Fig8_agronomic_efficiency", fig_dir, w_mm = 183, h_mm = 140, data = f8_csv)
# panel a alone, for slides
ggplot2::ggsave(p(cfg$paths$figures, "report", "Fig8a_talk.png"), fig8_main(sv, ref, xlim = unlist(cfg$fig8_x_range), tag = NULL), width = 183, height = 85, units = "mm", dpi = 600, bg = "white", device = ragg::agg_png)
for (i in seq_len(nrow(ref))) say("Fig 8 trial reference ", ref$setting[i], ": median ", round(ref$median[i], 1), " (", round(ref$ci_low[i], 1), " to ", round(ref$ci_high[i], 1), "), n = ", ref$n[i], " trials")

say("all main figures written to ", fig_dir)

# ------------------------------- END OF SCRIPT --------------------------------
