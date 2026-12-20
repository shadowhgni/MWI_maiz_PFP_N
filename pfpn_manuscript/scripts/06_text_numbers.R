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
#   Each row: name, value (plain, machine-readable), text (as printed: thousands
#   separator, Unicode minus, "+" where a sign matters), note (source table).
#   A table that is missing, or a row that is not found, stops the script (loud failure).
# Reads   pfpn_manuscript/params/config.yml, pfpn_manuscript/interim/analysis_plots.rds,
#         pfpn_manuscript/tables/*.csv (aggregates written by steps 03-04)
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
for (s in names(dk)) for (v in c("N_rate", "yield", "pfp")) { x <- one(f1 |> dplyr::filter(source == s, variable == v), paste(s, v))
  dec <- if (v == "yield") 0 else 1
  addci(paste0("near_", dk[[s]], "_", v), x$ihs_near_median, x$ihs_near_low, x$ihs_near_high, dec, FALSE, "F1b_dumbbells, IHS within 20 km (median, 95% CI)")
  if (v == "pfp") add(paste0("near_", dk[[s]], "_plots"), x$ihs_near_plots, "F1b IHS plots within 20 km", fm(x$ihs_near_plots, 0))
  if (v == "yield") addn(paste0("ratio_", dk[[s]], "_yield"), x$source_median / x$ihs_near_median, 1, note = "F1b source / nearby IHS median yield")
  if (v == "pfp") addn(paste0("ratio_", dk[[s]], "_pfp"), x$source_median / x$ihs_near_median, 1, note = "F1b source / nearby IHS median PFP-N") }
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

# ---- write ------------------------------------------------------------------------------------------
res <- dplyr::bind_rows(out)
readr::write_csv(res, p(cfg$paths$tables, "text_numbers.csv"))
message("text_numbers.csv: ", nrow(res), " numbers written")

# ------------------------------- END OF SCRIPT --------------------------------
