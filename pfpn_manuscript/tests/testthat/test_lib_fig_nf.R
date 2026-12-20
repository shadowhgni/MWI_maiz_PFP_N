# Tests for scripts/lib_fig_nf.R: Fig 8 survey series (round 2 task 5; deferred finding T3-m1; round 3 task 3: six methods)
source(here::here("pfpn_manuscript", "scripts", "lib_fig_nf.R"))

f8_inputs <- function() {
  w <- c("2010", "2013", "2016", "2019", "2024")
  m <- c("unadjusted regression", "propensity-score matching", "entropy balancing")
  ae <- rbind(expand.grid(model = m, wave = c(w, "pooled"), stringsAsFactors = FALSE),
              data.frame(model = "On-farm trials", wave = "trials (no year)"))
  ae$estimate <- 8; ae$ci_low <- 7; ae$ci_high <- 9
  rf <- data.frame(wave = c(w, "pooled"), estimate = 7, ci_low = -1, ci_high = 9, n = 100, scale = "level", role = "main")
  ma <- data.frame(method = "Spatial-model counterfactual", model = "M6", wave = c(w, "pooled"), estimate = 11, ci_low = 10, ci_high = 12,
                   plots = 100, role = "main")
  cf <- data.frame(method = "Causal forest", model = "grf::causal_forest", wave = c(w, "pooled"), estimate = 5, ci_low = 3, ci_high = 7,
                   plots = 100, role = "main", estimand = "average partial effect")
  list(ae = ae, rf = rf, ma = ma, cf = cf)
}

test_that("fig8_survey returns every F8_LAB method x 5 waves: six methods, no production function (round 3 task 3)", {
  i <- f8_inputs()
  sv <- fig8_survey(i$ae, i$rf, i$ma, i$cf)
  expect_equal(nrow(sv), length(F8_LAB) * 5)
  expect_equal(F8_LAB, c("Regression", "Propensity-score matching", "Entropy balancing", "Spatial-model counterfactual",
                         "Spatial random forest", "Causal forest"))
  expect_equal(levels(sv$series), F8_LAB)
  expect_false(any(grepl("Production function", F8_LAB)))
  expect_equal(sv$estimate[sv$series == "Spatial random forest"], rep(7, 5))
  expect_equal(sv$estimate[sv$series == "Spatial-model counterfactual"], rep(11, 5))
  expect_equal(sv$estimate[sv$series == "Causal forest"], rep(5, 5))
  expect_true(all(F8_LAB %in% names(F8_COL)) && all(F8_LAB %in% names(F8_SH)) && all(F8_LAB %in% names(F8_LT)))
  expect_equal(anyDuplicated(F8_LT), 0L); expect_equal(anyDuplicated(F8_SH), 0L)
})

test_that("fig8_survey fails loudly when a method is missing, the forest table has two scales or MA1 holds several models", {
  i <- f8_inputs()
  expect_error(fig8_survey(i$ae, i$rf[0, ], i$ma, i$cf), "Spatial random forest|one scale")
  expect_error(fig8_survey(i$ae[i$ae$model != "entropy balancing", ], i$rf, i$ma, i$cf), "Entropy balancing")
  expect_error(fig8_survey(i$ae, i$rf, i$ma[0, ], i$cf), "Spatial-model counterfactual")
  expect_error(fig8_survey(i$ae, i$rf, i$ma, i$cf[0, ]), "Causal forest")
  two <- rbind(i$rf, transform(i$rf, scale = "log", role = "check"))
  expect_error(fig8_survey(i$ae, two, i$ma, i$cf), "one scale")
  sens <- rbind(i$ma, transform(i$ma, model = "M3", role = "sensitivity"))
  expect_error(fig8_survey(i$ae, i$rf, sens, i$cf), "chosen model only")
  expect_error(fig8_survey(i$ae, i$rf[i$rf$wave != "2013", ], i$ma, i$cf))      # a missing wave
  expect_error(fig8_survey(i$ae, i$rf, i$ma, i$cf[i$cf$wave != "2024", ]))
})

test_that("Fig 8 method colours are distinct, none is a source colour, the EiA colour #CC79A7 is not reused", {
  expect_equal(anyDuplicated(toupper(F8_COL)), 0L)
  expect_false(any(toupper(F8_COL) %in% toupper(c(NF$ihs, NF$eia, NF$onfarm, NF$onstation, NF$src, NF_CC))))
  expect_false("#CC79A7" %in% toupper(F8_COL))
  # colour-blind check: smallest CIELAB distance between method colours and to the source colours, normal / deutan / protan
  skip_if_not(requireNamespace("colorspace", quietly = TRUE) && requireNamespace("farver", quietly = TRUE))
  lab <- function(h) farver::convert_colour(t(grDevices::col2rgb(h)), "rgb", "lab")
  new <- F8_COL[c("Spatial-model counterfactual", "Causal forest")]
  others <- c(F8_COL[setdiff(names(F8_COL), names(new))], NF$src, "#666666")
  for (sim in list(identity, colorspace::deutan, colorspace::protan)) {
    a <- lab(sim(unname(new))); b <- lab(sim(unname(others)))
    d <- min(apply(a, 1, function(r) min(sqrt(colSums((t(b) - r)^2)))), sqrt(sum((a[1, ] - a[2, ])^2)))
    expect_gt(d, 30)
  }
})

test_that("fig8_main draws six dodged methods", {
  i <- f8_inputs()
  sv <- fig8_survey(i$ae, i$rf, i$ma, i$cf)
  ref <- data.frame(setting = c("on-farm", "on-station"), n = c(100, 50), median = c(15, 20), ci_low = c(13, 17), ci_high = c(17, 23))
  g <- fig8_main(sv, ref)
  expect_s3_class(g, "ggplot")
  expect_equal(nlevels(g$data$series), 6)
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
