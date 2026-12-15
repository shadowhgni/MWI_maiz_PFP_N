# Response to comments on draft 2026-12-14_20h → version 2026-12-14_23h

Reviewer: DH (files `..._20h..._deo.docx`). Main text: 12 comments and tracked edits; SI: 4 comments. Review half done (continues 15 December). Prepared 2026-12-15, 05h; files stamped 23h of 14 December as asked ("2026-14-12_23h" read as 2026-12-14_23h, the stamp order used by all files). **Nothing committed.**

Files:
- `drafts/2026-12-14_23h.NF_analysis_PFPN_Malawi.docx`, `drafts/2026-12-14_23h.NF_analysis_PFPN_Malawi_SI.docx`, `drafts/2026-12-14_23h.NF_analysis_PFPN_Malawi_Supplementary_Tables.xlsx` (sources `drafts/src/NF_analysis_PFPN_Malawi.md`, `..._SI.md`)
- `reports/2026-12-14_23h_personal_report.docx` and `.htm` (new Section 0b)
- `drafts/2026-12-14_23h_references_missing_from_EndNote.csv` and `.ris`
- `drafts/2026-12-14_23h_supplementary_tables_check.csv`, `..._supplementary_tables_numbers.csv`, `drafts/2026-12-14_23h_SI_tables_submission_proposal.csv`
- `decisions/2026-12-14_23h_review_decisions.md` (choices made, your pending decisions, NEXT)
- New scripts: `scripts/03i_review_23h.R` (tables RV9–RV11), `scripts/04h_figures_review_23h.R` (figures `figures/report/R23_*`), `scripts/05b_check_supplementary_tables.py`. Changed: `04_figures.R` (Figs 5, 7b, 8, units, "wave"), `04b`, `04c`, `04d`, `04e`, `04f` (units, "wave"), `05_supplement.R` (titles), `08_build_docx.py` (sentence-case reference titles).

## Tracked edits

All tracked insertions and deletions were kept, with these exceptions (**please check**):

| Where | Your edit | What I did and why |
|---|---|---|
| Title | Second title proposed after "OR" | Kept both, as you wrote them; choose one later. |
| "Main text" heading | Deleted "text" | Heading is now "Main" (Nature style); the word count follows it. |
| Introduction, Burke synthesis paragraph | Deletion of the whole paragraph up to "...with assumed N contents", replaced by "underlying assumptions" | The deletion left the fragment "underlying assumptions. The authors acknowledged that..." with no subject; the next sentences refer to the synthesis. I assumed you meant to replace only "with assumed N contents", kept the paragraph and wrote "derived ... from coefficients on fertilizer, with underlying assumptions about its N content". If you did want the paragraph out, the next three sentences must go too or be rewritten. |
| Results, maps | "this high-productivity in the area" | Not grammatical; kept "this high-productivity area". |
| Results, weather | "(Fig. 3, Supplementary Table 10)" | Checked: the 11% shortfall of 2016 is the departure from the linear trend before weather (index "none" in that table), which is what Fig. 3 shows. Kept. |
| Introduction, questions | "Two questions, with relevance to a broader spatial context, follow" | Reworded with C7: "Two questions follow that apply wherever fertilizer policy draws on such syntheses, and that do not depend on any particular data source." |
| Results, panel | "PFP-N. Since PFP-N did not rise, it implies that yields..." | "Since PFP-N did not rise, yields on these plots must have declined at least as fast as N use" ("it implies" had no subject). |

C57 ("check all my modifications"): the others are sound and accurate. Checked against the tables: N rate trend not significant (−0.08%, CI −0.38 to +0.22); strongest decline in the Central Region (Fig. 4a, regional differences significant); "weather only accounts for a small part": the trend stays negative and of similar size in every weather specification (Supplementary Tables weather_retest, weather_linear), so weather explains most of the 2016 shortfall but not the trend; "95% CI" in maps and "95% confidence interval" for the local trend; "with PFP-N" after improved seed.

