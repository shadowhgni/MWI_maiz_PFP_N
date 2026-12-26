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

## Data guide for collaborators: raw and processed data behind each model

This section says what data the models need, where each file comes from and which script makes it. **No data file is in git**: household surveys may not be redistributed, and the plot files hold household IDs and coordinates. Each collaborator either downloads the raw data (table A) and rebuilds the rest, or asks the owner for access to the processed files (table B). Do not commit any file of tables A or B.

### Shortest start: fit a model from the processed files

Two files are enough for the main PFP-N models: `interim/analysis_plots.rds` and `interim/survey_covariates.rds`; `interim/rain_jfm_now_plots.rds` adds the rain. In **PC R**, opened in the project root:

```r
a <- readRDS("pfpn_manuscript/interim/analysis_plots.rds")
s <- readRDS("pfpn_manuscript/interim/survey_covariates.rds")
r <- readRDS("pfpn_manuscript/interim/rain_jfm_now_plots.rds")
d <- a[a$L4 & !a$panel, ]                                   # main sample: 11,646 plots, IHS cross-sections
key <- c("source", "hhid", "plot_id")                       # one row per plot in all three files
d <- merge(d, s[!duplicated(s[key]), c(key, "seed", "improved")], by = key, all.x = TRUE)
d <- merge(d, r[c(key, "wave", "rain_JFM", "dekcv_JFM")], by = c(key, "wave"), all.x = TRUE)
stopifnot(nrow(d) == 11646)
m <- lme4::lmer(log_pfp ~ log(N_rate) + factor(wave) + (1 | adm2) + (1 | ea_id), data = d)
```

### Ready-to-fit tables: exactly what enters each main model

`interim/model_inputs/` holds one table per main model (`.rds` and `.csv`), written by `scripts/11_model_input_tables.R`. The script refits every model from its table alone and stops if the result differs from the published one. The R line of each model and the comparison are in [`tables/MI_model_inputs.csv`](tables/MI_model_inputs.csv).

| Input table | Model | Figure | R line (short) |
|---|---|---|---|
| `pfp_trend` | trend of PFP-N (03c) | 3, 4 | `sdmTMB(log_pfp ~ 0 + factor(wave) + covariates, spatial = "on", weights = w)` |
| `ae_plots` | agronomic efficiency per wave (03) | 8a | `feols(yield ~ N_rate0 + log_area + OM_used + seed \| region, cluster = ~ea_w)` |
| `ae_soil_classes` | agronomic efficiency within a soil class (03z) | 8b | the same with entropy-balancing weights |
| `yield_response` | yield response to N (03f) | 8a, SR6 | `gam(yield ~ s(N) + s(R) + CV + ... + s(Xe, Ye), data = d[d$fit, ])` |
| `slope_level` | level or slope by soil and management class (03x) | 9a-d | `lmer(yield ~ N * soil + covariates + (1 \| wave) + (1 \| adm2) + (1 \| ea_w) + (1 \| hh_w))` |
| `trials_slope_level` | level or slope in trials (03y) | 9e | `feols(yield ~ N * practice \| place, cluster = ~place)` |

These tables are **not in git**: all but `trials_slope_level` hold household IDs, and two hold coordinates. Ask the owner for them, or rebuild them from the raw data (table A below) with Goal 1.

### Main columns of `analysis_plots.rds`

| Column | Meaning |
|---|---|
| `source`, `hhid`, `plot_id`, `wave` | keys: survey file, household, plot, survey round (2010, 2013, 2016, 2019, 2024) |
| `panel` | TRUE = IHPS panel plot, FALSE = IHS cross-section plot |
| `ea_id`, `adm2`, `region` | enumeration area (community), district, region |
| `yield`, `N_rate`, `pfp`, `log_pfp` | maize grain (kg/ha), N applied (kg N/ha), PFP-N = yield / N rate (kg/kg), its natural log |
| `area_ha`, `area_rule` | plot area after the area rules, and the rule used |
| `sole`, `hybrid`, `OM_used` | sole maize, hybrid seed, manure or compost used |
| `w_cs`, `w_panel` | survey weights (cross-sections, panel) |
| `L1` ... `L5` | plot kept at each rung of the cleaning ladder; **`L4` is the main sample** (fertilised plots). Unfertilised plots have `N_rate` = 0 |
| `lat`, `lon`, `geo_level` | location and its precision: displaced EA coordinates or district centre. **Confidential** |

### A. Raw data

Paths are from the project root. "Auto" = a script downloads it. Licences: section "Licence" of the root [README](../README.md).

