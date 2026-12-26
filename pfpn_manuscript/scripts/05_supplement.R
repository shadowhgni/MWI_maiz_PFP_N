# ==============================================================================
# 05_supplement.R - Supplementary figures (PNG + PDF) and the Supplementary
#                   Tables workbook of the PFP-N manuscripts
# ------------------------------------------------------------------------------
# What it does
#   Figures (183 mm wide unless stated, 7 pt):
#   S1 How harvests were converted to kg, by survey wave: share of maize plots
#      converted from the unit label, with a World Bank factor, or not convertible.
#   S2 Unshelled harvests: share of main-sample plots reporting unshelled maize, by
#      wave and harvest unit (ox-cart, 50 kg bag, kilogram, other).
#   S3 Shelling ratio (grain / cob weight) measured in the owner's trials and crop
#      cuts (median, interquartile range) against the main assumption (0.75) and
#      the ratio implied by the survey itself.
#   S4 Shelling-ratio sensitivity in full: trend in PFP-N against the ratio, for
#      cross-sections (weighted, unweighted) and the panel, three samples.
#   S5 Rounding (heaping): N applied (kg) and harvest (kg) on main-sample plots;
#      vertical marks at multiples of 11.5 kg N (one 50 kg bag of 23-21-0) and of
#      50 kg harvest.
#   S6 Yield and N rate by wave (PFP-N = yield / N rate), cross-sections and panel.
#   S7 Spatial pattern: smooth surface s(lon, lat) of log PFP-N from the GAM
#      (mgcv::bam, scaled-t errors, EA random effect, wave effects), as % above
#      or below the national level.
#   S8 Covariate balance for agronomic efficiency (standardised mean differences
#      before and after matching / entropy balancing).
#   S9 Survey-implied grain per World Bank cob weight, by harvest unit.
#   SR10 Fig. 1b check: dumbbells of EiA crop cuts, on-farm and on-station trials against IHS within 20 km, with trials dated
#      before 2010 and undated trials left out (03m F1b_dumbbells_2010on.csv); figures/supplement/SR10_dumbbells_trials_2010on
#      (PNG, PDF, CSV). Tables added: sources_region (T1_sources_region.csv), dumbbells_2010on.
#   Table added 2026-12-21 (round 4 task 3, R4-9): aidi_area (A2_aidi_area_sensitivity.csv + A3_aidi_area_checks.csv, 01h).
#   Tables added 2026-12-20 (round 3 task 4): model_choice (RC1_model_choice.csv), oof_bias (RC6_oof_bias.csv),
#      model_ae (MA1_model_ae.csv + MA1c fit rows), causal_forest (CF1_causal_forest_ae.csv + MA1c causal-forest rows).
#   Tables added 2026-12-19 (task 9): seed_drops (C0b_seed_drops.csv), ae_comparability (CMP1_balance.csv),
#      ae_extended (CMP2_ae_extra_balance.csv), matched_counts (M1_matched_counts.csv), trial_ae (R5_trial_ae_summary.csv).
#   (Figure file names keep these S1-S9 labels; their Supplementary Fig. numbers in the
#   manuscript follow first citation and are listed in params/supplement_numbering.csv.)
#   Tables: one workbook, one sheet per table (aggregates only, no IDs or GPS),
#   with a README sheet listing each table, its source script and its meaning.
#   Sheets are ST01, ST02, ... = Supplementary Table 1, 2, ... in the order of first
#   citation in the Nature Food source (params/supplement_numbering.csv, written by
#   08_build_docx.py); the script stops if a cited table has no source csv.
# Reads   pfpn_manuscript/params/config.yml, tables/RV5_shelling_eia_samples.csv (03h)
#         pfpn_manuscript/tables/*.csv; pfpn_manuscript/decisions/pfpn_decision_log.csv
#         pfpn_manuscript/interim/analysis_plots.rds, interim/models.rds (not in git)
#         pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds
# Writes  pfpn_manuscript/figures/supplement/FigS1_*.{png,pdf} ... FigS9_*.{png,pdf}
#         pfpn_manuscript/supplement/Supplementary_Tables.xlsx
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/05_supplement.R")
#         after 02, 03, 03b, 01c, 01d, 01e, 03c, 03d, 03e, 04 and 08_build_docx.py (numbering).
#         Also reads params/supplement_numbering.csv and tables W*_*.csv, R*_*.csv.
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "sf",
#                            "terra", "ragg", "scales", "mgcv", "writexl", "tibble", "stringr", "tidyr"))
#         base packages: grDevices, stats, utils. Font Arial.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "ggtext", "patchwork", "sf", "terra", "ragg", "scales",
          "mgcv", "writexl", "tibble", "stringr", "tidyr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
set.seed(cfg$seed)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
tb_base <- function(f) readr::read_csv(p(cfg$paths$tables_base, f), show_col_types = FALSE)   # tables of steps 01/01b (not rebuilt in a variant run)
fig_dir <- p(cfg$paths$figures, "supplement"); dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)
sup_dir <- p(cfg$paths$supplement);  dir.create(sup_dir, showWarnings = FALSE, recursive = TRUE)

