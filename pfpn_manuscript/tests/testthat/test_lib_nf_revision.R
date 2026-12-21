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

# ---- Round 2, task 1: config overlay for a variant run (no ox-cart) --------------
test_that("load_cfg returns the base config without a variant", {
  base <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
  old <- Sys.getenv("PFPN_VARIANT"); on.exit(Sys.setenv(PFPN_VARIANT = old))
  Sys.setenv(PFPN_VARIANT = "")
  cfg <- load_cfg()
  expect_equal(attr(cfg, "variant"), "")
  attr(cfg, "variant") <- NULL
  expect_identical(cfg, base)
})

test_that("load_cfg('nooxcart') drops ox-carts, sets its sample count and moves every output path, nothing else", {
  base <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
  old <- Sys.getenv("PFPN_VARIANT"); on.exit(Sys.setenv(PFPN_VARIANT = old))
  Sys.setenv(PFPN_VARIANT = "nooxcart")
  cfg <- load_cfg()
  expect_equal(attr(cfg, "variant"), "nooxcart")
  expect_equal(cfg$harvest$main_sample_oxcart, "drop")
  for (k in c("tables", "figures", "interim"))
    expect_equal(cfg$paths[[k]], paste0("pfpn_manuscript/variants/nooxcart/", k))
  out_keys <- c("interim", "tables", "figures", "supplement", "report_figures", "decisions_out")
  for (k in out_keys) {
    expect_true(startsWith(cfg$paths[[k]], "pfpn_manuscript/variants/nooxcart/"))
    expect_false(identical(cfg$paths[[k]], base$paths[[k]]))
  }
  # base inputs of steps 01/01b stay at the base folders
  expect_equal(cfg$paths$interim_base, base$paths$interim)
  expect_equal(cfg$paths$tables_base, base$paths$tables)
  # every other key equal to the base
  expect_identical(cfg[setdiff(names(base), c("harvest", "paths"))], base[setdiff(names(base), c("harvest", "paths"))])
  ovk <- c("main_sample_oxcart", "l4_cross_section_plots")   # the ox-cart option and its expected sample size (task 8)
  expect_identical(cfg$harvest[!names(cfg$harvest) %in% ovk], base$harvest[!names(base$harvest) %in% ovk])
  expect_identical(cfg$paths[setdiff(names(base$paths), out_keys)], base$paths[setdiff(names(base$paths), out_keys)])
  expect_setequal(names(cfg), names(base))
  # the explicit argument wins over the environment variable
  expect_equal(attr(load_cfg(""), "variant"), "")
})

test_that("load_cfg stops on a missing variant file or an overlay key not in the base", {
  expect_error(load_cfg("no_such_variant"), "variant file not found")
  td <- tempfile(); dir.create(td)
  writeLines(c("harvest:", "  main_sample_oxcrat: drop"), file.path(td, "typo.yml"))
  expect_error(load_cfg("typo", variant_dir = td), "not in the base config")
  writeLines(c("paths:", "  tables: pfpn_manuscript/tables"), file.path(td, "same.yml"))
  expect_error(load_cfg("same", variant_dir = td), "same as the base")
})

test_that("bind_crop_cuts appends AIDI rows and labels the two surveys (round 2 task 2)", {
  u <- data.frame(source = c("EiA_2022_survey", "RHoMIS", "EiA_2022_survey"), yield = c(1, 2, 3))
  aidi <- data.frame(source = rep("AIDI_2024_survey", 2), yield = c(4, 5), yield_estimated = c(TRUE, FALSE))
  out <- bind_crop_cuts(u, aidi)
  expect_equal(nrow(out), 5)
  expect_equal(out$survey, c("EiA 2022/23", NA, "EiA 2022/23", "AIDI 2023/24", "AIDI 2023/24"))
  expect_true(all(out$source[!is.na(out$survey)] %in% CROP_CUT_SOURCES))
  expect_error(bind_crop_cuts(out, aidi))                      # AIDI already bound: refused
  expect_error(bind_crop_cuts(u, aidi[0, ]))                   # empty AIDI file: refused
})

# ---- round 2 task 4: spatial random-forest trend helpers ------------------------------------------------------
test_that("spatial_blocks gives one block per location and k blocks", {
  set.seed(1)
  X <- rep(c(0, 1, 10, 11, 50, 51), each = 3); Y <- rep(c(0, 0, 0, 1, 5, 5), each = 3)
  b <- spatial_blocks(X, Y, k = 3)
  expect_length(b, length(X))
  expect_equal(length(unique(b)), 3)
  expect_equal(length(unique(paste(X, Y, b))), length(unique(paste(X, Y))))   # a location never spans two blocks
  expect_equal(b[X == 0][1], b[X == 1][1])                                     # near locations together
  expect_error(spatial_blocks(c(1, 2), c(1, 2), k = 3), "fewer than")
  expect_error(spatial_blocks(c(1, NA), c(1, 2), k = 1), "missing coordinates")
})

test_that("block_boot_rows draws whole blocks with replacement", {
  set.seed(2)
  block <- rep(1:4, times = c(2, 3, 4, 5))
  for (r in 1:20) {
    i <- block_boot_rows(block)
    tb <- table(block[i]); sz <- table(block)
    expect_true(all(tb %% sz[names(tb)] == 0))                 # each drawn block taken whole (possibly twice)
    expect_equal(sum(tb / sz[names(tb)]), 4)                   # four block draws
  }
})

test_that("year_trend recovers a known log-linear slope and uses weights within years", {
  yrs <- rep(c(2010, 2013, 2016, 2019, 2024), each = 4)
  v <- -0.02 * (yrs - 2015)
  tr <- year_trend(v, yrs)
  expect_equal(tr$slope, -0.02)
  expect_equal(tr$pct, 100 * (exp(-0.02) - 1))
  v2 <- c(0, 1); y2 <- c(2010, 2010); w2 <- c(3, 1)
  v2 <- c(v2, 0); y2 <- c(y2, 2011); w2 <- c(w2, 1)
  expect_equal(year_trend(v2, y2, w2)$by_year$mean, c(0.25, 0))
  expect_error(year_trend(1:3, rep(2010, 3)), "fewer than two")
})

test_that("pred_ratio_trend is the slope of the log mean predicted value", {
  years <- c(2010, 2013, 2016)
  pred <- cbind(log(c(10, 20)), log(c(11, 22)), log(c(12, 24)))
  tr <- pred_ratio_trend(pred, years)
  expect_equal(tr$by_year$log_mean, log(c(15, 16.5, 18)))
  slope <- unname(stats::coef(stats::lm(log(c(15, 16.5, 18)) ~ years))[2])
  expect_equal(tr$slope, slope)
})

test_that("strat_year_sample draws the same number of rows in every year (fix round 1, m2)", {
  set.seed(3)
  yr <- rep(c(2010, 2013, 2016), times = c(100, 40, 5))
  i <- strat_year_sample(yr, 60)
  expect_equal(as.integer(table(yr[i])), c(20L, 20L, 5L))   # 2016 has only 5: all taken
  expect_false(anyDuplicated(i) > 0)
  expect_error(strat_year_sample(yr, 2), "smaller than")
})

