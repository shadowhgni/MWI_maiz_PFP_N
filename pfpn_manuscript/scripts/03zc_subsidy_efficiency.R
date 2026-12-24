# ======================================================================================================================
# 03zc_subsidy_efficiency.R - does subsidised fertilizer go where N returns more grain? (owner DH 2026-12-24; PERSONAL REPORT ONLY, not in the NF paper)
#
# What it does
#   Puts next to each other, by region and by district in every survey wave: subsidised fertilizer per farm household, PFP-N, AE-N and
#   yield of the fertilized maize plots, and the share of farm households short of food at some time in the last 12 months. Then:
#   1. region values with 95% CI (bootstrap of enumeration areas within wave and region);
#   2. district values;
#   3. rank correlation (Spearman) between subsidy and each measure over districts, per wave, with 95% CI (Fisher z, standard error
#      1.03 / sqrt(n - 3)) and p; the same after taking out region means of the ranks; and the 2024 subsidy against the values of EARLIER waves
#      (a link that only exists in the same season can come from the weather or from the subsidy itself);
#   4. the mean AE-N and PFP-N of the places served, if every region kept its all-wave value and only the regional shares of the fertilizer changed.
#   PFP-N = yield / N rate. AE-N = (yield - predicted yield without N) / N rate, plots with at least config nue_probability: ae_min_n kg N/ha.
# Reads   interim/subsidy_households.rds (03zb), interim/ihs_plot_efficiency.rds (03za), params/config.yml (subsidy, subsidy_link)
# Writes  tables/RV23_subsidy_efficiency_region.csv, RV23b_subsidy_efficiency_district.csv, RV23c_subsidy_efficiency_rank.csv,
#         RV23d_subsidy_allocation.csv. No household or community is identified.
# Run     open R in the project folder PFP_N_MWI, then  source("pfpn_manuscript/scripts/03zc_subsidy_efficiency.R")   (about 1 minute)
#         Worked example: in RV23c, subsidy_wave = 2024, value_waves = 2024, measure = pfp_gm gives the link between subsidy and PFP-N in 2024.
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here")); base packages stats
# ======================================================================================================================
rm(list = ls())
for (k in c("dplyr", "readr", "tibble", "yaml", "here")) if (!requireNamespace(k, quietly = TRUE)) stop("Package missing: install.packages(\"", k, "\")")
p <- function(...) here::here(...); cfg <- yaml::read_yaml(p("pfpn_manuscript", "params", "config.yml")); lk <- cfg$subsidy_link; set.seed(cfg$seed)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
s <- readRDS(p(cfg$paths$interim, "subsidy_households.rds")); h <- as.data.frame(readRDS(p(cfg$paths$interim, "ihs_plot_efficiency.rds"))); h$wave <- as.integer(h$wave)
REG <- c("North", "Central", "South"); W <- sort(unique(s$wave)); stopifnot(all(h$region %in% REG), all(s$region %in% REG), setequal(W, unique(h$wave)))
DN <- readr::read_csv(p(cfg$paths$tables, "RV22b_subsidy_district.csv"), show_col_types = FALSE) |> dplyr::distinct(district, district_name, region)   # code -> name (03zb)
wm <- function(v, w) { k <- !is.na(v); sum(v[k] * w[k]) / sum(w[k]) }; gm <- function(v, w) exp(wm(log(v), w))
wmed <- function(v, w) { k <- !is.na(v); o <- order(v[k]); v[k][o][which(cumsum(w[k][o]) >= sum(w[k]) / 2)[1]] }
plot_vals <- function(b) c(pfp_gm = gm(b$pfp, b$w), pfp_median = wmed(b$pfp, b$w), ae_mean = wm(b$ae, b$w), ae_median = wmed(b$ae, b$w), yield_gm = gm(b$yield, b$w))
hh_vals <- function(a) c(kg_hh = wm(a$kg, a$w), food_short_pct = 100 * wm(as.numeric(a$food_short), a$w))

