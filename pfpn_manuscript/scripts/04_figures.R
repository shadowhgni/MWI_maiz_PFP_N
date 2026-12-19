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
#   Fig 5  Where the variation is. Share of the variance of log PFP-N at each
#          level (plot, household, EA, district, wave), three samples.
#   Fig 6  The verdict depends on data choices. (a) Trend in PFP-N (% per year,
#          95% CI) along the cumulative robustness ladder L1-L5 and the
#          sensitivity rungs S1-S7; solid = CI excludes 0. (b) Trend against the
#          shelling ratio used for unshelled maize (full rebuild per ratio),
#          cross-sections and panel; shaded = range measured in the owner's
#          trials and crop cuts; dotted = ratio implied by the survey itself.
#   Fig 7  Mixing sources. (a) The published Malawi series redrawn from Burke et
#          al. 2022 (STOTEN, Fig. 2 points; vertical bars = ranges reported)
#          with the IHS wave means of this study; (b) PFP-N against N rate:
#          national surveys and crop cuts as lines with interquartile bands
#          (plots within +/-15% of each rate), points at the rates tested in
#          trials, trials as points with interquartile bars (linear N axis).
#   Fig 8  Agronomic efficiency of N (AE, extra kg kg⁻¹) in farmers'
#          fields by wave and balancing method, against trials.
# Reads   pfpn_manuscript/params/config.yml, params/stoten2022_points.csv
#         pfpn_manuscript/tables/*.csv (from 03_analyses.R, 03b_shelling_sensitivity.R;
#         R4_pfp_by_n_rate.csv from 03e_revision_checks.R and RV7_pfp_windows.csv
#         from 03h_review_checks.R for Fig 7b)
#         pfpn_manuscript/interim/analysis_plots.rds (plot level, from 02; not in git)
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds (GADM 4.1 level 1)
# Writes  pfpn_manuscript/figures/Fig1_data_map.{png,pdf} ... Fig8_agronomic_efficiency.{png,pdf} (Figs 3-4 in 04b; numbers follow first citation, 2026-12-13)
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
# Fig 1 - data map
# ==============================================================================
adm1 <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
reg_of <- c(Chitipa = "North", Karonga = "North", Likoma = "North", Mzimba = "North", `Nkhata Bay` = "North", Rumphi = "North",
            Dedza = "Central", Dowa = "Central", Kasungu = "Central", Lilongwe = "Central", Mchinji = "Central",
            Nkhotakota = "Central", Ntcheu = "Central", Ntchisi = "Central", Salima = "Central")
adm1 <- adm1 |> dplyr::mutate(region = dplyr::coalesce(unname(reg_of[NAME_1]), "South"))
reg_poly <- adm1 |> dplyr::group_by(region) |> dplyr::summarise(.groups = "drop")
# one point per EA and survey round, coloured by round (owner, 2026-12-14); 2024 gives district locations only
ea <- d |> dplyr::filter(!is.na(lat), !is.na(lon)) |>
  dplyr::summarise(lat = stats::median(lat), lon = stats::median(lon), plots = dplyr::n(), .by = c(wave, ea_id)) |>
  dplyr::mutate(round = factor(wave, sort(unique(wave)))) |> dplyr::arrange(wave)
