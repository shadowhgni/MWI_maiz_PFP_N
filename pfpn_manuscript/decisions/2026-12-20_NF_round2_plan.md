# NF revision round 2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Apply the owner's 2026-12-20 comments: figure fixes, AIDI crop cuts, spatial random forest in Fig 4b and Fig 8, 2050 curves (exponential vs forest), a no-ox-cart variant of the whole analysis for the personal report, and 2026-12-20_01h drafts plus the report as .docx.

**Architecture:** R pipeline `pfpn_manuscript/scripts` run by `run_all.R` (`PFPN_FROM`, `PFPN_ONLY`); config `params/config.yml` (CRLF); shared helpers `lib_nf_revision.R`, `lib_fig_nf.R`; numbers to `tables/text_numbers.csv` (06), drafts built by `08_build_docx.py --track` against `drafts/2026-12-15_21h.*`.

**Tech Stack:** R 4.6.1 (`C:/Program Files/R/R-4.6.1/bin/Rscript.exe`), sdmTMB, fixest, ranger, treeshap, ggplot2/patchwork, Python 3 for docx.

**Spec:** `pfpn_manuscript/decisions/2026-12-20_NF_round2_design.md` (decisions R1-R8).

## Global Constraints

- R script layout (owner CLAUDE.md): header block (what, Reads, Writes, Run, Needs with `install.packages()` line), `rm(list = ls())`, `requireNamespace` check, every non-base call `pkg::fun()`, last line `# ------------------------------- END OF SCRIPT --------------------------------`.
- No `setwd()`; paths via `here::here()` and the config; native pipe `|>`; `set.seed(cfg$seed)` wherever there is randomness.
- Every new threshold in config: `rf: {trees: 500, min_node: 20, blocks: 10, boot: 200, shap_n: 1500}`, `rf_ae: {n_max: 300, scale: level}`, `rain2050_cv_pct: 0.9`, `aidi: {maize_rds: <path>, yield_cap: 12000, n_cap: 1000}`.
- config.yml keeps CRLF line endings; edit with a CRLF-preserving tool and check `file` reports CRLF.
- Failures are loud: append to `logs/errors.csv` (`time,skill,step,unit,file,error`); never skip a wave or source silently.
- Joins assert cardinality.
- Public repo: never commit data with hhid, plot_id, farmer names or GPS (`interim/`, `*.rds`, `variants/*/interim`); never commit `reports/`, `drafts/*.docx`, `pfpn_config/*.csv`, `logs/`, `validation/`, `pfpn_manuscript/docs/`. Never push. Commit by path only (`git add -- <files>`; `git commit -m ... -- <files>`), message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Missing covariates are never filled in; dropped rows counted per wave in the log.
- One colour per source: IHS `#257de0`, crop-cut surveys (EiA + AIDI) `#f47230`, on-farm `#00b894`, on-station `#f2a600`; line type as a second cue. RHoMIS and IFPRI in tables only.
- Every number in the text comes from `text_numbers.csv` placeholders; no typed numbers.
- Never print or write farmer names, phones or exact coordinates.

## Review Focus

- The variant run must never write into the main `tables/`, `figures/` or `interim/` (a stray path would overwrite main results).
- AIDI and EiA merged: one source in figures, but sample counts and the measured-only check must show both surveys separately in tables.
- Fig 8 `stopifnot(nrow(sv) == 20)` and any other hard-coded method counts must follow the fifth method.
- The forest AE at N = 0 plots: AE is undefined for N = 0; only fertilised plots get a per-plot AE.
- Bootstrap CIs must resample spatial blocks, not plots.

---

### Task 1: Variant run (no ox-cart) infrastructure

**Files:** Create `params/variants/nooxcart.yml`; Modify every script that reads `params/config.yml` (helper `load_cfg()` in `lib_nf_revision.R` or a one-line change), `run_all.R`; Test `tests/testthat/test_lib_nf_revision.R`.

