# ==============================================================================
# 02_build_sample.R - analysis sample of maize plots, with the owner's decisions
# ------------------------------------------------------------------------------
# What it does
#   1. Reads every LSMS / IHPS maize plot-crop (including those the compile could
#      not convert to kg) and the World Bank harvest conversion factors.
#   2. Replays the owner's cleaning decisions (decisions/pfpn_decision_log.csv,
#      functions in decisions/pfpn_cleaning.R) in log order.
#   3. Computes plot yield, N rate and PFP-N (= maize harvest kg / N applied kg).
#   4. Marks the robustness ladder (cumulative rungs; data lost at each rung):
#        L1 as compiled: harvest units converted from labels only, any maize plot
#        L2 + harvest conversion decisions (H1, H2: World Bank factors)
#        L3 + measurement-error corrections on yield and N rate (area rules A1-A4,
#             planted share ignored P1, N rate window from config)
#        L4 + sole maize only                                     <- MAIN sample
#        L5 + flagged plots dropped (area flags A1/A3, unshelled, robust outliers
#             |z| > outlier_mad_z of log PFP-N within wave)
#      and sensitivity columns on L4 (GPS-only area, planted share used, WB for
#      all units, label-only units, other shelling ratios for unshelled maize).
# Reads   pfpn_compiled/lsms_maize_plotcrop.rds, pfpn_compiled/pfpn_unified.rds
#         pfpn_compiled/raw/lsms/panel_zips/MWI_2010-2019_IHPS_v07_M_Stata.zip
#         pfpn_manuscript/decisions/pfpn_decision_log.csv, pfpn_cleaning.R
#         pfpn_manuscript/params/config.yml
# Writes  pfpn_manuscript/interim/analysis_plots.rds (plot level; NOT in git: IDs, GPS)
#         pfpn_manuscript/tables/sample_ladder.csv (aggregates only)
#         pfpn_manuscript/tables/decision_effects.csv (plots changed per decision)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/02_build_sample.R")
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "stringr", "haven", "tibble"))
#         base packages: stats, utils.  Run 02.pfpn_compile.R first.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "stringr", "haven", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
set.seed(cfg$seed)
# Sensitivity mode (used by 03b_shelling_sensitivity.R): environment variable
# PFPN_SHELLING_RATIO overrides cfg harvest$shelling_ratio (read by pfpn_cleaning.R);
# the plots go to interim/sens/ and no aggregate table is overwritten.
sens_r <- Sys.getenv("PFPN_SHELLING_RATIO")
sens   <- nzchar(sens_r)
if (sens) say("SENSITIVITY MODE: shelling ratio ", sens_r)

# ---- 1. World Bank conversion factors (as in 01b_harvest_units.R) -------------
zip <- p("pfpn_compiled", "raw", "lsms", "panel_zips", "MWI_2010-2019_IHPS_v07_M_Stata.zip")
ent <- grep("ihs_seasonalcropconversion_factor_2020\\.dta$", utils::unzip(zip, list = TRUE)$Name, value = TRUE)
if (length(ent) != 1) stop("WB conversion factor file not found in ", zip)
wb_path <- utils::unzip(zip, files = ent, exdir = p(cfg$paths$interim, "wb_factors"), junkpaths = TRUE, overwrite = TRUE)
norm <- function(x) {
  x <- toupper(stringr::str_squish(as.character(x)))
  x <- stringr::str_replace_all(x, "\\s*-\\s*", "-")
  stringr::str_squish(stringr::str_replace_all(x, ":", ""))
}
cond_key <- function(x) dplyr::case_when(stringr::str_detect(toupper(x), "UNSHELL") ~ "U",
                                         stringr::str_detect(toupper(x), "SHELLED|^S") ~ "S",
                                         stringr::str_detect(toupper(x), "^U") ~ "U",
                                         .default = "NA")