col <- c(blue = "#257de0", orange = "#f47230", aqua = "#00b894", yellow = "#f2a600", magenta = "#ee7fac")
ink <- "#191919"; ink2 <- "#666666"; grid_col <- "#e6e6e6"; fam <- "Arial"
theme_pub <- function() {
  ggplot2::theme_classic(base_size = 7, base_family = fam) +
    ggplot2::theme(text = ggplot2::element_text(colour = ink),
                   axis.text = ggplot2::element_text(colour = ink2, size = 6),
                   axis.line = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                   axis.ticks = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                   panel.grid.major.y = ggplot2::element_line(colour = grid_col, linewidth = 0.25),
                   strip.background = ggplot2::element_blank(),
                   strip.text = ggplot2::element_text(face = "bold", size = 7, hjust = 0),
                   legend.text = ggplot2::element_text(size = 6), legend.title = ggplot2::element_text(size = 6.5),
                   legend.key.size = grid::unit(3, "mm"), plot.tag = ggplot2::element_text(face = "bold", size = 8))
}
save_fig <- function(g, name, w_mm = 183, h_mm = 100) {
  png <- file.path(fig_dir, paste0(name, ".png")); pdf <- file.path(fig_dir, paste0(name, ".pdf"))
  ggplot2::ggsave(png, g, width = w_mm, height = h_mm, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(pdf, g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  say("written ", png, " and .pdf")
}
wave_lab <- c(`2010` = "2010", `2013` = "2013", `2016` = "2016",
              `2019` = "2019", `2024` = "2024")

d <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
stopifnot(all(c("unit_group", "flag_unshelled", "L4") %in% names(d)))
l4 <- d |> dplyr::filter(L4)

# ---- S1 conversion route by wave --------------------------------------------
hu <- tb_base("harvest_units_by_wave.csv") |>
  dplyr::mutate(wave = as.integer(stringr::str_extract(source, "20[0-2][0-9]")),
                route = dplyr::case_when(grepl("^NOT converted now; WB factor exists", status) ~ "World Bank factor (not convertible from label)",
                                         grepl("^converted now", status) ~ "unit label states kg",
                                         .default = "not convertible")) |>
  dplyr::summarise(n = sum(n), .by = c(wave, route)) |>
  dplyr::mutate(share = n / sum(n), .by = wave) |>
  dplyr::mutate(route = factor(route, c("unit label states kg", "World Bank factor (not convertible from label)", "not convertible")))
gs1 <- ggplot2::ggplot(hu, ggplot2::aes(factor(wave), share, fill = route)) +
  ggplot2::geom_col(width = 0.7, colour = "white", linewidth = 0.4) +
  ggplot2::scale_fill_manual(values = c(col[["blue"]], col[["aqua"]], "#bdbdbd"), name = NULL) +
  ggplot2::scale_x_discrete(labels = wave_lab) +
  ggplot2::scale_y_continuous(labels = scales::label_percent(), expand = ggplot2::expansion(c(0, 0.01))) +
  ggplot2::labs(x = "Survey year", y = "Share of maize plot harvests") +
  theme_pub() + ggplot2::theme(legend.position = "right")
save_fig(gs1, "FigS1_harvest_conversion_route", w_mm = 140, h_mm = 65)

# ---- S2 unshelled by wave and unit ------------------------------------------
us <- l4 |> dplyr::filter(flag_unshelled) |> dplyr::count(wave, unit_group) |>
  dplyr::left_join(l4 |> dplyr::count(wave, name = "all"), by = "wave", relationship = "many-to-one") |>
  dplyr::mutate(share = n / all, unit_group = factor(unit_group, c("ox-cart", "50 kg bag", "kilogram", "other unit")))
gs2 <- ggplot2::ggplot(us, ggplot2::aes(factor(wave), share, fill = unit_group)) +
  ggplot2::geom_col(width = 0.7, colour = "white", linewidth = 0.4) +
  ggplot2::scale_fill_manual(values = unname(col[c("orange", "blue", "aqua", "yellow")]), name = "Unit of the\nunshelled harvest") +
  ggplot2::scale_x_discrete(labels = wave_lab) +
  ggplot2::scale_y_continuous(labels = scales::label_percent(), expand = ggplot2::expansion(c(0, 0.02))) +
  ggplot2::labs(x = "Survey year", y = "Share of main-sample plots\nwith an unshelled harvest") +
  theme_pub()
save_fig(gs2, "FigS2_unshelled_by_unit", w_mm = 120, h_mm = 65)

# ---- S3 shelling ratio evidence ----------------------------------------------
# owner 2026-12-15 (comments C4, C84): Malawi only - EiA 2022/23 crop cuts (per-sample ratios from 03h, RV5);
# the Zambian trial and crop-cut evidence (params/shelling_ratio_evidence.csv) is no longer used
ev  <- tb("RV5_shelling_eia_samples.csv")
imp <- tb("S_unshelled_implied_ratio.csv")
imp_all <- imp$implied_grain_per_wb_cob[imp$unshelled_unit == "all units"]
gs3 <- ggplot2::ggplot(ev, ggplot2::aes(ratio, fill = district, colour = district)) +
  ggplot2::geom_histogram(binwidth = 0.025, boundary = 0, alpha = 0.55, position = "identity", linewidth = 0.2) +
  ggplot2::geom_vline(xintercept = cfg$harvest$shelling_ratio, colour = ink, linewidth = 0.4) +
  ggplot2::geom_vline(xintercept = imp_all, colour = ink2, linewidth = 0.3, linetype = "13") +
  ggplot2::scale_fill_manual(values = unname(col[c("blue", "orange")]), name = NULL) +

  ggplot2::scale_colour_manual(values = unname(col[c("blue", "orange")]), name = NULL) +
  ggplot2::scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.1)) +
  ggplot2::labs(x = "Grain / cob weight", y = "Samples") +
  theme_pub() + ggplot2::theme(legend.position = "bottom")
save_fig(gs3, "FigS3_shelling_ratio_evidence", h_mm = 80)

