# ==============================================================================
# 03za_nue_probability.R - how often do farmers reach a given PFP-N or AE-N, how high does it go, and how does it compare
#                          with trials? (round 5; descriptive statistics suggested by a colleague, 2026-12-18)
# ------------------------------------------------------------------------------
# What it does
#   1. PFP-N = yield / N rate of fertilised plots (main sample of each source): percentiles 10-95 and the share of plots at or above
#      fixed values, for the IHS (all, per wave, per region), crop cuts (EiA, AIDI), on-farm and on-station trials.
#   2. AE-N = (yield - yield without N) / N rate. Trials: yield without N = mean of the 0 N plots of the same trial. IHS: predicted per
#      plot by the random forest of 03p with N set to 0 (other covariates kept), as nobody has a 0 N yield for a farmer's own plot.
#      The IHS values therefore carry all the noise of a single plot's yield, and are cut to N rates >= nue_probability: ae_min_n.
#   3. Share of IHS plots whose yield reaches the median and the 90th percentile of the trials at a similar N rate (classes of N rate).
#   4. Shares by district (IHS, all waves) and two tests of whether the districts really differ (for the maps of 04z).
#   95% CI: bootstrap over clusters (EA; site for crop cuts; trial for trials). IHS shares use the survey weights.
# Reads   interim/analysis_plots.rds, survey_covariates.rds, rain_jfm_now_plots.rds, rf_ae_model.rds, aidi_crop_cuts.rds,
#         pfpn_compiled/pfpn_unified.rds, pfpn_compiled/raw/carob_agronomy/carob_agronomy_latest-cc.csv; params/config.yml (nue_probability:)
# Writes  tables/RV21_nue_probability.csv (shares), RV21b_nue_percentiles.csv, RV21c_reach_trials.csv,
#         RV21d_nue_probability_district.csv, RV21e_nue_district_pattern.csv (is there a pattern on the map?) (no plot, household or coordinate)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03za_nue_probability.R")   (about 1 minute; after 03p and 01h)
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here", "ranger", "terra"))
#         base packages: stats
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "tibble", "yaml", "here", "ranger", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), rf_ae_data(), trial_tid()
cfg <- load_cfg(); p <- function(...) here::here(...); np <- cfg$nue_probability; nw <- unlist(cfg$filters$n_window_kg_ha); CC <- unlist(cfg$sources$crop_cut_labels)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))

# ---- 1. one table: source, group, cluster, weight, N rate, yield, PFP-N, AE-N ----------------------------------------------------
a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")); key <- c("source", "hhid", "plot_id")
rf <- readRDS(p(cfg$paths$interim, "rf_ae_model.rds")); fo <- rf$forest[["level"]]
x <- rf_ae_data(a, readRDS(p(cfg$paths$interim, "survey_covariates.rds")), readRDS(p(cfg$paths$interim, "rain_jfm_now_plots.rds")), cfg$rf_ae$n_max, cfg$climate$model$crs, rf$field_location)
stopifnot(nrow(x) == rf$n_plots); x0 <- as.data.frame(x)[, rf$features]; x0$N <- 0
x$y0 <- stats::predict(fo, x0, num.threads = 4)$predictions
ihs <- a |> dplyr::filter(!panel, L4) |> dplyr::left_join(as.data.frame(x)[, c(key, "y0")], by = key, relationship = "one-to-one") |>
  dplyr::transmute(src = "IHS", wave = as.character(wave), region = tools::toTitleCase(tolower(as.character(region))), district = adm2, cl = paste(source, ea_id), w = w_cs, N = N_rate, yield, pfp, ae = ifelse(N_rate >= np$ae_min_n, (yield - y0) / N_rate, NA))
saveRDS(ihs, p(cfg$paths$interim, "ihs_plot_efficiency.rds"))             # plot values with community IDs: stays on the PC; for 03zc
eia <- readRDS(p(cfg$paths$unified)) |> dplyr::filter(source == "EiA_2022_survey", crop == cfg$focus_crop, tolower(country) == "malawi") |> dplyr::transmute(src = CC[["eia"]], N = N_fertilizer, yield, lon = longitude, lat = latitude)
aidi <- readRDS(p(cfg$paths$interim, "aidi_crop_cuts.rds")) |> dplyr::transmute(src = CC[["aidi"]], N = N_fertilizer, yield, lon = longitude, lat = latitude)
cc <- dplyr::bind_rows(eia, aidi) |> dplyr::filter(yield > 0, N >= nw[1], N <= nw[2]) |> dplyr::mutate(cl = ifelse(is.finite(lon), paste(round(lon, 3), round(lat, 3)), paste("nosite", dplyr::row_number())), w = 1, pfp = yield / N, ae = NA_real_)
# suppressWarnings: a few text cells in numeric columns that this script does not use
cr <- suppressWarnings(readr::read_csv(p("pfpn_compiled", "raw", "carob_agronomy", "carob_agronomy_latest-cc.csv"), show_col_types = FALSE, guess_max = 1e5,
  col_select = c(dataset_id, trial_id, country, crop, on_farm, planting_date, N_fertilizer, yield, location, latitude, longitude))) |>
  dplyr::filter(country == "Malawi", crop == "maize", yield > 0, !is.na(N_fertilizer), on_farm %in% c(TRUE, FALSE))
