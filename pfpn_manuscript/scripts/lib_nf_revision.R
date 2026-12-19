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
# ------------------------------- END OF SCRIPT --------------------------------
