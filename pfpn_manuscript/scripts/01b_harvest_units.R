# ==============================================================================
# 01b_harvest_units.R - maize harvest unit conversion: current vs World Bank factors
# ------------------------------------------------------------------------------
# What it does
#   The compile step (pfpn_scripts/02.pfpn_compile.R) converts harvest units to kg
#   only when the unit label states a weight ("50 KG BAG", "KILOGRAM"), and
#   ignores whether the maize was shelled or unshelled. Plots reported in pails,
#   ox-carts, plates or pieces therefore have no yield and leave the sample.
#   This script measures, by wave, how many sole-maize plots are lost that way and
#   PROPOSES an alternative: the World Bank IHS seasonal-crop conversion factors
#   (ihs_seasonalcropconversion_factor_2020: kg per unit by region x crop x unit x
#   condition), with a national-mean fallback when a region is missing. It changes
#   no value: the owner decides (cleaning-decisions) and 02_build_sample.R applies.
#   Outputs per wave: plots by conversion status, share unshelled, median yield
#   under each conversion.
# Reads   pfpn_compiled/lsms_maize_plotcrop.rds (written by 02.pfpn_compile.R)
#         pfpn_compiled/raw/lsms/panel_zips/MWI_2010-2019_IHPS_v07_M_Stata.zip
#           (ihs_seasonalcropconversion_factor_2020.dta)
#         pfpn_manuscript/params/config.yml
# Writes  pfpn_manuscript/interim/harvest_wb_kg.rds (plot level, ignored by git)
#         pfpn_manuscript/tables/harvest_units_summary.csv
#         validation/harvest_units_issues.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/01b_harvest_units.R")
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
for (d in c(cfg$paths$interim, cfg$paths$tables, "validation")) dir.create(p(d), recursive = TRUE, showWarnings = FALSE)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)

# ---- 1. World Bank conversion factors ----------------------------------------
zip <- p("pfpn_compiled", "raw", "lsms", "panel_zips", "MWI_2010-2019_IHPS_v07_M_Stata.zip")
ent <- grep("ihs_seasonalcropconversion_factor_2020\\.dta$", utils::unzip(zip, list = TRUE)$Name, value = TRUE)
if (length(ent) != 1) stop("WB conversion factor file not found in ", zip)
wb_path <- utils::unzip(zip, files = ent, exdir = p(cfg$paths$interim, "wb_factors"), junkpaths = TRUE, overwrite = TRUE)

norm <- function(x) {                          # "MAIZE: LOCAL" ~ "MAIZE LOCAL"; "OX - CART" ~ "OX-CART"
  x <- toupper(stringr::str_squish(as.character(x)))
  x <- stringr::str_replace_all(x, "\\s*-\\s*", "-")
  x <- stringr::str_replace_all(x, ":", "")
  stringr::str_squish(x)
}
cond_key <- function(x) dplyr::case_when(stringr::str_detect(toupper(x), "^S|SHELLED") & !stringr::str_detect(toupper(x), "UNSHELL") ~ "S",
                                         stringr::str_detect(toupper(x), "UNSHELL|^U") ~ "U",
                                         .default = "NA")
wb <- haven::read_dta(wb_path) |>
  dplyr::transmute(region = toupper(as.character(haven::as_factor(region))),
                   crop = norm(haven::as_factor(crop_code)), unit = norm(unit_name),
                   cond = cond_key(haven::as_factor(condition)), kg_wb = as.numeric(conversion)) |>
  dplyr::filter(stringr::str_detect(crop, "MAIZE"), is.finite(kg_wb), kg_wb > 0)
wb_nat <- wb |> dplyr::summarise(kg_wb_nat = mean(kg_wb), .by = c(crop, unit, cond))
stopifnot(!anyDuplicated(wb[c("region", "crop", "unit", "cond")]))

# ---- 2. Maize plot-crops (sole), current and WB conversion --------------------
# region from adm1, else from the district (2010 adm1 does not name the region; same rule as 02_build_sample.R,
# fixed 2026-12-15: before, all 2010 plots fell back to the national-mean factor in this diagnostic)
dist <- readr::read_csv(p("pfpn_manuscript", "params", "mwi_district_region.csv"), show_col_types = FALSE) |>
  dplyr::distinct(key, region_dist = region)
