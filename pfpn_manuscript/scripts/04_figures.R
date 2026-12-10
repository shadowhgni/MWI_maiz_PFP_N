# ==============================================================================
# 04_figures.R - the six main figures of the PFP-N manuscripts (PNG + PDF)
# ------------------------------------------------------------------------------
# What it does (one file per figure, 183 mm wide = Nature double column, 7 pt)
#   Fig 1  Where the data come from. (a) Malawi regions, enumeration areas (EAs)
#          of the main sample, colour = EA median PFP-N; (b) main-sample plots
#          per survey wave, cross-sections vs IHPS panel.
#   Fig 2  No robust decline. PFP-N by survey wave (geometric mean, 95% CI),
#          Malawi and its three regions; cross-sections (blue) and IHPS panel
#          (orange, Malawi only); dashed line = fitted log-linear trend with 95%
#          band; text = % change per year. Solid symbol: wave differs from 2010
#          (95% CI of the difference excludes 0); open: it does not.
#   Fig 3  Where the variation is. Share of the variance of log PFP-N at each
#          level (plot, household, EA, district, wave), three samples.
#   Fig 4  The verdict depends on data choices. (a) Trend in PFP-N (% per year,
#          95% CI) along the cumulative robustness ladder L1-L5 and the
#          sensitivity rungs S1-S7; solid = CI excludes 0. (b) Trend against the
#          shelling ratio used for unshelled maize (full rebuild per ratio),
#          cross-sections and panel; shaded = range measured in the owner's
#          trials and crop cuts; dotted = ratio implied by the survey itself.
#   Fig 5  Mixing sources. (a) The published Malawi series redrawn from Burke et
#          al. 2022 (STOTEN, Fig. 2 points; vertical bars = ranges reported)
#          with the IHS wave means of this study; (b) PFP-N by data source
#          (median, interquartile range); (c) slope of the published series with
#          each study left out.
#   Fig 6  Agronomic efficiency of N (AE, extra kg grain per kg N) in farmers'
#          fields by wave and balancing method, against trials.
# Reads   pfpn_manuscript/params/config.yml, params/stoten2022_points.csv
#         pfpn_manuscript/tables/*.csv (from 03_analyses.R, 03b_shelling_sensitivity.R)
#         pfpn_manuscript/interim/analysis_plots.rds (plot level, from 02; not in git)
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds (GADM 4.1 level 1)
# Writes  pfpn_manuscript/figures/Fig1_data_map.{png,pdf} ... Fig6_agronomic_efficiency.{png,pdf}
#         pfpn_manuscript/tables/Fig2_wave_contrasts.csv (numbers behind Fig 2)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04_figures.R")
#         after 02_build_sample.R, 03_analyses.R and 03b_shelling_sensitivity.R.
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork",
#                            "sf", "terra", "ragg", "scales", "fixest", "tibble", "stringr"))
#         base packages: grDevices, stats, utils. Font Arial (Windows default).
# Colours fixed categorical order of the dataviz reference palette (blue, orange,
#         aqua, yellow, magenta); sequential = one blue ramp. Palette validator not
#         run on this PC (Node.js absent); the reference palette is documented as passing.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf", "terra", "ragg", "scales",
          "fixest", "tibble", "stringr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

