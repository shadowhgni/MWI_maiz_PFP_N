# ==============================================================================
# 03k_oxcart_options.R - unshelled ox-cart harvests: options A, B and C
# ------------------------------------------------------------------------------
# What it does
#   Owner comment C69 on draft 2026-12-15_09h; the owner kept option A for the main
#   sample and asked for a narrative on option B. This script gives the numbers.
#   It compares the survey-weighted cross-section trend of PFP-N, yield and N rate
#   (log scale, % per year) under three treatments of unshelled ox-cart harvests:
#     A  main sample: World Bank regional factor x shelling ratio (config)
#     B  unshelled ox-cart harvests dropped
#     C  Central-region unshelled ox-cart converted with the North/South factor
#        (the World Bank file gives 682 kg per unshelled ox-cart in Central and
#        388.44 kg in North and South, while a shelled ox-cart is 468 kg in every
#        region; a cart of cobs cannot weigh more than a cart of grain)
#   by region and nationally, plus the number of plots per wave and the median
#   harvest of ox-cart plots.
# Reads   pfpn_manuscript/params/config.yml
#         pfpn_manuscript/interim/analysis_plots.rds (from 03_analyses.R)
#         pfpn_manuscript/interim/wb_factors/*.dta (World Bank conversion factors)
# Writes  pfpn_manuscript/tables/RV12_oxcart_options.csv (trends; aggregates only)
#         pfpn_manuscript/tables/RV12_oxcart_counts.csv (plots per wave and region)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03k_oxcart_options.R")
#         run by run_all.R as step 03k; under a minute.
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "fixest", "haven"))
#         base packages: stats, tools, utils.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "fixest", "haven")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

cfg <- yaml::read_yaml(here::here("pfpn_manuscript", "params", "config.yml"))
p   <- function(...) here::here(...)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)

# ---- 1. World Bank ox-cart factors (read, not typed) --------------------------------------------------
wbf <- list.files(p("pfpn_manuscript", "interim", "wb_factors"), pattern = "\\.dta$", full.names = TRUE)
if (length(wbf) != 1) stop("expected one World Bank factor file in interim/wb_factors, found ", length(wbf), call. = FALSE)
w <- haven::as_factor(haven::read_dta(wbf))
ox_f <- w |>
  dplyr::filter(grepl("MAIZE", toupper(as.character(crop_code))), unit_name == "OX-CART",
                grepl("Unshelled", as.character(condition))) |>
  dplyr::summarise(kg = unique(conversion), .by = region)
stopifnot(nrow(ox_f) == 3)                                     # one factor per region, same for all maize types
f_central <- ox_f$kg[ox_f$region == "Central"]
f_other   <- unique(ox_f$kg[ox_f$region != "Central"])
stopifnot(length(f_other) == 1)
say("unshelled ox-cart factor: Central ", f_central, " kg; North/South ", f_other, " kg")

# ---- 2. Main-sample cross-section plots --------------------------------------------------------------
d <- readRDS(p("pfpn_manuscript", "interim", "analysis_plots.rds")) |>
  dplyr::filter(L4 %in% TRUE, !panel) |>
  dplyr::mutate(t = wave - 2010, ea_w = paste(source, ea_id), region = tools::toTitleCase(tolower(region)),
                ox = flag_unshelled %in% TRUE & unit_group %in% "ox-cart")
stopifnot(all(c("pfp", "yield", "N_rate", "w_cs") %in% names(d)))
k <- d$ox & d$region == "Central"
dc <- d
dc$pfp[k]   <- dc$pfp[k]   * f_other / f_central                 # harvest scales PFP-N and yield alike
dc$yield[k] <- dc$yield[k] * f_other / f_central
opts <- list(`A main (regional factors)` = d, `B unshelled ox-cart dropped` = d[!d$ox, ],
             `C Central ox-cart at North/South factor` = dc)

# ---- 3. Trends ----------------------------------------------------------------------------------------
trend <- function(x, y) {
  m <- fixest::feols(stats::as.formula(paste0("log(", y, ") ~ t")), x, weights = ~w_cs, cluster = ~ea_w, notes = FALSE)
  ci <- stats::confint(m)["t", ]
  data.frame(n = stats::nobs(m), pct = 100 * (exp(stats::coef(m)[["t"]]) - 1),
             pct_low = 100 * (exp(ci[[1]]) - 1), pct_high = 100 * (exp(ci[[2]]) - 1))
}
out <- list()
for (o in names(opts)) for (r in c("Malawi", "North", "Central", "South")) for (y in c("pfp", "yield", "N_rate")) {
  x <- opts[[o]]; if (r != "Malawi") x <- x[x$region == r, ]
  out[[length(out) + 1]] <- cbind(data.frame(option = o, region = r, outcome = c(pfp = "PFP-N", yield = "yield", N_rate = "N rate")[[y]]), trend(x, y))
}
out <- dplyr::bind_rows(out)
readr::write_csv(out, p(cfg$paths$tables, "RV12_oxcart_options.csv"))

cnt <- d |>
  dplyr::summarise(plots = dplyr::n(), oxcart_unshelled = sum(ox), share_oxcart = mean(ox), .by = c(wave, region)) |>
  dplyr::arrange(wave, region)
readr::write_csv(cnt, p(cfg$paths$tables, "RV12_oxcart_counts.csv"))
say("ox-cart options written: ", nrow(out), " trends; Central share of unshelled ox-cart plots ",
    round(mean(d$region[d$ox] == "Central"), 2))
print(out[out$outcome == "PFP-N", ], digits = 3)

# ------------------------------- END OF SCRIPT --------------------------------
