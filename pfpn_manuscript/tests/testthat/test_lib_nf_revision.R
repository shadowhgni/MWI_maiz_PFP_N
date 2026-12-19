# Tests for scripts/lib_nf_revision.R (NF revision 2026-12-19)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))

test_that("seed_to_kg converts every unit spelling seen in 2010-2024", {
  expect_equal(seed_to_kg(c(5, 500, 2, 1, 3), c("KILOGRAM", "Gram", "5 KG BAG", "3.7 kg bag", "Other (specify)")),
               c(5, 0.5, 10, 3.7, NA))
  expect_true(is.na(seed_to_kg(4, NA)))
})

test_that("seed_to_kg handles all bag sizes, case and spacing", {
  u <- c("2 kg bag", "3 KG BAG", "10 kg bag", "50 KG BAG", "gram", "GRAM", "kilogram", " Kilogram ", "OTHER (SPECIFY)", "")
  expect_equal(seed_to_kg(rep(1, length(u)), u), c(2, 3, 10, 50, 0.001, 0.001, 1, 1, NA, NA))
})
