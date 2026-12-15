# Response to the owner's comments on the 09h draft (and on 08h and the 09h SI)

2026-12-15, 21h. Drafts reviewed: `2026-12-15_08h…_deo.docx` (partly), `2026-12-15_09h.NF_analysis_PFPN_Malawi_deo.docx` and `…_SI_deo.docx`.
New drafts: `drafts/2026-12-15_21h.NF_analysis_PFPN_Malawi.docx` and `…_SI.docx`, built from `drafts/src/*.md`.

## Rules the owner gave in this round (apply to later rounds)

1. **Where robustness numbers go (farm size paper structure).** Methods describe procedures only, with the numbers needed to justify a model choice. Robustness results go in a short paragraph at the end of the Results section they support, with SI references. Examples: the range of the spatial field, the Shapley values, the EA-versus-district field check. (I could not save this to Claude's memory because that write was refused, so it is recorded here.)
2. **Supplementary items in number order.** The SI lists figures and tables in the order in which the main text first cites them. The builder (`08_build_docx.py`, new function `order_supplement`) now sorts them at every build, whatever their order in the SI source file.
3. **Log and linear axes.** When the owner asks for a figure without a log axis, give both versions. In this round: Fig. 7b is linear in the main text and has three axis versions in SI (`fig7b_log`); the yields of unfertilized plots have a log version and a linear version in SI (`yield_unfert`, `yield_unfert_linear`).

## Decisions taken by the owner in this round (AskUserQuestion, 2026-12-15)

| Topic | Decision | Where |
|---|---|---|
| Ox-cart conversion (C69) | Keep option A (all L4 plots, regional WB factor × 0.77) as main. B and C are reported as checks. The owner will read the B note and advise. | `drafts/2026-12-15_19h_oxcart_option_B_note.md`; ST `oxcart_options` |
| Seed (C46) | Three classes in every model: local or traditional, OPV, hybrid. | 01c, 03*, config `tier1` |
| Discussion (C13/C14) | Interpret first (what the results mean and do not mean, their validity), then a single implications paragraph at the end. | Discussion |

## Comment by comment

| Comment | Owner's point | What I did |
|---|---|---|
| 09h SI C0 | "I want to see this curve as well" (the exponential response, k = 100) | New SI figure `resp_shapes` (`figures/report/R23_3_response_shapes.png`): quadratic, exponential (1 − exp(−N/k), k = 100) and linear-plateau, with and without El Niño. |
| 08h C3 | "Correct it, and all the refs" (Zambia sentence) | Kept the sourced sentence: 87% of the Ministry of Agriculture's K7.3 billion (FISP + FRA), 73% FISP alone, Yellow Book 2022 [zambia2022yellowbook]. |
| 08h edits | "price surges"; "Two sustainability questions … in sub-Saharan Africa, wherever fertilizer policy is debated" | Both carried into the new text. |
| 09h tracked edits | Abstract "(95% confidence interval or CI …)"; para 23 "was lower than zero", "all of them declines" deleted; "; none comes from on-farm trials" deleted; "Two points were not computed"; para 36 sentence on the soil's contribution; ladder labels with "="; "triangular mesh"; "lacking any covariate"; GDD sentence deleted; "omitting none or each study in turn"; covariate paragraph edits; "used for the map only" deleted | All kept. |
| C4 | Drop Zambia and use the documented Malawi ratio, 0.77 if needed | Shelling ratio = 0.77, the median of the 2022 EiA crop cuts in Kasungu and Lilongwe (522 samples, 182 farms; IQR 0.57–0.83; 95% CI of the median 0.73–0.78). Zambia removed from the text, Fig. 6b, SI Fig. `shelling_ratios` and SI Fig. `implied_ratio`. The grey bands now show the Malawi IQR, not the Zambian 0.68–0.86. Full pipeline rerun at 0.77; the sensitivity grid includes 0.77. Decision log row H2r-c. |
| C10 | Soil-N depletion as a possible mechanism | Discussion paragraph 2: residues removed, too little organic input, soil organic N depleted, less mineralization, more dependence on external N. Cites snapp1998, chivenge2011, ngwira2013, vanlauwe2015, tittonell2013. Also says what our data cannot test (no soil N or SOM measurement; mapped SOC is static) and names alternative explanations. |
| C12 | Syntheses pool data because data are scarce and decisions are urgent; do not condemn them | Discussion paragraph 4: soil data come from few profiles [hengl2015], land health is rarely monitored over time [shepherd2015], on-farm response data are scattered [ichami2019], and decisions cannot wait. Syntheses are useful for levels; less so for trends. |
| C13 / C14 | Interpret before implications; no easy solutions | Discussion restructured: (1) summary; (2) meaning of decline at constant AE (mechanism, alternatives); (3) validity and limits; (4) measurement literature (C15); (5) syntheses (C12); (6) one implications paragraph at the end, worded as "merit evaluation" and "if confirmed". |
| C15 | Who else works on measurement, and how it changed their conclusions | Discussion paragraph 4: crop cuts weaken or remove the inverse farm-size relationship [desiere2018; gourlay2019]; GPS vs reported area [carletto2013]; non-random missing GPS [kilic2017]; measurement error changes returns to inputs [abay2020; abay2021]; recall error [wollburg2021]; crop-cut accuracy [kosmowski2021]. |
| C16 | Why 2013 is IHPS only; what happened in other years | Methods, Data: no separate cross-section was fielded in 2013; the IHPS round was the national survey, so its 633 plots enter both models and are counted once. In 2016, 2019 and 2024 the panel ran alongside a separate cross-section. |
| C17 | How the weights were determined (WB documentation) | Methods, Data: two-stage design (EAs with probability proportional to size within district × urban/rural, then 16 households per EA). The weight is the inverse selection probability, adjusted in 2024/25 for non-response and calibrated to projections. Panel weights start from the 2010 probability and are adjusted for attrition and split-offs. **To check by hand:** the 2024/25 adjustment wording against the IHS6 Basic Information Document (I recall it; I did not re-read the PDF this round). |
| C18 | SI list of harmonized studies | New script `03j_carob_studies.R` → `tables/T_carob_studies.csv`, SI table `carob_studies`: 19 CAROB data sets for Malawi maize (17 trials, 2 surveys) with title, authors, publication, design, rows and licence. |
| C19 | No cleaning at that stage; missing values discarded, not imputed | Methods, Variables: "No value was changed or removed at this stage, even where it appeared implausible…"; complete-case analysis, with white2010 and hughes2019. Also says that sample size does not remove bias when missingness depends on the outcome. |
| C20 | Where are regional values? If none, use national values directly | The WB file has region-specific factors for 40 of the 44 maize unit × condition combinations, and they differ between regions in 36 (e.g. unshelled ox-cart: Central 682 kg, North/South 388 kg). So regional values are the main route; the national (mean of other regions) value is used only where a region lacks a factor: 4 plot records. **Bug found and fixed:** the diagnostic script `01b_harvest_units.R` had used national means for all 2010 plots (no district → region lookup). The sample builder `02` was already correct, so the main results are unchanged; 01b now uses `params/mwi_district_region.csv` like 02. |
| C21 | Reference yield: region? grid cell? | National, per survey data set (each wave of the cross-section and of the panel separately; `01_area_rules.R`, `.by = source`). Methods and SN updated. |
| C22 | Brackets in Fig. 6 labels | Done: "L1 (label units)" etc. (04_figures.R). |
| C33 / C34 | Explain the Shapley value; Methods or results? | Methods explains the procedure (16 combinations, 24 orders, average effect = Shapley value [shapley1953]) without numbers. The numbers are in a short robustness paragraph at the end of the ladder section of Results, with SI Fig. `ladder_orders` and ST `ladder_shapley`. |
| C35 / C36 / C39 / C68 | Equations, not R code; packages at the end | Methods now has numbered equations (1)–(6). The R calls are removed, and "Software and reproducibility" names the package for each procedure. |
| C37 | Is 100(e^β − 1) the back-transformation? | Yes; said explicitly after equation (1). |
| C38 | Why also fit yield and N rate? | log PFP-N = log yield − log N rate, so the PFP-N trend is the yield trend minus the N-rate trend; fitting both says which drives the change. Stated after equation (1). |
| C40 | Why a GAM if spatial models are used later? | Removed. It was redundant with the spatial field. Removed from the text, SI figure, SI table and 05. |
| C41 | Why bootstrap; which tests; adjustment? | Methods, "Uncertainty and tests": Wald tests from clustered standard errors. Bootstrap (1,000 EA resamples within wave) only for medians and geometric means, which have no simple SE formula and are clustered. No multiple-testing adjustment: one primary hypothesis; the other estimates are checks of it. |
| C43 | Do not use the half-month | Removed from text, SN and Fig. 4b (04b filter). |
| C46 | Three seed classes; drop "not recycled" | Done in all models (see decisions). Results now report OPV +20% (1–42%) and hybrid −0.5% (ns: hybrids have both +21% yield and +22% N rate). |
| C53 | Were residues, previous crop, tillage and burning used? | They were used only in "tier 2" checks (not in the main model). Because the owner deleted the list, tier 2 is removed from Fig. 4b and the text. The tier-2 rows stay in the full robustness table for traceability. |
| C56 | Baseline 1981 and formulas | Baseline 1981–2020 (config). Formulas for SPI, SPEI, anomaly, CV and aridity index are in Methods. **Bug fixed:** the 1981 December–April window needs December 1980, before CHIRPS starts, which made that anomaly all missing. `01d` now ignores the incomplete first window (`na.rm`). |
| C60 | Only keep what was really used | Every index in Methods is used in the weather re-test. Dry dekads (2 of the 18 indices) were never significant (p 0.66/0.59 with wave effects, 0.53/0.65 with linear time). **Option for the owner:** drop them (16 indices); I kept them because they were part of the pre-set list of 18 and dropping them after seeing that they were not significant would be selective reporting. |
| C61 | Remove GDD | Removed from Methods, Results, SN and SI (figure, tables, 05 list). |
| C62 | How grids were resampled | CHIRPS 0.05° averaged in 2 × 2 blocks; TerraClimate resampled by area-weighted averaging (`terra::resample`, method "average"), not bilinear. Averaging keeps totals when going to a coarser grid. Stated in Methods. |
| C63 / C77 | Pairs of indices: what do they add? If marginal, remove | Marginal: pairs reduce the 2016 shortfall a little but do not change the trend. Removed from the text, the SI table and 05. |
| C64 | Clarify "controlled" | Now "unadjusted" (no covariates) and "covariate-adjusted" (equation (3)) throughout, defined once in Methods; Fig. 4b and SI Fig. `ctrl_trend` labels changed (04b). |
| C67 | Range: result or method? | A result: in the robustness paragraph at the end of the trend section (range 201 km, 103–393). Methods only say what the range is. |
| C69 | Field location; ox-cart; why keep it in the main model? | (a) The 2010–2019 models with the field at EA coordinates give −1.46%/yr vs −1.85% with district locations on the same plots (Results robustness paragraph). (b) Ox-cart: see the note `drafts/2026-12-15_19h_oxcart_option_B_note.md` and ST `oxcart_options`. A: −1.73%/yr; B (drop unshelled ox-carts): +0.44 (−0.16 to +1.05); C (North/South factor in Central): −0.67 (−1.22 to −0.11). The reason to keep A is **not** sample size: B still keeps 2,462 plots in 2010 and 961 in 2013. The reasons are that B selects by wave and region, that the error lies in the factor and not with the farmer, and that A follows the official conversion (see note). The Results now say plainly that the magnitude of the main decline depends on this conversion. |
| C70 | Purpose of model 2 | "To identify spatial patterns in the time trend" (Methods, equation (4)). |
| C73 | Remove the Fig. 4a sentence from Methods | Done. |
| C74 | Unclear checks | Methods, "Checks": two kinds, fixed-effects checks (district intercepts instead of the spatial field, clustered SEs) and specification checks (one element changed at a time), each with its purpose. |
| C78 | Why RF; hyperparameters | Methods: a check that a model without assumed functional forms attributes the 2016/2024 shortfalls and the trend the same way. Settings: 500 trees, min node 20, default mtry (square root of the number of predictors), no depth limit, no tuning (check, not prediction). SHAP is explained in one sentence [lundberg2017]. |
| C79 | Which trial data? | "the maize experiments of the CAROB harmonized database for Malawi … listed in ST `carob_studies`" (Methods, Data and AE). |
| C80 | Explain the threshold search; what with 10 or 20? | Methods: grid search between the 15th and 85th percentiles minimizing the total sum of squared residuals (least-squares threshold estimator [hansen2000]); 15.6 g kg^^−1^^. Fixed thresholds in ST `burke_threshold`: at 20 g kg^^−1^^ AE is 9.1–10.2 kg kg^^−1^^ by wave (vs 9.1–10.3 at the estimated 15.6), so the conclusion holds. At 10 g kg^^−1^^ the model cannot be fitted: in every wave fewer than 50 plots have mapped SOC below 10 g kg^^−1^^ (SoilGrids 0–5 cm is rarely that low in Malawi); logged in `logs/errors.csv`. A plot-level POXC threshold (as in Burke et al.) is not available in the surveys. |
| C81 | Fig. 7a: vertical bars = ranges, horizontal = periods | Legend and Methods ("Published series") updated. |
| C84 | Mulundu is the first author; use the MWI EiA data on Dataverse | Zambia and Mulundu removed. Only the Malawi EiA 2022 subset is used [chiduwa2026eia]. |

## Pipeline changes in this round

- `01b_harvest_units.R`: district → region lookup (C20 bug fix).
- `01c`: three seed classes.
- `01d`: baseline 1981–2020, plus the anomaly fix.
- `03*`: seed type in all models.
- `03g`: fixed thresholds.
- `03j` (new): CAROB studies table.
- `03k` (new): ox-cart options.
- `04`: Fig. 6 brackets; Malawi band in Fig. 6b.
- `04b`: labels; no tier 2 or half-month in Fig. 4b.
- `05`: GAM, GDD and pairs removed; new SI tables; Malawi band in SI Fig. `implied_ratio`.
- `08_build_docx.py`: SI items sorted by number.
- Full rerun from 01d on 2026-12-15 (log `logs/2026-12-15_run_all_C-round_from01d.log`).

## References checked (15 Dec, 22h)

Read: EndNote PDFs (ichami2019, lundberg2017, snapp2014), Hansen 2000 PDF from the author's homepage, open-access Hengl 2015 and Ngwira 2013, abstracts of Hughes 2019 and White & Carlin 2010.

| Key | Verdict | Change made |
|---|---|---|
| hengl2015 | supported | none |
| hansen2000 | supported (least-squares threshold estimation in regression) | none |
| lundberg2017 | supported (local accuracy: contributions add up to the prediction minus the base value) | none |
| ichami2019 | partly: 71 on-farm studies whose soil data were incomplete and measured differently | wording: "scattered across many studies that describe soils and methods inconsistently" |
| snapp2014 | supports NUE as grain per additional kg N and the survey estimates; does not say values were rebuilt from fertilizer coefficients | snapp2014 moved to the first half of the sentence; the rebuilt-values claim now cites burke2022stoten only (also in the CGSpace report) |
| white2010, hughes2019 | partly: "little or no bias" when missingness does not depend on the outcome given covariates; nothing on sample size | "whatever the sample size" removed; efficiency caveat added |
| ngwira2013 | not supported: CA vs conventional tillage, no difference in soil organic carbon | removed from the soil-decline sentence |

Read later (PDFs supplied by the owner, 15 Dec, 23h):

| Key | Verdict | Change made |
|---|---|---|
| snapp1998 | supported: residues burnt in Central and North, continuous maize without fallow, soil carbon depleted against natural vegetation, widespread N deficiency | none |
| shepherd2015 | supported: few trend data on land health; lack of systematic ground monitoring | none |
| kosmowski2021 | supported: crop cuts deviate from full-plot harvests, with non-classical bias | none |
| kilic2017 | supported: missing GPS areas are a non-random subset | none |
| carletto2013 | supported, more precisely: GPS area strengthens the inverse relationship (Uganda) | "changes it" -> "strengthens it" |
| vanlauwe2015 (correspondence) | supported for degradation as a mechanism of non-responsive soils and for targeting fertilizer to responsive soils with organic inputs and lime; for the soil-decline sentence only in general terms (nutrient mining once fallows end) | none; it is cited there with three other sources |

All cited references have now been read except shapley1953 (cited only for the definition). No peer-reviewed source exists for the World Bank unshelled factors.

Correction: an earlier version of this list named ten keys (zingore2007soil, vanlauwe2011nue, mtambanengwe2005organic, kurwakumire2014maize, sommer2018carbon, bationo2007soc, kihara2016macro, carletto2022handbook, deininger2012diaries, littlerubin2019missing) that the 21h manuscript does not cite; they are only candidates in drafts/2026-12-15_literature_candidates.csv.
