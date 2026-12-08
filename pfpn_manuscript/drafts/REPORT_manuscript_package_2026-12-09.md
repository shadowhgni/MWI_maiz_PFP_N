# PFP-N Malawi manuscript package - report, 2026-12-09

Root: `C:\Users\DHOUGNI\OneDrive - CIMMYT\Documents\Harare 2023\Sustainable_Farming_Science_Prgm\PFP_N_MWI\pfpn_manuscript\`

## Key result to read first

The main specification (shelling ratio 0.75 on World Bank unshelled factors, owner decision H2r) gives
PFP-N -15.5% per decade across cross-sections (CI -20.7 to -10.0) and -9.1% within panel households (n.s.).
The full sensitivity (sample rebuilt for every ratio 0.45-1.00) shows that this decline rests on unshelled
harvests reported in **ox-carts** in 2010 and 2013:

- the survey itself implies 0.34 kg grain per kg World Bank ox-cart cob weight (0.33-0.36), half of any measured
  shelling ratio; bags of cobs imply 0.91 (0.83-0.99), in line with trials;
- without unshelled ox-cart harvests there is no trend at any ratio (+4.6%, CI -1.6 to +11.0, at 0.75).

**Owner decision H2r-b (2026-12-09):** 0.75 on all L4 plots stays the main specification; "unshelled ox-cart
harvests dropped" (S8) and "all unshelled harvests dropped" (S6) are robustness checks (Fig 4a, cross-sections and
panel). The drafts present them as robustness findings, not as the headline.

## Deliverables (full paths under the root above)

| What | File |
|---|---|
| Nature Food Analysis (main text 2,616 words; Methods 1,247 words, outside the count; 6 figures; 37 refs) | `drafts\NF_analysis_PFPN_Malawi.docx` (source `drafts\src\NF_analysis_PFPN_Malawi.md`) |
| Food Policy fallback (main text 3,369 words; 6 figures; 31 refs) | `drafts\FP_PFPN_Malawi.docx` (source `drafts\src\FP_PFPN_Malawi.md`) |
| Agricultural Systems Perspective (main text 1,478 words; 7 refs) | `drafts\AgSys_perspective_AI_ready_data.docx` (source `drafts\src\AgSys_perspective_AI_ready_data.md`) |
| Cover note DRAFT to V. Chimonyo and A. Urfels (NOT sent) | `drafts\cover_note_Chimonyo_Urfels_DRAFT.md` |
| Main figures 1-6 (PNG 600 dpi + PDF, 183 mm) | `figures\Fig1_data_map` ... `figures\Fig6_agronomic_efficiency` |
| Supplementary figures S1-S9 | `figures\supplement\FigS1_harvest_conversion_route` ... `FigS9_implied_ratio_by_unit` |
| Supplementary tables (README + 21 sheets) | `supplement\Supplementary_Tables.xlsx` |
| Shelling-ratio decision record (addendum 3 = full sensitivity) | `decisions\2026-12-08_H2_revisit.md` |
| Shelling evidence from the owner's trials (aggregates only) | `params\shelling_ratio_evidence.csv` |
| Numbers quoted in the text | `tables\text_numbers.csv` |
| Ideas for later (rainfall control, ox-cart calibration, heaping models, 2023/24 drought reference) | `..\docs\NEXT.md` |

Scripts (all in `scripts\`): `02_build_sample.R`, `03_analyses.R`, `03b_shelling_sensitivity.R` (new),
`04_figures.R`, `05_supplement.R`, `06_text_numbers.R`, `07_check_references.py`, `08_build_docx.py`.
Rebuild order from the project root (`PFP_N_MWI\`): 02 -> 03 -> 03b (about 13 min) -> 04 -> 05 -> 06, then
`python pfpn_manuscript/scripts/08_build_docx.py <draft name>`.

## What was verified

- **Ran**: 03b (12 ratios x full rebuild, exit 0), 04, 05, 06 (exit 0), 08 for all three drafts.
- **Opened and looked at**: all 6 main figures and S3, S4, S7, S9; fixed axis-label collisions (Fig 1, 2),
  cut-off text and legends (Fig 2, 3, 4b), region labels hidden by points (Fig 1), rows silently dropped
  off-scale (S9: kilogram and other units, n = 37 and 40, now named in the figure note), colour mismatch
  between S4 and Fig 4b. Not opened after the last rebuild: S1, S2, S5, S6, S8.
- **Gatekeeper review** (independent agent): template, privacy and decided_by PASS; 7 numbers and 6 wordings
  corrected and re-checked against the tables (222 plots without panel weight; L5 +2.4 to +14.5; S6 +0.5 to +13.4;
  A2 1,338 plots; AE 2010 CI 7.0-9.3; ox-cart 0.34; max SMD after matching 0.09; causal wording on drought
  softened; unsupported claims removed; Kalomo/Choma 0.60-0.62 now reported next to Serenje 0.75).
- **Privacy**: no household, plot, EA or GPS column in any table or workbook sheet (checked); `*.rds`, `*.xlsx`,
  `*.dta` are git-ignored. The owner's raw trial sheets (with farmer names) were read for aggregates only.
- **References**: 29 DOIs confirmed on Crossref (`params\references_crossref.csv`); Snapp et al. 2014 DOI not
  found (cited without DOI). Crossref has no peer-reviewed source on the 2023/24 drought: marked
  `[REFERENCE NEEDED]` (NF 1, FP 2, AgSys 1).
- **Not done**: Word -> PDF rendering of the .docx files (blocked by the permission classifier); open the three
  .docx in Word to check page layout. Co-authors still "[co-authors to be confirmed]". Nothing committed.
