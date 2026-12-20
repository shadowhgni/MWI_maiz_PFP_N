# ==============================================================================
# 03g_burke_type.R - "What would Burke et al. (2022, World Development) report
#                    with the national surveys?" A production function in their
#                    style, fitted on the IHS plots of each round (owner, 2026-12-14)
# ------------------------------------------------------------------------------
# What it does
#   Burke, Jayne & Snapp (2022) fit, on a field panel with yield cuts, a yield
#   function that is quadratic in N, with separate coefficients on low- and
#   high-carbon soils (threshold found by a grid search that minimises the sum
#   of squared errors), field effects (correlated random effects) and controls.
#   They report the "average treatment effect" of N per kg (kg grain / kg N).
#   Here, as close as the national surveys allow:
#     yield = b0 + b1 N + b2 N^2 + c1 OPV + c1h hybrid + c2 OM_used + c3 log(area) + c4 rain_JFM
#             + location effect + error,   separately on low- and high-SOC soils
#   - soil regime: SoilGrids 0-5 cm soil organic carbon (SOC, g/kg) at the plot
#     location stands in for their POXC (not measured in the surveys); threshold
#     by grid search between quantiles (config burke_type: soc_grid_q)
#   - location effect: enumeration-area fixed effects in the cross-sections (the
#     surveys do not follow fields); household-lineage correlated random effects
#     (Mundlak means) in the panel, pooled over rounds with round effects
#   - not available: weeding timing, weediness, continuous maize, P rate, slope
#   Reported per round, over fertilised plots (survey weights):
#     AE-N  = mean of [y(N) - y(0)] / N = b1 + b2 N    (what Burke call the average effect)
#     MPP   = mean of dy/dN = b1 + 2 b2 N              (marginal product at the farmer's rate)
#   with 95% intervals from an EA-clustered bootstrap (config burke_type: boot_B).
# Reads   pfpn_manuscript/interim/analysis_plots.rds, climate_covariates.rds (01d), survey_covariates.rds (01c);
#         SoilGrids SOC raster (config revision: soil_soc); config.yml
# Writes  pfpn_manuscript/tables/B1_burke_type_ae.csv     (AE-N and MPP per round and design)
#         pfpn_manuscript/tables/B1_burke_type_coefs.csv  (coefficients per round and regime)
#         pfpn_manuscript/tables/B1_burke_type_threshold.csv (SSE over the SOC grid)
#         pfpn_manuscript/tables/B1_burke_type_threshold_sens.csv (AE per round at fixed SOC thresholds)
#         logs/run_log.txt, logs/errors.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03g_burke_type.R")     (about 2-5 min)
# Needs   install.packages(c("dplyr", "fixest", "terra", "yaml", "here", "readr", "tibble"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "fixest", "terra", "yaml", "here", "readr", "tibble")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
bc  <- cfg$burke_type
p   <- function(...) here::here(...)
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03g_burke_type] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "03g_burke_type.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
set.seed(cfg$seed); t0 <- Sys.time(); key <- c("source", "hhid", "plot_id")

# ---- 1. sample: sole maize, fertilised plots of the main sample + unfertilised plots (as the AE analysis)
a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
cl <- readRDS(p(cfg$paths$interim, "climate_covariates.rds"))[, c(key, "rain_mm_JFM")]
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))[, c(key, "improved", "seed")]
d <- a |>
  dplyr::left_join(cl, by = key, relationship = "one-to-one") |>
  dplyr::left_join(sv, by = key, relationship = "one-to-one") |>
  dplyr::filter(sole, !is.na(yield), yield > 0, !is.na(area_ha), area_ha > 0, (N_kg == 0) | L4) |>
  dplyr::mutate(N = dplyr::if_else(N_kg > 0, N_rate, 0), N2 = N^2, log_area = log(area_ha),
                OM_used = as.numeric(dplyr::coalesce(as.logical(OM_used), FALSE)),
                improved = as.numeric(dplyr::coalesce(as.logical(improved), as.logical(hybrid), FALSE)),
                # seed classes (owner 2026-12-15, comment C46); unmatched plots: hybrid flag of the compile, else local
                seed = dplyr::coalesce(as.character(seed), dplyr::if_else(as.logical(hybrid) %in% TRUE, "hybrid", "local")),
                seed_OPV = as.numeric(seed == "OPV"), seed_hybrid = as.numeric(seed == "hybrid"),
                rain100 = rain_mm_JFM / 100, ea_w = paste(source, ea_id))