## Comments, main text

| # | Comment (short) | Reply |
|---|---|---|
| C7 | Nature Food: why does a Malawi study change understanding beyond Malawi? Nature Sustainability idea: 2050 response curves under climate change, 2–3 countries | Added one sentence at the end of the first Discussion paragraph: syntheses across SSA routinely pool farmer-reported and measured data from different periods [Kihara 2016; ten Berge 2019], so any trend across such sources partly reflects their changing mix; and the questions in the Introduction are now framed as applying wherever policy draws on such syntheses. The Nature Sustainability direction (whole response function under 2050 climate, 2–3 countries) is logged as a later version in `decisions/2026-12-14_23h_review_decisions.md` (NEXT), not done now, as you said. |
| C17 | Zambia: concrete figures, punchier | Done (15 Dec), from the 2022 Yellow Book you supplied: "in Zambia’s 2022 budget, the Farmer Input Support Programme and the Food Reserve Agency were allocated 87% of the Ministry of Agriculture’s K7.3 billion, the input subsidy alone 73%". Numbers: Head 89 total K7,336,328,903 (printed p. 742); FISP sub-programme K5,372,670,459 (p. 746); National Food Reserves Management (FRA grain purchase and operations) K1,046,200,000 (p. 749). These are budget estimates, not actual spending, and Head 89 excludes livestock and fisheries (separate ministry). Mason et al. 2013 is kept for the longer pattern; **please check** that "documented since the 2000s" matches that paper as you know it (I read only its abstract). |
| C18 | Academic language | "Trends in the grain produced per unit of fertilizer N therefore bear directly on the efficiency of public expenditure, on food security and on the long-term productivity of soils." |
| C37 | Units: "per" vs kg⁻¹ | Physical units now always in exponent form, in text and figures: kg kg⁻¹, kg N ha⁻¹, kg ha⁻¹, kg N plot⁻¹, kg kg⁻¹ yr⁻¹ (the slope of the published series). Definitions spell the meaning once ("PFP-N, grain harvested per unit of N applied, kg kg⁻¹"). Rates of change stay "% per year" and "percentage points per year", the usual form in Nature prose; say if you prefer "% yr⁻¹". All figure axes were redrawn (main and supplementary). |
| C39 | "survey wave", not "round" | Replaced throughout main text, SI, legends, supplementary table titles and figure labels ("wave effects", "survey wave", "leave-one-wave-out"). "Rounded/rounding" (heaping) untouched. Table keys and file names (e.g. `S_covariates_by_round.csv`) keep their names. |
| C49 | Matern: correct? Describe in Methods | Correct, spelled Matérn. Methods now say what the field is: a Gaussian process whose correlation decreases with distance following a Matérn function, approximated by the SPDE method on a triangulated mesh (minimum edge 10 km), smoothness fixed at 1, range and SD estimated; main model range 199 km (95% CI 102–389), SD 0.19 on the log scale (Supplementary Table "ctrl_spatial"). Results sentence: "a spatial random field with Matérn covariance [Anderson 2025; Lindgren 2011] (Methods)". |
| C55 | Organic fertilizer significant? P value | Yes: coefficient 0.151 (SE 0.021), *P* < 0.001; added "(12–21%; *P* < 0.001)". |
| C57 | Check my modifications | See "Tracked edits" above. |
| C68 | (1\|district/wave/EA/HH/plot) so the residual is not confounded with plot | Not possible for the plot level: each cross-section plot is observed once, and only 256 of 3,053 panel plots (8%) appear in two or more waves under the same identifier (RV9). A plot variance needs repeated observations of the same plot. The text now says the plot share "includes measurement error, because each plot is observed once", and Fig. 5 labels it "Plot and residual". The other levels were refitted nested (district / district × wave / EA / household): plot+residual 55%, household 26%, EA 7.5%, district × wave 6.3%, district 5.5% (panel: 60, 20, 6, 9, 6%). Same message; personal report 0b.4. Fig. 5 still shows the crossed model; switching it is your choice. |
| C69 | Cite the CIMMYT Dataverse record | Done (15 Dec): Chiduwa, M. et al. (2026) *Maize and soybean farming practices and yields during the 2022-2023 season in Malawi, Mozambique and Zambia: household survey data including crop cuts*, v1.0, https://doi.org/10.71682/10549347 (15 authors, from the DataCite record). Key `chiduwa2026eia` in `params/references.csv`. |
| C72 | Lower-case titles (Nature style); add missing references to EndNote | Builder now writes article titles in sentence case for Nature style (first word and proper nouns kept: Africa, Malawi, Zambia, Gaussian, Markov, El Niño...; acronyms and mixed case kept: PFP-N, sdmTMB, lme4; journal names quoted inside a title kept). Book and dataset titles unchanged. EndNote: index refreshed (4,395 records, read from a copy taken while EndNote was open, so unsaved edits may be missing). **45 of the 61 cited references are not in the library**: list `drafts/2026-12-14_23h_references_missing_from_EndNote.csv`, import file `...missing_from_EndNote.ris` (EndNote: File → Import → File, Import Option "Reference Manager (RIS)", Duplicates "Discard Duplicates", Text Translation "Unicode (UTF-8)"). No PDFs downloaded: tell me which you want and whether I may download the open-access ones; paywalled ones need your access. |
| C73 | Fig. 7b without log y; log versions and a point cloud with fitted curves (coefficients, goodness of fit) to personal report, Word + HTML | Fig. 7b now has both axes linear. Personal report 0b.1: three axis versions (linear, log y, log–log). 0b.2: every plot as a low-alpha cloud with two fitted curves per source (hyperbola PFP = a/N + b, i.e. yield = a + bN; power PFP = a·N^c), with coefficients, CI, R², RMSE, AIC. Survey hyperbola: a = 562 kg ha⁻¹, b = 9.4 kg kg⁻¹ (8.9–9.9) — the same as our approximate AE; R² only 0.15 (log). EiA crop cuts (127 fields, same 10–300 kg N window): PFP-N ∝ N^−0.92, i.e. yield nearly flat in N. Report also saved as HTML. Not in the SI (would renumber the SI); say if you want it there. |
| C74 | Fig. 8: remove "All rounds"; on-station dashed; n | Done: pooled column removed; on-farm trials dotted, on-station dashed, legend "On-farm trials (n = 2,181)", "On-station trials (n = 57)"; legend text updated. |

