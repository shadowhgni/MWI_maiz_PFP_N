# ==============================================================================
# 06_text_numbers.R - every sample number quoted in the manuscripts, in one table
# ------------------------------------------------------------------------------
# What it does
#   Counts plots, households, enumeration areas (EAs) and districts in the main
#   sample (L4) by design and wave; shares of unshelled harvests, GPS-measured
#   areas, hybrid seed and organic manure; medians of N rate, yield and PFP-N;
#   rounding (heaping) shares. Writes them as name / value pairs so that the
#   manuscript text can be checked against one file.
# Reads   pfpn_manuscript/params/config.yml, pfpn_manuscript/interim/analysis_plots.rds
# Writes  pfpn_manuscript/tables/text_numbers.csv (aggregates only)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/06_text_numbers.R")
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "tibble"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

cfg <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
p   <- function(...) here::here(...)
d   <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
l4  <- d |> dplyr::filter(L4)
out <- list()
add <- function(name, value, note = "") out[[length(out) + 1]] <<- tibble::tibble(name = name, value = as.character(value), note = note)

add("plots_all_maize_with_harvest", nrow(d), "all LSMS/IHPS maize plots with a harvest, 10 sources")
for (r in paste0("L", 1:5)) add(paste0("plots_", r), sum(d[[r]], na.rm = TRUE))
for (des in c(FALSE, TRUE)) {
  s <- l4 |> dplyr::filter(panel == des); lab <- if (des) "panel" else "cs"
  add(paste0("L4_plots_", lab), nrow(s))
  add(paste0("L4_households_", lab), dplyr::n_distinct(paste(s$source, s$hhid)))
  add(paste0("L4_eas_", lab), dplyr::n_distinct(paste(s$wave, s$ea_id)))
  add(paste0("L4_districts_", lab), dplyr::n_distinct(s$adm2))
  if (des) {
    add("L4_panel_lineages", dplyr::n_distinct(s$panel_case_id), "IHPS household lineages (2010 case_id)")
    add("L4_panel_plots_with_weight", sum(!is.na(s$w_panel)))
  }
  for (w in sort(unique(s$wave))) {
    sw <- s |> dplyr::filter(wave == w)
    add(paste0("L4_plots_", lab, "_", w), nrow(sw))
    add(paste0("L4_unshelled_pct_", lab, "_", w), round(100 * mean(sw$flag_unshelled), 1))
    add(paste0("L4_oxcart_unshelled_pct_", lab, "_", w), round(100 * mean(sw$flag_unshelled & sw$unit_group == "ox-cart"), 1))
  }
}
add("L4_unshelled_pct_all", round(100 * mean(l4$flag_unshelled), 1))
add("L4_unshelled_oxcart_share_of_unshelled_pct", round(100 * mean(l4$unit_group[l4$flag_unshelled] == "ox-cart"), 1))
add("L4_gps_area_pct", round(100 * mean(!is.na(l4$area_gps_ha)), 1), "plots with a GPS area")
add("L4_hybrid_pct", round(100 * mean(l4$hybrid), 1)); add("L4_manure_pct", round(100 * mean(l4$OM_used %in% TRUE), 1))
add("L4_median_N_rate", round(stats::median(l4$N_rate), 1), "kg N per ha")
add("L4_median_yield", round(stats::median(l4$yield)), "kg per ha")
add("L4_median_pfp", round(stats::median(l4$pfp), 1), "kg grain per kg N")
add("L4_median_area_ha", round(stats::median(l4$area_ha), 2))
add("L4_N_multiple_11.5_pct", round(100 * mean(abs(l4$N_kg / 11.5 - round(l4$N_kg / 11.5)) < 1e-6), 1), "N kg exact multiple of 11.5")
add("L4_harvest_multiple_50_pct", round(100 * mean(abs(l4$harvest_kg / 50 - round(l4$harvest_kg / 50)) < 1e-6), 1), "harvest kg exact multiple of 50 (after conversion)")
add("shelling_ratio_main", cfg$harvest$shelling_ratio)
add("waves", paste(sort(unique(l4$wave)), collapse = ", "))
res <- dplyr::bind_rows(out) |> dplyr::mutate(value = as.character(value))
readr::write_csv(res, p(cfg$paths$tables, "text_numbers.csv"))
print(as.data.frame(res), right = FALSE)

# ------------------------------- END OF SCRIPT --------------------------------
