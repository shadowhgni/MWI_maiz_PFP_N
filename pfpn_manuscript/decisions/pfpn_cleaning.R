# ==============================================================================
# pfpn_cleaning.R - functions that apply the owner's cleaning decisions
# ------------------------------------------------------------------------------
# What it does
#   One function per decision card of 2026-12-08_cleaning_decision_cards.md
#   (decided by the owner, DH, on 2026-12-08: "accept all picks"). Each function
#   takes the plot table built in scripts/02_build_sample.R and returns it with
#   the decision applied; the decision log (pfpn_decision_log.csv, action=custom)
#   names the function, and 02_build_sample.R replays the log top to bottom.
#   Functions are deterministic and idempotent (applying twice = once).
#   Robustness variants asked for in the cards are kept as extra columns
#   (harvest_kg_label, harvest_kg_wball, harvest_kg_srNNN, area_gps_only_ha,
#   frac_share) so the robustness ladder can switch to them.
# Reads   nothing itself (the World Bank factor table is passed in by the caller)
# Writes  nothing
# Run     sourced by pfpn_manuscript/scripts/02_build_sample.R
# Needs   install.packages(c("dplyr", "stringr", "yaml", "here")); base: stats
# ==============================================================================

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg_cl <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
ar_cl  <- cfg_cl$area_rules
`%||%` <- function(a, b) if (is.null(a)) b else a
# Sensitivity override (03b_shelling_sensitivity.R): PFPN_SHELLING_RATIO replaces the main shelling ratio
if (nzchar(Sys.getenv("PFPN_SHELLING_RATIO"))) cfg_cl$harvest$shelling_ratio <- as.numeric(Sys.getenv("PFPN_SHELLING_RATIO"))

# ---- H1 + H2: harvest conversion ---------------------------------------------
# H1 (b): label-based kg where the label states a weight; World Bank factor
#         (region x crop x unit x condition; national mean if region missing)
#         for every other unit.
# H2 (a): unshelled harvests take the World Bank condition-specific factor even
#         when the label states a weight; flagged.
# H2 revision (owner DH, 2026-12-09, new log row H2r): the World Bank unshelled
#         factor is the weight of the cobs, not of the grain, so every unshelled
#         harvest (WB or label kg) is multiplied by the shelling ratio
#         cfg harvest$shelling_ratio (0.75: owner's trial and crop-cut data, cob
#         in husk; decisions/2026-12-08_H2_revisit.md). The same ratio is used in
#         the H1 robustness variants (wb_all = H1 a, label only = H1 c).
#         Robustness: one column harvest_kg_srNNN per ratio in
#         cfg harvest$shelling_ratio_robust (NNN = 100 x ratio).
#
# Owner decision D10 (2026-12-19, reverses D1): unshelled OX-CART harvests are
#         converted at a fixed oxcart_kg of GRAIN per cart (config
#         harvest$oxcart_grain_kg_per_cart = 200), in every region, whatever the
#         shelling ratio. Other unshelled units keep cob kg x shelling ratio.
#         Columns: harvest_kg = main (config harvest$main_sample_oxcart:
#         fixed_grain = D, wb_factor = A, drop = B with NA for ox-carts);
#         harvest_kg_oxA = old main (WB factor x ratio); harvest_kg_ox150 /
#         harvest_kg_ox250 = checks at 150 / 250 kg per cart (config
#         harvest$oxcart_check_kg); ox = unshelled ox-cart harvest (logical).
#         The shelling-ratio rungs harvest_kg_srNNN keep ox-carts at oxcart_kg.
# Needs d$unit_group and d$cond (asserted).
apply_H1_H2 <- function(d, oxcart_kg = cfg_cl$harvest$oxcart_grain_kg_per_cart,
                        ratio = cfg_cl$harvest$shelling_ratio,
                        robust = cfg_cl$harvest$shelling_ratio_robust,
                        main_ox = cfg_cl$harvest$main_sample_oxcart %||% "fixed_grain",
                        check_kg = unlist(cfg_cl$harvest$oxcart_check_kg)) {
  stopifnot(all(c("kg_label", "kg_wb", "cond", "unit_group", "harvest_qty") %in% names(d)))
  stopifnot(is.numeric(ratio), ratio > 0, ratio <= 1, is.numeric(oxcart_kg), oxcart_kg > 0,
            main_ox %in% c("fixed_grain", "wb_factor", "drop"))
  ox <- d$cond %in% "U" & d$unit_group %in% "ox-cart"
  sr <- function(r) dplyr::if_else(d$cond %in% "U", r, 1)
  kg_cob <- dplyr::case_when(d$cond == "U" & !is.na(d$kg_wb) ~ d$kg_wb,
                             !is.na(d$kg_label)               ~ d$kg_label,
                             .default                         = d$kg_wb)
  h_wb  <- d$harvest_qty * kg_cob * sr(ratio)                       # old main (A): WB factor x ratio for all
  with_ox <- function(kg_per_cart) dplyr::if_else(ox, d$harvest_qty * kg_per_cart, h_wb)
  h_main <- switch(main_ox, fixed_grain = with_ox(oxcart_kg), wb_factor = h_wb,
                   drop = dplyr::if_else(ox, NA_real_, h_wb))
  out <- d |>
    dplyr::mutate(
      ox               = ox,
      kg_main          = h_main / harvest_qty,
      harvest_kg       = h_main,
      harvest_kg_oxA   = h_wb,
      harvest_kg_label = harvest_qty * kg_label * sr(ratio),
      harvest_kg_wball = harvest_qty * kg_wb * sr(ratio),
      flag_unshelled   = cond == "U"
    )
  for (k in check_kg) out[[sprintf("harvest_kg_ox%d", as.integer(k))]] <- with_ox(k)
  for (r in robust)
    out[[sprintf("harvest_kg_sr%03d", round(100 * r))]] <- dplyr::if_else(ox, d$harvest_qty * oxcart_kg, d$harvest_qty * kg_cob * sr(r))
  out
}

