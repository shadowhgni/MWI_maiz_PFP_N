# NF revision 2026-12-19 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the NF manuscript analyses on the new main sample (200 kg of grain per unshelled ox-cart), add seed-rate, weeding and soil-perception covariates with a 0N vs >0N comparability check, and redraw Table 1 and Figs 1, 3, 7b and 8 so that sources are compared in the same places.

**Architecture:** The existing R pipeline (`pfpn_manuscript/scripts`, driven by `run_all.R`, settings in `params/config.yml`) is extended in place. Pure helper functions go in one new file, `scripts/lib_nf_revision.R`, tested with testthat. Two new analysis steps are added: `03l_comparability.R` and `03m_sources_matched.R`. Figures are redrawn in `04_figures.R`, and a new step `04j_figures_report.R` draws the personal-report figures.

**Tech Stack:** R 4.6.1 (`C:\Program Files\R\R-4.6.1\bin\Rscript.exe`); dplyr, sf, fixest, MatchIt, WeightIt, ggplot2, patchwork, testthat (all installed).

**Spec:** `pfpn_manuscript/decisions/2026-12-19_NF_revision_design.md` (approved, commit 26245bf). Decisions D1-D12 there are binding; D10 reverses D1.

## Global Constraints

- R script layout (owner CLAUDE.md): header block (what, Reads, Writes, Run, Needs with `install.packages()` line), `rm(list = ls())`, `requireNamespace` check, every non-base call `pkg::fun()`, last line `# ------------------------------- END OF SCRIPT --------------------------------`.
- No `setwd()`; paths via `here::here()` and `config.yml`; native pipe `|>`; `set.seed(cfg$seed)` wherever there is randomness.
- Every threshold in `config.yml`: `oxcart_grain_kg_per_cart: 200`, `oxcart_check_kg: [150, 250]`, `match_radius_km: 20`, `seed_rate_flag_kg_ha: [5, 100]`, `trial_year_min_n: 10`, `trial_year_bin_width: 3`, `smd_bands: [0.1, 0.25]`.
- Failures are loud: append to `logs/errors.csv` (`time,skill,step,unit,file,error`) and say it in the run log; never skip a wave or source silently.
- Joins assert cardinality (`relationship = "one-to-one"` or `"many-to-one"`).
- Never commit data with hhid, plot_id or GPS (`interim/`, `*.rds`); never commit `reports/`, `drafts/*.docx` owner files, `pfpn_config/*.csv`, `logs/`, `validation/`, `pfpn_manuscript/docs/`. Never push.
- Missing covariates are never filled in (D12): rows without a value leave the model that needs it, with the count per wave logged.
- Owner's Word files are never overwritten; text changes go into new dated copies with tracked changes.
- One colour per source in all figures: IHS `#257de0`, EiA `#f47230`, on-farm `#00b894`, on-station `#f2a600`; line type as a second cue. RHoMIS and IFPRI appear in tables only (D8).

## Review Focus

1. Seed units are spelled differently across waves ("5 KG BAG", "5 kg bag", "Gram", "GRAM", "3.7 kg bag", "Other (specify)"). Every spelling must convert or be NA (Task 1 test).
2. IHPS household keys carry the `IHPS_<year>:` prefix. An unprefixed join matched 0% on 2026-12-10, so each new join must reach ≥98% of L4 plots per source or stop (Task 1 test).
3. The 03b shelling-ratio rebuild must leave the 200 kg ox-cart value unchanged at every ratio (Task 2 test).
4. Some trials have no year, and some years have only 1-9 trials. These must be pooled or excluded and counted, never drawn as a one-trial median (Task 5 test).
5. A region without a given source (North has no EiA and no on-station trials; South has no EiA) must produce an empty series, not an error or a misplaced panel (Task 6 test).

---

### Task 1: Extract seed rate, weeding and soil perception; seed-rate decision card

**Files:**
- Create: `pfpn_manuscript/scripts/lib_nf_revision.R`
- Create: `pfpn_manuscript/tests/testthat/test_lib_nf_revision.R`
- Modify: `pfpn_manuscript/scripts/01c_survey_covariates.R`
- Modify: `pfpn_manuscript/params/config.yml` (`covariates:` block)
- Create: `pfpn_manuscript/decisions/2026-12-19_seed_rate_card.md`