cfg <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
p   <- function(...) here::here(...)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
set.seed(cfg$seed)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
fig_dir <- p(cfg$paths$figures)
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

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
save_fig <- function(g, name, w_mm = 183, h_mm = 110) {
  png <- file.path(fig_dir, paste0(name, ".png")); pdf <- file.path(fig_dir, paste0(name, ".pdf"))
  ggplot2::ggsave(png, g, width = w_mm, height = h_mm, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(pdf, g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  say("written ", png, " and .pdf")
}
wave_lab <- c(`2010` = "2010\n(2009/10)", `2013` = "2013\n(2012/13)", `2016` = "2016\n(2015/16)",
              `2019` = "2019\n(2018/19)", `2024` = "2024\n(2023/24)")
pct_txt <- function(e, lo, hi) sprintf("%+.2f%% per year (%+.2f to %+.2f)", e, lo, hi)

# ---- Data ---------------------------------------------------------------------
d  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |> dplyr::filter(L4) |>
  dplyr::mutate(year_t = wave - 2010, ea_w = paste(wave, ea_id), wave_f = factor(wave))
cs <- d |> dplyr::filter(!panel)
pn <- d |> dplyr::filter(panel, !is.na(w_panel))
stopifnot(nrow(cs) > 0, nrow(pn) > 0, dplyr::n_distinct(cs$wave) == 5)

# ==============================================================================
# Fig 1 - data map
# ==============================================================================
adm1 <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
reg_of <- c(Chitipa = "North", Karonga = "North", Likoma = "North", Mzimba = "North", `Nkhata Bay` = "North", Rumphi = "North",
            Dedza = "Central", Dowa = "Central", Kasungu = "Central", Lilongwe = "Central", Mchinji = "Central",
            Nkhotakota = "Central", Ntcheu = "Central", Ntchisi = "Central", Salima = "Central")
adm1 <- adm1 |> dplyr::mutate(region = dplyr::coalesce(unname(reg_of[NAME_1]), "South"))
reg_poly <- adm1 |> dplyr::group_by(region) |> dplyr::summarise(.groups = "drop")
ea <- d |> dplyr::filter(!is.na(lat), !is.na(lon)) |>
  dplyr::summarise(lat = stats::median(lat), lon = stats::median(lon), pfp = stats::median(pfp), plots = dplyr::n(),
                   .by = c(ea_id)) |>
  dplyr::mutate(pfp_c = cut(pfp, c(0, 10, 15, 20, 30, 45, Inf), right = FALSE,
                            labels = c("< 10", "10-15", "15-20", "20-30", "30-45", "≥ 45")))
g1a <- ggplot2::ggplot() +
  ggplot2::geom_sf(data = reg_poly, fill = "#f4f4f4", colour = ink2, linewidth = 0.3) +
  ggplot2::geom_sf(data = adm1, fill = NA, colour = "#cfcfcf", linewidth = 0.15) +
  ggplot2::geom_point(data = ea, ggplot2::aes(lon, lat, fill = pfp_c), shape = 21, colour = "white", stroke = 0.2, size = 1.3) +
  ggplot2::scale_fill_manual(values = blue_ramp[2:7], name = "EA median PFP-N\n(kg grain per kg N)", drop = FALSE) +
  # region names placed in empty space (Lake Malawi, outside the border) so no EA point hides them
  ggplot2::annotate("text", x = c(35.0, 35.0, 35.45), y = c(-10.9, -12.9, -16.4), label = c("North", "Central", "South"),
                    size = 2.3, colour = ink2, fontface = "italic", family = fam, hjust = 0) +
  ggplot2::scale_x_continuous(breaks = c(33, 34, 35, 36)) +
  ggplot2::coord_sf(expand = FALSE) + ggplot2::labs(x = NULL, y = NULL, tag = "a") +
  theme_pub() + ggplot2::theme(axis.line = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_blank(),
                               legend.position = "inside", legend.position.inside = c(0.01, 0.01),
                               legend.justification = c(0, 0), legend.key.size = ggplot2::unit(2.6, "mm"))
n_w <- d |> dplyr::count(wave, design = ifelse(panel, "IHPS panel", "Cross-sections")) |>
  dplyr::mutate(design = factor(design, c("Cross-sections", "IHPS panel")))
g1b <- ggplot2::ggplot(n_w, ggplot2::aes(factor(wave), n, fill = design)) +
  ggplot2::geom_col(width = 0.7, colour = "white", linewidth = 0.25) +
  ggplot2::scale_fill_manual(values = c(col[["blue"]], col[["orange"]]), name = NULL) +
  ggplot2::scale_x_discrete(labels = wave_lab) +
  ggplot2::scale_y_continuous(expand = ggplot2::expansion(c(0, 0.05)), labels = scales::label_comma()) +
  ggplot2::labs(x = "Survey (season)", y = "Maize plots in main sample", tag = "b") +
  theme_pub() + ggplot2::theme(legend.position = "top")
save_fig(g1a + g1b + patchwork::plot_layout(widths = c(0.75, 1)), "Fig1_data_map", h_mm = 120)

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
                          shape = ifelse(sig, "differs from 2010", "does not differ from 2010"))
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
  ggplot2::geom_text(data = lab2, ggplot2::aes(x, y, label = txt, colour = design), hjust = 0, vjust = 1, size = 1.9, lineheight = 0.95,
                     family = fam, show.legend = FALSE) +
  ggplot2::facet_wrap(~area, nrow = 1) +
  ggplot2::scale_colour_manual(values = c(`Cross-sections` = col[["blue"]], `IHPS panel` = col[["orange"]]), name = NULL) +
  ggplot2::scale_shape_manual(values = c(`differs from 2010` = 16, `does not differ from 2010` = 21), name = NULL) +
  ggplot2::scale_x_continuous(breaks = c(2010, 2013, 2016, 2019, 2024), limits = c(2009, 2025)) +
  ggplot2::scale_y_continuous(limits = c(0, 56), expand = ggplot2::expansion(c(0, 0.02))) +
  ggplot2::labs(x = "Survey year (end of the rainy season, e.g. 2010 = 2009/10)", y = "PFP-N (kg grain per kg N)\ngeometric mean, 95% CI") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.spacing.x = ggplot2::unit(4, "mm"))
