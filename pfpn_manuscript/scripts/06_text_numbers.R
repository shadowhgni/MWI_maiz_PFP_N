# ==============================================================================
# 06_text_numbers.R - every number quoted in the manuscripts, in one table
# ------------------------------------------------------------------------------
# What it does
#   1. Sample numbers from the plot file: plots, households, enumeration areas (EAs)
#      and districts in the main sample (L4) by design and wave; shares of unshelled
#      harvests, GPS-measured areas, hybrid seed and organic manure; rounding shares.
#   2. Result numbers read from the aggregate tables in pfpn_manuscript/tables/ (trends
#      under every ox-cart option and ladder rung, controlled models, weather re-test,
#      variance, agronomic efficiency, comparability check, sources and matched counts,
#      trials, published series, response curves). Added 2026-12-19 (NF revision task 9)
#      so that the text of the manuscript is never typed by hand: the Markdown sources
#      cite a number as {{name}} and 08_build_docx.py replaces it with the column `text`.
#   3. Round 3 (2026-12-20, task 4, section 14): yield-model choice (RC1, RC6: mc_* keys), spatial-model
#      counterfactual AE-N (MA1, MA1c: ma_*), causal forest (CF1: cf_*); Fig 1b per crop-cut survey (near_cc_*).
#      Round 4 (2026-12-21, task 2, owner R4-2): fit sample of the counterfactual models (mc_fit_sample, mc_n_fit,
#      ma_lowest_fit_n, mc_cv_r2_fert_*) and text claims that the 0N yield is extrapolated (0N plots never fitted).
#      Round 4 task 3 (2026-12-21, section 15; owner R4-3, R4-8, R4-9): AIDI on the GPS vs the reported area (A2_aidi_area_sensitivity:
#      ar_* keys), the GPS-trace checks (A3: a3_*), the per-wave response curves of every model (RC7: rc7_*), with their text claims.
#   Each row: name, value (plain, machine-readable), text (as printed: thousands
#   separator, Unicode minus, "+" where a sign matters), note (source table).
#   A table that is missing, or a row that is not found, stops the script (loud failure).
# Reads   pfpn_manuscript/params/config.yml, pfpn_manuscript/interim/analysis_plots.rds,
#         pfpn_manuscript/tables/*.csv (aggregates written by steps 03-04),
#         pfpn_manuscript/drafts/src/NF_analysis_PFPN_Malawi.md and _SI.md (only to check that they cite no internal report)
# Writes  pfpn_manuscript/tables/text_numbers.csv (aggregates only; no IDs, no coordinates)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/06_text_numbers.R")
#         e.g. "C:/Program Files/R/R-4.6.1/bin/Rscript.exe" pfpn_manuscript/scripts/06_text_numbers.R
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "tibble", "tidyr"))
#         base packages: stats, utils
#         the tables of steps 02-05 (run_all.R from 02 first)
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "tibble", "tidyr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
d   <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
l4  <- d |> dplyr::filter(L4)
out <- list()

# ---- formatting ---------------------------------------------------------------
# fm(): the number as printed in the manuscript. dec = decimals; sign = "+" for positive values
# (trends, differences); big = thousands separator. Negative numbers get the Unicode minus.
fm <- function(x, dec = 1, sign = FALSE, big = TRUE) {
  if (length(x) != 1 || is.na(x)) stop("fm(): expected one non-missing number, got ", paste(x, collapse = ","), call. = FALSE)
  r <- round(x, dec)
  if (r == 0) r <- 0                                   # no "-0.0"
  s <- formatC(abs(r), format = "f", digits = dec, big.mark = if (big) "," else "")
  if (r < 0) s <- paste0("\u2212", s) else if (sign && r > 0) s <- paste0("+", s)
  s
}
add <- function(name, value, note = "", text = as.character(value)) {
  if (any(vapply(out, function(o) o$name == name, logical(1)))) stop("duplicate text number: ", name, call. = FALSE)
  out[[length(out) + 1]] <<- tibble::tibble(name = name, value = as.character(value), text = text, note = note)
}
# addn(): a number with its printed form
addn <- function(name, x, dec = 1, sign = FALSE, big = TRUE, note = "") add(name, round(x, dec + 2), note, fm(x, dec, sign, big))
# addci(): estimate, lower and upper bound as name, name_lo, name_hi
addci <- function(name, est, lo, hi, dec = 2, sign = TRUE, note = "") {
  addn(name, est, dec, sign, note = note); addn(paste0(name, "_lo"), lo, dec, sign, note = note); addn(paste0(name, "_hi"), hi, dec, sign, note = note)
}
tb <- function(f) {
  fp <- p(cfg$paths$tables, f)
  if (!file.exists(fp)) stop("table missing: ", fp, " (run the step that writes it)", call. = FALSE)
  readr::read_csv(fp, show_col_types = FALSE)
}
one <- function(x, what) {   # exactly one row, or stop
  if (nrow(x) != 1) stop("expected one row for ", what, ", found ", nrow(x), call. = FALSE)
  x
}

# ---- 1. sample numbers from the plot file (as before 2026-12-19) --------------------------
add("plots_all_maize_with_harvest", nrow(d), "all LSMS/IHPS maize plots with a harvest, 10 sources", fm(nrow(d), 0))
for (r in paste0("L", 1:5)) add(paste0("plots_", r), sum(d[[r]], na.rm = TRUE), "", fm(sum(d[[r]], na.rm = TRUE), 0))
for (des in c(FALSE, TRUE)) {
  s <- l4 |> dplyr::filter(panel == des); lab <- if (des) "panel" else "cs"
  add(paste0("L4_plots_", lab), nrow(s), "", fm(nrow(s), 0))
  add(paste0("L4_households_", lab), dplyr::n_distinct(paste(s$source, s$hhid)), "", fm(dplyr::n_distinct(paste(s$source, s$hhid)), 0))
  add(paste0("L4_eas_", lab), dplyr::n_distinct(paste(s$wave, s$ea_id)), "", fm(dplyr::n_distinct(paste(s$wave, s$ea_id)), 0))
  add(paste0("L4_districts_", lab), dplyr::n_distinct(s$adm2))
  if (des) {
    add("L4_panel_lineages", dplyr::n_distinct(s$panel_case_id), "IHPS household lineages (2010 case_id)", fm(dplyr::n_distinct(s$panel_case_id), 0))
    add("L4_panel_plots_with_weight", sum(!is.na(s$w_panel)), "", fm(sum(!is.na(s$w_panel)), 0))
    add("L4_panel_plots_no_weight", sum(is.na(s$w_panel)), "IHPS plots without a panel weight (2024)", fm(sum(is.na(s$w_panel)), 0))
  }
  for (w in sort(unique(s$wave))) {
    sw <- s |> dplyr::filter(wave == w)
    add(paste0("L4_plots_", lab, "_", w), nrow(sw), "", fm(nrow(sw), 0))
    add(paste0("L4_unshelled_pct_", lab, "_", w), round(100 * mean(sw$flag_unshelled), 1), "", fm(100 * mean(sw$flag_unshelled), 0))
    add(paste0("L4_oxcart_unshelled_pct_", lab, "_", w), round(100 * mean(sw$flag_unshelled & sw$unit_group == "ox-cart"), 1))
  }
}
add("L4_unshelled_pct_all", round(100 * mean(l4$flag_unshelled), 1), "", fm(100 * mean(l4$flag_unshelled), 0))
add("L4_unshelled_oxcart_share_of_unshelled_pct", round(100 * mean(l4$unit_group[l4$flag_unshelled] == "ox-cart"), 1), "",
    fm(100 * mean(l4$unit_group[l4$flag_unshelled] == "ox-cart"), 0))
add("L4_gps_area_pct", round(100 * mean(!is.na(l4$area_gps_ha)), 1), "plots with a GPS area")
add("L4_hybrid_pct", round(100 * mean(l4$hybrid), 1)); add("L4_manure_pct", round(100 * mean(l4$OM_used %in% TRUE), 1))
add("L4_median_N_rate", round(stats::median(l4$N_rate), 1), "kg N per ha")
add("L4_median_yield", round(stats::median(l4$yield)), "kg per ha")
add("L4_median_pfp", round(stats::median(l4$pfp), 1), "kg grain per kg N")
add("L4_median_area_ha", round(stats::median(l4$area_ha), 2))
add("L4_N_multiple_11.5_pct", round(100 * mean(abs(l4$N_kg / 11.5 - round(l4$N_kg / 11.5)) < 1e-6), 1), "N kg exact multiple of 11.5",
    fm(100 * mean(abs(l4$N_kg / 11.5 - round(l4$N_kg / 11.5)) < 1e-6), 0))
add("L4_harvest_multiple_50_pct", round(100 * mean(abs(l4$harvest_kg / 50 - round(l4$harvest_kg / 50)) < 1e-6), 1), "harvest kg exact multiple of 50 (after conversion)")
# ox-cart harvests converted at 200 kg are multiples of 50 kg by construction: rounding is also given without them
nox <- l4 |> dplyr::filter(!ox)
add("L4_harvest_multiple_50_pct_not_oxcart", round(100 * mean(abs(nox$harvest_kg / 50 - round(nox$harvest_kg / 50)) < 1e-6), 1),
    "harvest kg exact multiple of 50, plots not converted from unshelled ox-carts", fm(100 * mean(abs(nox$harvest_kg / 50 - round(nox$harvest_kg / 50)) < 1e-6), 0))
add("L4_oxcart_unshelled_plots", sum(l4$ox), "L4 plots (cs + panel) with an unshelled ox-cart harvest", fm(sum(l4$ox), 0))
add("shelling_ratio_main", cfg$harvest$shelling_ratio)
add("oxcart_grain_kg_main", cfg$harvest$oxcart_grain_kg_per_cart, "config harvest: oxcart_grain_kg_per_cart (D10)")
add("oxcart_check_kg_low", cfg$harvest$oxcart_check_kg[1]); add("oxcart_check_kg_high", cfg$harvest$oxcart_check_kg[2])
add("seed_rate_min", cfg$covariates$seed_rate_flag_kg_ha[1]); add("seed_rate_max", cfg$covariates$seed_rate_flag_kg_ha[2])
add("match_radius_km", cfg$match_radius_km); add("fig1_hex_km", cfg$fig1_hex_km); add("fig1_hex_min_eas", cfg$fig1_hex_min_eas)
add("trial_year_min_n", cfg$trial_year_min_n); add("trial_year_bin_width", cfg$trial_year_bin_width)
add("waves", paste(sort(unique(l4$wave)), collapse = ", "))
# map scale bar breaks (config fig_scalebar_km), printed "0, 20, 50 and 100"
sbk <- as.numeric(unlist(cfg$fig_scalebar_km)); if (length(sbk) < 2) stop("config fig_scalebar_km needs at least two breaks", call. = FALSE)
add("fig_scalebar_km", paste(sbk, collapse = ";"), "config fig_scalebar_km", paste0(paste(utils::head(sbk, -1), collapse = ", "), " and ", utils::tail(sbk, 1)))
# S5 shelling ratios, printed "0.60, 0.85 and 1.00" (fix round 1, F4)
sr <- formatC(sort(as.numeric(cfg$harvest$shelling_ratio_robust)), format = "f", digits = 2)
if (length(sr) < 2) stop("config harvest: shelling_ratio_robust needs at least two ratios", call. = FALSE)
add("shelling_ratios_s5", paste(cfg$harvest$shelling_ratio_robust, collapse = ";"), "config harvest: shelling_ratio_robust (S5)",
    paste0(paste(utils::head(sr, -1), collapse = ", "), " and ", utils::tail(sr, 1)))
# counts behind the conversion and plot-area Methods (03n, C0c_conversion_counts; fix round 1, F4)
cc <- tb("C0c_conversion_counts.csv")
for (nm in c("wb_maize_combos", "wb_combos_all_regions", "wb_combos_differ", "wb_combos_missing_region", "wb_fallback_records_L4", "multi_record_plots_L4"))
  addn(nm, one(cc |> dplyr::filter(name == nm, is.na(wave)), nm)$value, 0, note = paste("C0c_conversion_counts:", nm))
for (w in c(2010, 2019)) addn(paste0("multi_record_plots_L4_", w), sum(cc$value[cc$name == "multi_record_plots_L4" & cc$wave %in% w]), 0, note = "C0c by wave")
if (is.null(cfg$harvest$oxcart_grain_kg_per_cart) || is.null(cfg$covariates$seed_rate_flag_kg_ha) || is.null(cfg$match_radius_km))
  stop("config key missing (harvest:oxcart_grain_kg_per_cart, covariates:seed_rate_flag_kg_ha or match_radius_km)", call. = FALSE)

# ---- 2. sample overlap, medians -------------------------------------------------------------
ov <- tb("R2_cs_panel_overlap.csv")
add("L4_overlap_2013", sum(ov$L4_plots_identical), "R2: 2013 panel plots that are cross-section records", fm(sum(ov$L4_plots_identical), 0))
n_unique <- sum(!l4$panel) + sum(l4$panel) - sum(ov$L4_plots_identical)
add("L4_plots_unique", n_unique, "cross-section + panel L4 plots, 2013 duplicates counted once", fm(n_unique, 0))
r1 <- tb("R1_medians_bootstrap.csv") |> dplyr::filter(grepl("^unique", sample))
if (r1$plots[1] != n_unique) stop("R1 unique plots (", r1$plots[1], ") differ from the plot file (", n_unique, ")", call. = FALSE)
g <- function(v) one(r1 |> dplyr::filter(variable == v), paste("R1", v))
addn("med_pfp", g("pfp")$median, 1, note = "R1 unique plots"); addn("med_yield", g("yield")$median, 0, note = "R1")
addn("med_N", g("N_rate")$median, 1, note = "R1"); addn("med_area", g("area_ha")$median, 2, note = "R1")
addci("gm_pfp", g("pfp")$gmean, g("pfp")$gmean_ci_low, g("pfp")$gmean_ci_high, 1, FALSE, "R1 geometric mean, EA bootstrap")
rv1 <- tb("RV1_median_ci_by_round.csv")
for (w in c(2010, 2016, 2019, 2024)) {
  addn(paste0("map_med_N_", w), one(rv1 |> dplyr::filter(wave == w, grepl("^N rate", variable)), "RV1 N")$median, 1, note = "RV1")
  addn(paste0("map_med_yield_", w), one(rv1 |> dplyr::filter(wave == w, grepl("^yield", variable)), "RV1 yield")$median, 0, note = "RV1")
}
mm <- readr::read_csv(p(cfg$paths$figures, "Fig2_descriptive_maps_medians.csv"), show_col_types = FALSE)
for (w in mm$wave) add(paste0("map_units_", w), mm$units[mm$wave == w], "Fig 2 locations (EAs; 2024 districts)")

# ---- 3. trends: ladder rungs, checks, ox-cart options -----------------------------------------
lad <- tb("ladder_trend_verdicts.csv")
key_of <- function(m) dplyr::case_when(
  grepl("^L[1-5] ", m) ~ substr(m, 1, 2), grepl("^S5 shelling ratio 0.60", m) ~ "S5_060", grepl("^S5 shelling ratio 0.85", m) ~ "S5_085",
  grepl("^S5 shelling ratio 1.00", m) ~ "S5_100", grepl("^S[1-8] ", m) ~ substr(m, 1, 2), grepl("^A World Bank", m) ~ "A",
  grepl("^150 kg", m) ~ "ox150", grepl("^250 kg", m) ~ "ox250", TRUE ~ NA_character_)
lad$key <- key_of(lad$model)
if (any(is.na(lad$key))) stop("ladder rows without a key: ", paste(unique(lad$model[is.na(lad$key)]), collapse = "; "), call. = FALSE)
for (k in unique(lad$key)) {
  cs <- one(lad |> dplyr::filter(key == k, weighted, design == "cross-sections"), paste("ladder", k))
  addci(paste0("tr_", k), cs$pct_per_year, cs$pct_low, cs$pct_high, note = paste("ladder_trend_verdicts, weighted cross-sections:", cs$model))
  add(paste0("tr_", k, "_plots"), cs$plots_used, "ladder plots", fm(cs$plots_used, 0))
  pn <- lad |> dplyr::filter(key == k, weighted, design == "panel, household FE")
  if (nrow(pn) == 1) addci(paste0("trp_", k), pn$pct_per_year, pn$pct_low, pn$pct_high, note = "ladder, panel household FE, weighted")
}
uw <- one(lad |> dplyr::filter(key == "L4", !weighted, design == "cross-sections"), "L4 unweighted")
addci("tr_L4_unweighted", uw$pct_per_year, uw$pct_low, uw$pct_high, note = "ladder L4 unweighted")
# ox-cart options by region (RV12): D main, A, B, 150, 250
oxo <- tb("RV12_oxcart_options.csv")
okey <- c("D main" = "D", "A World" = "A", "B unshelled" = "B", "150 kg" = "ox150", "250 kg" = "ox250")
for (o in names(okey)) for (rg in c("Malawi", "North", "Central", "South")) for (oc in c("PFP-N", "yield", "N rate")) {
  x <- one(oxo |> dplyr::filter(startsWith(option, o), region == rg, outcome == oc), paste("RV12", o, rg, oc))
  addci(paste0("reg_", okey[[o]], "_", rg, "_", gsub("[- ]", "", oc)), x$pct, x$pct_low, x$pct_high, note = paste("RV12_oxcart_options:", x$option))
}
# survey-weighted trends of yield and N rate, and panel FE (H1)
h1 <- tb("H1_trend_models.csv") |> dplyr::filter(!is.na(pct_per_year))
for (oc in c("PFP-N", "Yield", "N rate")) for (m in c("lin_w", "fe_w")) {
  x <- one(h1 |> dplyr::filter(model == m, outcome == oc), paste("H1", m, oc))
  addci(paste0("h1_", m, "_", gsub("[- ]", "", oc)), x$pct_per_year, x$pct_low, x$pct_high, note = "H1_trend_models")
  add(paste0("h1_", m, "_", gsub("[- ]", "", oc), "_p"), signif(x$p, 2), "H1 P value", formatC(x$p, format = "f", digits = 2))
}
add("h1_fe_w_plots", one(h1 |> dplyr::filter(model == "fe_w", outcome == "PFP-N"), "fe n")$n, "H1 panel FE plots (households in 2+ waves)",
    fm(one(h1 |> dplyr::filter(model == "fe_w", outcome == "PFP-N"), "fe n")$n, 0))
# wave geometric means (Fig2_wave_contrasts = numbers behind Fig 3 of the old draft; survey-weighted)
wc <- tb("Fig2_wave_contrasts.csv")
for (i in seq_len(nrow(wc))) {
  ar <- if (wc$design[i] == "IHPS panel") "panel" else wc$area[i]
  addn(paste0("gm_", ar, "_", wc$wave[i]), wc$gm[i], 1, note = "Fig2_wave_contrasts, survey-weighted geometric mean PFP-N")
}

