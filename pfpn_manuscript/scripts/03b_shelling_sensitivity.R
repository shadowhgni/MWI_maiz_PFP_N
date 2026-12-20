# ==============================================================================
# 03b_shelling_sensitivity.R - how the PFP-N trend depends on the conversion of
#                              unshelled maize (cobs) to grain
# ------------------------------------------------------------------------------
# What it does
#   Main assumption (decision H2r, owner DH, 2026-12-09): an unshelled harvest
#   is converted with the World Bank kg-per-unit factor for unshelled maize
#   (e.g. a 50 kg bag of cobs = 44.3 kg, an ox-cart of cobs = 388 kg, national
#   medians), then multiplied by a shelling ratio of 0.75 (grain / cob weight).
#   This script tests that assumption:
#   1. Table of the World Bank maize factors, shelled vs unshelled, per unit
#      (the source the manuscript cites for the assumption).
#   2. Full rebuild of the analysis sample (02_build_sample.R in sensitivity
#      mode, one fresh R process per ratio) for every shelling ratio in
#      cfg harvest$sensitivity_grid. The ratio moves yields, so it also moves the
#      yield cap and the area rules; a rebuild keeps all of that consistent.
#   3. For each ratio, trend in log PFP-N per decade (cross-sections weighted and
#      unweighted; IHPS panel with household fixed effects, weighted), for three
#      samples: all main-sample plots (L4); L4 without unshelled harvests measured
#      in ox-carts (the loosest volume unit); L4 without any unshelled harvest.
#   4. Survey-implied ratio: at the main ratio, the factor that would bring
#      unshelled plots to the yield of shelled plots in the same EA and wave
#      (log yield on an unshelled dummy, EA x wave fixed effects, controls N rate,
#      plot area, hybrid), per harvest unit.
# Reads   pfpn_manuscript/params/config.yml; IHPS v07 zip (World Bank factors);
#         pfpn_manuscript/interim/analysis_plots.rds (main build, from 02)
# Writes  pfpn_manuscript/interim/sens/analysis_plots_srNNN.rds (NOT in git)
#         pfpn_manuscript/tables/S_wb_maize_factors.csv
#         pfpn_manuscript/tables/S_shelling_sensitivity.csv
#         pfpn_manuscript/tables/S_unshelled_implied_ratio.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03b_shelling_sensitivity.R")
#         about 1 minute per ratio (12 ratios). Sys.setenv(PFPN_REUSE_SENS = 1) before
#         source() skips ratios whose rebuilt file already exists.
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "fixest", "haven", "tibble", "stringr"))
#         base packages: stats, utils. Run 02_build_sample.R first.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "fixest", "haven", "tibble", "stringr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg   <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p     <- function(...) here::here(...)
say   <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
reuse <- nzchar(Sys.getenv("PFPN_REUSE_SENS"))   # set PFPN_REUSE_SENS=1 to skip ratios already rebuilt
set.seed(cfg$seed)
r_main <- cfg$harvest$shelling_ratio
grid   <- cfg$harvest$sensitivity_grid
stopifnot(r_main %in% grid, all(grid > 0 & grid <= 1))

# ---- 1. World Bank maize factors: shelled vs unshelled per unit ---------------
zip <- p("pfpn_compiled", "raw", "lsms", "panel_zips", "MWI_2010-2019_IHPS_v07_M_Stata.zip")
ent <- grep("ihs_seasonalcropconversion_factor_2020\\.dta$", utils::unzip(zip, list = TRUE)$Name, value = TRUE)
if (length(ent) != 1) stop("WB conversion factor file not found in ", zip)
wb_path <- utils::unzip(zip, files = ent, exdir = p(cfg$paths$interim, "wb_factors"), junkpaths = TRUE, overwrite = TRUE)
wb <- haven::as_factor(haven::read_dta(wb_path)) |>
  dplyr::filter(stringr::str_detect(toupper(crop_code), "MAIZE")) |>
  dplyr::mutate(cond = ifelse(grepl("^U", condition), "unshelled", "shelled"))
wb_tab <- wb |>
  dplyr::summarise(kg_median = stats::median(conversion), kg_min = min(conversion), kg_max = max(conversion),
                   n_region_variety = dplyr::n(), .by = c(unit_name, cond))
wb_w <- dplyr::full_join(wb_tab |> dplyr::filter(cond == "shelled") |> dplyr::select(-cond),
                         wb_tab |> dplyr::filter(cond == "unshelled") |> dplyr::select(-cond),
                         by = "unit_name", suffix = c("_shelled", "_unshelled"), relationship = "one-to-one") |>
  dplyr::mutate(unshelled_over_shelled = round(kg_median_unshelled / kg_median_shelled, 2),
                grain_from_unshelled_main = round(kg_median_unshelled * r_main, 1),
                source = paste0("World Bank LSMS, Malawi IHPS 2010-2019 v07, file ", basename(ent),
                                ", variable 'conversion' (KG-Equivalent Weight For Region-Crop-Unit-Condition Combo);",
                                " medians over IHS regions and maize types"))
readr::write_csv(wb_w, p(cfg$paths$tables, "S_wb_maize_factors.csv"))
say("World Bank maize factors written (", nrow(wb_w), " units)")

