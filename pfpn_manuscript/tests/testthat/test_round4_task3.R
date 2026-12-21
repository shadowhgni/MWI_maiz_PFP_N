# Tests for the NF round 4 task 3 helpers of scripts/lib_nf_revision.R (2026-12-21): per-wave response curves of every
# counterfactual model (03s: pd_groups, pd_curve, pd_gam_band, gam_coef_draws, rc_fit_cached) and the AIDI GPS-trace
# checks of 01h (aidi_trace_checks). Synthetic data only; no project file is read except the lib.
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))

# synthetic 03f-like table: every column of RC_DATA_COLS, two waves, three regions
syn <- function(n = 300, seed = 1) {
  set.seed(seed)
  d <- data.frame(N = c(rep(0, n / 3), stats::runif(2 * n / 3, 10, 300)), R = stats::runif(n, 3, 9), CV = stats::runif(n, 0.3, 1),
                  seed_OPV = stats::rbinom(n, 1, 0.3), seed_hybrid = stats::rbinom(n, 1, 0.4), OM_used = stats::rbinom(n, 1, 0.2),
                  log_area = stats::rnorm(n, -1, 0.5), wave = sample(c(2010, 2024), n, TRUE),
                  region = factor(sample(c("NORTH", "CENTRAL", "SOUTH"), n, TRUE)), X = stats::runif(n, 0, 100), Y = stats::runif(n, 0, 100))
  d$Xe <- d$X + stats::rnorm(n); d$Ye <- d$Y + stats::rnorm(n)
  d$t <- (d$wave - 2017) / 10
  d <- rc_set_n(d, d$N); d$R2 <- d$R^2
  d$yield <- 800 + 12 * d$N - 0.02 * d$N^2 + 50 * d$R - 100 * d$t + stats::rnorm(n, 0, 200)
  d
}
cfg_t <- list(response = list(gam = list(k_N = 4, k_R = 4, k_xy = 10)), climate = list(model = list(mesh_cutoff_km = 10)),
              weather_retest = list(rf_trees = 50, rf_min_node = 5), seed = 7)
fml <- stats::as.formula("yield ~ N + N2 + R + R2 + CV + NR + NCV + seed_OPV + seed_hybrid + OM_used + log_area + t")

test_that("pd_groups gives every wave x area, Malawi = all plots of the wave", {
  g <- pd_groups(c(2010, 2010, 2024, 2024, 2024), c("North", "South", "North", "North", "Central"))
  expect_equal(names(g), c("2010|Malawi", "2010|North", "2010|South", "2024|Malawi", "2024|North", "2024|Central"))
  expect_equal(g[["2024|Malawi"]], 3:5)
  expect_equal(g[["2024|North"]], 3:4)
  expect_error(pd_groups(1:3, c("North", "South")), "differ in length")
})

test_that("pd_curve sets every plot to the grid N and averages the predictions per group (lm, by hand)", {
  d <- syn(); m <- stats::lm(fml, d)
  g <- pd_groups(d$wave, tools::toTitleCase(tolower(as.character(d$region))))
  pf <- function(id, m, nd) as.numeric(stats::predict(m, nd))
  cu <- pd_curve("M1", m, d, c(0, 50, 300), g, pred_fun = pf)
  expect_equal(nrow(cu), 3 * length(g))
  i <- g[["2024|South"]]
  by_hand <- mean(stats::predict(m, rc_set_n(d[i, ], 50)))
  expect_equal(cu$mean[cu$group == "2024|South" & cu$N == 50], by_hand)
  expect_equal(cu$plots[cu$group == "2024|South" & cu$N == 50], length(i))
  # N2, NR, NCV follow N (rc_set_n), so a model with N^2 bends: the curve is not a straight line
  mw <- cu[cu$group == "2010|Malawi", ]
  expect_false(isTRUE(all.equal(diff(mw$mean)[1] / 50, diff(mw$mean)[2] / 250)))
  expect_error(pd_curve("M1", m, d, 0, list(1:3)), "named list")
})

