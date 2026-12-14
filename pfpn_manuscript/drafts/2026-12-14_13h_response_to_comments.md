# Response to comments on draft 2026-12-14_09h → version 2026-12-14_13h

Reviewer: Deo-Gratias Hougni (22 comments, 65 insertions, 36 deletions). Prepared 2026-12-14.
Files: `drafts/2026-12-14_13h.NF_analysis_PFPN_Malawi.docx` and `..._SI.docx`; source `drafts/src/NF_analysis_PFPN_Malawi.md`.
New analyses: `scripts/03h_review_checks.R` (tables `RV1`–`RV7`), `scripts/04f_figures_review.R` (Supplementary Figs SR7, SR8). Decisions: `decisions/2026-12-14_13h_review_decisions.md`.

## Tracked edits

All tracked insertions and deletions were kept, with these exceptions (**please check**):

| Where | Your edit | What I did and why |
|---|---|---|
| Abstract, last sentence | AE "stagnated at about 10 kg grain per kg N" | Changed to "did not decline, ranging from 8 to 11 kg grain per kg N". AE rose significantly (+0.19 kg kg⁻¹ per year, 95% CI 0.15–0.23; RV6), so "stagnated" would contradict the results. |
| Introduction, published series | "historical ones were AE derived from on-farm trials while the most recent were marginal products computed from farmer-reported surveys" | **Factually reversed.** The earlier points are from farmer-reported household surveys; the most recent (Burke et al., 2014–2018) is from crop cuts and soil tests on a research panel of farmers' fields. None comes from on-farm trials (`params/stoten2022_points.csv`). Rewritten: "two kinds of measurement were combined: the earlier points come from farmer-reported household surveys, whereas the most recent comes from crop cuts on a research panel". "on-farms" and "i.e" corrected. |
| Introduction, second question | most recent estimate [19] "was based on an El Niño year (2016)" | That point covers 2014–2018, a period that includes the 2015/16 El Niño; reworded: "covers 2014–2018 [Burke et al. 2022 STOTEN], a period that includes the 2015/16 El Niño drought". |
| Introduction, surveys | Deleted the LSMS-ISA/IHS paragraph, leaving "possibly biases;" without its subject | Restored a two-sentence version (IHS/IHPS, years, recall in local units, "subject to rounding, errors and possible biases"), because the next sentences refer to these surveys. |
| Introduction, last paragraph | Deleted "A fourth question ..." | Kept your deletion; the fourth question is now a clause: "We address these questions, and whether combining sources of different kinds can produce an apparent decline, ...". |
| Results, published series | "both surveys and on-farm trial data" | Replaced (see comment 104). |
| Discussion | "to the extent presented by [30]" | Written "as presented by Burke et al. [STOTEN 2022]": ref 30 is Burke et al. 2022 World Development; the declining series is presented in the STOTEN synthesis (ref 19). Change back if you meant the World Development paper. |

## Comments