| Data | Source | How to get it | Put it in | Used by |
|---|---|---|---|---|
| Malawi IHS, rounds 2010, 2016, 2019, 2024 | World Bank Microdata, catalog 1003, 2936, 3818, 8507 | free account, accept the terms, download the Stata files | paths at the top of `pfpn_scripts/02.pfpn_compile.R`; extracted copies in `pfpn_compiled/raw/lsms/` | 02.pfpn_compile, 01c |
| Malawi IHPS panel 2010-2024 | World Bank Microdata: catalog 2248 (2010-2013), IHPS 2010-2019, IHPS-V 2024 | same | `pfpn_compiled/raw/lsms/panel_zips/` (names and checksums in its `PROVENANCE.yml`) | 02.pfpn_compile, 01b, 02, 03b |
| Household consumption, poverty status and assets | inside the same IHS and IHPS zips (consumption aggregate files, module L) | same | folder and file names in `params/config.yml` `poverty_check:` | 03u only |
| Trials (on-farm, on-station) and small surveys, IFPRI included | CAROB, <https://carob-data.org/> | auto | `pfpn_compiled/raw/carob_agronomy/`, `carob_survey/` | 02.pfpn_compile, 03e, 03j, 03m |
| EiA 2022/23 crop cuts | CIMMYT Dataverse, doi:10.71682/10549347 | accept the terms, download the workbook | `eia_xlsx` in `02.pfpn_compile.R`; `config.yml` `review: eia_survey_xlsx` | 02.pfpn_compile, 03h |
| AIDI 2023/24 crop cuts | CIMMYT Malawi, not public | **ask the owner** | `config.yml` `aidi: maize_rds` | 01h |
| RHoMIS surveys | Harvard Dataverse, doi:10.7910/DVN/WS38SA | download the CSV | `rhomis_csv` in `02.pfpn_compile.R` | 02.pfpn_compile |
| Rain, monthly (CHIRPS v2, 1981-2025) | Climate Hazards Center, <https://www.chc.ucsb.edu/data/chirps> | not downloaded by a script of this folder: ask the owner | `pfpn_compiled/raw/covariates/chirps_monthly/` | 01d, 01f |
| Rain, 10-day (CHIRPS v2) | same | auto (`00_get_chirps_dekadal.R`) | `pfpn_compiled/raw/covariates/chirps_dekadal/` | 01f, 01g |
| Evaporation demand, temperature (TerraClimate) | <https://www.climatologylab.org/terraclimate.html> | not downloaded by a script of this folder: ask the owner | `pfpn_compiled/raw/covariates/terraclimate/` | 01d, 01f |
| Rain in 2050 (CHC-CMIP6, SSP2-4.5) | <https://data.chc.ucsb.edu/products/CHC_CMIP6/> | auto (`01g_rain_2050.R`) | `pfpn_compiled/raw/covariates/chc_cmip6/` | 01g |
| Soil carbon, clay, pH (SoilGrids 2.0) | <https://files.isric.org/soilgrids/latest/data/> | auto (`00_get_soilgrids_mwi.R`) | `pfpn_compiled/raw/covariates/soilgrids_mwi/` | 03e, 03g, 03t |
| Sand (iSDA soil v0.13) | iSDA, <https://www.isda-africa.com/isdasoil/> | copy in the owner's data repository | `config.yml` `revision: soil_sand_isda` | 03t only |
| Maize area (MapSPAM 2010, 2017, 2020) | <https://www.mapspam.info/> | copy in the owner's data repository | `config.yml` `revision: spam` | 03e (map mask) |
| Regions and districts (GADM 4.1) | <https://gadm.org/> | auto (`02.pfpn_compile.R`) | `pfpn_compiled/raw/gadm/` | maps, 03c |

Inputs kept in git: `params/config.yml` (all settings), `params/*.csv`, and the cleaning decisions `decisions/pfpn_decision_log.csv` with `decisions/pfpn_cleaning.R`.

### B. Processed data