test_that("gam_coef_draws gives the draws of gam_draws (same seed, same random numbers)", {
  skip_if_not_installed("mgcv")
  d <- syn(); m <- mgcv::gam(rc_gam_formula(cfg_t$response$gam), data = d, method = "REML")
  set.seed(3); a <- gam_draws(m, d[1:20, ], 40)
  set.seed(3); B <- gam_coef_draws(m, 40)
  expect_equal(a, mgcv::predict.gam(m, d[1:20, ], type = "lpmatrix") %*% t(B))
  expect_equal(dim(B), c(40L, length(stats::coef(m))))
})

test_that("pd_gam_band: draws equal to the coefficients give a zero-width band at the point curve; real draws cover it", {
  skip_if_not_installed("mgcv")
  d <- syn(); m <- mgcv::gam(rc_gam_formula(cfg_t$response$gam), data = d, method = "REML")
  g <- pd_groups(d$wave, tools::toTitleCase(tolower(as.character(d$region))))
  pt <- pd_curve("M6", m, d, c(0, 100), g)
  B0 <- matrix(stats::coef(m), 5, length(stats::coef(m)), byrow = TRUE)
  b0 <- pd_gam_band(m, d, c(0, 100), g, B0)
  expect_equal(b0$low, pt$mean); expect_equal(b0$high, pt$mean)
  expect_equal(b0$mean, pt$mean)                                     # the point curve of pd_gam_band() is that of pd_curve()
  expect_equal(b0$plots, pt$plots)
  set.seed(11); b <- pd_gam_band(m, d, c(0, 100), g, gam_coef_draws(m, 400))
  expect_true(all(b$low < pt$mean & pt$mean < b$high))
  expect_equal(b$n_draws[1], 400L)
  # the fast path (N-only columns from one plot) equals pd_curve on a longer grid, and a GAM with an N x rain term takes the
  # full path and still equals pd_curve
  grid <- c(0, 5, 10, 150, 300)
  expect_equal(pd_gam_band(m, d, grid, g, B0)$mean, pd_curve("M6", m, d, grid, g)$mean)
  mi <- mgcv::gam(yield ~ s(N, k = 4) + ti(N, R, k = 3) + CV + t, data = d, method = "REML")
  Bi <- matrix(stats::coef(mi), 3, length(stats::coef(mi)), byrow = TRUE)
  expect_equal(pd_gam_band(mi, d, grid, g, Bi)$mean, pd_curve("M6", mi, d, grid, g)$mean)
  # final review m7: a term equal at the first and the last grid value but not in between must not be held fixed
  g3 <- c(0, 150, 300)
  mq <- mgcv::gam(yield ~ s(N, k = 4) + I((N - 150)^2 * R / 1e4) + CV + t, data = d, method = "REML")
  Bq <- matrix(stats::coef(mq), 3, length(stats::coef(mq)), byrow = TRUE)
  expect_equal(pd_gam_band(mq, d, g3, g, Bq)$mean, pd_curve("M6", mq, d, g3, g)$mean)
})

test_that("rc_fit_sig changes when the code of rc_fit() changes (final review m9)", {
  skip_if_not_installed("rlang")
  d <- syn(); fml <- yield ~ N
  s1 <- rc_fit_sig(d, fml, cfg_t)
  expect_true(is.character(s1$code_hash) && nzchar(s1$code_hash))
  expect_identical(rc_fit_sig(d, fml, cfg_t), s1)
  rc_orig <- rc_fit
  on.exit(assign("rc_fit", rc_orig, envir = globalenv()), add = TRUE)
  assign("rc_fit", function(id, dat, fml, cfg) NULL, envir = globalenv())
  expect_false(identical(rc_fit_sig(d, fml, cfg_t)$code_hash, s1$code_hash))
})

