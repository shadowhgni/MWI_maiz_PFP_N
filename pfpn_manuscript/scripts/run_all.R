# ==============================================================================
# run_all.R - rebuild the whole PFP-N manuscript pipeline, in order, from the
#             compiled survey data to every table, figure, map and the Word files
# ------------------------------------------------------------------------------
# What it does
#   Runs each step script below with source() in its own environment, in the
#   order of their inputs and outputs, prints "step i of N, elapsed, step time"
#   and logs it to logs/run_log.txt. A failing step is written to logs/errors.csv
#   and stops the run (later steps need its outputs), naming the step to resume
#   from. At the end it writes pfpn_manuscript/interim/MANIFEST.csv: every
#   processed (plot-level) data file with size, date and md5, and the step that
#   writes it. The Python steps (Word documents) are printed as commands to run
#   after this script, because R does not call Python here.
#
#   Steps in run order (id: script - what it produces; same order as `steps` below)
#     01  : 01_area_rules.R            plot-area rules             -> interim/area_rules_plots.rds
#     01b : 01b_harvest_units.R        harvest unit conversion     -> interim/harvest_wb_kg.rds
#     01h : 01h_aidi_crop_cuts.R       AIDI 2023/24 crop cuts (Malawi) in the EiA columns -> interim/aidi_crop_cuts.rds, table A1 (seconds; read by 03, 03e, 03h, 03i, 03m)
#     02  : 02_build_sample.R          replay of decisions, ladder -> interim/analysis_plots.rds (MAIN PROCESSED DATA)
#     01c : 01c_survey_covariates.R    planting, seed, residues    -> interim/survey_covariates.rds
#     03  : 03_analyses.R              trends, variance, sources, AE -> tables H*, interim/models.rds
#     03l : 03l_comparability.R        0N vs >0N plots: balance on the new plot variables, AE with an extended balancing set -> tables CMP1, CMP2, supplement SR9
#     03b : 03b_shelling_sensitivity.R rebuild per shelling ratio  -> interim/sens/*.rds, tables S_*
#     01d : 01d_climate_covariates.R   SPEI/SPI/rain, GDD          -> interim/climate_covariates.rds
#     01e : 01e_select_climate_index.R choice of main index        -> tables/S_climate_index_selection.csv
#     03c : 03c_controlled_trend.R     sdmTMB controlled trend     -> tables C*, interim/svc_grid.rds   (~15 min)
#     00a : 00_get_chirps_dekadal.R    download 240 dekadal rasters (once; skipped if present)
#     00b : 00_get_soilgrids_mwi.R     SoilGrids for Malawi (once; skipped if present)
#     01f : 01f_weather_extra.R        dekadal CV, dry dekads, aridity -> interim/weather_extra.rds
#     03e : 03e_revision_checks.R      checks R1-R7                -> tables R*, interim/maize_mask.tif
#     03d : 03d_weather_retest.R       weather re-test, RF + SHAP  -> tables W*, interim/w5_shap.rds  (~30 min)
#     01g : 01g_rain_2050.R            Jan-Mar rain now + 2050 SSP2-4.5 -> interim/rain2050_*.rds (internet on first run)
#     03g : 03g_burke_type.R           Burke-type production-function AE -> tables B1_*
#     03f : 03f_response_curves.R      model choice (M1-M6, out-of-fold bias) + N response curves -> tables RC*  (~35 min; ~8 min with the CV cache)
#     03h : 03h_review_checks.R        checks for the owner's comments on draft 2026-12-14_09h -> tables RV1-RV7 (~5 min)
#     03i : 03i_review_23h.R           checks asked in the owner's review of the 20h draft -> tables RV*
#     03j : 03j_carob_studies.R        list of the CAROB data sets used for Malawi maize -> table T_carob_studies
#     03m : 03m_sources_matched.R      every source vs IHS plots within 20 km -> tables T1_*, F1b, F3, F7b, M1 (~2 min)
#     03k : 03k_oxcart_options.R       unshelled ox-cart options (main D, checks A, B, 150/250 kg) and evidence -> tables RV12*
#                                      (variant nooxcart: not recomputed, the MAIN tables RV12* are copied with a column computed_in, logged)
#     03n : 03n_conversion_counts.R    WB factor coverage, fallback records, multi-record plots -> table C0c (seconds)
#     03o : 03o_rf_trend.R             spatial random-forest PFP-N trend (SHAP slope, prediction ratio), block bootstrap -> tables C7* (68 min measured 2026-12-20 with rf: boot 200: 15 batches of 14 parallel refits, ~4.5 min each; after 03c)
#     03p : 03p_rf_ae.R                spatial random-forest AE-N per wave (Fig 8 fifth method), block bootstrap -> tables RF1*, RF2_shap_n, interim/rf_ae_model.rds (29 min measured with rf: boot 200: main fits + SHAP ~9 min, 15 batches of 14 parallel refits ~1.4 min each; after 01c, 01g)
#     03r : 03r_model_ae.R             Fig 8 methods 4 and 6: spatial-model counterfactual AE-N of the 03f pick (parameter draws; point estimates of every
#                                      candidate M2-M6 as sensitivity) and causal-forest average partial effect (grf) -> tables MA1*, CF1 (3 min measured 2026-12-20 with M6 chosen; after 03f, 03p)
#     03t : 03t_variance_after_covariates.R  Fig. 5 variance decomposition refitted with the yield-model covariates and a spatial
#                                      surface; R2m / R2c (owner question 2026-12-22, personal report) -> tables RV14* (seconds)
#     03s : 03s_curves_by_wave.R       yield response to N per survey wave, Malawi and each region, from every counterfactual model M1-M6
#                                      (partial dependence 0-300 kg N/ha; M6 band from parameter draws; round 4 task 3, R4-3) -> tables RC7*,
#                                      interim/fits/<id>.rds (measured on the PC 2026-12-21: ~7 min when M1-M5 are fitted here, 4 min of
#                                      them fitting, M4 the longest at 2 min; 3.2 min with the fits of interim/fits/; after 03f, 03r)
#     03q : 03q_curves_2050_shapes.R   2050 yield-N curves, exponential vs spatial random forest, 2050 El Nino with 90th-percentile CV -> tables RC5* (20 min measured with rf: boot 200; after 03i, 03p)
#     03w : 03w_zeroN_by_source.R      yield of plots with 0 N, each source against IHS plots with 0 N within 20 km -> tables RV17* (after 03f, 03m)
#     03x : 03x_slope_level_tests.R    does soil or management change the level or the slope of the response to N; bootstrap (Fig 9) -> tables RV18* (25 min measured with 6 workers; after 03f)
#     03y : 03y_trials_slope_level.R   the same in trials with a 0 N plot -> tables RV19* (seconds)
#     03z : 03z_ae_class_and_trend.R   AE-N by soil class (Fig 8b), trend with soil condition -> tables RV20* (after 03c)
#     03za: 03za_nue_probability.R     share of plots reaching a given PFP-N or AE-N -> tables RV21* (after 03p)
#     03zb: 03zb_subsidy_distribution.R  subsidised fertilizer by region and district, per wave (survey archives) -> tables RV22* (30 s)
#     03zc: 03zc_subsidy_efficiency.R    subsidised fertilizer next to PFP-N, AE-N and food shortage, by region and district -> tables RV23* (personal report; after 03za, 03zb)
#     04  : 04_figures.R               Figs 1, 3, 5, 6, 7, 8 (Fig 1 map with scale bar, Fig 3, Fig 7b from the 03m tables)
#     04b : 04b_figures_controlled.R   Fig 4 (local-trend map), Supplementary Fig SR5 (controlled trend)
#     04c : 04c_figures_revision.R     Supplementary Figs SR1-SR4
#     04d : 04d_figures_descriptive_maps.R Fig 2 (median N rate, yield, PFP-N maps)
#     04e : 04e_figures_response_curves.R  Supplementary Figs SR6 (response curves) and SR6b (2050 curves, exponential vs forest), report figure RC_trend2050
#     04f : 04f_figures_review.R           Supplementary Figs SR7 (local trend by region), SR8 (ladder orders)
#     04h : 04h_figures_review_23h.R   personal-report figures for the owner's 23h review
#     04j : 04j_figures_report.R       personal-report figures: option B per region, Fig 7b by region, Table 1 by region, Fig 5 with a plot term, Fig 2 / Fig 4a beside the variant of config report_compare_variant (reports/figures/; after 03i, 04b, 04d; main run only for the comparison:
#                                      rerun it in the main analysis AFTER the variant run, see "Full rerun" below)
#     04k : 04k_figures_curves_by_wave.R  personal-report figures RC7_curves_by_wave_main / _models (figures/report/; seconds; after 03s)
#     04g : 04g_figures_cgspace.R      figures and small tables for the CGSpace working paper
#     04i : 04i_figure_ai_workflow.R   workflow diagram for the CGSpace report on AI use
#     04v, 04x, 04y : Fig 1b with 0 N plots (SI), Fig 9, probability of reaching a PFP-N or AE-N (personal report)
#     04z, 04za : district maps of reaching a PFP-N or AE-N (personal report; after 03za), of subsidised fertilizer (personal report; after 03zb)
#     04zb: 04zb_fig_subsidy_efficiency.R  graphs and maps of tables RV23* (personal report; after 03zc)
#     04zc: 04zc_fig_slope_only.R    yield curves with levels only, slopes only, both; tables RV24* (personal report; after 03x)
#     05  : 05_supplement.R            Supplementary Figs S1-S9 + Supplementary_Tables.xlsx
#     06  : 06_text_numbers.R          numbers quoted in the text
#     11  : 11_model_input_tables.R    one ready-to-fit input table per main model, refit compared with the published numbers -> interim/model_inputs/, tables/MI_model_inputs.csv
#     12  : 12_outputs_index.R         which script makes which table and figure -> OUTPUTS.md (main folders only)
# Reads   pfpn_compiled/pfpn_unified.rds and pfpn_compiled/lsms_maize_plotcrop.rds
#         (from pfpn_scripts/02.pfpn_compile.R), pfpn_compiled/raw/... (LSMS, CHIRPS,
#         TerraClimate, GADM, CAROB), pfpn_analysis_2/tables/8_aue_estimates.csv
#         (from pfpn_scripts/04.pfpn_analysis_2.R), MapSPAM rasters (config.yml)
# Writes  everything the step scripts write (see each header);
#         <paths$interim>/MANIFEST.csv (pfpn_manuscript/interim/ or the variant's); logs/run_log.txt, logs/errors.csv
# Run     open R in the project root (PFP_N_MWI/), not as Administrator, then
#           here::i_am("pfpn_manuscript/scripts/run_all.R")             # set the right path
#           source("pfpn_manuscript/scripts/run_all.R")                 # all steps
#         to resume from a step (e.g. after a failure in 03c):
#           Sys.setenv(PFPN_FROM = "03c"); source("pfpn_manuscript/scripts/run_all.R")
#         to run only some steps:
#           Sys.setenv(PFPN_ONLY = "04,04b,04c,05"); source("pfpn_manuscript/scripts/run_all.R")
#         From a terminal (PowerShell):
#           & "C:\Program Files\R\R-4.6.1\bin\R.exe" --vanilla -e "source('pfpn_manuscript/scripts/run_all.R')"
#         VARIANT run (round 2, 2026-12-20), e.g. the whole analysis without the unshelled ox-cart harvests:
#           Sys.setenv(PFPN_VARIANT = "nooxcart"); source("pfpn_manuscript/scripts/run_all.R")
#         Every script then reads params/config.yml with params/variants/nooxcart.yml laid over it
#         (load_cfg() in lib_nf_revision.R): harvest$main_sample_oxcart = drop and every OUTPUT folder
#         under pfpn_manuscript/variants/nooxcart/ (interim, tables, figures, supplement, reports/figures,
#         decisions). Steps 00a, 00b, 01 and 01b are NOT rerun (their outputs do not depend on the ox-cart
#         option; 01/01b also write validation/): the variant starts at 02 and reads the base tables of
#         01/01b from paths$tables_base (listed with md5 in the log). After every step the run checks
#         that no file in the main output folders changed, and stops if one did.
#         Clear the variable afterwards: Sys.unsetenv("PFPN_VARIANT").
#         In a variant run, the rows that a step appends to logs/errors.csv get " [<variant>]" in their file column
#         (tag_variant_errors() in lib_nf_revision.R), so main and variant failures are told apart.
#         Expected sample: each run checks its L4 cross-section count against config harvest$l4_cross_section_plots
#         (11646 main, 9918 nooxcart; 03i, 04g) and stops if it differs.
#         Run times measured on the owner's PC (logs/run_log.txt, 2026-12-19/20): 03d 52 min, 03o 68 min, 03f 30 min,
#         03p 29 min, 03b 21 min, 03q 20 min, 01d 19 min, 03 5-20 min, 03g 11 min, 03k 9 min (main only), 03i 3-6 min,
#         03c 2-15 min, every other step 2 min or less. Whole main run (from 01h) about 4 h 45 min; whole variant run
#         (from 01h) about 4 h 30 min.
#         Full rerun, in this order (each from the project root; the Word files after step 3):
#           1. main from 01h:     Sys.setenv(PFPN_FROM = "01h"); source("pfpn_manuscript/scripts/run_all.R")      (~4 h 45 min)
#           2. variant:           Sys.setenv(PFPN_VARIANT = "nooxcart", PFPN_FROM = "01h"); source(...)          (~4 h 30 min; needs 1:
#                                 03k copies the main RV12 tables, 05 reads the main tables of 01/01b)
#           3. main 04j again:    Sys.unsetenv(c("PFPN_VARIANT", "PFPN_FROM")); Sys.setenv(PFPN_ONLY = "04j"); source(...)  (~1 min;
#                                 draws Fig 2 / Fig 4a main beside the variant, which needs 2)
# Needs   install.packages(c("cobalt", "dplyr", "fields", "fixest", "fmesher", "ggplot2", "grf", "haven", "here",
#           "lme4", "MatchIt", "mgcv", "patchwork", "purrr", "ragg", "ranger", "readr", "scales",
#           "sdmTMB", "sf", "SPEI", "stringr", "terra", "tibble", "tidyr", "treeshap", "WeightIt",
#           "writexl", "yaml"))   (all installed on the owner's PC, checked 2026-12-13)
#         (each step checks its own packages in its first second and names any missing one);
#         base packages: stats, utils, tools. Internet only for steps 00a, 00b and the first run of 01g.
#         OneDrive must be running if the inputs are online-only files.
# ==============================================================================