# ---- 4. ox-cart evidence (RV12, S_wb, S_unshelled_implied_ratio) -----------------------------
imp <- tb("RV12_oxcart_implied.csv")
for (rg in imp$region) { x <- imp[imp$region == rg, ]; addci(paste0("cart_", rg), x$grain_per_cart_kg, x$ci_low, x$ci_high, 0, FALSE, "RV12_oxcart_implied (kg grain per cart)") }
cnt <- tb("RV12_oxcart_counts.csv")
for (w in c(2010, 2013, 2024)) addn(paste0("oxshare_Central_", w), 100 * one(cnt |> dplyr::filter(wave == w, region == "Central"), "RV12 counts")$share_oxcart, 0, note = "RV12_oxcart_counts, % of Central plots")
wb <- one(tb("S_wb_maize_factors.csv") |> dplyr::filter(unit_name == "OX-CART"), "WB ox-cart")
addn("wb_cart_unshelled_max", wb$kg_max_unshelled, 0, note = "S_wb_maize_factors (Central)"); addn("wb_cart_unshelled_min", wb$kg_min_unshelled, 0, note = "S_wb (North/South)")
addn("wb_cart_shelled", wb$kg_median_shelled, 0, note = "S_wb, shelled grain, every region")
addn("wb_cart_grain_central", wb$kg_max_unshelled * cfg$harvest$shelling_ratio, 0, note = "S_wb Central unshelled cart x shelling ratio (option A)")
addn("wb_cart_grain_ns", wb$kg_min_unshelled * cfg$harvest$shelling_ratio, 0, note = "S_wb North/South unshelled cart x shelling ratio (option A)")
ir <- tb("S_unshelled_implied_ratio.csv")
ir_units <- c("all units", "ox-cart", "50 kg bag")
if (identical(cfg$harvest$main_sample_oxcart, "drop") && !"ox-cart" %in% ir$unshelled_unit) {
  # variant without the ox-cart plots (e.g. nooxcart): 03b has no ox-cart row, so implied_oxcart* / extra_oxcart* are not
  # written (the text of a variant must not cite them); logged, not silent (round 2 task 8)
  ir_units <- setdiff(ir_units, "ox-cart")
  msg <- "S_unshelled_implied_ratio has no ox-cart row (ox-cart plots dropped in this run): keys implied_oxcart*, extra_oxcart* not written"
  message("NOTE: ", msg)
  ef <- p("logs", "errors.csv")
  utils::write.table(data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = "implied_ratio", unit = "ox-cart",
                                file = "06_text_numbers.R", error = msg),
                     ef, sep = ",", row.names = FALSE, col.names = !file.exists(ef), append = file.exists(ef))
}
for (u in ir_units) { x <- one(ir |> dplyr::filter(unshelled_unit == u), u)
  addci(paste0("implied_", gsub("[^a-z0-9]", "", u)), x$implied_grain_per_wb_cob, x$implied_low, x$implied_high, 2, FALSE, "S_unshelled_implied_ratio (main sample)")
  addci(paste0("extra_", gsub("[^a-z0-9]", "", u)), x$extra_factor, x$extra_low, x$extra_high, 2, FALSE, "S_unshelled_implied_ratio: yield of unshelled plots / same-EA neighbours") }
ss <- tb("S_shelling_sensitivity.csv") |> dplyr::filter(weighted, design == "cross-sections")
for (smp in c("all L4 plots", "unshelled ox-cart harvests dropped")) {
  x <- ss |> dplyr::filter(sample == smp); k <- if (smp == "all L4 plots") "all" else "nooxcart"
  addn(paste0("shell_", k, "_min"), min(x$pct_per_decade) / 10, 2, TRUE, note = "S_shelling_sensitivity, % per year (per decade / 10), weighted cross-sections")
  addn(paste0("shell_", k, "_max"), max(x$pct_per_decade) / 10, 2, TRUE, note = "S_shelling_sensitivity")
  add(paste0("shell_", k, "_any_ci_excludes0"), any(x$pct_low > 0 | x$pct_high < 0), "S_shelling_sensitivity")
}
sp <- tb("S_shelling_sensitivity.csv") |> dplyr::filter(design != "cross-sections")
add("shell_panel_any_ci_excludes0", any(sp$pct_low > 0 | sp$pct_high < 0), "S_shelling_sensitivity, panel rows")
sh <- tb("RV5_shelling_eia_malawi.csv")
add("eia_shell_used", sh$samples[1] - sh$samples_ratio_above_1_dropped[1], "RV5 samples kept (ratio <= 1)")
add("eia_shell_dropped", sh$samples_ratio_above_1_dropped[1], "RV5 samples with ratio > 1")
add("eia_shell_samples", sh$samples[1], "RV5", fm(sh$samples[1], 0)); add("eia_shell_farms", sh$farms[1], "RV5")
addci("eia_shell_median", sh$median[1], sh$median_low[1], sh$median_high[1], 2, FALSE, "RV5 median, 95% CI"); addn("eia_shell_q25", sh$q25[1], 2, note = "RV5"); addn("eia_shell_q75", sh$q75[1], 2, note = "RV5")

# ---- 5. covariate-adjusted models (C0, C0b, C1, C3, C4, C5) -----------------------------------
sd <- tb("C0b_seed_drops.csv")
for (i in seq_len(nrow(sd))) {
  add(paste0("seed_drop_range_", sd$wave[i]), sd$dropped_seed_out_of_range[i], "C0b: seed rate outside [5,100] kg/ha set to NA")
  add(paste0("seed_drop_unknown_", sd$wave[i]), sd$dropped_unknown_seed[i], "C0b: seed rate not convertible / missing")
}
add("seed_drop_range_total", sum(sd$dropped_seed_out_of_range), "C0b", fm(sum(sd$dropped_seed_out_of_range), 0))
add("seed_drop_unknown_total", sum(sd$dropped_unknown_seed), "C0b", fm(sum(sd$dropped_unknown_seed), 0))
add("seed_drop_other_total", sum(sd$dropped_other_controls), "C0b: other tier-1 controls missing", fm(sum(sd$dropped_other_controls), 0))
add("seed_drop_any_total", sum(sd$dropped_any), "C0b", fm(sum(sd$dropped_any), 0))
add("ctrl_plots", sum(sd$tier1_plots), "C0b tier-1 plots", fm(sum(sd$tier1_plots), 0))
c1 <- tb("C1_controlled_trend.csv")
gc1 <- function(oc, ctl, mod, q) one(c1 |> dplyr::filter(outcome == oc, controls == ctl, model == mod, quantity == q), paste("C1", oc, ctl, mod, q))
M1 <- "Model 1 sdmTMB, spatial field"
for (oc in c("PFP-N", "Yield", "N rate")) for (ctl in c("uncontrolled", "tier 1")) {
  k <- paste0("ctrl_", gsub("[- ]", "", oc), "_", if (ctl == "tier 1") "t1" else "unc")
  x <- gc1(oc, ctl, M1, "per-year trend"); addci(k, x$pct, x$pct_low, x$pct_high, note = "C1 sdmTMB per-year trend")
  x <- gc1(oc, ctl, M1, "change 2010 to 2024"); addci(paste0(k, "_chg"), x$pct, x$pct_low, x$pct_high, 1, note = "C1 change 2010-2024 (%)")
}
add("ctrl_plots_c1", gc1("PFP-N", "tier 1", M1, "per-year trend")$plots, "C1 plots", fm(gc1("PFP-N", "tier 1", M1, "per-year trend")$plots, 0))
x <- gc1("PFP-N", "tier 1 without log_seed (same plots)", M1, "per-year trend"); addci("ctrl_PFPN_t1_noseed", x$pct, x$pct_low, x$pct_high, note = "C1")
x <- gc1("PFP-N", "tier 2 (2013-2024 rounds)", M1, "per-year trend"); addci("ctrl_PFPN_t2", x$pct, x$pct_low, x$pct_high, note = "C1 tier 2, 2013-2024")
add("ctrl_plots_t2", x$plots, "C1 tier 2 plots", fm(x$plots, 0))
x <- gc1("PFP-N", "uncontrolled (2013-2024 rounds)", M1, "per-year trend"); addci("ctrl_PFPN_unc_1324", x$pct, x$pct_low, x$pct_high, note = "C1")
x <- gc1("PFP-N", "tier 1 (2010-2019 rounds, EA located)", "Model 1 sdmTMB, spatial field on EA coordinates", "per-year trend")
addci("ctrl_PFPN_t1_EAfield", x$pct, x$pct_low, x$pct_high, note = "C1 EA field 2010-2019"); add("ctrl_plots_EA", x$plots, "C1", fm(x$plots, 0))
x <- gc1("PFP-N", "tier 1 (2010-2019 rounds, EA located)", "Model 1 sdmTMB, spatial field on district locations", "per-year trend")
addci("ctrl_PFPN_t1_districtfield", x$pct, x$pct_low, x$pct_high, note = "C1 district field, same plots")
x <- gc1("PFP-N", "tier 1", "Model 2 sdmTMB, spatially varying slope", "per-year trend (mean of local slopes)")
addci("ctrl_PFPN_svc_mean", x$pct, x$pct_low, x$pct_high, note = "C1 Model 2 mean of local slopes")
x <- gc1("PFP-N", "tier 1", "fixest panel, household fixed effects (continuous year)", "per-year trend")
addci("ctrl_PFPN_panel_t1", x$pct, x$pct_low, x$pct_high, note = "C1 fixest panel, tier 1"); add("ctrl_plots_panel", x$plots, "C1", fm(x$plots, 0))
x <- gc1("PFP-N", "tier 1", "fixest, no district effects", "per-year trend"); addci("ctrl_PFPN_t1_nodistrict", x$pct, x$pct_low, x$pct_high, note = "C1")
# range over all tier-1 estimators of the PFP-N per-year trend (Fig 4b, estimators)
est <- c1 |> dplyr::filter(outcome == "PFP-N", quantity %in% c("per-year trend"), controls == "tier 1")
addn("ctrl_est_min", min(est$pct), 2, TRUE, note = "C1 tier-1 PFP-N estimators, min"); addn("ctrl_est_max", max(est$pct), 2, TRUE, note = "C1 max")
c5 <- tb("C5_robustness_controlled.csv") |> dplyr::filter(controls == "tier 1")
addn("check_min", min(c5$pct), 2, TRUE, note = "C5 tier-1 checks, min"); addn("check_max", max(c5$pct), 2, TRUE, note = "C5 max")
add("check_n", nrow(c5), "C5 tier-1 checks"); add("check_n_excl0", sum(c5$verdict != "no significant trend"), "C5 checks whose CI excludes 0")
add("check_excl0_names", paste(c5$check[c5$verdict != "no significant trend"], collapse = "; "), "C5")
c3 <- tb("C3_covariate_effects.csv")
pc <- function(term, fit = "log_pfp tier 1") one(c3 |> dplyr::filter(.data$term == !!term, .data$fit == !!fit), paste("C3", term, fit))
for (tm in c("OM_usedTRUE", "plant_periodb_Nov", "plant_periodc_Dec", "plant_periodd_Jan", "plant_periode_Feb_or_later", "seedOPV", "seedhybrid", "log_seed")) {
  x <- pc(tm); k <- paste0("cov_", gsub("[^A-Za-z]", "", sub("plant_period.", "", tm)))
  dec <- if (tm %in% c("seedOPV", "seedhybrid", "log_seed")) 1 else 0
  addci(k, 100 * (exp(x$estimate) - 1), 100 * (exp(x$conf.low) - 1), 100 * (exp(x$conf.high) - 1), dec, FALSE, "C3 log_pfp tier 1, % (exp(b)-1)")
}
x <- pc("seedhybrid", "log_yield tier 1"); addn("cov_hybrid_yield", 100 * (exp(x$estimate) - 1), 0, note = "C3 log_yield")
x <- pc("seedhybrid", "log_nrate tier 1"); addn("cov_hybrid_nrate", 100 * (exp(x$estimate) - 1), 0, note = "C3 log_nrate")
addn("cov_logseed_b", pc("log_seed")$estimate, 3, note = "C3 elasticity of PFP-N to seed rate")
x <- pc("log_seed", "log_yield tier 1"); addn("cov_logseed_yield_b", x$estimate, 2, note = "C3 elasticity of yield to seed rate")
x <- pc("log_seed", "log_nrate tier 1"); addn("cov_logseed_nrate_b", x$estimate, 2, note = "C3 elasticity of N rate to seed rate")
for (tm in c("weedings", "weeks_first_weeding")) { x <- pc(tm, "log_pfp tier 2 (2013-2024 rounds)")
  addci(paste0("cov_", gsub("_", "", tm)), 100 * (exp(x$estimate) - 1), 100 * (exp(x$conf.low) - 1), 100 * (exp(x$conf.high) - 1), 1, TRUE, "C3 tier 2, % per unit") }
c4 <- tb("C4_spatial_parameters.csv") |> dplyr::filter(fit == "log_pfp tier 1")
x <- one(c4 |> dplyr::filter(term == "range"), "range"); addci("range_km", x$estimate, x$conf.low, x$conf.high, 0, FALSE, "C4 range (km)")
addn("field_sd", one(c4 |> dplyr::filter(term == "sigma_O"), "sigma")$estimate, 2, note = "C4 sigma_O")

# ---- 6. spatially varying trend (RV3, C6) and variance (H3) ---------------------------------------
rv3 <- tb("RV3_svc_regions.csv")
for (rg in c("Central", "North", "South")) { x <- one(rv3 |> dplyr::filter(quantity == paste0("mean local slope, ", rg)), rg)
  addci(paste0("svc_", rg), x$pct_year, x$low, x$high, 1, note = "RV3"); addn(paste0("svc_", rg, "_share_decl"), 100 * x$share_cells_decline, 0, note = "RV3 % of cells with 95% interval < 0") }
for (q in c("Central minus North", "Central minus South", "North minus South")) { x <- one(rv3 |> dplyr::filter(quantity == paste0("difference, ", q)), q)
  addci(paste0("svc_diff_", gsub(" minus ", "_", q)), x$pct_year, x$low, x$high, 1, note = "RV3 difference, percentage points per year") }
x <- one(rv3 |> dplyr::filter(quantity == "all cells"), "all cells")
addn("svc_all_share_decl", 100 * x$share_cells_decline, 0, note = "RV3"); addn("svc_all_share_incr", 100 * x$share_cells_increase, 1, note = "RV3")
h3 <- tb("H3_variance_decomposition.csv") |> dplyr::filter(sample == "cross-sections, main sample (L4)")
for (lv in h3$level) addn(paste0("var_", gsub("[^A-Za-z]", "", lv)), one(h3 |> dplyr::filter(level == lv), lv)$share_pct, 1, note = "H3 share %")
# local vs regional/temporal share of Fig. 5 (owner 2026-12-22): within EA = household + plot; between = district + wave
stopifnot(setequal(h3$level, c("Household", "Enumeration area", "District", "Wave", "Plot (residual)")))
addn("var_within_ea", sum(h3$share_pct[h3$level %in% c("Household", "Plot (residual)")]), 1, note = "H3 share % households + plots (within EAs)")
addn("var_district_wave", sum(h3$share_pct[h3$level %in% c("District", "Wave")]), 1, note = "H3 share % districts + waves")

# ---- 7. ladder in all orders (RV4) ---------------------------------------------------------------
rv4 <- tb("RV4_ladder_shapley.csv")
for (a in rv4$added) { x <- rv4[rv4$added == a, ]
  addn(paste0("shap_", a), x$shapley_pct_points, 2, TRUE, note = paste("RV4 Shapley:", x$decision))
  addn(paste0("shap_", a, "_min"), x$min_effect, 2, TRUE, note = "RV4"); addn(paste0("shap_", a, "_max"), x$max_effect, 2, TRUE, note = "RV4") }

# ---- 8. weather re-test, random forest (W1-W5) -----------------------------------------------------
w2 <- tb("W2_index_round_fe.csv") |> dplyr::filter(outcome == "PFP-N")
for (ix in c("dekcv_DJFM", "dekcv_JFM", "spei_JFM", "ai_JFM")) { x <- one(w2 |> dplyr::filter(index == ix), ix)
  addci(paste0("wfe_", ix), x$eff_pct, x$eff_low, x$eff_high, 1, FALSE, "W2 wave + district FE, 10th to 90th percentile (%)") }
add("wfe_n_excl0", sum(w2$eff_low > 0 | w2$eff_high < 0), "W2 indices whose 10-90 effect CI excludes 0")
w3 <- tb("W3_index_linear_time.csv") |> dplyr::filter(outcome == "PFP-N")
x <- one(w3 |> dplyr::filter(index == "none"), "W3 none"); addci("wlin_trend_none", x$trend_pct, x$trend_low, x$trend_high, note = "W3 linear time, no index")
wi <- w3 |> dplyr::filter(index != "none")
addn("wlin_trend_min", min(wi$trend_pct), 2, TRUE, note = "W3 trend with one index, min"); addn("wlin_trend_max", max(wi$trend_pct), 2, TRUE, note = "W3 max")
add("wlin_n_excl0", sum(wi$eff_low > 0 | wi$eff_high < 0), "W3 indices with 10-90 effect CI excluding 0"); add("wlin_n", nrow(wi), "W3")
add("wlin_trend_n_excl0", sum(wi$trend_low > 0 | wi$trend_high < 0), "W3 indices with which the trend CI excludes 0")
x <- one(wi |> dplyr::filter(index == "ai_NDJFMA"), "ai_NDJFMA"); addci("wlin_ai_NDJFMA", x$eff_pct, x$eff_low, x$eff_high, 0, FALSE, "W3 aridity Nov-Apr effect")
x <- one(wi |> dplyr::filter(index == "spei_JFM"), "spei_JFM"); addci("wlin_spei_JFM", x$eff_pct, x$eff_low, x$eff_high, 0, FALSE, "W3 SPEI Jan-Mar effect")
w3r <- tb("W3_round_residuals.csv") |> dplyr::filter(outcome == "PFP-N")
x <- one(w3r |> dplyr::filter(index == "none"), "resid none")
for (w in c(2010, 2013, 2016, 2019, 2024)) addn(paste0("wres_", w), x[[paste0("resid_", w)]], 0, TRUE, note = "W3 residual of the wave after linear time, %")
bi <- w3r |> dplyr::filter(index != "none") |> dplyr::slice_max(resid_2016, n = 1, with_ties = FALSE)
addn("wres_2016_best", bi$resid_2016, 0, TRUE, note = paste("W3: best single index for 2016:", bi$index)); add("wres_2016_best_index", bi$index, "W3")
w1 <- tb("W1_loso_all_indices.csv") |> dplyr::filter(outcome == "PFP-N")
addn("loso_gain_max", max(w1$rmse_gain_pct), 1, note = "W1 best gain in RMSE (%) over no weather")
w5 <- tb("W5_rf_cv.csv"); gr <- function(cv) one(w5 |> dplyr::filter(outcome == "PFP-N", features == "all", .data$cv == !!cv), cv)$r2
addn("rf_r2_spatial_pct", 100 * gr("spatial blocks"), 1, note = "W5 R2 (%), spatial blocks"); addn("rf_r2_wave_pct", 100 * gr("leave one round out"), 1, note = "W5 R2 (%), leave one wave out")
ws <- tb("W5_rf_shap_year.csv") |> dplyr::filter(outcome == "PFP-N")
addn("rf_year_min", min(ws$year_effect_pct), 1, TRUE, note = "W5 SHAP year, min over waves"); addn("rf_year_max", max(ws$year_effect_pct), 1, TRUE, note = "W5 max")
for (w in c(2010, 2016, 2024)) { x <- one(ws |> dplyr::filter(wave == w), paste("shap", w))
  addn(paste0("rf_weather_", w), x$weather_effect_pct, 0, TRUE, note = "W5 SHAP weather (%)"); addn(paste0("rf_year_", w), x$year_effect_pct, 1, TRUE, note = "W5 SHAP year (%)") }

