# Tests for round 3 task 1: AIDI 2023/24 as its own crop-cut survey in Fig 1 and Table 1.
# Reads the tables written by 03m (tables/) and the config; the pooled crop-cut numbers must not change with the split.
# Run: Rscript -e "testthat::test_file('pfpn_manuscript/tests/testthat/test_fig1_crop_cuts.R')"
cfg_t <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
cc <- unlist(cfg_t$sources$crop_cut_labels)
tbl <- function(f) readr::read_csv(here::here("pfpn_manuscript", "tables", f), show_col_types = FALSE)
git_tbl <- function(f, rev = "14c0f08") {   # the table as committed BEFORE the split (round 2 final state)
  out <- suppressWarnings(tryCatch(system2("git", c("-C", shQuote(here::here()), "show", shQuote(paste0(rev, ":pfpn_manuscript/tables/", f))), stdout = TRUE, stderr = FALSE), error = function(e) character(0)))
  if (length(out) == 0 || !is.null(attr(out, "status"))) return(NULL)
  readr::read_csv(I(paste(out, collapse = "\n")), show_col_types = FALSE)
}

test_that("config holds three different crop-cut labels and T1 survey labels are part of them", {
  expect_setequal(names(cc), c("eia", "aidi", "both"))
  expect_false(anyDuplicated(cc) > 0)
  expect_match(cc[["eia"]], "EiA 2022/23", fixed = TRUE)
  expect_match(cc[["aidi"]], "AIDI 2023/24", fixed = TRUE)
  expect_match(cc[["aidi"]], "El Ni\u00f1o", fixed = TRUE)
  skip_if_not(file.exists(here::here("pfpn_manuscript", "tables", "T1_sources_national.csv")))
  t1 <- tbl("T1_sources_national.csv")
  sv <- t1$survey[t1$source == "Crop-cut surveys"]
  expect_setequal(sv, c("pooled", "EiA 2022/23", "AIDI 2023/24"))
  expect_true(grepl(sv[sv == "EiA 2022/23"], cc[["eia"]], fixed = TRUE) && grepl(sv[sv == "AIDI 2023/24"], cc[["aidi"]], fixed = TRUE))
})

test_that("F1b has the three crop-cut rows and the surveys add up to the pooled row", {
  skip_if_not(file.exists(here::here("pfpn_manuscript", "tables", "F1b_dumbbells.csv")))
  f <- tbl("F1b_dumbbells.csv")
  expect_setequal(unique(f$source), c(cc[["eia"]], cc[["aidi"]], cc[["both"]], "On-farm trials", "On-station trials"))
  n <- function(s) unique(f$source_plots[f$source == s])
  expect_equal(n(cc[["eia"]]) + n(cc[["aidi"]]), n(cc[["both"]]))
  t1 <- tbl("T1_sources_national.csv")
  expect_equal(n(cc[["both"]]), t1$plots[t1$source == "Crop-cut surveys" & t1$survey == "pooled"])
  expect_true(all(f$ihs_near_plots > 0))
})