rm(list = ls())

pkgs <- c("here", "yaml", "tools")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

scr <- function(f) here::here("pfpn_manuscript", "scripts", f)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), tag_variant_errors()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
variant <- attr(cfg, "variant")   # "" = main analysis
dir.create(here::here("logs"), showWarnings = FALSE)
log_line <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), if (nzchar(variant)) paste0(" [run_all ", variant, "] ") else " [run_all] ", ...)
  message(msg); cat(msg, "\n", file = here::here("logs", "run_log.txt"), append = TRUE)
}
err_file <- here::here("logs", "errors.csv")
log_error <- function(step, file, err) {
  f <- err_file
  if (!file.exists(f)) cat("time,skill,step,unit,file,error\n", file = f)
  if (nzchar(variant)) file <- paste0(file, " [", variant, "]")   # variant runs tag their rows
  cat(sprintf("%s,run_all,%s,,%s,\"%s\"\n", format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), step, file,
              gsub("\"", "'", gsub("[\r\n]+", " ", err))), file = f, append = TRUE)
}

steps <- data.frame(
  id = c("01", "01b", "01h", "02", "01c", "03", "03l", "03b", "01d", "01e", "03c", "00a", "00b", "01f", "03e", "03d", "01g", "03g", "03f", "03h", "03i", "03j", "03m", "03k", "03n", "03o", "03p", "03r", "03s", "03q", "03t", "03w", "03x", "03y", "03z", "03za", "03zb", "03zc", "04", "04b", "04c", "04d", "04e", "04f", "04h", "04j", "04k", "04g", "04i", "04v", "04x", "04y", "04z", "04za", "04zb", "04zc", "05", "06", "11", "12"),
  file = c("01_area_rules.R", "01b_harvest_units.R", "01h_aidi_crop_cuts.R", "02_build_sample.R", "01c_survey_covariates.R", "03_analyses.R", "03l_comparability.R", "03b_shelling_sensitivity.R",
           "01d_climate_covariates.R", "01e_select_climate_index.R", "03c_controlled_trend.R",
           "00_get_chirps_dekadal.R", "00_get_soilgrids_mwi.R", "01f_weather_extra.R", "03e_revision_checks.R",
           "03d_weather_retest.R", "01g_rain_2050.R", "03g_burke_type.R", "03f_response_curves.R", "03h_review_checks.R", "03i_review_23h.R", "03j_carob_studies.R", "03m_sources_matched.R", "03k_oxcart_options.R", "03n_conversion_counts.R", "03o_rf_trend.R", "03p_rf_ae.R", "03r_model_ae.R", "03s_curves_by_wave.R", "03q_curves_2050_shapes.R", "03t_variance_after_covariates.R",
           "03w_zeroN_by_source.R", "03x_slope_level_tests.R", "03y_trials_slope_level.R", "03z_ae_class_and_trend.R", "03za_nue_probability.R", "03zb_subsidy_distribution.R", "03zc_subsidy_efficiency.R",
           "04_figures.R", "04b_figures_controlled.R", "04c_figures_revision.R", "04d_figures_descriptive_maps.R", "04e_figures_response_curves.R", "04f_figures_review.R", "04h_figures_review_23h.R", "04j_figures_report.R", "04k_figures_curves_by_wave.R", "04g_figures_cgspace.R", "04i_figure_ai_workflow.R",
           "04v_fig1_zeroN.R", "04x_fig9_slope_level.R", "04y_fig_nue_probability.R", "04z_fig_nue_maps.R", "04za_fig_subsidy_maps.R", "04zb_fig_subsidy_efficiency.R", "04zc_fig_slope_only.R",
           "05_supplement.R", "06_text_numbers.R", "11_model_input_tables.R", "12_outputs_index.R"),
  stringsAsFactors = FALSE)
