# pfpn_manuscript: maize PFP-N in Malawi, 2010–2024

Everything needed to rebuild the Nature Food manuscript, its Supplementary Information, the CGSpace report and the personal report: data processing, models, tables, figures and maps. Updated 2026-12-13.

All commands are run on the owner's PC, from the project root `PFP_N_MWI/`, in **PC R** (R 4.6.1, not as Administrator) or **PowerShell** (Python). No HPC is needed. OneDrive must be running, because some inputs are online-only files.

## Folders

| Folder | Contents | In git? |
|---|---|---|
| `params/` | `config.yml` (all paths, thresholds, options), reference lists, `supplement_numbering.csv` | yes |
| `decisions/` | owner's cleaning-decision log and decision notes | yes |
| `scripts/` | all R and Python scripts (below) | yes |
| `interim/` | **processed plot-level data** (contain household IDs and GPS) and `MANIFEST.csv` | **no** (private) |
| `tables/` | aggregate result tables (csv, no IDs) | yes |
| `figures/`, `figures/supplement/` | main and supplementary figures and maps (png, pdf, plus the csv behind each) | yes |
| `supplement/` | `Supplementary_Tables.xlsx` | yes |
| `drafts/src/` | Markdown sources of the manuscript and SI | yes |
| `drafts/` | built Word files of the manuscript and SI (dated) | yes |
| `reports/`, `reports/src/` | CGSpace and personal reports: built files, Markdown sources, and their copies in `drafts/src/` | **no** (PC only, see `.gitignore`) |

The processed data are the files in `interim/`. `interim/MANIFEST.csv` (written by `run_all.R`) lists each file with its size, date, md5 and the step that writes it. The main analysis file is `interim/analysis_plots.rds` (one row per plot, all ladder flags L1–L5).

## Goal 1: rebuild everything (data, models, tables, figures, maps)

1. **PC R**, once: install the packages listed in the header of `scripts/run_all.R`.
2. **Upstream inputs** must exist (they come from the older pipeline in `pfpn_scripts/`):
   - `pfpn_compiled/pfpn_unified.rds` and `pfpn_compiled/lsms_maize_plotcrop.rds` (from `pfpn_scripts/02.pfpn_compile.R`);
   - `pfpn_analysis_2/tables/8_aue_estimates.csv` (from `pfpn_scripts/04.pfpn_analysis_2.R`).
   If they are missing, run those two scripts first, in PC R.
3. **PC R**: `source("pfpn_manuscript/scripts/run_all.R")`. Takes about 4 h 45 min (measured 2026-12-19/20: 03o 68 min, 03d 52 min, 03f 30 min, 03p 29 min, 03b 21 min, 03q 20 min, 01d 19 min; times per step in the header of `scripts/run_all.R`). It prints "step i of N", the step time and the elapsed time, and logs to `logs/run_log.txt`. The two download steps (CHIRPS dekadal, SoilGrids) run only if their files are missing, and they need internet. Step `01g` reads the CHC-CMIP6 2050 rainfall change factors over the internet on its first run (91 small files, saved one by one in `pfpn_compiled/raw/covariates/chc_cmip6/days/`); the Climate Hazards Center server is sometimes unreachable for hours: then `01g` stops with a message, and re-running it later resumes from the files already saved.
4. If a step fails, the message names the step. Fix it, then resume: `Sys.setenv(PFPN_FROM = "<step id>"); source("pfpn_manuscript/scripts/run_all.R")`. Failures are also listed in `logs/errors.csv`.

## Goal 1b: full rerun, main analysis and the no-ox-cart variant (personal report)

The variant `nooxcart` reruns the whole analysis with the unshelled ox-cart harvests dropped (`params/variants/nooxcart.yml`); everything it writes goes to `variants/nooxcart/` (never into the main folders: `run_all.R` checks this after every step). Its error rows in `logs/errors.csv` carry `[nooxcart]` in the file column. Run in this order, each in **PC R** opened in the project root (`PFP_N_MWI/`), not as Administrator, with OneDrive running:

1. **Main analysis from 01h** (about 4 h 45 min): `Sys.setenv(PFPN_FROM = "01h"); source("pfpn_manuscript/scripts/run_all.R")`. Needs the upstream inputs of Goal 1.
2. **Variant** (about 4 h 30 min; needs step 1: step 03k copies the main ox-cart tables RV12_*, and 05 reads the main tables of 01/01b): `Sys.unsetenv("PFPN_FROM"); Sys.setenv(PFPN_VARIANT = "nooxcart", PFPN_FROM = "01h"); source("pfpn_manuscript/scripts/run_all.R")`. In the variant, steps 00a, 00b, 01 and 01b are not rerun, and 03k is not recomputed (the comparison of ox-cart options needs the ox-cart plots; its tables are copied from the main run with a column `computed_in`, and `logs/run_log.txt` says so).
3. **Main 04j again** (about 1 min; needs step 2): `Sys.unsetenv(c("PFPN_VARIANT", "PFPN_FROM")); Sys.setenv(PFPN_ONLY = "04j"); source("pfpn_manuscript/scripts/run_all.R")`. Draws Fig 2 and Fig 4a of the main analysis beside the variant (`reports/figures/Fig2_main_vs_nooxcart`, `Fig4a_main_vs_nooxcart`); before step 2 their variant panels say NOT RUN.
4. Then Goal 3 (Word files); for the variant, add `--variant nooxcart` to `08_build_docx.py` and `09_report_annex.py`.

Each run checks its sample size: 03i and 04g stop if the number of L4 cross-section plots differs from `config.yml` `harvest: l4_cross_section_plots` (11646 main; 9918 in the variant).

## Goal 2: only redraw figures, maps and tables (models already run)

1. **PC R**: `Sys.setenv(PFPN_ONLY = "03h,03i,03j,03k,04,04b,04c,04d,04e,04f,04h,05,06"); source("pfpn_manuscript/scripts/run_all.R")`. Takes about 15 minutes (03h about 5).
   - `04` → Figs 1 (map), 3, 5, 6, 7, 8
   - `04b` → Fig 4 (local-trend map, masked to MapSPAM maize) and Supplementary figure SR5 (controlled trend; main Fig 3 until 2026-12-13)
   - `04c` → Supplementary figures SR1–SR4 (N = 0 yields, spatial AE, weather re-test, random forest)
   - `04d` → Fig 2 (maps of median N rate, yield and PFP-N per round; surfaces saved as tif)
   - `03h` → tables RV1–RV7 (checks asked for in the comments on draft 2026-12-14_09h; needs 03c first)
   - `03i` → tables RV9–RV11 (nested variance, PFP-N curve fits, response shapes)
   - `03j` → `tables/T_carob_studies.csv` (CAROB data sets for Malawi maize; SI table carob_studies)
   - `03k` → tables RV12_oxcart_* (unshelled ox-cart options A/B/C by region; note `drafts/2026-12-15_19h_oxcart_option_B_note.md`)
   - `04h` → `figures/report/R23_1`–`R23_5` (Fig. 7b on log and linear axes, response shapes, linear-axis yields; R23_1, R23_3 and R23_4 are SI figures)
   - `04f` → Supplementary figures SR7 (local trend by region) and SR8 (ladder in all orders)
   - `04e` → Supplementary figure SR6 (yield response curves in three areas, four rainfall scenarios) and `figures/report/RC_trend2050` (personal report only)
   - `05` → Supplementary figures S1–S9 (S3 = Malawi EiA shelling ratios; S7, the GAM map, is no longer in the SI) and `supplement/Supplementary_Tables.xlsx`
   - `06` → `tables/text_numbers.csv`

## Goal 3: build the Word documents

Run after Goal 1 or 2. Use a new date in the output names; existing named outputs are never overwritten.