test_that("after R4-8 (AIDI N rate on the reported field size) only the AIDI and pooled crop-cut rows differ from the pre-split tables; EiA, IHS and trial rows are unchanged", {
  # round 4 task 1: the baseline is the pre-split commit for everything R4-8 cannot touch (EiA rows, trials, other household surveys, IHS);
  # the pooled and AIDI crop-cut rows now hold the reported-area values and are checked by their invariants (pooled = EiA + AIDI plots; AIDI N rate from
  # the reported field size is lower than the GPS-area rate of the pre-split table)
  t1_old <- git_tbl("T1_sources_national.csv"); f3_old <- git_tbl("F3_by_year.csv"); f1_old <- git_tbl("F1b_dumbbells.csv")
  skip_if(is.null(t1_old) || is.null(f3_old) || is.null(f1_old), "git history of the tables not available")
  skip_if_not(file.exists(here::here("pfpn_manuscript", "tables", "F3_by_year.csv")))
  t1 <- tbl("T1_sources_national.csv"); f3 <- tbl("F3_by_year.csv"); f1 <- tbl("F1b_dumbbells.csv")
  num <- function(x) x[vapply(x, is.numeric, logical(1))]
  keep <- function(x) !(x$source == "Crop-cut surveys" & x$survey %in% c("pooled", "AIDI 2023/24"))
  o <- t1_old[keep(t1_old), ]; n_ <- t1[keep(t1), ]
  # round 6 (owner 2026-12-24): one CAROB data set with wrong N rates (24 on-farm trials) is left out of the 0 N uses, so only this count changes
  expect_equal(as.numeric(o$trials_with_zeroN) - as.numeric(n_$trials_with_zeroN), ifelse(o$source == "On-farm trials", 24, 0) + 0 * as.numeric(o$trials_with_zeroN))
  o$trials_with_zeroN <- n_$trials_with_zeroN <- NULL
  expect_equal(nrow(n_), nrow(o)); expect_equal(num(as.data.frame(n_)), num(as.data.frame(o)), tolerance = 1e-9)   # EiA rows included
  # Fig 3: every series but the pooled crop-cut one
  a <- f3[f3$series != "Crop-cut surveys", ]; b <- f3_old[f3_old$series != "Crop-cut surveys", ]
  expect_gt(nrow(a), 0)
  expect_true(all(names(b) %in% names(a)))                     # median columns were added later (2026-12-23)
  expect_equal(a[names(b)], b, tolerance = 1e-9, ignore_attr = TRUE)
  # Fig 1b: trial rows (the pre-split table has one pooled crop-cut row, "Crop-cut surveys")
  fo <- f1_old[f1_old$source %in% c("On-farm trials", "On-station trials"), ]; fn_ <- f1[f1$source %in% c("On-farm trials", "On-station trials"), ]
  expect_equal(fn_, fo, tolerance = 1e-9, ignore_attr = TRUE)
  # invariants of the changed rows: pooled plots = EiA + AIDI; the pooled and the AIDI N-rate medians are the reported-area values (lower than the old GPS ones)
  pl <- function(x, s) unique(x$source_plots[x$source == s])
  expect_equal(pl(f1, cc[["eia"]]) + pl(f1, cc[["aidi"]]), pl(f1, cc[["both"]]))
  med <- function(x, s) x$source_median[x$source == s & x$variable == "N_rate"]
  expect_lt(med(f1, cc[["both"]]), med(f1_old, "Crop-cut surveys"))
})

test_that("the map layer has a survey column, per-survey cells >= 3 plots, no coordinates finer than the cell", {
  lay <- here::here("pfpn_manuscript", "figures", "Fig1a_map_layers.gpkg")
  skip_if_not(file.exists(lay))
  st <- sf::st_read(lay, layer = "sites", quiet = TRUE)
  expect_true("survey" %in% names(st))
  c_ <- st[st$series == "Crop-cut surveys", ]
  expect_setequal(unique(c_$survey), c("EiA 2022/23", "AIDI 2023/24"))
  expect_true(all(c_$plots >= cfg_t$fig1_eia_min_plots))
  expect_true(all(is.na(st$survey[st$series != "Crop-cut surveys"])))
  # cell centres lie on the 0.05-degree grid (centre = (k + 0.5) * cell)
  k <- (sf::st_coordinates(c_)[, 1] / cfg_t$fig1_eia_cell_deg) - 0.5
  expect_lt(max(abs(k - round(k))), 1e-6)
})

test_that("Fig 1 draws: map with two crop-cut colours, dumbbells with five rows", {
  skip_if_not(file.exists(here::here("pfpn_manuscript", "figures", "Fig1a_map_layers.gpkg")))
  source(here::here("pfpn_manuscript", "scripts", "lib_fig_nf.R"))
  expect_equal(length(unique(NF_CC)), 3)
  expect_false(any(NF_CC[c("eia", "aidi")] %in% c(NF$ihs, NF$src)))
  g <- fig_dumbbell(tbl("F1b_dumbbells.csv"), tag = "b")
  expect_s3_class(g, "ggplot")
  bad <- tbl("F1b_dumbbells.csv"); bad$source[1] <- "Unknown source"
  expect_error(fig_dumbbell(bad), "not drawn")
})