stopifnot(all(file.exists(scr(steps$file))))

# downloads run once: skipped when their outputs are already on disk
dek_dir  <- here::here(cfg$climate$chirps_dekadal_dir)
soil_ok  <- all(file.exists(here::here(c(cfg$revision$soil_soc, cfg$revision$soil_clay, cfg$revision$soil_ph))))
skip_dl  <- c(`00a` = dir.exists(dek_dir) && length(list.files(dek_dir, pattern = "\\.tif\\.gz$")) >= 240, `00b` = soil_ok)

from <- Sys.getenv("PFPN_FROM", ""); only <- Sys.getenv("PFPN_ONLY", "")
run <- rep(TRUE, nrow(steps))
if (nzchar(from)) {
  if (!from %in% steps$id) stop("PFPN_FROM = '", from, "' is not a step id: ", paste(steps$id, collapse = ", "), call. = FALSE)
  run <- seq_len(nrow(steps)) >= match(from, steps$id)
}
if (nzchar(only)) {
  ids <- trimws(strsplit(only, ",")[[1]])
  bad <- setdiff(ids, steps$id)
  if (length(bad) > 0) stop("PFPN_ONLY has unknown step ids: ", paste(bad, collapse = ", "), call. = FALSE)
  run <- steps$id %in% ids
}
for (k in names(skip_dl)) if (skip_dl[[k]] && run[steps$id == k] && !nzchar(only)) {
  run[steps$id == k] <- FALSE; log_line("step ", k, " skipped: its downloads are already on disk")
}