# ---- round 2 task 5: spatial random-forest AE-N (03p) ------------------------------------------------------
test_that("rf_ae_sample keeps N from 0 to n_max (not only L4), drops and counts the rest per wave", {
  cs <- data.frame(source = "s", hhid = as.character(1:7), plot_id = "1", wave = c(2010, 2010, 2010, 2010, 2013, 2013, 2013),
                   sole = c(TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, TRUE), yield = c(1000, 1500, 900, 2000, 800, 1200, 1100),
                   area_ha = c(0.5, 0.4, 0.3, 0.2, 0.6, 0.5, 0.4), N_kg = c(0, 2, 40, 100, 5, 10, 30),
                   N_rate = c(NA, 5, 133, 500, NA, 20, 75), L4 = c(FALSE, FALSE, TRUE, FALSE, FALSE, FALSE, TRUE),
                   OM_used = c(NA, TRUE, FALSE, FALSE, TRUE, FALSE, NA), hybrid = c(TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE))
  covs <- data.frame(source = "s", hhid = as.character(1:7), plot_id = "1", seed = c(NA, "OPV", "hybrid", "local", NA, "local", NA))
  s <- rf_ae_sample(cs, covs, n_max = 300)
  expect_equal(s$hhid, c("1", "2", "3", "7"))          # 4: N rate 500 > 300; 5: fertilised, N rate unknown; 6: not sole
  expect_equal(s$N, c(0, 5, 133, 75))                  # plot 2 (5 kg N/ha, below the L4 window) is kept
  expect_equal(as.character(s$seed), c("hybrid", "OPV", "hybrid", "local"))   # unmatched seed: hybrid flag, else local
  expect_equal(s$OM_used, c(FALSE, TRUE, FALSE, FALSE))
  expect_equal(s$log_area, log(c(0.5, 0.4, 0.3, 0.4)))
  dr <- attr(s, "dropped")
  expect_equal(sum(dr$plots), 2)
  expect_equal(dr$reason[dr$wave == "2010"], "N rate above 300 kg/ha")
  expect_equal(dr$reason[dr$wave == "2013"], "fertilised, N rate unknown")
  cs$N_kg[1] <- NA                                     # N use unknown: out and counted, never taken as 0
  s2 <- rf_ae_sample(cs, covs, n_max = 300)
  expect_equal(s2$hhid, c("2", "3", "7"))
  expect_true("N use unknown" %in% attr(s2, "dropped")$reason)
})

test_that("rf_plot_ae is (prediction at own N - prediction at N = 0) / N, NA at N = 0", {
  x <- data.frame(N = c(0, 50, 100), z = c(1, 2, 3))
  pred <- function(d) 1000 + 10 * d$N + 100 * d$z - 0.02 * d$N^2
  ae <- rf_plot_ae(pred, x)
  expect_true(is.na(ae[1]))
  expect_equal(ae[2:3], c((10 * 50 - 0.02 * 2500) / 50, (10 * 100 - 0.02 * 1e4) / 100))   # z cancels
  expect_equal(rf_plot_ae(pred, x[1, ]), NA_real_)
  expect_error(rf_plot_ae(pred, data.frame(N = c(NA, 1))))
})

test_that("wave_mean_ae averages fertilised plots per wave and pooled", {
  m <- wave_mean_ae(c(NA, 10, 20, NA, 5), c(2010, 2010, 2010, 2013, 2013))
  expect_equal(m$wave, c("2010", "2013", "pooled"))
  expect_equal(m$estimate, c(15, 5, 35 / 3))
  expect_equal(m$n, c(2, 1, 3))
})

test_that("smear_factor is the mean of exp(residuals) and recovers a lognormal mean", {
  expect_equal(smear_factor(log(c(2, 4)), log(c(1, 2))), 2)
  set.seed(1); e <- stats::rnorm(1e5, 0, 0.5)
  expect_equal(smear_factor(e, rep(0, length(e))), exp(0.5^2 / 2), tolerance = 0.01)
  expect_equal(smear_factor(c(0, NA), c(0, 1)), 1)
})

# ---- round 2 task 6: 2050 curves, exponential vs forest (03q) and binned SHAP (03p) -----------------------
test_that("scenarios_2050_cells builds now / 2050 x El Nino, 2050 El Nino CV = the cell's quantile of observed CV", {
  cells <- data.frame(cell = rep(c(1L, 2L), each = 5), season = rep(c(2010, 2013, 2016, 2019, 2024), 2),
                      el_nino = rep(c(FALSE, FALSE, TRUE, FALSE, TRUE), 2),
                      rain_JFM = c(500, 600, 300, 700, 400, 800, 900, 500, 1000, 600),
                      dekcv_JFM = c(0.5, 0.6, 0.9, 0.4, 0.8, 0.3, 0.2, 0.7, 0.4, 0.5))
  cells$rain_JFM_2050 <- cells$rain_JFM * 1.1; cells$dekcv_JFM_2050 <- cells$dekcv_JFM * 0.9
  s <- scenarios_2050_cells(cells, 0.9)
  expect_equal(nrow(s), 8)
  expect_setequal(unique(s$scenario), c("now, no El Nino", "now, El Nino", "2050, no El Nino", "2050, El Nino"))
  g <- function(cl, sc, v) s[[v]][s$cell == cl & s$scenario == sc]
  expect_equal(g(1, "now, no El Nino", "rain_JFM"), 600)                     # mean of 2010, 2013, 2019
  expect_equal(g(1, "now, El Nino", "dekcv_JFM"), 0.85)                      # mean of 2016, 2024
  expect_equal(g(1, "2050, El Nino", "rain_JFM"), 350 * 1.1)                 # 2050 rain of the El Nino group
  expect_equal(g(1, "2050, no El Nino", "dekcv_JFM"), 0.5 * 0.9)             # 2050 CV of the non-El Nino group
  expect_equal(g(1, "2050, El Nino", "dekcv_JFM"), unname(stats::quantile(c(0.5, 0.6, 0.9, 0.4, 0.8), 0.9)))   # 0.86, all 5 seasons
  expect_equal(g(2, "2050, El Nino", "dekcv_JFM"), unname(stats::quantile(c(0.3, 0.2, 0.7, 0.4, 0.5), 0.9)))
  expect_equal(g(1, "2050, El Nino", "seasons"), 5)
  expect_equal(g(1, "now, El Nino", "seasons"), 2)
  expect_equal(scenarios_2050_cells(cells, 1)$dekcv_JFM[s$cell == 1 & s$scenario == "2050, El Nino"], 0.9)   # max
  expect_error(scenarios_2050_cells(cells, 1.5))
  expect_error(scenarios_2050_cells(cells[cells$el_nino, ], 0.9), "lack El Nino")
  expect_error(scenarios_2050_cells(cells[, -1], 0.9), "missing columns")
})

