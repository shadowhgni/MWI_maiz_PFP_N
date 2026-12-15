# Decisions and notes, review of draft 20h → version 23h (14–15 December 2026)

Owner's comments on `drafts/2026-12-14_20h.NF_analysis_PFPN_Malawi_deo.docx` and `..._SI_deo.docx`. Replies: `drafts/2026-12-14_23h_response_to_comments.md`. Nothing committed (owner's instruction: review continues).

## Technical choices made by Claude (reversible)

| # | Choice | Options | Taken | Why | Switch |
|---|---|---|---|---|---|
| 1 | Units in text and figures (C37) | "kg grain per kg N" / kg kg⁻¹ | kg kg⁻¹, kg N ha⁻¹, kg ha⁻¹; "% per year" kept for rates | Nature exponent form; percentage rates read better in prose | sed on `04*.R`, md |
| 2 | "round" → "survey wave" (C39) | — | everywhere in prose, titles, labels; data keys and file names unchanged | renaming keys breaks scripts | — |
| 3 | Reference titles (C72) | as in Crossref / sentence case | sentence case for articles in Nature style; books and datasets unchanged; proper nouns from a list (`PROPER` in `08_build_docx.py`) | Nature style | `sentence_case()` call in `format_ref` |
| 4 | Fig. 7b axes (C73) | log y / linear / log–log | linear both axes in the manuscript; other two in personal report R23-1 | owner asked for no log y | `scale_y_continuous` in `04_figures.R` |
| 5 | Curves fitted to PFP-N ~ N (C73) | hyperbola a/N + b; power a·N^c | both, on log scale (proportional errors) | hyperbola gives yield = a + bN, directly comparable with AE; power is the usual allometric form | `03i_review_23h.R` RV10 |
| 6 | Nested variance levels (C68) | crossed (manuscript) / nested | nested fitted as extra (RV9); plot level not separable (8% of panel plots repeated) | identifiability | Fig. 5 unchanged |
| 7 | Response shapes (SI C0) | quadratic / linear-plateau / exponential | all three fitted (RV11), knots by profile likelihood; SR6 unchanged | model formula is the owner's decision | `03i_review_23h.R` RV11 |
| 8 | Burke paragraph | follow the tracked deletion / keep | kept, with the owner's wording "underlying assumptions" | the deletion left a fragment without subject | — |

## Owner's decisions pending

1. SR6 shape: quadratic (now) or exponential (ΔAIC −35, same conclusion).
2. Fig. 5: crossed (now) or nested levels.
3. Submission subset of supplementary tables: proposal `drafts/2026-12-14_23h_SI_tables_submission_proposal.csv` (26 keep, 5 merged, 25 to the co-author dossier).
4. Title: two versions in the draft.
5. Inputs only the owner has: Zambian budget share and years (C17; Mason et al. 2013 source), CIMMYT Dataverse record of the EiA survey (C69).

## Corrections found by the table check (applied)

- N-rate trend in the spatial model: 95% CI −0.37 to +0.22 (text had −0.38; table C1 −0.371).
- EiA grain-to-cob ratio: 95% CI of the median 0.73–0.78 (text had 0.79; table 0.785).

## NEXT (later version, not now)

- **Nature Sustainability paper (owner, C7):** whole response function of maize to N under 2050 climate (projected rainfall, not today's), in 2–3 SSA countries with LSMS-ISA panels (e.g. Malawi, Tanzania, Ethiopia or Nigeria), same model family (sdmTMB, spatially varying N response, rainfall interactions), with the response shape chosen by AIC (see RV11).
- Add the sample totals (11,622 plots, 9,910 households, 2,288 EAs; panel 3,563 / 1,256) as a row of the sample table in `05_supplement.R`.