# ---- 9. sources: Table 1, matched IHS, PFP-N at fixed N rates --------------------------------------
t1_all <- tb("T1_sources_national.csv")
# crop-cut surveys (owner R5, 2026-12-20): the "eia" keys are now EiA 2022/23 + AIDI 2023/24 pooled (survey = "pooled");
# per-survey keys t1_cc_eia_* and t1_cc_aidi_* below
t1 <- t1_all |> dplyr::filter(is.na(survey) | survey == "pooled")
skey <- c("IHS cross-section" = "ihs", "IHPS panel" = "ihps", "RHoMIS" = "rhomis", "IFPRI survey (CAROB)" = "ifpri",
          "Crop-cut surveys" = "eia", "On-farm trials" = "onfarm", "On-station trials" = "onstation")
svkey <- c(`EiA 2022/23` = "cc_eia", `AIDI 2023/24` = "cc_aidi")
for (sv in names(svkey)) { k <- svkey[[sv]]
  x <- one(t1_all |> dplyr::filter(source == "Crop-cut surveys", survey == sv), sv)
  add(paste0("t1_", k, "_plots"), x$plots, "T1_sources_national, one crop-cut survey", fm(x$plots, 0)); add(paste0("t1_", k, "_sites"), x$sites, "T1", fm(x$sites, 0))
  addci(paste0("t1_", k, "_N"), x$N_rate_median, x$N_rate_low, x$N_rate_high, 1, FALSE, "T1 median N rate (95% CI), one crop-cut survey")
  addci(paste0("t1_", k, "_yield"), x$yield_median, x$yield_low, x$yield_high, 0, FALSE, "T1 median yield, one crop-cut survey")
  addci(paste0("t1_", k, "_pfp"), x$pfp_median, x$pfp_low, x$pfp_high, 1, FALSE, "T1 median PFP-N, one crop-cut survey") }
a2 <- tb("A2_aidi_measured_check.csv") |> dplyr::filter(survey == "AIDI 2023/24")
sbkey <- c(all = "all yields", measured = "measured only")
for (k in names(sbkey)) { x <- one(a2 |> dplyr::filter(subset == sbkey[[k]]), sbkey[[k]])
  add(paste0("a2_aidi_", k, "_plots"), x$plots, "A2_aidi_measured_check (03m)", fm(x$plots, 0))
  addn(paste0("a2_aidi_", k, "_yield"), x$yield_median, 0, note = "A2 median yield, AIDI"); addn(paste0("a2_aidi_", k, "_pfp"), x$pfp_median, 1, note = "A2 median PFP-N, AIDI") }
for (s in names(skey)) { x <- one(t1 |> dplyr::filter(source == s), s); k <- skey[[s]]
  add(paste0("t1_", k, "_plots"), x$plots, "T1_sources_national", fm(x$plots, 0)); add(paste0("t1_", k, "_sites"), x$sites, "T1", fm(x$sites, 0))
  if (!is.na(x$trials)) { add(paste0("t1_", k, "_trials"), x$trials, "T1", fm(x$trials, 0)); add(paste0("t1_", k, "_trials0N"), x$trials_with_zeroN, "T1", fm(x$trials_with_zeroN, 0)) }
  add(paste0("t1_", k, "_period"), x$period, "T1 (en dash between years in the printed form)", gsub("(\\d)-(\\d)", "\\1\u2013\\2", x$period))
  addci(paste0("t1_", k, "_N"), x$N_rate_median, x$N_rate_low, x$N_rate_high, 1, FALSE, "T1 median N rate (95% CI)")
  addci(paste0("t1_", k, "_yield"), x$yield_median, x$yield_low, x$yield_high, 0, FALSE, "T1 median yield")
  addci(paste0("t1_", k, "_pfp"), x$pfp_median, x$pfp_low, x$pfp_high, 1, FALSE, "T1 median PFP-N") }
f1 <- tb("F1b_dumbbells.csv"); dk <- c("Crop-cut surveys" = "eia", "On-farm trials" = "onfarm", "On-station trials" = "onstation")
# F1b rows carry the config labels of the crop-cut surveys (round 3 task 1); the pooled row ("both") feeds the unchanged `near_eia_*` keys
# (round 3 task 4: the F1b label of each key is read from config, never typed; a missing label stops the script)
cc_lab <- cfg$sources$crop_cut_labels
if (is.null(cc_lab$both) || is.null(cc_lab$eia) || is.null(cc_lab$aidi)) stop("config sources: crop_cut_labels needs eia, aidi and both", call. = FALSE)
f1_src <- c(eia = cc_lab$both, onfarm = "On-farm trials", onstation = "On-station trials")   # F1b source label per key
if (!all(f1_src %in% f1$source)) stop("F1b_dumbbells.csv lacks the rows ", paste(setdiff(f1_src, f1$source), collapse = ", "), " (rerun 03m)", call. = FALSE)
f1_lab <- function(s) f1_src[[dk[[s]]]]
for (s in names(dk)) for (v in c("N_rate", "yield", "pfp")) { x <- one(f1 |> dplyr::filter(source == f1_lab(s), variable == v), paste(s, v))
  dec <- if (v == "yield") 0 else 1
  addci(paste0("near_", dk[[s]], "_", v), x$ihs_near_median, x$ihs_near_low, x$ihs_near_high, dec, FALSE, "F1b_dumbbells, IHS within 20 km (median, 95% CI)")
  if (v == "pfp") add(paste0("near_", dk[[s]], "_plots"), x$ihs_near_plots, "F1b IHS plots within 20 km", fm(x$ihs_near_plots, 0))
  if (v == "yield") addn(paste0("ratio_", dk[[s]], "_yield"), x$source_median / x$ihs_near_median, 1, note = "F1b source / nearby IHS median yield")
  if (v == "pfp") addn(paste0("ratio_", dk[[s]], "_pfp"), x$source_median / x$ihs_near_median, 1, note = "F1b source / nearby IHS median PFP-N") }
# round 3 task 4: each crop-cut survey against the IHS plots near its own sites (Fig 1b rows EiA and AIDI; labels from config)
for (k in c("eia", "aidi")) for (v in c("yield", "pfp")) {
  x <- one(f1 |> dplyr::filter(source == cc_lab[[k]], variable == v), paste("F1b", k, v)); dec <- if (v == "yield") 0 else 1
  addn(paste0("near_cc_", k, "_", v, "_src"), x$source_median, dec, note = paste("F1b", cc_lab[[k]], "median", v))
  addn(paste0("near_cc_", k, "_", v, "_ihs"), x$ihs_near_median, dec, note = paste("F1b IHS within 20 km of", cc_lab[[k]], "sites, median", v))
  if (v == "pfp") add(paste0("near_cc_", k, "_plots"), x$ihs_near_plots, "F1b IHS plots within 20 km of this survey's sites", fm(x$ihs_near_plots, 0)) }
f10 <- tb("F1b_dumbbells_2010on.csv")
for (s in c("On-farm trials", "On-station trials")) { x <- one(f10 |> dplyr::filter(source == s, variable == "pfp"), s)
  addn(paste0("near10_", dk[[s]], "_pfp_src"), x$source_median, 1, note = "F1b_dumbbells_2010on source"); addn(paste0("near10_", dk[[s]], "_pfp_ihs"), x$ihs_near_median, 1, note = "F1b_2010on IHS near")
  add(paste0("near10_", dk[[s]], "_plots"), x$source_plots, "F1b_2010on source plots", fm(x$source_plots, 0)) }
m1 <- tb("M1_matched_counts.csv") |> dplyr::summarise(near = sum(ihs_plots_near), .by = c(source, region))
for (s in names(dk)) for (rg in c("North", "Central", "South")) { x <- one(m1 |> dplyr::filter(source == s, region == rg), paste(s, rg))
  add(paste0("m1_", dk[[s]], "_", rg), x$near, "M1_matched_counts: IHS plots within 20 km, 2010-2019, same region", fm(x$near, 0)) }
pw <- tb("RV7_pfp_windows.csv") |> dplyr::filter(kind == "grid (line)")
for (nc in c(60, 100)) { addn(paste0("win_ihs_", nc), one(pw |> dplyr::filter(N_centre == nc, grepl("^National", group)), "ihs")$median, 1, note = "RV7 median PFP-N +/-15%")
  addn(paste0("win_eia_", nc), one(pw |> dplyr::filter(N_centre == nc, group == "Crop-cut surveys", survey == "pooled"), "eia")$median, 1, note = "RV7") }
f3d <- tb("F3_trial_bins_dropped.csv")
add("f3_onstation_bins_drawn", sum(f3d$drawn[f3d$series == "On-station trials"]), "F3: on-station year bins with >= 10 trials (none)")
add("f3_undated_onfarm", one(f3d |> dplyr::filter(region == "Malawi", series == "On-farm trials", bin == "undated"), "undated")$trials, "F3 undated on-farm trials (Malawi)")
x <- one(f3d |> dplyr::filter(region == "Malawi", series == "On-farm trials", bin == "2023"), "2023"); add("f3_onfarm_2023_trials", x$trials, "F3 2023 on-farm trials (Malawi)")
# earliest trial window drawn in any Fig 3 panel (final fix wave, m3)
fw <- f3d |> dplyr::filter(drawn, bin != "undated") |> dplyr::mutate(start = as.numeric(substr(bin, 1, 4))) |> dplyr::arrange(start)
if (nrow(fw) == 0) stop("F3: no trial window drawn", call. = FALSE)
add("f3_first_window", fw$bin[1], "F3_trial_bins_dropped: earliest drawn trial window (any panel)", gsub("-", "\u2013", fw$bin[1]))
# Fig 1a EiA crop cuts aggregated to cells (03m F1a_eia_cells; final fix wave, I2)
ec <- tb("F1a_eia_cells.csv")
for (nm in ec$name) add(paste0("f1a_", nm), ec$value[ec$name == nm], "F1a_eia_cells (03m)", if (grepl("deg", nm)) as.character(ec$value[ec$name == nm]) else fm(ec$value[ec$name == nm], 0))

# round 4 task 1 (owner R4-8, R4-10, R4-11): AIDI N rate basis in captions, the main Fig 1 version (config fig1_main_crop_cut), the curve N range, EiA vs AIDI
if (is.null(cfg$aidi$n_area) || !cfg$aidi$n_area %in% c("reported", "gps")) stop("config aidi: n_area must be reported or gps", call. = FALSE)
add("aidi_area_note", cfg$aidi$n_area, "config aidi: n_area (R4-8): sentence for every caption that shows crop-cut surveys",
    if (cfg$aidi$n_area == "reported") "AIDI N rates use the farmer-reported maize field size (kg N applied divided by the reported area)."
    else "AIDI N rates use the GPS-measured field size (kg N applied divided by the measured area).")
add("fig1_cc_label", cc_lab$both, "config sources: crop_cut_labels$both (R4-10)", cc_lab$both)
f1main <- cfg$fig1_main_crop_cut
if (is.null(f1main) || !f1main %in% c("pooled", "detail")) stop("config fig1_main_crop_cut must be pooled or detail (R4-11)", call. = FALSE)
res_so_far <- function(k) { i <- which(vapply(out, function(o) o$name == k, logical(1))); if (length(i) != 1) stop("text key not yet defined: ", k, call. = FALSE); out[[i]]$text }
add("fig1_main_version", f1main, "config fig1_main_crop_cut (R4-11): which Fig 1 the main draft shows", f1main)
add("fig1_cc_symbols", f1main, "Fig 1 caption, panel a: crop-cut symbols, follows config fig1_main_crop_cut",
    if (f1main == "pooled") paste0("cells of the ", sub("^Crop-cut", "crop-cut", cc_lab$both), " (orange triangles)")
    else "cells of the two crop-cut surveys, drawn apart: EiA 2022/23 (harvest 2023, pink triangles) and AIDI 2023/24 (harvest 2024, an El Ni\u00f1o season; dark purple triangles)")
add("fig1_cc_privacy_detail", f1main, "Fig 1 caption: privacy counts: pooled wording, or per survey when the detail version is the main one (R4-11)",
    if (f1main == "pooled") ", the two crop-cut surveys pooled" else paste0("; EiA ", res_so_far("f1a_cc_eia_plots_dropped"), " of ", res_so_far("f1a_cc_eia_plots"), ", AIDI ", res_so_far("f1a_cc_aidi_plots_dropped"), " of ", res_so_far("f1a_cc_aidi_plots")))
# final review I1: the sentences of the Methods that say where the crop-cut surveys are shown apart follow the switch (no mention of an internal report)
add("fig1_methods_sentence", f1main, "Methods, Data: where the two crop-cut surveys are shown apart and pooled; follows config fig1_main_crop_cut (R4-11)",
    if (f1main == "pooled") "Table 1 shows the two surveys separately and pooled; Fig. 1 and the other figures pool them as one source, \"crop-cut surveys\"."
    else "Table 1 and Fig. 1 show the two surveys separately and pooled; the other figures pool them as one source, \"crop-cut surveys\".")
add("fig1_cc_shown_phrase", f1main, "Methods, Comparisons between sources: where the two crop-cut surveys are shown apart and pooled; follows config fig1_main_crop_cut (R4-11)",
    if (f1main == "pooled") "are shown separately and pooled in Table 1, each compared with the national-survey plots near its own sites, and pooled as one source in Fig. 1 and the other figures"
    else "are shown separately and pooled in Table 1 and in Fig. 1, each compared with the national-survey plots near its own sites, and pooled as one source in the other figures")
add("fig1_cc_rows", f1main, "Fig 1 caption, panel b: crop-cut rows, follows config fig1_main_crop_cut",
    if (f1main == "pooled") "the two crop-cut surveys pooled in one row" else "crop-cut surveys in three rows: EiA 2022/23, AIDI 2023/24 and both pooled")
# final re-review: the Results cite Fig. 1b for the per-survey near-site values; with the pooled Fig 1 they are in Table 1 only
add("fig1_cc_near_cite", f1main, "Results: where the per-survey near-site crop-cut comparisons are shown; follows config fig1_main_crop_cut (R4-11)",
    if (f1main == "pooled") "Table 1; Fig. 1b shows the two surveys pooled" else "Fig. 1b")
nmax <- max(n_grid_seq(cfg)); add("curve_n_max", nmax, "response curves run from 0 to the upper end of filters: n_window_kg_ha (R4-12)", fm(nmax, 0))
add("curve_radius_km", cfg$response$radius_km, "config response: radius_km (area = plots within this distance of the centre; the rug counts all of them)", fm(cfg$response$radius_km, 0))
add("curve_n_step", cfg$response$n_grid$step, "config response: n_grid: step, kg N/ha between grid values and width of a rug bin", fm(cfg$response$n_grid$step, 0))
rug3 <- tb("RC3_n_rug.csv")
if (!all(rug3$bin_width == cfg$response$n_grid$step)) stop("RC3_n_rug bin width differs from config response: n_grid: step: rerun 03f", call. = FALSE)
# EiA vs AIDI N rate (reported area), side by side, and whether the 95% CIs overlap (personal report)
fe <- one(f1 |> dplyr::filter(source == cc_lab$eia, variable == "N_rate"), "F1b EiA N rate"); fa <- one(f1 |> dplyr::filter(source == cc_lab$aidi, variable == "N_rate"), "F1b AIDI N rate")
ovl <- max(fe$source_low, fa$source_low) <= min(fe$source_high, fa$source_high)
ci_txt <- function(x) paste0(fm(x$source_median, 1), ", ", fm(x$source_low, 1), "\u2013", fm(x$source_high, 1))
add("cc_n_overlap", ovl, "F1b: 95% CIs of the median N rate of EiA and AIDI overlap (personal report sentence)",
    paste0("The 95% CIs of the median N rate ", if (ovl) "overlap" else "do not overlap", " (EiA ", ci_txt(fe), "; AIDI, reported area, ", ci_txt(fa), "), so the two surveys applied ",
           if (ovl) "similar" else "different", " N rates."))
for (k in c("eia", "aidi")) { x <- one(f1 |> dplyr::filter(source == cc_lab[[k]], variable == "N_rate"), k)
  add(paste0("cc_", k, "_n_plots"), x$source_plots, "F1b plots of this crop-cut survey", fm(x$source_plots, 0))
  addci(paste0("cc_", k, "_nrate"), x$source_median, x$source_low, x$source_high, 1, FALSE, "F1b median N rate (95% CI), this crop-cut survey") }

# ---- 10. agronomic efficiency (H5, B1, RV6, R5, R6, CMP1, CMP2) -----------------------------------
h5 <- tb("H5_agronomic_efficiency.csv")
mk <- c("unadjusted regression" = "reg", "propensity-score matching" = "psm", "entropy balancing" = "ebal")
for (m in names(mk)) for (w in c("2010", "2013", "2016", "2019", "2024", "pooled")) { x <- one(h5 |> dplyr::filter(model == m, wave == w), paste(m, w))
  addci(paste0("ae_", mk[[m]], "_", w), x$estimate, x$ci_low, x$ci_high, 1, FALSE, "H5_agronomic_efficiency") }
x <- one(h5 |> dplyr::filter(model == "unadjusted regression", wave == "pooled"), "pooled")
add("ae_treated", x$treated, "H5 fertilised plots", fm(x$treated, 0)); add("ae_controls", x$controls, "H5 unfertilised plots", fm(x$controls, 0))
aw <- h5 |> dplyr::filter(wave %in% c("2010", "2013", "2016", "2019", "2024"), model %in% names(mk))
addn("ae_wave_min", min(aw$estimate), 1, note = "H5 min over waves and estimators"); addn("ae_wave_max", max(aw$estimate), 1, note = "H5 max")
b1 <- tb("B1_burke_type_ae.csv") |> dplyr::filter(measure == "AE-N (average effect)")
for (w in c("2010", "2013", "2016", "2019", "2024", "pooled 2010-2024")) { x <- one(b1 |> dplyr::filter(wave == w), paste("B1", w))
  addci(paste0("pf_", sub(" 2010-2024", "", w)), x$estimate, x$ci_low, x$ci_high, 1, FALSE, paste("B1_burke_type_ae:", x$design)) }
bc <- b1 |> dplyr::filter(design == "cross-section, EA effects"); addn("pf_min", min(bc$estimate), 1, note = "B1 min over waves"); addn("pf_max", max(bc$estimate), 1, note = "B1 max")
addn("pf_threshold", b1$soc_threshold[1], 1, note = "B1 soil-carbon threshold (g/kg)")
bs <- tb("B1_burke_type_threshold_sens.csv") |> dplyr::filter(soc_threshold == 20)
addn("pf20_min", min(bs$ae), 1, note = "B1 threshold 20 g/kg, min"); addn("pf20_max", max(bs$ae), 1, note = "B1 threshold 20, max")
rv6 <- tb("RV6_ae_drought.csv")
addn("dr_trend_min", min(rv6$trend_per_year), 2, note = "RV6 trend in AE, min over estimators"); addn("dr_trend_max", max(rv6$trend_per_year), 2, note = "RV6 max")
for (m in names(mk)) { x <- one(rv6 |> dplyr::filter(model == m), m)
  addn(paste0("dr_", mk[[m]], "_elnino"), x$ae_el_nino, 1, note = "RV6"); addn(paste0("dr_", mk[[m]], "_other"), x$ae_other, 1, note = "RV6")
  addci(paste0("dr_", mk[[m]], "_diff"), x$difference, x$diff_low, x$diff_high, 1, TRUE, "RV6 El Nino minus other waves")
  addci(paste0("dr_", mk[[m]], "_trend"), x$trend_per_year, x$trend_low, x$trend_high, 2, FALSE, "RV6 linear trend in AE (kg/kg per year)") }