soc <- terra::rast(p(cfg$revision$soil_soc))
d$soc <- terra::extract(soc, cbind(d$lon, d$lat))[, 1]
drop <- is.na(d$soc) | is.na(d$rain100)
if (any(drop)) {
  log_err("sample", "no SOC or rainfall", paste(sum(drop), "plots without location (no SOC / rainfall): excluded"))
  say("excluded (no location for SOC / rainfall): ", sum(drop), " plots")
}
d <- d[!drop, ]
cs <- d[!d$panel, ]; pn <- d[d$panel, ]
say("cross-sections: ", nrow(cs), " plots (", sum(cs$N > 0), " fertilised); panel: ", nrow(pn), " plots")

ctrl <- "seed_OPV + seed_hybrid + OM_used + log_area + rain100"
f_cs <- stats::as.formula(paste("yield ~ N + N2 +", ctrl, "| ea_w"))

# ---- 2. SOC threshold: grid search, minimum total SSE of the two-regime model (pooled cross-sections, round x EA effects)
qs <- seq(bc$soc_grid_q[1], bc$soc_grid_q[2], by = bc$soc_grid_q[3])
grid <- unique(stats::quantile(cs$soc, qs, names = FALSE))
f_thr <- stats::as.formula(paste("yield ~ N + N2 +", ctrl, "| ea_w + wave"))
sse <- vapply(grid, function(h) {
  lo <- cs[cs$soc <= h, ]; hi <- cs[cs$soc > h, ]
  sum(stats::resid(fixest::feols(f_thr, lo, notes = FALSE, warn = FALSE))^2) +
    sum(stats::resid(fixest::feols(f_thr, hi, notes = FALSE, warn = FALSE))^2)
}, numeric(1))
h <- grid[which.min(sse)]
readr::write_csv(tibble::tibble(soc_threshold = grid, sse = sse, chosen = grid == h), p(cfg$paths$tables, "B1_burke_type_threshold.csv"))
say("SOC threshold (min SSE): ", round(h, 1), " g/kg; plots below: ", sum(cs$soc <= h), ", above: ", sum(cs$soc > h))
cs$hi <- cs$soc > h; pn$hi <- pn$soc > h

# ---- 3. AE-N and MPP for one data set ---------------------------------------------------------
eff <- function(dat, f) {                     # fit per regime; average over fertilised plots, survey weights
  out <- list(); co <- list()
  for (r in c(FALSE, TRUE)) {
    s <- dat[dat$hi == r, ]
    m <- fixest::feols(f, s, notes = FALSE, warn = FALSE)
    b <- stats::coef(m)
    fz <- s[s$N > 0 & stats::complete.cases(s[, c("seed_OPV", "seed_hybrid", "OM_used", "log_area", "rain100")]), ]
    w <- dplyr::coalesce(fz$w_cs, fz$w_panel, 1)
    out[[length(out) + 1]] <- data.frame(w = w, ae = b[["N"]] + b[["N2"]] * fz$N, mpp = b[["N"]] + 2 * b[["N2"]] * fz$N)
    co[[length(co) + 1]] <- tibble::tibble(regime = if (r) "high SOC" else "low SOC", term = names(b), estimate = unname(b),
                                           se = unname(sqrt(diag(stats::vcov(m)))), n = stats::nobs(m))
  }
  o <- dplyr::bind_rows(out)
  list(ae = stats::weighted.mean(o$ae, o$w), mpp = stats::weighted.mean(o$mpp, o$w), coefs = dplyr::bind_rows(co))
}
boot <- function(dat, f, B, clus) {          # EA-clustered bootstrap (threshold held fixed)
  ids <- unique(dat[[clus]])
  r <- t(vapply(seq_len(B), function(b) {
    take <- sample(ids, length(ids), replace = TRUE)
    bd <- dplyr::bind_rows(lapply(seq_along(take), function(j) { x <- dat[dat[[clus]] == take[j], ]; x[[clus]] <- paste0(x[[clus]], "_", j); x }))
    e <- tryCatch(eff(bd, f), error = function(e) NULL)
    if (is.null(e)) c(NA_real_, NA_real_) else c(e$ae, e$mpp)
  }, numeric(2)))
  if (mean(is.na(r[, 1])) > 0.05) log_err("bootstrap", deparse(f)[1], paste(sum(is.na(r[, 1])), "of", B, "replicates failed"))
  apply(r, 2, stats::quantile, c(.025, .975), na.rm = TRUE)
}

