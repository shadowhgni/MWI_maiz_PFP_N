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

# ---- Task 2: ox-cart harvest = fixed grain per cart (D10) ----------------------
source(here::here("pfpn_manuscript", "decisions", "pfpn_cleaning.R"))

test_that("ox-cart harvest is 200 kg grain per cart at any shelling ratio", {
  d <- data.frame(harvest_qty = c(2, 2), kg_label = NA_real_, kg_wb = c(682, 44.23),
                  cond = c("U", "U"), unit_group = c("ox-cart", "50 kg bag"))
  for (r in c(0.45, 0.77, 1)) {
    out <- apply_H1_H2(d, oxcart_kg = 200, ratio = r, robust = numeric(0))
    expect_equal(out$harvest_kg, c(400, 2 * 44.23 * r))
    expect_equal(out$harvest_kg_oxA, c(2 * 682 * r, 2 * 44.23 * r))
    expect_equal(out$harvest_kg_ox150, c(300, 2 * 44.23 * r))
    expect_equal(out$harvest_kg_ox250, c(500, 2 * 44.23 * r))
    expect_equal(out$ox, c(TRUE, FALSE))
  }
})

test_that("shelling-ratio rungs keep ox-carts at 200 kg; main_ox modes A and B", {
  d <- data.frame(harvest_qty = c(2, 2, 1), kg_label = NA_real_, kg_wb = c(682, 44.23, 50),
                  cond = c("U", "U", "S"), unit_group = c("ox-cart", "50 kg bag", "50 kg bag"))
  out <- apply_H1_H2(d, oxcart_kg = 200, ratio = 0.77, robust = c(0.6, 1))
  expect_equal(out$harvest_kg_sr060, c(400, 2 * 44.23 * 0.6, 50))
  expect_equal(out$harvest_kg_sr100, c(400, 2 * 44.23, 50))
  a <- apply_H1_H2(d, oxcart_kg = 200, ratio = 0.77, robust = numeric(0), main_ox = "wb_factor")
  expect_equal(a$harvest_kg, a$harvest_kg_oxA)
  b <- apply_H1_H2(d, oxcart_kg = 200, ratio = 0.77, robust = numeric(0), main_ox = "drop")
  expect_true(is.na(b$harvest_kg[1])); expect_false(anyNA(b$harvest_kg[2:3]))
  expect_error(apply_H1_H2(d[, c("harvest_qty", "kg_label", "kg_wb", "cond")], 200, 0.77, numeric(0)))
})

# ---- Task 3: seed rate, owner decision B of 2026-12-19 ---------------------------
test_that("seed_rate_clean sets rates outside the bounds to NA, never caps", {
  expect_equal(seed_rate_clean(c(10, 1, 0.3, NA), c(0.5, 1, 0.001, 1), c(5, 100)), c(20, NA, NA, NA))
  expect_equal(seed_rate_clean(c(5, 100, 100.5), c(1, 1, 1), c(5, 100)), c(5, 100, NA))   # bounds inclusive
})
test_that("seed_rate_clean stops on a non-positive or missing area", {
  expect_error(seed_rate_clean(c(1, 2), c(1, 0), c(5, 100)), "area_ha")
  expect_error(seed_rate_clean(c(1, 2), c(1, NA), c(5, 100)), "area_ha")
})

test_that("add_log_seed sets log_seed, NA outside bounds, and checks bounds and L4 area", {
  d <- data.frame(seed_kg = c(10, 1, NA, 3), area_ha = c(0.5, 1, 1, NA), L4 = c(TRUE, TRUE, TRUE, FALSE))
  o <- add_log_seed(d, c(5, 100))
  expect_equal(o$log_seed, c(log(20), NA, NA, NA)); expect_equal(o$seed_rate, c(20, NA, NA, NA))
  expect_error(add_log_seed(d, 5), "length")
  d$area_ha[1] <- 0; expect_error(add_log_seed(d, c(5, 100)), "area_ha")
})
test_that("seed_drop_counts splits drops by cause and wave", {
  d <- data.frame(wave = c(1, 1, 1, 1, 2, 2), seed_kg = c(NA, 1, 10, 10, 10, 10), area_ha = 1,
                  clim = c(1, 1, 1, NA, 1, 1), L4 = TRUE)
  d <- add_log_seed(d, c(5, 100))
  o <- seed_drop_counts(d, c("clim", "log_seed", "X0")[1:2])
  expect_equal(o$dropped_unknown_seed, c(1, 0)); expect_equal(o$dropped_seed_out_of_range, c(1, 0))
  expect_equal(o$dropped_other_controls, c(1, 0)); expect_equal(o$kept, c(1, 2)); expect_equal(o$dropped_any, c(3, 0))
  expect_equal(o$pct_seed_known, c(75, 100))
})