year_col <- stats::setNames(c(col[["blue"]], col[["orange"]], col[["aqua"]], "#8e44ad", col[["yellow"]]), levels(ea$round))
g1a <- ggplot2::ggplot() +
  ggplot2::geom_sf(data = reg_poly, fill = "#f4f4f4", colour = ink2, linewidth = 0.3) +
  ggplot2::geom_sf(data = adm1, fill = NA, colour = "#cfcfcf", linewidth = 0.15) +
  # owner comment 121 (2026-12-14): small translucent EA points so overlaps show; 2024 has district locations only
  # (no EA coordinates), drawn as larger outlined triangles at the district location
  ggplot2::geom_point(data = dplyr::filter(ea, round != "2024"), ggplot2::aes(lon, lat, fill = round), shape = 21, colour = "transparent", stroke = 0, size = 1.0, alpha = 0.55) +
  ggplot2::geom_point(data = dplyr::filter(ea, round == "2024"), ggplot2::aes(lon, lat, fill = round), shape = 24, colour = ink, stroke = 0.3, size = 1.7, alpha = 0.9) +
  ggplot2::scale_fill_manual(values = year_col, name = "Survey year",
                             guide = ggplot2::guide_legend(override.aes = list(shape = c(21, 21, 21, 21, 24), size = c(1.6, 1.6, 1.6, 1.6, 1.8),
                                                                               alpha = 1, colour = c("transparent", "transparent", "transparent", "transparent", ink)))) +
  # region names placed in empty space (Lake Malawi, outside the border) so no EA point hides them
  ggplot2::annotate("text", x = c(35.0, 35.0, 35.45), y = c(-10.9, -12.9, -16.4), label = c("North", "Central", "South"),
                    size = 2.3, colour = ink2, fontface = "italic", family = fam, hjust = 0) +
  ggplot2::scale_x_continuous(breaks = c(33, 34, 35, 36)) +
  ggplot2::coord_sf(expand = FALSE, clip = "off") + ggplot2::labs(x = NULL, y = NULL, tag = "a") +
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
  ggplot2::labs(x = "Survey year", y = "Maize plots in main sample", tag = "b") +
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
save_fig(g2, "Fig3_pfpn_by_wave", h_mm = 80)   # Fig 3 since the descriptive maps (04d) became Fig 2 (owner D3, 2026-12-14)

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
  ggplot2::scale_fill_manual(values = blue_ramp[c(7, 5, 3, 2, 1)], name = "Level") +
  ggplot2::scale_x_continuous(expand = ggplot2::expansion(c(0, 0.01)), labels = function(x) paste0(x, "%")) +
  ggplot2::labs(x = "Share of the variance of log PFP-N", y = NULL) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.grid.major.y = ggplot2::element_blank(),
                               plot.margin = ggplot2::margin(4, 8, 4, 4, "mm"))
save_fig(g3, "Fig5_variance_decomposition", w_mm = 120, h_mm = 55)