## Comments, SI

| # | Comment | Reply |
|---|---|---|
| C0 | Response curves: try linear-plateau or exponential | Done in personal report 0b.3 (RV11). Same model (M3, log yield), N terms replaced by min(N, Nk) or 1 − exp(−N/k), knots by profile likelihood. Exponential (k = 100 kg N ha⁻¹) fits best: ΔAIC −35 vs quadratic; linear-plateau (Nk = 110) +47. In every shape and area El Niño lowers yield at N = 0 by 50–70 kg ha⁻¹ and does not lower AE at 60 kg N. **Your decision** (model formula): keep the quadratic in SR6, or switch SR6 and the two Results numbers to the exponential. SR6 not changed; its caption (Suppl. Fig. 13) now states the shape result in one sentence. |
| C1 | Next time, with and without log y | Linear version already made: personal report Fig. R23-4. SR10 in the SI stays on log axis. |
| C2 | Explain the paths in SF16 a | Caption rewritten: every path starts at L1 (step 0, +1.09% per year) and ends with all four decisions (step 4 = L5, +0.80%); each step adds one decision; 24 orders; black = order used in the paper; divergence = effect depends on decisions applied before. Axis now "Decisions added", ticks "0 (L1)" ... "4 (L5)". |
| C3 | Check all supplementary tables; keep this set for co-authors, give a subset for submission | **Checks run** on all 56 tables of the 23h workbook (results below): none empty, no identifier columns, and 235 numbers quoted in the text looked up in their tables. Two errors in the main text were found and corrected. **Subset:** all 56 tables are cited in the main text, so a shorter submission set also means removing those citations from the text (a main-vs-robustness choice, yours). My proposal is below; once you agree I will build a submission SI and main text with renumbered tables. |

