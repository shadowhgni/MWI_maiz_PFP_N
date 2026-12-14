# CGSpace report: reply to DH comments on `2026-12-14_10h_CGSpace_report_deo.docx` (14 December 2026, 19h)

New version: `pfpn_manuscript/reports/2026-12-14_19h_CGSpace_report.docx` (source `reports/src/2026-12-14_19h_CGSpace_report.md`). All 15 tracked insertions and 10 deletions were kept. Numbers updated to the 13h manuscript (GDD dropped from the controls).

| # | Comment | What was done |
|---|---|---|
| C26 | Remove IHPS; light and digestible; cut robustness checks | IHPS description removed; panel kept as one row of Table 3 and one sentence. Dropped: estimator list, local-trend map, robustness ladder, random forest, detailed weather tests (Table 2 and figure), spatial restrictions and soil matching for AE. Main text 2,469 words; 4 tables and 3 new figures. |
| C28 | Citation glitch "(sdmTMB; @anderson2025sdmtmb)" | Written as a normal citation "(Anderson et al., 2025)"; the reference now appears in the list. |
| C29 | Render the equation, not R code | Equation typeset with italic subscripts, each term defined below it. The same subscript bug affected eq. (1) and three other lines of the manuscript and SI; fixed in the builder and the 13h docx rebuilt. |
| C31 | Source of "Other household surveys 15.6"? Add coverage period | It is CAROB-harmonized: one dataset, IFPRI 2018 replication data "Trade-offs and synergies between yield, labor, profit, and risk in Malawian maize-based systems" (doi:10.7910/DVN/ILVSXJ), 2013 survey, 19 usable plots. Table 1 now has Period, Plots and 95% CI columns: IHS 2010–2024; RHoMIS 2015–2019; IFPRI 2013; EiA 2022/23; on-farm trials 1996–2023 (two datasets undated); on-station 1993–2019. |
| C35 | "1.2% a year": significant? 95% CI | Yes: panel N rate −1.2% a year (95% CI 0.3–2.1%; P = 0.01). The panel PFP-N trend is not significant (−0.9%, −2.2 to +0.4), now in Table 3. |
| C39 | "poor seasons, although we failed to prove a consistent weather effect" | Added in Results (weather section) and in the policy paragraph. |
| C42 | Reference formatting | Fixed in the builder for all references: capitals from Crossref (Hansen 2011) to title case; no "?." after question titles; en dash in page ranges; space before colons removed; the six references without a Crossref record now in the same Harvard form with a year (new column `fallback_elsevier` in `params/references.csv`); in-text "Benson et al., 2024" and "Snapp et al., 2014" (were "Benson, 2024", "Snapp, 2014"). |

## New figures and tables (not in the paper)

- Figure 1: median PFP-N by district, all rounds (`figures/cgspace/C1_district_pfpn_map`).
- Figure 2: PFP-N, yield and N rate as % of 2010 (`C2_index_by_round`).
- Figure 3: the published line extended to zero against this study's AE-N and trial AE-N (`C3_published_line`).
- Table 1 by source (with period), Table 2 by region and round, Table 3 trend under the main choices, Table 4 AE-N by round and method. Script `scripts/04g_figures_cgspace.R`; data next to each figure.

## To check

- Figure 2 uses plots with a survey location (10,129 of 11,622), as RV1.
- The bag vs ox-cart implied grain-to-cob ratios (0.9 vs 0.34) are carried over from the 03h report and were not recomputed in this round.