# ---- Task 4: standardised mean difference and AE helpers ------------------------------------------------
test_that("smd is 0 for equal groups and sign follows treatment", {
  expect_equal(smd(c(1, 2, 1, 2), c(TRUE, TRUE, FALSE, FALSE)), 0)
  expect_gt(smd(c(3, 3, 1, 1), c(TRUE, TRUE, FALSE, FALSE)), 0)
})
test_that("smd divides by the pooled unweighted SD, weights only move the means, NA rows leave", {
  x <- c(1, 3, 2, 6); tr <- c(TRUE, TRUE, FALSE, FALSE)
  sp <- sqrt((stats::var(c(1, 3)) + stats::var(c(2, 6))) / 2)
  expect_equal(smd(x, tr), (2 - 4) / sp)
  expect_equal(smd(x, tr, c(3, 1, 1, 1)), ((3 * 1 + 3) / 4 - 4) / sp)       # weighted treated mean 1.5
  expect_equal(smd(c(x, NA), c(tr, TRUE)), smd(x, tr))
  expect_equal(smd(c(5, 5, 5, 5), tr), 0)                                    # identical constant groups
  expect_true(is.na(smd(c(1, 2), c(TRUE, TRUE))))                            # one group only
})
test_that("smd_band and expand_cov", {
  expect_equal(smd_band(c(0.05, -0.1, 0.2, -0.3, NA), c(0.1, 0.25)), c("similar", "some", "some", "different", NA))
  e <- expand_cov(factor(c("a", "b", "a", NA)))
  expect_equal(names(e), c("a", "b")); expect_equal(e$a, c(1, 0, 1, NA))
  expect_equal(names(expand_cov(c(TRUE, FALSE))), "TRUE"); expect_equal(names(expand_cov(c(1.5, 2))), "")
})

# ---- Task 5: year bins for the trial AE series ----------------------------------
test_that("years with <10 trials are pooled into 3-year bins; NA stays NA", {
  yr <- c(rep(2005L, 12), 2001L, 2002L, 2003L, NA)
  b <- trial_year_bins(yr, paste0("t", seq_along(yr)))
  expect_equal(unique(b[1:12]), "2005")
  expect_equal(unique(b[13:15]), "2001-2003")
  expect_true(is.na(b[16]))
})

test_that("pooled bin label uses the years actually pooled", {
  b <- trial_year_bins(c(2001L, 2003L, 2004L), c("a", "b", "c"))
  expect_equal(b, c("2001-2003", "2001-2003", "2004"))
})

test_that("trial_trend recovers the slope of a noiseless line and brackets it", {
  set.seed(1); y <- rep(1995:2020, each = 3); a <- 2 + 0.5 * (y - 1995) + stats::rnorm(length(y), 0, 0.1)
  tt <- trial_trend(y, a, B = 200)
  expect_equal(tt$slope, 0.5, tolerance = 0.02)
  expect_true(tt$slope_low < 0.5 && tt$slope_high > 0.5)
  expect_equal(range(tt$grid$year), c(1995, 2020))
  expect_true(all(tt$grid$lo <= tt$grid$fit & tt$grid$fit <= tt$grid$hi))
})

# ---- Task 6: sources in the same places (03m) ---------------------------------
site_toy <- sf::st_as_sf(data.frame(x = 33.8, y = -13.9), coords = c("x", "y"), crs = 4326)
ihs_toy  <- sf::st_as_sf(data.frame(x = c(33.8, 34.1), y = c(-14.05, -13.9), region = c("Central", "Central")),
                         coords = c("x", "y"), crs = 4326)
sites_toy <- site_toy

test_that("near_sites uses metres, not degrees", {
  expect_equal(near_sites(ihs_toy, site_toy, 20), c(TRUE, FALSE))   # about 17 km and 32 km
  expect_equal(near_sites(ihs_toy, site_toy, 40), c(TRUE, TRUE))
})

test_that("an absent source gives zero rows, not an error", {
  expect_equal(nrow(matched_rows(plots = ihs_toy, sites = sites_toy[0, ], km = 20)), 0L)
  expect_equal(near_sites(ihs_toy, sites_toy[0, ], 20), c(FALSE, FALSE))
  expect_equal(nrow(matched_rows(plots = ihs_toy, sites = sites_toy, km = 20)), 1L)
})