# ---- S4 shelling sensitivity, full -------------------------------------------
ss <- tb("S_shelling_sensitivity.csv") |>
  dplyr::mutate(spec = paste0(ifelse(design == "cross-sections", "Cross-sections", "Panel, household FE"),
                              ifelse(weighted, ", weighted", ", unweighted")),
                sample = factor(sample, c("all L4 plots", "unshelled ox-cart harvests dropped", "all unshelled harvests dropped")),
                # 03b estimates are per decade: convert to per year (b / 10)
                pct_per_year = 100 * (exp(estimate / 10) - 1), pct_low = 100 * (exp(ci_low / 10) - 1), pct_high = 100 * (exp(ci_high / 10) - 1))
gs4 <- ggplot2::ggplot(ss, ggplot2::aes(shelling_ratio, pct_per_year, colour = spec, fill = spec)) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_vline(xintercept = cfg$harvest$shelling_ratio, colour = ink, linewidth = 0.3) +
  ggplot2::geom_ribbon(ggplot2::aes(ymin = pct_low, ymax = pct_high), alpha = 0.12, colour = NA) +
  ggplot2::geom_line(linewidth = 0.5) +
  ggplot2::geom_point(ggplot2::aes(shape = ifelse(pct_low > 0 | pct_high < 0, "95% CI excludes 0", "95% CI includes 0")),
                      size = 1.2, fill = "white") +
  ggplot2::facet_wrap(~sample, nrow = 1) +
  ggplot2::scale_colour_manual(values = c(`Cross-sections, weighted` = col[["blue"]], `Cross-sections, unweighted` = col[["aqua"]], `Panel, household FE, weighted` = col[["orange"]]), name = NULL) +
  ggplot2::scale_fill_manual(values = c(`Cross-sections, weighted` = col[["blue"]], `Cross-sections, unweighted` = col[["aqua"]], `Panel, household FE, weighted` = col[["orange"]]), guide = "none") +
  ggplot2::scale_shape_manual(values = c(16, 21), name = NULL) +
  ggplot2::labs(x = "Shelling ratio for unshelled maize (kg grain per kg cobs)", y = "Trend in PFP-N (% per year, 95% CI)") +
  theme_pub() + ggplot2::theme(legend.position = "bottom")
save_fig(gs4, "FigS4_shelling_sensitivity_full", h_mm = 80)

# ---- S5 heaping ---------------------------------------------------------------
hp <- dplyr::bind_rows(
  l4 |> dplyr::filter(N_kg > 0, N_kg <= 120) |> dplyr::transmute(var = "N applied on the plot (kg N)", x = N_kg),
  l4 |> dplyr::filter(harvest_kg > 0, harvest_kg <= 2000) |> dplyr::transmute(var = "Maize harvest on the plot (kg grain)", x = harvest_kg))
marks <- dplyr::bind_rows(tibble::tibble(var = "N applied on the plot (kg N)", x = seq(11.5, 115, 11.5)),
                          tibble::tibble(var = "Maize harvest on the plot (kg grain)", x = seq(50, 2000, 50)))
gs5 <- ggplot2::ggplot(hp, ggplot2::aes(x)) +
  ggplot2::geom_vline(data = marks, ggplot2::aes(xintercept = x), colour = "#e0e0e0", linewidth = 0.2) +
  ggplot2::geom_histogram(bins = 200, fill = col[["blue"]], colour = NA) +
  ggplot2::facet_wrap(~var, scales = "free", nrow = 1) +
  ggplot2::scale_y_continuous(expand = ggplot2::expansion(c(0, 0.03)), labels = scales::label_comma()) +
  ggplot2::labs(x = NULL, y = "Main-sample plots") + theme_pub()
save_fig(gs5, "FigS5_heaping", h_mm = 65)

# ---- S6 yield and N rate by wave ---------------------------------------------
wl <- tb("H1_wave_levels.csv") |> dplyr::filter(region == "Malawi", outcome %in% c("Yield", "N rate", "PFP-N")) |>
  dplyr::mutate(outcome = factor(outcome, c("PFP-N", "Yield", "N rate"),
                                 c("PFP-N (kg grain per kg N)", "Yield (kg grain per ha)", "N rate (kg N per ha)")),
                design = ifelse(model == "panel", "IHPS panel", "Cross-sections"),
                x = wave + ifelse(design == "IHPS panel", 0.45, 0))
gs6 <- ggplot2::ggplot(wl, ggplot2::aes(x, gmean, colour = design)) +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = gm_low, ymax = gm_high), width = 0, linewidth = 0.5) +
  ggplot2::geom_point(size = 1.8) +
  ggplot2::facet_wrap(~outcome, scales = "free_y", nrow = 1) +
  ggplot2::scale_colour_manual(values = c(`Cross-sections` = col[["blue"]], `IHPS panel` = col[["orange"]]), name = NULL) +
  ggplot2::scale_x_continuous(breaks = c(2010, 2013, 2016, 2019, 2024), labels = wave_lab) +
  ggplot2::expand_limits(y = 0) +
  ggplot2::labs(x = "Survey year", y = "Geometric mean") +
  theme_pub() + ggplot2::theme(legend.position = "bottom", axis.text.x = ggplot2::element_text(size = 5))
save_fig(gs6, "FigS6_yield_and_N_rate", h_mm = 70)

# ---- S7 GAM spatial surface ---------------------------------------------------
mods <- readRDS(p(cfg$paths$interim, "models.rds"))
gm   <- mods$gam
stopifnot(inherits(gm, "gam"))
adm1 <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
bb <- sf::st_bbox(adm1)
grd <- expand.grid(lon = seq(bb[["xmin"]], bb[["xmax"]], length.out = 120), lat = seq(bb[["ymin"]], bb[["ymax"]], length.out = 240))
inside <- lengths(sf::st_intersects(sf::st_as_sf(grd, coords = c("lon", "lat"), crs = sf::st_crs(adm1)), sf::st_union(adm1))) > 0
grd <- grd[inside, ]
sm_name <- grep("s\\(lon,lat\\)", vapply(gm$smooth, function(s) s$label, ""), value = TRUE)
stopifnot(length(sm_name) == 1)
newd <- cbind(grd, wave_f = factor(levels(gm$model$wave_f)[1], levels(gm$model$wave_f)),
              ea_f = factor(levels(gm$model$ea_f)[1], levels(gm$model$ea_f)))