r5 <- tb("R5_trial_ae_summary.csv")
for (s in c("on-farm", "on-station")) { x <- one(r5 |> dplyr::filter(setting == s), s); k <- gsub("-", "", s)
  addci(paste0("trial_", k), x$pooled_median, x$pooled_ci_low, x$pooled_ci_high, 1, FALSE, "R5_trial_ae_summary: median AE over all trials with a zero-N control, bootstrap 95% CI")
  add(paste0("trial_", k, "_n"), x$pooled_trials, "R5 trials", fm(x$pooled_trials, 0)); add(paste0("trial_", k, "_dated"), x$dated_trials, "R5 dated trials")
  add(paste0("trial_", k, "_undated"), x$undated_trials, "R5 undated trials")
  add(paste0("trial_", k, "_first"), x$first_year, "R5"); add(paste0("trial_", k, "_last"), x$last_year, "R5")
  addci(paste0("trial_", k, "_slope"), x$slope_per_year, x$slope_ci_low, x$slope_ci_high, 2, TRUE, "R5 slope of trial AE on harvest year (personal report figure)") }
add("trial_unknown_setting", one(r5 |> dplyr::filter(setting == "setting unknown"), "unknown")$dated_trials, "R5 trials with no on-farm/on-station setting")
rs <- tb("R5_trial_ae_by_season.csv") |> dplyr::filter(setting == "on-farm")
for (y in c("2010", "2016", "2020")) { x <- one(rs |> dplyr::filter(season_lab == y), y)
  addn(paste0("trialseason_", y), x$ae_median, 1, note = "R5_trial_ae_by_season on-farm median"); add(paste0("trialseason_", y, "_n"), x$trials, "R5 trials") }
r6 <- tb("R6_ae_spatial_soil.csv") |> dplyr::filter(grepl("matched", design), wave == "pooled")
addn("aesp_min", min(r6$estimate), 1, note = "R6 pooled matched AE, min over designs"); addn("aesp_max", max(r6$estimate), 1, note = "R6 max")
r6a <- tb("R6_ae_spatial_soil.csv") |> dplyr::filter(grepl("matched", design)) |> dplyr::mutate(d = sub(" \\|.*$", "", design))
add("aesp_designs", dplyr::n_distinct(r6a$d), "R6 spatial matching designs")
add("aesp_2024_designs", dplyr::n_distinct(r6a$d[r6a$wave == "2024"]), "R6 spatial designs estimated for 2024")
cm <- tb("CMP1_balance.csv")
add("smd_band_similar", cfg$ae$smd_bands[[1]], "config ae:smd_bands"); add("smd_band_different", cfg$ae$smd_bands[[2]], "config ae:smd_bands")
for (st in c("raw", "within_EA", "PSM", "ebal")) for (pr in c("2010-2019", "2024")) {
  x <- cm |> dplyr::filter(stage == st, period == pr); k <- paste0("smd_", st, "_", sub("-", "", pr))
  add(paste0(k, "_n_diff"), sum(abs(x$smd) > 0.25, na.rm = TRUE), "CMP1 covariate levels with |SMD| > 0.25")
  addn(paste0(k, "_new_max"), max(abs(x$smd[x$group == "new"]), na.rm = TRUE), 2, note = "CMP1 max |SMD| of the new covariates (seed, weeding, soil, erosion, slope, wetland)")
  addn(paste0(k, "_cur_max"), max(abs(x$smd[x$group == "current"]), na.rm = TRUE), 2, note = "CMP1 max |SMD| of the current balance set") }
addn("smd_new_max_all", max(abs(cm$smd[cm$group == "new"]), na.rm = TRUE), 2, note = "CMP1 largest |SMD| of the new covariates, all stages and periods")
gs <- function(cv, lv, st, pr) { x <- cm |> dplyr::filter(covariate == cv, stage == st, period == pr, if (is.na(lv)) is.na(level) else level == lv); one(x, paste(cv, lv, st, pr))$smd }
addn("smd_area_raw", gs("log_area", NA, "raw", "2010-2019"), 2, note = "CMP1"); addn("smd_area_ea", gs("log_area", NA, "within_EA", "2010-2019"), 2, note = "CMP1")
addn("smd_hybrid_raw", gs("seed", "hybrid", "raw", "2010-2019"), 2, note = "CMP1"); addn("smd_hybrid_ea", gs("seed", "hybrid", "within_EA", "2010-2019"), 2, note = "CMP1")
addn("smd_area_raw24", gs("log_area", NA, "raw", "2024"), 2, note = "CMP1"); addn("smd_hybrid_raw24", gs("seed", "hybrid", "raw", "2024"), 2, note = "CMP1")
addn("smd_poorsoil_ea", gs("soil_quality", "poor", "within_EA", "2010-2019"), 2, note = "CMP1"); addn("smd_seed_raw", gs("log_seed", NA, "raw", "2010-2019"), 2, note = "CMP1")
add("cmp_missing_seed_1019", one(cm |> dplyr::filter(covariate == "log_seed", stage == "raw", period == "2010-2019"), "seed miss")$n_missing, "CMP1 plots without seed rate, 2010-2019")
add("cmp_missing_seed_24", one(cm |> dplyr::filter(covariate == "log_seed", stage == "raw", period == "2024"), "seed miss 24")$n_missing, "CMP1 plots without seed rate, 2024")
c2 <- tb("CMP2_ae_extra_balance.csv") |> dplyr::filter(wave == "pooled 2016-2019")
for (m in c("entropy balancing", "propensity-score matching")) { k <- if (m == "entropy balancing") "ebal" else "psm"
  x <- one(c2 |> dplyr::filter(method == m, balancing_set == "+ seed, weeding, soil"), paste("CMP2 ext", m)); addci(paste0("aex_", k), x$ae, x$ci_low, x$ci_high, 1, FALSE, "CMP2 pooled 2016-2019, extended balancing set")
  x <- one(c2 |> dplyr::filter(method == m, balancing_set == "current, same rows as extended"), paste("CMP2 cur", m)); addci(paste0("aecur_", k), x$ae, x$ci_low, x$ci_high, 1, FALSE, "CMP2 pooled 2016-2019, current set, same rows") }
c2a <- tb("CMP2_ae_extra_balance.csv") |> dplyr::filter(wave == "2013", balancing_set == "+ seed, weeding, soil")
if (nrow(c2a) == 0 || any(!is.na(c2a$ae))) stop("CMP2: expected the 2013 extended set to be not estimable", call. = FALSE)
add("cmp_2013_unfert_all_vars", as.integer(sub("^only (\\d+) .*$", "\\1", c2a$note[1])), "CMP2 note: 2013 unfertilised plots with every added variable")

# ---- 11. published series (H4_stoten, RV8), unfertilised plots (R3) ------------------------------------
lo <- tb("H4_stoten_slope_leave_one_out.csv") |> dplyr::filter(dropped != "none")
addn("stoten_loo_min", min(lo$slope_per_year), 2, note = "H4_stoten LOO slope min"); addn("stoten_loo_max", max(lo$slope_per_year), 2, note = "H4_stoten max")
rv8 <- tb("RV8_stoten_line_zero.csv")
z <- function(pt) one(rv8 |> dplyr::filter(points == pt), pt)
yr <- function(v) fm(v, 0, big = FALSE)   # years as printed (no thousands separator)
x <- z("all seven points"); add("stoten_zero_all", x$year_zero, "RV8 year of zero response", yr(x$year_zero))
add("stoten_zero_all_lo", x$year_zero_low, "RV8", yr(x$year_zero_low)); add("stoten_zero_all_hi", x$year_zero_high, "RV8", yr(x$year_zero_high))
x <- z("without Wiyo & Feyen"); add("stoten_zero_nowiyo", x$year_zero, "RV8", yr(x$year_zero))
add("stoten_zero_nowiyo_lo", x$year_zero_low, "RV8", yr(x$year_zero_low)); add("stoten_zero_nowiyo_hi", x$year_zero_high, "RV8", yr(x$year_zero_high))
addn("stoten_2024_nowiyo", x$line_2024, 1, note = "RV8 line value in 2024 without Wiyo & Feyen")
x <- z("without Wiyo & Feyen, Chibwana et al. and Holden & Lunduka"); add("stoten_zero_no3", x$year_zero, "RV8", yr(x$year_zero))
r3 <- tb("R3_unfertilised_plots.csv")
rat <- r3 |> dplyr::summarise(r = yield_median[grepl("^unfert", group)] / yield_median[grepl("^fert", group)], .by = wave)
addn("unfert_ratio_min", 100 * min(rat$r), 0, note = "R3 median yield unfertilised / fertilised (%), min over waves")
addn("unfert_ratio_max", 100 * max(rat$r), 0, note = "R3 max")

# ---- 12. response curves (RC2, RC4, RV11) ---------------------------------------------------------------
rc2 <- one(tb("RC2_coefficients.csv") |> dplyr::filter(term == "t"), "RC2 t")
# survey-year coefficient of the response-curve model (M3, log yield): a yield trend CONDITIONAL on N rate, Jan-Mar rain,
# rainfall unevenness, seed type, organic fertilizer and plot area in the response-curve sample; not the national trend (H1)
addn("rc_trend_decade", 100 * (exp(rc2$estimate) - 1), 1, note = "RC2 survey-year coefficient (t per decade), conditional yield trend, % per decade")
addn("rc_trend_decade_lo", 100 * (exp(rc2$conf.low) - 1), 1, note = "RC2: 95% CI low (% per decade)")
addn("rc_trend_decade_hi", 100 * (exp(rc2$conf.high) - 1), 1, note = "RC2: 95% CI high (% per decade)")
# 2050 scenarios (task 10, 2026-12-20: CHC-CMIP6 SSP2-4.5 rainfall read by 01g). While config rain2050: use_placeholder is true
# (2050 rainfall = today's) no 2050 number is written, so none can reach the text.
# Two bases (owner 2026-12-20, option C; config response: rain2050_bases): rain_only (2050 rain, year at 2017) -> rc_2050r_*;
# rain_trend (2050 rain + survey-year trend to 2050) -> rc_2050_share_*, rc_2050_ae_*.
if (isTRUE(cfg$rain2050$use_placeholder)) {
  message("rain2050 use_placeholder is true: no 2050 numbers written")
} else {
  r50 <- tb("S_rain2050_by_round.csv")
  if (any(grepl("placeholder", r50$factor_op, ignore.case = TRUE))) stop("S_rain2050_by_round.csv still from the placeholder: rerun 01g", call. = FALSE)
  addn("rain2050_pct_min", min(r50$pct_change_rain), 1, note = "S_rain2050_by_round: change in Jan-Mar rainfall, 2050 SSP2-4.5 vs now, min over waves (%)")
  addn("rain2050_pct_max", max(r50$pct_change_rain), 1, note = "S_rain2050_by_round: max over waves (%)")
  cu <- tb("RC3_curves.csv")
  if (any(grepl("PLACEHOLDER", cu$future_basis))) stop("RC3_curves.csv still from the placeholder: rerun 03f", call. = FALSE)
  if (!all(c("now", "rain_only", "rain_trend") %in% cu$basis)) stop("RC3_curves.csv lacks a basis (now, rain_only, rain_trend): check config response: rain2050_bases and rerun 03f", call. = FALSE)
  # yield in 2050 as a share of today, same area, same El Nino status, same N rate (0-150 kg N/ha grid), per basis
  sh <- cu |> dplyr::mutate(en = sub("^[^,]*, ", "", scenario)) |>
    dplyr::select(area, en, N, basis, yield) |> tidyr::pivot_wider(names_from = basis, values_from = yield)
  if (anyNA(sh$now) || anyNA(sh$rain_only) || anyNA(sh$rain_trend)) stop("RC3: a now / 2050 pair is missing", call. = FALSE)
  sh <- dplyr::mutate(sh, share_r = rain_only / now, share_rt = rain_trend / now)
  # survey-year trend factor to 2050: exp(b_t * (trend_year_2050 - 2017) / 10); it multiplies every plot alike in the log model
  tf <- exp(rc2$estimate * (cfg$response$trend_year_2050 - 2017) / 10)
  chk <- max(abs(sh$share_rt / tf - sh$share_r))
  if (chk > 0.01) stop("RC3: rain + trend / trend factor differs from rain only by ", signif(chk, 2), call. = FALSE)
  addn("rc_2050_trend_share", 100 * tf, 0, note = "RC2: exp(b_t * (2050 - 2017)/10), % of today's level from the extrapolated survey-year trend alone")
  # rain only
  addn("rc_2050_rain_min", 100 * (min(sh$share_r) - 1), 1, sign = TRUE, note = "RC3 rain_only: change in predicted yield, 2050 SSP2-4.5 rain (year at 2017) vs now, min over areas, El Nino status, N (%)")
  addn("rc_2050_rain_max", 100 * (max(sh$share_r) - 1), 1, sign = TRUE, note = "RC3 rain_only: max (%)")
  m50r <- tb("RC4_mechanisms.csv") |> dplyr::filter(basis == "rain_only", grepl("^AE-N", metric))
  if (nrow(m50r) != 6) stop("RC4: expected 6 rows of rain-only 2050 AE contrasts, found ", nrow(m50r), call. = FALSE)
  addn("rc_2050r_ae_min", min(m50r$difference), 2, sign = TRUE, note = "RC4 rain_only: change in AE-N at 60 kg N/ha, 2050 vs now, min (kg/kg)")
  addn("rc_2050r_ae_max", max(m50r$difference), 2, sign = TRUE, note = "RC4 rain_only: max (kg/kg)")
  addn("rc_2050r_ae_n_exclude0", sum(m50r$ci_excludes_0), 0, note = "RC4 rain_only: AE contrasts (of 6) whose CI excludes 0")
  # rain + trend
  addn("rc_2050_share_min", 100 * min(sh$share_rt), 1, note = "RC3 rain_trend: 2050 yield / today's, min over areas, El Nino status and N rates (%)")
  addn("rc_2050_share_max", 100 * max(sh$share_rt), 1, note = "RC3 rain_trend: max (%)")
  m50 <- tb("RC4_mechanisms.csv") |> dplyr::filter(basis == "rain_trend", grepl("^AE-N", metric))
  if (nrow(m50) != 6) stop("RC4: expected 6 rows of rain + trend 2050 AE contrasts, found ", nrow(m50), call. = FALSE)
  addn("rc_2050_ae_min", min(-m50$difference), 1, note = "RC4 rain_trend: fall in AE-N at 60 kg N/ha, 2050 vs now, min (kg/kg)")
  addn("rc_2050_ae_max", max(-m50$difference), 1, note = "RC4 rain_trend: max (kg/kg)")
  add("rc_2050_ae_all_exclude0", all(m50$ci_excludes_0), "RC4 rain_trend: every 2050 AE difference CI excludes 0")
}
rc4 <- tb("RC4_mechanisms.csv") |> dplyr::filter(contrast == "now, El Nino vs now, no El Nino")
y0 <- rc4 |> dplyr::filter(grepl("^yield at zero N", metric)); ae <- rc4 |> dplyr::filter(grepl("^AE-N", metric))
addn("rc_elnino_y0_min", min(-y0$difference), 0, note = "RC4 loss of yield at zero N (kg/ha), min"); addn("rc_elnino_y0_max", max(-y0$difference), 0, note = "RC4 max")
addn("rc_elnino_ae_min", min(ae$difference), 1, note = "RC4 AE difference El Nino - other, min"); addn("rc_elnino_ae_max", max(ae$difference), 1, note = "RC4 max")
add("rc_elnino_ae_all_include0", all(!ae$ci_excludes_0), "RC4: every AE difference CI includes 0")
sc <- tb("RV11_shape_choice.csv")
addn("shape_dAIC_quad", sc$dAIC[sc$shape == "quadratic"], 0, note = "RV11 AIC quadratic - exponential"); addn("shape_dAIC_lp_vs_quad", sc$dAIC[sc$shape == "linear-plateau"] - sc$dAIC[sc$shape == "quadratic"], 0, note = "RV11 AIC linear-plateau - quadratic")
sm <- tb("RV11_shape_mechanisms.csv")
dw <- sm |> dplyr::filter(scenario %in% c("now, no El Nino", "now, El Nino")) |> dplyr::select(shape, area, scenario, metric, estimate)
dw <- dplyr::inner_join(dw |> dplyr::filter(scenario == "now, El Nino") |> dplyr::select(-scenario),
                        dw |> dplyr::filter(scenario == "now, no El Nino") |> dplyr::select(-scenario),
                        by = c("shape", "area", "metric"), suffix = c("_en", "_no"), relationship = "one-to-one")
dw$diff <- dw$estimate_en - dw$estimate_no
y0s <- dw |> dplyr::filter(grepl("zero N", metric)); aes <- dw |> dplyr::filter(grepl("^AE-N", metric))
addn("shape_y0_min", min(-y0s$diff), 0, note = "RV11 El Nino loss of yield at zero N, min over shapes and areas"); addn("shape_y0_max", max(-y0s$diff), 0, note = "RV11 max")
addn("shape_ae_absmax", max(abs(aes$diff)), 1, note = "RV11 largest |AE difference| El Nino - other")

# ---- 13. NF round 2 (2026-12-20, task 9): AIDI crop cuts, Fig 3 N rates, Fig 7a, forest trend and AE, 2050 shapes, RV13 ---
# 13a. crop-cut surveys: period of each survey (T1), AIDI filter counts (A1, 01h) and the measured-only check (A2, 03m)
for (sv in names(svkey)) { x <- one(t1_all |> dplyr::filter(source == "Crop-cut surveys", survey == sv), sv)
  add(paste0("t1_", svkey[[sv]], "_period"), x$period, "T1 period of one crop-cut survey", gsub("(\\d)-(\\d)", "\\1\u2013\\2", x$period)) }
a1 <- tb("A1_aidi_filter.csv")
a1n <- function(st, col) { v <- one(a1 |> dplyr::filter(step == st), paste("A1", st))[[col]]; if (is.na(v)) stop("A1 ", st, ": ", col, " is NA", call. = FALSE); v }
add("aidi_fields_malawi", a1n("country", "rows_left"), "A1: AIDI fields in Malawi", fm(a1n("country", "rows_left"), 0))
add("aidi_drop_yield_missing", a1n("yield_missing", "rows_out"), "A1: yield missing"); add("aidi_drop_n_missing", a1n("n_missing", "rows_out"), "A1: N rate missing")
add("aidi_drop_yield_cap", a1n("yield_cap", "rows_out"), "A1: yield above the cap"); add("aidi_drop_n_cap", a1n("n_cap", "rows_out"), "A1: N above the cap")
add("aidi_fields_kept", a1n("n_cap", "rows_left"), "A1: fields kept after the caps", fm(a1n("n_cap", "rows_left"), 0))
add("aidi_in_sample", a1n("in_03m_sample", "rows_counted"), "A1: N 10-300 and yield > 0 (enter the source comparison)", fm(a1n("in_03m_sample", "rows_counted"), 0))
add("aidi_measured", a1n("in_03m_measured", "rows_counted"), "A1: yield measured", fm(a1n("in_03m_measured", "rows_counted"), 0))
add("aidi_estimated", a1n("in_03m_estimated", "rows_counted"), "A1: yield estimated with the grain-to-cob ratio", fm(a1n("in_03m_estimated", "rows_counted"), 0))
if (is.null(cfg$aidi$yield_cap) || is.null(cfg$aidi$n_cap)) stop("config aidi: yield_cap and n_cap needed", call. = FALSE)
add("aidi_yield_cap", cfg$aidi$yield_cap, "config aidi: yield_cap (kg/ha)", fm(cfg$aidi$yield_cap, 0))
add("aidi_n_cap", cfg$aidi$n_cap, "config aidi: n_cap (kg N/ha)", fm(cfg$aidi$n_cap, 0))
add("aidi_moisture", if (is.null(cfg$aidi$yield_moisture)) "dry" else cfg$aidi$yield_moisture, "config aidi: yield_moisture (%)")
for (k in c("estimated only (grain-to-cob ratio)", "measured only", "all yields")) for (sv in c("AIDI 2023/24", "pooled")) {
  x <- one(tb("A2_aidi_measured_check.csv") |> dplyr::filter(survey == sv, subset == k), paste("A2", sv, k))
  kk <- paste0("a2_", if (sv == "pooled") "pool" else "aidi", "_", c(`estimated only (grain-to-cob ratio)` = "est", `measured only` = "meas", `all yields` = "allci")[[k]])
  addci(paste0(kk, "_pfp"), x$pfp_median, x$pfp_low, x$pfp_high, 1, FALSE, "A2 median PFP-N (95% CI)")
  addci(paste0(kk, "_yield"), x$yield_median, x$yield_low, x$yield_high, 0, FALSE, "A2 median yield (95% CI)") }