- [ ] Test: `load_cfg()` with `PFPN_VARIANT=""` returns the base config; with `PFPN_VARIANT="nooxcart"` returns `harvest$main_sample_oxcart == "drop"` and `paths$tables == "pfpn_manuscript/variants/nooxcart/tables"` (same for `figures`, `interim`), all other keys equal to the base.
- [ ] Implement `load_cfg(variant = Sys.getenv("PFPN_VARIANT", ""))`: base config merged with the overlay by `utils::modifyList`; stops if the variant file is missing. Overlay holds only `harvest: {main_sample_oxcart: drop}` and the three paths. Inputs that are not variant-specific (`unified`, `gadm`, raw climate, CHC deltas) stay at base paths; scripts that read an earlier step's interim output read it from `cfg$paths$interim`, so the variant reads its own.
- [ ] Every script uses `load_cfg()`; `grep -n "config.yml" scripts/*.R` shows only the helper. Python scripts (06 text numbers are R; 05b, 08, 09, 10) unchanged unless they read tables paths - then they accept `--variant`.
- [ ] Copy-free start: the variant needs base interim inputs from steps before 02 (01*): `run_all.R` with a variant runs from 02 on, reading base interim files from 01 through an explicit `paths$interim_base` key. Log which files came from base.
- [ ] Run `PFPN_VARIANT=nooxcart PFPN_ONLY=02` and check: variant interim written, base `interim/analysis_plots.rds` md5 unchanged, L4 count differs from main by about 37.
- [ ] Commit.

### Task 2: AIDI crop cuts join EiA as "Crop-cut surveys"

**Files:** Modify `params/config.yml` (`aidi:` block), the EiA reader (03m line ~149 and every script that reads `eia_survey_xlsx`: `grep -ln eia scripts/*.R`), `lib_fig_nf.R` labels; Create `scripts/01h_aidi_crop_cuts.R`.

- [ ] `01h` reads the AIDI rds (read only), keeps Malawi, drops `farmer_name` and any name/phone/enumerator column on read, maps to the EiA columns used downstream (lon, lat, year = 2024 harvest, N rate `mineral_n_rate_kg_ha`, yield `all_gr_yield_kg_ha`, `is_gr_yield_corrected`, district), applies caps `aidi$yield_cap`, `aidi$n_cap`, drops NA yield or N, logs counts per rule to `tables/A1_aidi_filter.csv` (counts only) and writes `interim/aidi_crop_cuts.rds`.
- [ ] Source label: `S_EIA` becomes "Crop-cut surveys" in figures; tables keep a `survey` column (EiA 2022/23, AIDI 2023/24) and give counts for both. Fig 1a cells, Fig 1b dumbbells, Fig 3, Fig 7b, Table 1 include AIDI. Same privacy rule for the Fig 1a layer (0.05 deg cells, >= 3 plots).
- [ ] Measured-only check: rows `is_gr_yield_corrected == FALSE` - median yield and PFP-N in a table `A2_aidi_measured_check.csv`.
- [ ] Run 01h, 03m, 04 figures; open Fig 1 and Fig 3 PNG; check AIDI counts in logs; commit (no rds).

### Task 3: Figure fixes (R7)

**Files:** `lib_fig_nf.R`, `04_figures.R`, `04d_figures_descriptive_maps.R`.