| # | Your comment (short) | Response | Where |
|---|---|---|---|
| C69 | Deviations can be downward too; say "deviate" | Now "can deviate from crop-cut estimates in either direction, by more than 80% in some settings". Note: the direction pattern (over-reporting on small plots, under-reporting on large ones) is from my recall of Gourlay et al. 2019 and Desiere & Jolliffe 2018; please confirm against the papers. | Intro |
| C80 | CI for each median N rate | Added EA-bootstrap 95% CIs (1,000 resamples) for the five N-rate medians and for the yield medians quoted; new Supplementary Table (median_ci, RV1) with N rate, yield and PFP-N. | Results ¶ maps |
| C87 | GDD: check variation, remove if noise | Tested (RV2): GDD coefficient +0.3% per 100 GDD (−0.3 to +0.9), ΔAIC −0.9 without it, trend unchanged (−2.16% with and without). **Removed** from the main model; controlled sample now 11,609 plots. New Supplementary Table gdd_models. All controlled numbers updated. | Results, Methods eq. (1), SI |
| C88 | Time effect? Continuous or discrete? What is "log-linear"? | Explained at first use: round effects = one effect per survey round (year as a category); per-year trend = slope of a straight line through the five round effects. "Log-linear trend" = regression of log PFP-N on year (continuous), slope converted to % per year. | Results ¶ PFP series and ¶ controlled trend |
| C89 | Where does 11,381 come from vs 11,622? | 11,622 = main-sample cross-section plots; the controlled models drop plots lacking a covariate. With GDD removed, 13 plots lack a covariate → 11,609. Stated in Results and Methods. | Results, Methods |
| C90 | What are round effects? | Defined (see C88), also in Methods (β_round in eq. 1). | Results, Methods |
| C93 | log-linear vs linear trend: same model? | Both are linear in year on the log scale. "Log-linear trend" is the uncontrolled design-based model; "linear time trend" in the weather paragraph replaces the round effects by year as a continuous variable in the same log model. Wording made consistent and defined at first use. | Results |
| C95 | Do slopes differ significantly between red and blue in Fig. 4a? | Added 500 draws of the varying slope: dots on Fig. 4a mark cells whose 95% interval excludes zero; regional means and their differences with intervals in new Supplementary Fig. SR7 and Table svc_regions. Results: regional means are imprecise (Central −3.4, 95% interval −6.9 to +0.3; South −2.2; North 0.0) because they carry the uncertainty of the national mean slope, but the differences are significant: Central − North −3.3 points per year (−4.5 to −2.3), Central − South −1.1 (−2.2 to −0.05), North − South +2.4 (0.8 to 3.8). The interval excludes zero in 37% of Central cells and 34% of South cells (all declines), none in the North. | Results, Fig. 4a, SI |
| C97 | Why this ladder order? Shuffle it | Methods now explain the order (conversion must precede area rules and yield caps; flags are defined on the converted sample). All 16 combinations and 24 orders fitted (RV4); Shapley values: H −0.91, M −0.56, S −0.12, F +1.29 points per year; only S changes sign with order. New Supplementary Fig. SR8 and Table ladder_shapley. | Methods, SI |
| C98 | Use Malawi EiA / AIDI ratios | EiA 2022 Malawi (Kasungu, Lilongwe): median 0.77 (IQR 0.57–0.83; 95% CI 0.73–0.79; 533 samples, 182 farms), supporting the 0.75 main value; added to Results and SI (shelling_eia). AIDI could not be used: fresh cob weight against dry grain (ratios 0.19–1.25). No published Malawi ratio found beyond these. | Results ¶ shelling, Methods |
| C100 | Is the IHS vs crop-cut/trial gap due to farmer reporting or planted vs harvested area? | Added: "Two features of the surveys may contribute: harvests are recalled by farmers, and yields are expressed per plot area, whereas crop cuts and trials measure grain on harvested quadrats or net plots ... Our data cannot separate these explanations". | Results ¶ sources |
| C104 | "I may be wrong here" (on-farm trial data) | Corrected: farmer recall in household surveys and, for the most recent point, crop cuts on a research panel; none from on-farm trials. | Results ¶ sources |
| C107 | Sentence lost | Rewritten with all sources at the same rate: at 69 kg N ha⁻¹, 20.3 (surveys), 42.9 (crop cuts), 56.3 (on-farm trials); surveys lowest at every tested rate 23–130 kg N ha⁻¹ (RV7). | Results ¶ sources |
| C114 | Trials not visible in Fig. 8, only a dotted line and band | Text now says the trial AE (20.0 on station, 31.5 on farm) is shown as dotted lines and grey bands; caption reworded. | Results, Fig. 8 caption |
| C115 | Cite the authors | "in the style of Burke et al. [30]". | Results ¶ AE |
| C117 | SOC from where? Burke used POXC | Methods now state: SoilGrids SOC 0–5 cm used as a proxy for the POXC measured by Burke et al., with its limits (coarser, static). | Methods ¶ production function |
| C118 | Check the calculus behind "no decline of AE with drought" | Checked (RV6): AE in El Niño rounds (2016, 2024) vs others: +1.0 (−0.1 to +2.1) unadjusted, +0.7 matching, +0.9 entropy balancing — not lower. Sentence softened to "stable or rising AE, including in drought seasons". | Results ¶ AE, ¶ divergence |
| C121 | Fig. 1a: transparency, colours, triangles, size | Smaller translucent EA points (alpha 0.55), distinct palette (purple for 2019), 2024 as outlined triangles; caption explains that 2024 releases district locations only. | Fig. 1 |
| C122 | District borders aligned with colours in Fig. 2? | Borders were aligned; colour reached into Zambia, Mozambique and the lake because the MapSPAM mask extends beyond the border. Surfaces now clipped to Malawi's land border. | Fig. 2 (04d) |
| C123 | Fig. 4: significance of point estimates? | Fig. 4b already marks CIs (filled = CI excludes zero); Fig. 4a now has dots for cells whose interval excludes zero, plus SR7 (see C95). | Fig. 4, SI |
| C124 | Fig. 7b: no log N axis; align points with trial rates; line + band for crop cuts | Linear N axis (PFP-N axis stays log because PFP-N falls as about 1/N; reason in caption). Surveys and crop cuts drawn as lines with interquartile bands from ±15% windows; points on these lines at the trial rates (23–130 kg N ha⁻¹). | Fig. 7b, caption, Methods |

## Chat requests of 2026-12-14 afternoon

| Request | Response |
|---|---|
| Yield responses for 3 areas not visible | Supplementary Fig. SR6 existed but was not cited. It is now cited in Results (AE section) with numbers and has an SI legend. Now from the log-yield model (next rows): El Niño lowered yield without N by 49 (North), 46 (Central) and 64 kg/ha (South), with no loss of N response. |
| 2050: present coefficients and current weather, with the time slope | Done (D13h-7). The slope shifts every curve down by about 900 kg/ha; yields at low N fall below zero in the North and South. This is reported as a limit of linear extrapolation. |
| Where are the supplementary tables? | In the workbook, one sheet per table: `drafts/2026-12-14_13h.NF_analysis_PFPN_Malawi_Supplementary_Tables.xlsx` (copy of `supplement/Supplementary_Tables.xlsx`). The SI .docx lists the titles only. |
| "you can try log-yield model and add the "additive" to my personal" | SR6, main-text sentence and SI legend now from the log-yield model (trend −22% per decade, 2050 curves at 44% of today, no negative yields). The additive curves are in the personal report (Section 0.5, Fig. R-additive). D13h-8. |
| Burke slope predicts zero / negative AE-N | New RV8 and Supplementary Table 33: the line reaches zero in 2025 (all points) and in 2019 without Wiyo & Feyen (−4.1 predicted for 2024), and also without the three earliest studies; contrasted with observed 2024 AE of 10.8 and trial AE of 20–32. Results sentence added after the leave-one-out sentence. D13h-9. |

## Not done / to check

- C69 direction of misreporting from recall only (see above).
- C98: whether to adopt 0.77 as the main ratio (decision D13h-2).
- The 2050 rainfall placeholder (current weather) remains in the response curves (Supplementary Fig. SR6), as agreed earlier.