test_that("boot_median_ci: median inside its CI, cluster resampling widens it, seed repeats", {
  set.seed(1); x <- stats::rlnorm(400, 3, 0.5); cl <- rep(1:40, each = 10)
  a <- boot_median_ci(x, cl, B = 300, seed = 7); b <- boot_median_ci(x, cl, B = 300, seed = 7)
  expect_equal(a, b)
  expect_equal(unname(a[["median"]]), stats::median(x))
  expect_true(a[["low"]] <= a[["median"]] && a[["median"]] <= a[["high"]])
  expect_equal(names(a), c("median", "low", "high"))
  # a clustered sample (all plots of a cluster equal) has a wider CI than the same values drawn independently
  xc <- rep(stats::rlnorm(40, 3, 0.5), each = 10)
  w_cl <- boot_median_ci(xc, cl, B = 300, seed = 3); w_ind <- boot_median_ci(xc, seq_along(xc), B = 300, seed = 3)
  expect_true((w_cl[["high"]] - w_cl[["low"]]) > (w_ind[["high"]] - w_ind[["low"]]))
})

test_that("boot_median_ci handles weights, the geometric mean, a single cluster and empty input", {
  expect_equal(unname(boot_median_ci(c(1, 2, 10), 1:3, B = 50, seed = 1, w = c(1, 1, 5))[["median"]]), 10)
  g <- boot_median_ci(c(1, 100), 1:2, B = 50, seed = 1, stat = "gmean")
  expect_equal(names(g)[1], "gmean"); expect_equal(unname(g[["gmean"]]), 10)
  one <- boot_median_ci(c(1, 2, 3), c(1, 1, 1), B = 50, seed = 1)
  expect_true(is.na(one[["low"]]) && is.na(one[["high"]]) && one[["median"]] == 2)   # one cluster: no CI
  expect_true(all(is.na(boot_median_ci(numeric(0), numeric(0), B = 10, seed = 1))))
})

test_that("trial_tid ignores a per-plot trial_id and keeps one that groups plots", {
  # dataset A: trial_id is one value per plot, 2 locations x 1 season -> 2 trials
  a <- trial_tid("A", paste0("p", 1:6), rep(c("L1", "L2"), each = 3), NA, NA, 2018L)
  expect_equal(length(unique(a)), 2L); expect_true(all(attr(a, "rule") == "location"))
  # dataset B: trial_id groups plots (2 ids over 6 rows), one site per id -> trial_id kept, with the site
  b <- trial_tid("B", rep(c("t1", "t2"), each = 3), rep(c("x", "y"), each = 3), NA, NA, 2018L)
  expect_equal(length(unique(b)), 2L); expect_true(all(attr(b, "rule") == "trial_id")); expect_equal(c(b)[1], "B t1 x 2018")
  # no trial_id, no location: rounded coordinates; a different season is a different trial
  k <- trial_tid("C", NA_character_, NA_character_, c(-13, -13.0004, -13), c(34, 34, 34), c(2010L, 2010L, 2011L))
  expect_equal(c(k), c("C -13 34 2010", "C -13 34 2010", "C -13 34 2011")); expect_true(all(attr(k, "rule") == "coordinates"))
})

test_that("trial_tid splits one trial_id used at two sites into two trials", {
  s <- trial_tid("E", rep("t1", 4), c("farm A", "farm A", NA, NA), c(NA, NA, -13.1, -13.1), c(NA, NA, 34.2, 34.2), 2010L)
  expect_equal(length(unique(s)), 2L); expect_equal(c(s)[c(1, 3)], c("E t1 farm A 2010", "E t1 -13.1 34.2 2010"))
})

test_that("trial_tid splits a trial whose plots are partly on farm and partly on station", {
  m <- trial_tid("D", NA_character_, rep("51", 4), NA, NA, 2010L, setting = c(TRUE, TRUE, FALSE, NA))
  expect_equal(c(m), c("D 51 2010 on-farm", "D 51 2010 on-farm", "D 51 2010 on-station", "D 51 2010 setting unknown"))
  expect_equal(c(trial_tid("D", NA_character_, "51", NA, NA, 2010L)), "D 51 2010")   # without setting: as before
})

test_that("drop_orphan_near removes a nearby-IHS comparator whose source is not drawn in that panel", {
  f <- data.frame(region = c("Malawi", "Malawi", "Malawi", "South", "South"),
                  series = c("IHS all", "IHS near On-station trials", "IHS near On-farm trials", "IHS near On-station trials", "On-station trials"))
  out <- drop_orphan_near(f)
  expect_equal(out$series, c("IHS all", "IHS near On-station trials", "On-station trials"))
  expect_equal(out$region, c("Malawi", "South", "South"))
})