# 13b. Fig 3a: N rates of on-farm trials vs the national surveys (Malawi column; geometric means of the windows drawn)
f3y <- tb("F3_by_year.csv") |> dplyr::filter(region == "Malawi", variable == "N_rate")
of <- f3y |> dplyr::filter(series == "On-farm trials"); ih <- f3y |> dplyr::filter(series == "IHS all"); cc3 <- f3y |> dplyr::filter(series == "Crop-cut surveys")
if (nrow(of) == 0 || nrow(ih) == 0) stop("F3_by_year: no on-farm or IHS N-rate rows for Malawi", call. = FALSE)
addn("f3_onfarm_N_min", min(of$gmean), 0, note = "F3_by_year Malawi on-farm trials, geometric mean N rate, min over windows drawn")
addn("f3_onfarm_N_max", max(of$gmean), 0, note = "F3 max")
addn("f3_ihs_N_min", min(ih$gmean), 0, note = "F3_by_year Malawi IHS all plots, geometric mean N rate, min over waves")
addn("f3_ihs_N_max", max(ih$gmean), 0, note = "F3 max")
add("f3_onfarm_N_windows", nrow(of), "F3 on-farm windows drawn (Malawi)")
add("f3_onfarm_N_above_ihs", sum(of$low > max(ih$high)), "F3 on-farm windows whose 95% CI lies above every IHS wave's CI")
for (y in cc3$year) addn(paste0("f3_cc_N_", y), cc3$gmean[cc3$year == y], 0, note = "F3 crop-cut surveys, geometric mean N rate")
# 13c. Fig 7a: why the approximate AE rises - yields, area and manure of unfertilised (control) and fertilised plots (R3)
for (w in c(2010, 2013, 2016, 2019, 2024)) for (gp in c("unfert", "fert")) {
  x <- one(r3 |> dplyr::filter(wave == w, grepl(paste0("^", gp), group)), paste("R3", w, gp))
  addn(paste0(gp, "_yield_", w), x$yield_median, 0, note = "R3 median yield (kg/ha)")
  addn(paste0(gp, "_area_", w), x$median_area_ha, 2, note = "R3 median plot area (ha)")
  addn(paste0(gp, "_om_", w), x$pct_OM, 0, note = "R3 % of plots with organic fertilizer") }
# 13d. spatial random forest trend of PFP-N (03o; Fig 4b row): A = SHAP slope of survey year (main), B = prediction ratio (check)
c7 <- tb("C7_rf_trend.csv"); c7b <- tb("C7b_rf_fit.csv")
gb <- function(m) one(c7b |> dplyr::filter(measure == m), paste("C7b", m))$value
x <- one(c7 |> dplyr::filter(method == "shap_year"), "C7 shap"); addci("rf_tr_shap", x$estimate, x$ci_low, x$ci_high, 2, TRUE, "C7 forest SHAP-year trend, % per year, spatial-block bootstrap")
x <- one(c7 |> dplyr::filter(method == "prediction_ratio"), "C7 ratio"); addci("rf_tr_pred", x$estimate, x$ci_low, x$ci_high, 2, TRUE, "C7 forest prediction-ratio trend (check B)")
add("rf_tr_plots", gb("plots"), "C7b plots", fm(gb("plots"), 0)); add("rf_tr_locations", gb("distinct locations"), "C7b distinct locations (district / EA)")
add("rf_tr_blocks", gb("blocks"), "C7b spatial blocks"); add("rf_tr_boot", gb("bootstrap refits used"), "C7b refits used")
add("rf_tr_shap_main", gb("SHAP plots (main fit)"), "C7b", fm(gb("SHAP plots (main fit)"), 0)); add("rf_tr_shap_refit", gb("SHAP plots per bootstrap refit"), "C7b")
addn("rf_tr_cv_r2", gb("spatial-block CV R2"), 3, note = "C7b spatial-block CV R2 (log PFP-N)"); addn("rf_tr_oob_r2", gb("OOB R2"), 2, note = "C7b OOB R2")
# 13e. spatial random forest AE-N (03p; Fig 8 fifth method): kg/ha main, log yield check
rf1 <- tb("RF1_rf_ae.csv"); rf1c <- tb("RF1c_rf_ae_fit.csv")
for (sc in c("level", "log")) { k <- if (sc == "level") "rfae" else "rfae_log"; r <- rf1 |> dplyr::filter(scale == sc)
  for (w in c("2010", "2013", "2016", "2019", "2024", "pooled")) { x <- one(r |> dplyr::filter(wave == w), paste("RF1", sc, w))
    addci(paste0(k, "_", w), x$estimate, x$ci_low, x$ci_high, 1, FALSE, paste("RF1 forest AE-N,", sc, "scale; CI from the spatial-block bootstrap")) }
  rw <- r |> dplyr::filter(wave != "pooled"); addn(paste0(k, "_min"), min(rw$estimate), 1, note = "RF1 min over waves"); addn(paste0(k, "_max"), max(rw$estimate), 1, note = "RF1 max") }
add("rfae_n_max", cfg$rf_ae$n_max, "config rf_ae: n_max (kg N/ha)")
ntr <- sum(rf1c$value[rf1c$measure == "training plots"]); add("rfae_train_plots", ntr, "RF1c training plots, all waves", fm(ntr, 0))
nfe <- one(rf1 |> dplyr::filter(scale == "level", wave == "pooled"), "RF1 n")$n; add("rfae_fert_plots", nfe, "RF1 fertilised plots with a per-plot AE", fm(nfe, 0))
add("rfae_boot", one(rf1 |> dplyr::filter(scale == "level", wave == "pooled"), "RF1 boot")$n_boot, "RF1 refits"); add("rfae_blocks", one(rf1 |> dplyr::filter(scale == "level", wave == "pooled"), "RF1 blocks")$blocks, "RF1 blocks")
addn("rfae_cv_r2_pct", 100 * one(rf1c |> dplyr::filter(scale == "level", grepl("^spatial-block CV R2", measure)), "RF1c CV")$value, 0, note = "RF1c spatial-block CV R2 of yield (kg/ha), %")
# final fix wave (I1, 2026-12-20): why the kg/ha forest AE differs from the linear methods. Three differences, read from
# RF1c (pooled, level scale): estimand (plain mean of per-plot ratios vs ratio of mean gain to mean N, closer to a slope),
# sample (forest uses N 0-300, incl. plots below the L4 window) and scale (log forest, rfae_log_pooled above).
rdg <- function(pat, what) one(rf1c |> dplyr::filter(scale == "level", wave == "pooled", grepl(pat, measure)), paste("RF1c", what))$value
addn("rfae_wmean_pooled", rdg("^ratio of mean gain to mean N", "ratio"), 1, note = "RF1c level forest, pooled: ratio of mean gain to mean N (N-weighted AE, kg/kg)")
addn("rfae_win_pooled", rdg("^mean AE, N in", "window mean"), 1, note = "RF1c level forest, pooled: mean AE of plots inside the L4 N window (kg/kg)")
nbw <- rdg("^plots with N below the window", "below window"); add("rfae_below_win", nbw, "RF1c fertilised plots below the L4 N window", fm(nbw, 0))
nwin <- unlist(cfg$filters$n_window_kg_ha); if (length(nwin) != 2) stop("config filters: n_window_kg_ha must have 2 values", call. = FALSE)
add("n_window_lo", nwin[1], "config filters: n_window_kg_ha (lower, kg N/ha)"); add("n_window_hi", nwin[2], "config filters: n_window_kg_ha (upper, kg N/ha)")
nun <- sum(rf1c$value[rf1c$measure == "unfertilised plots"]); add("rfae_unfert_plots", nun, "RF1c unfertilised training plots, all waves", fm(nun, 0))
if (nun + nfe != ntr) stop("RF1c: fertilised + unfertilised plots (", nun + nfe, ") differ from training plots (", ntr, ")", call. = FALSE)
lp <- h5 |> dplyr::filter(wave == "pooled", model %in% names(mk)); if (nrow(lp) != 3) stop("H5: expected 3 pooled linear estimates", call. = FALSE)
addn("ae_lin_pooled_min", min(lp$estimate), 1, note = "H5 pooled AE, min over regression, matching, entropy balancing"); addn("ae_lin_pooled_max", max(lp$estimate), 1, note = "H5 pooled max")
# 13f. 2050 yield-N curves, exponential vs forest (03q; SR6b): change at N = 100 kg/ha, min-max over the three areas
n50 <- 100   # N rate (kg N/ha) at which the 2050 changes are read; printed as {{s50_N}}
rc5 <- tb("RC5_curves_2050_shapes.csv") |> dplyr::filter(N == n50)
add("s50_N", n50, "N rate at which the RC5 2050 changes are read (kg N/ha)")
if (nrow(rc5) != 2 * 3 * 4) stop("RC5: expected 24 rows at N = 100 (2 forms x 3 areas x 4 scenarios), found ", nrow(rc5), call. = FALSE)
w5 <- rc5 |> dplyr::select(form, area, scenario, yield) |> tidyr::pivot_wider(names_from = scenario, values_from = yield)
cmp <- list(rain = c("2050, no El Nino", "now, no El Nino"), en = c("2050, El Nino", "now, El Nino"), enx = c("2050, El Nino", "now, no El Nino"))
rain_abs <- numeric(0)
for (fo in c("exponential", "random forest")) for (cn in names(cmp)) {
  x <- w5 |> dplyr::filter(form == fo); ch <- 100 * (x[[cmp[[cn]][1]]] / x[[cmp[[cn]][2]]] - 1)
  if (length(ch) != 3 || anyNA(ch)) stop("RC5: expected 3 areas for ", fo, " ", cn, call. = FALSE)
  k <- paste0("s50_", if (fo == "exponential") "exp" else "rf", "_", cn)
  addn(paste0(k, "_min"), min(ch), 0, TRUE, note = paste("RC5 N = 100:", cmp[[cn]][1], "vs", cmp[[cn]][2], "(%), min over areas"))
  addn(paste0(k, "_max"), max(ch), 0, TRUE, note = "RC5 max over areas")
  if (cn == "rain") rain_abs <- c(rain_abs, abs(ch)) }
# final fix wave (M2): largest |change| from 2050 rainfall alone, both forms and all areas, one decimal (the 0-decimal keys print 0)
addn("s50_rain_yield_absmax", max(rain_abs), 1, note = "RC5 N = 100: max |2050 no El Nino vs now no El Nino| (%) over both forms and 3 areas")
rc5b <- tb("RC5b_scenarios_2050_shapes.csv")
cvr <- function(sc) rc5b$dekcv_JFM[rc5b$scenario == sc]
addn("s50_cv_now_en_min", min(cvr("now, El Nino")), 2, note = "RC5b dekadal CV Jan-Mar, now El Nino, min over areas"); addn("s50_cv_now_en_max", max(cvr("now, El Nino")), 2, note = "RC5b")
addn("s50_cv_2050_en_min", min(cvr("2050, El Nino")), 2, note = "RC5b 2050 El Nino CV (90th percentile), min"); addn("s50_cv_2050_en_max", max(cvr("2050, El Nino")), 2, note = "RC5b")
rr <- 100 * (rc5b$rain_JFM_mm[rc5b$scenario == "2050, no El Nino"] / rc5b$rain_JFM_mm[rc5b$scenario == "now, no El Nino"] - 1)
addn("s50_rain_min", min(rr), 0, note = "RC5b 2050 vs now Jan-Mar rain (%), min over areas"); addn("s50_rain_max", max(rr), 0, note = "RC5b max")
add("s50_cv_pct", 100 * cfg$response$rain2050_cv_pct, "config response: rain2050_cv_pct (percentile)")
add("s50_year_held", cfg$response$shapes_year, "config response: shapes_year (both forms)")
rc5c <- tb("RC5c_shapes_2050_fit.csv"); bt <- one(rc5c |> dplyr::filter(part == "exponential", term == "t"), "RC5c t")$estimate
addn("s50_exp_offset_pct", 100 * (1 - exp(bt * (cfg$response$shapes_year - 2017) / 10)), 0, note = "RC5c: exponential curves with year at shapes_year lie this % below RV11 (year 2017)")
add("s50_rf_boot", one(rc5c |> dplyr::filter(term == "refits used"), "RC5c refits")$estimate, "RC5c forest refits")
# final fix wave (M1, 2026-12-20): numbers that were typed in Methods and SI captions
add("s50_exp_draws", one(rc5c |> dplyr::filter(part == "exponential", term == "draws"), "RC5c draws")$estimate, "RC5c exponential model draws")
add("rc_nsim", cfg$response$nsim, "config response: nsim (model draws for the response-curve bands)")
kx <- one(tb("RV11_shape_choice.csv") |> dplyr::filter(shape == "exponential"), "RV11 exponential k")$k
k5 <- one(rc5c |> dplyr::filter(part == "exponential", grepl("^k \\(", term)), "RC5c k")$estimate
if (kx != k5) stop("k of the exponential response differs between RV11 (", kx, ") and RC5c (", k5, ")", call. = FALSE)
add("shape_k", kx, "RV11_shape_choice: k of the exponential response (kg N/ha), same in RC5c")
nw <- length(unique(l4$wave)); wd <- c("one", "two", "three", "four", "five", "six", "seven", "eight", "nine")
if (nw > length(wd)) stop("more than nine survey waves: extend the word list", call. = FALSE)
add("n_waves_word", nw, "number of survey waves in L4, as a word", wd[nw])
# 13g. Fig 5 IHPS with a plot random effect (RV13; personal report)
rv13 <- tb("RV13_panel_plot_variance.csv")
pr <- one(rv13 |> dplyr::filter(plot_key == "plot_key", level == "Plot"), "RV13 plot")
addn("rv13_plot_share", pr$share_pct, 1, note = "RV13 plot share (%), corrected key"); add("rv13_plot_var", signif(pr$variance, 2), "RV13 plot variance", format(signif(pr$variance, 2)))
add("rv13_plots", pr$plots, "RV13", fm(pr$plots, 0)); add("rv13_plot_keys", pr$plot_keys, "RV13 distinct plots (corrected key)", fm(pr$plot_keys, 0))
add("rv13_repeated", pr$plots_in_2plus_waves, "RV13 plots in 2+ waves (corrected key)"); add("rv13_singular", pr$singular, "RV13 lme4 singular flag")
p9 <- one(rv13 |> dplyr::filter(plot_key == "plot_key_rv9", level == "Plot"), "RV13 rv9 plot")
addn("rv13_rv9_plot_share", p9$share_pct, 1, note = "RV13 plot share (%), RV9 key (check)"); add("rv13_rv9_plot_keys", p9$plot_keys, "RV13 RV9 key", fm(p9$plot_keys, 0))
add("rv13_rv9_repeated", p9$plots_in_2plus_waves, "RV13 RV9-key plots in 2+ waves"); addn("rv13_rv9_lrt_p", p9$lrt_p, 2, note = "RV13 LRT P, RV9 key")

# ---- 14. NF round 3 (2026-12-20, task 4): yield-model choice (RC1, RC6), model-based AE-N (MA1, MA1c), causal forest (CF1) ---
# 14a. model choice: spatial-block CV RMSE of M1-M6 (03f RC1) and the out-of-fold bias of each model (RC6). mc_* keys.
rc1 <- tb("RC1_model_choice.csv"); rc6 <- tb("RC6_oof_bias.csv")
mods <- paste0("M", 1:6)
if (!setequal(rc1$model, mods)) stop("RC1: expected models M1-M6, found ", paste(rc1$model, collapse = ", "), call. = FALSE)
if (any(rc1$failed_blocks > 0)) stop("RC1: a model has failed CV blocks; the text assumes complete CVs (check 03f)", call. = FALSE)
cand <- rc1 |> dplyr::filter(candidate)
pick <- one(rc1 |> dplyr::filter(chosen), "RC1 chosen")
add("mc_pick", pick$model, "RC1 chosen model (prediction pick, Fig 8 counterfactual)")
add("mc_tie_target", pick$tie_break_target, "RC1 tie_break_target (config response)")
for (tg in c("0N", "0N_reweighted", "fertilised")) {
  v <- unique(rc1[[paste0("pick_if_", tg)]]); if (length(v) != 1 || is.na(v)) stop("RC1 pick_if_", tg, " not one value", call. = FALSE)
  add(paste0("mc_pick_if_", tg), v, paste("RC1 pick if the tie-break target were", tg)) }
cm <- unique(rc1$curve_model); if (length(cm) != 1) stop("RC1 curve_model not one value", call. = FALSE)
add("mc_curve_model", cm, "RC1 curve model (RC2-RC4; config response: curve_model_candidates)")
add("mc_candidates", paste(sort(cand$model), collapse = ";"), "RC1 candidates", paste(sort(cand$model), collapse = ", "))
add("mc_blocks", cfg$response$cv_blocks, "config response: cv_blocks (k-means spatial blocks)")
add("mc_tol_pct", 100 * cfg$response$pick_tol, "config response: pick_tol, in % of the lowest RMSE")
add("mc_n_tied", sum(cand$tie), "RC1 candidates tied within pick_tol")
for (m in mods) { x <- one(rc1 |> dplyr::filter(model == m), paste("RC1", m))
  addn(paste0("mc_rmse_", m), x$rmse, 0, note = "RC1 spatial-block CV RMSE (kg/ha)")
  addn(paste0("mc_rmse_vs_best_", m), x$rmse_vs_best_pct, 2, note = "RC1 RMSE above the best candidate (%)") }
addn("mc_rmse_cand_min", min(cand$rmse), 0, note = "RC1 lowest candidate RMSE"); addn("mc_rmse_cand_max", max(cand$rmse), 0, note = "RC1 highest candidate RMSE")
addn("mc_rmse_spread_pct", max(cand$rmse_vs_best_pct), 2, note = "RC1 largest RMSE gap to the best candidate (%)")
# final review m2: the sentence about the baseline M1 is written from the data, so it holds in the main run and in a variant
m1_ <- one(rc1 |> dplyr::filter(model == "M1"), "RC1 M1")
add("mc_m1_phrase", m1_$rmse, "RC1: how the baseline M1 compares with the best candidate (lowest of all models, or within x% of the best candidate)",
    if (m1_$model == rc1$model[which.min(rc1$rmse)]) paste0("had the lowest RMSE of all (", fm(m1_$rmse, 0), " kg ha^^\u2212\u0031^^)")
    else paste0("was within ", fm(abs(m1_$rmse_vs_best_pct), 2), "% of the best candidate (", fm(m1_$rmse, 0), " kg ha^^\u2212\u0031^^)"))