trm <- mgcv::predict.bam(gm, newd, type = "terms", terms = sm_name)
grd$pct <- 100 * (exp(trm[, 1]) - 1)
lim <- max(abs(grd$pct))
gs7 <- ggplot2::ggplot() +
  ggplot2::geom_raster(data = grd, ggplot2::aes(lon, lat, fill = pct)) +
  ggplot2::geom_sf(data = adm1, fill = NA, colour = "white", linewidth = 0.2) +
  ggplot2::scale_fill_gradient2(low = "#d94801", mid = "#efefef", high = "#1757ac", midpoint = 0, limits = c(-lim, lim),
                                name = "PFP-N vs national\nlevel (%)") +
  ggplot2::coord_sf(expand = FALSE) + ggplot2::labs(x = NULL, y = NULL) +
  theme_pub() + ggplot2::theme(axis.line = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_blank())
save_fig(gs7, "FigS7_spatial_surface", w_mm = 89, h_mm = 120)

# ---- S8 balance --------------------------------------------------------------
bal <- tb("H5_balance.csv") |>
  tidyr::pivot_longer(c(smd_before, smd_after), names_to = "when", values_to = "smd") |>
  dplyr::mutate(when = factor(when, c("smd_before", "smd_after"), c("before", "after")))
gs8 <- ggplot2::ggplot(bal, ggplot2::aes(abs(smd), covariate, colour = when)) +
  ggplot2::geom_vline(xintercept = 0.1, colour = ink2, linewidth = 0.3, linetype = "22") +
  ggplot2::geom_point(size = 1.4) +
  ggplot2::facet_grid(method ~ wave) +
  ggplot2::scale_colour_manual(values = c(before = "#bdbdbd", after = col[["blue"]]), name = NULL) +
  ggplot2::labs(x = "|standardised mean difference|, fertilised vs unfertilised plots", y = NULL) +
  theme_pub() + ggplot2::theme(legend.position = "bottom", panel.grid.major.y = ggplot2::element_blank())
save_fig(gs8, "FigS8_ae_balance", h_mm = 80)

# ---- S9 implied ratio per unit -----------------------------------------------
# units with < 100 unshelled plots (kilogram, other) give unstable ratios far off the scale;
# they are left out of the plot explicitly (named in the caption) and stay in Supplementary Table S12
small_units <- imp |> dplyr::filter(unshelled_plots < 100)
imp2 <- imp |> dplyr::filter(unshelled_plots >= 100) |>
  dplyr::mutate(unshelled_unit = factor(unshelled_unit, rev(unshelled_unit)))
note_s9 <- paste0("Not shown (< 100 plots, see Table S12): ",
                  paste0(small_units$unshelled_unit, " (n = ", small_units$unshelled_plots, ", ",
                         sprintf("%.2f", small_units$implied_grain_per_wb_cob), ")", collapse = "; "))
rv5_band <- unlist(tb("RV5_shelling_eia_malawi.csv")[1, c("q25", "q75")])
gs9 <- ggplot2::ggplot(imp2, ggplot2::aes(implied_grain_per_wb_cob, unshelled_unit)) +
  # grey band = interquartile range of the Malawi EiA 2022 grain-to-cob ratios (03h RV5); was the Zambian trial range
  # 0.68-0.86 before owner comments C4/C84 (2026-12-15)
  ggplot2::annotate("rect", xmin = rv5_band[1], xmax = rv5_band[2], ymin = -Inf, ymax = Inf, fill = "#efefef") +
  ggplot2::geom_vline(xintercept = cfg$harvest$shelling_ratio, colour = ink, linewidth = 0.3) +
  ggplot2::geom_errorbarh(ggplot2::aes(xmin = implied_low, xmax = implied_high), height = 0, colour = col[["blue"]], linewidth = 0.5) +
  ggplot2::geom_point(colour = col[["blue"]], size = 1.8) +
  ggplot2::scale_x_continuous(limits = c(0.2, 1), breaks = seq(0.2, 1, 0.2)) +
  ggplot2::labs(x = "Implied grain per kg of cob weight", y = NULL) +
  theme_pub() + ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
message("Fig S9 caption note: ", note_s9)   # units left out of the plot, for the caption
save_fig(gs9, "FigS9_implied_ratio_by_unit", w_mm = 120, h_mm = 55)

# ---- Supplementary tables workbook ----------------------------------------------
# Tables are keyed by the [[ST:key]] tags of the Nature Food source (drafts/src/NF_analysis_PFPN_Malawi.md).
# Their numbers come from params/supplement_numbering.csv, written by 08_build_docx.py in the order in which
# the manuscript first cites each table (2026-12-13). Sheets are named ST01, ST02, ... in that order.
rd <- function(f) readr::read_csv(f, show_col_types = FALSE)
# SR10: Fig 1b dumbbells for trials from 2010 on (tables from 03m; design in lib_fig_nf.R)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))
f1b10 <- tb("F1b_dumbbells_2010on.csv")
save_fig_nf(fig_dumbbell(f1b10, tag = "", detail = identical(cfg$fig1_main_crop_cut, "detail")) + ggplot2::theme(legend.position = "bottom", plot.tag = ggplot2::element_blank()),
            "SR10_dumbbells_trials_2010on", fig_dir, w_mm = 183, h_mm = 85, data = f1b10)