test_that("shap_bins puts N = 0 in its own bin, then (0, w], (w, 2w] ..., per wave and pooled", {
  sh <- data.frame(wave = c(2010, 2010, 2010, 2010, 2013, 2013), N = c(0, 0, 5, 10, 10.5, 25), shap_N = c(-10, -20, 1, 3, 5, 7))
  b <- shap_bins(sh, 10)
  expect_equal(b$wave, c("2010", "2010", "2013", "2013", "pooled", "pooled", "pooled", "pooled"))
  expect_equal(b$N_low[b$wave == "2010"], c(0, 0)); expect_equal(b$N_high[b$wave == "2010"], c(0, 10))
  expect_equal(b$n[b$wave == "2010"], c(2, 2))
  expect_equal(b$shap_mean[b$wave == "2010"], c(-15, 2))
  p <- b[b$wave == "pooled", ]
  expect_equal(p$N_high, c(0, 10, 20, 30)); expect_equal(p$n, c(2, 2, 1, 1))
  expect_equal(p$shap_q95[1], unname(stats::quantile(c(-10, -20), .95)))
  expect_false(any(c("hhid", "plot_id", "X", "Y", "lat", "lon") %in% names(b)))
  expect_error(shap_bins(transform(sh, N = -1), 10))
})

test_that("shap_bins blanks the 5% / 95% quantiles of bins with fewer than min_n plots (mean and n kept)", {
  sh <- data.frame(wave = 2010, N = c(rep(0, 5), 5, 15, 15, 15, 15), shap_N = c(-5, -4, -3, -2, -1, 1, 2, 3, 4, 5))
  b <- shap_bins(sh, 10, min_n = 5)
  w <- b[b$wave == "2010", ]
  expect_equal(w$n, c(5, 1, 4))
  expect_equal(w$shap_q05[1], unname(stats::quantile(-5:-1, .05)))          # n = 5: kept
  expect_true(all(is.na(w$shap_q05[2:3])) && all(is.na(w$shap_q95[2:3])))   # n = 1 and n = 4: blank
  expect_equal(w$shap_mean, c(-3, 1, 3.5))                                   # means always kept
  expect_equal(sum(!is.na(shap_bins(sh, 10, min_n = 1)$shap_q05)), nrow(b))  # min_n = 1: nothing blanked
  expect_error(shap_bins(sh, 10, min_n = 0))
})

test_that("panel_plot_key links a plot across waves only when its case-plot pair is one household's in every wave", {
  d <- data.frame(case = c("c1", "c1", "c1", "c1", "c2", "c2", "c3"),
                  hhid = c("h1", "h1b", "h1c", "h1d", "h2", "h2x", "h3"),
                  plot = c("P1", "P1", "P1", "P2", "P1", "P1", "P1"),
                  wave = c(2016, 2019, 2019, 2019, 2016, 2024, 2016))
  k <- panel_plot_key(d$case, d$hhid, d$plot, d$wave)
  expect_equal(k[5], k[6])                       # c2 P1: one household in 2016 and one in 2024 -> one plot
  expect_false(k[2] == k[3])                     # c1 P1 in 2019 held by two split households: two plots
  expect_false(k[1] %in% k[2:3])                 # ... and neither is linked to 2016 (cannot tell which continues it)
  expect_equal(length(unique(k)), 6)
  expect_false(any(duplicated(paste(k, d$wave))))   # never two records of one wave on one key
  expect_error(panel_plot_key(d$case, d$hhid, d$plot, d$wave[-1]))
  expect_error(panel_plot_key(c(NA, d$case[-1]), d$hhid, d$plot, d$wave))
})

