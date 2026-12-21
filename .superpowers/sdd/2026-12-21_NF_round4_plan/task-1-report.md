# Task 1 report: Fig 1 (two versions, n, north arrow) and Fig 6a n

## Changes
- scripts/lib_fig_nf.R: `fig_map(detail=)` and `fig_dumbbell(detail=)`; detail=FALSE draws crop cuts as one source (pooled F1b row; map: triangle, colour #f47230 = existing "both" colour). New `north_arrow_nf()` (arrow + "N", top right inside frame; bare "N" top left removed), `scale_bar_nf(exclude=)` (map excludes TR so the bar never meets the arrow), `f1b_n_table()` (n labels "n = 951 / IHS n = 2,374" under each row label, read from the table, stops if a source has several counts), `ladder_n_labels()`; attributes `north_arrow`, `row_labels`.
- scripts/04_figures.R: main Fig 1 uses detail=FALSE; its csv holds the rows drawn (no EiA/AIDI). Fig 6a: n (plots_used, already in ladder_trend_verdicts.csv, so 03 untouched) as small text at the right of each L1-L5 row, in the design colour.
- scripts/04j_figures_report.R: new reports/figures/Fig1_data_map_cropcut_detail.png/.pdf/.csv (EiA / AIDI / both layout, with n).
- drafts/src md: Fig 1 caption (pooled, north arrow, n in panel b), Fig 6 caption (n text), two methods sentences that said the paper's Fig 1 shows EiA/AIDI separately.
- tests/testthat/test_lib_fig_nf.R: 4 new tests (arrow top-right, single N, scale bar not TR; main has no EiA/AIDI, report has; n labels = table; ladder n = plots_used).

## Run
PFPN_ONLY=04,04j run_all OK (main only, no variant). testthat suite: all green.
## PNGs opened
Main Fig 1, report Fig 1, Fig 6: arrow clear of data, scale bar bottom left, no label collisions; Fig 6 n text sits right of the CIs, orange above blue.
## Not done / notes
Personal-report caption for the detail Fig 1 is not written (report build is a later task). Other figure PDFs changed only by regeneration metadata and were not committed.