| File | Made by | Rows | Content |
|---|---|---|---|
| `pfpn_compiled/pfpn_unified.rds` | `pfpn_scripts/02.pfpn_compile.R` | plot | every source in one format (dictionary: `pfpn_compiled/pfpn_unified_dictionary.csv`) |
| `pfpn_compiled/lsms_maize_plotcrop.rds` | same | plot x crop record | maize harvest records before unit conversion |
| `interim/area_rules_plots.rds`, `interim/harvest_wb_kg.rds` | 01, 01b | plot; harvest record | area arbitration; harvest converted to kg |
| **`interim/analysis_plots.rds`** | 02 | plot | **main analysis file** (columns above) |
| `interim/survey_covariates.rds` | 01c | plot | planting date, seed type and rate, weeding, residues, tillage, farmer-rated soil and erosion |
| `interim/climate_covariates.rds` | 01d | plot | SPI, SPEI, rain anomaly for Jan-Feb, Jan-Mar, Dec-Apr |
| `interim/weather_extra.rds` | 01f | plot | unevenness of 10-day rain (CV), dry 10-day periods, aridity index |
| `interim/rain_jfm_now_plots.rds` | 01g | plot | Jan-Mar rain and its CV, survey season |
| `interim/rain2050_cells.rds`, `rain2050_plots.rds` | 01g | cell x season; plot | the same, now and in 2050, with the El Nino flag |
| `interim/aidi_crop_cuts.rds` | 01h | field | AIDI crop cuts in the EiA columns |
| `interim/rc_model_choice.rds`, `rc_cv.rds` | 03f | model object; plot | chosen yield model with its data (fertilised and unfertilised plots); the 10 spatial blocks |
| `interim/controlled_models.rds`, `svc_grid.rds`, `rf_ae_model.rds`, `fits/` | 03c, 03p, 03r, 03s | model objects | saved fits, so that figures do not need a refit |

### C. Which model needs which file

"Plots" = `analysis_plots.rds`; "survey" = `survey_covariates.rds`.

| Question | Script | Processed files | Result tables |
|---|---|---|---|
| PFP-N trend, variance shares, AE-N (regression, matching, balancing) | 03 | plots, `pfpn_unified.rds`, `aidi_crop_cuts.rds` | H* |
| Trend with covariates, spatial and local trend | 03c | plots, survey, `climate_covariates.rds` | C* |
| Trend with a random forest | 03o | `controlled_models.rds` | C7* |
| Weather | 03d | plots, survey, `climate_covariates.rds`, `weather_extra.rds` | W* |
| Choice of the yield model, response curves | 03f, 03s | plots, survey, `rain_jfm_now_plots.rds`, `rain2050_cells.rds` | RC* |
| Response curves in 2050 | 03q | the same, and `rf_ae_model.rds` | RC5* |
| AE-N: random forest; spatial model and causal forest | 03p; 03r | plots, survey, `rain_jfm_now_plots.rds` (03r: also `rc_model_choice.rds`) | RF*; MA1*, CF1 |
| Variance left after covariates, soil and management | 03t | plots, survey, `rain_jfm_now_plots.rds`, soil rasters | RV14* |
| Sources compared with nearby IHS plots | 03m | plots, `aidi_crop_cuts.rds`, `pfpn_unified.rds`, CAROB | T1_*, F1b, F3, F7b |
| Household wealth and poverty (check) | 03u | plots, survey, `rain_jfm_now_plots.rds`, `rc_model_choice.rds`, `rc_cv.rds`, LSMS zips | RV15_* |
| Shape of yield against N rate (check) | 03v | `rc_model_choice.rds`, `rc_cv.rds` | RV16_* |
| Level or slope of the response to N by soil and management class (Fig. 9) | 03x; 03y (trials) | `rc_model_choice.rds`, survey, SoilGrids SOC; 03y: CAROB | RV18*; RV19* |
| AE-N by soil class (Fig. 8b); trend with soil condition | 03z | plots, survey, `climate_covariates.rds` | RV20* |
| Share of plots reaching a given PFP-N or AE-N | 03za | plots, survey, `rain_jfm_now_plots.rds`, `rf_ae_model.rds`, `aidi_crop_cuts.rds`, `pfpn_unified.rds`, CAROB | RV21* |
| Subsidised fertilizer by region and district (personal report) | 03zb | LSMS zips (modules E, H), `params/subsidy_official.csv` | RV22* |
| Subsidy next to PFP-N, AE-N and food shortage (personal report) | 03zc | `subsidy_households.rds`, `ihs_plot_efficiency.rds` | RV23* |
| Yield on plots with 0 N, each source against nearby IHS plots | 03w | `rc_model_choice.rds`, `aidi_crop_cuts.rds`, `pfpn_unified.rds`, CAROB | RV17 |

### D. Which script draws which figure or map

Complete list, one row per table and figure with a link to its script: [OUTPUTS.md](OUTPUTS.md) (written by `scripts/12_outputs_index.R`).