ma1c <- tb("MA1c_model_ae_fit.csv") |> dplyr::mutate(value = as.character(value))   # 03r fit table: split between the MA1 and CF1 sheets
if (!"causal forest" %in% ma1c$part) stop("MA1c_model_ae_fit.csv has no causal-forest rows (rerun 03r)", call. = FALSE)
tabs <- list(
  sources_region    = list(tb("T1_sources_region.csv"), "Table 1 by region: sources, plots, sites, trials and median N rate, yield and PFP-N with 95% CI, and IHS within 20 km of each source (03m)"),
  dumbbells_2010on  = list(tb("F1b_dumbbells_2010on.csv"), "Fig. 1b check: sources against IHS within 20 km, trials dated before 2010 and undated trials left out (03m)"),
  decision_log      = list(rd(p(cfg$paths$decisions, "pfpn_decision_log.csv")), "Owner's cleaning decisions, replayed by 02_build_sample.R (decisions/pfpn_decision_log.csv)"),
  sample_ladder     = list(tb("sample_ladder.csv"), "Plots, households and median PFP-N per source, wave and ladder rung (02)"),
  decision_effects  = list(tb("decision_effects.csv"), "Rows changed by each decision (02)"),
  carob_studies     = list(tb("T_carob_studies.csv"), "CAROB data sets (trials and surveys) used for Malawi maize, with data DOI, citation and original publication (03j; owner comment C18)"),
  wb_factors        = list(tb("S_wb_maize_factors.csv"), "World Bank kg per unit, shelled vs unshelled maize (03b)"),
  shelling_evidence = list(tb("RV5_shelling_eia_by_district.csv"), "Grain-to-cob ratio by district, EiA 2022/23 crop cuts, Malawi (03h; replaces the Zambian evidence, owner 2026-12-15)"),
  trend_models      = list(tb("H1_trend_models.csv"), "Wave levels and trends: PFP-N, yield, N rate; cross-sections and panel (03)"),
  wave_levels       = list(tb("H1_wave_levels.csv"), "Geometric means by wave, Malawi and regions (03)"),
  wave_contrasts    = list(tb("Fig2_wave_contrasts.csv"), "Numbers behind Fig. 3 (04)"),
  variance          = list(tb("H3_variance_decomposition.csv"), "Variance decomposition of log PFP-N (03; Fig. 5)"),
  ladder            = list(tb("ladder_trend_verdicts.csv"), "Trend per ladder rung and sensitivity (03; Fig. 6a)"),
  shelling_sens     = list(tb("S_shelling_sensitivity.csv"), "Trend per shelling ratio, full rebuild (03b; estimate and pct_per_decade are per decade: per year = estimate / 10)"),
  implied_ratio     = list(tb("S_unshelled_implied_ratio.csv"), "Survey-implied grain per World Bank cob weight, by unit (03b)"),
  sources           = list(tb("H4_pfp_by_source.csv"), "PFP-N by data source (03)"),
  stoten_points     = list(rd(p(cfg$paths$stoten_points)), "Points of Burke et al. 2022 STOTEN Fig. 2 as reported in its text (params/stoten2022_points.csv)"),
  stoten_loo        = list(tb("H4_stoten_slope_leave_one_out.csv"), "Slope of the published series, leave one out (03)"),
  # trial rows of H5 (older trial unit) left out: the trial AE of Fig. 8 is R5 (key trial_ae), task 9, 2026-12-19
  ae                = list(tb("H5_agronomic_efficiency.csv") |> dplyr::filter(!grepl("trials$", model)), "Approximate agronomic efficiency of N in the surveys, by wave and pooled (03; Fig. 8). Trial AE: see the trial_ae table (R5)"),
  # owner 2026-12-15: GAM (C40), GDD (C61) and pairs of weather indices (C63/C77) removed from the SI
  burke_threshold   = list(tb("B1_burke_type_threshold_sens.csv"), "Production-function AE and marginal product at the chosen soil-carbon threshold and at 10 and 20 g/kg (03g; owner comment C80)"),
  oxcart_options    = list(dplyr::bind_rows(tb("RV12_oxcart_options.csv"), tb("RV12_oxcart_counts.csv"), tb("RV12_oxcart_implied.csv")),
                           paste0("Unshelled ox-cart harvests: trends of PFP-N, yield and N rate by region under options D (", cfg$harvest$oxcart_grain_kg_per_cart,
                                  " kg grain per cart, main), A (World Bank factor), B (dropped), ", paste(unlist(cfg$harvest$oxcart_check_kg), collapse = " and "),
                                  " kg per cart; plots per wave and region; grain per cart implied by same-EA neighbours (03k; design D10)",
                                  if (identical(cfg$harvest$main_sample_oxcart, "drop")) ". Computed in the main analysis (all L4 plots): this run drops the ox-cart plots" else "")),
  # NF revision task 9 (2026-12-19): tables cited by the revised manuscript
  seed_drops        = list(tb("C0b_seed_drops.csv"), "Plots leaving the covariate-adjusted models, by wave: seed rate outside the plausible range (set to NA), seed quantity not convertible, other covariate missing (03c; design D12)"),
  ae_comparability  = list(tb("CMP1_balance.csv"), "Standardized mean differences between fertilized and unfertilized plots, raw, within EA, after matching and after entropy balancing, 2010-2019 and 2024 (03l; Supplementary love plot)"),
  ae_extended       = list(tb("CMP2_ae_extra_balance.csv"), "AE with seed rate, weeding, soil quality and erosion added to the balancing set, and with the current set on the same plots (03l)"),
  matched_counts    = list(tb("M1_matched_counts.csv"), "IHS plots and EAs within 20 km of each source's sites, same region, by wave (03m)"),
  trial_ae          = list(tb("R5_trial_ae_summary.csv"), "Trial agronomic efficiency: median over all trials with a zero-N control and bootstrap 95% CI, dated and undated trials, years covered (03e; Fig. 8)"),
  burke_type        = list(tb("B1_burke_type_ae.csv"), "Production-function AE and marginal product in the style of Burke et al. 2022 WD, with soil-carbon threshold (03g; SI robustness: left Fig. 8 in round 3, owner R3-5)"),
  maps_medians      = list(rd(p(cfg$paths$figures, "Fig2_descriptive_maps_medians.csv")), "National medians of N rate, yield and PFP-N by wave; plots and locations (04d; Fig. 2)"),
  ae_balance        = list(tb("H5_balance.csv"), "Covariate balance for AE (03)"),
  heaping           = list(tb("S_heaping.csv"), "Rounding of N and harvest quantities (03)"),
  harvest_units     = list(tb_base("harvest_units_by_wave.csv"), "Harvest units and conversion route by wave (01b)"),
  area_rules        = list(tb_base("area_rules_summary.csv"), "Plot-area rules: plots per rule (01)"),
  covariates        = list(tb("S_covariates_by_round.csv"), "Survey covariates by wave: season, planting, duration, seed, residue, tillage (01c)"),
  climate_location  = list(tb("S_climate_by_round.csv"), "Climate indices and growing degree days by wave, and how each plot was located (01d)"),
  climate_round     = list(tb("W0_index_round_means.csv"), "All 18 weather indices: mean by survey wave on the controlled sample (01d, 01f, 03d)"),
  index_selection   = list(tb("S_climate_index_selection.csv"), "Choice of the main climate index, fixed in advance: leave-one-season-out RMSE (01e)"),
  index_loso        = list(tb("W1_loso_all_indices.csv"), "All 18 indices: leave-one-wave-out prediction of log yield and log PFP-N (03d)"),
  ctrl_sample       = list(tb("C0_sample_controlled.csv"), "Plots per wave in the controlled models (03c)"),
  ctrl_trend        = list(tb("C1_controlled_trend.csv"), "Controlled trend: per-year trend and change 2010-2024, all estimators (03c)"),
  ctrl_waves        = list(tb("C2_wave_effects.csv"), "Wave effects relative to 2010, with and without controls (03c; numbers behind the Supplementary figure of the controlled trend)"),
  ctrl_covariates   = list(tb("C3_covariate_effects.csv"), "Coefficients of the controls in Model 1 (03c)"),
  ctrl_spatial      = list(tb("C4_spatial_parameters.csv"), "Spatial random field: range and SD, Model 1 (03c)"),
  ctrl_robust       = list(tb("C5_robustness_controlled.csv"), "Controlled per-year trend of PFP-N under robustness checks (03c; Fig. 4b)"),
  ctrl_svc          = list(tb("C6_svc_slope_summary.csv"), "Model 2: spatially varying trend, map summary (03c; Fig. 4a)"),
  weather_retest    = list(tb("W2_index_round_fe.csv"), "Each weather index with wave and district fixed effects: effect from the 10th to the 90th percentile, joint test (03d)"),
  weather_linear    = list(tb("W3_index_linear_time.csv"), "Each weather index with a linear time trend instead of wave effects: index effect and remaining trend (03d)"),
  weather_residuals = list(tb("W3_round_residuals.csv"), "Mean residual of each wave after the linear-time model, by index (03d)"),
  sdmtmb_weather    = list(tb("W4_sdmtmb_weather.csv"), "Leading weather indices in the spatial model, with wave effects or linear time (03d)"),
  rf                = list(tb("W5_rf_cv.csv"), "Spatial random forest: out-of-sample RMSE and R2, spatial-block and leave-one-wave-out validation (03d)"),
  rf_shap           = list(dplyr::bind_rows(tb("W5_rf_shap_importance.csv"), tb("W5_rf_shap_year.csv")),
                           "Random forest SHAP: mean |SHAP| per feature, and year vs weather contributions by round (03d)"),
  sample_overlap    = list(tb("R2_cs_panel_overlap.csv"), "Plots shared by the cross-sections and the panel, by wave (03e)"),
  medians           = list(tb("R1_medians_bootstrap.csv"), "Medians and geometric means with EA-bootstrap 95% CI; share of plots at the median (03e)"),
  unfert            = list(tb("R3_unfertilised_plots.csv"), "Unfertilised (N = 0) sole-maize plots: yields and management by wave (03e)"),
  pfp_by_n          = list(tb("R4_pfp_by_n_rate.csv"), "PFP-N by N-rate bin and source; trials at their tested rates (03e; Fig. 7b)"),
  trial_ae_season   = list(tb("R5_trial_ae_by_season.csv"), "Trial agronomic efficiency by season, El Nino vs other seasons (03e)"),
  ae_spatial        = list(tb("R6_ae_spatial_soil.csv"), "AE by matching under five spatial designs, with soil covariates (03e)"),
  ae_spatial_balance = list(tb("R6_ae_balance.csv"), "Covariate balance of the spatial AE designs (03e)"),
  # owner comments on draft 2026-12-14_09h (03h_review_checks.R)
  median_ci         = list(tb("RV1_median_ci_by_round.csv"), "National medians and geometric means of N rate, yield and PFP-N by wave, EA-bootstrap 95% CI (03h)"),
  svc_regions       = list(tb("RV3_svc_regions.csv"), "Mean local trend of PFP-N by region and differences between regions, 500 draws of the varying-slope model (03h)"),
  ladder_shapley    = list(dplyr::bind_rows(tb("RV4_ladder_shapley.csv"), tb("RV4_ladder_subsets.csv")),
                           "Robustness ladder in all orders: Shapley value and range of each decision, and trend for each of the 16 combinations (03h)"),
  shelling_eia      = list(tb("RV5_shelling_eia_malawi.csv"), "Grain-to-cob ratio, Excellence in Agronomy 2022 survey, Malawi (03h)"),
  stoten_zero       = list(tb("RV8_stoten_line_zero.csv"), "Straight line through the published series: year of zero response and value predicted for 2024 (03h)"),
  ae_drought        = list(tb("RV6_ae_drought.csv"), "Approximate AE in El Nino and other waves, and linear trend in AE (03h)"),
  pfp_windows       = list(dplyr::bind_rows(tb("RV7_pfp_windows.csv"), tb("R4_pfp_by_n_rate.csv") |> dplyr::filter(grepl("trial", kind))),
                           "PFP-N within +/-15% of each N rate (surveys, crop cuts) and trials at their tested rates (03h, 03e; Fig. 7b)"),
  # NF round 2 (2026-12-20, task 9): spatial random forest trend and AE, 2050 curves, AIDI crop cuts
  rf_trend          = list(dplyr::bind_rows(tb("C7_rf_trend.csv"), tb("C7b_rf_fit.csv") |> dplyr::mutate(value = as.character(value)),
                                            tb("C7c_rf_year_effects.csv")),
                           "Spatial random forest trend of PFP-N: SHAP-year slope (main, Fig. 4b) and prediction ratio (check), % per year, spatial-block bootstrap 95% CI; fit and settings; SHAP of survey year by wave (03o)"),
  rf_ae             = list(dplyr::bind_rows(tb("RF1_rf_ae.csv"), tb("RF1c_rf_ae_fit.csv") |> dplyr::mutate(wave = as.character(wave))),
                           "Spatial random forest AE-N by wave and pooled, kg/ha (main, Fig. 8) and log yield (check), spatial-block bootstrap 95% CI; plots used and dropped, fit (03p)"),
  rf_shap_n         = list(tb("RF2_shap_n.csv"), "SHAP value of the N rate in the forest of yield, by N-rate bin and wave: n, mean, 5th and 95th percentiles (blank when n < 5) (03p)"),
  curves_2050_shapes = list(dplyr::bind_rows(tb("RC5_curves_2050_shapes.csv"), tb("RC5b_scenarios_2050_shapes.csv"),
                                             tb("RC5c_shapes_2050_fit.csv") |> dplyr::rename(rc5c_part = part)),
                            "Yield against N rate today and in 2050, exponential form and spatial random forest, by area and scenario; scenario rain and dekadal CV; coefficients and settings (03q; Supplementary figure of the 2050 curves)"),
  aidi_filter       = list(tb("A1_aidi_filter.csv"), "AIDI 2023/24 crop cuts: rows read, left out and counted at each filtering step (01h)"),
  aidi_measured     = list(tb("A2_aidi_measured_check.csv"), "Crop-cut surveys by survey (EiA 2022/23, AIDI 2023/24, pooled): all yields, measured only, ratio-estimated only (03m)"),
  # NF round 4 task 3 (owner R4-8/R4-9, 2026-12-21): AIDI on the GPS area vs the reported area, and the GPS-trace checks (01h)
  aidi_area         = list(dplyr::bind_rows(tb("A2_aidi_area_sensitivity.csv") |> dplyr::mutate(part = "N rate, yield and PFP-N on each area", .before = 1),
                                            tb("A3_aidi_area_checks.csv") |> dplyr::mutate(part = "GPS-trace and area checks (counts)", .before = 1)),
                           "AIDI 2023/24 crop cuts with the N rate on the farmer-reported maize field size (main) and on the GPS-traced area: fields in the N window with yield > 0, median N rate, yield and PFP-N with 95% CI (cluster bootstrap over sites, as Table 1); checks of the GPS traces: GPS / reported area ratio outside the band of config aidi: area_ratio_band, self-crossing boundaries (sf::st_is_valid), points per trace, for all Malawi fields, the fields kept after the caps and the analysed fields (01h)"),
  # NF round 3 (2026-12-20, task 4): yield-model choice with out-of-fold bias (03f), spatial-model counterfactual and causal forest (03r)
  model_choice      = list(tb("RC1_model_choice.csv"),
                           "Yield-model choice: spatial-block CV RMSE (kg/ha, withheld plots of the fit sample) of M1 (baseline), M5 (random forest; no N slope, benchmark only when fit_sample = fertilised) and the counterfactual candidates (response: counterfactual_candidates: M2-M4, M6), all fitted on the fit sample (fit_sample: fertilised = fertilised plots in the N window only, 0N yield extrapolated; owner R4-2), failed blocks, out-of-fold bias at 0N (kg/ha, %), tie within pick_tol, rule, chosen model; tie-break target and the pick under each target; response-curve model (03f)"),
  oof_bias          = list(tb("RC6_oof_bias.csv"),
                           "Out-of-fold bias (mean predicted - observed, kg/ha and %) and RMSE of each yield model: 0N plots, 0N plots reweighted by entropy balancing to fertilised plots (pooled weights; ess), fertilised plots at observed N; pooled, by wave and by region; with fit_sample = fertilised the 0N rows are extrapolation biases of models that never saw a 0N plot (03f)"),
  model_ae          = list(dplyr::bind_rows(tb("MA1_model_ae.csv"),
                                            ma1c[ma1c$part != "causal forest", ]),
                           "Spatial-model counterfactual AE-N = [y(N) - y(0)]/N by wave and pooled: chosen model with 95% CI from parameter draws (main, Fig. 8) and the other candidates (sensitivity), all fitted on the fit sample (fit_sample; y(0) extrapolated below the lowest fitted N); settings, run times and AE diagnostics (03r)"),
  causal_forest     = list(dplyr::bind_rows(tb("CF1_causal_forest_ae.csv"), ma1c[ma1c$part == "causal forest", ]),
                           "Causal forest (grf): average partial effect of N (mean over fertilised plots of the local linear slope of yield on N given X; not [Y(N) - Y(0)]/N) by wave and pooled, SE and 95% CI; plots, clusters and calibration test (03r; Fig. 8)"),
  # NF round 5 (2026-12-24): level or slope of the response to N by soil and management class (03x), trials (03y), AE-N by class and trend with soil (03z), 0 N by source (03w)
  slope_level       = list(tb("RV18_slope_level_tests.csv"), "Does the class change the yield without N (level) or the response to N (slope)? Models A (one line), B (level) and C (level and slope): AIC, likelihood-ratio test of the slope (C vs B) and joint Wald test of the level at 0 N in C, per factor and form, plots with 0 N included; Holm correction over six factors (03x; Fig. 9)"),
  slope_level_est   = list(dplyr::bind_rows(tb("RV18b_slope_level_estimates.csv"), tb("RV18c_joint_model.csv") |> dplyr::mutate(model = "six factors together", form = "straight line")),
                           "Differences between classes in the yield at 0 N and in the response to N (model C), alone, within communities and with six factors together; 95% CI, and bootstrap CI over EAs where computed (03x; Fig. 9d)"),
  slope_level_wave  = list(tb("RV18e_by_wave.csv"), "The same differences per survey wave, for soil quality, erosion and seed rate (03x)"),
  slope_level_trials = list(tb("RV19_trials_slope_level.csv"), "Level and slope in the trials that cross a practice with N and keep a 0 N plot: tillage and mulch, Gliricidia intercrop, P supply (03y; Fig. 9e)"),
  ae_by_class       = list(tb("RV20_ae_by_class.csv"), "Approximate AE-N within each class of farmer-rated soil quality and erosion, regression and entropy balancing, waves pooled (03z; Fig. 8b)"),
  trend_soil        = list(tb("RV20b_trend_with_soil.csv"), "Main PFP-N trend model with and without farmer-rated soil quality and erosion, on the same plots (03z)"),
  zero_n_sources    = list(tb("RV17_zeroN_by_source.csv"), "Median yield on plots with 0 N by source against IHS plots with 0 N within 20 km of its sites; all 0 N plots and strict controls without P, manure or Gliricidia (03w)"),
  nue_probability   = list(tb("RV21_nue_probability.csv"), "Share of plots (%) at or above each value of PFP-N and AE-N, by source, and for the IHS by wave and region, with 95% CI (03za; owner 2026-12-24)"),
  subsidy_region    = list(dplyr::bind_rows(tb("RV22_subsidy_region.csv"), tb("RV22b_subsidy_district.csv") |> dplyr::transmute(wave, region = paste0(region, ": ", district_name), measure = "kg_hh", estimate = kg_hh, households)),
                           "Subsidised fertilizer by region and district and survey wave (03zb): % of farm households reached (reach_pct), kg of product (kg_hh) and of N (n_hh) per farm household, share of the national quantity (share_kg) and of farm households (share_hh), and their ratio; districts: kg_hh only"))