# out-of-fold bias = mean(predicted - observed), kg/ha, pooled, three targets (RC6)
tkey <- c("0N plots" = "0n", "0N plots reweighted to fertilised" = "0nw", "fertilised plots at observed N" = "fert")
r6p <- rc6 |> dplyr::filter(group == "pooled")
for (tg in names(tkey)) {
  rt <- r6p |> dplyr::filter(target == tg)
  if (!setequal(rt$model, mods)) stop("RC6 pooled ", tg, ": models missing", call. = FALSE)
  if (anyNA(rt$bias) || any(rt$n_no_pred > 0)) stop("RC6 pooled ", tg, ": missing out-of-fold predictions", call. = FALSE)
  for (m in mods) { x <- one(rt |> dplyr::filter(model == m), paste("RC6", m, tg))
    addn(paste0("mc_bias_", tkey[[tg]], "_", m), x$bias, 0, TRUE, note = paste("RC6 pooled out-of-fold bias (kg/ha),", tg))
    addn(paste0("mc_biaspct_", tkey[[tg]], "_", m), x$bias_pct, 1, TRUE, note = paste("RC6 pooled out-of-fold bias (% of observed mean),", tg)) }
  x <- rt[1, ]
  if (length(unique(rt$n)) != 1 || length(unique(round(rt$mean_obs, 6))) != 1) stop("RC6 ", tg, ": n or observed mean differs between models", call. = FALSE)
  add(paste0("mc_n_", tkey[[tg]]), x$n, paste("RC6 plots,", tg), fm(x$n, 0))
  addn(paste0("mc_obs_", tkey[[tg]]), x$mean_obs, 0, note = paste("RC6 observed mean yield (kg/ha),", tg))
  if (tkey[[tg]] == "0nw") addn("mc_ess_0nw", x$ess, 0, note = "RC6 effective sample size of the entropy-balancing weights")
  cb <- rt |> dplyr::filter(model %in% cand$model, model != pick$model)
  addn(paste0("mc_bias_", tkey[[tg]], "_other_absmin"), min(abs(cb$bias)), 0, note = paste("RC6 smallest |bias| of the other candidates,", tg))
  addn(paste0("mc_bias_", tkey[[tg]], "_other_absmax"), max(abs(cb$bias)), 0, note = paste("RC6 largest |bias| of the other candidates,", tg))
  ca <- rt |> dplyr::filter(model %in% cand$model)
  add(paste0("mc_bias_", tkey[[tg]], "_absmax_model"), ca$model[which.max(abs(ca$bias))], paste("RC6 candidate with the largest |bias|,", tg)) }
add("mc_n_all", sum(r6p$n[r6p$model == "M1" & r6p$target %in% c("0N plots", "fertilised plots at observed N")]), "RC6 plots in the 03f sample (0N + fertilised)",
    fm(sum(r6p$n[r6p$model == "M1" & r6p$target %in% c("0N plots", "fertilised plots at observed N")]), 0))
# by wave and region, chosen model, 0N plots (unweighted)
for (gp in c("wave", "region")) { x <- rc6 |> dplyr::filter(group == gp, model == pick$model, target == "0N plots")
  if (nrow(x) == 0 || anyNA(x$bias)) stop("RC6: no ", gp, " rows for the chosen model", call. = FALSE)
  addn(paste0("mc_bias_0n_pick_", gp, "_min"), min(x$bias), 0, TRUE, note = paste("RC6 chosen model, 0N plots, min over", gp))
  addn(paste0("mc_bias_0n_pick_", gp, "_max"), max(x$bias), 0, TRUE, note = paste("RC6 chosen model, 0N plots, max over", gp)) }
g6 <- cfg$response$gam; if (is.null(g6$k_N) || is.null(g6$k_R) || is.null(g6$k_xy)) stop("config response: gam needs k_N, k_R, k_xy", call. = FALSE)
add("mc_gam_kN", g6$k_N, "config response: gam: k_N"); add("mc_gam_kR", g6$k_R, "config response: gam: k_R"); add("mc_gam_kxy", g6$k_xy, "config response: gam: k_xy")
if (is.null(cfg$climate$model$mesh_cutoff_km)) stop("config climate: model: mesh_cutoff_km missing", call. = FALSE)
add("mc_mesh_cutoff_km", cfg$climate$model$mesh_cutoff_km, "config climate: model: mesh_cutoff_km (sdmTMB mesh, M2-M4)")
add("mc_rf_trees", cfg$weather_retest$rf_trees, "config weather_retest: rf_trees (M5)"); add("mc_rf_min_node", cfg$weather_retest$rf_min_node, "config weather_retest: rf_min_node (M5)")
# 14b. spatial-model counterfactual AE-N (03r MA1): main = chosen model with draw CI; sensitivity = the other candidates (points)
ma1 <- tb("MA1_model_ae.csv"); ma1c <- tb("MA1c_model_ae_fit.csv")
mm <- ma1 |> dplyr::filter(role == "main")
if (length(unique(mm$model)) != 1 || unique(mm$model) != pick$model) stop("MA1 main model (", paste(unique(mm$model), collapse = ","), ") differs from the RC1 pick (", pick$model, "): rerun 03r", call. = FALSE)
for (w in c("2010", "2013", "2016", "2019", "2024", "pooled")) { x <- one(mm |> dplyr::filter(wave == w), paste("MA1 main", w))
  addci(paste0("ma_", w), x$estimate, x$ci_low, x$ci_high, 1, FALSE, "MA1 spatial-model counterfactual AE-N (kg/kg), chosen model, 95% CI from parameter draws") }
mw <- mm |> dplyr::filter(wave != "pooled")
addn("ma_min", min(mw$estimate), 1, note = "MA1 main, min over waves"); addn("ma_max", max(mw$estimate), 1, note = "MA1 main, max over waves")
add("ma_fert_plots", one(mm |> dplyr::filter(wave == "pooled"), "MA1 n")$plots, "MA1 fertilised plots with a per-plot AE", fm(one(mm |> dplyr::filter(wave == "pooled"), "MA1 n")$plots, 0))
add("ma_nsim", one(mm |> dplyr::filter(wave == "pooled"), "MA1 draws")$n_draws, "MA1 draws for the CI: parameter draws, or successful spatial-block bootstrap refits when the pick is the random forest (M5)")
ms <- ma1 |> dplyr::filter(role == "sensitivity", wave == "pooled")
for (m in ms$model) addn(paste0("ma_sens_", m), ms$estimate[ms$model == m], 1, note = paste("MA1 sensitivity, pooled AE-N of", m, "(point estimate)"))
# fix round 1 of R4-2: ma_sens_* and ma_all_* run over the counterfactual CANDIDATES (RC1 candidate = TRUE); a benchmark
# row without an N slope (M5 with fit_sample = fertilised) keeps only its own key ma_sens_<id>
ms_c <- ms |> dplyr::filter(model %in% rc1$model[rc1$candidate])
if (!nrow(ms_c)) stop("MA1: no sensitivity row of a counterfactual candidate", call. = FALSE)
addn("ma_sens_min", min(ms_c$estimate), 1, note = "MA1 sensitivity pooled, min over the other counterfactual candidates"); addn("ma_sens_max", max(ms_c$estimate), 1, note = "MA1 sensitivity pooled, max over the other counterfactual candidates")
ma_all <- c(one(mm |> dplyr::filter(wave == "pooled"), "MA1 pooled")$estimate, ms_c$estimate)
addn("ma_all_min", min(ma_all), 1, note = "MA1 pooled AE-N, min over all candidate models (main + sensitivity)"); addn("ma_all_max", max(ma_all), 1, note = "MA1 pooled AE-N, max over all candidates")
mcp <- function(meas) as.numeric(one(ma1c |> dplyr::filter(part == "settings", measure == meas), paste("MA1c", meas))$value)
if (mcp("fertilised plots") != one(mm |> dplyr::filter(wave == "pooled"), "MA1 n")$plots) stop("MA1c fertilised plots differ from MA1", call. = FALSE)
ae_pick <- function(tg) { m <- unique(rc1[[paste0("pick_if_", tg)]]); if (m == pick$model) one(mm |> dplyr::filter(wave == "pooled"), "MA1")$estimate else ms$estimate[ms$model == m] }
for (tg in c("0N_reweighted", "fertilised")) addn(paste0("ma_pooled_if_", tg), ae_pick(tg), 1, note = paste("MA1 pooled AE-N of the model picked under tie-break target", tg))
# 14c. causal forest (03r CF1): average partial effect by wave and pooled, 95% CI (estimate +/- 1.96 SE, EA clusters)
cf1 <- tb("CF1_causal_forest_ae.csv")
for (w in c("2010", "2013", "2016", "2019", "2024", "pooled")) { x <- one(cf1 |> dplyr::filter(wave == w), paste("CF1", w))
  addci(paste0("cf_", w), x$estimate, x$ci_low, x$ci_high, 1, FALSE, "CF1 causal-forest average partial effect of N (kg/kg), 95% CI") }
cw <- cf1 |> dplyr::filter(wave != "pooled")
addn("cf_min", min(cw$estimate), 1, note = "CF1 min over waves"); addn("cf_max", max(cw$estimate), 1, note = "CF1 max over waves")
cfp <- one(cf1 |> dplyr::filter(wave == "pooled"), "CF1 pooled")
add("cf_fert_plots", cfp$plots, "CF1 fertilised plots (pooled)", fm(cfp$plots, 0)); add("cf_trees", cfp$trees, "CF1 trees", fm(cfp$trees, 0))
add("cf_clusters", cfp$clusters, "CF1 EA clusters", fm(cfp$clusters, 0))
cfm <- function(meas) as.numeric(one(ma1c |> dplyr::filter(part == "causal forest", measure == meas), paste("MA1c", meas))$value)
add("cf_plots", cfm("plots"), "MA1c causal-forest plots (fertilised and unfertilised)", fm(cfm("plots"), 0))
if (cfm("fertilised plots") != cfp$plots) stop("MA1c causal-forest fertilised plots differ from CF1", call. = FALSE)
addn("cf_cal_mean", cfm("mean.forest.prediction (estimate)"), 2, note = "MA1c grf::test_calibration mean.forest.prediction"); addn("cf_cal_mean_se", cfm("mean.forest.prediction (SE)"), 2, note = "MA1c SE")
addn("cf_cal_diff", cfm("differential.forest.prediction (estimate)"), 2, note = "MA1c grf::test_calibration differential.forest.prediction"); addn("cf_cal_diff_se", cfm("differential.forest.prediction (SE)"), 2, note = "MA1c SE")
addn("cf_minus_ma_pooled", cfp$estimate - one(mm |> dplyr::filter(wave == "pooled"), "MA1")$estimate, 1, note = "CF1 pooled minus MA1 main pooled (kg/kg)")
addn("ma_minus_cf_pooled", one(mm |> dplyr::filter(wave == "pooled"), "MA1")$estimate - cfp$estimate, 1, note = "MA1 main pooled minus CF1 pooled (kg/kg)")
# 14d. fix round 1 (review I1-I5, m7, m8): the pick named generically, its biases, the sdmTMB comparison, and a guard on
# every claim the text makes about these tables (text_claims_check in lib: stop in the main run, NOTE + errors.csv in a variant)
RC_TEXT_NAME <- c(M1 = "linear model", M2 = "spatial mixed model without a varying N slope",
                  M3 = "spatial mixed model with a varying N slope (district locations)",
                  M4 = "spatial mixed model with a varying N slope (EA locations)", M5 = "random forest", M6 = "geo-additive model")
add("mc_pick_name", pick$model, "plain-words name of the RC1 pick (RC_TEXT_NAME in 06)", RC_TEXT_NAME[[pick$model]])
add("mc_pick_label", pick$model, "RC1 label of the pick", pick$label)
for (tg in names(tkey)) { x <- one(r6p |> dplyr::filter(target == tg, model == pick$model), paste("RC6 pick", tg))
  addn(paste0("mc_bias_", tkey[[tg]], "_pick"), x$bias, 0, TRUE, note = paste("RC6 pooled out-of-fold bias of the pick (kg/ha),", tg))
  addn(paste0("mc_biaspct_", tkey[[tg]], "_pick"), x$bias_pct, 1, TRUE, note = paste("RC6 pooled out-of-fold bias of the pick (%),", tg)) }
w6 <- rc6 |> dplyr::filter(group == "wave", model == pick$model, target == "0N plots")
for (w in c("2010", "2013", "2016", "2019", "2024")) addn(paste0("mc_bias_0n_pick_", w), one(w6 |> dplyr::filter(as.character(level) == w), paste("RC6 pick wave", w))$bias, 0, TRUE,
                                                          note = paste("RC6 out-of-fold bias of the pick on 0N plots,", w, "(kg/ha)"))
sdm <- c("M2", "M3", "M4")
b0w <- r6p |> dplyr::filter(target == "0N plots reweighted to fertilised", model %in% sdm); bfe <- r6p |> dplyr::filter(target == "fertilised plots at observed N", model %in% sdm)
addn("mc_bias_0nw_sdm_min", min(b0w$bias), 0, TRUE, note = "RC6 reweighted 0N bias, min over M2-M4"); addn("mc_bias_0nw_sdm_max", max(b0w$bias), 0, TRUE, note = "RC6 max over M2-M4")
addn("mc_bias_fert_sdm_min", min(bfe$bias), 0, TRUE, note = "RC6 fertilised-plot bias, min over M2-M4"); addn("mc_bias_fert_sdm_max", max(bfe$bias), 0, TRUE, note = "RC6 max over M2-M4")
ae_mod <- c(stats::setNames(one(mm |> dplyr::filter(wave == "pooled"), "MA1")$estimate, pick$model), stats::setNames(ms$estimate, ms$model))
if (!all(sdm %in% names(ae_mod))) stop("MA1: pooled AE-N missing for an sdmTMB model", call. = FALSE)
addn("ma_sdm_min", min(ae_mod[sdm]), 1, note = "MA1 pooled AE-N, min over M2-M4"); addn("ma_sdm_max", max(ae_mod[sdm]), 1, note = "MA1 pooled AE-N, max over M2-M4")
# final fix (2026-12-21, review I4/I5): cross-validated R^2 of the out-of-fold predictions (RC1 cv_r2, cv_r2_0N) and the
# sdmTMB convergence checks of the full-sample fits (RC1 / MA1 sanity_ok, sanity_flags)
if (!all(c("cv_r2", "cv_r2_0N", "sanity_ok", "sanity_flags") %in% names(rc1))) stop("RC1 lacks cv_r2 / sanity columns: rerun 03f", call. = FALSE)
if (!all(c("sanity_ok", "sanity_flags") %in% names(ma1))) stop("MA1 lacks sanity columns: rerun 03r", call. = FALSE)
for (m in mods) { x <- one(rc1 |> dplyr::filter(model == m), paste("RC1", m))
  addn(paste0("mc_cv_r2_", m), x$cv_r2, 2, note = "RC1 cross-validated R2 (1 - SSE/SST, out-of-fold), all plots")
  addn(paste0("mc_cv_r2_0n_", m), x$cv_r2_0N, 2, note = "RC1 cross-validated R2 (1 - SSE/SST, out-of-fold), 0N plots") }
addn("mc_cv_r2_cand_min", min(cand$cv_r2), 2, note = "RC1 cv_r2, min over candidates"); addn("mc_cv_r2_cand_max", max(cand$cv_r2), 2, note = "RC1 cv_r2, max over candidates")
addn("mc_cv_r2_0n_cand_min", min(cand$cv_r2_0N), 2, note = "RC1 cv_r2_0N, min over candidates"); addn("mc_cv_r2_0n_cand_max", max(cand$cv_r2_0N), 2, note = "RC1 cv_r2_0N, max over candidates")
addn("mc_cv_r2_pick", pick$cv_r2, 2, note = "RC1 cv_r2 of the pick"); addn("mc_cv_r2_0n_pick", pick$cv_r2_0N, 2, note = "RC1 cv_r2_0N of the pick")
rk <- rank(cand$rmse, ties.method = "min")[cand$model == pick$model]
RANK_WORD <- c("first", "second", "third", "fourth", "fifth", "sixth")
# round 4 task 2 (owner R4-2, 2026-12-21): fit sample of the counterfactual models (RC1, MA1, MA1c: config response:
# fit_sample). fertilised = 0N plots never in the fits; the 0N yield is extrapolated below the window.
fs_rc1 <- unique(rc1$fit_sample); fs_ma1 <- unique(ma1$fit_sample)
if (length(fs_rc1) != 1 || length(fs_ma1) != 1 || fs_rc1 != fs_ma1 || fs_rc1 != cfg$response$fit_sample)
  stop("fit_sample differs between RC1 (", paste(fs_rc1, collapse = ","), "), MA1 (", paste(fs_ma1, collapse = ","), ") and config (", cfg$response$fit_sample, "): rerun 03f and 03r", call. = FALSE)
add("mc_fit_sample", fs_rc1, "RC1 / MA1 fit sample of the counterfactual models (config response: fit_sample)")
n_fit_rc1 <- unique(rc1$n_fit); if (length(n_fit_rc1) != 1 || n_fit_rc1 != mcp("plots in the model fits")) stop("RC1 n_fit differs from MA1c", call. = FALSE)
add("mc_n_fit", n_fit_rc1, "RC1 plots in the full-sample fit of the counterfactual models", fm(n_fit_rc1, 0))
addn("ma_lowest_fit_n", mcp("lowest fitted N (kg/ha)"), 0, note = "MA1c lowest N rate among the plots of the model fits (kg N/ha)")
for (m in mods) addn(paste0("mc_cv_r2_fert_", m), one(rc1 |> dplyr::filter(model == m), paste("RC1", m))$cv_r2_fert, 2, note = "RC1 cross-validated R2, fertilised plots")
# final review I2: three decimals, so a narrow range does not print as "0.21-0.21"
addn("mc_cv_r2_fert_cand_min", min(cand$cv_r2_fert), 3, note = "RC1 cv_r2_fert, min over candidates"); addn("mc_cv_r2_fert_cand_max", max(cand$cv_r2_fert), 3, note = "RC1 cv_r2_fert, max over candidates")
add("mc_pick_rank", rk,"RC1 rank of the pick among the candidates by CV RMSE (1 = lowest)", RANK_WORD[rk])
add("mc_n_cand", nrow(cand), "RC1 number of candidate models", fm(nrow(cand), 0))
# rank of the pick by |bias| among the candidates, largest first (personal report: variant-safe wording, final review note)
for (tg in c("0N plots reweighted to fertilised", "fertilised plots at observed N")) {
  b <- r6p |> dplyr::filter(target == tg, model %in% cand$model)
  k <- rank(-abs(b$bias), ties.method = "min")[b$model == pick$model]
  add(paste0("mc_bias_rank_", if (grepl("reweighted", tg)) "0nw" else "fert"), k, paste("RC6: rank of the pick by |pooled bias| among the candidates (1 = largest),", tg),
      if (k == 1) "the largest" else paste("the", RANK_WORD[k], "largest")) }