save_fig(g2, "Fig2_pfpn_by_wave", h_mm = 80)

# ==============================================================================
# Fig 3 - variance decomposition
# ==============================================================================
vd <- tb("H3_variance_decomposition.csv") |>
  dplyr::mutate(level = factor(level, c("Plot (residual)", "Household", "Enumeration area", "District", "Wave")),
                sample = factor(sample, rev(unique(sample))))
g3 <- ggplot2::ggplot(vd, ggplot2::aes(share_pct, sample, fill = level)) +
  ggplot2::geom_col(width = 0.6, colour = "white", linewidth = 0.4) +
  ggplot2::geom_text(ggplot2::aes(label = ifelse(share_pct >= 5, sprintf("%.0f%%", share_pct), "")),
                     position = ggplot2::position_stack(vjust = 0.5), size = 2, family = fam,
                     colour = ifelse(as.integer(vd$level) <= 2, "white", ink)) +
  ggplot2::scale_fill_manual(values = blue_ramp[c(7, 5, 3, 2, 1)], name = "Level") +
  ggplot2::scale_x_continuous(expand = ggplot2::expansion(c(0, 0.01)), labels = function(x) paste0(x, "%")) +
  ggplot2::labs(x = "Share of the variance of log PFP-N", y = NULL) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.grid.major.y = ggplot2::element_blank(),
                               plot.margin = ggplot2::margin(4, 8, 4, 4, "mm"))
save_fig(g3, "Fig3_variance_decomposition", w_mm = 120, h_mm = 55)

# ==============================================================================
# Fig 4 - ladder and shelling sensitivity
# ==============================================================================
lad <- tb("ladder_trend_verdicts.csv") |> dplyr::filter(weighted) |>
  dplyr::mutate(design = ifelse(grepl("panel", design), "IHPS panel, household FE", "Cross-sections"),
                label = stringr::str_replace(model, " \\(main\\)", " (MAIN)"),
                grp = dplyr::case_when(rung %in% paste0("L", 1:5) ~ "Cumulative ladder",
                                       .default = "Sensitivity on the main sample (L4)"),
                sig = pct_low > 0 | pct_high < 0)