# ---- round 2 task 8: variant-aware sample check, ox-cart labels, variant tag on error rows ----------------------------
test_that("check_l4_cross_section passes the config count and stops loudly on any other, naming the variant", {
  old <- Sys.getenv("PFPN_VARIANT"); on.exit(Sys.setenv(PFPN_VARIANT = old))
  main <- load_cfg(""); vari <- load_cfg("nooxcart")
  expect_equal(main$harvest$l4_cross_section_plots, 11646)
  expect_equal(vari$harvest$l4_cross_section_plots, 9918)
  expect_true(check_l4_cross_section(11646, main, "03i"))
  expect_true(check_l4_cross_section(9918, vari, "03i"))
  expect_error(check_l4_cross_section(9918, main, "03i"), "03i: 9918 L4 cross-section plots, expected 11646 \\(main")
  expect_error(check_l4_cross_section(11646, vari, "04g"), "expected 9918 \\(variant 'nooxcart'")
  bad <- main; bad$harvest$l4_cross_section_plots <- NULL
  expect_error(check_l4_cross_section(11646, bad, "03i"), "config key missing: harvest\\$l4_cross_section_plots")
})
test_that("oxcart_label follows harvest$main_sample_oxcart (no '200 kg' once ox-carts are dropped)", {
  main <- load_cfg(""); vari <- load_cfg("nooxcart")
  expect_equal(oxcart_label(main), "unshelled ox-cart = 200 kg grain per cart")
  expect_equal(oxcart_label(main, short = TRUE), "200 kg per ox-cart")
  expect_equal(oxcart_label(vari), "unshelled ox-cart harvests dropped")
  expect_equal(oxcart_label(vari, short = TRUE), "ox-cart harvests dropped")
  expect_false(grepl("200", oxcart_label(vari)))
  wb <- main; wb$harvest$main_sample_oxcart <- "wb_factor"
  expect_match(oxcart_label(wb), "World Bank")
  wb$harvest$main_sample_oxcart <- "typo"
  expect_error(oxcart_label(wb), "unknown harvest\\$main_sample_oxcart")
})
test_that("tag_variant_errors tags only the rows written after the offset, once, and keeps older rows byte for byte", {
  f <- tempfile(fileext = ".csv")
  utils::write.table(data.frame(time = "t0", skill = "s", step = "a", unit = "u", file = "03_analyses.R", error = "old, \"quoted\""),
                     f, sep = ",", row.names = FALSE)
  off <- file.size(f); head_bytes <- readBin(f, "raw", off)
  expect_equal(tag_variant_errors(f, off, "nooxcart"), 0L)            # nothing new: nothing changed
  expect_identical(readBin(f, "raw", file.size(f)), head_bytes)
  rows <- data.frame(time = c("t1", "t2", "t3"), skill = "s", step = "b", unit = c("u1", "u2", "u3"),
                     file = c("03i_review_23h.R", "03p_rf_ae.R [nooxcart]", ""), error = c("multi\nline, msg", "x", "y"))
  utils::write.table(rows, f, sep = ",", row.names = FALSE, col.names = FALSE, append = TRUE)
  expect_equal(tag_variant_errors(f, off, "nooxcart"), 3L)
  expect_identical(readBin(f, "raw", off), head_bytes)                   # older rows untouched
  x <- utils::read.csv(f, colClasses = "character")
  expect_equal(x$file, c("03_analyses.R", "03i_review_23h.R [nooxcart]", "03p_rf_ae.R [nooxcart]", "[nooxcart]"))
  expect_equal(x$error[2], "multi\nline, msg")
  expect_equal(nrow(x), 4)
  expect_equal(tag_variant_errors(f, file.size(f), "nooxcart"), 0L)
  expect_equal(tag_variant_errors(tempfile(), 0, "nooxcart"), 0L)      # no error file yet
})
test_that("tag_variant_errors warns and leaves rows alone when they do not have the six columns", {
  f <- tempfile(fileext = ".csv"); writeLines("time,skill,step,unit,file,error", f); off <- file.size(f)
  cat("a,b,c\n", file = f, append = TRUE); before <- readLines(f)
  expect_warning(n <- tag_variant_errors(f, off, "nooxcart"), "not tagged")
  expect_equal(n, 0L); expect_identical(readLines(f), before)
})
# ---- round 3 task 2: yield-model choice with out-of-fold bias (03f) ----------------------------------------------
rc_toy <- function(n_per = 30, k = 4) {
  set.seed(7)
  d <- data.frame(block = rep(seq_len(k), each = n_per), N = rep(c(0, 0, 40, 80, 120), length.out = n_per * k))
  d$yield <- 1000 + 10 * d$N + 50 * d$block + stats::rnorm(nrow(d), 0, 100)
  d$wave <- rep(c(2010, 2019), length.out = nrow(d)); d$region <- rep(c("North", "South"), each = nrow(d) / 2)
  d
}
test_that("cv_oof gives one prediction per plot x model, each from a model not trained on the plot's block", {
  d <- rc_toy()
  fit_fun <- function(id, dat) list(blocks = unique(dat$block), m = stats::lm(yield ~ N, dat))
  pred_fun <- function(id, m, nd) {
    if (any(nd$block %in% m$blocks)) stop("leak: test block in the training data")
    stats::predict(m$m, nd) + if (id == "B") 1 else 0
  }
  r <- cv_oof(d, c("A", "B"), fit_fun, pred_fun, on_error = function(id, b, msg) stop(msg))
  expect_equal(nrow(r$oof), nrow(d) * 2)
  expect_false(anyDuplicated(r$oof[, c("row", "model")]) > 0)
  expect_equal(r$oof$block, d$block[r$oof$row])
  expect_false(anyNA(r$oof$pred))
  expect_equal(nrow(r$cv), 4 * 2)
  # out-of-fold, not in-sample: the prediction of block 1 equals an lm fitted on blocks 2-4 only
  m_out <- stats::lm(yield ~ N, d[d$block != 1, ])
  a1 <- r$oof[r$oof$model == "A" & r$oof$block == 1, ]
  expect_equal(a1$pred, unname(stats::predict(m_out, d[a1$row, ])))
})
test_that("cv_oof records a failed fit as NA for that block and reports it, without dropping rows", {
  d <- rc_toy(); seen <- character(0)
  fit_fun <- function(id, dat) { if (id == "bad" && !2 %in% dat$block) stop("no convergence"); stats::lm(yield ~ N, dat) }
  r <- cv_oof(d, c("ok", "bad"), fit_fun, function(id, m, nd) stats::predict(m, nd),
              on_error = function(id, b, msg) seen <<- c(seen, paste(id, b, msg)))
  expect_equal(seen, "bad 2 no convergence")
  expect_equal(nrow(r$oof), nrow(d) * 2)
  expect_true(all(is.na(r$oof$pred[r$oof$model == "bad" & r$oof$block == 2])))
  expect_true(is.na(r$cv$rmse[r$cv$model == "bad" & r$cv$block == 2]))
  expect_equal(sum(is.na(r$cv$rmse)), 1)
  expect_error(cv_oof(transform(d, block = NA), "ok", fit_fun, function(id, m, nd) 1), "without a block")
})
test_that("bias_stats: over-prediction gives a positive bias; weights and missing predictions are handled", {
  b <- bias_stats(obs = c(1000, 2000), pred = c(1100, 2300))
  expect_equal(b$bias, 200); expect_equal(b$mean_obs, 1500); expect_equal(b$bias_pct, 100 * 200 / 1500)
  expect_equal(b$rmse, sqrt((100^2 + 300^2) / 2))
  expect_lt(bias_stats(c(1000, 2000), c(900, 1900))$bias, 0)
  w <- bias_stats(c(1000, 2000), c(1100, 2300), w = c(3, 1))
  expect_equal(w$bias, (3 * 100 + 300) / 4); expect_equal(w$ess, 16 / 10)
  m <- bias_stats(c(1000, 2000, 3000), c(1100, NA, 3100))
  expect_equal(m$n, 2); expect_equal(m$n_no_pred, 1); expect_equal(m$bias, 100)
})
test_that("oof_bias_table: models x (pooled, waves, regions) x three targets, 0N reweighting uses w0", {
  d <- rc_toy(n_per = 10, k = 2)
  oof <- rbind(data.frame(row = seq_len(nrow(d)), block = d$block, model = "A", pred = d$yield + 100),
               data.frame(row = seq_len(nrow(d)), block = d$block, model = "B", pred = d$yield - 50))
  w0 <- ifelse(d$N == 0 & d$region == "North", 3, 1)
  tb <- oof_bias_table(oof, d, w0)
  expect_equal(nrow(tb), 2 * (1 + 2 + 2) * 3)
  expect_setequal(unique(tb$target), c("0N plots", "0N plots reweighted to fertilised", "fertilised plots at observed N"))
  expect_true(all(abs(tb$bias[tb$model == "A"] - 100) < 1e-9))
  expect_true(all(abs(tb$bias[tb$model == "B"] + 50) < 1e-9))
  p0 <- tb[tb$model == "A" & tb$group == "pooled", ]
  expect_equal(p0$n[p0$target == "0N plots"], sum(d$N == 0))
  expect_equal(p0$n[p0$target == "fertilised plots at observed N"], sum(d$N > 0))
  expect_lt(p0$ess[p0$target == "0N plots reweighted to fertilised"], sum(d$N == 0))   # unequal weights
  expect_error(oof_bias_table(rbind(oof, data.frame(row = 999, block = 1, model = "A", pred = 1)), d, w0), "without a plot")
})
test_that("pick_model: lowest RMSE wins; ties within tol go to the smallest |bias at 0N|; failed models excluded", {
  ch <- data.frame(model = c("M1", "M2", "M3", "M5", "M6"), rmse = c(990, 1000, 1005, 1008, 1030), failed_blocks = 0)
  b0 <- data.frame(model = ch$model, bias0 = c(0, 150, -20, 80, 5), bias0_pct = 0)
  r <- pick_model(ch, b0, candidates = c("M2", "M3", "M5", "M6"), tol = 0.01)
  expect_equal(r$pick, "M3")                                 # M2, M3, M5 tied (<= 1010); M3 has the smallest |bias|
  expect_equal(r$table$tie[match(c("M1", "M2", "M3", "M5", "M6"), r$table$model)], c(FALSE, TRUE, TRUE, TRUE, FALSE))
  expect_match(r$table$rule[r$table$model == "M1"], "not a candidate")
  expect_match(r$table$rule[r$table$model == "M6"], "more than 1%")
  expect_match(r$table$rule[r$table$model == "M3"], "smallest")
  expect_equal(sum(r$table$chosen), 1)
  expect_equal(r$table$rmse_vs_best_pct[r$table$model == "M1"], 0)
  # no tie: the lowest RMSE wins whatever its bias
  r2 <- pick_model(ch, b0, candidates = c("M2", "M3", "M5", "M6"), tol = 0.001)
  expect_equal(r2$pick, "M2"); expect_match(r2$table$rule[r2$table$model == "M2"], "no tie")
  # a model with a failed block cannot win, even with the lowest RMSE
  ch3 <- ch; ch3$failed_blocks[ch3$model == "M2"] <- 1; ch3$rmse[ch3$model == "M2"] <- 900
  r3 <- pick_model(ch3, b0, candidates = c("M2", "M3", "M5", "M6"))
  expect_false(r3$pick == "M2"); expect_match(r3$table$rule[r3$table$model == "M2"], "failed")
  expect_error(pick_model(transform(ch, failed_blocks = 1), b0, candidates = "M2"), "no candidate")
})
test_that("rc_gam_formula writes the k values of the config into M6", {
  f <- rc_gam_formula(list(k_N = 5, k_R = 5, k_xy = 100))
  expect_match(paste(deparse(f), collapse = ""), "s(Xe, Ye, k = 100)", fixed = TRUE)
  expect_match(paste(deparse(rc_gam_formula(list(k_N = 4, k_R = 3, k_xy = 50), "log(yield)")), collapse = ""), "^log\\(yield\\) ~ s\\(N, k = 4\\)")
  expect_true(all(c("M1", "M6") %in% names(RC_LABELS)))
  expect_error(rc_fit("M9", data.frame(), yield ~ N, list()), "unknown model id")
})
test_that("rc_fit / rc_predict: M1 and M6 fit and predict one value per plot", {
  set.seed(3); n <- 300
  d <- data.frame(N = sample(c(0, 30, 60, 90), n, TRUE), R = stats::runif(n, 5, 9), CV = stats::runif(n, .3, .8),
                  seed_OPV = stats::rbinom(n, 1, .3), seed_hybrid = stats::rbinom(n, 1, .4), OM_used = stats::rbinom(n, 1, .2),
                  log_area = stats::rnorm(n, -1, .5), t = sample(c(-.7, 0, .7), n, TRUE), Xe = stats::runif(n, 0, 300),
                  Ye = stats::runif(n, 0, 600), region = factor(sample(c("N", "C", "S"), n, TRUE)))
  d$N2 <- d$N^2 / 100; d$R2 <- d$R^2; d$NR <- d$N * d$R / 100; d$NCV <- d$N * d$CV / 100
  d$yield <- 800 + 15 * d$N - 0.06 * d$N^2 + 50 * d$R + d$Xe + stats::rnorm(n, 0, 200)
  cfg <- list(response = list(gam = list(k_N = 4, k_R = 4, k_xy = 20)))
  f <- yield ~ N + N2 + R + R2 + CV + NR + NCV + seed_OPV + seed_hybrid + OM_used + log_area + t
  m6 <- rc_fit("M6", d, f, cfg); m1 <- rc_fit("M1", d, f, cfg)
  p6 <- rc_predict("M6", m6, d[1:7, ]); p1 <- rc_predict("M1", m1, d[1:7, ])
  expect_length(p6, 7); expect_length(p1, 7); expect_false(anyNA(c(p6, p1)))
  d0 <- d[1:7, ]; d0$N <- 0
  expect_true(all(rc_predict("M6", m6, d[1:7, ])[d$N[1:7] > 0] > rc_predict("M6", m6, d0)[d$N[1:7] > 0]))  # N raises yield
})
test_that("tie_break_target switch: tie_bias reads the pooled bias of the chosen target, and the pick follows it", {
  rc6 <- expand.grid(model = c("M2", "M6"), group = c("pooled", "wave"), target = unname(RC_TIE_TARGETS), stringsAsFactors = FALSE)
  rc6$bias <- 0; rc6$bias_pct <- 0
  set_b <- function(m, tg, b) rc6$bias[rc6$model == m & rc6$group == "pooled" & rc6$target == RC_TIE_TARGETS[[tg]]] <<- b
  set_b("M2", "0N", -87); set_b("M6", "0N", 20)
  set_b("M2", "0N_reweighted", -33); set_b("M6", "0N_reweighted", 111)
  set_b("M2", "fertilised", -3); set_b("M6", "fertilised", 57)
  rc6$bias[rc6$group == "wave"] <- 999                                  # group rows are never used
  ch <- data.frame(model = c("M2", "M6"), rmse = c(1011.6, 1010.3), failed_blocks = 0)
  expect_equal(tie_bias(rc6, "0N")$bias0[tie_bias(rc6, "0N")$model == "M6"], 20)
  expect_equal(pick_model(ch, tie_bias(rc6, "0N"), candidates = c("M2", "M6"))$pick, "M6")
  expect_equal(pick_model(ch, tie_bias(rc6, "0N_reweighted"), candidates = c("M2", "M6"))$pick, "M2")
  expect_equal(pick_model(ch, tie_bias(rc6, "fertilised"), candidates = c("M2", "M6"))$pick, "M2")
  r <- pick_model(ch, tie_bias(rc6, "fertilised"), candidates = c("M2", "M6"), what = "bias on fertilised plots")
  expect_match(r$table$rule[r$table$chosen], "bias on fertilised plots", fixed = TRUE)
  expect_error(tie_bias(rc6, "0n"), "tie_break_target must be one of")
  expect_error(tie_bias(rc6, c("0N", "fertilised")), "tie_break_target must be one of")
})
test_that("oof_bias_table names the weights: pooled ebal for the reweighted target, none otherwise", {
  d <- rc_toy(n_per = 10, k = 2)
  oof <- data.frame(row = seq_len(nrow(d)), block = d$block, model = "A", pred = d$yield)
  tb <- oof_bias_table(oof, d, rep(1, nrow(d)))
  expect_true(all(tb$weights[tb$target == "0N plots reweighted to fertilised"] == "pooled ebal"))
  expect_true(all(tb$weights[tb$target != "0N plots reweighted to fertilised"] == "none"))
})
test_that("gam_draws: nrow(nd) x nsim draws centred on the GAM prediction; gam_coef_table has parametric and smooth rows", {
  set.seed(11); n <- 400
  d <- data.frame(N = stats::runif(n, 0, 120), Xe = stats::runif(n, 0, 100), Ye = stats::runif(n, 0, 100), OM = stats::rbinom(n, 1, .3))
  d$yield <- 1000 + 20 * d$N - 0.08 * d$N^2 + 3 * d$Xe + 150 * d$OM + stats::rnorm(n, 0, 150)
  m <- mgcv::gam(yield ~ s(N, k = 5) + OM + s(Xe, Ye, k = 20), data = d, method = "REML")
  nd <- data.frame(N = c(0, 60, 120), Xe = 50, Ye = 50, OM = 0)
  set.seed(1); S <- gam_draws(m, nd, 2000)
  expect_equal(dim(S), c(3L, 2000L))
  expect_equal(unname(rowMeans(S)), as.numeric(mgcv::predict.gam(m, nd)), tolerance = 0.01)
  expect_true(all(apply(S, 1, stats::sd) > 0))
  expect_gt(mean(S[2, ] - S[1, ]), 0)                                    # yield rises with N
  co <- gam_coef_table(m)
  expect_setequal(co$type, c("parametric", "smooth"))
  expect_equal(co$term[co$type == "smooth"], c("s(N)", "s(Xe,Ye)"))
  expect_true(all(!is.na(co$edf[co$type == "smooth"])) && all(!is.na(co$std.error[co$type == "parametric"])))
  pa <- co[co$type == "parametric", ]
  expect_true(all(pa$conf.low < pa$estimate & pa$estimate < pa$conf.high))
})
test_that("pick_curve_model: round 2 rule (lowest RMSE; within tol -> lower complexity), failed models excluded", {
  ch <- data.frame(model = c("M1", "M2", "M3", "M4", "M5", "M6"),
                   rmse = c(1008.63, 1011.58, 1013.96, 1011.61, 1008.06, 1010.33), failed_blocks = 0)
  expect_equal(pick_curve_model(ch, c("M3", "M4", "M5")), "M3")          # the round 2 curve model
  expect_equal(pick_curve_model(ch, c("M3", "M4", "M5"), tol = 0.001), "M5")
  expect_equal(pick_curve_model(ch, c("M5", "M6")), "M5")
  ch$failed_blocks[ch$model == "M3"] <- 1
  expect_equal(pick_curve_model(ch, c("M3", "M4", "M5")), "M4")
  expect_error(pick_curve_model(ch, "M9"), "unknown candidates")
  expect_error(pick_curve_model(transform(ch, failed_blocks = 1), "M3"), "no curve candidate")
})