# ==============================================================================
# Fig 6 - ladder and shelling sensitivity
# ==============================================================================
lad <- tb("ladder_trend_verdicts.csv") |> dplyr::filter(weighted) |>
  dplyr::mutate(design = ifelse(grepl("panel", design), "IHPS panel, household FE", "Cross-sections"),
                # short labels; full definitions are in the figure caption
                label = dplyr::case_when(
                  startsWith(model, "L1") ~ "L1 (label units)", startsWith(model, "L2") ~ "L2 (+ conversion factors)",
                  startsWith(model, "L3") ~ "L3 (+ error corrections)", startsWith(model, "L4") ~ "L4 (+ sole maize; main, 200 kg per ox-cart)",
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
# grey band = interquartile range of the grain-to-cob ratio in the Malawi EiA 2022 crop cuts (03h RV5); owner 2026-12-15
# (comments C4, C84): Malawi data only, the Zambian trial range (0.68-0.86) is no longer shown
rv5 <- tb("RV5_shelling_eia_malawi.csv")
stopifnot(nrow(rv5) == 1)
trial_rng <- c(rv5$q25, rv5$q75)
g4b <- ggplot2::ggplot(ss, ggplot2::aes(shelling_ratio, pct_per_year, colour = design, fill = design, linetype = sample)) +
  ggplot2::annotate("rect", xmin = trial_rng[1], xmax = trial_rng[2], ymin = -Inf, ymax = Inf, fill = "#efefef") +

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
# (b) PFP-N against N rate (owner comments 99, 124, 2026-12-14): national surveys and EiA crop cuts as lines with
# interquartile bands, from plots within +/-15% of each N rate (RV7_pfp_windows.csv, 03h); points on the lines at the
# N rates tested in trials, so that every source is compared at the same rates; trials as points with interquartile
# bars (R4_pfp_by_n_rate.csv, 03e). Both axes linear (owner C73, 2026-12-14_23h).
rv7 <- tb("RV7_pfp_windows.csv") |> dplyr::filter(drawn) |>
  dplyr::transmute(src = group, kind, N_mid = N_centre, n, median, q25, q75)
r4t <- tb("R4_pfp_by_n_rate.csv") |> dplyr::filter(kind == "trial, tested rate", n >= 10) |>
  dplyr::transmute(src = ifelse(grepl("On-farm", group), "On-farm trials", "On-station trials"), kind = "trial", N_mid, n, median, q25, q75)
src_lv <- c("National surveys (IHS)", "Crop cuts (EiA 2022)", "On-farm trials", "On-station trials")
r7 <- dplyr::bind_rows(rv7, r4t) |> dplyr::mutate(src = factor(src, src_lv))
readr::write_csv(r7, p(cfg$paths$figures, "Fig7b_pfp_by_n_rate.csv"))   # data behind the panel
src_col <- c(`National surveys (IHS)` = col[["blue"]], `Crop cuts (EiA 2022)` = col[["aqua"]],
             `On-farm trials` = col[["orange"]], `On-station trials` = ink)
ln <- r7 |> dplyr::filter(kind == "grid (line)"); pt <- r7 |> dplyr::filter(kind == "trial rate (point)"); tr <- r7 |> dplyr::filter(kind == "trial")
g5b <- ggplot2::ggplot(mapping = ggplot2::aes(N_mid, median, colour = src, fill = src, shape = src)) +
  ggplot2::geom_ribbon(data = ln, ggplot2::aes(ymin = q25, ymax = q75), alpha = 0.15, colour = NA) +
  ggplot2::geom_line(data = ln, linewidth = 0.6) +
  ggplot2::geom_point(data = pt, size = 1.5) +
  ggplot2::geom_linerange(data = tr, ggplot2::aes(ymin = q25, ymax = q75), linewidth = 0.45, position = ggplot2::position_dodge(width = 4)) +
  ggplot2::geom_point(data = tr, size = 1.6, fill = "white", stroke = 0.6, position = ggplot2::position_dodge(width = 4)) +
  ggplot2::scale_colour_manual(values = src_col, name = NULL, drop = FALSE) +
  ggplot2::scale_fill_manual(values = src_col, name = NULL, drop = FALSE) +
  ggplot2::scale_shape_manual(values = c(`National surveys (IHS)` = 16, `Crop cuts (EiA 2022)` = 15,
                                         `On-farm trials` = 21, `On-station trials` = 24), name = NULL, drop = FALSE) +
  # owner C73 (2026-12-14_23h): linear PFP-N axis; the log-axis and log-log versions go to the personal report (04h)
  ggplot2::scale_x_continuous(breaks = seq(0, 150, 25), limits = c(10, 155)) +
  ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.03))) +
  ggplot2::labs(x = "N rate (kg N ha⁻¹)", y = "PFP-N (kg kg⁻¹)", tag = "b") +
  ggplot2::guides(colour = ggplot2::guide_legend(nrow = 2)) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", plot.margin = ggplot2::margin(4, 8, 4, 4, "mm"))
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
save_fig((g5a | g5b) + patchwork::plot_layout(widths = c(1, 1.1)), "Fig7_mixing_sources", h_mm = 95)

# ==============================================================================
# Fig 8 - agronomic efficiency
# ==============================================================================
ae <- tb("H5_agronomic_efficiency.csv")
# + production function in the style of Burke et al. (2022, World Dev.), cross-sections (03g; owner, 2026-12-14)
bk <- tb("B1_burke_type_ae.csv") |> dplyr::filter(measure == "AE-N (average effect)", grepl("cross-section", design)) |>
  dplyr::transmute(model = "production function (Burke-type)", wave = as.character(wave), estimate, ci_low, ci_high)
