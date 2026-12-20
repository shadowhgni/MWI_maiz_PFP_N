# ==============================================================================
# 01_area_rules.R - plot-area rules (LANDSTOCK port) on the LSMS maize plots
# ------------------------------------------------------------------------------
# What it does
#   Applies the owner's LSMS plot-area rules (ported from LANDSTOCK,
#   shadowhgni/ssa_manure_availability: scripts/00_landstock_helpers.R,
#   gps_unit_confusion_check(); parms/gps_unit_confusions.csv; parms/clean_caps.csv)
#   to every LSMS / IHPS sole-maize plot of pfpn_unified.rds, and PROPOSES an
#   area per plot. It changes no value in the analysis data: the proposals are
#   decided by the owner (cleaning-decisions) and applied in 02_build_sample.R.
#   Rules, in order:
#     R1 GPS unit confusion (m2/ha/acre recorded in the wrong unit): candidate
#        when GPS and reported areas disagree by more than `disagree_factor`;
#        the factor whose corrected GPS lies within `unit_tol` of the reported
#        area (closest on log scale) is proposed when the yield on the corrected
#        area is plausible and the yield on the recorded GPS area is not.
#     R2 GPS vs reported disagreement (> disagree_factor), not resolved by R1:
#        the reported area replaces GPS only when the GPS yield is implausible
#        and the reported-area yield is plausible; both implausible -> keep GPS, flag.
#     R3 caps: plot area > cap_plot_ha or maize yield > cap_yield_kg_ha -> NA.
#   Typical yield = median maize yield on GPS area of plots whose two areas agree
#   (same wave, >= min_ref_plots); plausible = 1/yield_band .. yield_band x typical.
#   Yield and N rate are both per planted area, so the area choice rescales both
#   (PFP-N of a plot is unchanged; the sample filters and partial-planting rows are not).
# Reads   pfpn_compiled/pfpn_unified.rds; pfpn_manuscript/params/config.yml
# Writes  pfpn_manuscript/interim/area_rules_plots.rds (plot level, ignored by git)
#         pfpn_manuscript/tables/area_rules_summary.csv (counts by wave and rule)
#         validation/area_rules_issues.csv (issue groups for the decision cards)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/01_area_rules.R")
#         e.g. "C:\Program Files\R\R-4.6.1\bin\R.exe" --vanilla -e "source('pfpn_manuscript/scripts/01_area_rules.R')"
# Needs   packages (install once): install.packages(c("dplyr", "tidyr", "readr", "yaml", "here", "stringr"))
#         base packages: stats, utils
#         pfpn_scripts/02.pfpn_compile.R run first (writes pfpn_unified.rds)
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "readr", "yaml", "here", "stringr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

`%>%` <- dplyr::`%>%`
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg  <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
ar   <- cfg$area_rules
p    <- function(...) here::here(...)
for (d in c(cfg$paths$interim, cfg$paths$tables, "validation")) dir.create(p(d), recursive = TRUE, showWarnings = FALSE)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)

# ---- 1. LSMS / IHPS sole-maize plots, farmer-reported yields -----------------
u <- readRDS(p(cfg$paths$unified))
x <- u |>
  dplyr::filter(program %in% c("LSMS_MWI", "LSMS_MWI_IHPS"), crop == cfg$focus_crop,
                yield_source == "farmer_report") |>
  dplyr::mutate(
    frac       = dplyr::coalesce(intercrop_fraction, 1),
    area_used  = plot_area / 1e4,                                   # ha, as compiled
    harvest_kg = yield * area_used * frac,                          # back out the kg
    N_kg       = N_fertilizer * area_used * frac
  ) |>
  # a few plots list the same maize twice (23 rows, IHS3 and IHPS 2010/2019):
  # harvests are summed, as in LANDSTOCK (records of one crop on a plot count once)
  dplyr::summarise(harvest_kg = sum(harvest_kg), yield = sum(yield), n_records = dplyr::n(),
                   dplyr::across(c(program, frac, area_used, N_kg, N_fertilizer, plot_area_gps_m2, plot_area_reported_m2),
                                 dplyr::first),
                   .by = c(source, hhid, plot_id)) |>
  dplyr::mutate(
    area_gps   = plot_area_gps_m2 / 1e4,
    area_rep   = plot_area_reported_m2 / 1e4,
    ratio      = area_gps / area_rep,
    disagree   = !is.na(ratio) & (ratio > ar$disagree_factor | ratio < 1 / ar$disagree_factor),
    y_gps      = harvest_kg / (area_gps * frac),
    y_rep      = harvest_kg / (area_rep * frac)
  )
stopifnot(!anyDuplicated(x[c("source", "hhid", "plot_id")]))       # one row per plot
say("maize plots: ", nrow(x), " in ", dplyr::n_distinct(x$source), " sources")