ord <- unique(lad$label)
lad <- lad |> dplyr::mutate(label = factor(label, rev(ord)),
                            fillsig = ifelse(sig, "95% CI excludes 0", "95% CI includes 0"))
g4a <- ggplot2::ggplot(lad, ggplot2::aes(pct_per_year, label, colour = design)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_errorbarh(ggplot2::aes(xmin = pct_low, xmax = pct_high), height = 0, linewidth = 0.45,
                          position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::geom_point(ggplot2::aes(shape = fillsig), size = 1.7, fill = "white", stroke = 0.6,
                      position = ggplot2::position_dodge(width = 0.6)) +
  ggplot2::facet_wrap(~grp, ncol = 1, scales = "free_y", space = "free_y") +
  ggplot2::scale_colour_manual(values = c(`Cross-sections` = col[["blue"]], `IHPS panel, household FE` = col[["orange"]]), name = NULL) +
  ggplot2::scale_shape_manual(values = c(`95% CI excludes 0` = 16, `95% CI includes 0` = 21), name = NULL) +
  ggplot2::labs(x = "Trend in PFP-N (% per year, 95% CI)", y = NULL, tag = "a") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", legend.box = "vertical",
                               strip.text = ggplot2::element_text(hjust = 0, size = 6, face = "bold"),
                               panel.grid.major.y = ggplot2::element_blank())
ss  <- tb("S_shelling_sensitivity.csv") |> dplyr::filter(weighted, sample != "all unshelled harvests dropped") |>
  dplyr::mutate(sample = factor(sample, c("all L4 plots", "unshelled ox-cart harvests dropped")),
                # 03b estimates are per decade: convert to per year (b / 10)
                pct_per_year = 100 * (exp(estimate / 10) - 1), pct_low = 100 * (exp(ci_low / 10) - 1), pct_high = 100 * (exp(ci_high / 10) - 1))
imp <- tb("S_unshelled_implied_ratio.csv") |> dplyr::filter(unshelled_unit == "all units")
trial_rng <- c(0.68, 0.86)   # decisions/2026-12-08_H2_revisit.md, addendum 2 (with ~10% husk)
g4b <- ggplot2::ggplot(ss, ggplot2::aes(shelling_ratio, pct_per_year, colour = design, fill = design, linetype = sample)) +
  ggplot2::annotate("rect", xmin = trial_rng[1], xmax = trial_rng[2], ymin = -Inf, ymax = Inf, fill = "#efefef") +
  ggplot2::annotate("label", x = mean(trial_rng), y = Inf, vjust = 1.1, size = 1.9, family = fam, colour = ink2, fill = "#efefef", linewidth = 0,
                    label = "measured in trials\nand crop cuts") +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_vline(xintercept = cfg$harvest$shelling_ratio, colour = ink, linewidth = 0.3) +
  ggplot2::geom_vline(xintercept = imp$implied_grain_per_wb_cob, colour = ink2, linewidth = 0.3, linetype = "13") +
  ggplot2::annotate("text", x = imp$implied_grain_per_wb_cob, y = -Inf, vjust = -0.4, hjust = -0.05, size = 1.9,
                    family = fam, colour = ink2, label = "implied by the\nsurvey (all units)") +
  ggplot2::annotate("text", x = cfg$harvest$shelling_ratio, y = -Inf, vjust = -0.4, hjust = -0.05, size = 1.9,
                    family = fam, colour = ink, label = "main") +
  ggplot2::geom_ribbon(data = ss |> dplyr::filter(sample == "all L4 plots"),
                       ggplot2::aes(ymin = pct_low, ymax = pct_high), alpha = 0.15, colour = NA) +
  ggplot2::geom_line(linewidth = 0.6) +
  ggplot2::scale_colour_manual(values = c(`cross-sections` = col[["blue"]], `IHPS panel, household FE` = col[["orange"]]),
                               labels = c("Cross-sections", "IHPS panel, household FE"), name = NULL) +
  ggplot2::scale_fill_manual(values = c(`cross-sections` = col[["blue"]], `IHPS panel, household FE` = col[["orange"]]),
                             guide = "none") +
  ggplot2::scale_linetype_manual(values = c(`all L4 plots` = "solid", `unshelled ox-cart harvests dropped` = "22"),
                                 labels = c("All plots (band = 95% CI)", "Ox-cart cobs dropped"), name = NULL) +
  ggplot2::labs(x = "Shelling ratio (kg grain per kg cobs)", y = "Trend in PFP-N (% per year)", tag = "b") +
  ggplot2::guides(colour = ggplot2::guide_legend(ncol = 1), linetype = ggplot2::guide_legend(ncol = 1)) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", legend.box = "vertical", legend.key.width = ggplot2::unit(5, "mm"),
                               plot.margin = ggplot2::margin(2, 4, 2, 2, "mm"))