pd <- as.character(cr$planting_date); yr <- suppressWarnings(as.integer(substr(pd, 1, 4))); mo <- suppressWarnings(as.integer(substr(pd, 6, 7)))
cr$season <- ifelse(!is.na(mo) & mo >= cfg$covariates$season_start_month, yr + 1L, yr)
cr$cl <- as.character(trial_tid(cr$dataset_id, cr$trial_id, cr$location, cr$latitude, cr$longitude, cr$season, setting = cr$on_farm))
c0 <- cr |> dplyr::filter(N_fertilizer == 0, !dataset_id %in% unlist(cfg$carob$zero_n_exclude)) |> dplyr::summarise(y0 = mean(yield), .by = cl)
tr <- cr |> dplyr::filter(N_fertilizer >= nw[1], N_fertilizer <= nw[2]) |> dplyr::left_join(c0, by = "cl", relationship = "many-to-one") |>
  dplyr::transmute(src = ifelse(on_farm, "On-farm trials", "On-station trials"), cl, w = 1, N = N_fertilizer, yield, pfp = yield / N, ae = (yield - y0) / N)
z <- dplyr::bind_rows(ihs, cc[, names(cc) != "lon" & names(cc) != "lat"], tr) |> as.data.frame(); stopifnot(!anyNA(z$w), !anyNA(z$cl), sum(z$src == "IHS") == cfg$harvest$l4_cross_section_plots)

# ---- 2. shares and percentiles with cluster bootstrap ---------------------------------------------------------------------------
wq <- function(v, w, pr) { o <- order(v); v <- v[o]; cw <- cumsum(w[o]) / sum(w); vapply(pr, function(q) v[which(cw >= q)[1]], numeric(1)) }
PR <- c(.10, .25, .50, .75, .90, .95)
summ <- function(d, grp_type, grp, var, thr) {
  d <- d[!is.na(d[[var]]), ]; if (nrow(d) == 0) return(NULL)
  v <- d[[var]]; w <- d$w; f <- function(i) c(vapply(thr, function(t) 100 * sum(w[i] * (v[i] >= t)) / sum(w[i]), numeric(1)), wq(v[i], w[i], PR))
  e <- f(seq_along(v)); cl <- split(seq_along(v), d$cl); set.seed(cfg$seed)
  bs <- vapply(seq_len(np$boot), function(b) f(unlist(cl[sample.int(length(cl), replace = TRUE)], use.names = FALSE)), numeric(length(e))); q <- apply(bs, 1, stats::quantile, c(.025, .975))
  tibble::tibble(measure = c(pfp = "PFP-N", ae = "AE-N")[[var]], source = d$src[1], group_type = grp_type, group = grp, plots = nrow(d), clusters = length(cl),
                 stat = c(rep("share at or above (%)", length(thr)), rep("percentile", length(PR))), at = c(thr, 100 * PR), estimate = e, low = q[1, ], high = q[2, ])
}
res <- list()
for (s in unique(z$src)) for (v in c("pfp", "ae")) res[[paste(s, v)]] <- summ(z[z$src == s, ], "all", "all", v, unlist(np[[v]]))
h <- z[z$src == "IHS", ]
for (g in c("wave", "region")) for (l in sort(unique(h[[g]]))) for (v in c("pfp", "ae")) res[[paste(g, l, v)]] <- summ(h[h[[g]] %in% l, ], g, l, v, unlist(np[[v]]))
res <- dplyr::bind_rows(res); tab(res[res$stat != "percentile", ], "RV21_nue_probability"); tab(res[res$stat == "percentile", ], "RV21b_nue_percentiles")

# ---- 3. do farmers reach trial yields at a similar N rate? -----------------------------------------------------------------------
br <- unlist(np$n_classes); lab <- paste0(br[-length(br)], "-", br[-1]); z$nc <- cut(z$N, br, labels = lab, right = FALSE, include.lowest = TRUE)
reach <- dplyr::bind_rows(lapply(c("On-farm trials", "On-station trials"), function(s) dplyr::bind_rows(lapply(lab, function(k) {
  t <- z[z$src == s & z$nc %in% k, ]; i <- z[z$src == "IHS" & z$nc %in% k, ]; if (nrow(t) < np$min_trial_plots || nrow(i) == 0) return(NULL)
  sh <- function(q) 100 * sum(i$w * (i$yield >= q)) / sum(i$w)
  tibble::tibble(trials = s, n_class = k, trial_plots = nrow(t), n_trials = dplyr::n_distinct(t$cl), ihs_plots = nrow(i), trial_N_median = stats::median(t$N), ihs_N_median = wq(i$N, i$w, .5),
                 trial_yield_median = stats::median(t$yield), trial_yield_p90 = unname(stats::quantile(t$yield, .9)), ihs_yield_median = wq(i$yield, i$w, .5), ihs_yield_p90 = wq(i$yield, i$w, .9),
                 ihs_reach_median_pct = sh(stats::median(t$yield)), ihs_reach_p90_pct = sh(stats::quantile(t$yield, .9))) }))))
