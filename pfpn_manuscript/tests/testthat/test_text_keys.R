# Tests for round 3 task 4: every number in the Nature Food sources comes from tables/text_numbers.csv, and the
# supplementary numbering (params/supplement_numbering.csv) matches the order of first citation in the main text.
# Reads drafts/src/NF_analysis_PFPN_Malawi(.md, _SI.md), tables/text_numbers.csv (06), params/supplement_numbering.csv,
# scripts/05_supplement.R (its table list) and params/references.csv.
# Run: Rscript -e "testthat::test_file('pfpn_manuscript/tests/testthat/test_text_keys.R')"
ms_file <- function(...) here::here("pfpn_manuscript", ...)
rd_md <- function(f) paste(readLines(ms_file("drafts", "src", f), encoding = "UTF-8", warn = FALSE), collapse = "\n")
md_main <- rd_md("NF_analysis_PFPN_Malawi.md")
md_si   <- rd_md("NF_analysis_PFPN_Malawi_SI.md")
keys_in <- function(s) unique(regmatches(s, gregexpr("\\{\\{[A-Za-z0-9_.\\-]+\\}\\}", s))[[1]]) |> gsub(pattern = "[{}]", replacement = "")
# [[ST:key]], [[SF#key]] ... in order of appearance -> data frame kind, key (as 08_build_docx.py number_supplement)
supp_refs <- function(s) {
  m <- regmatches(s, gregexpr("\\[\\[(ST|SF|SN)[:#][A-Za-z0-9_.\\-]+\\]\\]", s))[[1]]
  data.frame(kind = sub("^\\[\\[(ST|SF|SN).*", "\\1", m), key = sub("^\\[\\[(ST|SF|SN)[:#]([^]]+)\\]\\]$", "\\2", m), stringsAsFactors = FALSE)
}

test_that("every {{key}} of the main text and the SI is in text_numbers.csv", {
  skip_if_not(file.exists(ms_file("tables", "text_numbers.csv")))
  tn <- readr::read_csv(ms_file("tables", "text_numbers.csv"), show_col_types = FALSE)
  expect_false(anyDuplicated(tn$name) > 0)
  for (s in list(md_main, md_si)) {
    k <- keys_in(s)
    expect_gt(length(k), 0)
    expect_equal(setdiff(k, tn$name), character(0))
  }
  # filled text keeps no {{...}}: the printed form of a used key is never empty or a placeholder
  used <- tn[tn$name %in% c(keys_in(md_main), keys_in(md_si)), ]
  expect_false(any(is.na(used$text) | used$text == "" | grepl("\\{\\{", used$text)))
})

test_that("round 3 keys exist: model choice, model-based AE, causal forest, Fig 1b per survey", {
  skip_if_not(file.exists(ms_file("tables", "text_numbers.csv")))
  tn <- readr::read_csv(ms_file("tables", "text_numbers.csv"), show_col_types = FALSE)
  need <- c("mc_pick", "mc_curve_model", "mc_pick_if_0N_reweighted", "mc_pick_if_fertilised", "mc_rmse_cand_min", "mc_rmse_cand_max",
            "mc_bias_0n_M6", "mc_bias_0nw_M6", "mc_bias_0nw_absmax_model", "ma_pooled", "ma_pooled_lo", "ma_pooled_hi", "ma_sens_min", "ma_sens_max",
            "ma_all_min", "ma_all_max", "cf_pooled", "cf_pooled_lo", "cf_pooled_hi", "cf_plots", "cf_fert_plots", "near_cc_eia_pfp_src", "near_cc_aidi_pfp_src")
  expect_equal(setdiff(need, tn$name), character(0))
  v <- stats::setNames(tn$value, tn$name)
  # the pick named in the text is the RC1 pick, and its MA1 main row is the same model
  rc1 <- readr::read_csv(ms_file("tables", "RC1_model_choice.csv"), show_col_types = FALSE)
  expect_identical(v[["mc_pick"]], rc1$model[rc1$chosen])
  expect_lte(as.numeric(v[["ma_all_min"]]), as.numeric(v[["ma_pooled"]])); expect_gte(as.numeric(v[["ma_all_max"]]), as.numeric(v[["ma_pooled"]]))
})

test_that("supplement_numbering.csv is the order of first citation in the main text, and the SI cites only numbered items", {
  num <- readr::read_csv(ms_file("params", "supplement_numbering.csv"), show_col_types = FALSE)
  r <- supp_refs(md_main); r <- r[!duplicated(paste(r$kind, r$key)), ]
  r$number <- stats::ave(seq_len(nrow(r)), r$kind, FUN = seq_along)
  got <- num[order(num$kind, num$number), c("kind", "key", "number")]
  want <- r[order(r$kind, r$number), c("kind", "key", "number")]
  rownames(got) <- NULL; rownames(want) <- NULL
  expect_equal(as.data.frame(got), as.data.frame(want), ignore_attr = TRUE)
  si <- supp_refs(md_si)
  expect_equal(setdiff(paste(si$kind, si$key), paste(num$kind, num$key)), character(0))
  # every numbered table has a title line in the SI ([[ST#key]]) and every numbered note a heading
  expect_equal(setdiff(num$key[num$kind == "ST"], si$key[si$kind == "ST"]), character(0))
  expect_equal(setdiff(num$key[num$kind == "SN"], si$key[si$kind == "SN"]), character(0))
})

test_that("05_supplement.R has a source table for every numbered Supplementary Table", {
  num <- readr::read_csv(ms_file("params", "supplement_numbering.csv"), show_col_types = FALSE)
  src <- readLines(ms_file("scripts", "05_supplement.R"), encoding = "UTF-8", warn = FALSE)
  tab_keys <- sub("^\\s+([a-z0-9_]+)\\s*= list\\(.*", "\\1", grep("^\\s+[a-z0-9_]+\\s*= list\\(", src, value = TRUE))
  expect_equal(setdiff(num$key[num$kind == "ST"], tab_keys), character(0))
  expect_true(all(c("model_choice", "oof_bias", "model_ae", "causal_forest") %in% tab_keys))
})