# ---- round 3 task 3: model-based AE-N (03r): spatial-model counterfactual and causal forest ----------------------------
# Synthetic 03f-like sample with a KNOWN straight-line N response: yield = 1500 + 15 N + 300 R + 100 hybrid + noise, so
# the true AE-N is 15 kg/kg on every fertilised plot; N is higher where rain is higher (confounded through R).
ma_synth <- function(n = 800, seed = 7) {
  set.seed(seed)
  d <- data.frame(wave = sample(c(2010, 2013, 2016, 2019, 2024), n, replace = TRUE), X = stats::runif(n, 0, 300), Y = stats::runif(n, 0, 600))
  d$Xe <- d$X + stats::rnorm(n, 0, 5); d$Ye <- d$Y + stats::rnorm(n, 0, 5)
  d$R <- stats::runif(n, 3, 9); d$CV <- stats::runif(n, 0.3, 1)
  d$N <- ifelse(stats::runif(n) < 0.3, 0, pmin(300, pmax(10, 20 * d$R + stats::rnorm(n, 0, 30))))
  d$seed_OPV <- stats::rbinom(n, 1, 0.3); d$seed_hybrid <- (1 - d$seed_OPV) * stats::rbinom(n, 1, 0.5)
  d$OM_used <- stats::rbinom(n, 1, 0.2); d$log_area <- log(stats::runif(n, 0.1, 1)); d$t <- (d$wave - 2017) / 10
  d$region <- factor(ifelse(d$Y < 200, "South", ifelse(d$Y < 400, "Central", "North")))
  d$yield <- 1500 + 15 * d$N + 300 * d$R + 100 * d$seed_hybrid + stats::rnorm(n, 0, 200)
  d <- rc_set_n(d, d$N); d$R2 <- d$R^2
  d
}
ma_cfg <- list(seed = 1, climate = list(model = list(mesh_cutoff_km = 30)), response = list(gam = list(k_N = 5, k_R = 5, k_xy = 10)),
               weather_retest = list(rf_trees = 100, rf_min_node = 5))