# ---- P1: planted share ignored in every wave (main) ---------------------------
# frac_share keeps the reported share for the robustness rung (0 % and > 100 %
# set to missing, as in option b).
apply_P1 <- function(d) {
  d |> dplyr::mutate(frac_share = dplyr::if_else(!is.na(frac_raw) & frac_raw > 0 & frac_raw <= 1, frac_raw, NA_real_))
}

# ---- D1: several maize records on one plot are summed --------------------------
apply_D1 <- function(d) {
  sum_na <- function(v) if (all(is.na(v))) NA_real_ else sum(v, na.rm = TRUE)
  d |>
    dplyr::summarise(
      dplyr::across(c(harvest_kg, harvest_kg_label, harvest_kg_wball, dplyr::starts_with("harvest_kg_sr"), dplyr::starts_with("harvest_kg_ox")), sum_na),
      ox = any(ox, na.rm = TRUE),
      n_records = dplyr::n(),
      flag_unshelled = any(flag_unshelled, na.rm = TRUE),
      hybrid = any(hybrid, na.rm = TRUE),
      dplyr::across(-c(harvest_kg, harvest_kg_label, harvest_kg_wball, dplyr::starts_with("harvest_kg_sr"), dplyr::starts_with("harvest_kg_ox"), n_records,
                       ox, flag_unshelled, hybrid, harvest_qty, kg_label, kg_wb, kg_main, cond, crop_label), dplyr::first),
      .by = c(source, hhid, plot_id))
}

