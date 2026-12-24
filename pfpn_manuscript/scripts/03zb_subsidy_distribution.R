# ======================================================================================================================
# 03zb_subsidy_distribution.R - where did subsidised fertilizer go, and did that change over time? (owner DH 2026-12-24)
#
# What it does
#   Reads the coupon / voucher module (E) of every survey wave and measures, among farm households (those that answered the module):
#     reach_pct    % of households that bought fertilizer through the subsidy (coupon redeemed; Affordable Inputs Programme in 2024)
#     kg_hh, n_hh  kg of subsidised fertilizer and of N per farm household (households without it count as 0)
#     share_kg, share_hh   share of the national subsidised fertilizer, and of farm households, found in a region
#   by region and wave, and by district and wave. Weighted with the survey weights; 95% CI from a bootstrap of enumeration areas
#   (drawn within wave and region). Also: households that recall a fertilizer coupon in earlier seasons (asked in 2013 and 2016),
#   how alike the district pattern is from wave to wave (rank correlation), and the official counts next to the survey.
#   Programmes: Farm Input Subsidy Programme (2010 to 2019 waves), Affordable Inputs Programme (2024 wave).
# Reads   survey archives (folder `survey_data` below; MWI_2010 IHS3, MWI_2010-2013 IHPS, MWI_2016 IHS4, MWI_2019 IHS5, MWI_2024 IHS6)
#         params/config.yml (subsidy), params/subsidy_official.csv
# Writes  tables/RV22_subsidy_region.csv, RV22b_subsidy_district.csv, RV22c_subsidy_recall.csv, RV22d_subsidy_change.csv,
#         interim/subsidy_households.rds (household IDs, never committed; for 03zc), RV22e_subsidy_official.csv, RV22f_subsidy_district_rank.csv; logs/errors.csv (values left out). No household or community is identified in any output.
# Run     open R in the project folder PFP_N_MWI, then  source("pfpn_manuscript/scripts/03zb_subsidy_distribution.R")
#         Worked example: in RV22, region = South, wave = 2016, measure = reach_pct gives the % of southern farm households reached.
# Needs   install.packages(c("haven", "dplyr", "readr", "yaml", "here", "tibble")); base packages stats, utils.
#         The archives must be available offline in OneDrive.
# ======================================================================================================================
rm(list = ls())
for (k in c("haven", "dplyr", "readr", "yaml", "here", "tibble")) if (!requireNamespace(k, quietly = TRUE)) stop("Package missing: install.packages(\"", k, "\")")

p   <- function(...) here::here(...)                                  # paths in config.yml start at the project root
cfg <- yaml::read_yaml(p("pfpn_manuscript", "params", "config.yml")); sb <- cfg$subsidy; set.seed(cfg$seed)
survey_data <- here::here("..", "..", "Farm sizes across Africa", "data", "raw", "web_scrapped", "survey_data")
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
log_err <- function(step, unit, msg) {
  f <- p("pfpn_manuscript", "logs", "errors.csv"); dir.create(dirname(f), showWarnings = FALSE)
  utils::write.table(data.frame(time = format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), skill = "pfpn_manuscript", step = step, unit = unit,
                                file = "03zb_subsidy_distribution.R", error = msg), f, sep = ",", append = file.exists(f), col.names = !file.exists(f), row.names = FALSE)
  message("LOG ", unit, ": ", msg)
}

# ---- 1. read one file from a survey archive --------------------------------------------------------------------------
zips <- c(`2010` = "LSMS_Malawi_2010/MWI_2010_IHS-III_v01_M_STATA8.zip", `2013` = "LSMS_Malawi_2013/MWI_2010-2013_IHPS_v01_M_Stata.zip",
          `2016` = "LSMS_Malawi_2016/MWI_2016_IHS-IV_v04_M_STATA14.zip", `2019` = "LSMS_Malawi_2019/MWI_2019_IHS-V_v06_M_Stata.zip",
          `2024` = "LSMS_Malawi_2024/MWI_2024-2025_IHS-VI_v01_M_STATA14.zip")