save_fig(g4a + g4b + patchwork::plot_layout(widths = c(1.3, 1)), "Fig4_robustness_ladder", h_mm = 130)

# ==============================================================================
# Fig 5 - mixing sources
# ==============================================================================
st <- readr::read_csv(p(cfg$paths$stoten_points), show_col_types = FALSE) |>
  dplyr::mutate(xmid = (period_start + period_end) / 2,
                y = dplyr::coalesce(response_point, (response_low + response_high) / 2))
ihs <- f2 |> dplyr::filter(area == "Malawi", design == "Cross-sections") |> dplyr::mutate(xmid = wave - 0.5)
g5a <- ggplot2::ggplot() +
  ggplot2::geom_segment(data = st |> dplyr::filter(!is.na(response_low)),
                        ggplot2::aes(x = xmid, xend = xmid, y = response_low, yend = response_high), colour = ink2, linewidth = 0.5) +
  ggplot2::geom_segment(data = st, ggplot2::aes(x = period_start, xend = period_end, y = y, yend = y), colour = ink2, linewidth = 0.3) +
  ggplot2::geom_point(data = st, ggplot2::aes(xmid, y, shape = "Published studies (Burke et al. 2022, Fig. 2)"), colour = ink, size = 1.6) +
  ggplot2::geom_errorbar(data = ihs, ggplot2::aes(x = xmid, ymin = lo, ymax = hi), colour = col[["blue"]], width = 0, linewidth = 0.5) +
  ggplot2::geom_point(data = ihs, ggplot2::aes(xmid, gm, shape = "IHS cross-sections, this study (PFP-N)"), colour = col[["blue"]], size = 1.8) +
  ggplot2::scale_shape_manual(values = c(17, 16), name = NULL) +
  ggplot2::scale_x_continuous(breaks = seq(1985, 2025, 10)) +
  ggplot2::labs(x = "Season (end year)", y = "Maize response to N (kg grain per kg N)", tag = "a") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", legend.direction = "vertical")
src <- tb("H4_pfp_by_source.csv") |>
  dplyr::mutate(kind = ifelse(grepl("trial|Crop cut", group), "measured", "farmer-reported"),
                group = factor(group, rev(group)))
g5b <- ggplot2::ggplot(src, ggplot2::aes(median, group, colour = kind)) +
  ggplot2::geom_errorbarh(ggplot2::aes(xmin = q25, xmax = q75), height = 0, linewidth = 0.5) +
  ggplot2::geom_point(size = 1.8) +
  ggplot2::geom_text(ggplot2::aes(x = q75, label = paste0("  n = ", scales::label_comma()(n))), hjust = 0, size = 1.9,
                     family = fam, colour = ink2, show.legend = FALSE) +
  ggplot2::scale_colour_manual(values = c(`farmer-reported` = col[["blue"]], measured = col[["aqua"]]), name = NULL) +
  ggplot2::scale_x_continuous(expand = ggplot2::expansion(c(0.02, 0.25))) +
  ggplot2::labs(x = "PFP-N (kg grain per kg N), median and interquartile range", y = NULL, tag = "b") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.grid.major.y = ggplot2::element_blank(),
                               plot.margin = ggplot2::margin(4, 8, 4, 4, "mm"))