# ---- A1-A3: LANDSTOCK area rules -----------------------------------------------
# A2 (a): reported area replaces GPS when GPS and report differ > disagree_factor,
#         the GPS yield is implausible and the reported-area yield is plausible.
# A1 (a), A3 (a): kept, flagged (flag_area = "A1 unit confusion unsupported" /
#         "A3 both implausible").  area_gps_only_ha keeps GPS for the robustness rung.
apply_A <- function(d) {
  d <- d |>
    dplyr::mutate(
      area_gps_only_ha = dplyr::coalesce(area_gps_ha, area_rep_ha),
      ratio    = area_gps_ha / area_rep_ha,
      disagree = !is.na(ratio) & (ratio > ar_cl$disagree_factor | ratio < 1 / ar_cl$disagree_factor),
      y_gps    = harvest_kg / area_gps_ha,
      y_rep    = harvest_kg / area_rep_ha)
  ref <- d |>
    dplyr::filter(!disagree, !is.na(ratio), is.finite(y_gps), y_gps > 0) |>
    dplyr::summarise(y_ref = stats::median(y_gps), n_ref = dplyr::n(), .by = source) |>
    dplyr::filter(n_ref >= ar_cl$min_ref_plots)
  pl <- function(y, t) !is.na(y) & !is.na(t) & is.finite(y) & y >= t / ar_cl$yield_band & y <= t * ar_cl$yield_band
  conf <- unlist(ar_cl$confusions)
  unit_match <- function(g, r) {                 # any confusion factor reconciling the two areas
    vapply(seq_along(g), function(i) {
      if (is.na(g[i]) || is.na(r[i]) || g[i] <= 0 || r[i] <= 0) return(FALSE)
      any(abs(log(g[i] * conf / r[i])) <= log(ar_cl$unit_tol))
    }, logical(1))
  }
  out <- d |>
    dplyr::select(-dplyr::any_of(c("y_ref", "n_ref"))) |>
    dplyr::left_join(ref, by = "source", relationship = "many-to-one") |>
    dplyr::mutate(um = disagree & unit_match(area_gps_ha, area_rep_ha))
  # a unit confusion SUPPORTED by production (corrected yield plausible, recorded
  # not) has no decision yet: fail loudly rather than flag it silently
  sup <- out |> dplyr::filter(um) |>
    dplyr::mutate(ok = vapply(seq_len(dplyr::n()), function(i) {
      fx <- conf[which.min(abs(log(area_gps_ha[i] * conf / area_rep_ha[i])))]
      pl(harvest_kg[i] / (area_gps_ha[i] * fx), y_ref[i]) && !pl(y_gps[i], y_ref[i])
    }, logical(1)))
  if (any(sup$ok)) stop(sum(sup$ok), " plots have a unit confusion supported by production: no decision card covers them")
  out |>
    dplyr::mutate(
      area_rule = dplyr::case_when(
        um                                              ~ "A1 unit confusion unsupported: GPS kept, flagged",
        disagree & !pl(y_gps, y_ref) & pl(y_rep, y_ref) ~ "A2 reported area replaces GPS",
        disagree & !pl(y_gps, y_ref) & !pl(y_rep, y_ref) ~ "A3 both implausible: GPS kept, flagged",
        disagree                                        ~ "GPS kept (GPS yield plausible)",
        is.na(area_gps_ha) & !is.na(area_rep_ha)        ~ "no GPS: reported area",
        .default                                        = "agree or GPS only"),
      area_ha = dplyr::case_when(area_rule == "A2 reported area replaces GPS" ~ area_rep_ha,
                                 .default = dplyr::coalesce(area_gps_ha, area_rep_ha)),
      flag_area = stringr::str_extract(area_rule, "^A[13]")) |>
    dplyr::select(-um, -y_gps, -y_rep)
}

# ---- A4: caps (set NA) ---------------------------------------------------------
apply_A4 <- function(d) {
  d |>
    dplyr::mutate(
      cap_area  = !is.na(area_ha) & area_ha > ar_cl$cap_plot_ha,
      area_ha   = dplyr::if_else(cap_area, NA_real_, area_ha),
      yield     = harvest_kg / area_ha,
      cap_yield = !is.na(yield) & yield > ar_cl$cap_yield_kg_ha,
      yield     = dplyr::if_else(cap_yield, NA_real_, yield))
}

# ------------------------------- END OF SCRIPT --------------------------------