stopifnot(file.exists(file.path(survey_data, zips)))
tmp <- file.path(tempdir(), "subsidy"); dir.create(tmp, showWarnings = FALSE)
rd <- function(wave, file, folder = "") {
  z <- file.path(survey_data, zips[[wave]]); n <- utils::unzip(z, list = TRUE)$Name
  hit <- n[tolower(basename(n)) == tolower(file) & grepl(folder, n, fixed = TRUE)]; stopifnot(length(hit) == 1)
  utils::unzip(z, files = hit, exdir = file.path(tmp, wave), junkpaths = TRUE)
  haven::zap_labels(haven::read_dta(file.path(tmp, wave, basename(hit))))
}
num <- function(x) suppressWarnings(as.numeric(x))
# unit codes (same in all waves): gram, kg, 2, 3, 5, 10, 50 kg bag
kg_of <- function(q, u) num(q) * unname(c(`1` = .001, `2` = 1, `3` = 2, `4` = 3, `5` = 5, `6` = 10, `7` = 50)[as.character(num(u))])
nc <- sb$n_content; N_OF <- c(`1` = nc$npk, `2` = nc$dap, `3` = nc$can, `4` = nc$urea, `5` = nc$d_compound)   # input codes 1-5 = fertilizer

# households: id, wave, region, district, community, weight, whether the module was answered
hh_of <- function(wave) {
  a <- if (wave == "2010") rd(wave, "hh_mod_a_filt.dta", "Full_Sample") else if (wave == "2013") rd(wave, "HH_MOD_A_FILT_13.dta") else rd(wave, "hh_mod_a_filt.dta")
  d <- num(if (wave == "2010") a$hh_a01 else a$district)
  wt <- num(if (wave == "2013") a$panelweight else a$hh_wgt); hid <- as.character(if (wave == "2013") a$y2_hhid else a$case_id)   # before tibble(), where `wave` becomes a column
  out <- tibble::tibble(id = hid, wave = as.integer(wave), district = d, ea = as.character(a$ea_id), w = wt, region = c("North", "Central", "South")[d %/% 100])
  camp <- out$district %in% 401                                        # 2024 only: Dzaleka refugee camp, a sample of its own, not farm households of a district
  if (any(camp)) { log_err("subsidy_sample", paste("wave", wave), paste(sum(camp), "households of the Dzaleka refugee camp sample left out")); out <- out[!camp, ] }
  stopifnot(!anyDuplicated(out$id), !anyNA(out$region), all(out$w > 0, na.rm = TRUE))
  out
}
yes_of <- function(id, x) { d <- tibble::tibble(id = as.character(id), x = num(x)) |> dplyr::filter(!is.na(x)); dplyr::summarise(d, got = any(x == 1), .by = id) }
items <- function(id, code, q, u) tibble::tibble(id = as.character(id), code = num(code), kg = kg_of(q, u)) |> dplyr::filter(code %in% 1:6)

wave_data <- function(wave) {
  h <- hh_of(wave)
  if (wave == "2010") { e <- rd(wave, "ag_mod_e.dta", "Full_Sample"); asked <- yes_of(e$case_id, e$ag_e0a); it <- items(e$case_id, e$ag_e07, e$ag_e08a, e$ag_e08b) }
  if (wave == "2013") { e <- rd(wave, "AG_MOD_E2_13.dta"); asked <- yes_of(e$y2_hhid, e$ag_e0a); it <- items(e$y2_hhid, e$ag_e07, e$ag_e08a, e$ag_e08b) }
  if (wave %in% c("2016", "2019")) { e <- rd(wave, "ag_mod_e2.dta"); asked <- yes_of(e$case_id, e$ag_e01); it <- items(e$case_id, e$ag_e07, e$ag_e08a, e$ag_e08b) }
  if (wave == "2024") { e <- rd(wave, "ag_mod_e1.dta"); asked <- yes_of(e$case_id, e$ag_e01); e2 <- rd(wave, "ag_mod_e2.dta"); it <- items(e2$case_id, e2$input_id, e2$ag_e08a, e2$ag_e08b) }
  asked <- asked[asked$id %in% h$id, ]; it <- it[it$id %in% h$id, ]
  bad <- is.na(it$kg) | it$kg > sb$max_kg_per_item
  if (any(bad)) log_err("subsidy_quantity", paste("wave", wave), paste(sum(bad), "of", nrow(it), "subsidised fertilizer purchases without a usable quantity (missing, other unit or above", sb$max_kg_per_item, "kg): counted as reached, quantity left out"))
  s <- it |> dplyr::mutate(kg = ifelse(bad, NA, kg), n = kg * N_OF[as.character(code)]) |>
    dplyr::summarise(reached = TRUE, kg = sum(kg, na.rm = TRUE), n = sum(n, na.rm = TRUE), .by = id)
  no_ans <- setdiff(s$id, asked$id)                                    # a purchase is recorded but the opening yes / no question is empty
  if (length(no_ans) > 0) { log_err("subsidy_answer", paste("wave", wave), paste(length(no_ans), "households recorded a subsidised purchase but no answer to the opening question: kept as reached"))
    asked <- dplyr::bind_rows(asked, tibble::tibble(id = no_ans, got = TRUE)) }
  stopifnot(length(no_ans) <= 10)
  out <- asked |> dplyr::inner_join(h, by = "id", relationship = "one-to-one") |> dplyr::left_join(s, by = "id", relationship = "one-to-one") |>
    dplyr::mutate(reached = reached %in% TRUE, kg = dplyr::coalesce(kg, 0), n = dplyr::coalesce(n, 0)) |> dplyr::filter(!is.na(w))
  message("wave ", wave, ": ", nrow(out), " farm households, ", sum(out$reached), " with subsidised fertilizer")
  out
}
x <- lapply(names(zips), wave_data) |> dplyr::bind_rows()
# module H: not enough food for the household at some time in the last 12 months (question hh_h04, same in all waves); used by 03zc only
food <- lapply(names(zips), function(wave) { h <- if (wave == "2010") rd(wave, "hh_mod_h.dta", "Full_Sample") else rd(wave, if (wave == "2013") "HH_MOD_H_13.dta" else "hh_mod_h.dta")
  a <- num(h$hh_h04); tibble::tibble(id = as.character(if (wave == "2013") h$y2_hhid else h$case_id), wave = as.integer(wave), food_short = ifelse(a %in% 1:2, a == 1, NA)) }) |> dplyr::bind_rows()