# ---- variant run: base-only steps, base inputs, guard on the main output folders ----------------
# Steps whose outputs do not depend on the variant options (downloads; plot-area rules and harvest
# units, which read the compiled data, not the ox-cart option) are run in the main analysis only.
base_only <- c("00a", "00b", "01", "01b", "12")
# Files a variant run takes from the main analysis instead of rebuilding them (key in config paths:
# tables_base / interim_base), with the step that writes them and the step that reads them.
base_inputs <- c(harvest_units_by_wave.csv = "tables_base",    # 01b -> 05 (Supplementary Fig S2, Table harvest_units)
                 area_rules_summary.csv    = "tables_base")    # 01  -> 05 (Supplementary Table area_rules)
main_snapshot <- function() {      # every file of the MAIN output folders: size and modification time
  bc <- load_cfg("")
  dirs <- unique(here::here(unlist(bc$paths[c("interim", "tables", "figures", "supplement", "report_figures", "decisions_out")])))
  fi <- unlist(lapply(dirs[dir.exists(dirs)], list.files, recursive = TRUE, full.names = TRUE))
  inf <- file.info(fi)
  stats::setNames(paste(inf$size, format(inf$mtime, "%Y-%m-%d %H:%M:%OS3")), fi)
}
if (nzchar(variant)) {
  if (nzchar(only) && any(steps$id[run] %in% base_only))
    stop("variant '", variant, "': steps ", paste(intersect(steps$id[run], base_only), collapse = ", "),
         " are run in the main analysis only (unset PFPN_VARIANT to run them)", call. = FALSE)
  skipped <- intersect(steps$id[run], base_only)
  run[steps$id %in% base_only] <- FALSE
  if (length(skipped) > 0) log_line("variant: steps ", paste(skipped, collapse = ", "), " not rerun (outputs do not depend on the variant)")
  for (k in names(base_inputs)) {
    f <- here::here(cfg$paths[[base_inputs[[k]]]], k)
    if (!file.exists(f)) stop("variant '", variant, "' needs the base file ", f, ": run the main analysis (steps 01, 01b) first", call. = FALSE)
    log_line("variant: from base (paths$", base_inputs[[k]], "): ", sub(paste0("^", here::here(), "/"), "", f), " md5 ", unname(tools::md5sum(f)))
  }
  log_line("variant: outputs go to ", cfg$paths$interim, ", ", cfg$paths$tables, ", ", cfg$paths$figures, ", ", cfg$paths$supplement,
           ", ", cfg$paths$report_figures, ", ", cfg$paths$decisions_out)
  snap0 <- main_snapshot()
  log_line("variant: guard on ", length(snap0), " files of the main output folders")
}

