# Ideas for later rounds

**Naming rule (owner DH, 2026-12-24, from commit f6a6e8e on):** a "round" means a full rerun of the pipeline or a major shift in study design. Smaller changes are not rounds: files only get a new date and hour in their name, and no round number in file names, headings or commit messages.

## Job 2 (not started): causes of variation in N recovery, Malawi IHPS panel
- Panel now compiled (2026-12-08): IHPS rounds 2010, 2013, 2016, 2019, 2024 (`program == "LSMS_MWI_IHPS"`, `panel_case_id`).
- Disentangle within-household changes in yield response: N rate, timing/split (ag_d39 application blocks), product mix (NPK basal vs urea top-dress), organic inputs, weeding labour, seed type (local vs hybrid), planting date, rainfall (CHIRPS) and soil (SoilGrids), plot tenure.
- Household and plot fixed effects; correlated random effects (Mundlak) for time-invariant soils.
- Random forest + SHAP (dropped from the manuscript, CV R2 0.20-0.28) could return here with panel covariates.
- Link to LANDSTOCK (manure availability) for organic N.
- Plot-level tracking across rounds: check whether IHPS plot IDs are stable (gardenid/plotid) before plot FE.
- Agronomic efficiency with panel: compare same household's fertilized vs unfertilized plots (within-household design).

## Data / pipeline
- IHPS 2024: no geovariables in the zip -> district centroids; could inherit 2019 EA coordinates for non-movers.
- Harvest heaping (500/23, 400/23): consider interval-censored models.
- Manuscript decisions: `pfpn_manuscript/decisions/2026-12-08_design_decisions.md`.