saveRDS(dplyr::left_join(x, food, by = c("id", "wave"), relationship = "one-to-one"), p(cfg$paths$interim, "subsidy_households.rds"))   # household IDs: stays on the PC

# ---- 2. by region and wave, bootstrap of enumeration areas -----------------------------------------------------------
REG <- c("North", "Central", "South")
meas <- function(d) {
  one <- function(z) c(reach_pct = 100 * stats::weighted.mean(z$reached, z$w), kg_hh = stats::weighted.mean(z$kg, z$w), n_hh = stats::weighted.mean(z$n, z$w),
                       share_kg = 100 * sum(z$kg * z$w) / sum(d$kg * d$w), share_hh = 100 * sum(z$w) / sum(d$w))
  m <- rbind(vapply(REG, function(r) one(d[d$region == r, ]), numeric(5)) |> t(), Malawi = one(d))
  cbind(m, share_ratio = m[, "share_kg"] / m[, "share_hh"])          # 1 = a share of the fertilizer equal to the share of farm households
}
boot_of <- function(d) {                                              # draws: region x measure x B
  k <- split(seq_len(nrow(d)), paste(d$region, d$ea)); rg <- sub(" .*", "", names(k)); g <- split(seq_along(k), rg)
  replicate(sb$boot, meas(d[unlist(k[unlist(lapply(g, function(i) i[sample.int(length(i), replace = TRUE)]))], use.names = FALSE), ]))
}
W <- sort(unique(x$wave)); est <- lapply(W, function(w) meas(x[x$wave == w, ])); bt <- lapply(W, function(w) boot_of(x[x$wave == w, ])); names(est) <- names(bt) <- W
qq <- function(z) unname(stats::quantile(z, c(.025, .975)))
r22 <- lapply(names(est), function(w) { e <- est[[w]]; b <- bt[[w]]
  expand.grid(region = rownames(e), measure = colnames(e), stringsAsFactors = FALSE) |> dplyr::rowwise() |>
    dplyr::mutate(wave = as.integer(w), estimate = e[region, measure], low = qq(b[region, measure, ])[1], high = qq(b[region, measure, ])[2],
                  households = if (region == "Malawi") sum(x$wave == wave) else sum(x$wave == wave & x$region == region)) |> dplyr::ungroup() }) |>
  dplyr::bind_rows() |> dplyr::relocate(wave)
tab(r22, "RV22_subsidy_region")

# change over time: last wave minus first, and South against Centre in each wave (independent samples, so draws are paired freely)
chg <- function(lab, a, b, ba, bb) tibble::tibble(comparison = lab, difference = a - b, low = qq(ba - bb)[1], high = qq(ba - bb)[2])
f <- names(est)[1]; l <- names(est)[length(est)]
r22d <- lapply(c("reach_pct", "kg_hh", "share_ratio"), function(m) dplyr::bind_rows(
  lapply(rownames(est[[1]]), function(r) chg(paste0(r, ": ", l, " minus ", f), est[[l]][r, m], est[[f]][r, m], bt[[l]][r, m, ], bt[[f]][r, m, ])),
  lapply(names(est), function(w) chg(paste0("South minus Central, ", w), est[[w]]["South", m], est[[w]]["Central", m], bt[[w]]["South", m, ], bt[[w]]["Central", m, ])),
  list(chg(paste0("(South minus Central), ", l, " minus ", f), est[[l]]["South", m] - est[[l]]["Central", m], est[[f]]["South", m] - est[[f]]["Central", m],
           bt[[l]]["South", m, ] - bt[[l]]["Central", m, ], bt[[f]]["South", m, ] - bt[[f]]["Central", m, ]))) |> dplyr::mutate(measure = m, .before = 1)) |> dplyr::bind_rows()
