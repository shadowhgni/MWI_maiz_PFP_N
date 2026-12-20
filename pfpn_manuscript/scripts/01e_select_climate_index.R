# ==============================================================================
# 01e_select_climate_index.R - choose the rainfall / water-stress index by evidence
# ------------------------------------------------------------------------------
# What it does (decide-by-evidence; criteria fixed BEFORE looking at results)
#   Candidates: 9 indices from 01d = {spi, spei, anom} x {JF, JFM, DJFMA}.
#   Task: the index must explain the season-to-season swings in maize yield,
#   which is its job in the controlled trend. Test = leave-one-season-out
#   (LOSO) prediction of log yield on main-sample (L4) plots:
#       log_yield ~ index + index^2 | district          (fixest::feols)
#   fitted without one season, predicted for that season, for every season.
#   Criterion 1 (primary): pooled out-of-season RMSE of log yield (lower = better).
#   Criterion 2 (reported): RMSE gain over the same model without climate.
#   Tie rule: indices within 0.5% of the best RMSE are tied; among tied ones
#   prefer SPEI (includes evaporative demand), then the shorter window.
#   The losers stay available: set climate: main_index in config.yml.
#   Robustness reported: same test on log PFP-N.
# Reads   pfpn_manuscript/interim/analysis_plots.rds, climate_covariates.rds
# Writes  pfpn_manuscript/tables/S_climate_index_selection.csv
#         pfpn_manuscript/decisions/climate_index_selection.yml (choice + criteria)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/01e_select_climate_index.R")   (< 1 min)
# Needs   install.packages(c("dplyr", "fixest", "yaml", "here", "readr", "tibble", "purrr"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "fixest", "yaml", "here", "readr", "tibble", "purrr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
key <- c("source", "hhid", "plot_id")

a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
cl <- readRDS(p(cfg$paths$interim, "climate_covariates.rds"))
cand <- grep("^(spi|spei|anom)_", names(cl), value = TRUE)
d <- a |> dplyr::filter(L4) |>
  dplyr::select(dplyr::all_of(key), wave, adm2, yield, pfp) |>
  dplyr::inner_join(cl |> dplyr::select(dplyr::all_of(c(key, "season", cand))), by = key, relationship = "one-to-one") |>
  dplyr::mutate(log_yield = log(yield), log_pfp = log(pfp)) |>
  dplyr::filter(is.finite(log_yield), !is.na(adm2), dplyr::if_all(dplyr::all_of(cand), ~ !is.na(.x)))
seasons <- sort(unique(d$season))
seasons <- seasons[vapply(seasons, function(s) sum(d$season == s), numeric(1)) >= 100]   # held-out seasons with >= 100 plots
message("plots: ", nrow(d), "; held-out seasons: ", paste(seasons, collapse = ", "))

loso <- function(y, x) {
  f <- if (is.null(x)) stats::as.formula(paste(y, "~ 1 | adm2")) else stats::as.formula(paste0(y, " ~ ", x, " + I(", x, "^2) | adm2"))
  err <- purrr::map(seasons, function(s) {
    tr <- d[d$season != s, ]; te <- d[d$season == s, ]
    m <- fixest::feols(f, tr, notes = FALSE)
    pr <- stats::predict(m, newdata = te)
    te[[y]] - pr
  }) |> unlist()
  sqrt(mean(err^2, na.rm = TRUE))
}
res <- purrr::map(c(log_yield = "log_yield", log_pfp = "log_pfp"), function(y) {
  base <- loso(y, NULL)
  tibble::tibble(outcome = y, index = cand, rmse = vapply(cand, function(x) loso(y, x), numeric(1)), rmse_no_climate = base) |>
    dplyr::mutate(gain_pct = 100 * (rmse_no_climate - rmse) / rmse_no_climate)
}) |> dplyr::bind_rows() |>
  dplyr::mutate(family = sub("_.*", "", index), window = sub("^[a-z]+_", "", index),
                win_len = c(JF = 2, JFM = 3, DJFMA = 5)[window], plots = nrow(d))
ry <- res |> dplyr::filter(outcome == "log_yield") |>
  dplyr::mutate(tied = rmse <= min(rmse) * 1.005) |>
  dplyr::arrange(dplyr::desc(tied), dplyr::desc(family == "spei"), win_len, rmse)
pick <- ry$index[1]
res <- res |> dplyr::left_join(ry |> dplyr::select(index, tied), by = "index") |>
  dplyr::mutate(selected = index == pick) |> dplyr::arrange(outcome, rmse)
readr::write_csv(res |> dplyr::mutate(dplyr::across(c(rmse, rmse_no_climate, gain_pct), ~ round(.x, 4))),
                 p(cfg$paths$tables, "S_climate_index_selection.csv"))
yaml::write_yaml(list(date = format(Sys.Date()), decided_by = "evidence rule agreed with DH (owner: 'whichever is best')",
                      criterion = "lowest leave-one-season-out RMSE of log maize yield; ties within 0.5% -> SPEI, then shorter window",
                      selected = pick, candidates = cand, plots = nrow(d), seasons_held_out = seasons,
                      table = file.path(cfg$paths$tables, "S_climate_index_selection.csv")),
                 p(cfg$paths$decisions_out, "climate_index_selection.yml"))   # a variant writes its own record, never the main decisions/
print(as.data.frame(res))
message("selected: ", pick)

# ------------------------------- END OF SCRIPT --------------------------------
