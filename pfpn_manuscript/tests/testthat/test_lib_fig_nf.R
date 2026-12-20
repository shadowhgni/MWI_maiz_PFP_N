# Tests for scripts/lib_fig_nf.R: Fig 8 survey series (round 2 task 5; deferred finding T3-m1)
source(here::here("pfpn_manuscript", "scripts", "lib_fig_nf.R"))

f8_inputs <- function() {
  w <- c("2010", "2013", "2016", "2019", "2024")
  m <- c("unadjusted regression", "propensity-score matching", "entropy balancing")
  ae <- rbind(expand.grid(model = m, wave = c(w, "pooled"), stringsAsFactors = FALSE),
              data.frame(model = "On-farm trials", wave = "trials (no year)"))
  ae$estimate <- 8; ae$ci_low <- 7; ae$ci_high <- 9
  bk <- data.frame(measure = "AE-N (average effect)", design = "cross-section", wave = as.integer(w), estimate = 6, ci_low = 5, ci_high = 7)
  rf <- data.frame(wave = c(w, "pooled"), estimate = 7, ci_low = -1, ci_high = 9, n = 100, scale = "level", role = "main")
  list(ae = ae, bk = bk, rf = rf)
}

test_that("fig8_survey returns every F8_LAB method x 5 waves, the forest included", {
  i <- f8_inputs()
  sv <- fig8_survey(i$ae, i$bk, i$rf)
  expect_equal(nrow(sv), length(F8_LAB) * 5)
  expect_equal(length(F8_LAB), 5)
  expect_equal(levels(sv$series), F8_LAB)
  expect_equal(sv$estimate[sv$series == "Spatial random forest"], rep(7, 5))
  expect_true(all(F8_LAB %in% names(F8_COL)) && all(F8_LAB %in% names(F8_SH)) && all(F8_LAB %in% names(F8_LT)))
})

test_that("fig8_survey fails loudly when a method is missing or the forest table has two scales", {
  i <- f8_inputs()
  expect_error(fig8_survey(i$ae, i$bk, i$rf[0, ]), "Spatial random forest|one scale")
  expect_error(fig8_survey(i$ae[i$ae$model != "entropy balancing", ], i$bk, i$rf), "Entropy balancing")
  two <- rbind(i$rf, transform(i$rf, scale = "log", role = "check"))
  expect_error(fig8_survey(i$ae, i$bk, two), "one scale")
  expect_error(fig8_survey(i$ae, i$bk, i$rf[i$rf$wave != "2013", ]))      # a missing wave
})

test_that("Fig 8 method colours are distinct and none is a source colour", {
  expect_equal(anyDuplicated(toupper(F8_COL)), 0L)
  expect_false(any(toupper(F8_COL) %in% toupper(c(NF$ihs, NF$eia, NF$onfarm, NF$onstation))))
})

test_that("fig8_rf_scales draws both scales", {
  i <- f8_inputs()
  rf <- rbind(i$rf, transform(i$rf, scale = "log", role = "check", ci_low = 1))
  g <- fig8_rf_scales(rf)
  expect_s3_class(g, "ggplot")
  expect_equal(nlevels(g$data$what), 2)
})