tab(r22d, "RV22d_subsidy_change")

# ---- 3. by district, and how alike two waves are ---------------------------------------------------------------------
DN <- c(`101` = "Chitipa", `102` = "Karonga", `103` = "Nkhata Bay", `104` = "Rumphi", `105` = "Mzimba", `201` = "Kasungu", `202` = "Nkhotakota", `203` = "Ntchisi", `204` = "Dowa",
        `205` = "Salima", `206` = "Lilongwe", `207` = "Mchinji", `208` = "Dedza", `209` = "Ntcheu", `301` = "Mangochi", `302` = "Machinga", `303` = "Zomba", `304` = "Chiradzulu",
        `305` = "Blantyre", `306` = "Mwanza", `307` = "Thyolo", `308` = "Mulanje", `309` = "Phalombe", `310` = "Chikwawa", `311` = "Nsanje", `312` = "Balaka", `313` = "Neno")
r22b <- x |> dplyr::filter(as.character(district) %in% names(DN)) |>                                   # cities and Likoma left out
  dplyr::summarise(households = dplyr::n(), reach_pct = 100 * stats::weighted.mean(reached, w), kg_hh = stats::weighted.mean(kg, w), n_hh = stats::weighted.mean(n, w), .by = c(wave, region, district)) |>
  dplyr::filter(households >= sb$min_hh_district) |> dplyr::mutate(district_name = unname(DN[as.character(district)]), .after = district) |> dplyr::arrange(wave, district)
tab(r22b, "RV22b_subsidy_district")
pr <- utils::combn(W, 2)
alike <- lapply(seq_len(ncol(pr)), function(i) { j <- dplyr::inner_join(r22b[r22b$wave == pr[1, i], c("district", "kg_hh")], r22b[r22b$wave == pr[2, i], c("district", "kg_hh")], by = "district", relationship = "one-to-one")
  tibble::tibble(wave_a = pr[1, i], wave_b = pr[2, i], districts = nrow(j), rank_correlation = stats::cor(j$kg_hh.x, j$kg_hh.y, method = "spearman")) }) |> dplyr::bind_rows()
tab(alike, "RV22f_subsidy_district_rank")

# ---- 4. earlier seasons, as recalled by the household ----------------------------------------------------------------
rec <- function(wave, file, vars) { e <- rd(wave, file); h <- hh_of(wave); id <- as.character(if (wave == "2013") e$y2_hhid else e$case_id); stopifnot(!anyDuplicated(id))
  lapply(names(vars), function(s) { d <- tibble::tibble(id, v = num(e[[vars[[s]]]])) |> dplyr::filter(v %in% 1:2) |> dplyr::inner_join(h, by = "id", relationship = "one-to-one") |> dplyr::filter(!is.na(w))
    dplyr::bind_rows(d, dplyr::mutate(d, region = "Malawi")) |> dplyr::summarise(households = dplyr::n(), reach_pct = 100 * stats::weighted.mean(v == 1, w), .by = region) |>
      dplyr::mutate(asked_in = as.integer(wave), season = s, .before = 1) }) |> dplyr::bind_rows() }
r22c <- dplyr::bind_rows(rec("2013", "AG_MOD_E3_13.dta", c(`2008/09` = "ag_e27a", `2009/10` = "ag_e27b", `2010/11` = "ag_e27c", `2011/12` = "ag_e27d")),
                         rec("2016", "ag_mod_e3.dta", c(`2011/12` = "ag_e27a", `2012/13` = "ag_e27b", `2013/14` = "ag_e27c", `2014/15` = "ag_e27d")))
tab(r22c, "RV22c_subsidy_recall")

# ---- 5. official counts ----------------------------------------------------------------------------------------------
of <- readr::read_csv(p("pfpn_manuscript", "params", "subsidy_official.csv"), show_col_types = FALSE)
r22e <- of |> dplyr::mutate(beneficiaries_pct = 100 * beneficiaries / registered_farm_households, share_beneficiaries = 100 * beneficiaries / sum(beneficiaries),
                            share_households = 100 * registered_farm_households / sum(registered_farm_households), .by = season)
tab(r22e, "RV22e_subsidy_official")
unlink(tmp, recursive = TRUE)
message("03zb done")
# ------------------------------- END OF SCRIPT --------------------------------