san_sdm <- rc1 |> dplyr::filter(model %in% sdm)
add("mc_sdm_sanity_failed", sum(!san_sdm$sanity_ok), "RC1: sdmTMB full-sample fits (M2-M4) that failed sdmTMB::sanity()")
ma_san <- ma1 |> dplyr::filter(model %in% sdm) |> dplyr::distinct(model, sanity_ok)
# m7: production-function threshold checks (config burke_type: soc_fixed); the lower one has no estimate in B1 (03g: < 50 plots in a regime)
sf <- sort(as.numeric(unlist(cfg$burke_type$soc_fixed))); if (length(sf) != 2) stop("config burke_type: soc_fixed needs two thresholds", call. = FALSE)
add("pf_fixed_lo", sf[1], "config burke_type: soc_fixed, lower (g/kg)"); add("pf_fixed_hi", sf[2], "config burke_type: soc_fixed, upper (g/kg)")
bts <- tb("B1_burke_type_threshold_sens.csv")
# m8: N rates of the measured sources against nearby IHS plots (F1b; the text says the sources applied more N)
for (s in names(dk)) { x <- one(f1 |> dplyr::filter(source == f1_lab(s), variable == "N_rate"), paste("F1b N", s))
  addn(paste0("f1b_", dk[[s]], "_N_src"), x$source_median, 0, note = "F1b source median N rate (kg N/ha)") }
fN <- f1 |> dplyr::filter(source %in% unname(f1_src), variable == "N_rate")
mfe <- r6p |> dplyr::filter(target == "fertilised plots at observed N"); m0w <- r6p |> dplyr::filter(target == "0N plots reweighted to fertilised")
# round 4 (R4-2): parametric candidates (smooth N response continued below the window) vs the forest (constant below it)
# fix round 1 of R4-2: every slope-based model (M1-M4, M6, i.e. all but RC_NO_SLOPE) vs the observed 0N plots
slope_m <- setdiff(mods, RC_NO_SLOPE)
m0n_sl <- r6p |> dplyr::filter(target == "0N plots", model %in% slope_m); m0w_sl <- m0w |> dplyr::filter(model %in% slope_m)
if (nrow(m0n_sl) != length(slope_m)) stop("RC6: pooled 0N rows missing for a slope-based model", call. = FALSE)
# fix round 2 (review minor 8): the text says "under-predicted by", so only absolute values are written (signed slope keys removed)
addn("mc_bias_0n_slope_absmin", min(abs(m0n_sl$bias)), 0, note = "RC6 pooled |0N bias|, min over M1-M4, M6 (kg/ha)")
addn("mc_bias_0n_slope_absmax", max(abs(m0n_sl$bias)), 0, note = "RC6 pooled |0N bias|, max over M1-M4, M6 (kg/ha)")
addn("mc_biaspct_0n_slope_absmin", min(abs(m0n_sl$bias_pct)), 0, note = "RC6 pooled |0N bias| (% of observed), min over M1-M4, M6")
addn("mc_biaspct_0n_slope_absmax", max(abs(m0n_sl$bias_pct)), 0, note = "RC6 pooled |0N bias| (% of observed), max over M1-M4, M6")
addn("mc_bias_0nw_slope_absmin", min(abs(m0w_sl$bias)), 0, note = "RC6 pooled |reweighted 0N bias|, min over M1-M4, M6")
addn("mc_bias_0nw_slope_absmax", max(abs(m0w_sl$bias)), 0, note = "RC6 pooled |reweighted 0N bias|, max over M1-M4, M6")
addn("mc_bias_0n_M5_abs", abs(one(r6p |> dplyr::filter(target == "0N plots", model == "M5"), "RC6 M5 0N")$bias), 0, note = "RC6 pooled |0N bias| of the forest M5 (kg/ha); the text says over-predicted (guard below)")
x_ <- one(r6p |> dplyr::filter(target == "0N plots", model == pick$model), "RC6 pick 0N")
addn("mc_bias_0n_pick_abs", abs(x_$bias), 0, note = "RC6 pooled |0N bias| of the pick (kg/ha)"); addn("mc_biaspct_0n_pick_abs", abs(x_$bias_pct), 1, note = "RC6 pooled |0N bias| of the pick (%)")
# candidate set and benchmark (review important 1, fix round 2): read from RC1 (config response: counterfactual_candidates)
list_words <- function(v) if (length(v) == 1) v else paste(paste(v[-length(v)], collapse = ", "), "and", v[length(v)])
add("mc_cand_list", paste(sort(cand$model), collapse = ";"), "RC1 counterfactual candidates (config response: counterfactual_candidates)", list_words(sort(cand$model)))
bench <- sort(setdiff(rc1$model[!rc1$candidate], "M1"))
add("mc_bench_list", paste(bench, collapse = ";"), "RC1 models that are neither candidates nor the baseline M1 (benchmarks)", if (length(bench)) list_words(bench) else "none")
ma_m5 <- ms |> dplyr::filter(model == "M5")
claims <- c(
  "the prediction pick is M6, the geo-additive model the text describes (flat AE across waves by construction)" = pick$model == "M6",
  "the random forest M5 is not a counterfactual candidate (no N slope; fix round 1 of R4-2)" = !rc1$candidate[rc1$model == "M5"],
  "all candidates tied within pick_tol" = all(cand$tie),
  "the pick under-predicts the yield of 0N plots in every wave and region" = all(w6$bias < 0) &&
    all((rc6 |> dplyr::filter(group == "region", model == pick$model, target == "0N plots"))$bias < 0),
  "the baseline M1 is also within pick_tol of the best candidate" = rc1$rmse_vs_best_pct[rc1$model == "M1"] <= 100 * cfg$response$pick_tol,
  # final review m2: "lowest of all" is no longer claimed (it fails in the no-ox-cart variant); the text key mc_m1_phrase follows the data
  "the cross-validated R2 range of the candidates on fertilised plots is printed as two different values" = res_so_far("mc_cv_r2_fert_cand_min") != res_so_far("mc_cv_r2_fert_cand_max"),
  # final review I1: the manuscript and its SI cite no internal (personal) report
  "the manuscript and the SI sources contain no mention of a personal report" =
    !any(grepl("personal report", c(readLines(p("pfpn_manuscript", "drafts", "src", "NF_analysis_PFPN_Malawi.md"), encoding = "UTF-8", warn = FALSE),
                                     readLines(p("pfpn_manuscript", "drafts", "src", "NF_analysis_PFPN_Malawi_SI.md"), encoding = "UTF-8", warn = FALSE)), ignore.case = TRUE)),
  "the Methods sentences on the crop-cut surveys follow config fig1_main_crop_cut (pooled: Fig. 1 pools them; detail: Fig. 1 shows them apart)" =
    grepl(if (f1main == "pooled") "Fig. 1 and the other figures pool" else "Table 1 and Fig. 1 show", res_so_far("fig1_methods_sentence"), fixed = TRUE) &&
    grepl(if (f1main == "pooled") "pooled as one source in Fig. 1" else "and in Fig. 1,", res_so_far("fig1_cc_shown_phrase"), fixed = TRUE),
  "every slope-based model (M1-M4, M6) under-predicts the yield of 0N plots, raw and reweighted" = all(m0n_sl$bias < 0) && all(m0w_sl$bias < 0),
  "reweighting reduces but does not remove the 0N bias of every slope-based model (|reweighted| < |raw|, reweighted still < 0)" =
    all(abs(m0w_sl$bias[match(slope_m, m0w_sl$model)]) < abs(m0n_sl$bias[match(slope_m, m0n_sl$model)])) && all(m0w_sl$bias < 0),
  "the benchmark set is exactly the slope-less forest M5" = identical(bench, "M5"),
  "the counterfactual candidates are M2, M3, M4 and M6 (named in Results, Methods and SI)" = identical(sort(cand$model), c("M2", "M3", "M4", "M6")),
  "the forest benchmark M5 over-predicts the yield of 0N plots" = r6p$bias[r6p$target == "0N plots" & r6p$model == "M5"] > 0,
  "the reweighted 0N target gives the same pick; the fertilised target another" = unique(rc1$pick_if_0N_reweighted) == pick$model && unique(rc1$pick_if_fertilised) != pick$model,
  "some candidates have a negative cross-validated R2 on 0N plots" = min(cand$cv_r2_0N) < 0,
  "all three curve candidates (M3-M5) are within pick_tol of the best of them and the simplest (M3) is the curve model" =
    { cc_ <- rc1 |> dplyr::filter(model %in% c("M3", "M4", "M5")); all(cc_$rmse <= min(cc_$rmse) * (1 + cfg$response$pick_tol)) && unique(rc1$curve_model) == "M3" },
  "every counterfactual candidate lies above the three linear methods and the forest benchmark M5 below them (pooled)" =
    min(ma_all) > max(lp$estimate) && ma_m5$estimate < min(lp$estimate),
  "the causal forest lies below every counterfactual candidate and above the random forest (pooled)" = cfp$estimate < min(ma_all) &&
    cfp$estimate > one(rf1 |> dplyr::filter(scale == "level", wave == "pooled"), "RF1")$estimate,
  "the random forest and the causal forest use the same fertilised plots" = nfe == cfp$plots,
  "the lower fixed SOC threshold has no estimate and the upper one has five waves" = !any(bts$soc_threshold == sf[1]) && sum(bts$soc_threshold == sf[2]) == 5,
  "every measured source applied more N than the IHS plots near it (median)" = all(fN$source_median > fN$ihs_near_median),
  "the sdmTMB fits (M2-M4) did not all pass sdmTMB::sanity() (RC1 and MA1), so their AE-N is called indicative" =
    any(!san_sdm$sanity_ok) && any(!ma_san$sanity_ok),
  # final review minor 7: "no decline" for the random forest and the causal forest = the 2024 estimate is not below
  # the lower 95% bound of the 2010 estimate
  "the spatial random forest shows no decline (2024 estimate >= 2010 lower CI)" =
    one(rf1 |> dplyr::filter(scale == "level", wave == "2024"), "RF1 2024")$estimate >= one(rf1 |> dplyr::filter(scale == "level", wave == "2010"), "RF1 2010")$ci_low,
  "the causal forest shows no decline (2024 estimate >= 2010 lower CI)" =
    one(cf1 |> dplyr::filter(wave == "2024"), "CF1 2024")$estimate >= one(cf1 |> dplyr::filter(wave == "2010"), "CF1 2010")$ci_low,
  "the counterfactual CI comes from parameter draws (not an EA-clustered bootstrap): pick is not the random forest" = pick$model != "M5",
  # round 4 task 2 (R4-2): Methods say the counterfactual models are fitted on fertilised plots only, the 0N yield is
  # extrapolated below the lower end of the N window, and the 0N plots never entered a fit
  "the counterfactual models are fitted on fertilised plots only (fit_sample = fertilised in RC1, RC6 and MA1)" =
    fs_rc1 == "fertilised" && all(rc6$fit_sample == "fertilised") && all(ma1$fit_sample == "fertilised"),
  "the model fits hold only the fertilised plots (n_fit = fertilised plots with a per-plot AE)" =
    n_fit_rc1 == one(mm |> dplyr::filter(wave == "pooled"), "MA1 n")$plots,
  "the lowest fitted N rate is the lower end of the N window, so N = 0 is an extrapolation" =
    mcp("lowest fitted N (kg/ha)") >= nwin[1],
  # round 4 task 1 (R4-10, R4-11, R4-12): crop-cut label, main Fig 1 version, AIDI N basis, curve range
  "the pooled crop-cut label is `Crop-cut surveys 2022/23 and 2023/24` and F1b holds it" =
    identical(cc_lab$both, "Crop-cut surveys 2022/23 and 2023/24") && cc_lab$both %in% f1$source,
  "the main Fig 1 follows config fig1_main_crop_cut and the pooled caption names no survey separately" =
    f1main %in% c("pooled", "detail") && (f1main == "detail" || !grepl("EiA|AIDI", paste(res_so_far("fig1_cc_symbols"), res_so_far("fig1_cc_rows"), res_so_far("fig1_cc_privacy_detail")))),
  "the AIDI N rate basis in the captions is the one in config aidi: n_area" =
    grepl(if (cfg$aidi$n_area == "reported") "reported" else "GPS", res_so_far("aidi_area_note")),
  "the response curves run to the upper end of the N window (RC3 and RC4)" =
    max(tb("RC3_curves.csv")$N) == nwin[2] && max(n_grid_seq(cfg)) == nwin[2])