ae_lev <- c("unadjusted regression", "propensity-score matching", "entropy balancing", "production function (Burke-type)")
ae_lab <- c("Regression", "Propensity-score matching", "Entropy balancing", "Production function")
# surveys: x = harvest year (wave year = harvest year of the season asked about); lines joined across waves
sv <- ae |> dplyr::filter(!grepl("trials", wave), wave != "pooled") |> dplyr::select(model, wave, estimate, ci_low, ci_high) |>
  dplyr::bind_rows(bk) |>
  dplyr::mutate(series = factor(ae_lab[match(model, ae_lev)], ae_lab), year = as.numeric(wave), source = "Surveys (IHS)") |>
  dplyr::select(source, series, year, estimate, ci_low, ci_high) |> dplyr::arrange(series, year)
stopifnot(!anyNA(sv$series), nrow(sv) == 20)
# trials (03e R5c): one point per dated trial, coloured by setting, and one linear trend per setting with a bootstrap-over-trials band
tp <- tb("R5_trial_ae_points.csv") |>
  dplyr::mutate(series = factor(ifelse(setting == "on-farm", "On-farm trials", "On-station trials"), c("On-farm trials", "On-station trials")))
tg <- tb("R5_trial_ae_trend.csv") |>
  dplyr::mutate(series = factor(ifelse(setting == "on-farm", "On-farm trials", "On-station trials"), c("On-farm trials", "On-station trials")))
f8_ymax <- cfg$fig8_y_max
f8_lev <- c(ae_lab, "On-farm trials", "On-station trials")
f8_col <- stats::setNames(c(rep(col[["blue"]], 4), col[["aqua"]], col[["yellow"]]), f8_lev)
f8_lt  <- stats::setNames(c("solid", "22", "dotted", "dotdash", "solid", "solid"), f8_lev)
f8_sh  <- stats::setNames(c(16, 17, 15, 18, 16, 16), f8_lev)
f8_all <- sv |> dplyr::mutate(series = factor(as.character(series), f8_lev))
f8_x   <- ggplot2::scale_x_continuous(limits = c(1993, 2024), breaks = seq(1995, 2024, 5), expand = ggplot2::expansion(c(0.01, 0.02)))
f8_y   <- ggplot2::scale_y_continuous(breaks = seq(0, f8_ymax, 20), expand = ggplot2::expansion(c(0, 0.02)))
f8_ylab <- ggplot2::labs(x = "Harvest year", y = expression("Agronomic efficiency of N (kg kg"^-1*")"))
f8_scales <- list(ggplot2::scale_colour_manual(values = f8_col, breaks = f8_lev, limits = f8_lev, name = NULL), ggplot2::scale_fill_manual(values = f8_col, name = NULL, guide = "none"),
                  ggplot2::scale_linetype_manual(values = f8_lt, name = NULL, guide = "none"), ggplot2::scale_shape_manual(values = f8_sh, name = NULL, guide = "none"))
f8_guide <- ggplot2::guides(colour = ggplot2::guide_legend(override.aes = list(shape = c(16, 17, 15, 18, NA, NA), linetype = unname(f8_lt), linewidth = 0.5, alpha = 1)))
f8_theme <- theme_pub() + ggplot2::theme(legend.key.width = grid::unit(8, "mm"), legend.margin = ggplot2::margin(0, 0, 0, 0))
f8_layers <- function(dat, lw = 0.5) c(
  list(ggplot2::geom_point(data = tp, ggplot2::aes(x = harvest_year, y = ae, colour = series), shape = 16, size = 0.8, alpha = 0.5, show.legend = FALSE)),
  if (isTRUE(cfg$fig8_trial_trend)) list(
    ggplot2::geom_ribbon(data = tg, ggplot2::aes(x = year, y = fit, ymin = lo, ymax = hi, fill = series, group = series), alpha = 0.12, colour = NA),
    ggplot2::geom_line(data = tg, ggplot2::aes(x = year, y = fit, colour = series, linetype = series), linewidth = lw)),
  list(ggplot2::geom_ribbon(data = dat, ggplot2::aes(ymin = ci_low, ymax = ci_high, fill = series, group = series), alpha = 0.12, colour = NA),
       ggplot2::geom_line(data = dat, ggplot2::aes(colour = series, linetype = series), linewidth = lw),
       ggplot2::geom_point(data = dat, ggplot2::aes(colour = series, shape = series), size = 1.4)))