x <- readRDS(p("pfpn_compiled", "lsms_maize_plotcrop.rds")) |>
  dplyr::filter(stringr::str_starts(crop_stand, "sole"), !is.na(harvest_qty), harvest_qty > 0) |>
  dplyr::mutate(dkey = stringr::str_remove_all(stringr::str_remove_all(tolower(adm2), "non-city|city|[^a-z]"), "noncity")) |>
  dplyr::left_join(dist, by = c("dkey" = "key"), relationship = "many-to-one") |>
  dplyr::mutate(region = dplyr::case_when(stringr::str_detect(toupper(adm1), "NORTH") ~ "NORTH",
                                          stringr::str_detect(toupper(adm1), "CENT") ~ "CENTRAL",
                                          stringr::str_detect(toupper(adm1), "SOUTH") ~ "SOUTH",
                                          .default = region_dist),
                crop_n = norm(crop_label), unit = norm(harvest_unit), cond = cond_key(harvest_condition)) |>
  dplyr::left_join(wb, by = c("region", "crop_n" = "crop", "unit", "cond"), relationship = "many-to-one") |>
  dplyr::left_join(wb_nat, by = c("crop_n" = "crop", "unit", "cond"), relationship = "many-to-one") |>
  dplyr::mutate(
    kg_wb_used  = dplyr::coalesce(kg_wb, kg_wb_nat),
    wb_basis    = dplyr::case_when(!is.na(kg_wb) ~ "WB region factor", !is.na(kg_wb_nat) ~ "WB national mean", .default = "no WB factor"),
    status = dplyr::case_when(
      !is.na(harvest_kg_per_unit) & !is.na(kg_wb_used) ~ "converted now; WB factor exists",
      !is.na(harvest_kg_per_unit)                     ~ "converted now; no WB factor",
      !is.na(kg_wb_used)                              ~ "NOT converted now; WB factor exists",
      .default                                        = "not converted by either"),
    crop_area_ha = plot_area * dplyr::coalesce(intercrop_fraction, 1) / 1e4,
    y_now = harvest_qty * harvest_kg_per_unit / crop_area_ha,
    y_wb  = harvest_qty * kg_wb_used / crop_area_ha
  )
say("sole-maize plot-crops with a harvest: ", nrow(x))
saveRDS(x |> dplyr::select(source, hhid, plot_id, crop_label, harvest_qty, harvest_unit, harvest_condition, cond,
                           harvest_kg_per_unit, kg_wb_used, wb_basis, status),
        p(cfg$paths$interim, "harvest_wb_kg.rds"))

# ---- 3. Summary by wave (aggregates only) -------------------------------------
summ <- x |>
  dplyr::summarise(
    plots = dplyr::n(),
    pct_not_converted_now = round(100 * mean(is.na(harvest_kg_per_unit)), 1),
    pct_not_converted_wb  = round(100 * mean(is.na(kg_wb_used)), 1),
    pct_unshelled         = round(100 * mean(cond == "U"), 1),
    pct_unshelled_converted_now = round(100 * mean(cond == "U" & !is.na(harvest_kg_per_unit)), 1),
    median_y_now = round(stats::median(y_now, na.rm = TRUE)),
    median_y_wb  = round(stats::median(y_wb, na.rm = TRUE)),
    median_y_wb_same_plots = round(stats::median(y_wb[!is.na(y_now)], na.rm = TRUE)),
    .by = source) |>
  dplyr::arrange(source)
readr::write_csv(summ, p(cfg$paths$tables, "harvest_units_summary.csv"))
units_top <- x |> dplyr::count(source, unit, cond, status) |> dplyr::arrange(source, dplyr::desc(n))
readr::write_csv(units_top, p(cfg$paths$tables, "harvest_units_by_wave.csv"))

issues <- tibble::tibble(
  issue = c("maize harvest unit without kg factor (plot dropped now)", "unshelled harvest counted at shelled weight"),
  plots = c(sum(is.na(x$harvest_kg_per_unit)), sum(x$cond == "U" & !is.na(x$harvest_kg_per_unit))),
  waves = c(dplyr::n_distinct(x$source[is.na(x$harvest_kg_per_unit)]), dplyr::n_distinct(x$source[x$cond == "U"])))
readr::write_csv(issues, p("validation", "harvest_units_issues.csv"))
print(summ, n = Inf, width = Inf)

# ------------------------------- END OF SCRIPT --------------------------------