ma_fml <- yield ~ N + N2 + R + R2 + CV + NR + NCV + seed_OPV + seed_hybrid + OM_used + log_area + t

test_that("rc_set_n sets N and every term built from it", {
  d <- data.frame(N = c(10, 50), R = c(5, 6), CV = c(0.5, 0.8))
  z <- rc_set_n(d, 0)
  expect_equal(z$N, c(0, 0)); expect_equal(z$N2, c(0, 0)); expect_equal(z$NR, c(0, 0)); expect_equal(z$NCV, c(0, 0))
  z <- rc_set_n(d, c(20, 30))
  expect_equal(z$N2, c(4, 9)); expect_equal(z$NR, c(20 * 5, 30 * 6) / 100); expect_equal(z$NCV, c(20 * 0.5, 30 * 0.8) / 100)
  expect_error(rc_set_n(d, 1:3), "3 values")
})

test_that("spatial-model counterfactual recovers a known AE-N (linear model and geo-additive model, with draws)", {
  d <- ma_synth()
  for (id in c("M1", "M6")) {
    m <- rc_fit(id, d, ma_fml, ma_cfg)
    ae <- rc_plot_ae(id, m, d)
    expect_true(all(is.na(ae[d$N == 0]))); expect_false(anyNA(ae[d$N > 0]))
    expect_equal(mean(ae, na.rm = TRUE), 15, tolerance = 1.5 / 15)
    set.seed(1)
    A <- rc_ae_draws(id, m, d, 200)
    expect_equal(dim(A), c(sum(d$N > 0), 200)); expect_equal(attr(A, "rows"), which(d$N > 0))
    ci <- wave_draw_ci(A, d$wave[d$N > 0])
    expect_equal(ci$wave, c("2010", "2013", "2016", "2019", "2024", "pooled"))
    pc <- ci[ci$wave == "pooled", ]
    expect_true(pc$ci_low < 15 && pc$ci_high > 15)
    expect_true(pc$ci_low < mean(ae, na.rm = TRUE) && pc$ci_high > mean(ae, na.rm = TRUE))
  }
  expect_error(rc_ae_draws("M5", NULL, d, 10), "rc_ae_boot")
  expect_error(rc_plot_ae("M1", NULL, transform(d, N = -1)), "negative")
})

test_that("sdmTMB draws (M4 on EA locations; same predict(nsim) branch as M2, M3) recover a known AE-N with paired draws", {
  skip_if_not_installed("sdmTMB")
  d <- ma_synth(400, seed = 3)
  d$yield <- d$yield + 400 * sin(d$X / 60) + 300 * cos(d$Y / 80)   # a smooth spatial surface, so the spatial field is identified
  cfg_s <- ma_cfg; cfg_s$climate$model$mesh_cutoff_km <- 40
  for (id in "M4") {                # M2 on these synthetic data has a non-positive-definite Hessian (no draws possible)
    m <- suppressWarnings(rc_fit(id, d, ma_fml, cfg_s))
    ae <- rc_plot_ae(id, m, d)
    expect_equal(mean(ae, na.rm = TRUE), 15, tolerance = 2 / 15)
    set.seed(1)
    A <- rc_ae_draws(id, m, d, 100)
    expect_equal(dim(A), c(sum(d$N > 0), 100))
    pc <- wave_draw_ci(A, d$wave[d$N > 0])
    pc <- pc[pc$wave == "pooled", ]
    expect_true(pc$ci_low < mean(ae, na.rm = TRUE) && pc$ci_high > mean(ae, na.rm = TRUE))
  }
})

