# NF round 3 — AIDI as its own crop-cut survey, model choice with Maxwell's geo-additive model, model-based AE-N in Fig 8

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development. Steps use `- [ ]`.

**Goal:** (1) AIDI 2023/24 becomes its own crop-cut survey (harvest 2024, El Niño season) in Fig 1 and Table 1; (2) the yield-model choice compares sdmTMB without SVC (M2), with SVC (M3, M4), the random forest (M5) and Maxwell Mkondiwa's geo-additive model (M6), and reports each model's out-of-fold bias on true 0N plots; (3) Fig 8 drops the production function and gains two methods: the chosen model's counterfactual AE-N and a causal forest.

**Branch:** `round3-aidi-models-2026-12-20` (from `revision-2026-12-13` at 64ffadc).

**Spec:** this file (owner decisions below, 2026-12-20, decided_by DH). Context: `2026-12-20_NF_round2_design.md`, `2026-12-20_NF_round2_plan.md`.

## Owner decisions (2026-12-20, DH)

| id | decision |
|---|---|
| R3-1 | Push `revision-2026-12-13`; round 3 on a new branch. |
| R3-2 | AIDI = its own crop-cut survey ("AIDI 2023/24", harvest year 2024, El Niño season). Fig 1 details crop-cut surveys: EiA, AIDI, and both pooled. Other figures keep the pooled "Crop-cut surveys". |
| R3-3 (option 1B) | Maxwell's draft (2026-12-17) has no plot-level Bayesian yield model; its plot-level yield model is the geo-additive model (smooth N response + smooth spatial surface). That is candidate **M6**. His causal forest (grf) becomes an extra AE-N method in Fig 8. His empirical-Bayes intrinsic-growth model (Battisti et al. 2024, ADD admin yields) is a foresight tool, not a plot model: noted for later (docs/NEXT.md), not built. His code repo (MaxwellMkondiwa/Malawi-NUE-Model) is not reachable (GitHub 404), so M6 follows the draft's description. |
| R3-4 (option 2A) | Candidates M2, M3, M4, M5, M6 (M1 stays as a baseline in the table). Best = lowest mean spatial-block CV RMSE; models within 1% of it are tied; ties go to the smallest absolute out-of-fold bias on true 0N plots. |
| R3-5 | Fig 8: the production function leaves Fig 8 (its B1 table stays, SI robustness). New method **"Spatial-model counterfactual"**: AE-N_i = [ŷ_i(N_i) − ŷ_i(0)] / N_i for each fertilised plot, chosen model, mean per wave. New method **"Causal forest"** (grf). |
| R3-6 | Bias at 0N = mean(ŷ − y) on true 0N plots, with OUT-OF-FOLD predictions (spatial CV). Also reweighted (entropy balancing) so 0N plots resemble fertilised plots, and the same gap at observed N on fertilised plots. Reported for every candidate, pooled, by wave and by region. |
| R3-7 | "Continue up to the end": full reruns (main and no-ox-cart) and rebuilt drafts and report are approved. |

## Global constraints