**Interfaces:**
- Produces: `seed_to_kg(qty: numeric, unit_label: character) -> numeric` (kg; NA when the unit cannot be converted).
- Produces: new columns in `interim/survey_covariates.rds`, keyed by `source, hhid, plot_id`: `seed_kg` (plot sum over maize rows; NA if any row is NA), `weedings`, `weeks_first_weeding`, `soil_quality` (factor good/fair/poor), `soil_type` (sandy/loam/clay/other), `erosion` (none/low/high), `slope` (flat/slight/moderate/steep), `wetland` (logical). `seed_kg_ha` is computed downstream as `seed_kg / area_ha`.

- [ ] **Step 1: Write the failing tests**
```r
test_that("seed_to_kg converts every unit spelling seen in 2010-2024", {
  expect_equal(seed_to_kg(c(5, 500, 2, 1, 3), c("KILOGRAM", "Gram", "5 KG BAG", "3.7 kg bag", "Other (specify)")),
               c(5, 0.5, 10, 3.7, NA))
  expect_true(is.na(seed_to_kg(4, NA)))
})
```
- [ ] **Step 2:** Run `Rscript -e "testthat::test_file('pfpn_manuscript/tests/testthat/test_lib_nf_revision.R')"`. Expected: FAIL, `seed_to_kg` not found.
- [ ] **Step 3:** Implement `seed_to_kg()` in `lib_nf_revision.R` (case-insensitive: kilogram → x1; gram → /1000; `^([0-9.]+) ?kg` → x the number; everything else NA). Give the lib file the header block and END line; it has no `rm()`, because scripts source it.
- [ ] **Step 4:** Run the tests. Expected: PASS.
- [ ] **Step 5:** Extend `read_source()` in `01c` so it reads `ag_g04a/b` (maize rows), `ag_d39_1`, `ag_d39_2`, `ag_d21`, `ag_d22`, `ag_d23`, `ag_d26`, `ag_d27`. A variable missing from a wave's file becomes NA, with one line per source and variable in `logs/errors.csv` ("not asked"). Map the labels to the levels above with `lab()`, and log any label that is not mapped.
- [ ] **Step 6:** Add to the existing join check: share of L4 plots with non-NA `seed_kg`, per source. Stop if any source is below 0.85; log if below 0.98. Add columns to `S_covariates_by_round.csv`: `pct_seed_known`, `median_seed_kg_ha`, `pct_seed_below_5`, `pct_seed_above_100`, `pct_weeded_2plus`, `median_weeks_first_weeding`, and the shares by `soil_quality` and `erosion`.
- [ ] **Step 7:** Run `source("pfpn_manuscript/scripts/01c_survey_covariates.R")` from the project root. Expected: all 10 sources read; the only rows in `errors.csv` are the "not asked" ones (2010: weeding; 2024: soil type and quality); the `pct_seed_known` column is written.
- [ ] **Step 8:** Write `decisions/2026-12-19_seed_rate_card.md`: plots below 5 and above 100 kg/ha per source and wave, the IHPS 2010 small-value pattern (5th percentile 0.0145 kg/ha), options (keep and flag / set NA / cap), and a recommendation. **STOP: the owner decides before Task 3. Do not apply the decision before then.**
- [ ] **Step 9:** Commit `lib_nf_revision.R`, the test file, `01c`, `config.yml`, `S_covariates_by_round.csv` and the card.

### Task 2: Main sample L4 = 200 kg grain per ox-cart; A, B, 150/250 as checks

**Files:**
- Modify: `pfpn_manuscript/decisions/pfpn_cleaning.R` (`apply_H1_H2`)
- Modify: `pfpn_manuscript/scripts/02_build_sample.R` (section 5, outcomes and ladder)
- Modify: `pfpn_manuscript/scripts/03_analyses.R` (`rung_lab`, S6/S8 block)
- Modify: `pfpn_manuscript/scripts/03k_oxcart_options.R` (rewritten as the evidence table)
- Modify: `pfpn_manuscript/scripts/04_figures.R` (Fig. 6 labels)
- Modify: `pfpn_manuscript/params/config.yml` (`harvest:`)
- Create: decision-log entry `pfpn_manuscript/decisions/2026-12-19_oxcart_decision.md` (D10, D12; the 2026-12-15 note is kept)
- Test: `pfpn_manuscript/tests/testthat/test_lib_nf_revision.R`