test_that("rc_ae_boot refits on block draws, recovers the AE and reports failed refits", {
  d <- ma_synth(400)
  set.seed(2); block <- spatial_blocks(d$Xe, d$Ye, 8)
  fails <- c()
  bt <- rc_ae_boot("M1", d, function(id, dat) rc_fit(id, dat, ma_fml, ma_cfg), block, B = 20, seed = 5,
                   on_error = function(b, msg) fails <<- c(fails, b))
  expect_equal(sort(unique(bt$refit)), 1:20)
  pooled <- bt$estimate[bt$wave == "pooled"]
  expect_equal(mean(pooled), 15, tolerance = 2 / 15)
  expect_length(fails, 0)
  fails <- c()                                            # count the failures of the second call only
  bad <- rc_ae_boot("M1", d, function(id, dat) if (nrow(dat) %% 2 == 0) stop("odd failure") else rc_fit(id, dat, ma_fml, ma_cfg), block, B = 6, seed = 5,
                    on_error = function(b, msg) fails <<- c(fails, b))
  expect_true(length(fails) > 0)
  expect_equal(length(unique(bad$refit)) + length(fails), 6)
})

test_that("causal forest recovers a known average partial effect on fertilised plots (grf)", {
  skip_if_not_installed("grf")
  d <- ma_synth(2000, seed = 11)
  dc <- data.frame(rain_JFM = d$R * 100, dekcv_JFM = d$CV, seed = 1L + d$seed_OPV + 2L * d$seed_hybrid, OM_used = d$OM_used,
                   log_area = d$log_area, year = d$wave, X = d$X, Y = d$Y)
  x <- cf_covariates(dc)
  expect_equal(colnames(x), c("R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "year", "X", "Y"))
  expect_equal(unname(x[, "seed_hybrid"]), as.numeric(d$seed_hybrid))
  cl <- as.integer(factor(round(d$X / 30)))               # spatial clusters, as EAs
  cf <- grf::causal_forest(x, Y = d$yield, W = d$N, clusters = cl, num.trees = 500, seed = 1)
  tb <- cf_ape_by_wave(cf, d$wave, d$N)
  expect_equal(tb$wave, c("2010", "2013", "2016", "2019", "2024", "pooled"))
  expect_equal(tb$plots[tb$wave == "pooled"], sum(d$N > 0))
  expect_equal(tb$estimate[tb$wave == "pooled"], 15, tolerance = 2 / 15)
  expect_true(all(tb$ci_low < tb$estimate & tb$ci_high > tb$estimate))
  expect_error(cf_covariates(transform(dc, seed = 0L)), "seed must be coded")
  expect_error(cf_covariates(dc[, -1]), "rain_JFM")
})

test_that("oof_bias_table: the reweighted 0N bias is the WEIGHTED mean of pred - obs (non-constant shift)", {
  d <- rc_toy(n_per = 10, k = 2)
  north0 <- d$N == 0 & d$region == "North"; south0 <- d$N == 0 & d$region == "South"
  oof <- data.frame(row = seq_len(nrow(d)), block = d$block, model = "A", pred = d$yield + ifelse(north0, 100, 0))
  w0 <- ifelse(north0, 3, 1)
  tb <- oof_bias_table(oof, d, w0)
  p0 <- tb[tb$group == "pooled", ]
  expect_equal(p0$bias[p0$target == "0N plots"], 100 * sum(north0) / (sum(north0) + sum(south0)))
  expect_equal(p0$bias[p0$target == "0N plots reweighted to fertilised"], 300 * sum(north0) / (3 * sum(north0) + sum(south0)))
  expect_gt(p0$bias[p0$target == "0N plots reweighted to fertilised"], p0$bias[p0$target == "0N plots"])
  expect_equal(p0$bias[p0$target == "fertilised plots at observed N"], 0)
})
test_that("pick_model: when the tie-break bias is missing for every tied model, the rule says so and tie_bias_ok is FALSE", {
  ch <- data.frame(model = c("M2", "M3", "M6"), rmse = c(1000, 1005, 1050), failed_blocks = 0)
  b0 <- data.frame(model = ch$model, bias0 = NA_real_, bias0_pct = NA_real_)
  r <- pick_model(ch, b0, candidates = ch$model, what = "bias at 0N reweighted to fertilised")
  expect_false(r$tie_bias_ok); expect_equal(r$pick, "M2")
  expect_match(r$table$rule[r$table$model == "M2"], "unavailable -> lowest RMSE")
  expect_false(grepl("smallest", paste(r$table$rule, collapse = " ")))
  expect_true(pick_model(ch, transform(b0, bias0 = c(5, -1, 0)), candidates = ch$model)$tie_bias_ok)
})
test_that("cv_cache_check: the CV cache is reused only for the same signature and the same plots in the same order", {
  rows <- data.frame(source = "s", hhid = c("h1", "h2", "h3", "h4"), plot_id = 1:4, yield = c(900, 1500, 2100, 800), N = c(0, 40, 80, 0))
  sig <- list(n = 4, yield_sum = sum(rows$yield), models = c("M1", "M6"), mesh_cutoff_km = 10, rf_trees = 500, seed = 1)
  cc <- list(sig = sig, cv = data.frame(), oof = data.frame(row = 1:4), rows = rows)
  expect_true(cv_cache_check(cc, sig, rows)$ok)
  expect_true(cv_cache_check(cc, sig, tibble::as_tibble(rows))$ok)          # same content as a tibble: reused
  set.seed(2); sh <- rows[c(3, 1, 4, 2), ]                                   # shuffled rows: same sum, same n, same sig
  r <- cv_cache_check(cc, sig, sh)
  expect_false(r$ok); expect_match(r$reason, "different row order")
  ch <- rows; ch$N[2] <- 60                                                  # same key and order, another N
  expect_false(cv_cache_check(cc, sig, ch)$ok)
  s2 <- sig; s2$rf_trees <- 1000
  r2 <- cv_cache_check(cc, s2, rows); expect_false(r2$ok); expect_match(r2$reason, "rf_trees")
  expect_false(cv_cache_check(NULL, sig, rows)$ok)
  expect_match(cv_cache_check(list(sig = sig, oof = data.frame()), sig, rows)$reason, "older format")
})

# ---- final fix (2026-12-21): cross-validated R^2 from out-of-fold predictions; sanity flags -------------------
test_that("oof_r2 gives 1 - SSE/SST pooled and on 0N plots, ignoring failed predictions", {
  dat <- data.frame(yield = c(1, 2, 3, 4, 10, 20), N = c(0, 0, 0, 50, 50, 50))
  oof <- data.frame(row = rep(1:6, 2), block = 1, model = rep(c("A", "B"), each = 6),
                    pred = c(dat$yield, c(2, 2, 2, NA, 10, 20)))
  r <- oof_r2(oof, dat)
  expect_equal(r$cv_r2[r$model == "A"], 1); expect_equal(r$cv_r2_0N[r$model == "A"], 1)
  # model B on the 0N plots predicts their mean: R2 = 0; pooled leaves out the NA row
  expect_equal(r$cv_r2_0N[r$model == "B"], 0)
  y <- dat$yield[-4]; pr <- c(2, 2, 2, 10, 20)
  expect_equal(r$cv_r2[r$model == "B"], 1 - sum((y - pr)^2) / sum((y - mean(y))^2))
  expect_error(oof_r2(data.frame(row = 9, block = 1, model = "A", pred = 1), dat), "without a plot")
})

test_that("rc_sanity is not applicable for lm, forest and GAM", {
  for (id in c("M1", "M5", "M6")) { s <- rc_sanity(id, NULL); expect_true(is.na(s$sanity_ok)); expect_match(s$sanity_flags, "not applicable") }
})

# ---- round 4 task 2 (owner R4-2, 2026-12-21): counterfactual models fitted without 0N plots ----------------------
test_that("rc_fit_rows / rc_train_set: fertilised keeps only N inside the window, never a 0N plot; all keeps every plot", {
  d <- data.frame(N = c(0, 0, 5, 10, 150, 300, 301), yield = 1:7)
  expect_equal(rc_fit_rows(d, "fertilised", c(10, 300)), c(FALSE, FALSE, FALSE, TRUE, TRUE, TRUE, FALSE))
  expect_true(all(rc_fit_rows(d, "all", c(10, 300))))
  tr <- rc_train_set(d, "fertilised", list(10, 300))            # yaml gives a list
  expect_false(any(tr$N == 0)); expect_equal(tr$N, c(10, 150, 300))
  expect_equal(nrow(rc_train_set(d, "all", c(10, 300))), nrow(d))
  expect_error(rc_fit_rows(d, "fert", c(10, 300)), "fit_sample must be one of")
  expect_error(rc_fit_rows(d, "fertilised", c(0, 300)), "n_window")
  expect_error(rc_train_set(data.frame(N = c(0, 0)), "fertilised", c(10, 300)), "no plot left")
})
test_that("cv_oof with train: no 0N plot and no withheld plot reach a fit; every plot is predicted; RMSE on the fit sample", {
  d <- rc_toy(); tr_rows <- rc_fit_rows(d, "fertilised", c(10, 300))
  fit_fun <- function(id, dat) {
    if (any(dat$N == 0)) stop("leak: a 0N plot in the training data")
    list(blocks = unique(dat$block), m = stats::lm(yield ~ N, dat))
  }
  pred_fun <- function(id, m, nd) { if (any(nd$block %in% m$blocks)) stop("leak: test block in the training data"); stats::predict(m$m, nd) }
  r <- cv_oof(d, "A", fit_fun, pred_fun, on_error = function(id, b, msg) stop(msg), train = tr_rows)
  expect_equal(nrow(r$oof), nrow(d)); expect_false(anyNA(r$oof$pred))
  expect_true(all(!is.na(r$oof$pred[d$N[r$oof$row] == 0])))      # every 0N plot gets an out-of-fold prediction (extrapolation)
  seen_min <- Inf                                                 # the lowest N in any training set is the window lower bound
  r2 <- cv_oof(d, "A", function(id, dat) { seen_min <<- min(seen_min, dat$N); stats::lm(yield ~ N, dat) },
               function(id, m, nd) stats::predict(m, nd), train = tr_rows)
  expect_gte(seen_min, 10); expect_equal(seen_min, min(d$N[tr_rows]))
  # the prediction of block 1 equals an lm on the FERTILISED plots of blocks 2-4
  m_out <- stats::lm(yield ~ N, d[d$block != 1 & d$N > 0, ])
  a1 <- r$oof[r$oof$block == 1, ]
  expect_equal(a1$pred, unname(stats::predict(m_out, d[a1$row, ])))
  # RMSE of block 1 = over its fertilised plots only; n_scored counts them
  f1 <- a1$row[d$N[a1$row] > 0]
  expect_equal(r$cv$rmse[r$cv$block == 1], sqrt(mean((d$yield[f1] - stats::predict(m_out, d[f1, ]))^2)))
  expect_equal(r$cv$n_scored[r$cv$block == 1], length(f1)); expect_equal(r$cv$n_test[r$cv$block == 1], length(a1$row))
  # default train = all rows: round 3 behaviour (0N plots in the fits)
  r0 <- cv_oof(d, "A", function(id, dat) stats::lm(yield ~ N, dat), function(id, m, nd) stats::predict(m, nd))
  expect_equal(r0$cv$n_scored, r0$cv$n_test)
  expect_error(cv_oof(d, "A", fit_fun, pred_fun, train = tr_rows[-1]), "train must be")
})
test_that("cv_cache_check: the CV cache is not reused when response: fit_sample changes", {
  rows <- data.frame(source = "s", hhid = c("h1", "h2"), plot_id = 1:2, yield = c(900, 1500), N = c(0, 40))
  sig <- list(n = 2, models = "M6", fit_sample = "all", n_window = NULL)
  cc <- list(sig = sig, cv = data.frame(), oof = data.frame(row = 1:2), rows = rows)
  expect_true(cv_cache_check(cc, sig, rows)$ok)
  s2 <- list(n = 2, models = "M6", fit_sample = "fertilised", n_window = c(10, 300))
  r <- cv_cache_check(cc, s2, rows); expect_false(r$ok); expect_match(r$reason, "fit_sample")
  s3 <- s2; s3$n_window <- c(20, 300)
  r3 <- cv_cache_check(list(sig = s2, cv = data.frame(), oof = data.frame(row = 1:2), rows = rows), s3, rows)
  expect_false(r3$ok); expect_match(r3$reason, "n_window")
})
test_that("oof_r2 gives cv_r2_fert on the fertilised plots", {
  dat <- data.frame(yield = c(1, 2, 3, 4, 10, 20), N = c(0, 0, 0, 50, 50, 50))
  oof <- data.frame(row = 1:6, block = 1, model = "A", pred = c(9, 9, 9, 4, 10, 20))
  r <- oof_r2(oof, dat)
  expect_equal(r$cv_r2_fert, 1); expect_lt(r$cv_r2_0N, 0)
})
test_that("rc_pick_candidates (fix round 1 of R4-2): no slope-less forest among the pick candidates when fit on fertilised plots", {
  rp <- list(curve_candidates = c("M2", "M3", "M4", "M5", "M6"), counterfactual_candidates = c("M2", "M3", "M4", "M6"))
  expect_equal(rc_pick_candidates(rp, "fertilised"), c("M2", "M3", "M4", "M6"))
  expect_equal(rc_pick_candidates(rp["curve_candidates"], "all"), c("M2", "M3", "M4", "M5", "M6"))   # round 3
  expect_equal(rc_pick_candidates(rp, "all"), c("M2", "M3", "M4", "M5", "M6"))   # fix round 2: all = round 3 even with counterfactual_candidates set
  expect_error(rc_pick_candidates(rp["curve_candidates"], "fertilised"), "must have an N slope")
  expect_error(rc_pick_candidates(list(counterfactual_candidates = c("M2", "M9")), "fertilised"), "unknown candidate")
})