tab(reach, "RV21c_reach_trials")

# ---- 4. IHS by district, all waves together: is there a pattern on the map? (04z) ------------------------------------------------
# A map is worth showing only if districts differ by more than sampling noise AND keep their order from one period to the next:
#   spread    = I2, the part (%) of the variance between district shares that is not sampling noise (random-effects heterogeneity)
#   repeated  = rank correlation of the district shares between two halves of the surveys (2010 + 2013 against 2016 + 2019 + 2024)
hd <- h |> dplyr::mutate(half = ifelse(wave %in% c("2010", "2013"), "early", "late"))
dist1 <- function(d, var, t) { d <- d[!is.na(d[[var]]), ]; A <- rowsum(cbind(d$w * (d[[var]] >= t), d$w), d$cl); nc <- nrow(A); set.seed(cfg$seed)   # sums per cluster: fast bootstrap
  k <- matrix(sample.int(nc, nc * np$boot, replace = TRUE), nc); b <- 100 * colSums(matrix(A[k, 1], nc)) / colSums(matrix(A[k, 2], nc))
  tibble::tibble(plots = nrow(d), clusters = nc, share = 100 * sum(A[, 1]) / sum(A[, 2]), se = stats::sd(b), low = unname(stats::quantile(b, .025)), high = unname(stats::quantile(b, .975)), N_median = wq(d$N, d$w, .5), yield_median = wq(d$yield, d$w, .5)) }
per_dist <- function(q, v, t, lab) { nat <- dist1(q, v, t)$share
  lapply(split(q, q$district), function(z) if (sum(!is.na(z[[v]])) >= np$map_min_plots) dist1(z, v, t)) |> dplyr::bind_rows(.id = "district") |>
    dplyr::mutate(measure = c(pfp = "PFP-N", ae = "AE-N")[[v]], at = t, period = lab, national = nat, differs = low > nat | high < nat, .before = 1) }
MP <- list(pfp = unlist(np$map_pfp), ae = unlist(np$map_ae)); rd <- list(); rc <- list()
for (v in names(MP)) for (t in MP[[v]]) {
  me <- c(pfp = "PFP-N", ae = "AE-N")[[v]]; nat <- dist1(hd, v, t)$share
  a1 <- per_dist(hd, v, t, "all years"); ae <- per_dist(hd[hd$half == "early", ], v, t, "2010 and 2013"); al <- per_dist(hd[hd$half == "late", ], v, t, "2016 to 2024")
  j <- dplyr::inner_join(ae, al, by = "district", relationship = "one-to-one"); I2 <- function(q) { wt <- 1 / pmax(q$se, 0.5)^2; Q <- sum(wt * (q$share - sum(wt * q$share) / sum(wt))^2); 100 * max(0, 1 - (nrow(q) - 1) / Q) }
  wt <- 1 / pmax(a1$se, 0.5)^2; Q <- sum(wt * (a1$share - sum(wt * a1$share) / sum(wt))^2)
  rd[[paste(v, t)]] <- dplyr::bind_rows(a1, ae, al)
  rc[[paste(v, t)]] <- tibble::tibble(measure = me, at = t, national = nat, districts = nrow(a1), share_min = min(a1$share), share_max = max(a1$share), I2 = I2(a1), I2_early = I2(ae), I2_late = I2(al),
    p_heterogeneity = stats::pchisq(Q, nrow(a1) - 1, lower.tail = FALSE), districts_both_halves = nrow(j), rank_early_late = stats::cor(j$share.x, j$share.y, method = "spearman"), p_rank = stats::cor.test(j$share.x, j$share.y, method = "spearman", exact = FALSE)$p.value,
    rank_with_N_rate = stats::cor(a1$share, a1$N_median, method = "spearman"), rank_with_yield = stats::cor(a1$share, a1$yield_median, method = "spearman"))
}
rc <- dplyr::bind_rows(rc) |> dplyr::mutate(clear = I2 >= np$map_i2_min & rank_early_late >= np$map_rank_min & p_rank < 0.05)
tab(dplyr::bind_rows(rd), "RV21d_nue_probability_district"); tab(rc, "RV21e_nue_district_pattern"); print(as.data.frame(rc), digits = 2)

print(as.data.frame(res[res$group_type == "all", ]), digits = 3); print(as.data.frame(res[res$group_type != "all" & res$at %in% c(15, 20, 50, 90), ]), digits = 3); print(as.data.frame(reach), digits = 3)
# ------------------------------- END OF SCRIPT --------------------------------