- [ ] Fig 1: guide area with more space between panel a legends and panel b legend (a's legends left); panel b source and IHS-near lineranges dodged vertically (`position_dodge(width = 0.5)` on the discrete axis) so CIs do not overlap.
- [ ] Fig 2: wave labels aligned exactly under panel tag "a" (move labels left; same left edge as the tag). Same fix in the personal-report version (04j).
- [ ] Fig 3: on-farm (and on-station) trials as points + error bars, no ribbon/line; data csv unchanged in content.
- [ ] Fig 6: remove the IQR rect (`annotate("rect", ...)`); caption text updated in Task 9.
- [ ] Fig 7b: all ribbons alpha 0.06; the three "IHS near X" lines get line types "22" (near crop-cut surveys), "13" (near on-farm), "42" (near on-station), legend shows them.
- [ ] Fig 8: survey methods drawn as points + error bars, dodged per wave (`position_dodge(width = 0.7)`, x = wave), filled vs open symbol by whether the CI excludes 0, no ribbons; trial references keep horizontal line + band. Generalise `stopifnot(nrow(sv) == 20)` to n methods x 5 waves.
- [ ] Rerun the figure scripts; open every changed PNG; commit.

### Task 4: Spatial random forest trend row in Fig 4b (R2)

**Files:** Create `scripts/03o_rf_trend.R`; Modify `04b_figures_controlled.R`, `params/config.yml` (`rf:` block), `run_all.R`.

- [ ] Sample and covariates as Model 1 of 03c (log PFP-N; climate index, gdd, OM_used, plant_period, seed) plus coordinates and continuous year; ranger (`rf$trees`, `rf$min_node`); treeshap on `rf$shap_n` plots.
- [ ] Trend A (main row): regress mean SHAP(year) per year on year; % per yr = 100 (exp(slope) - 1). Trend B (check): predict all plots at each survey year, slope of log mean prediction. CIs: `rf$boot` refits on spatial blocks (`rf$blocks` k-means blocks) resampled with replacement; 2.5/97.5 percentiles.
- [ ] Write `tables/C7_rf_trend.csv` (method, estimate, ci_low, ci_high, n, boot); 04b adds the row "Spatial random forest (SHAP)" to Fig 4b; B to the personal report.
- [ ] Progress lines (refit i of N, elapsed, time left). Run, open Fig 4b, commit.

### Task 5: Spatial random forest AE-N in Fig 8 (R3)

**Files:** Create `scripts/03p_rf_ae.R`; Modify `lib_fig_nf.R` (fig8 main, report version), `params/config.yml` (`rf_ae:`), `run_all.R`.

- [ ] Sample as `ae_sample` but N in [0, `rf_ae$n_max`] (not only L4 levels); yield kg/ha (`rf_ae$scale: level`; `log` = log yield with smearing back-transform, the check). Covariates: Jan-Mar rain, dekadal CV, seed type, OM_used, log area, year, coordinates.
- [ ] AE per fertilised plot = (pred at its N - pred at N = 0) / N; mean per wave; CI from spatial-block bootstrap (`rf$boot`). SHAP dependence of N (treeshap) saved as `tables/RF2_shap_n.csv` for Task 6.
- [ ] Write `tables/RF1_rf_ae.csv` (wave, estimate, ci_low, ci_high, n, scale); Fig 8 adds "Spatial random forest" as fifth method (own colour, Okabe-Ito); log check to the personal report.
- [ ] Run, open Fig 8, commit.

### Task 6: 2050 curves - exponential vs forest (R4)

**Files:** Modify `03f_response_curves.R` or create `scripts/03q_curves_2050_shapes.R`; `04e_figures_response_curves.R`; `params/config.yml` (`rain2050_cv_pct`).

- [ ] Scenarios per region cell: now (no El Nino / El Nino), 2050 (SSP2-4.5 rain, no El Nino), 2050 El Nino (2050 El Nino-group rain + CV = cell's `rain2050_cv_pct` quantile of observed Jan-Mar dekadal CV).
- [ ] Exponential: the RV11 Mitscherlich sdmTMB model (k from RV11) predicted for each scenario, with CIs as in 03f. Forest: prediction from the Task 5 forest at N = 0..150 for each scenario (mean over cell plots), with bootstrap band.
- [ ] Figure SR6b (SI + report): rows = form (exponential, forest), columns = region, colour = scenario, line type now vs 2050. Data csv next to it.
- [ ] Run, open, commit.

### Task 7: Personal-report extras (R8, R6 figures)

**Files:** `03_analyses.R` or `03i`, `04j_figures_report.R`.

- [ ] Fig 5 IHPS with `(1|plot_key)` added (lme4), shares table `tables/RV13_panel_plot_variance.csv`, figure in the report; note 256 repeated plots.
- [ ] Report figures for both main and no-ox-cart: Fig 2 and Fig 4a side by side (variant figures read from `variants/nooxcart/figures`).
- [ ] Commit.

### Task 8: Full rerun, main and variant

- [ ] `run_all.R` main from the first changed step; then `PFPN_VARIANT=nooxcart` from 02. Both exit 0; tests pass; main tables differ from the previous commit only where expected (list them).
- [ ] Commit the regenerated aggregate tables and figures (no rds).

### Task 9: Text, drafts and report

- [ ] 06 adds numbers for AIDI counts, RF trend, RF AE, 2050 shapes, Fig 3 N-rate sentence, Fig 7a explanation; Results/Methods/captions updated (Fig 1, 3, 6, 7b, 8, SR6b; "crop-cut surveys (EiA 2022/23, AIDI 2023/24)").
- [ ] Build `drafts/2026-12-20_01h.NF_analysis_PFPN_Malawi.docx` and `_SI.docx` with `--track` against `2026-12-15_21h`; validate; no `{{` left.
- [ ] Personal report `reports/src/2026-12-20_01h_personal_report.md` with a no-ox-cart section mirroring the main results (tables and figures from the variant), Fig 5 panel, Fig 7a explanation, RF checks (trend B, log AE), AIDI measured-only check; convert to `reports/2026-12-20_01h_personal_report.docx` (pandoc with the project's reference docx if any); open it.