### Supplementary tables: checks

See `drafts/2026-12-14_23h_supplementary_tables_check.csv` (one row per table).

Script `scripts/05b_check_supplementary_tables.py` (new); per-number list `drafts/2026-12-14_23h_supplementary_tables_numbers.csv`.

- 56 tables, none empty, **no household, plot, EA or coordinate columns** in any table.
- 235 numbers stated in the main text next to a table citation; 205 found in the cited table(s). The 30 others, read one by one:
  - **2 real errors in the main text, corrected in 23h:** N-rate trend CI "−0.38 to +0.22" → **−0.37** to +0.22 (table C1: −0.371), and the citation of the table that holds it (ctrl_trend) added; EiA grain-to-cob ratio, 95% CI of the median "0.73–0.79" → **0.73–0.78** (table: 0.785).
  - 5 sample counts (11,622 plots, 9,910 households, 2,288 EAs; panel 3,563 and 1,256) are cited to sample_overlap but are in no supplementary table. Proposal: add them as a totals row of sample_ladder.
  - Design constants, not results (18 indices, 10–300 kg N window, 500 draws, 0.1° cell, 50/100 km radii, |z| > 4, 11.5 kg bag): nothing to check.
  - Derived from the table, checked by hand: shelling trend per year (table per decade: −0.56, −1.13, −2.30, −2.96 all match), heaping 58% and 69% (plot-weighted mean over all sources: 58.3, 69.1), 28.5 (table 28.45), "about 2.5 times" (ratio of medians).

### Proposed submission subset (to agree)

Rule: keep a table if the main text states a number that is only in that table and is needed for a conclusion, or if a reviewer needs it to reproduce the sample or a key method; merge the weather tables; move the rest to the co-author dossier (the full 56-table workbook stays, cited as "available from the authors / code repository").

Full list with reasons: `drafts/2026-12-14_23h_SI_tables_submission_proposal.csv`.

**Keep (26):** median_ci (with medians and maps_medians merged into it), sample_ladder (with sample_overlap and the totals), decision_log, wb_factors, shelling_evidence (with shelling_eia), shelling_sens, ladder, ctrl_sample, ctrl_covariates, ctrl_spatial, ctrl_trend, trend_models, ctrl_robust, svc_regions, variance, index_selection, weather_retest, weather_residuals, stoten_points, stoten_loo (with stoten_zero), sources, pfp_windows, ae, ae_balance, burke_type, trial_ae_season.

**Co-author dossier only (25):** climate_round, gdd_models, weather_linear, weather_pairs, sdmtmb_weather, index_loso, rf, rf_shap, implied_ratio, heaping, ae_spatial, ae_drought, unfert, harvest_units, decision_effects, area_rules, ladder_shapley, wave_levels, wave_contrasts, gam, covariates, climate_location, ctrl_waves, ctrl_svc, ae_spatial_balance. Their text citations would become "(full supplementary workbook, code repository)" or be removed.

## Not done / needs you

1. Zambia (C17) and EiA citation (C69): done; check the Mason et al. wording in C17.
2. SR6 shape (C0) and nested vs crossed Fig. 5 (C68): your choice; nothing switched.
3. Submission subset (C3): proposal only.
4. EndNote: RIS ready to import; PDFs not downloaded.
5. Fig. 5 (crossed) vs nested variance; SR6 quadratic vs exponential: see the personal report, Section 0b.