test_that("value_or_na keeps one value per key and gives NA for a model whose curves failed (03s RC7c)", {
  pd_time <- list(); pd_time[["M1"]] <- 0.04; pd_time[["M6"]] <- 0.37        # M2-M5: fitted, curves failed
  v <- value_or_na(pd_time, paste0("M", 1:6))
  expect_length(v, 6); expect_equal(v[c(1, 6)], c(0.04, 0.37)); expect_true(all(is.na(v[2:5])))
  expect_equal(value_or_na(c(a = 1, b = 2), c("b", "z")), c(2, NA))
  expect_equal(value_or_na(list(), character(0)), numeric(0))
  # the RC7c assembly of 03s keeps the row of a model whose curves failed
  fit_info <- tibble::tibble(model = paste0("M", 1:6))
  ft <- dplyr::mutate(fit_info, curve_minutes = round(value_or_na(pd_time, model), 2), curves = dplyr::if_else(model %in% names(pd_time), "ok", "failed"))
  expect_equal(nrow(ft), 6L); expect_equal(ft$curves, c("ok", rep("failed", 4), "ok"))
})

test_that("rc_fit_cached saves a fit, reuses it for the same training set, refits when the data change", {
  d <- syn(); tr <- d[d$N > 0, ]; dir <- file.path(tempdir(), paste0("fits_", as.integer(stats::runif(1, 1, 1e8))))
  r1 <- rc_fit_cached("M1", tr, fml, cfg_t, dir)
  expect_false(r1$reused); expect_true(file.exists(file.path(dir, "M1.rds")))
  r2 <- rc_fit_cached("M1", tr, fml, cfg_t, dir)
  expect_true(r2$reused); expect_equal(stats::coef(r2$model), stats::coef(r1$model))
  tr2 <- tr; tr2$yield[1] <- tr2$yield[1] + 1
  expect_false(rc_fit_cached("M1", tr2, fml, cfg_t, dir)$reused)
  # a model given in (model_in) is saved as it is, without refitting
  mi <- stats::lm(fml, tr)
  r3 <- rc_fit_cached("M1", tr, fml, cfg_t, file.path(dir, "b"), model_in = mi)
  expect_identical(r3$model, mi)
  # the saved fit does not carry the calling environment of the formula (big objects there are not written)
  big_env <- local({ junk <- rnorm(2e6); f <- fml; environment(f) <- environment(); f })
  r4 <- rc_fit_cached("M1", tr, big_env, cfg_t, file.path(dir, "c"))
  expect_lt(file.size(file.path(dir, "c", "M1.rds")), 2e6)
  expect_error(rc_fit_sig(tr[, setdiff(names(tr), "Xe")], fml, cfg_t), "lacks Xe")
  unlink(dir, recursive = TRUE)
})

test_that("aidi_trace_checks: points, self-crossing, unusable traces and the area-ratio band", {
  skip_if_not_installed("sf")
  # ODK geoshape: "lat lon altitude accuracy;..." (synthetic points near 0, -14; not a real field)
  sq  <- "-14.0000 33.0000 1000 3;-14.0000 33.0010 1000 3;-14.0010 33.0010 1000 3;-14.0010 33.0000 1000 3;-14.0000 33.0000 1000 3"
  bow <- "-14.0000 33.0000 0 0;-14.0010 33.0010 0 0;-14.0000 33.0010 0 0;-14.0010 33.0000 0 0"     # bow tie: the boundary crosses itself
  two <- "-14.0000 33.0000 0 0;-14.0010 33.0010 0 0"
  r <- aidi_trace_checks(c(sq, bow, two, NA, "x y;1 2"), area_gps_ha = c(1, 0.4, 2.1, 1, NA), area_rep_ha = c(1, 1, 1, 0, 1),
                         crs = "EPSG:32736", band = c(0.5, 2))
  expect_equal(r$trace_points, c(4L, 4L, 2L, NA, NA))         # the closing point of the square is not counted twice
  expect_equal(r$trace_ok, c(TRUE, TRUE, FALSE, FALSE, FALSE))
  expect_equal(r$trace_self_crossing, c(FALSE, TRUE, NA, NA, NA))
  expect_equal(r$area_ratio, c(1, 0.4, 2.1, NA, NA))
  expect_equal(r$area_disagree, c(FALSE, TRUE, TRUE, NA, NA))
  expect_false(any(grepl("lat|lon|coord", names(r))))             # flags only, no coordinate column
  expect_error(aidi_trace_checks(sq, 1, 1, "EPSG:32736", band = c(2, 0.5)), "low < high")
})