- House rules of `~/.claude/CLAUDE.md` and the project: script header block, `rm(list = ls())` where the script pattern has it, `requireNamespace` checks, `pkg::fun()`, native pipe, `here::here()`, no `setwd()`, settings in `params/config.yml` (CRLF line endings — keep them), loud failures to `logs/errors.csv`, joins assert cardinality, last line `# ------------------------------- END OF SCRIPT --------------------------------`.
- Public repo: never commit *.rds, interim/, variants/*/interim, logs/, validation/, reports/, docs/, drafts .docx, `pfpn_config/*.csv`; never export household, EA or crop-cut coordinates; per-plot predictions stay in `interim/`.
- Commit by path; to untrack use `git rm --cached` + plain `git commit`. Never push. Messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- No survey weights in Fig 8 methods (as the other methods). Same sample definitions as now unless stated.
- Fig 8 hard check (`lib_fig_nf.R` fig8_survey): exactly 5 waves per method — keep it, extend the method list.
- Tests: testthat in `pfpn_manuscript/tests/`; whole suite stays green (284 expectations before this round).
- Figures Nature Food quality, Okabe-Ito colours, no in-plot sentences.

## Review focus

1. A model failing in some CV blocks (NA RMSE) must not win or silently lose: logged, shown in RC1 (`failed_blocks`), excluded from the choice only with a log line.
2. Out-of-fold predictions must be truly out-of-fold (fit on other blocks only) — the bias table is meaningless otherwise.
3. If the chosen model is M5 or M6, the curves (RC2–RC4) still need sdmTMB draws: the existing fallback extends to M6, logged.
4. AIDI split must not change pooled numbers anywhere except where a per-survey row is added (Table 1 pooled row, Fig 3, Fig 6, Fig 7 unchanged).
5. Causal forest with a continuous treatment estimates an average partial (marginal) effect, not (Y(N)−Y(0))/N: the caption and text must say so.

---

### Task 1: AIDI as its own crop-cut survey in Fig 1 and Table 1

**Files:** `scripts/03m_sources_matched.R`, `scripts/lib_fig_nf.R` (palette `NF$src`, shapes), `scripts/04_figures.R` (Fig 1), tests.

- Fig 1b (`F1b_dumbbells.csv`): crop-cut rows become three: "Crop-cut survey EiA 2022/23", "Crop-cut survey AIDI 2023/24 (El Niño)", "Crop-cut surveys, both" (exact labels in config `sources: crop_cut_labels`, new key). Each compared with IHS plots within 20 km as now.
- Fig 1a: EiA and AIDI cells drawn as two series (same shape family, two colours, both distinct from on-farm/on-station/IHS colours); 0.05° cells with ≥ 3 plots rule unchanged, per survey. `Fig1a_map_layers.gpkg` `sites` layer gets `survey` column.
- Table 1 keeps its pooled crop-cut row and per-survey rows (check labels match the new config labels).
- Everything else pooled: assert in a test that pooled crop-cut numbers in T1 and F3 are unchanged by the split.
- Caption text for Fig 1 in `drafts/src/NF_analysis_PFPN_Malawi.md` updated (EiA, AIDI, both; AIDI season = 2023/24 El Niño).

### Task 2: model choice with M6 and out-of-fold bias at 0N

**Files:** `scripts/03f_response_curves.R`, `params/config.yml` (`response:`), `scripts/lib_nf_revision.R` (helpers), tests.

- M6 (geo-additive, Maxwell): `mgcv::gam(yield ~ s(N, k = k_N) + s(R, k = k_R) + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + s(Xe, Ye, k = k_xy), method = "REML")`; `k_N`, `k_R`, `k_xy` in config `response: gam:` (5, 5, 100). Label "geo-additive model (mgcv, Mkondiwa et al. draft)". Prediction with `stats::predict(m, nd)`.
- Config `curve_candidates: [M2, M3, M4, M5, M6]`.
- CV stores out-of-fold predictions per plot for every model: `interim/rc_cv.rds` gains `oof` (row id, block, model, pred). Cache signature includes the model list (already) so the cache rebuilds.
- Selection (helper `pick_model(choice, bias0, tol = 0.01)` in lib): lowest mean RMSE among candidates with no failed blocks; within `tol` → smallest |bias at 0N| (pooled, unweighted). Replaces the complexity tie-break; RC1 gains columns `bias0`, `bias0_pct`, `tie`, `rule`.
- Bias table `tables/RC6_oof_bias.csv`: model × group (pooled, wave, region) × target (`0N plots`, `0N plots reweighted to fertilised`, `fertilised plots at observed N`): n, mean_obs, mean_pred, bias (pred − obs, kg/ha), bias_pct, rmse. Reweighting: `WeightIt::weightit(fert ~ R + CV + seed_OPV + seed_hybrid + OM_used + log_area + t + region + Xe + Ye, method = "ebal", estimand = "ATT")`, 0N plots carry the weights. Bias with a weighted mean.
- Curves: fallback to the best sdmTMB model when the pick is M5 or M6 (log line + errors.csv row, as now for M5).
- `interim/rc_model_choice.rds`: the pick refitted on the full sample (for Task 3).
- Tests on a small synthetic data set: oof rows = plots × models, each plot predicted by a model not trained on its block; `pick_model` tie-break cases; bias sign (pred > obs → positive).

### Task 3: Fig 8 — spatial-model counterfactual and causal forest

**Files:** new `scripts/03r_model_ae.R`, `scripts/run_all.R` (03r after 03p, header line, runtime), `params/config.yml` (`model_ae:`), `scripts/lib_fig_nf.R` (F8_*), `scripts/04_figures.R` (fig8 call), tests.

- Spatial-model counterfactual: chosen model from Task 2 refitted on the 03f sample; for each fertilised plot AE_i = (ŷ(N_i) − ŷ(0))/N_i; per wave mean + pooled. 95% CI from `model_ae: nsim` (500) parameter draws (sdmTMB `predict(nsim=)`; GAM: draws from `mgcv` coefficients' normal posterior via `predict(type = "lpmatrix")`); if the pick is M5, spatial-block bootstrap as 03p (config `rf:`). Output `tables/MA1_model_ae.csv` (method, model, wave, estimate, ci_low, ci_high, plots, ci_method). Also per-plot AE stays in interim only.
- Causal forest: `grf::causal_forest(X, Y = yield, W = N, clusters = EA id, num.trees = model_ae: cf_trees (2000), seed = cfg$seed)` on the forest-method sample (`rf_ae_sample()`, N 0–300); X = R, CV, seed_OPV, seed_hybrid, OM_used, log_area, year, X, Y. Per wave: `grf::average_treatment_effect(cf, subset = wave == w & N > 0)` (average partial effect on fertilised plots; CI = ± 1.96 SE); pooled too. Output `tables/CF1_causal_forest_ae.csv` (same columns as MA1, plus `estimand = "average partial effect"`).
- Fig 8: methods = Regression, Propensity-score matching, Entropy balancing, Spatial-model counterfactual, Spatial random forest, Causal forest (6). Production function removed from F8_*; colours: keep the four existing, new two from Okabe-Ito / colour-blind-safe set distinct from source colours (validator in dataviz skill). `fig8_survey(ae, rf, ma, cf)`; the 5-waves-per-method check stays.
- Tests: synthetic data with a known linear response (AE known) → both methods recover it within tolerance; fig8_survey errors when a method is missing.

### Task 4: numbers, text, SI and report

**Files:** `scripts/06_text_numbers.R`, `drafts/src/NF_analysis_PFPN_Malawi.md`, `drafts/src/NF_analysis_PFPN_Malawi_SI.md`, `scripts/05_*` (new SI tables: RC1 with bias columns, RC6, MA1, CF1), `params/supplement_numbering.csv`, `scripts/09_report_annex.py` (sections for RC6, MA1, CF1, the M6 model and the 0N bias explanation), `docs/NEXT.md` (Maxwell's empirical-Bayes foresight idea).

- Methods text: model candidates with formulas (M2–M6, M6 credited to Mkondiwa et al. draft), selection rule, bias definition and its two limits (out-of-fold; bias where 0N plots are, reweighted check), two new AE-N methods with their estimands; AIDI as separate survey in the 2023/24 El Niño season.
- All numbers through `{{keys}}`; no typed numbers. Production-function sentences in the Fig 8 results move to SI robustness.

### Task 5: runs and builds (controller)

- Main: `PFPN_ONLY` = 03f, 03m, 03r, 04, 04b–04j as needed, 05, 06 (dependency check first: anything reading `rc_model*.rds` or F1b/T1 tables reruns). Then the no-ox-cart variant, same list.
- Tests, then drafts `2026-12-20_<HH>h.*` (`--track` against the 01h drafts) and the report + no-ox-cart annex.
- Final whole-branch review, one fix wave, ledger closed.