test_that("every citation key of the main text is in params/references.csv", {
  refs <- readr::read_csv(ms_file("params", "references.csv"), show_col_types = FALSE)
  cites <- regmatches(md_main, gregexpr("\\[@[^]]+\\]", md_main))[[1]]
  k <- unique(gsub("^[@!]+", "", trimws(unlist(strsplit(gsub("^\\[|\\]$", "", cites), ";")))))
  expect_equal(setdiff(k, refs$key), character(0))
})

# ---- fix round 1 (review I5): the text names the pick generically, and 06 guards every claim it makes -------------
test_that("text_claims_check stops in the main run, logs a NOTE in a variant run, and passes when all claims hold", {
  source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"), local = TRUE)
  ok <- c("pick is M6" = TRUE, "all tied" = TRUE)
  expect_true(text_claims_check(ok, variant = ""))
  bad <- c("pick is M6" = FALSE, "all tied" = TRUE)
  expect_error(text_claims_check(bad, variant = ""), "pick is M6")
  logged <- character(0)
  expect_message(res <- text_claims_check(bad, variant = "nooxcart", log_fun = function(m) logged <<- c(logged, m)), "NOTE \\(variant nooxcart\\)")
  expect_false(res)
  expect_length(logged, 1); expect_match(logged, "pick is M6")
  expect_error(text_claims_check(c(a = NA)), "without NA")
  expect_error(text_claims_check(TRUE), "named logical")
})

test_that("the main text cites the pick through generic keys, and 06 writes them with the guard", {
  expect_false(grepl("\\{\\{mc_bias(pct)?_(0n|0nw|fert)_M[1-46]\\}\\}", md_main))   # M5 = fixed forest benchmark (fix round 1 of R4-2), cited by id on purpose; the pick only through generic keys
  expect_true(all(c("{{mc_pick_name}}", "{{mc_bias_0n_pick_abs}}", "{{mc_bias_0nw_slope_absmin}}", "{{mc_bias_0n_slope_absmin}}", "{{mc_bias_0n_slope_absmax}}", "{{ma_minus_cf_pooled}}", "{{rfae_pooled}}")
                  %in% regmatches(md_main, gregexpr("\\{\\{[A-Za-z0-9_]+\\}\\}", md_main))[[1]]))
  src <- paste(readLines(ms_file("scripts", "06_text_numbers.R"), encoding = "UTF-8", warn = FALSE), collapse = "\n")
  expect_match(src, "text_claims_check(claims", fixed = TRUE)
  expect_match(src, "pick$model == \"M6\"", fixed = TRUE)   # round 4 fix round 1: the pick the text describes (M5 not a candidate)
  skip_if_not(file.exists(ms_file("tables", "text_numbers.csv")))
  tn <- readr::read_csv(ms_file("tables", "text_numbers.csv"), show_col_types = FALSE)
  expect_true(all(c("mc_pick_name", "mc_bias_0n_pick_2010", "mc_bias_0nw_sdm_min", "ma_sdm_max", "pf_fixed_lo", "f1b_eia_N_src") %in% tn$name))
})
test_that("round 4 (R4-2): the counterfactual models are fitted on fertilised plots and the text says the 0N yield is extrapolated", {
  expect_match(md_main, "**Fit sample.**", fixed = TRUE)
  expect_true(all(c("{{mc_n_fit}}", "{{ma_lowest_fit_n}}", "{{n_window_lo}}") %in% regmatches(md_main, gregexpr("\\{\\{[A-Za-z0-9_]+\\}\\}", md_main))[[1]]))
  expect_match(md_main, "extrapolat", fixed = TRUE)
  skip_if_not(file.exists(ms_file("tables", "text_numbers.csv")))
  tn <- readr::read_csv(ms_file("tables", "text_numbers.csv"), show_col_types = FALSE)
  expect_equal(tn$value[tn$name == "mc_fit_sample"], "fertilised")
  ma1 <- readr::read_csv(ms_file("tables", "MA1_model_ae.csv"), show_col_types = FALSE)
  expect_true(all(ma1$fit_sample == "fertilised"))
  # models with an N slope extrapolate their 0N yield; the forest M5 (no N slope) cannot, and its note must say so
  # (anchored on the exact phrase so the forest's "no extrapolation below the lowest fitted N" cannot satisfy the first check)
  slope <- ma1$model != "M5"
  expect_true(all(grepl("0N predicted by extrapolation", ma1$note[slope], fixed = TRUE)))
  expect_true(all(grepl("no extrapolation|cannot extrapolate", ma1$note[!slope])))
})

test_that("fix round 2: the Methods name the counterfactual candidates through keys, never the old range M2-M6", {
  expect_false(grepl("candidate (M2\u2013M6)", md_main, fixed = TRUE))
  expect_true(all(c("{{mc_cand_list}}", "{{mc_bench_list}}") %in% regmatches(md_main, gregexpr("\\{\\{[A-Za-z0-9_]+\\}\\}", md_main))[[1]]))
  skip_if_not(file.exists(ms_file("tables", "text_numbers.csv")))
  tn <- readr::read_csv(ms_file("tables", "text_numbers.csv"), show_col_types = FALSE)
  rc1 <- readr::read_csv(ms_file("tables", "RC1_model_choice.csv"), show_col_types = FALSE)
  expect_equal(tn$value[tn$name == "mc_cand_list"], paste(sort(rc1$model[rc1$candidate]), collapse = ";"))
})