| Figure | Script | Figure | Script |
|---|---|---|---|
| Fig. 1 (map of sources), 3, 5, 6, 7, 8 | 04 | SR6, SR6b (response curves) | 04e |
| Fig. 2 (maps of N rate, yield, PFP-N) | 04d | SR6 with the Mitscherlich form (report version) | 04u |
| Fig. 4 (local-trend map), SR5 | 04b | SR7, SR8 | 04f |
| SR1-SR4 | 04c | SR9 | 03l |
| Fig. 1 with the 0 N plots (SI, talk) | 04v | Fig. 9 (level and slope of the response to N) | 04x |
| Share of plots reaching a PFP-N or AE-N (SI) | 04y | District maps of that share (personal report) | 04z |
| Subsidised fertilizer by district and region (personal report) | 04za | Subsidy against PFP-N, AE-N and food shortage: graphs, maps (personal report) | 04zb |
| Level and slope of the response to N by soil and management class (talk, personal report) | 04w | | |
| S1-S9 | 05 | SR10 (sources against nearby IHS plots) | 05 |
| Report figures | 04h, 04j, 04k | Talk figures with medians | 04t |

The data behind a figure are saved next to it (`.csv`, `.tif`, `.gpkg`), so a figure can be redrawn without the models.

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
| 01h | `01h_aidi_crop_cuts.R` | AIDI crop cuts in the EiA columns → `interim/aidi_crop_cuts.rds` |
| 03l | `03l_comparability.R` | fertilised against unfertilised plots (CMP1, CMP2, SR9) |
| 03m | `03m_sources_matched.R` | every source against IHS plots within 20 km (T1_*, F1b, F3, F7b) |
| 03n | `03n_conversion_counts.R` | coverage of the harvest conversion factors (C0c) |
| 03o | `03o_rf_trend.R` | PFP-N trend from a spatial random forest (C7*) |
| 03p | `03p_rf_ae.R` | AE-N from a spatial random forest (RF1*, RF2*) |
| 03q | `03q_curves_2050_shapes.R` | response curves now and in 2050, Mitscherlich form and random forest (RC5*) |
| 03r | `03r_model_ae.R` | AE-N from the spatial model and the causal forest (MA1*, CF1) |
| 03s | `03s_curves_by_wave.R` | response curves per survey round (RC7*) |
| 03t | `03t_variance_after_covariates.R` | variance left after covariates, soil and management (RV14*) |
| 03w | `03w_zeroN_by_source.R` | yield on plots with 0 N, each source against IHS plots within 20 km (RV17*) |
| 03x | `03x_slope_level_tests.R` | does soil or management change the level or the slope of the response to N (RV18*); 25 min with the bootstrap, `Sys.setenv(PFPN_SLOPE_BOOT = "0")` for a quick run |
| 03y | `03y_trials_slope_level.R` | the same in trials with a 0 N plot (RV19*) |
| 03z | `03z_ae_class_and_trend.R` | AE-N by soil class, trend with soil condition (RV20*) |
| 03za | `03za_nue_probability.R` | share of plots reaching a given PFP-N or AE-N (RV21*) |
| 03zb | `03zb_subsidy_distribution.R` | where subsidised fertilizer went, per survey round (RV22*) |
| 03zc, 04zb | `03zc_subsidy_efficiency.R`, `04zb_fig_subsidy_efficiency.R` | does the subsidy go where N returns more grain? tables RV23*, graphs and maps (personal report only) |
| 04zc | `04zc_fig_slope_only.R` | yield curves when classes differ in level only, slope only, or both; tables RV24*, graphs (personal report only) |
| 04z, 04za | `04z_fig_nue_maps.R`, `04za_fig_subsidy_maps.R` | district maps: chance of reaching a PFP-N or AE-N; subsidised fertilizer |
| 04v, 04x, 04y | `04v_fig1_zeroN.R`, `04x_fig9_slope_level.R`, `04y_fig_nue_probability.R` | Fig. 1b with 0 N plots, Fig. 9, probability figure |
| 11 | `11_model_input_tables.R` | ready-to-fit input table per main model, refit checked against the published numbers |
| 12 | `12_outputs_index.R` | `OUTPUTS.md`: script behind every table and figure |
| 03u, 03v, 04t, 04u, 04w | `03u_poverty_check.R`, `03v_curve_forms.R`, `04t_talk_medians.R`, `04u_curves_mitscherlich.R`, `04w_fig_level_slope.R` | side checks and talk figures. **Not in `run_all.R`**: run each with `source()` after the main run |
| 04j, 04k | `04j_figures_report.R`, `04k_figures_curves_by_wave.R` | figures of the personal report |
| 04, 04b, 04c, 04d, 04e, 04f, 04h, 05, 06 | figure and table scripts | see Goal 2 |
| — | `08_build_docx.py`, `09_report_annex.py`, `10_sfp_report.py`, `07_check_references.py` | Word files (10: CGSpace reports in the SFP template), reference check (Python) |