# ---- 2. Rebuild the sample for each shelling ratio ---------------------------
rscript   <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
build_r   <- p(cfg$paths$interim, "sens", "run_02.R")   # child Rscript inherits PFPN_VARIANT, so 02 writes to the same (variant) interim
dir.create(dirname(build_r), showWarnings = FALSE, recursive = TRUE)
writeLines("source(here::here('pfpn_manuscript', 'scripts', '02_build_sample.R'))", build_r)
sens_file <- function(r) p(cfg$paths$interim, "sens", sprintf("analysis_plots_sr%03d.rds", round(100 * r)))
t0 <- Sys.time()
for (i in seq_along(grid)) {
  r <- grid[i]
  if (reuse && file.exists(sens_file(r))) { say("ratio ", r, ": reuse existing build"); next }
  if (file.exists(sens_file(r))) file.remove(sens_file(r))   # regenerable output of this loop
  # system2(env = ) is ignored on Windows: set the variable here, the child process inherits it
  Sys.setenv(PFPN_SHELLING_RATIO = r)
  st <- system2(rscript, shQuote(build_r), stdout = FALSE, stderr = FALSE)
  Sys.unsetenv("PFPN_SHELLING_RATIO")
  if (st != 0 || !file.exists(sens_file(r))) stop("rebuild failed for shelling ratio ", r,
                                                  " (run 02 after Sys.setenv(PFPN_SHELLING_RATIO = ", r, ") to see the error)")
  el <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
  say(sprintf("ratio %.2f rebuilt (%d of %d); %.1f min elapsed, about %.1f min left", r, i, length(grid), el, el / i * (length(grid) - i)))
}

# ---- 3. Trends per ratio and sample ------------------------------------------
fit <- function(dat, is_panel, weighted) {
  dat <- dat |> dplyr::mutate(decade = (wave - 2010) / 10, ea_w = paste(wave, ea_id))
  wcol <- if (is_panel) "w_panel" else "w_cs"
  if (weighted) dat <- dat |> dplyr::filter(!is.na(.data[[wcol]]))
  m <- if (is_panel) {
    fixest::feols(log_pfp ~ decade | panel_case_id, dat, weights = if (weighted) ~w_panel else NULL,
                  cluster = ~panel_case_id, notes = FALSE)
  } else {
    fixest::feols(log_pfp ~ decade, dat, weights = if (weighted) ~w_cs else NULL, cluster = ~ea_w, notes = FALSE)
  }
  ci <- unlist(stats::confint(m)["decade", ])
  tibble::tibble(plots = stats::nobs(m), estimate = stats::coef(m)[["decade"]], ci_low = ci[[1]], ci_high = ci[[2]])
}
samples <- list("all L4 plots" = function(d) d,
                "unshelled ox-cart harvests dropped" = function(d) d |> dplyr::filter(!(flag_unshelled & unit_group == "ox-cart")),
                "all unshelled harvests dropped" = function(d) d |> dplyr::filter(!flag_unshelled))
specs <- list(list(panel = FALSE, w = TRUE), list(panel = FALSE, w = FALSE), list(panel = TRUE, w = TRUE))
res <- list()
for (r in grid) {
  d <- readRDS(sens_file(r)) |> dplyr::filter(L4)
  stopifnot("unit_group" %in% names(d))
  for (s in names(samples)) {
    ds <- samples[[s]](d)
    for (sp in specs) {
      dd <- ds |> dplyr::filter(panel == sp$panel)
      res[[length(res) + 1]] <- fit(dd, sp$panel, sp$w) |>
        dplyr::mutate(shelling_ratio = r, sample = s,
                      design = if (sp$panel) "IHPS panel, household FE" else "cross-sections",
                      weighted = sp$w, unshelled_share = mean(dd$flag_unshelled))
    }
  }
}
verdict <- function(lo, hi) dplyr::case_when(hi < 0 ~ "decline", lo > 0 ~ "increase", .default = "no trend")
sens_tab <- dplyr::bind_rows(res) |>
  dplyr::mutate(pct_per_decade = 100 * (exp(estimate) - 1), pct_low = 100 * (exp(ci_low) - 1),
                pct_high = 100 * (exp(ci_high) - 1), verdict = verdict(ci_low, ci_high),
                main_ratio = shelling_ratio == r_main) |>
  dplyr::relocate(shelling_ratio, sample, design, weighted)
readr::write_csv(sens_tab, p(cfg$paths$tables, "S_shelling_sensitivity.csv"))
say("sensitivity table written: ", nrow(sens_tab), " rows")

# ---- 4. Survey-implied ratio per harvest unit (main build) -------------------
d <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |>
  dplyr::filter(L4, yield > 0) |>
  dplyr::mutate(ea_w = paste(wave, ea_id), ly = log(yield), la = log(area_ha), ux = as.integer(flag_unshelled))
stopifnot("unit_group" %in% names(d))
imp <- lapply(c("all units", "ox-cart", "50 kg bag", "kilogram", "other unit"), function(g) {
  s <- if (g == "all units") d else d |> dplyr::filter(!flag_unshelled | unit_group == g)
  if (sum(s$ux) < 20) return(NULL)
  m <- fixest::feols(ly ~ ux + log1p(N_rate) + la + hybrid | ea_w, s, cluster = ~ea_w, notes = FALSE)
  ci <- unlist(stats::confint(m)["ux", ])
  tibble::tibble(unshelled_unit = g, unshelled_plots = sum(s$ux), plots = stats::nobs(m),
                 extra_factor = exp(-stats::coef(m)[["ux"]]), extra_low = exp(-ci[[2]]), extra_high = exp(-ci[[1]])) |>
    dplyr::mutate(implied_grain_per_wb_cob = r_main * extra_factor,
                  implied_low = r_main * extra_low, implied_high = r_main * extra_high)
}) |> dplyr::bind_rows()
readr::write_csv(imp, p(cfg$paths$tables, "S_unshelled_implied_ratio.csv"))
print(as.data.frame(imp), digits = 3)
say("done")

# ------------------------------- END OF SCRIPT --------------------------------