**Interfaces:**
- Consumes: `d$unit_group` and `d$cond` (already in `d` when `apply_H1_H2` runs; assert it).
- Produces in `analysis_plots.rds`: `ox` (logical: `cond == "U" & unit_group == "ox-cart"`), `harvest_kg` (main: ox-cart = `harvest_qty * cfg$harvest$oxcart_grain_kg_per_cart`; other unshelled = cob kg x shelling ratio), `harvest_kg_oxA` (World Bank x ratio, the old main), `harvest_kg_ox150`, `harvest_kg_ox250`, and matching `pfp_oxA`, `pfp_ox150`, `pfp_ox250`. `L5` gains `& !ox` (already implied by `!flag_unshelled`; written out explicitly). `harvest_kg_srNNN` keeps ox-carts at 200 kg.
- Produces: `tables/RV12_oxcart_implied.csv` (region, implied grain per cart with 95% CI, n ox-cart plots, n EAs with both kinds of plot).

- [ ] **Step 1: Write the failing test**
```r
test_that("ox-cart harvest is 200 kg grain per cart at any shelling ratio", {
  d <- data.frame(harvest_qty = c(2, 2), kg_label = NA_real_, kg_wb = c(682, 44.23),
                  cond = c("U", "U"), unit_group = c("ox-cart", "50 kg bag"))
  for (r in c(0.45, 0.77, 1)) {
    out <- apply_H1_H2(d, oxcart_kg = 200, ratio = r, robust = numeric(0))
    expect_equal(out$harvest_kg, c(400, 2 * 44.23 * r))
    expect_equal(out$harvest_kg_oxA, c(2 * 682 * r, 2 * 44.23 * r))
  }
})
```
- [ ] **Step 2:** Run the tests. Expected: FAIL (unused arguments `oxcart_kg`, `ratio`).
- [ ] **Step 3:** Change the signature to `apply_H1_H2(d, oxcart_kg = cfg_cl$harvest$oxcart_grain_kg_per_cart, ratio = cfg_cl$harvest$shelling_ratio, robust = cfg_cl$harvest$shelling_ratio_robust)`. The existing call in `02` keeps working with the defaults. Add `oxcart_grain_kg_per_cart: 200`, `oxcart_check_kg: [150, 250]` and `main_sample_oxcart: fixed_grain` to `config.yml` (`wb_factor` gives the old A; `drop` gives B as main).
- [ ] **Step 4:** Run the tests. Expected: PASS.
- [ ] **Step 5:** In `03_analyses.R`, the ladder rungs become: L1-L5 (L4 = D main), then "A World Bank ox-cart factor" (`pfp_oxA`), "150 kg per cart" and "250 kg per cart", "S8 unshelled ox-cart dropped" (B) and "S6 all unshelled dropped". Labels in Fig. 6 follow.
- [ ] **Step 6:** Rewrite `03k` to estimate the implied grain per cart per region (model in design 4.1) and write `RV12_oxcart_implied.csv`. Keep `RV12_oxcart_counts.csv`.
- [ ] **Step 7:** Run `02`, `03`, `03k`. Expected: L4 plot count unchanged from before (15,185 on all sources); cross-section PFP-N trend, Malawi, close to +0.23%/yr (95% CI -0.32 to +0.77); South about -2.1; implied grain per cart about 211 / 190 / 240 (Central / North / South). Explain any difference larger than 0.2 points.
- [ ] **Step 8:** Write the decision note, then commit the scripts, config, test and aggregate tables.

### Task 3: New controls in the trend models (after the owner's seed-rate decision)

**Files:**
- Modify: `pfpn_manuscript/params/config.yml` (`covariates: tier1`, `tier2_extra`)
- Modify: `pfpn_manuscript/scripts/03c_controlled_trend.R`, `03d_weather_retest.R` (both build controls from the same config)
- Modify: `pfpn_manuscript/decisions/pfpn_decision_log.csv` and `pfpn_cleaning.R`, only if the owner's seed-rate decision changes values, logged as owner `DH`

**Interfaces:**
- Consumes: `survey_covariates.rds` columns from Task 1; `area_ha` from `analysis_plots.rds`.
- Produces: model term `log_seed = log(seed_kg / area_ha)` in tier 1; `weedings` and `weeks_first_weeding` in tier 2.

- [ ] **Step 1:** Add `log_seed` to `tier1` and `weedings` and `weeks_first_weeding` to `tier2_extra` in `config.yml`, each with a comment citing D11.
- [ ] **Step 2:** In `03c`, compute `log_seed` after the join. The existing complete-case filter `cc1` then drops plots without it. Extend the existing `log_err("tier1_complete_case", ...)` message to say how many plots were dropped for a missing seed rate and how many for other controls, per wave.
- [ ] **Step 3:** Run `03c` alone on the current `analysis_plots.rds`. Expected: it finishes; `C0_sample_controlled.csv` shows the tier-1 sample by wave, and the drop per wave matches `100 - pct_seed_known` from Task 1 within 1 point; the uncontrolled trend on the same plots is still reported.
- [ ] **Step 4:** Commit.

