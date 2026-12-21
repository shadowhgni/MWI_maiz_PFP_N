# NF round 4 plan (2026-12-21, owner DH): models without 0N plots, per-wave curves, Fig 1 / 6 / 8 edits

> For agentic workers: one task at a time (subagent-driven-development); each task is reviewed before the next starts.

**Goal:** apply the owner's round 4 decisions to the pipeline in `pfpn_manuscript/` and rebuild the drafts and reports as `2026-12-21_12h`.

**Spec:** the owner's messages of 2026-12-21 (quoted in the decisions below). Branch `round3-aidi-models-2026-12-20`, base 565eb8b.

## Owner decisions (DH, 2026-12-21)

| id | decision (owner's words in quotes) |
|---|---|
| R4-1 | AIDI: "ignore all the rates <10 and >300 ... stick to the GPS measured areas, not the farmer reported areas". Already the case in 01h/03m (824 AIDI fields in the 10-300 window, GPS area): no value changes; recorded here; the AIDI area check (validation/aidi_n_check, not committed) found 289/1,049 fields with GPS area < 0.5x or > 2x the reported field and is described in the personal report. |
| R4-2 | Fig 8 option **C**: only the spatial-model counterfactual models (main M6 and the M2-M5 sensitivity refits; M1 too where it is fitted) are fitted on fertilised plots only (N rate inside `filters: n_window_kg_ha`, 10-300) and get their yield at N = 0 by prediction from their fitted N response (extrapolation below 10). Regression, PSM, entropy balancing (need 0N plots as comparison by design), the spatial random forest and the causal forest are unchanged. "be clear in the methods section as it has consequence on the interpretation". |
| R4-3 | Response curves for the personal report: yield against N per IHS wave, Malawi and each region, "1 for the main model, but then 1 per model (including alternatives)". |
| R4-4 | Fig 1: two versions. Main paper: crop-cut surveys as one source (no EiA/AIDI distinction, map and panel b). Personal report: the EiA / AIDI / both detail (current layout). Fig 1b: sample sizes n where suitable. Fig 1a: a north arrow at the top right instead of the bare "N" at the top left. |
| R4-5 | Fig 6a: n on the cumulative ladder if possible. |
| R4-6 | Personal report: how S1-S8 are obtained; which tests are Wald and which LRT. |
| R4-7 | New version name 2026-12-21_12h. |
| R4-8 | (reverses the GPS part of R4-1, after the AIDI area checks and the owner's Google Earth look: "they seem not to be accurately tracked") AIDI N rate on the farmer-reported maize field size: "C switch AIDI to reported area". Config `aidi: n_area: reported`; kg N applied = file rate x geotraced area; 10-300 window unchanged. IHS keeps its own area rule. |
| R4-10 | "clarify in the caption that AIDI data used reported areas" (Fig 1, Table 1, Fig 3 and SI captions that show crop cuts); "draw in my report the combined AIDI-EiA (crop-cut surveys 2022/23 and 2023/24)": the pooled crop-cut label reads "Crop-cut surveys 2022/23 and 2023/24" and the personal report shows the pooled Fig 1 as well as the EiA / AIDI detail version. |
| R4-11 | "make sure I can replace the AIDI + EiA graph in the main with the one with crop-cut surveys only in the personal report (especially if both surveys are showing similar N rates)": main Fig 1 = pooled crop-cut surveys (default), with a config switch (`figures: fig1_main_crop_cut: pooled` or `detail`) that swaps which version the main draft uses, captions following the switch; the report shows both. The report states whether EiA and AIDI N rates (reported area) are similar (medians and CIs side by side). |
| R4-12 | "for the yield response curves, can you extend the N rate to 300 as it is the max used for this analysis": every yield response curve (the per-wave curves of Task 3 and the paper's RC3/RC4 curves) runs from 0 to the upper end of `filters: n_window_kg_ha` (300), read from config, not typed; a rug or shading shows where plots are sparse. |
| R4-9 | "add GPS area in the SI and/or personal report": the GPS-area AIDI results (N rate, yield, PFP-N) as a sensitivity table in the SI and in the personal report, with the area checks (GPS/reported ratio, self-crossing traces) computed reproducibly. |

## Global constraints

- Public repo: never commit data with hhid, plot ids, names or coordinates; no rds, interim/, variants/*/interim, logs/, validation/, reports/, docs/ (pfpn_manuscript/docs), .docx, `pfpn_config/*.csv`, `.claude/settings.local.json`.
- Never stage owner-modified files: `pfpn_manuscript/decisions/2026-12-14_03h_revision_decisions.md`, `pfpn_manuscript/decisions/climate_index_selection.yml`, `pfpn_scripts/01.pfpn_variable_lookup.R`, `pfpn_scripts/02.pfpn_compile.R`. Commit by path, plain `git commit` of the index; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- House R style: header block, `rm(list = ls())`, `requireNamespace` check, `pkg::fun()`, last line `# ------------------------------- END OF SCRIPT --------------------------------`; config-driven (params/config.yml, CRLF line endings kept); failures loud (logs/errors.csv), no silent skips.
- Every number in the md sources is a `{{key}}` from 06 (`tables/text_numbers.csv`); every text claim about the results has a guard in `text_claims_check`.
- Figures Nature Food style (lib_fig_nf): minimal text in the PNG, short labels, real legends, data saved next to each figure (csv / gpkg), no exact household / EA / crop-cut coordinates in any committed file.
- Main run and the no-ox-cart variant (`PFPN_VARIANT=nooxcart`) never run at the same time.
- Tests: testthat suite in `pfpn_manuscript/tests/testthat` stays green; new behaviour gets tests.

## Review focus

1. The 0N plots must never enter the counterfactual fits (main or sensitivity), and the out-of-fold 0N bias must come from models that saw neither the withheld block nor any 0N plot.
2. Main-paper curves RC2-RC4 keep their round 2/3 definition (all plots, curve model by the round 2 rule); if the curve pick changes because the CV changed, it is logged and reported, not hidden.
3. Fig 1 main version must not show EiA/AIDI separately anywhere (map legend, panel b, caption); the report version must.
4. n labels must be counts of the plots actually used for each estimate (source and IHS-near), read from the tables, never typed.
5. Methods text must say plainly that the counterfactual AE-N extrapolates the fitted response below 10 kg N/ha while the forests and matching estimators use observed 0N plots.

---

### Task 1: Fig 1 (two versions, n, north arrow) and Fig 6a n

**Files:** `scripts/03m_sources_matched.R` (pooled crop-cut rows / layers if needed), `scripts/04_figures.R`, `scripts/lib_fig_nf.R`, `scripts/04j_figures_report.R` (report version), `scripts/03_analyses.R` only if Fig 6 n is not yet in `ladder_trend_verdicts.csv`, captions in `drafts/src/NF_analysis_PFPN_Malawi.md`; tests in `tests/testthat/test_lib_fig_nf.R`.

- Main `figures/Fig1_data_map.png/.pdf`: crop-cut surveys as ONE source (one map symbol and colour, one row in panel b, from the pooled F1b row); report version `figures/report/Fig1_data_map_cropcut_detail.png/.pdf` (or the folder 04j already uses): the current EiA / AIDI / both layout.
- Panel b: n of source plots and n of IHS plots within 20 km for every row, from F1b `source_plots` / `ihs_near_plots`, placed where readable (e.g. under the row label: "n = 951 | IHS 1,234"); same in both versions.
- Panel a: north arrow (arrow + "N") at the top right, inside the map frame, not overlapping data; remove the bare "N" at the top left; the scale bar keeps its least-busy-corner rule and must not collide with the arrow.
- Fig 6a: n plots at each step of the cumulative ladder (L1-L5), from the ladder table (add an `n` column in 03 if absent), as small text at the right end of each row or in the y label.
- Tests: north arrow present in the top-right quadrant; main version has no EiA/AIDI label; n labels equal the table values.
- Verify by opening both PNGs and Fig 6.

### Task 2: counterfactual models without 0N plots (R4-2)

**Files:** `scripts/03f_response_curves.R`, `scripts/03r_model_ae.R`, `scripts/lib_nf_revision.R`, `scripts/06_text_numbers.R`, `scripts/05_supplement.R` (captions/tables if needed), `drafts/src/NF_analysis_PFPN_Malawi.md`, `drafts/src/NF_analysis_PFPN_Malawi_SI.md`, `params/config.yml` (new key, CRLF), tests.

- New config key `response: fit_sample: fertilised` (values `all` = round 3 behaviour, `fertilised` = R4-2), comment citing R4-2.
- 03f spatial CV: for each withheld block, every candidate is fitted on the fertilised plots (N in the window) of the OTHER blocks and predicts ALL plots of the withheld block. CV RMSE (model choice) on the withheld fertilised plots; RC6 0N bias (raw and reweighted) on the withheld 0N plots = extrapolation bias; fertilised bias as before. RC1 records `fit_sample`. Cache signature includes `fit_sample`.
- The full-sample pick (and M2-M5 sensitivity refits in 03r, M1 where fitted) is fitted on fertilised plots only; 03r predicts each fertilised plot at its own N and at N = 0; AE-N = (Ŷ(N) − Ŷ(0)) / N as now. MA1 gets a `fit_sample` column and the note says "0N predicted by extrapolation below the lowest fitted N (10 kg N/ha)".
- Curves RC2-RC4: the curve model keeps the round 2 rule and is fitted on ALL plots as before (not changed by R4-2). If `pick_curve_model` changes its answer because the CV changed, log it and say so in the report; do not force M3.
- Spatial random forest (RF1) and causal forest (CF1): untouched.
- Text: Methods paragraph states the fit sample and its consequence for interpretation (counterfactual AE-N depends on the model's functional form between 0 and 10 kg N/ha; the 0N plots are a true out-of-sample check of that extrapolation, reported as the 0N bias; forests and matching use observed 0N plots, so the methods differ in identification). Results, Fig 8 caption and SI captions updated; guards in `text_claims_check` for every new claim.
- Tests: no 0N row reaches any counterfactual fit (unit test on the lib helper that builds the training set); cache invalidated when fit_sample changes.

### Task 3: per-wave response curves for every model (R4-3) and report sections (R4-1, R4-6)

**Files:** new `scripts/03s_curves_by_wave.R` (after 03r in run_all), new `scripts/04k_figures_curves_by_wave.R` (or inside 04j), `drafts/src/2026-12-20_round3_personal_report.md` copied to a new source `drafts/src/2026-12-21_12h_round4_personal_report.md`, tests.

- For each model M1-M6 fitted on fertilised plots (the Task 2 fits; read interim rds, refit only if absent), partial-dependence curves: for N on a grid 0 to the upper end of the N window (300 kg N/ha, R4-12), set every plot's N to the grid value, predict, average over the plots of each IHS wave, Malawi and each region (North, Central, South). Below 10 kg N/ha drawn dashed (extrapolation).
- Main-model figure: M6 curve with 95% band from `gam_draws` (parameter draws), panels wave x area. Comparison figure: all six models as lines in each panel (legend by model), M6 band underneath.
- Tables `tables/RC7_curves_by_wave.csv` (model, wave, area, N, mean, low, high where available) saved next to the figures; figures in `figures/report/`.
- Report source sections: (a) AIDI area check (counts from validation/aidi_n_check/aidi_area_disagreement.csv as numbers computed by a script, no coordinates); (b) how S1-S8 are obtained (table); (c) tests used: Wald (fixest coeftable t-tests with clustered SE, fixest::wald joint tests, sdmTMB::tidy z and Wald CIs, summary.gam) vs LRT (03i variance component, anova refit = FALSE, halved p); (d) per-wave curves with both figures; (e) the R4-2 change and its consequence.

- R4-8/R4-9 (added 2026-12-21): 01h already computes the reported-area rate (config aidi: n_area; GPS rate kept as N_rate_gps, area_gps_ha, area_rep_ha in interim). Add in 01h: per-field area-check flags computed from the trace in memory (GPS/reported ratio, < 0.5 or > 2, self-crossing via sf::st_is_valid, points) without keeping coordinates; table `tables/A2_aidi_area_sensitivity.csv` (AIDI fields in the 10-300 window on each area: n, median N rate, yield, PFP-N with 95% CI as T1 does) and `tables/A3_aidi_area_checks.csv` (counts). SI table + caption (05, SI md) and personal-report section; 06 keys; Methods sentence that AIDI N rates use the reported field size and why.

### Task 4: reruns and builds

- Main: from 01h (AIDI change reaches 03, 03e, 03h, 03i, 03m), i.e. `PFPN_ONLY=01h,03,03e,03h,03i,03m,03f,03r,03s,04,04j,04k,05,06` (03f reuses its CV when the model data are unchanged), then the no-ox-cart variant, sequentially; tests; commit outputs (tables, figures; no interim).
- Builds: drafts `2026-12-21_12h.NF_analysis_PFPN_Malawi(.docx, _SI.docx)` tracked against `drafts/2026-12-15_21h.*`; reports `2026-12-21_12h_round4_report`, `2026-12-21_12h_personal_report` (+ no-ox-cart annex).
