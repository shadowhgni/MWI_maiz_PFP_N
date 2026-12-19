# ==============================================================================
# lib_nf_revision.R - pure helper functions of the NF revision of 2026-12-19
# ------------------------------------------------------------------------------
# What it does
#   Small tested functions shared by the revision scripts (01c, 03l, 03m, 04, 04j).
#   Functions are added here task by task; none reads or writes files.
#     seed_to_kg(qty, unit_label)  seed quantity in kg from the LSMS quantity and
#                                  unit label (kilogram, gram, "<n> kg bag").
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
# ------------------------------- END OF SCRIPT --------------------------------