# ---- 4. cross-sections, each round -------------------------------------------------------------
res <- list(); coefs <- list()
for (w in sort(unique(cs$wave))) {
  dw <- cs[cs$wave == w, ]
  e <- eff(dw, f_cs); ci <- boot(dw, f_cs, bc$boot_B, "ea_w")
  res[[length(res) + 1]] <- tibble::tibble(design = "cross-section, EA effects", wave = as.character(w),
                                           measure = c("AE-N (average effect)", "MPP (marginal product)"),
                                           estimate = c(e$ae, e$mpp), ci_low = ci[1, ], ci_high = ci[2, ],
                                           plots = nrow(dw), fertilised = sum(dw$N > 0), soc_threshold = h)
  coefs[[length(coefs) + 1]] <- e$coefs |> dplyr::mutate(design = "cross-section", wave = as.character(w))
  say("round ", w, ": AE-N ", round(e$ae, 2), " (", round(ci[1, 1], 2), " to ", round(ci[2, 1], 2), "), MPP ", round(e$mpp, 2),
      "; elapsed ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")
}

# ---- 5. panel, correlated random effects (Mundlak means by household lineage), round effects ---
mv <- c("N", "N2", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "rain100")
pn <- pn |> dplyr::mutate(dplyr::across(dplyr::all_of(mv), ~ mean(.x, na.rm = TRUE), .names = "m_{.col}"), .by = panel_case_id)
f_cre <- stats::as.formula(paste("yield ~ N + N2 +", ctrl, "+", paste0("m_", mv, collapse = " + "), "| wave"))
e <- eff(pn, f_cre); ci <- boot(pn, f_cre, bc$boot_B, "panel_case_id")
res[[length(res) + 1]] <- tibble::tibble(design = "panel, correlated random effects", wave = paste0("pooled ", paste(range(pn$wave), collapse = "-")),
                                         measure = c("AE-N (average effect)", "MPP (marginal product)"),
                                         estimate = c(e$ae, e$mpp), ci_low = ci[1, ], ci_high = ci[2, ],
                                         plots = nrow(pn), fertilised = sum(pn$N > 0), soc_threshold = h)
coefs[[length(coefs) + 1]] <- e$coefs |> dplyr::mutate(design = "panel CRE", wave = "pooled")
say("panel CRE: AE-N ", round(e$ae, 2), ", MPP ", round(e$mpp, 2))

# ---- 6. sensitivity to the SOC threshold (owner comment C80, 2026-12-15): fixed round thresholds -------------
# point estimates per round (no bootstrap) at the chosen threshold and at config burke_type: soc_fixed (g/kg)
sens <- list()
for (hh in c(h, unlist(bc$soc_fixed))) {
  for (w in sort(unique(cs$wave))) {
    dw <- cs[cs$wave == w, ]; dw$hi <- dw$soc > hh
    if (min(table(factor(dw$hi, c(FALSE, TRUE)))) < 50) { log_err("soc_threshold", paste(hh, w), "fewer than 50 plots in a regime: not estimated"); next }
    e <- tryCatch(eff(dw, f_cs), error = function(err) { log_err("soc_threshold", paste(hh, w), conditionMessage(err)); NULL })
    if (is.null(e)) next
    sens[[length(sens) + 1]] <- tibble::tibble(soc_threshold = hh, chosen = hh == h, wave = w, ae = e$ae, mpp = e$mpp,
                                               plots_low = sum(!dw$hi), plots_high = sum(dw$hi))
  }
}
readr::write_csv(dplyr::bind_rows(sens), p(cfg$paths$tables, "B1_burke_type_threshold_sens.csv"))
print(as.data.frame(dplyr::bind_rows(sens)))

out <- dplyr::bind_rows(res)
readr::write_csv(out, p(cfg$paths$tables, "B1_burke_type_ae.csv"))
readr::write_csv(dplyr::bind_rows(coefs), p(cfg$paths$tables, "B1_burke_type_coefs.csv"))
print(as.data.frame(out))
say("done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")

# ------------------------------- END OF SCRIPT --------------------------------
