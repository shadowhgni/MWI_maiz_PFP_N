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

# ---- round 2 task 7: personal-report Fig 5 with a plot term, main-vs-variant Fig 2 and Fig 4a ----------------------------------
test_that("compare_inputs reports missing variant files and never points a variant file at the main folder", {
  md <- withr::local_tempdir(); vd <- withr::local_tempdir()
  writeLines("x", file.path(md, "a.csv")); writeLines("x", file.path(md, "b.csv")); writeLines("x", file.path(vd, "a.csv"))
  ci <- compare_inputs(c("a.csv", "b.csv"), md, vd)
  expect_equal(ci$main_ok, c(TRUE, TRUE)); expect_equal(ci$variant_ok, c(TRUE, FALSE))
  expect_true(all(startsWith(ci$variant, vd)))
  expect_error(compare_inputs("a.csv", md, md))
})

test_that("fig5_plot_term draws one bar per RV13 model and rejects unknown levels", {
  lv <- c("Household", "Enumeration area", "District", "Wave", "Residual")
  rv <- rbind(data.frame(model = "Fig 5 levels", level = lv, share_pct = c(20, 8, 2, 2, 68)),
              data.frame(model = "Fig 5 levels + plot", level = c("Plot", lv), share_pct = c(5, 20, 8, 2, 2, 63)))
  g <- fig5_plot_term(rv)
  expect_s3_class(g, "ggplot")
  expect_equal(nlevels(droplevels(g$data$model)), 2)
  expect_error(fig5_plot_term(transform(rv, level = sub("Plot", "Garden", level))), "unknown")
})

map_inputs <- function() {
  adm1 <- sf::st_sf(geometry = sf::st_sfc(sf::st_polygon(list(rbind(c(33, -17), c(36, -17), c(36, -9), c(33, -9), c(33, -17)))), crs = 4326))
  xy <- expand.grid(x = seq(33.5, 35.5, 0.5), y = seq(-16, -10, 0.5))
  surf <- do.call(rbind, lapply(names(FIG2_VARS), function(v) do.call(rbind, lapply(c(2010, 2024), function(w)
    data.frame(var = v, wave = w, x = xy$x, y = xy$y, value = seq_len(nrow(xy)), version = "Main")))))
  svc <- data.frame(lon = xy$x, lat = xy$y, pct_year = seq(-2, 2, length.out = nrow(xy)), class = "interval includes zero", version = "Main")
  list(adm1 = adm1, surf = surf, svc = svc)
}
test_that("fig2_compare and fig4a_compare mark a missing variant as NOT RUN instead of drawing main twice", {
  m <- map_inputs(); v <- c("Main", "No ox-cart")
  g2 <- fig2_compare(m$surf, m$adm1, v, missing = "No ox-cart")
  lab2 <- unlist(lapply(g2$patches$plots, function(p) unlist(lapply(p$layers, function(l) if (is.data.frame(l$data)) l$data$label)))) 
  lab2 <- c(lab2, unlist(lapply(g2$layers, function(l) if (is.data.frame(l$data)) l$data$label)))
  expect_true(any(grepl("NOT RUN", lab2)))
  expect_false(any(m$surf$version == "No ox-cart"))
  g4 <- fig4a_compare(m$svc, m$adm1, v, missing = "No ox-cart")
  expect_true(any(vapply(g4$layers, function(l) is.data.frame(l$data) && any(grepl("NOT RUN", l$data$label)), logical(1))))
  expect_error(fig2_compare(m$surf, m$adm1, v, missing = "Main"))           # the main version is never the missing one
  expect_error(fig4a_compare(transform(m$svc, version = "Other"), m$adm1, v))
  g4b <- fig4a_compare(rbind(m$svc, transform(m$svc, version = "No ox-cart")), m$adm1, v)
  expect_false(any(vapply(g4b$layers, function(l) is.data.frame(l$data) && "label" %in% names(l$data), logical(1))))
})