wb <- haven::read_dta(wb_path) |>
  dplyr::transmute(region = toupper(as.character(haven::as_factor(region))), crop = norm(haven::as_factor(crop_code)),
                   unit = norm(unit_name), cond = cond_key(haven::as_factor(condition)), kg_wb_reg = as.numeric(conversion)) |>
  dplyr::filter(stringr::str_detect(crop, "MAIZE"), is.finite(kg_wb_reg), kg_wb_reg > 0)
stopifnot(!anyDuplicated(wb[c("region", "crop", "unit", "cond")]))
wb_nat <- wb |> dplyr::summarise(kg_wb_nat = mean(kg_wb_reg), .by = c(crop, unit, cond))

# ---- 2. Maize plot-crops, standardised ----------------------------------------
no_fert <- function(v) tolower(as.character(v)) %in% c("no", "2", "false", "0")
raw <- readRDS(p("pfpn_compiled", "lsms_maize_plotcrop.rds"))
dist <- readr::read_csv(p("pfpn_manuscript", "params", "mwi_district_region.csv"), show_col_types = FALSE) |>
  dplyr::distinct(key, district, region_dist = region)
d0 <- raw |>
  dplyr::filter(!is.na(harvest_qty), harvest_qty > 0) |>
  dplyr::mutate(
    wave   = as.integer(stringr::str_extract(source, "20[0-2][0-9]")),   # survey year, not the catalogue id
    panel  = stringr::str_starts(source, "IHPS"),
    dkey   = stringr::str_remove_all(stringr::str_remove_all(tolower(adm2), "non-city|city|[^a-z]"), "noncity")) |>
  dplyr::left_join(dist, by = c("dkey" = "key"), relationship = "many-to-one") |>
  dplyr::mutate(
    region_adm1 = dplyr::case_when(stringr::str_detect(toupper(adm1), "NORTH") ~ "NORTH",
                                   stringr::str_detect(toupper(adm1), "CENT") ~ "CENTRAL",
                                   stringr::str_detect(toupper(adm1), "SOUTH") ~ "SOUTH", .default = NA_character_),
    region = dplyr::coalesce(region_adm1, region_dist),
    adm2   = dplyr::coalesce(district, adm2),          # one spelling per district across waves
    crop_n = norm(crop_label), unit = norm(harvest_unit), cond = cond_key(harvest_condition),
    unit_group = dplyr::case_when(stringr::str_detect(gsub("[^A-Z0-9]", "", unit), "OXCART") ~ "ox-cart",
                                  stringr::str_detect(gsub("[^A-Z0-9]", "", unit), "^50KGBAG") ~ "50 kg bag",
                                  gsub("[^A-Z0-9]", "", unit) %in% c("KILOGRAM", "KG") ~ "kilogram",
                                  .default = "other unit"),
    hybrid = stringr::str_detect(toupper(crop_label), "HYBRID"),
    sole   = stringr::str_starts(crop_stand, "sole"),
    frac_raw    = intercrop_fraction,
    area_gps_ha = dplyr::if_else(plot_area_gps_m2 > 0, plot_area_gps_m2 / 1e4, NA_real_),
    area_rep_ha = dplyr::if_else(plot_area_reported_m2 > 0, plot_area_reported_m2 / 1e4, NA_real_),
    area_compiled_ha = plot_area / 1e4,
    N_kg   = dplyr::if_else(is.na(N_kg) & no_fert(fertilizer_used), 0, N_kg),
    kg_label = harvest_kg_per_unit,
    w_cs    = survey_weight,
    w_panel = dplyr::if_else(source == "IHPS_2010", survey_weight, panel_weight)) |>
  dplyr::left_join(wb, by = c("region", "crop_n" = "crop", "unit", "cond"), relationship = "many-to-one") |>
  dplyr::left_join(wb_nat, by = c("crop_n" = "crop", "unit", "cond"), relationship = "many-to-one") |>
  dplyr::mutate(kg_wb = dplyr::coalesce(kg_wb_reg, kg_wb_nat)) |>
  dplyr::select(source, wave, panel, hhid, plot_id, panel_case_id, ea_id, adm1, adm2, region, crop_label, hybrid, sole,
                frac_raw, area_gps_ha, area_rep_ha, area_compiled_ha, harvest_qty, kg_label, kg_wb, cond, unit_group,
                N_kg, OM_used, w_cs, w_panel)
