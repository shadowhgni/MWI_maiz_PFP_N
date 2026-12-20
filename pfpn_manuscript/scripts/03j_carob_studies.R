# ==============================================================================
# 03j_carob_studies.R - list of the CAROB data sets used for Malawi maize
# ------------------------------------------------------------------------------
# What it does
#   Owner comment C18 on draft 2026-12-15_09h: "make a supplementary material that
#   lists all the studies that were harmonized or compiled". Takes every CAROB data
#   set (agronomic trials and surveys) that contributes Malawi maize rows to the
#   compiled file, and joins the CAROB metadata: title, authors, data citation,
#   original publication, data DOI or URI, design, and the number of rows used
#   (with N > 0 and finite PFP-N, as in the source comparisons and Fig. 7b) and of
#   trial-seasons with a zero-N control (as for trial AE).
# Reads   pfpn_manuscript/params/config.yml
#         pfpn_compiled/pfpn_unified.rds (from pfpn_scripts/02.pfpn_compile.R)
#         pfpn_compiled/raw/carob_agronomy/carob_agronomy_latest_metadata-cc.csv
#         pfpn_compiled/raw/carob_survey/carob_survey_latest_metadata-cc.csv
# Writes  pfpn_manuscript/tables/T_carob_studies.csv (one row per data set; no
#         plot or household identifiers)
#         logs/errors.csv (a row if a data set has no metadata)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03j_carob_studies.R")
#         run by run_all.R as step 03j; takes a few seconds.
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "tibble"))
#         base packages: stats, utils.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
err_file <- p(cfg$paths$logs, "errors.csv")
log_err <- function(step, unit, msg) {
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit,
                    file = "03j_carob_studies.R", error = msg)
  utils::write.table(row, err_file, sep = ",", row.names = FALSE, col.names = !file.exists(err_file), append = TRUE)
  warning(unit, ": ", msg, call. = FALSE)
}

# ---- 1. CAROB rows for Malawi maize in the compiled file ----------------------------------------------
u <- readRDS(p(cfg$paths$unified)) |>
  dplyr::filter(crop == cfg$focus_crop, source %in% c("carob_agronomy", "carob_survey"))
stopifnot(nrow(u) > 0, "dataset_id" %in% names(u))
use <- u |>
  dplyr::summarise(rows_all = dplyr::n(),
                   rows_fertilised = sum(N_fertilizer > 0 & is.finite(pfp_n), na.rm = TRUE),
                   rows_zero_N = sum(N_fertilizer %in% 0),
                   on_farm = paste(sort(unique(ifelse(is.na(on_farm), "unknown", ifelse(on_farm, "on farm", "on station")))), collapse = "; "),
                   .by = c(source, dataset_id))

# ---- 2. CAROB metadata ----------------------------------------------------------------------------------
rd_meta <- function(f) readr::read_csv(p("pfpn_compiled", "raw", f), show_col_types = FALSE, guess_max = 1e4) |>
  dplyr::select(dplyr::any_of(c("dataset_id", "uri", "title", "authors", "data_citation", "publication", "design",
                                "data_type", "date_published", "license")))
meta <- dplyr::bind_rows(rd_meta(file.path("carob_agronomy", "carob_agronomy_latest_metadata-cc.csv")),
                         rd_meta(file.path("carob_survey", "carob_survey_latest_metadata-cc.csv"))) |>
  dplyr::distinct(dataset_id, .keep_all = TRUE)

out <- use |>
  dplyr::left_join(meta, by = "dataset_id", relationship = "many-to-one") |>
  dplyr::mutate(kind = ifelse(source == "carob_agronomy", "agronomic trial", "survey")) |>
  dplyr::arrange(kind, dataset_id) |>
  dplyr::select(kind, dataset_id, uri, title, authors, date_published, data_citation, publication, design, on_farm,
                rows_all, rows_fertilised, rows_zero_N, license)
nometa <- out$dataset_id[is.na(out$title)]
for (d in nometa) log_err("metadata", d, "no CAROB metadata row for this data set")
readr::write_csv(out, p(cfg$paths$tables, "T_carob_studies.csv"))
say("CAROB data sets for Malawi maize: ", nrow(out), " (", sum(out$kind == "agronomic trial"), " trials, ",
    sum(out$kind == "survey"), " surveys); without metadata: ", length(nometa))

# ------------------------------- END OF SCRIPT --------------------------------