typical <- x |>
  dplyr::filter(!disagree, !is.na(ratio), is.finite(y_gps), y_gps > 0) |>
  dplyr::summarise(y_ref = stats::median(y_gps), n_ref = dplyr::n(), .by = source) |>
  dplyr::filter(n_ref >= ar$min_ref_plots)
plaus <- function(y, t) !is.na(y) & !is.na(t) & is.finite(y) & y >= t / ar$yield_band & y <= t * ar$yield_band

x <- x |> dplyr::left_join(typical, by = "source", relationship = "many-to-one")

# ---- 2. R1 GPS unit confusions -----------------------------------------------
conf <- tibble::tibble(confusion = names(ar$confusions), factor = unlist(ar$confusions))
r1 <- x |>
  dplyr::filter(disagree, area_gps > 0, area_rep > 0) |>
  dplyr::select(source, hhid, plot_id, area_gps, area_rep, harvest_kg, frac, y_ref) |>
  dplyr::cross_join(conf) |>
  dplyr::mutate(area_cor = area_gps * factor, dev = abs(log(area_cor / area_rep))) |>
  dplyr::filter(dev <= log(ar$unit_tol)) |>
  dplyr::slice_min(dev, n = 1, with_ties = FALSE, by = c(source, hhid, plot_id)) |>
  dplyr::mutate(y_cor = harvest_kg / (area_cor * frac), y_rec = harvest_kg / (area_gps * frac),
                r1_supported = plaus(y_cor, y_ref) & !plaus(y_rec, y_ref)) |>
  dplyr::select(source, hhid, plot_id, confusion, area_cor, r1_supported)

x <- x |> dplyr::left_join(r1, by = c("source", "hhid", "plot_id"), relationship = "one-to-one")

# ---- 3. R2 arbitration, R3 caps -> proposed area ----------------------------
x <- x |>
  dplyr::mutate(
    rule = dplyr::case_when(
      r1_supported %in% TRUE                                     ~ "R1 unit confusion corrected",
      !is.na(confusion)                                          ~ "R1 unit confusion not supported by production",
      disagree & !plaus(y_gps, y_ref) & plaus(y_rep, y_ref)      ~ "R2 reported area replaces GPS",
      disagree & !plaus(y_gps, y_ref) & !plaus(y_rep, y_ref)     ~ "R2 both implausible: GPS kept, flagged",
      disagree                                                   ~ "R2 GPS kept (GPS yield plausible)",
      is.na(area_gps) & !is.na(area_rep)                         ~ "no GPS: reported area",
      .default                                                   = "agree or GPS only: unchanged"),
    area_prop = dplyr::case_when(
      rule == "R1 unit confusion corrected"   ~ area_cor,
      rule == "R2 reported area replaces GPS" ~ area_rep,
      .default = area_used),
    yield_prop = harvest_kg / (area_prop * frac),
    N_prop     = N_kg / (area_prop * frac),
    cap_area   = !is.na(area_prop) & area_prop > ar$cap_plot_ha,
    cap_yield  = !is.na(yield_prop) & yield_prop > ar$cap_yield_kg_ha
  )

saveRDS(x |> dplyr::select(source, program, hhid, plot_id, area_used, area_gps, area_rep, area_prop, rule,
                           confusion, cap_area, cap_yield, yield, yield_prop, N_fertilizer, N_prop, y_ref),
        p(cfg$paths$interim, "area_rules_plots.rds"))

# ---- 4. Summaries (aggregates only; no IDs) ----------------------------------
summ <- x |>
  dplyr::count(source, rule, name = "plots") |>
  dplyr::mutate(share_pct = round(100 * plots / sum(plots), 2), .by = source) |>
  dplyr::bind_rows(
    x |> dplyr::summarise(plots = sum(cap_area), .by = source) |> dplyr::mutate(rule = "R3 cap: plot area > cap"),
    x |> dplyr::summarise(plots = sum(cap_yield), .by = source) |> dplyr::mutate(rule = "R3 cap: maize yield > cap")
  ) |>
  dplyr::arrange(source, rule)
readr::write_csv(summ, p(cfg$paths$tables, "area_rules_summary.csv"))

issues <- summ |>
  dplyr::filter(!rule %in% c("agree or GPS only: unchanged", "no GPS: reported area", "R2 GPS kept (GPS yield plausible)")) |>
  dplyr::summarise(plots = sum(plots), waves = dplyr::n_distinct(source), .by = rule)
readr::write_csv(issues, p("validation", "area_rules_issues.csv"))
say("area rules done: ", paste(issues$rule, issues$plots, sep = " = ", collapse = "; "))

# ------------------------------- END OF SCRIPT --------------------------------
