# ==============================================================================
# lib_nf_revision.R - pure helper functions of the NF revision of 2026-12-19
# ------------------------------------------------------------------------------
# What it does
#   Small tested functions shared by the revision scripts (01c, 03l, 03m, 04, 04j).
#   Functions are added here task by task; none reads or writes files.
#     seed_to_kg(qty, unit_label)  seed quantity in kg from the LSMS quantity and
#                                  unit label (kilogram, gram, "<n> kg bag").
#     seed_rate_clean(seed_kg, area_ha, bounds)  seed rate kg/ha, NA outside bounds.
# Reads   nothing
# Writes  nothing
# Run     not run on its own: source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))
#         Tests: Rscript -e "testthat::test_file('pfpn_manuscript/tests/testthat/test_lib_nf_revision.R')"
# Needs   base R only (testthat for the tests). No rm(): scripts source this file.
# ==============================================================================

# Seed quantity in kg. Unit spellings differ by wave ("5 KG BAG", "5 kg bag",
# "Gram", "GRAM", "3.7 kg bag", "Other (specify)"): matched case-insensitively.
# kilogram -> x1; gram -> /1000; "<number> kg bag" -> x number; anything else
# (other, blank, NA) -> NA, never a guess.
seed_to_kg <- function(qty, unit_label) {
  qty <- as.numeric(qty)
  u <- tolower(trimws(as.character(unit_label)))
  bag <- suppressWarnings(as.numeric(sub("^([0-9.]+) ?kg( bag)?$", "\\1", u)))
  bag[!grepl("^[0-9.]+ ?kg bag$", u)] <- NA_real_
  mult <- ifelse(u %in% "kilogram", 1, ifelse(u %in% "gram", 0.001, bag))
  qty * mult
}
# Seed rate (kg/ha), owner decision B of 2026-12-19: seed_kg / area_ha; a rate
# outside bounds = c(low, high) (inclusive) is set to NA, never capped and never
# imputed, so the plot leaves every model that uses log_seed. area_ha must be
# known and > 0 for every plot passed in (pass the L4 plots): stops otherwise.
seed_rate_clean <- function(seed_kg, area_ha, bounds) {
  if (anyNA(area_ha) || any(area_ha <= 0)) stop("seed_rate_clean: area_ha must be > 0 and known for every plot (",
                                                 sum(is.na(area_ha) | area_ha <= 0), " are not)", call. = FALSE)
  r <- as.numeric(seed_kg) / area_ha
  r[!is.na(r) & (r < bounds[1] | r > bounds[2])] <- NA_real_
  r
}
# Adds seed_rate and log_seed to a plot table d (columns seed_kg, area_ha, L4) by
# seed_rate_clean(); area_ha must be > 0 for every L4 plot (stops otherwise).
# Plots without a usable area (outside L4) get NA. Shared by 03c, 03d and 03h.
add_log_seed <- function(d, bounds) {
  stopifnot(length(bounds) == 2)
  ok <- !is.na(d$area_ha) & d$area_ha > 0
  if (any(d$L4 %in% TRUE & !ok)) stop("area_ha is missing or not > 0 for ", sum(d$L4 %in% TRUE & !ok),
                                      " L4 plots: seed rate cannot be computed", call. = FALSE)
  d$seed_rate <- NA_real_
  d$seed_rate[ok] <- seed_rate_clean(d$seed_kg[ok], d$area_ha[ok], bounds)
  d$log_seed <- log(d$seed_rate)
  d
}

# Plots lost from a model, by cause and by wave (or another column). d has seed_kg and
# seed_rate (add_log_seed); controls = every model term except log_seed plus "X", "Y".
# Hierarchy: unknown_seed (seed_kg NA) > seed_out_of_range (rate set NA) > other controls
# (only counted when the seed rate is fine). Returns one row per `by` value with
# L4_plots (rows of d), dropped_unknown_seed, dropped_seed_out_of_range,
# dropped_other_controls, dropped_any, kept, pct_seed_known.
seed_drop_counts <- function(d, controls, by = "wave") {
  stopifnot(length(controls) >= 1, by %in% names(d))
  miss_other <- Reduce(`|`, lapply(setdiff(controls, "log_seed"), function(v) is.na(d[[v]])))
  why <- ifelse(is.na(d$seed_kg), "unknown_seed", ifelse(is.na(d$seed_rate), "seed_out_of_range",
                ifelse(miss_other, "other_controls", "kept")))
  g <- d[[by]]
  out <- do.call(rbind, lapply(sort(unique(g)), function(k) {
    w <- why[g == k]
    data.frame(k, L4_plots = length(w), dropped_unknown_seed = sum(w == "unknown_seed"),
               dropped_seed_out_of_range = sum(w == "seed_out_of_range"), dropped_other_controls = sum(w == "other_controls"),
               dropped_any = sum(w != "kept"), kept = sum(w == "kept"),
               pct_seed_known = 100 * (1 - sum(w == "unknown_seed") / length(w)))
  }))
  names(out)[1] <- by
  out
}
# One errors.csv message per row of seed_drop_counts(), the same wording in 03c, 03d and 03h.
seed_drop_message <- function(r, bounds, what = "the tier-1 models") {
  paste0(r$dropped_any, " of ", r$L4_plots, " L4 plots out of ", what, ": ", r$dropped_unknown_seed, " unknown seed (seed_kg NA), ",
         r$dropped_seed_out_of_range, " seed rate outside [", paste(bounds, collapse = ", "),
         "] kg/ha (set NA, decision B 2026-12-19), ", r$dropped_other_controls,
         " other controls (counted only when the seed rate is fine)")
}
# ------------------------------- END OF SCRIPT --------------------------------