loo <- tb("H4_stoten_slope_leave_one_out.csv") |>
  dplyr::filter(dropped != "all crop-cut / soil-test studies (Burke et al.)") |>
  dplyr::mutate(dropped = ifelse(dropped == "none", "none (all 7 points)", paste("without", dropped)),
                dropped = factor(dropped, rev(dropped)))
g5c <- ggplot2::ggplot(loo, ggplot2::aes(slope_per_year, dropped)) +
  ggplot2::geom_vline(xintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_segment(ggplot2::aes(x = 0, xend = slope_per_year, yend = dropped), colour = "#bdbdbd", linewidth = 0.4) +
  ggplot2::geom_point(colour = ink, size = 1.6) +
  ggplot2::labs(x = "Slope of the published series\n(kg grain per kg N per year)", y = NULL, tag = "c") +
  theme_pub() + ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
save_fig((g5a | (g5b / g5c)) + patchwork::plot_layout(widths = c(1, 1.1)), "Fig5_mixing_sources", h_mm = 120)

# ==============================================================================
# Fig 6 - agronomic efficiency
# ==============================================================================
ae <- tb("H5_agronomic_efficiency.csv")
sv <- ae |> dplyr::filter(!grepl("trials", wave)) |>
  dplyr::mutate(model = factor(model, c("unadjusted regression", "propensity-score matching", "entropy balancing")),
                wave = factor(wave, c("2010", "2013", "2016", "2019", "2024", "pooled")),
                sig = ci_low > 0 | ci_high < 0)
trl <- ae |> dplyr::filter(grepl("trials", wave))
g6 <- ggplot2::ggplot(sv, ggplot2::aes(wave, estimate, colour = model)) +
  ggplot2::geom_rect(data = trl, ggplot2::aes(xmin = -Inf, xmax = Inf, ymin = ci_low, ymax = ci_high),
                     inherit.aes = FALSE, fill = "#efefef") +
  ggplot2::geom_hline(data = trl, ggplot2::aes(yintercept = estimate), colour = ink2, linewidth = 0.3, linetype = "22") +
  ggplot2::geom_text(data = trl, ggplot2::aes(x = 0.5, y = estimate, label = paste0(model, ", median (95% CI)")),
                     inherit.aes = FALSE, hjust = 0, vjust = -0.5, size = 1.9, family = fam, colour = ink2) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = ci_low, ymax = ci_high), width = 0, linewidth = 0.5,
                         position = ggplot2::position_dodge(width = 0.55)) +
  ggplot2::geom_point(ggplot2::aes(shape = ifelse(sig, "95% CI excludes 0", "95% CI includes 0")), size = 1.8, fill = "white",
                      position = ggplot2::position_dodge(width = 0.55)) +
  ggplot2::scale_colour_manual(values = unname(col[c("blue", "orange", "aqua")]), name = "Farmers' fields (IHS)") +
  ggplot2::scale_shape_manual(values = c(`95% CI excludes 0` = 16, `95% CI includes 0` = 21), name = NULL) +
  ggplot2::scale_x_discrete(labels = c(wave_lab, pooled = "All waves")) +
  ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.05))) +
  ggplot2::labs(x = "Survey (season)", y = "Agronomic efficiency of N\n(extra kg grain per kg N, 95% CI)") +
  theme_pub() + ggplot2::theme(legend.position = "right")
save_fig(g6, "Fig6_agronomic_efficiency", h_mm = 75)

say("all main figures written to ", fig_dir)

# ------------------------------- END OF SCRIPT --------------------------------