## From the PFP-N manuscripts (2026-12-09)
- Rainfall control: the 2016 and 2024 rounds follow El Nino droughts (recalled + Archer et al. 2017 for 2015/16; 2023/24 not yet referenced). Add CHIRPS season rainfall per EA (climate-ingest) and refit the trend with a rainfall term; check whether the cross-section decline survives.
- Unshelled maize: ask NSO / World Bank LSMS whether "unshelled" includes husks and how the unshelled conversion factors were measured (ox-cart volumes). If a grain-equivalent factor exists, replace the 0.75 assumption (decision H2r).
- Ox-cart over-reporting: survey-implied grain per WB cob weight (S_unshelled_implied_ratio.csv) is below any field shelling ratio; consider an EA-level calibration of ox-cart harvests against shelled neighbours as a further sensitivity.
- Heaping: interval-censored or rounding-aware models for N (multiples of 11.5 kg) and harvest (multiples of 50 kg).
- AE: within-household design in the panel (same household's fertilised vs unfertilised plots) - belongs to Job 2.
- 2023/24 El Nino reference: find a peer-reviewed source (Crossref-checked) before the drought sentence covers 2024 in print.

## From NF round 3 (2026-12-20)
- 2050 foresight extension (not done; owner R3-3): Maxwell Mkondiwa's empirical-Bayes model of intrinsic yield growth (draft 2026-12-17, after Battisti et al. 2024), fitted to admin-level (ADD) maize yields, could project district yield trends to 2050 and be compared with the response-curve 2050 scenarios (RC3, RC5). It is a foresight tool on admin yields, not a plot-level yield model, so it was not a candidate in the model choice. Needs the ADD yield series and a Crossref-checked reference for Battisti et al. 2024 before any use.
- Tie-break target M2 (not tested): if config `response: tie_break_target` ever picks M2 (target `fertilised` does today), 03r stops, because M2's sdmTMB parameter draws fail on the real data (hessian not positive definite). Make the M2 draw path robust (e.g. a refit with another mesh, or a bootstrap CI) before switching to the `fertilised` target.
- M6 has no N x time, N x weather or N x location term, so its Fig 8 counterfactual AE is flat across waves by construction. An M6 variant with s(N, by = wave) or a te(N, R) term could be added as a candidate if the owner wants a per-wave model AE from the geo-additive family.

- (2026-12-21, round 3 final review minor 8) In a variant run (`PFPN_VARIANT`), 06 still stops on a failed `one()` lookup or an NA claim instead of logging a NOTE like `text_claims_check` does. Make the lookups variant-tolerant (NOTE + errors.csv row) if a variant ever lacks a table row the main run has.
- (2026-12-21, minor 12) Fig 8: the on-station reference band could be drawn as two thin lines instead of a grey band, to keep it apart from the error bands of the estimators.

## From NF round 4 reviews (2026-12-21, minors left as notes)
- (Task 3 minor 11) Tests: the RC7 table assembly of 03s (the `extrapolated` flag, the one-to-one join of the M6 band) and `split_range()` of 04k have no unit test; the "no coordinates out of 01h" rule is an in-script `stopifnot` only. Move both pieces into lib functions and test them.
- (Task 3 minor 12) Fit cache: `rc_fit_sig()` does not include the code of `rc_fit()`, so a change of a model definition in the lib reuses stale fits in `interim/fits/` until `cache_version` is bumped by hand. Hash `deparse(rc_fit)` into the signature, or keep a comment next to `rc_fit()` to bump `cache_version`.
- (Task 2) The check that the response-curve model is unchanged compares with the previous RC1 only, not with the curves themselves.
- (Task 2) A spatial CV block with no plot of the fit sample is reported as a failed block; report it as empty instead.

- (Final review m8) Two tables share the prefix A2: `tables/A2_aidi_measured_check.csv` (03m) and `tables/A2_aidi_area_sensitivity.csv` (01h). Rename the second one A4 when convenient; it touches 01h, 05, 06 and the tests (test_round4_task3.R, test_fig1_crop_cuts.R).

## For NF round 5 (owner decisions and notes of 2026-12-22; not started, owner has more questions first)
- **Decision (DH, 2026-12-22): Fig. 8 covariates, option A.** The Fig. 8 models keep their current covariates (all-wave set: plot area, manure, seed type, region/wave; M6 and the forests also rainfall, its CV, time and location). Soil and management (farmer soil quality, erosion, seed rate, weedings) are reported only as an SI robustness check. For the linear methods this already exists: 03l table CMP2 (PSM and entropy balancing with + seed rate, weedings, soil quality, erosion, IHS 2016 + 2019: AE-N 9.0-9.1 against 9.3-9.4 with the current set on the same plots; 2013 not estimable, 3 unfertilised plots with every variable). Needed: SI sentence + table citing CMP2. Add an M6 check only if a reviewer asks. Rejected: B (erosion + seed rate in every Fig. 8 model) and C (everything; loses 2010 and 2024, weeding is a bad control).
- Text (owner suggestion): say SoilGrids SOC, clay and pH and iSDA sand were tested first and dropped from the final models (03t RV14b/RV14f: only pH had a weak level effect, p = 0.03; none changed the response to N).
- Report: add the 03t sections 5-6 results (RV14f all waves and continuous forms, incl. clay, pH, sand; RV14g causal forest with soil and management) to section 9d of the round-4 personal report, then rebuild it once.
- Possible SI sentence (owner to accept): plots rated poor by the farmer yield about a quarter less than plots rated good at any N rate, with no detectable difference in the response to N (RV14e/RV14f), and the spread within a soil class stays several times larger than the difference between classes (RV14c).
- Check: config `ae: covariates` (log_plot_area, OM_used, intercrop_fraction, adm2, wave, female_head, hh_size) is not what the code uses (`ae_terms_base` in lib_nf_revision.R: log_area, OM_used, seed, region). Align the config with the code, or drop the stale key.

### Added 2026-12-23 (owner DH; round 5 still not started)
- **Decision (DH, 2026-12-23): means and medians.** The main paper keeps the geometric means where they are needed. Medians are the alternative, shown only in the personal report, with every R script that reproduces the graphs and maps (04t gives PFP-N by wave with the median-regression line, change from 2010, and the source time series; median maps are Fig. 2, 04d).
- **SR6 (owner, 2026-12-23): no quadratic.** Redrawn with the Mitscherlich form by 04u (`figures/report/SR6_response_curves_mitscherlich`). To do in round 5: swap it into the supplement (04e, caption, numbers in 06, Methods text on the response curves), and keep the quadratic behind a config switch. Evidence: 03v, table RV16. On the kg/ha scale all seven forms are within about 0.1% in cross-validated error; the Mitscherlich k runs to the end of its grid (the data do not show where the curve flattens), and only the log-scale quadratic falls at high N. Note that the published "exponential" is fitted to log yield, so it is not a Mitscherlich curve in kg/ha; say so in Methods.
- **Decision (DH, 2026-12-23): household wealth is left out of round 5.** 03u, tables RV15: the asset index raises R2m of log PFP-N from 0.174 to 0.189 and lowers the yield prediction error by 1.3-1.7%; no change in the N response. Not in the main models; at most one more check, and no work planned on it.
- Median trend: 04t gives +1.2%/yr nationally (0.3 to 1.6, no covariates) against +0.2%/yr (-0.3 to 0.8) for the main log-mean model. Same message (no decline), but explain the difference if both are shown.
- Slide 8 / Fig. 4 text: 20 checks are drawn (not 18); the harvest-conversion checks S3 and A, which turn the trend negative, are in Fig. 6 only.
- 03u, 03v, 04t and 04u are not in `run_all.R`: they write to the main folders in every run, which the variant check forbids. Make their output paths variant-aware before registering them.
- **Done 2026-12-23 (owner asked for it before round 5): yield on plots with 0 N, each source against IHS plots with 0 N within 20 km.** Scripts 03w (table RV17) and 04v (Fig. 1 with 0 N triangles); section 2.2 of the personal report; talk slide 5 (deck 14h). Left for round 5: decide whether the paper shows it, and whether all 0 N plots or the strict controls (no P, manure or Gliricidia) are the main trial rows.

### Added 2026-12-24 (owner DH: test the slope at a constant intercept; make it complete, main message to the NF paper; check whether the main models must be redefined)
- **Gap found by the owner.** 03t tested level first (B vs A), then slope given level (C vs B), never slope alone with a shared intercept (D). On fertilised plots only (log-log), B and D cannot be told apart for soil quality (AIC difference 0.7), so the reading "level moves, slope does not" was too strong.
- **Exploratory test with the 0 N plots** (IHS 2013-2019, 6,574 plots, 1,856 with 0 N, nearly all 2016 and 2019; same covariates and random intercepts as 03t; kg/ha, linear in N; local copy of the code in `validation/round5_slope_test/`, not in git):
  - soil quality: slope differs (C vs B p = 0.0002): good 9.4 kg grain per kg N, poor 2.8 less (1.4 to 4.2). In %, the gap is the same at 0 N (-27%, -35 to -18) and with N (p = 0.85).
  - erosion: no gap at 0 N; slope only (p = 0.002): high erosion 3.0 kg per kg N less (1.0 to 5.0).
  - seed rate: level only in kg (high vs low +445 kg/ha at 0 N, 362 to 527; slope p = 0.47). Seed rate and yield share the same plot area, so area errors can create part of this.
  - number of weedings: weak (p = 0.07); date of first weeding: nothing (p = 0.72); SoilGrids SOC: weak (p = 0.09).
- So "practices do not change the response to N" is not supported for soil condition. Slide 13, key messages and section 9d need the corrected reading.
- To do in round 5: project script with models A, B, C, D, linear and concave forms, cluster bootstrap, joint model of all factors, 2010 for soil variables; trials as a second test where a practice is crossed with N, including 0 N.

### Round 5 done 2026-12-24
- Done: level or slope test (03x, 03y; NF Fig. 9), AE-N by soil class (Fig. 8b), trend with soil condition (unchanged), SR6 without the quadratic, SI text on soil variables, 0 N comparison in the SI, model input tables (11), list of scripts (12), chance of reaching a PFP-N or AE-N (03za, personal report).
- Open, owner decides: (a) CAROB `doi_10.25502_20180814_1554_HJ` codes NK and NP plots as 0 N; drop it from the 0 N uses (03w, 03e trial AE-N, 03za) and report it to CAROB, or keep it; (b) share of plots reaching a PFP-N or AE-N in the NF paper or not; (c) opening of the NF paper: why this matters now.
- Check: number of display items and words allowed by Nature Food (now 9 figures; main text about 7,060 words by the build count).
- Not done: grf DOI Crossref check; stale config key `ae: covariates`; Mkondiwa reference wording; literature check of the novelty of the soil-condition result.

### Round 6 done 2026-12-24 (owner DH: "1A", 2C, 3B)
- **CAROB `doi_10.25502_20180814_1554_HJ` left out of all 0 N uses** (`carob: zero_n_exclude`). Our copy is of 2026-08-28; the public CAROB script was corrected on 2026-11-01, so there is nothing to report on it. On-farm trials: median yield at 0 N 1,000 -> 896 kg/ha, AE-N 23.1 -> 25.5; the rise of trial AE-N over the years came from this data set and is gone.
- Chance of reaching a PFP-N or AE-N: sentence and SI figure in the NF paper; district maps in the personal report (districts differ, but their order changes between 2010-2013 and 2016-2024, so no stable pattern).
- Opening of the NF paper rewritten; distribution of subsidised fertilizer added (03zb, 04za): South to Centre between the 2019 and 2024 rounds.
- 2026-12-24, 19h: subsidy against PFP-N, AE-N and food shortage (03zc, 04zb) is in the personal report only (Section 9j). Owner: not in the NF paper, since most of the variation is within districts. Owner decision, 2026-12-24 22h: the subsidy geography is removed from the NF opening, Methods and SI (figure and table); the fall from 2.5 to 1.5 million beneficiaries stays. Everything on where subsidies go is in the personal report only.
- 2026-12-26, 19h (owner): the slopes-only model (common intercept) is dropped from the NF paper, SI and scripts 03x, 03y. Level at 0 N = joint Wald test of the class intercepts in the full model; slope = likelihood-ratio test. Curves with levels only, slopes only and both (04zc) are in the personal report only.
- Open: (a) `doi_10.7910_DVN_UJIPSW`, 9 plots named "+NPK +urea" coded 0 N: look at the original file; (b) download the current CAROB release and rerun the trial steps at the next full rerun (also corrects 6 plots of `_0923_HJ`); (c) the variant runs still hold the trial numbers from before this change; rerun them with the next full run; (d) `pfpn_scripts/03` frontier figure (talk) still holds the `_1554_HJ` plots.
- Done: grf DOI checked on Crossref.
