# ==============================================================================
# 12_outputs_index.R - which script makes which table and figure (owner DH 2026-12-24: "all the scripts for all tables and figs")
# ------------------------------------------------------------------------------
# What it does  looks for the name of every table (tables/*.csv) and figure (*.png) in the lines of the scripts that save files, and
#               writes the list. A file that no script names is listed as "older file, no script writes it now" and reported.
# Reads   scripts/*.R; the names of the files in tables/, figures/, supplement/ (not their content)
# Writes  OUTPUTS.md (list to read, one row per file, with links) and tables/TF_outputs_index.csv
# Run     open R in the project root (PFP_N_MWI/), then  source("pfpn_manuscript/scripts/12_outputs_index.R")   (seconds)
# Needs   install.packages(c("here", "readr", "tibble", "dplyr")); base packages: utils, tools
# ==============================================================================
rm(list = ls())

pkgs <- c("here", "readr", "tibble", "dplyr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
ms <- here::here("pfpn_manuscript"); fs <- list.files(file.path(ms, "scripts"), "\\.R$")
fs <- fs[!grepl("^lib_|^run_all|^1[12]_", fs)]
saves <- "write_csv|write\\.csv|tab\\(|save_fig|ggsave|save_|png\\(|wr\\(|out\\(|put\\("; reads <- "read_csv|\\brd\\(|readRDS|\\btb\\(|pub\\("
code <- lapply(stats::setNames(fs, fs), function(f) { x <- readLines(file.path(ms, "scripts", f), encoding = "UTF-8", warn = FALSE); x[!grepl("^\\s*#", x) & grepl(saves, x)] })   # only the lines that save a file
# names that a script builds from parts, or saves on another line than the name (checked by hand)
by_hand <- c(RC2_coefficients_additive = "03f_response_curves.R", RC3_curves_additive = "03f_response_curves.R", RC4_mechanisms_additive = "03f_response_curves.R",
             RC_curves_additive = "04e_figures_response_curves.R", SR10_dumbbells_trials_2010on = "05_supplement.R", SR9_love_plot = "03l_comparability.R",
             R5_trial_unit_by_dataset = "03e_revision_checks.R", RC3_n_rug = "03f_response_curves.R", RC7_curves_by_wave = "03s_curves_by_wave.R",
             Fig1_data_map = "04_figures.R", SR6_response_curves_mitscherlich = "04u_curves_mitscherlich.R", F1a_eia_cells = "03m_sources_matched.R",
             RV14i_level_slope_text = "03t_variance_after_covariates.R", RV15_asset_weights = "03u_poverty_check.R", RV17b_zeroN_by_source_text = "03w_zeroN_by_source.R",
             RV18f_slope_level_text = "03x_slope_level_tests.R", RV19c_trials_text = "03y_trials_slope_level.R", RV24_curves_three_models_flattening = "04zc_fig_slope_only.R", S_climate_index_selection = "01e_select_climate_index.R", S_gam_spatial = "03_analyses.R",
             MI_model_inputs = "11_model_input_tables.R", TF_outputs_index = "12_outputs_index.R")
who <- function(path) {
  s <- tools::file_path_sans_ext(basename(path)); if (s %in% names(by_hand)) return(by_hand[[s]])
  rx <- paste0("(^|[^A-Za-z0-9_])", s, "($|[^A-Za-z0-9_])")
  hit <- fs[vapply(code, function(x) any(grepl(rx, x) & !grepl(paste0("(", reads, ")[^;]*", s), x)), logical(1))]
  if (length(hit) > 1 && grepl("\\.png$", path)) hit <- hit[grepl("^04|^05", hit)]
  if (length(hit) > 1 && grepl("\\.csv$", path)) hit <- hit[!grepl("^04", hit)]
  if (length(hit) == 0) "" else paste(hit, collapse = ", ")
}
files <- c(list.files(file.path(ms, "tables"), "\\.csv$", full.names = TRUE), unlist(lapply(c("figures", "figures/supplement", "figures/report", "supplement"), function(d) list.files(file.path(ms, d), "\\.png$", full.names = TRUE))))
x <- tibble::tibble(file = substring(files, nchar(ms) + 2), type = ifelse(grepl("\\.csv$", files), "table", "figure"), script = vapply(files, who, "")) |> dplyr::arrange(type, file)
old <- x$file[x$script == ""]; if (length(old) > 0) message("no script writes: ", paste(old, collapse = ", "))
readr::write_csv(x, file.path(ms, "tables", "TF_outputs_index.csv"))
lk <- function(s) vapply(strsplit(s, ", "), function(z) if (length(z) == 0 || z[1] == "") "older file, no script writes it now" else paste0("[`", z, "`](scripts/", z, ")", collapse = ", "), "")
md <- function(t) { z <- x[x$type == t, ]; c(paste0("| ", tools::toTitleCase(t), " | Script |"), "|---|---|", paste0("| [`", z$file, "`](", z$file, ") | ", lk(z$script), " |")) }
writeLines(c("# Which script makes which table and figure", "", "Written by `scripts/12_outputs_index.R`; do not edit by hand. What each script does and in which order to run them: [README](README.md).",
             "The data behind a figure are saved next to it (`.csv`).", "", "## Figures", "", md("figure"), "", "## Tables", "", md("table")), file.path(ms, "OUTPUTS.md"), useBytes = TRUE)
message(nrow(x), " files listed, ", length(old), " without a script")
# ------------------------------- END OF SCRIPT --------------------------------