id_cols <- c("hhid", "plot_id", "case_id", "panel_case_id", "lat", "lon", "latitude", "longitude", "ea_id", "X", "Y")
for (nm in names(tabs)) if (any(names(tabs[[nm]][[1]]) %in% id_cols)) stop("table ", nm, " contains ID or GPS columns")
num <- rd(p("pfpn_manuscript", "params", "supplement_numbering.csv")) |> dplyr::filter(kind == "ST") |> dplyr::arrange(number)
miss_t <- setdiff(num$key, names(tabs)); extra_t <- setdiff(names(tabs), num$key)
if (length(miss_t) > 0) stop("cited in the manuscript but no table: ", paste(miss_t, collapse = ", "), call. = FALSE)
if (length(extra_t) > 0) say("tables not cited in the manuscript (left out of the workbook): ", paste(extra_t, collapse = ", "))
tabs <- stats::setNames(tabs[num$key], sprintf("ST%02d", num$number))
for (i in seq_along(tabs)) tabs[[i]][[2]] <- paste0("Supplementary Table ", num$number[i], " [", num$key[i], "]. ", tabs[[i]][[2]])
# writexl writes plain, valid sheets (openxlsx 4.2.9 left sheet links to a drawing it never wrote,
# which made Excel offer to repair the file)
readme <- tibble::tibble(
  sheet   = c("", "", "", "", names(tabs)),
  content = c("Supplementary Tables - maize partial factor productivity of nitrogen (PFP-N) in Malawi, IHS/IHPS 2010-2024",
              paste("Generated by pfpn_manuscript/scripts/05_supplement.R on", format(Sys.Date())),
              paste("Main assumption: unshelled maize = World Bank unshelled kg per unit x shelling ratio", cfg$harvest$shelling_ratio,
                    ";", oxcart_label(cfg)),
              "", vapply(tabs, `[[`, "", 2)))
out_x <- file.path(sup_dir, "Supplementary_Tables.xlsx")
writexl::write_xlsx(c(list(README = readme), lapply(tabs, `[[`, 1)), out_x, format_headers = TRUE)
say("written ", out_x, " (", length(tabs), " tables)")

# ------------------------------- END OF SCRIPT --------------------------------