1. **PowerShell**: `python pfpn_manuscript/scripts/08_build_docx.py "NF_analysis_PFPN_Malawi:<date>.NF_analysis_PFPN_Malawi" "NF_analysis_PFPN_Malawi_SI:<date>.NF_analysis_PFPN_Malawi_SI"`. This builds the manuscript first, which also renumbers the supplementary items in citation order (`params/supplement_numbering.csv`), then the SI, in which figures and tables are sorted by their number whatever their order in the SI source file.
2. If the supplementary numbering changed, **PC R**: `Sys.setenv(PFPN_ONLY = "05"); source("pfpn_manuscript/scripts/run_all.R")`, so that the workbook sheets follow the new numbers.
3. **PowerShell** (Word installed and closed on the template): `python pfpn_manuscript/scripts/10_sfp_report.py <date>_CGSpace_report:<date>_CGSpace_report`, and the same for `<date>_CGSpace_report_AI` (the AI-use report). This puts the report in the CGIAR SFP report template (`params/templates/`, path in `config.yml` `paths:sfp_template`), updates the contents page and writes a PDF next to the .docx for checking. Before publishing: replace the template cover photo and its credit (`% sfp_photo:`), and add the CGSpace handle to the citation. The CGSpace figures come from `04g` (C1–C4; C4 maps the local trend with the districts of the Burke et al. panel, names in `config.yml` `burke_type:sample_districts`) and `04i` (A1, workflow diagram of the AI-use report); the main report also uses Fig. 1 and Fig. 2 of the paper.
4. **PowerShell**: `python pfpn_manuscript/scripts/09_report_annex.py <date>_personal_report:<date>_personal_report` (attaches every table and figure in annexes).
5. Optional, **PowerShell**: `python pfpn_manuscript/scripts/07_check_references.py` re-checks all DOIs on Crossref after adding references to `params/references.csv`.

## Step list (what each script does)

| Step | Script | Produces |
|---|---|---|
| 01 | `01_area_rules.R` | plot-area rules |
| 01b | `01b_harvest_units.R` | harvest unit conversion |
| 02 | `02_build_sample.R` | replay of cleaning decisions, ladder L1–L5 → `interim/analysis_plots.rds` |
| 03 | `03_analyses.R` | trends, variance, sources, AE (tables H*) |
| 03b | `03b_shelling_sensitivity.R` | full rebuild per shelling ratio (tables S_*) |
| 01c | `01c_survey_covariates.R` | planting month, seed type (local, OPV, hybrid), residues, tillage |
| 01d | `01d_climate_covariates.R` | SPI, SPEI, rainfall anomaly per plot (baseline 1981-2020) |
| 01e | `01e_select_climate_index.R` | choice of main climate index |
| 03c | `03c_controlled_trend.R` | sdmTMB controlled trend and checks (tables C*) |
| 00a | `00_get_chirps_dekadal.R` | download of CHIRPS dekadal rasters |
| 00b | `00_get_soilgrids_mwi.R` | SoilGrids SOC, clay, pH for Malawi |
| 01f | `01f_weather_extra.R` | dekadal rain CV, dry dekads, aridity index |
| 03e | `03e_revision_checks.R` | checks R1–R7 (tables R*, maize mask) |
| 03d | `03d_weather_retest.R` | weather re-test and random forest + SHAP (tables W*) |
| 01g | `01g_rain_2050.R` | Jan–Mar rainfall now (local CHIRPS) and in 2050 (CHC-CMIP6 SSP2-4.5 change factors; internet on first run) |
| 03g | `03g_burke_type.R` | production function in the style of Burke et al. 2022 World Dev. (tables B1_*) |
| 03f | `03f_response_curves.R` | choice of the response-curve model by spatial CV, curves for three areas × four rainfall scenarios (tables RC*); about 20 min the first time, then the CV is reused from `interim/rc_cv.rds` |
| 03h | `03h_review_checks.R` | checks for the comments on draft 2026-12-14_09h (tables RV1–RV7; interim/svc_grid_ci.rds for the dots in Fig. 4a) |
| 03i | `03i_review_23h.R` | checks for the 2026-12-14_20h draft (tables RV9–RV11) |
| 03j | `03j_carob_studies.R` | CAROB studies table (T_carob_studies) |
| 03k | `03k_oxcart_options.R` | ox-cart conversion options (RV12_oxcart_*) |
| 04i | `04i_figure_ai_workflow.R` | workflow diagram of the CGSpace AI-use report (figures/cgspace/A1_*) |
| 04, 04b, 04c, 04d, 04e, 04f, 04h, 05, 06 | figure and table scripts | see Goal 2 |
| — | `08_build_docx.py`, `09_report_annex.py`, `10_sfp_report.py`, `07_check_references.py` | Word files (10: CGSpace reports in the SFP template), reference check (Python) |