# ---- 1. regions and 4. allocation, with bootstrap -------------------------------------------------------------------
all_vals <- function(s, h) {
  o <- list()
  for (w in W) for (r in REG) o[[paste(w, r, sep = "|")]] <- c(hh_vals(s[s$wave == w & s$region == r, ]), share_kg = 100 * sum((s$kg * s$w)[s$wave == w & s$region == r]) / sum((s$kg * s$w)[s$wave == w]), plot_vals(h[h$wave == w & h$region == r, ]))
  for (r in REG) o[[paste("all waves", r, sep = "|")]] <- plot_vals(h[h$region == r, ])
  fx <- vapply(REG, function(r) o[[paste("all waves", r, sep = "|")]][c("ae_mean", "pfp_gm")], numeric(2))
  for (w in W) { sh <- vapply(REG, function(r) o[[paste(w, r, sep = "|")]][["share_kg"]], numeric(1)) / 100; o[[paste(w, "allocation", sep = "|")]] <- stats::setNames(as.vector(fx %*% sh), c("ae_places_served", "pfp_places_served")) }
  o[["change|allocation"]] <- o[[paste(max(W), "allocation", sep = "|")]] - o[[paste(min(W), "allocation", sep = "|")]]
  unlist(lapply(names(o), function(n) stats::setNames(o[[n]], paste(n, names(o[[n]]), sep = "|"))))
}
s <- as.data.frame(s)[, c("wave", "region", "district", "ea", "w", "kg", "food_short")]; e <- all_vals(s, h)
groups <- function(d, id) { k <- split(seq_len(nrow(d)), paste(d$wave, d$region, d[[id]], sep = "|")); split(k, sub("^([^|]*\\|[^|]*)\\|.*$", "\\1", names(k))) }
draw <- function(g) unlist(lapply(g, function(k) unlist(k[sample.int(length(k), replace = TRUE)], use.names = FALSE)), use.names = FALSE)
gs <- groups(s, "ea"); gh <- groups(h, "cl")
B <- vapply(seq_len(lk$boot), function(i) { if (i %% 100 == 0) message("bootstrap ", i, " of ", lk$boot); all_vals(s[draw(gs), ], h[draw(gh), ])[names(e)] }, numeric(length(e)))
q <- apply(B, 1, stats::quantile, c(.025, .975), na.rm = TRUE); k <- do.call(rbind, strsplit(names(e), "|", fixed = TRUE))
res <- tibble::tibble(wave = k[, 1], region = k[, 2], measure = k[, 3], estimate = unname(e), low = q[1, ], high = q[2, ])
nn <- dplyr::bind_rows(dplyr::count(s, wave, region, name = "n") |> dplyr::mutate(what = "households"), dplyr::count(h, wave, region, name = "n") |> dplyr::mutate(what = "plots")) |> dplyr::mutate(wave = as.character(wave))
n_of <- function(w, r, m) { u <- if (m %in% c("kg_hh", "food_short_pct", "share_kg")) "households" else "plots"; sum(nn$n[nn$what == u & nn$region == r & (nn$wave == w | w == "all waves")]) }
tab(res[res$region != "allocation", ] |> dplyr::rowwise() |> dplyr::mutate(n = n_of(wave, region, measure)) |> dplyr::ungroup(), "RV23_subsidy_efficiency_region")
tab(res[res$region == "allocation", ] |> dplyr::transmute(shares_of = ifelse(wave == "change", paste(max(W), "minus", min(W)), wave), measure, estimate, low, high), "RV23d_subsidy_allocation")

# ---- 2. districts ----------------------------------------------------------------------------------------------------
s$district_name <- DN$district_name[match(s$district, DN$district)]                       # cities and Likoma have no name here: left out, as in RV22b
dist_vals <- function(sw, ph, hw) {                                                       # sw: subsidy; ph: food shortage; hw: plots
  d <- intersect(names(which(table(sw$district_name) >= cfg$subsidy$min_hh_district)), names(which(table(hw$district) >= lk$min_plots_district)))
  lapply(d, function(i) { a <- sw[sw$district_name %in% i, ]; b <- hw[hw$district == i, ]; f <- ph[ph$district_name %in% i, ]
    tibble::tibble(district = i, region = DN$region[match(i, DN$district_name)], households = nrow(a), plots = nrow(b), kg_hh = wm(a$kg, a$w), food_short_pct = 100 * wm(as.numeric(f$food_short), f$w), !!!plot_vals(b)) }) |> dplyr::bind_rows()
}
dd <- lapply(W, function(w) dplyr::mutate(dist_vals(s[s$wave == w, ], s[s$wave == w, ], h[h$wave == w, ]), wave = w, .before = 1)) |> dplyr::bind_rows(); tab(dd, "RV23b_subsidy_efficiency_district")

# ---- 3. rank correlations over districts ------------------------------------------------------------------------------
M <- c("pfp_gm", "ae_mean", "yield_gm", "food_short_pct")
rank_of <- function(z, sw, vw) lapply(M, function(m) {
  r <- stats::cor(z$kg_hh, z[[m]], method = "spearman"); n <- nrow(z); ci <- tanh(atanh(r) + c(-1, 1) * stats::qnorm(.975) * 1.03 / sqrt(n - 3))
  wi <- function(v) stats::resid(stats::lm(rank(v) ~ z$region))
  tibble::tibble(subsidy_wave = sw, value_waves = vw, measure = m, districts = n, rank_correlation = r, low = ci[1], high = ci[2],
                 p = suppressWarnings(stats::cor.test(z$kg_hh, z[[m]], method = "spearman", exact = FALSE)$p.value), within_regions = stats::cor(wi(z$kg_hh), wi(z[[m]]))) }) |> dplyr::bind_rows()
L <- max(W); s1 <- s[s$wave == L, ]
rk <- dplyr::bind_rows(lapply(W, function(w) rank_of(dd[dd$wave == w, ], w, as.character(w))) |> dplyr::bind_rows(),
                       rank_of(dist_vals(s1, s[s$wave < L, ], h[h$wave < L, ]), L, paste0(min(W), "-", max(W[W < L]))))
tab(rk, "RV23c_subsidy_efficiency_rank")
print(as.data.frame(rk), digits = 2); print(as.data.frame(res[res$region == "allocation" | res$wave == "all waves", ]), digits = 3); message("03zc done")
# ------------------------------- END OF SCRIPT --------------------------------
