# Ideas for later rounds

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