text_claims_check(claims, log_fun = function(msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = "text_claims", unit = Sys.getenv("PFPN_VARIANT", ""), file = "06_text_numbers.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f)) })

# ---- 15. NF round 4 task 3 (2026-12-21): AIDI on the GPS vs the reported area (A2_aidi_area_sensitivity, A3; R4-8/R4-9),
#          per-wave response curves of every model (RC7; R4-3). ar_ = AIDI area sensitivity, a3_ = GPS-trace checks, rc7_ = curves
ar <- tb("A2_aidi_area_sensitivity.csv"); a3 <- tb("A3_aidi_area_checks.csv")
akey <- c(reported = "rep", gps = "gps")
for (k in names(akey)) { x <- one(ar |> dplyr::filter(area == k), paste("A2 area", k))
  add(paste0("ar_", akey[[k]], "_fields"), x$fields, paste("A2_aidi_area_sensitivity: AIDI fields in the N window with yield > 0, N on the", k, "area"), fm(x$fields, 0))
  add(paste0("ar_", akey[[k]], "_sites"), x$sites, "A2_aidi_area_sensitivity: sites", fm(x$sites, 0))
  addci(paste0("ar_", akey[[k]], "_N"), x$N_rate_median, x$N_rate_low, x$N_rate_high, 1, FALSE, paste("A2 median N rate (95% CI), N on the", k, "area"))
  addci(paste0("ar_", akey[[k]], "_yield"), x$yield_median, x$yield_low, x$yield_high, 0, FALSE, paste("A2 median yield (95% CI), fields in the window on the", k, "area"))
  addci(paste0("ar_", akey[[k]], "_pfp"), x$pfp_median, x$pfp_low, x$pfp_high, 1, FALSE, paste("A2 median PFP-N (95% CI), N on the", k, "area")) }
ar_both <- unique(ar$fields_in_window_on_both); if (length(ar_both) != 1) stop("A2: fields_in_window_on_both not one value", call. = FALSE)
add("ar_both_fields", ar_both, "A2: AIDI fields in the N window on both areas", fm(ar_both, 0))
band_a <- as.numeric(unlist(cfg$aidi$area_ratio_band)); if (length(band_a) != 2) stop("config aidi: area_ratio_band needs two values", call. = FALSE)
if (!all(a3$band_low == band_a[1]) || !all(a3$band_high == band_a[2])) stop("A3 band differs from config aidi: area_ratio_band: rerun 01h", call. = FALSE)
add("a3_band_lo", band_a[1], "config aidi: area_ratio_band (lower)", format(band_a[1])); add("a3_band_hi", band_a[2], "config aidi: area_ratio_band (upper)", format(band_a[2]))
a3_sets <- c(malawi = "mw", analysed = "ana")
for (sn in names(a3_sets)) {
  x <- one(a3 |> dplyr::filter(set == sn), paste("A3", sn)); k <- paste0("a3_", a3_sets[[sn]])
  add(paste0(k, "_fields"), x$fields, paste("A3 fields,", x$fields_set), fm(x$fields, 0))
  add(paste0(k, "_both"), x$with_both_areas, "A3 fields with a GPS and a reported area", fm(x$with_both_areas, 0))
  add(paste0(k, "_outside"), x$outside_band, "A3 GPS / reported area outside the band", fm(x$outside_band, 0))
  addn(paste0(k, "_outside_pct"), x$outside_band_pct, 0, note = "A3 % of the fields with both areas outside the band")
  add(paste0(k, "_lt"), x$gps_lt_reported_band, "A3 GPS area below band_low x reported", fm(x$gps_lt_reported_band, 0))
  add(paste0(k, "_gt"), x$gps_gt_reported_band, "A3 GPS area above band_high x reported", fm(x$gps_gt_reported_band, 0))
  addn(paste0(k, "_ratio_med"), x$median_ratio, 2, note = "A3 median GPS / reported area"); addn(paste0(k, "_ratio_q25"), x$q25_ratio, 2, note = "A3 25th percentile"); addn(paste0(k, "_ratio_q75"), x$q75_ratio, 2, note = "A3 75th percentile")
  add(paste0(k, "_self"), x$self_crossing, "A3 traces whose boundary crosses itself (sf::st_is_valid)", fm(x$self_crossing, 0))
  addn(paste0(k, "_self_pct"), x$self_crossing_pct, 0, note = "A3 % of usable traces that cross themselves")
  add(paste0(k, "_self_and_out"), x$self_crossing_and_outside_band, "A3 traces both self-crossing and outside the band", fm(x$self_crossing_and_outside_band, 0))
  add(paste0(k, "_trace_bad"), x$trace_not_usable, "A3 fields without a usable trace", fm(x$trace_not_usable, 0))
  addn(paste0(k, "_points_med"), x$median_points, 0, note = "A3 median points per trace") }
# RC7 (03s): per-wave partial-dependence curves of M1-M6
rc7 <- tb("RC7_curves_by_wave.csv"); rc7c <- tb("RC7c_curves_by_wave_fit.csv")
main7 <- unique(rc7$model[rc7$role == "main"]); if (length(main7) != 1 || main7 != pick$model) stop("RC7 main model differs from the RC1 pick: rerun 03s", call. = FALSE)
add("rc7_models", paste(sort(unique(rc7$model)), collapse = ";"), "RC7 models with per-wave curves", list_words(sort(unique(rc7$model))))
add("rc7_nsim", cfg$model_ae$nsim, "config model_ae: nsim, coefficient draws of the M6 band (RC7)", fm(cfg$model_ae$nsim, 0))
add("rc7_pred_plots", unique(rc7c$prediction_plots), "RC7c: plots of the 03f sample averaged in every curve", fm(unique(rc7c$prediction_plots), 0))
mw7 <- rc7 |> dplyr::filter(model == main7, area == "Malawi")
for (w in sort(unique(mw7$wave))) for (n_ in c(0, nwin[1], 100, max(n_grid_seq(cfg)))) {
  x <- one(mw7 |> dplyr::filter(wave == w, N == n_), paste("RC7", w, n_))
  addn(paste0("rc7_main_", w, "_y", n_), x$mean, 0, note = paste("RC7 main model, Malawi, wave", w, ", predicted yield at N =", n_, "(kg/ha)")) }
gain <- mw7 |> dplyr::summarise(g = mean[N == 100] - mean[N == 0], .by = wave)
addn("rc7_main_gain100", gain$g[1], 0, note = "RC7 main model: yield gain from 0 to 100 kg N/ha (the same in every wave and area for the additive M6)")
slope_m7 <- setdiff(unique(rc7$model), RC_NO_SLOPE)
y0 <- rc7 |> dplyr::filter(area == "Malawi", N == 0, model %in% slope_m7) |> dplyr::summarise(lo = min(mean), hi = max(mean), .by = wave)
addn("rc7_y0_spread_max", max(y0$hi - y0$lo), 0, note = "RC7: largest spread (max - min over the slope models M1-M4, M6) of the predicted yield at N = 0, Malawi, over waves (kg/ha)")
y0f <- rc7 |> dplyr::filter(area == "Malawi", N == nwin[1], model %in% slope_m7) |> dplyr::summarise(lo = min(mean), hi = max(mean), .by = wave)
addn("rc7_y10_spread_max", max(y0f$hi - y0f$lo), 0, note = "RC7: the same spread at the lower end of the N window (kg/ha)")
# M6 is additive in N: every wave x area curve is the same shape shifted up or down (checked, not assumed)
shape <- rc7 |> dplyr::filter(model == main7) |> dplyr::mutate(rel = mean - mean[N == 0], .by = c(wave, area))
m5_flat <- rc7 |> dplyr::filter(model == "M5", N <= nwin[1]) |> dplyr::summarise(span = diff(range(mean)), .by = c(wave, area))
# M1-M4 share the fixed part with N x rain and N x CV (03f rhs): the gain over the N window differs between wave x area groups
gain_win <- rc7 |> dplyr::filter(model %in% c("M1", "M2", "M3", "M4")) |>
  dplyr::summarise(g = mean[N == nwin[2]] - mean[N == nwin[1]], .by = c(model, wave, area)) |>
  dplyr::summarise(spread = max(g) - min(g), .by = model)
claims_r4t3 <- c(
  "the A2 reported-area row is the Table 1 AIDI row (same fields and medians), when aidi: n_area = reported" =
    cfg$aidi$n_area != "reported" || {
      t1a <- one(t1_all |> dplyr::filter(source == "Crop-cut surveys", survey == "AIDI 2023/24"), "T1 AIDI"); xr <- one(ar |> dplyr::filter(area == "reported"), "A2 reported")
      xr$fields == t1a$plots && isTRUE(all.equal(c(xr$N_rate_median, xr$yield_median, xr$pfp_median), c(t1a$N_rate_median, t1a$yield_median, t1a$pfp_median))) },
  "Methods: AIDI N rates use the reported field size (config aidi: n_area = reported)" = identical(cfg$aidi$n_area, "reported"),
  "Methods: of the analysed AIDI fields that disagree, most have a GPS area below the reported size" =
    with(one(a3 |> dplyr::filter(set == "analysed"), "A3 analysed"), gps_lt_reported_band > gps_gt_reported_band),
  "Methods: the median AIDI N rate is higher on the GPS area and the PFP-N lower" =
    ar$N_rate_median[ar$area == "gps"] > ar$N_rate_median[ar$area == "reported"] && ar$pfp_median[ar$area == "gps"] < ar$pfp_median[ar$area == "reported"],
  "RC7 runs from 0 to the upper end of the N window for every model" = min(rc7$N) == 0 && max(rc7$N) == nwin[2] && setequal(unique(rc7$model), paste0("M", 1:6)),
  "RC7: the main model M6 gives the same curve shape in every wave and area (additive N term)" =
    main7 == "M6" && max(abs(shape$rel - stats::ave(shape$rel, shape$N, FUN = function(v) v[1]))) < 1e-6,
  "RC7: the forest M5 is flat below the lower end of the N window (no extrapolation)" = max(m5_flat$span) < 1e-6,
  "report: M1-M4 have N x rain and N x CV terms, so their gain over the N window differs between waves and regions" =
    nrow(gain_win) == 4 && all(gain_win$spread > 1),
  "report: the slope-based models differ more at N = 0 than at the lower end of the window (extrapolation widens the spread)" =
    max(y0$hi - y0$lo) > max(y0f$hi - y0f$lo),
  "report: the GPS-traced AIDI field is usually smaller than the reported one (median ratio < 1, all Malawi fields)" =
    one(a3 |> dplyr::filter(set == "malawi"), "A3 malawi")$median_ratio < 1,
  "RC7: the main model has a 95% band at every point" = !anyNA(rc7$low[rc7$model == main7]) && all(rc7$low[rc7$model == main7] <= rc7$mean[rc7$model == main7]))
text_claims_check(claims_r4t3, log_fun = function(msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = "text_claims", unit = Sys.getenv("PFPN_VARIANT", ""), file = "06_text_numbers.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f)) })

# ---- 15. NF round 5 (2026-12-24): level or slope of the response to N by soil and management class (03x, 03y, 03z), 0 N by source (03w),
#          curves of SR6 in the exponential form (03q, 03i) ----------------------------------------------------------------------------
sl <- tb("RV18b_slope_level_estimates.csv"); slt <- tb("RV18_slope_level_tests.csv")
if (!all(c("boot_low", "boot_high") %in% names(sl))) stop("RV18b has no bootstrap CI: run 03x with config slope_test: boot > 0", call. = FALSE)
SF5 <- c(soil = "farmer soil quality", eros = "farmer-reported erosion", seed = "seed rate tercile")
CL5 <- list(soil = c(fair = "fair", poor = "poor"), eros = c(mod = "moderate", high = "high"), seed = c(mid = "mid", high = "high"))
for (f in names(SF5)) for (cl in names(CL5[[f]])) {
  z <- sl |> dplyr::filter(factor == SF5[[f]], grepl(paste0("(^| )", CL5[[f]][[cl]], "$"), class), model == "alone, mixed model")
  for (q in list(c("gap", "gap at 0 N (kg/ha)", "straight line", 0), c("slp", "slope difference", "straight line", 1), c("pct", "gap at 0 N (%)", "in % (log yield)", 0))) {
    x <- one(z |> dplyr::filter(quantity == q[2], form == q[3]), paste("RV18b", f, cl, q[1])); dg <- as.integer(q[4])
    lo <- dplyr::coalesce(x$boot_low, x$low); hi <- dplyr::coalesce(x$boot_high, x$high); k <- paste0("sl_", f, "_", cl, "_", q[1])
    addci(k, x$estimate, lo, hi, dg, TRUE, note = paste("RV18b", SF5[[f]], CL5[[f]][[cl]], q[2], "(bootstrap CI)")); addn(paste0(k, "_abs"), abs(x$estimate), dg, note = "absolute value") } }
for (f in names(SF5)) { x <- one(sl |> dplyr::filter(factor == SF5[[f]], quantity == "slope of the reference class", form == "straight line", model == "alone, mixed model") |> dplyr::distinct(estimate), paste("RV18b ref", f))
  addn(paste0("sl_", f, "_ref"), x$estimate, 1, note = paste("RV18b slope of the reference class,", SF5[[f]])) }
pt5 <- function(x) ifelse(x < 0.001, "< 0.001", paste("=", formatC(x, format = "f", digits = ifelse(x < 0.01, 3, 2))))
for (f in seq_len(nrow(slt))) { r <- slt[f, ]; if (r$form == "straight line") {
  k <- c(names(SF5), "weed", "wfirst", "soc")[match(r$factor, c(SF5, "number of weedings", "first weeding", "SoilGrids SOC tercile (EA)"))]; if (is.na(k)) stop("RV18 factor not known: ", r$factor, call. = FALSE)
  add(paste0("sl_", k, "_p_level"), r$p_level_given_slope, "RV18 joint Wald test of the level at 0 N in model C", pt5(r$p_level_given_slope)); add(paste0("sl_", k, "_p_slope"), r$p_slope_given_level, "RV18 LR test of the slope given the level (C vs B)", pt5(r$p_slope_given_level))
  add(paste0("sl_", k, "_p_slope_holm"), r$p_slope_given_level_holm, "RV18 the same, Holm over six factors", pt5(r$p_slope_given_level_holm)) } }
x <- one(slt |> dplyr::filter(factor == SF5[["soil"]], form == "in % (log yield)"), "RV18 soil %"); add("sl_soil_p_pct", x$p_slope_given_level, "RV18 soil quality, % form: does the % gap change with N", pt5(x$p_slope_given_level))
x <- one(slt |> dplyr::filter(factor == "farmer-reported erosion", form == "straight line"), "RV18 erosion"); addn("sl_plots", x$plots, 0, note = "RV18 plots, erosion test"); addn("sl_plots0", x$plots_0N, 0, note = "RV18 plots with 0 N")
x <- one(slt |> dplyr::filter(factor == SF5[["soil"]], form == "straight line"), "RV18 soil"); addn("sl_soil_plots", x$plots, 0, note = "RV18 plots, soil quality"); addn("sl_soil_plots0", x$plots_0N, 0, note = "RV18 with 0 N")
add("sl_boot", cfg$slope_test$boot, "config slope_test: boot")
jt <- tb("RV18c_joint_model.csv") |> dplyr::filter(quantity == "slope difference")
for (f in c("soil", "eros")) { x <- one(jt |> dplyr::filter(factor == SF5[[f]], grepl(c(soil = "poor$", eros = "high$")[[f]], class)), paste("RV18c", f)); addci(paste0("slj_", f), x$estimate, x$low, x$high, 1, TRUE, note = "RV18c six factors together, slope difference"); add(paste0("slj_", f, "_p"), x$p, "RV18c joint p", pt5(x$p)) }
addn("slj_plots", jt$plots[1], 0, note = "RV18c plots with all six factors")
t5 <- tb("RV19_trials_slope_level.csv")
for (r in list(c("mulch", "no-till + mulch"), c("bare", "no-till, no mulch"), c("glir", "Gliricidia"), c("p", "with P"))) for (q in list(c("gap", "gap at 0 N (kg/ha)", 0), c("slp", "slope difference", 1))) {
  x <- one(t5 |> dplyr::filter(class == r[2], quantity == q[2]), paste("RV19", r[1], q[1])); addci(paste0("slt_", r[1], "_", q[1]), x$estimate, x$low, x$high, as.integer(q[3]), TRUE, note = paste("RV19", r[2], q[2])) }
x <- one(t5 |> dplyr::filter(class == "no-till, no mulch", quantity == "slope difference"), "RV19 p"); add("slt_till_p_slope", x$p_joint, "RV19 joint test of the slope, tillage and mulch", pt5(x$p_joint))
ac <- tb("RV20_ae_by_class.csv") |> dplyr::filter(method == "entropy balancing")
for (cl in c("good", "fair", "poor", "none/low", "moderate", "high")) { x <- one(ac |> dplyr::filter(class == cl), paste("RV20", cl)); addci(paste0("aecl_", sub("/.*", "", cl)), x$ae, x$ci_low, x$ci_high, 1, FALSE, note = paste("RV20 AE-N, entropy balancing,", x$factor, cl)) }
ts5 <- tb("RV20b_trend_with_soil.csv") |> dplyr::filter(quantity == "trend (% per year)")
for (r in list(c("base19", "2010-2019", "main model"), c("soil19", "2010-2019", "main model + soil quality + erosion"), c("base24", "2010-2024", "main model"), c("eros24", "2010-2024", "main model + erosion"))) {
  x <- one(ts5 |> dplyr::filter(set == r[2], model == r[3]), paste("RV20b", r[1])); addci(paste0("trs_", r[1]), x$estimate, x$low, x$high, 2, TRUE, note = paste("RV20b trend,", r[2], r[3])) }
z0 <- tb("RV17b_zeroN_by_source_text.csv"); z0r <- tb("RV17_zeroN_by_source.csv")
for (r in list(c("cc", "Crop-cut surveys 2022/23 and 2023/24", "all 0 N"), c("of", "On-farm trials", "all 0 N"), c("ofs", "On-farm trials", "strict"), c("os", "On-station trials", "all 0 N"), c("oss", "On-station trials", "strict"))) {
  x <- one(z0r |> dplyr::filter(source == r[2], subset == r[3]), paste("RV17", r[1])); addci(paste0("zn_", r[1]), x$source_median, x$source_low, x$source_high, 0, FALSE, note = paste("RV17 median yield at 0 N,", r[2], r[3])); addn(paste0("zn_", r[1], "_n"), x$source_plots, 0, note = "RV17 plots")
  addci(paste0("zn_", r[1], "_ihs"), x$ihs_near_median, x$ihs_near_low, x$ihs_near_high, 0, FALSE, note = "RV17 IHS plots with 0 N within 20 km"); addci(paste0("zn_", r[1], "_ratio"), x$ratio, x$ratio_low, x$ratio_high, 1, FALSE, note = "RV17 ratio source / IHS nearby") }
# SR6, exponential form: El Nino against other seasons, survey year 2017 (RV11)
ex <- dw |> dplyr::filter(shape == "exponential"); ey <- ex |> dplyr::filter(grepl("zero N", metric)); ea <- ex |> dplyr::filter(grepl("^AE-N", metric)); stopifnot(nrow(ey) == 3, nrow(ea) == 3)
addn("ex_elnino_y0_min", min(-ey$diff), 0, note = "RV11 exponential: El Nino loss of yield at zero N, min over areas"); addn("ex_elnino_y0_max", max(-ey$diff), 0, note = "max")
addn("ex_elnino_ae_min", min(ea$diff), 1, TRUE, note = "RV11 exponential: AE-N at 60 kg N/ha, El Nino - other, min"); addn("ex_elnino_ae_max", max(ea$diff), 1, TRUE, note = "max")
# round 6 (owner DH 2026-12-24): chance of reaching a PFP-N or AE-N (03za), where subsidised fertilizer went (03zb)
pb <- tb("RV21_nue_probability.csv") |> dplyr::filter(group_type == "all")
for (r in list(c("ihs", "IHS"), c("of", "On-farm trials"), c("os", "On-station trials"))) for (k in list(c("PFP-N", 20), c("PFP-N", 40), c("AE-N", 10), c("AE-N", 20))) {
  x <- one(pb |> dplyr::filter(source == r[2], measure == k[1], at == as.numeric(k[2])), paste("RV21", r[1], k[1], k[2])); addci(paste0("pr_", r[1], "_", sub("-N", "", k[1]), k[2]), x$estimate, x$low, x$high, 0, FALSE, note = paste("RV21 share of plots at or above (%),", r[2], k[1], k[2])) }
addn("pr_ae_min_n", cfg$nue_probability$ae_min_n, 0, note = "config nue_probability: ae_min_n"); addn("sub_boot", cfg$subsidy$boot, 0, note = "config subsidy: boot")
sr <- tb("RV22_subsidy_region.csv")
for (w in c(2010, 2013, 2016, 2019, 2024)) for (g_ in c("North", "Central", "South", "Malawi")) for (m in c("kg_hh", "reach_pct", "share_kg", "share_hh")) {
  x <- one(sr |> dplyr::filter(wave == w, region == g_, measure == m), paste("RV22", w, g_, m)); addci(paste("sub", m, g_, w, sep = "_"), x$estimate, x$low, x$high, 0, FALSE, note = paste("RV22 subsidised fertilizer,", m, g_, w)) }
so <- sr |> dplyr::filter(measure == "share_kg", wave < 2024); for (g_ in c("Central", "South")) { v <- so$estimate[so$region == g_]; addn(paste0("sub_share_kg_", g_, "_min"), min(v), 0, note = "RV22 share of subsidised fertilizer, min 2010-2019"); addn(paste0("sub_share_kg_", g_, "_max"), max(v), 0, note = "max 2010-2019") }
rk <- tb("RV22f_subsidy_district_rank.csv"); addn("sub_rank_old_min", min(rk$rank_correlation[rk$wave_b < 2024]), 2, note = "RV22f rank correlation of districts between waves, 2010-2019"); addn("sub_rank_old_max", max(rk$rank_correlation[rk$wave_b < 2024]), 2, note = "max")
addn("sub_rank_new_min", min(rk$rank_correlation[rk$wave_b == 2024]), 2, note = "RV22f the same against 2024"); addn("sub_rank_new_max", max(rk$rank_correlation[rk$wave_b == 2024]), 2, note = "max")
of6 <- tb("RV22e_subsidy_official.csv") |> dplyr::filter(season == "2023/24"); for (g_ in c("Central", "South")) addn(paste0("sub_off_", g_), one(of6 |> dplyr::filter(region == g_), "RV22e")$share_beneficiaries, 0, note = "RV22e official beneficiaries 2023/24, share of the region (%)")
# subsidy next to efficiency (03zc): personal report only
sl <- tb("RV23_subsidy_efficiency_region.csv"); for (i in seq_len(nrow(sl))) addn(paste("sl", sl$measure[i], sl$region[i], sub(" ", "_", sl$wave[i]), sep = "_"), sl$estimate[i], if (sl$measure[i] %in% c("pfp_gm", "pfp_median", "ae_mean", "ae_median")) 1 else 0, note = "RV23 region value")
sk <- tb("RV23c_subsidy_efficiency_rank.csv"); for (i in seq_len(nrow(sk))) { b_ <- paste("sl_rk", sk$measure[i], if (grepl("-", sk$value_waves[i])) "earlier" else sk$value_waves[i], sep = "_"); addn(b_, sk$rank_correlation[i], 2, note = "RV23c rank correlation with subsidy"); addn(paste0(b_, "_p"), sk$p[i], if (sk$p[i] < 0.01) 3 else 2, note = "RV23c p") }
sa <- tb("RV23d_subsidy_allocation.csv") |> dplyr::filter(measure == "ae_places_served"); for (i in seq_len(nrow(sa))) { b_ <- paste0("sl_alloc_", if (grepl("minus", sa$shares_of[i])) "change" else sa$shares_of[i]); addn(b_, sa$estimate[i], 1, note = "RV23d AE-N of the places served"); addn(paste0(b_, "_lo"), sa$low[i], 1, note = "RV23d"); addn(paste0(b_, "_hi"), sa$high[i], 1, note = "RV23d") }
sv <- tb("H3_variance_decomposition.csv") |> dplyr::filter(grepl("L4", sample), grepl("cross", sample)); addn("sl_var_district", one(sv |> dplyr::filter(level == "District"), "H3 district")$share_pct, 1, note = "H3 share of variance of log PFP-N between districts (%)")
addn("sl_var_within", sum(sv$share_pct[sv$level %in% c("Household", "Enumeration area", "Plot (residual)")]), 1, note = "H3 share within districts (%)")

claims_r5 <- c(
  "round 6: the South got less subsidised fertilizer per farm household than the Centre in 2024, and more in 2010-2019" = { d6 <- tb("RV22d_subsidy_change.csv") |> dplyr::filter(measure == "kg_hh", grepl("^South minus Central", comparison)); i <- grepl("2024", d6$comparison); d6$high[i] < 0 && all(d6$low[!i] > 0) },
  "round 5: poor soil has a lower yield without N and a lower response than good soil (both CIs exclude 0)" = { v <- vapply(out, `[[`, "", "name"); g <- function(k) as.numeric(out[[match(k, v)]]$value); g("sl_soil_poor_gap_hi") < 0 && g("sl_soil_poor_slp_hi") < 0 },
  "round 5: high erosion lowers the response, with no detectable gap without N" = g("sl_eros_high_slp_hi") < 0 && g("sl_eros_high_gap_lo") < 0 && g("sl_eros_high_gap_hi") > 0,
  "round 5: a high seed rate raises the yield without N and not the response" = g("sl_seed_high_gap_lo") > 0 && g("sl_seed_high_slp_lo") < 0 && g("sl_seed_high_slp_hi") > 0,
  "round 5: soil terms leave the trend CI including 0" = g("trs_soil19_lo") < 0 && g("trs_soil19_hi") > 0 && g("trs_eros24_lo") < 0 && g("trs_eros24_hi") > 0)
text_claims_check(claims_r5, log_fun = function(msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = "text_claims", unit = Sys.getenv("PFPN_VARIANT", ""), file = "06_text_numbers.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f)) })

# ---- write ------------------------------------------------------------------------------------------
res <- dplyr::bind_rows(out)
readr::write_csv(res, p(cfg$paths$tables, "text_numbers.csv"))
message("text_numbers.csv: ", nrow(res), " numbers written")

# ------------------------------- END OF SCRIPT --------------------------------