bad_d <- unique(d0$adm2[is.na(d0$region)])
if (length(bad_d)) stop("districts without region (add to params/mwi_district_region.csv): ", paste(bad_d, collapse = ", "))
stopifnot(all(d0$wave %in% c(2010, 2013, 2016, 2019, 2024)))
say("maize plot-crops with a harvest: ", nrow(d0), " in ", dplyr::n_distinct(d0$source), " sources")
if (dplyr::n_distinct(d0$source) != 10) stop("expected 10 LSMS/IHPS sources, found ", dplyr::n_distinct(d0$source))

# L1 reference (as compiled): label kg, compiled area incl. planted share, one row per plot
l1 <- d0 |>
  dplyr::summarise(h_label = if (all(is.na(kg_label))) NA_real_ else sum(harvest_qty * kg_label),
                   ok_label = all(!is.na(kg_label)), .by = c(source, hhid, plot_id))

# ---- 3. Replay the owner's decision log ---------------------------------------
dec_dir <- p(cfg$paths$decisions)
log <- utils::read.csv(file.path(dec_dir, "pfpn_decision_log.csv"), stringsAsFactors = FALSE)
if (any(grepl("claude|anthropic|\\bai\\b|bot|agent|model", log$decided_by, ignore.case = TRUE))) stop("decided_by must be a person")
source(file.path(dec_dir, "pfpn_cleaning.R"), local = TRUE)
# rows that change nothing (keep, flag, query_field_team) carry no function and are only recorded
no_change <- grepl("action=(keep|flag|query_field_team)\\b", log$code_ref)
say("decision log: ", nrow(log), " rows, ", sum(no_change), " without data change (",
    paste(log$issue_id[no_change], collapse = ", "), ")")
funs <- stringr::str_match(log$code_ref[!no_change], "fun=([A-Za-z0-9_]+)")[, 2]
if (anyNA(funs)) stop("decision log row that changes data but has no fun=: ",
                      paste(log$issue_id[!no_change][is.na(funs)], collapse = ", "))
funs <- unique(funs)
d <- d0
eff <- list()
for (f in funs) {
  n_before <- nrow(d)
  d <- get(f)(d)
  eff[[f]] <- tibble::tibble(step = f, rows_before = n_before, rows_after = nrow(d))
  say("applied ", f, ": rows ", n_before, " -> ", nrow(d))
}

# ---- 4. Household location (lat/lon) from the unified table -------------------
geo <- readRDS(p(cfg$paths$unified)) |>
  dplyr::filter(program %in% c("LSMS_MWI", "LSMS_MWI_IHPS")) |>
  dplyr::summarise(lat = dplyr::first(latitude), lon = dplyr::first(longitude), geo_level = dplyr::first(geo_level),
                   .by = c(source, hhid))
d <- d |> dplyr::left_join(geo, by = c("source", "hhid"), relationship = "many-to-one")