### Task 4: Comparability of 0N and >0N plots (`03l_comparability.R`)

**Files:**
- Create: `pfpn_manuscript/scripts/03l_comparability.R`
- Modify: `pfpn_manuscript/scripts/lib_nf_revision.R`, `tests/testthat/test_lib_nf_revision.R`, `run_all.R` (step `03l` after `03`)

**Interfaces:**
- Produces: `smd(x: numeric, treat: logical, w: numeric = 1) -> numeric` (weighted difference in means divided by the pooled unweighted SD; a factor is expanded to one 0/1 column per level by the caller).
- Produces: `tables/CMP1_balance.csv` (covariate, level, stage ∈ {raw, within_EA, PSM, ebal}, period ∈ {2010-2019, 2024}, smd, band ∈ {similar, some, different}); `tables/CMP2_ae_extra_balance.csv` (wave, method, AE with 95% CI, balancing set ∈ {current, + seed, weeding, soil}); `supplement/SR9_love_plot.{png,pdf}` with its csv.

- [ ] **Step 1: Write the failing test**
```r
test_that("smd is 0 for equal groups and sign follows treatment", {
  expect_equal(smd(c(1, 2, 1, 2), c(TRUE, TRUE, FALSE, FALSE)), 0)
  expect_gt(smd(c(3, 3, 1, 1), c(TRUE, TRUE, FALSE, FALSE)), 0)
})
```
- [ ] **Step 2:** Run it. Expected: FAIL.
- [ ] **Step 3:** Implement `smd()`.
- [ ] **Step 4:** Run it. Expected: PASS.
- [ ] **Step 5:** Write `03l`. Use cross-section L4 plots plus unfertilized plots, with the same treatment and sample definition as `ae_fit()` in `03_analyses.R` (reuse its matching and weighting calls, not a copy of its logic). Stage `within_EA`: coefficient on `treat` from `fixest::feols(cov ~ treat | ea_w)`, divided by the pooled SD; for 2024, `adm2 x wave` fixed effects. Stages PSM and ebal: weights from the current balancing set; the new covariates are diagnostics only. A second AE run adds `log_seed`, `weedings`, `soil_quality` and `erosion` to the balancing set (2013-2019 for the full set). Rows lacking a covariate leave only that covariate's SMD; log the count.
- [ ] **Step 6:** Run `03l`. Expected: `CMP1` has all four stages for both periods, `CMP2` has both balancing sets for every wave they cover, and the love plot opens. Report which covariates exceed 0.1 and 0.25 after balancing.
- [ ] **Step 7:** Commit.

### Task 5: Fig. 8 on a time axis with bands

**Files:**
- Modify: `pfpn_manuscript/scripts/03e_revision_checks.R` (R5 block), `04_figures.R` (Fig. 8 block), `lib_nf_revision.R`, test file

**Interfaces:**
- Produces: `trial_year_bins(year: integer, trial_id: character, min_n = 10, width = 3) -> character` (bin label per row: `"2005"`, `"2003-2005"`, or NA for an unknown year).
- Produces: `tables/R5_trial_ae_by_year.csv` (setting, bin, mid_year, trials, ae_median, ci_low, ci_high; CI = bootstrap over trials, `cfg$revision$bootstrap_B`), with undated trials counted in a separate row.

- [ ] **Step 1: Write the failing test**
```r
test_that("years with <10 trials are pooled into 3-year bins; NA stays NA", {
  yr <- c(rep(2005L, 12), 2001L, 2002L, 2003L, NA)
  b <- trial_year_bins(yr, paste0("t", seq_along(yr)))
  expect_equal(unique(b[1:12]), "2005")
  expect_equal(unique(b[13:15]), "2001-2003")
  expect_true(is.na(b[16]))
})
```
- [ ] **Step 2:** Run it. Expected: FAIL.
- [ ] **Step 3:** Implement `trial_year_bins()`. Bins are fixed 3-year windows starting in 1990. A bin still below `min_n` trials is dropped and logged.
- [ ] **Step 4:** Run it. Expected: PASS.
- [ ] **Step 5:** Redraw Fig. 8 with x = harvest year 1993-2024. The four survey methods are lines joined across waves with 95% CI ribbons (`ggplot2::geom_ribbon`, alpha 0.12). The on-farm and on-station series are median lines with bootstrap ribbons. Save two versions, one panel and four small panels with the trial ribbons repeated in each. Keep the readable one as `Fig8_agronomic_efficiency`, the other in `supplement/`, and say which was kept and why in the commit message.
- [ ] **Step 6:** Run `03e` and `04`, then open both PNGs. Expected: no series drawn from fewer than 10 trials; the caption numbers (trials per setting, undated trials) are in the csv.
- [ ] **Step 7:** Commit.

