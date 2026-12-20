# ==============================================================================
# 03n_conversion_counts.R - counts behind the harvest-conversion and plot-area text
# ------------------------------------------------------------------------------
# What it does
#   Writes one small table of counts that the Methods quote (task 9 fix round 1, F4,
#   2026-12-19), so that no count is typed by hand:
#     1. World Bank maize conversion factors (file ihs_seasonalcropconversion_factor_2020.dta):
#        maize type x unit x condition combinations; how many have a factor in all three
#        regions; how many differ between regions.
#     2. Main-sample (L4) plot records that used the mean of the other regions because their
#        region has no factor (same joins and normalisation as 02_build_sample.R, step 1-2).
#     3. Main-sample (L4) plots with more than one harvest record (records summed), by wave.
# Reads   pfpn_manuscript/interim/wb_factors/ihs_seasonalcropconversion_factor_2020.dta (02 unzips it)
#         pfpn_compiled/lsms_maize_plotcrop.rds; pfpn_manuscript/interim/analysis_plots.rds (02)
#         pfpn_manuscript/params/mwi_district_region.csv; config.yml
# Writes  pfpn_manuscript/tables/C0c_conversion_counts.csv (aggregates only: name, wave, value, note)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03n_conversion_counts.R")   (seconds), after 02
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "stringr", "haven", "tibble"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "stringr", "haven", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " [03n_conversion_counts] ", ...)

# ---- 1. World Bank factors (normalisation copied from 02_build_sample.R) -----------------------------
norm <- function(x) {
  x <- toupper(stringr::str_squish(as.character(x)))
  x <- stringr::str_replace_all(x, "\\s*-\\s*", "-")
  stringr::str_squish(stringr::str_replace_all(x, ":", ""))
}
cond_key <- function(x) dplyr::case_when(stringr::str_detect(toupper(x), "UNSHELL") ~ "U",
                                         stringr::str_detect(toupper(x), "SHELLED|^S") ~ "S",
                                         stringr::str_detect(toupper(x), "^U") ~ "U",
                                         .default = "NA")
wb_path <- p(cfg$paths$interim, "wb_factors", "ihs_seasonalcropconversion_factor_2020.dta")
if (!file.exists(wb_path)) stop("run 02_build_sample.R first (it unzips ", wb_path, ")")
wb <- haven::read_dta(wb_path) |>
  dplyr::transmute(region = toupper(as.character(haven::as_factor(region))), crop = norm(haven::as_factor(crop_code)),
                   unit = norm(unit_name), cond = cond_key(haven::as_factor(condition)), kg_wb_reg = as.numeric(conversion)) |>
  dplyr::filter(stringr::str_detect(crop, "MAIZE"), is.finite(kg_wb_reg), kg_wb_reg > 0)
stopifnot(!anyDuplicated(wb[c("region", "crop", "unit", "cond")]))
wb_nat <- wb |> dplyr::summarise(kg_wb_nat = mean(kg_wb_reg), .by = c(crop, unit, cond))
combo <- wb |> dplyr::summarise(n_regions = dplyr::n_distinct(region), differ = dplyr::n_distinct(round(kg_wb_reg, 4)) > 1,
                                .by = c(crop, unit, cond))

# ---- 2. L4 plot records converted with the mean of the other regions --------------------------------
dist <- readr::read_csv(p("pfpn_manuscript", "params", "mwi_district_region.csv"), show_col_types = FALSE) |>
  dplyr::distinct(key, region_dist = region)
ap <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
l4 <- ap |> dplyr::filter(L4) |> dplyr::distinct(source, hhid, plot_id)
rec <- readRDS(p("pfpn_compiled", "lsms_maize_plotcrop.rds")) |>
  dplyr::filter(!is.na(harvest_qty), harvest_qty > 0) |>
  dplyr::mutate(dkey = stringr::str_remove_all(stringr::str_remove_all(tolower(adm2), "non-city|city|[^a-z]"), "noncity")) |>
  dplyr::left_join(dist, by = c("dkey" = "key"), relationship = "many-to-one") |>
  dplyr::mutate(region = dplyr::coalesce(dplyr::case_when(stringr::str_detect(toupper(adm1), "NORTH") ~ "NORTH",
                                                          stringr::str_detect(toupper(adm1), "CENT") ~ "CENTRAL",
                                                          stringr::str_detect(toupper(adm1), "SOUTH") ~ "SOUTH",
                                                          .default = NA_character_), region_dist),
                crop_n = norm(crop_label), unit = norm(harvest_unit), cond = cond_key(harvest_condition)) |>
  dplyr::left_join(wb, by = c("region", "crop_n" = "crop", "unit", "cond"), relationship = "many-to-one") |>
  dplyr::left_join(wb_nat, by = c("crop_n" = "crop", "unit", "cond"), relationship = "many-to-one") |>
  dplyr::semi_join(l4, by = c("source", "hhid", "plot_id"))
fallback <- rec |> dplyr::filter(is.na(kg_wb_reg), !is.na(kg_wb_nat))
fallback_used <- fallback |> dplyr::filter(is.na(harvest_kg_per_unit))   # no label weight: the WB factor converts it

# ---- 3. L4 plots with more than one harvest record -------------------------------------------------
if (!"n_records" %in% names(ap)) stop("analysis_plots.rds has no n_records column (01_area_rules.R / 02)")
multi <- ap |> dplyr::filter(L4, n_records > 1) |> dplyr::count(wave, name = "value")

out <- dplyr::bind_rows(
  tibble::tibble(name = "wb_maize_combos", wave = NA_integer_, value = nrow(combo), note = "WB maize type x unit x condition combinations"),
  tibble::tibble(name = "wb_combos_all_regions", wave = NA_integer_, value = sum(combo$n_regions == 3), note = "combinations with a factor in all three regions"),
  tibble::tibble(name = "wb_combos_differ", wave = NA_integer_, value = sum(combo$differ), note = "combinations whose factor differs between regions"),
  tibble::tibble(name = "wb_combos_missing_region", wave = NA_integer_, value = sum(combo$n_regions < 3), note = "combinations without a factor in at least one region"),
  tibble::tibble(name = "wb_fallback_records_L4", wave = NA_integer_, value = nrow(fallback), note = "L4 plot records whose region has no factor (mean of the other regions)"),
  tibble::tibble(name = "wb_fallback_records_L4_used", wave = NA_integer_, value = nrow(fallback_used), note = "of which without a label weight, so converted with that mean"),
  tibble::tibble(name = "multi_record_plots_L4", wave = NA_integer_, value = sum(multi$value), note = "L4 plots with more than one harvest record (summed)"),
  multi |> dplyr::mutate(name = "multi_record_plots_L4", wave = as.integer(wave), note = "by wave"))
readr::write_csv(out, p(cfg$paths$tables, "C0c_conversion_counts.csv"))
say("written C0c_conversion_counts.csv:"); print(as.data.frame(out))

# ------------------------------- END OF SCRIPT --------------------------------