# ---- 5. Outcomes and ladder ----------------------------------------------------
nw <- cfg$filters$n_window_kg_ha
d <- d |>
  dplyr::left_join(l1, by = c("source", "hhid", "plot_id"), relationship = "one-to-one") |>
  dplyr::mutate(
    N_rate  = N_kg / area_ha,
    pfp     = dplyr::if_else(N_kg > 0 & !is.na(yield), harvest_kg / N_kg, NA_real_),
    log_pfp = log(pfp),
    in_nwin = !is.na(N_rate) & N_rate >= nw[1] & N_rate <= nw[2],
    L1 = N_kg > 0 & ok_label & !is.na(h_label) & h_label > 0,
    L2 = N_kg > 0 & !is.na(harvest_kg) & harvest_kg > 0,
    L3 = L2 & !is.na(pfp) & in_nwin,
    L4 = L3 & sole) |>
  dplyr::mutate(z = (log_pfp - stats::median(log_pfp[L4])) / stats::mad(log_pfp[L4]), .by = source) |>
  dplyr::mutate(L5 = L4 & is.na(flag_area) & !flag_unshelled & !ox & abs(z) <= cfg$filters$outlier_mad_z,   # !ox is implied by !flag_unshelled; explicit (D10: B sits in L5)
                pfp_L1 = dplyr::if_else(L1, h_label / N_kg, NA_real_),
                pfp_L2 = dplyr::if_else(L2, harvest_kg / N_kg, NA_real_),
                # sensitivity variants on the main sample (L4)
                pfp_gpsonly = harvest_kg / N_kg,                                  # PFP-N is area-free; GPS only changes the N window
                in_nwin_gps = (N_kg / area_gps_only_ha) >= nw[1] & (N_kg / area_gps_only_ha) <= nw[2],
                in_nwin_share = (N_kg / (area_ha * dplyr::coalesce(frac_share, 1))) >= nw[1] &
                                (N_kg / (area_ha * dplyr::coalesce(frac_share, 1))) <= nw[2],
                pfp_wball = harvest_kg_wball / N_kg, pfp_label = harvest_kg_label / N_kg,
                # ox-cart checks (D10): A = WB factor x ratio (old main), 150 / 250 kg grain per cart
                pfp_oxA = harvest_kg_oxA / N_kg)
for (k in unlist(cfg$harvest$oxcart_check_kg))                                  # pfp_ox150, pfp_ox250
  d[[sprintf("pfp_ox%d", as.integer(k))]] <- d[[sprintf("harvest_kg_ox%d", as.integer(k))]] / d$N_kg
stopifnot(is.logical(d$ox), !anyNA(d$ox))
for (v in grep("^harvest_kg_sr[0-9]{3}$", names(d), value = TRUE))   # shelling-ratio rungs (H2r)
  d[[sub("harvest_kg_", "pfp_", v)]] <- d[[v]] / d$N_kg
stopifnot(!anyDuplicated(d[c("source", "hhid", "plot_id")]))
if (sens) {
  dir.create(p(cfg$paths$interim, "sens"), showWarnings = FALSE, recursive = TRUE)
  out_sens <- p(cfg$paths$interim, "sens", sprintf("analysis_plots_sr%03d.rds", round(100 * as.numeric(sens_r))))
  saveRDS(d, out_sens)
  say("sensitivity plots written: ", out_sens, "; L4 = ", sum(d$L4))
} else {
saveRDS(d, p(cfg$paths$interim, "analysis_plots.rds"))

# ---- 6. Aggregate tables (no IDs) ---------------------------------------------
lad <- lapply(paste0("L", 1:5), function(r) {
  v <- switch(r, L1 = "pfp_L1", L2 = "pfp_L2", "pfp")
  d |> dplyr::filter(.data[[r]]) |>
    dplyr::summarise(plots = dplyr::n(), households = dplyr::n_distinct(hhid),
                     median_pfp = round(stats::median(.data[[v]]), 2), .by = c(source, wave, panel)) |>
    dplyr::mutate(rung = r)
}) |> dplyr::bind_rows() |> dplyr::arrange(panel, wave, rung)
readr::write_csv(lad, p(cfg$paths$tables, "sample_ladder.csv"))
eff_tab <- dplyr::bind_rows(eff) |>
  dplyr::bind_rows(tibble::tibble(step = c(
    paste0("A2 reported area replaces GPS: ", sum(d$area_rule == "A2 reported area replaces GPS", na.rm = TRUE)),
    paste0("A1/A3 flagged: ", sum(!is.na(d$flag_area))),
    paste0("A4 yield cap: ", sum(d$cap_yield), "; area cap: ", sum(d$cap_area)),
    paste0("unshelled plots: ", sum(d$flag_unshelled)))))
readr::write_csv(eff_tab, p(cfg$paths$tables, "decision_effects.csv"))
print(tidyr_wide <- lad |> dplyr::select(source, rung, plots) |> as.data.frame())
say("analysis plots written: ", nrow(d), " plots; main sample (L4) = ", sum(d$L4))
}

# ------------------------------- END OF SCRIPT --------------------------------