### Task 6: Sources in the same places: Table 1, dumbbells, Fig. 3, Fig. 7b data (`03m_sources_matched.R`)

**Files:**
- Create: `pfpn_manuscript/scripts/03m_sources_matched.R`
- Modify: `lib_nf_revision.R`, test file, `run_all.R` (step `03m` after `03j`)

**Interfaces:**
- Produces: `near_sites(plots_sf, sites_sf, km) -> logical` (TRUE if a plot is within `km` of at least one site; both inputs are sf points; computed in EPSG:32736).
- Produces: `boot_median_ci(x, cluster, B, seed) -> c(median, low, high)` (cluster bootstrap).
- Produces tables, all aggregates without IDs or coordinates:
  - `T1_sources_national.csv`: source rows IHS, IHPS, RHoMIS, IFPRI, EiA, on-farm, on-station. Columns: period, plots, sites, trials_with_zeroN, and N rate, yield and PFP-N medians each with low/high.
  - `T1_sources_region.csv`: the same by region, plus rows "IHS within 20 km of <source>".
  - `F1b_dumbbells.csv`: source × variable, source and nearby-IHS medians with CIs.
  - `F3_by_year.csv`: region × variable × series × year, geometric mean with CI. IHS is survey-weighted; the other sources are bootstrapped by trial or site; trial years use `trial_year_bins`.
  - `F7b_curves.csv`: region × series × N rate, median and IQR. The series are "IHS all", one "IHS near <source>" per source present in the region, and the source points at tested rates.
- Sample rules (design section 6): every source in the 10-300 kg N/ha window, one value per plot; IHS cross-section L4; nearby IHS uses 2010-2019 EA locations only; a source absent from a region gives zero rows, not an error.

- [ ] **Step 1: Write the failing tests**
```r
test_that("near_sites uses metres, not degrees", {
  site <- sf::st_as_sf(data.frame(x = 33.8, y = -13.9), coords = c("x", "y"), crs = 4326)
  pl <- sf::st_as_sf(data.frame(x = c(33.8, 34.1), y = c(-14.05, -13.9)), coords = c("x", "y"), crs = 4326)
  expect_equal(near_sites(pl, site, 20), c(TRUE, FALSE))   # about 17 km and 32 km
})
test_that("an absent source gives zero rows", {
  expect_equal(nrow(matched_rows(plots = ihs_toy, sites = sites_toy[0, ], km = 20)), 0L)
})
```
(`ihs_toy` and `sites_toy` are synthetic sf objects built in the test file; `matched_rows(plots, sites, km)` is the internal function of `03m`, moved to the lib file so it can be tested.)
- [ ] **Step 2:** Run the tests. Expected: FAIL.
- [ ] **Step 3:** Implement `near_sites()`, `boot_median_ci()` and `matched_rows()`.
- [ ] **Step 4:** Run the tests. Expected: PASS.
- [ ] **Step 5:** Write `03m` using these helpers. Trial and crop-cut coordinates and years come from the same CAROB csv reading as `03e` R5; RHoMIS and IFPRI come from `pfpn_unified.rds`. Reconcile the on-farm count with Table 1 of the CGSpace report (3,543) and write the reason for any difference in the run log.
- [ ] **Step 6:** Run `03m`. Expected (2026-12-19 sketch counts, approximate): IHS plots near on-farm sites are about 2,000 in Central, 1,300 in South and 220 in North; near EiA, Central only (about 490); North has no EiA or on-station rows.
- [ ] **Step 7:** Commit.

### Task 7: Figures 1, 3 and 7b, Supplement and personal-report figures

**Files:**
- Modify: `pfpn_manuscript/scripts/04_figures.R` (Fig. 1, Fig. 3, Fig. 7 blocks), `05_supplement.R`
- Create: `pfpn_manuscript/scripts/04j_figures_report.R` (personal-report figures, written to `reports/figures/`, which git ignores)
- Modify: `run_all.R` (step `04j`)