f8_cc <- ggplot2::coord_cartesian(ylim = c(cfg$fig8_y_min, f8_ymax))
# main version: one panel, six series
g8 <- ggplot2::ggplot(f8_all, ggplot2::aes(year, estimate)) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  f8_layers(f8_all) + f8_scales + f8_guide + f8_x + f8_y + f8_cc + f8_ylab + f8_theme +
  ggplot2::theme(legend.position = "right")
f8_csv <- dplyr::bind_rows(
  sv |> dplyr::transmute(element = "survey estimate and 95% CI", series = as.character(series), year, value = estimate, ci_low, ci_high),
  tp |> dplyr::transmute(element = "trial point (one trial)", series = as.character(series), year = harvest_year, value = ae, n_plots, above_y_max),
  tg |> dplyr::transmute(element = "trial linear trend and 95% band", series = as.character(series), year, value = fit, ci_low = lo, ci_high = hi))
save_fig(g8, "Fig8_agronomic_efficiency", h_mm = 85, data = f8_csv)
# supplement version: one panel per survey method, the trial points and trends repeated in each panel
f8_pan <- lapply(seq_along(ae_lab), function(i) sv |> dplyr::filter(series == ae_lab[i]) |>
                   dplyr::mutate(panel = paste0(letters[i], "  ", ae_lab[i]))) |> dplyr::bind_rows() |>
  dplyr::mutate(series = factor(as.character(series), f8_lev), panel = factor(panel, unique(panel)))
f8_rep <- function(d) dplyr::bind_rows(lapply(levels(f8_pan$panel), function(pn_) dplyr::mutate(d, panel = factor(pn_, levels(f8_pan$panel)))))
f8_layers_s <- function(dat, lw = 0.5) {
  l <- f8_layers(dat, lw)
  l[[1]] <- ggplot2::geom_point(data = f8_rep(tp), ggplot2::aes(x = harvest_year, y = ae, colour = series), shape = 16, size = 0.8, alpha = 0.5, show.legend = FALSE)
  if (isTRUE(cfg$fig8_trial_trend)) { l[[2]] <- ggplot2::geom_ribbon(data = f8_rep(tg), ggplot2::aes(x = year, y = fit, ymin = lo, ymax = hi, fill = series, group = series), alpha = 0.12, colour = NA)
    l[[3]] <- ggplot2::geom_line(data = f8_rep(tg), ggplot2::aes(x = year, y = fit, colour = series, linetype = series), linewidth = lw) }
  l
}
g8s <- ggplot2::ggplot(f8_pan, ggplot2::aes(year, estimate)) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  f8_layers_s(f8_pan) + ggplot2::facet_wrap(~panel, nrow = 2) + f8_scales + f8_x + f8_y + f8_cc + f8_ylab + f8_theme +
  ggplot2::guides(colour = ggplot2::guide_legend(nrow = 2, byrow = TRUE, override.aes = list(shape = c(16, 17, 15, 18, NA, NA), linetype = unname(f8_lt), linewidth = 0.5, alpha = 1))) +
  ggplot2::theme(legend.position = "bottom", panel.spacing = grid::unit(4, "mm"), legend.key.width = grid::unit(6, "mm"))
dir.create(file.path(fig_dir, "supplement"), showWarnings = FALSE)
save_fig(g8s, "Fig8_agronomic_efficiency_four_panels", h_mm = 120, data = f8_csv, dir = file.path(fig_dir, "supplement"))

say("all main figures written to ", fig_dir)

# ------------------------------- END OF SCRIPT --------------------------------