t0 <- Sys.time(); todo <- which(run)
log_line("starting ", length(todo), " of ", nrow(steps), " steps", if (nzchar(from)) paste0(" from ", from) else "")
for (j in seq_along(todo)) {
  i <- todo[j]; t1 <- Sys.time()
  log_line("step ", j, " of ", length(todo), " [", steps$id[i], "] ", steps$file[i], " ...")
  err_off <- if (file.exists(err_file)) file.size(err_file) else 0   # rows after this byte are written by this step
  ok <- tryCatch({ source(scr(steps$file[i]), local = new.env(parent = globalenv())); TRUE },
                 error = function(e) { log_error(steps$id[i], steps$file[i], conditionMessage(e)); e })
  if (nzchar(variant)) {            # tag the step's error rows with the variant name
    n_err <- tag_variant_errors(err_file, err_off, variant)
    if (n_err > 0) log_line("step ", steps$id[i], ": ", n_err, " row(s) in logs/errors.csv (tagged [", variant, "])")
  }
  if (nzchar(variant)) {            # did this step (even a failed one) touch a main output file? stop at once if so
    snap1 <- main_snapshot()
    bad <- c(setdiff(names(snap1), names(snap0)), names(snap0)[names(snap0) %in% names(snap1) & snap0 != snap1[names(snap0)]],
             setdiff(names(snap0), names(snap1)))
    if (length(bad) > 0) {
      msg <- paste0("variant step wrote into the main output folders: ", paste(sub(paste0("^", here::here(), "/"), "", bad), collapse = "; "))
      log_error(steps$id[i], steps$file[i], msg)
      stop("step ", steps$id[i], " (", steps$file[i], ") ", msg, call. = FALSE)
    }
  }
  if (!isTRUE(ok)) {
    stop("step ", steps$id[i], " (", steps$file[i], ") failed: ", conditionMessage(ok),
         "\nFix it, then resume with: ", if (nzchar(variant)) paste0("Sys.setenv(PFPN_VARIANT = \"", variant, "\"); ") else "", "Sys.setenv(PFPN_FROM = \"", steps$id[i], "\"); source(\"pfpn_manuscript/scripts/run_all.R\")",
         call. = FALSE)
  }
  el <- as.numeric(difftime(Sys.time(), t0, units = "mins")); st <- as.numeric(difftime(Sys.time(), t1, units = "mins"))
  log_line("step ", j, " of ", length(todo), " [", steps$id[i], "] done in ", round(st, 1), " min; elapsed ", round(el, 1),
           " min; steps left ", length(todo) - j)
}