**Interfaces:**
- Consumes: the Task 6 tables only (figures never re-read plot data).

- [ ] **Step 1: Fig. 1.**
  - Panel a, the map: IHS EAs as small dots; 2024 as open circles at district locations; EiA, on-farm and on-station sites with shape = source and colour = harvest year (viridis, grey = unknown); region borders; scale bar in the least busy corner; legend once.
  - Panel b: dumbbells from `F1b_dumbbells.csv`.
  - Save the map's points (sites without household IDs) as `.gpkg` and the dumbbells as `.csv` next to the PNG.
- [ ] **Step 2: Fig. 3.** 3 rows (N rate, yield, PFP-N) × 4 columns (Malawi, North, Central, South), x = harvest year. Draw series as specified in the Task 6 interfaces block; IHPS in the Malawi column only.
- [ ] **Step 3: Fig. 7b.** 4 panels (North, Central, South, Malawi); both axes linear; ribbons for the IQR; no scatter.
- [ ] **Step 4: Supplement.** Add `T1_sources_region` to the Supplementary tables. Add the check limited to trials from 2010 on (same Fig. 1b dumbbells), written as `supplement/SR10_dumbbells_trials_2010on`.
- [ ] **Step 5: `04j`, the personal report.** Option B: per region, one panel per source showing the source's PFP-N line against its nearby IHS line. Also Table 1 by region and Fig. 7b by region.
- [ ] **Step 6:** Run `04`, `05`, `04j`; open every PNG. Expected: all regions present; empty source series absent without errors; legends readable; no sentences inside the plots.
- [ ] **Step 7:** Commit the scripts and the figures under `figures/` and `supplement/` (not `reports/`).

### Task 8: Full rerun and checks

- [ ] **Step 1:** Run in the background from the project root: `R --vanilla -e "Sys.setenv(PFPN_FROM='02'); here::i_am('pfpn_manuscript/scripts/run_all.R'); source('pfpn_manuscript/scripts/run_all.R')"`. This takes about 1 h 30 min, including 03b (shelling grid 0.45-1) and 03d.
- [ ] **Step 2:** Check:
  - `logs/errors.csv` has only the expected new rows ("not asked", seed-rate drops, 2050 placeholder);
  - the shelling grid table covers 0.45-1 under D, and A at 0.77;
  - one trend table has D, A, B, 150, 250 and the grid;
  - `MANIFEST.csv` was updated.
- [ ] **Step 3:** Run `testthat::test_dir("pfpn_manuscript/tests/testthat")`. Expected: all pass.
- [ ] **Step 4:** Commit the aggregate tables and figures.

### Task 9: Numbers and text

**Files:**
- Modify: `pfpn_manuscript/scripts/06_text_numbers.R`, `drafts/src/NF_analysis_PFPN_Malawi.md`, `drafts/src/NF_analysis_PFPN_Malawi_SI.md`
- Create: a new dated personal report in `reports/src/`, from the latest one
- Build: new dated docx copies via `08_build_docx.py`

- [ ] **Step 1:** Add to `06_text_numbers.R`: the new main trend, the A/B/150/250 values, the seed-rate drop counts, CMP1 exceedances, Table 1 values and the matched counts.
- [ ] **Step 2:** Update the Results, Methods (sample, ox-cart conversion, new controls, comparability, matching rule) and figure legends. Every number is read from `text_numbers.csv`, never typed. Captions name the exclusions: 2024 from matching, undated trials, RHoMIS and IFPRI from figures.
- [ ] **Step 3:** Build new dated copies `drafts/2026-12-<dd>_<hh>h.NF_analysis_PFPN_Malawi.docx` and `_SI`, with the changes tracked against the latest owner-edited version found at build time.
- [ ] **Step 4:** Commit the md sources, `06`, `text_numbers.csv` and the design status line ("built"). Not the docx files or reports.

### Task 10: 2050 rainfall (only when the server is reachable)

- [ ] **Step 1:** The owner opens `https://data.chc.ucsb.edu/products/CHC_CMIP6/daily_deltas/precip/2050_SSP245/` in a browser and confirms that a file downloads.
- [ ] **Step 2:** Set `rain2050: use_placeholder: false`, then run `01g`, `03f`, `04e`. Expected: `S_rain2050_by_round.csv` shows a non-zero `pct_change_rain` and `factor_op` is "multiply" or "add"; no PLACEHOLDER line in the log.
- [ ] **Step 3:** Add the limitation sentence to the Methods (design 4.5), then commit.