# ---- manifest of the processed (plot-level) data --------------------------------------------
writer <- c(area_rules_plots.rds = "01", harvest_wb_kg.rds = "01b", analysis_plots.rds = "02", models.rds = "03",
            survey_covariates.rds = "01c", climate_covariates.rds = "01d", svc_grid.rds = "03c", weather_extra.rds = "01f",
            r3_yield_by_group.rds = "03e", maize_mask.tif = "03e", w5_shap.rds = "03d", aidi_crop_cuts.rds = "01h")
fi <- list.files(here::here(cfg$paths$interim), recursive = TRUE, full.names = TRUE)
fi <- fi[!grepl("MANIFEST\\.csv$", fi)]
man <- data.frame(file = sub(paste0("^", here::here(), "/"), "", fi), bytes = file.size(fi),
                  modified = format(file.mtime(fi), "%Y-%m-%d %H:%M"), md5 = unname(tools::md5sum(fi)),
                  written_by_step = ifelse(basename(fi) %in% names(writer), writer[basename(fi)],
                                           ifelse(grepl("/sens/", fi), "03b", ifelse(grepl("/fits/", fi), "03r, 03s", ""))),
                  stringsAsFactors = FALSE)
utils::write.csv(man, here::here(cfg$paths$interim, "MANIFEST.csv"), row.names = FALSE)
log_line("manifest of ", nrow(man), " processed files written to ", file.path(cfg$paths$interim, "MANIFEST.csv"))
log_line("all done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min. Word files: run, in PowerShell from the project root:")
if (nzchar(variant)) message("  (variant '", variant, "': add --variant ", variant, " to 08_build_docx.py and 09_report_annex.py so they read the variant tables and figures)")
message("  python pfpn_manuscript/scripts/08_build_docx.py \"NF_analysis_PFPN_Malawi:<date>.NF_analysis_PFPN_Malawi\" \"NF_analysis_PFPN_Malawi_SI:<date>.NF_analysis_PFPN_Malawi_SI\"\n",
        "  python pfpn_manuscript/scripts/10_sfp_report.py <date>_CGSpace_report:<date>_CGSpace_report\n",
        "  python pfpn_manuscript/scripts/09_report_annex.py <date>_personal_report:<date>_personal_report")

# ------------------------------- END OF SCRIPT --------------------------------
