# ==============================================================================
# 03i_review_23h.R - checks asked in the owner's review of the 20h draft
#                    (2026-12-14_20h *_deo.docx; answers in drafts/2026-12-14_23h_response_to_comments.md)
# ------------------------------------------------------------------------------
# What it does
#   RV9  (comment C68) Variance of log PFP-N with fully nested levels, district / wave /
#        EA / household / plot: lme4 random intercepts for district, district x wave,
#        EA (within wave) and household (within wave). It also counts how many plots are
#        observed in more than one wave: a plot level separate from residual error needs
#        repeated observations of the same plot.
#   RV13 (round 2, decision R8; personal report) The Fig. 5 variance decomposition of the IHPS panel (03_analyses.R H3:
#        wave, district, EA, household) refitted with a plot random intercept (1 | plot_key), on the same plots.
#        plot_key = panel_plot_key() (lib): panel case + plot code; a case-plot pair held by two split-off households
#        of one wave is two plots and is not linked across waves. Only plots seen in 2+ waves separate the plot level
#        from residual error, so the plot share is weakly identified (few repeated plots). Also fitted with the
#        simpler key of RV9_plots_repeated (case + plot code, as counted there) as a check. Likelihood-ratio test of
#        the plot term (REML fits, p halved: variance on the boundary).
#   RV10b (owner 2026-12-22) the two RV10 curves fitted again per IHS wave and per crop-cut survey (EiA 2022/23,
#        AIDI 2023/24), for report figure R23_2b (04h).
#   RV10 (comment C73) PFP-N against N rate, plot by plot, for the national surveys (IHS
#        cross-sections, main sample) and the crop-cut surveys (EiA 2022/23 + AIDI 2023/24, pooled), with two curves fitted to
#        each source on the log scale (multiplicative error):
#          hyperbola  PFP = a / N + b   (equivalent to yield = a + b N: a = yield without N,
#                                        b = grain per extra kg N)          stats::nls on log(PFP)
#          power      PFP = a N^c                                           stats::lm, log-log
#        Reports coefficients (95% CI), R2 on the log scale and on the PFP scale, RMSE and AIC.
#   RV11 (SI comment C0) Shape of the yield response to N in the response-curve model of
#        03f (model M3: sdmTMB, spatial field and spatially varying N slope; log yield).
#        The quadratic N + N^2 is replaced by
#          linear-plateau  min(N, Nk)              Nk profiled over 30-150 kg N/ha
#          exponential     1 - exp(-N / k)          k profiled over 20-200 kg N/ha (Mitscherlich)
#        with the same rainfall interactions. Shapes are compared by AIC (one extra parameter
#        counted for Nk or k), and curves for today's rainfall (no El Nino, El Nino) are drawn
#        for the three areas of 03f. The manuscript model is NOT changed (the model formula is
#        the owner's decision).
# Reads   interim/analysis_plots.rds, survey_covariates.rds, rain_jfm_now_plots.rds, rain2050_cells.rds
#         pfpn_compiled/pfpn_unified.rds (EiA crop cuts); interim/aidi_crop_cuts.rds (01h, AIDI crop cuts); params/config.yml
# Writes  tables/RV9_variance_nested.csv, RV9_plots_repeated.csv, RV13_panel_plot_variance.csv, RV10_pfp_curve_fits.csv, RV10b_pfp_curve_fits_by_period.csv, RV10b_pfp_curve_lines_by_period.csv,
#         RV10_pfp_curve_lines.csv, RV11_shape_profile.csv, RV11_shape_choice.csv, RV11_shape_curves.csv,
#         RV11_shape_mechanisms.csv; interim/rv10_points.rds (plot-level N rate and PFP-N, not in git)
#         logs/run_log.txt, logs/errors.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03i_review_23h.R")      (about 10 min)
# Needs   install.packages(c("dplyr", "tidyr", "readr", "tibble", "purrr", "yaml", "here", "lme4",
#                            "sdmTMB", "fmesher", "terra"))
#         base packages: stats, utils
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "readr", "tibble", "purrr", "yaml", "here", "lme4", "sdmTMB", "fmesher", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
rp  <- cfg$response; rv <- cfg$review
p   <- function(...) here::here(...)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03i_review_23h] ", ...)
  message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p("logs", "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit, file = "03i_review_23h.R", error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
set.seed(cfg$seed); t0 <- Sys.time(); key <- c("source", "hhid", "plot_id")
el <- function() round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)

a <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))

# ---- RV9 nested variance decomposition (C68) -------------------------------------------------------------
cs <- a |> dplyr::filter(!panel, L4) |>
  dplyr::mutate(log_pfp = log(pfp), ea_w = paste(source, ea_id), hh_w = paste(source, hhid), dw = paste(adm2, wave))
pn <- a |> dplyr::filter(panel, L4) |>
  dplyr::mutate(log_pfp = log(pfp), ea_w = paste(source, ea_id), hh_w = paste(source, hhid), dw = paste(adm2, wave))
check_l4_cross_section(nrow(cs), cfg, "03i RV9")   # L4 cross-section plots: 11646 main (200 kg per ox-cart), 9918 nooxcart (config harvest)
vd_nested <- function(dat, label) {
  m <- lme4::lmer(log_pfp ~ 1 + (1 | adm2) + (1 | dw) + (1 | ea_w) + (1 | hh_w), data = dat, REML = TRUE)
  vc <- as.data.frame(lme4::VarCorr(m))
  tibble::tibble(sample = label, model = "nested: district / district x wave / EA / household / plot",
                 level = dplyr::recode(vc$grp, adm2 = "District", dw = "District x wave", ea_w = "Enumeration area (within wave)",
                                       hh_w = "Household (within wave)", Residual = "Plot and residual"),
                 variance = vc$vcov, share_pct = 100 * vc$vcov / sum(vc$vcov), plots = nrow(dat), singular = lme4::isSingular(m))
}
rv9 <- dplyr::bind_rows(vd_nested(cs, "cross-sections, main sample (L4)"), vd_nested(pn, "IHPS panel, main sample (L4)"))
tab(rv9, "RV9_variance_nested"); print(as.data.frame(rv9), digits = 3)
# plots seen in more than one wave: only possible in the panel, if the plot identifier is kept across waves
rep_pl <- a |> dplyr::filter(L4) |> dplyr::mutate(plot_key = paste(dplyr::coalesce(as.character(panel_case_id), hhid), plot_id)) |>
  dplyr::summarise(waves = dplyr::n_distinct(wave), .by = c(panel, plot_key)) |>
  dplyr::summarise(plots = dplyr::n(), in_2plus_waves = sum(waves >= 2), .by = panel) |>
  dplyr::mutate(design = ifelse(panel, "IHPS panel", "cross-sections"), share_pct = 100 * in_2plus_waves / plots)
tab(rep_pl, "RV9_plots_repeated"); print(as.data.frame(rep_pl))
say("RV9 done; elapsed ", el(), " min")

# ---- RV13 Fig 5 (IHPS panel) with a plot random effect (round 2 task 7, R8) ------------------------------------------
# same levels as Fig 5 (03_analyses.R H3: wave, district, EA, household) plus (1 | plot); fitted on the same plots
pn13 <- pn |> dplyr::mutate(plot_key = panel_plot_key(panel_case_id, hhid, plot_id, wave),
                            plot_key_rv9 = paste(dplyr::coalesce(as.character(panel_case_id), hhid), plot_id))
stopifnot(!anyDuplicated(paste(pn13$plot_key, pn13$wave)))   # two plots of one wave never share a plot key
f13 <- log_pfp ~ 1 + (1 | wave) + (1 | adm2) + (1 | ea_w) + (1 | hh_w)
lv13 <- c(wave = "Wave", adm2 = "District", ea_w = "Enumeration area", hh_w = "Household", plot_key = "Plot",
          plot_key_rv9 = "Plot", Residual = "Residual")
rv13_fit <- function(form, model, key = NULL) {
  m <- lme4::lmer(form, data = pn13, REML = TRUE)
  vc <- as.data.frame(lme4::VarCorr(m))
  rep_k <- if (is.null(key)) NA_integer_ else sum(table(unique(pn13[, c(key, "wave")])[[key]]) >= 2)
  list(m = m, tab = tibble::tibble(sample = "IHPS panel, main sample (L4)", model = model, plot_key = if (is.null(key)) "none" else key,
                                   level = unname(lv13[vc$grp]), variance = vc$vcov, share_pct = 100 * vc$vcov / sum(vc$vcov),
                                   plots = nrow(pn13), plot_keys = if (is.null(key)) NA_integer_ else length(unique(pn13[[key]])),
                                   plots_in_2plus_waves = rep_k, singular = lme4::isSingular(m), aic = stats::AIC(m)))
}
m13_0 <- rv13_fit(f13, "Fig 5 levels")
m13_1 <- rv13_fit(stats::update(f13, . ~ . + (1 | plot_key)), "Fig 5 levels + plot", "plot_key")
m13_2 <- rv13_fit(stats::update(f13, . ~ . + (1 | plot_key_rv9)), "Fig 5 levels + plot (RV9 key, check)", "plot_key_rv9")
lrt <- function(m1) { a <- stats::anova(m13_0$m, m1$m, refit = FALSE); c(chisq = a$Chisq[2], p = 0.5 * a$`Pr(>Chisq)`[2]) }
l1 <- lrt(m13_1); l2 <- lrt(m13_2)
rv13 <- dplyr::bind_rows(m13_0$tab, dplyr::mutate(m13_1$tab, lrt_chisq = l1[["chisq"]], lrt_p = l1[["p"]]),
                         dplyr::mutate(m13_2$tab, lrt_chisq = l2[["chisq"]], lrt_p = l2[["p"]]))
if (anyNA(rv13$level)) stop("RV13: unknown variance component ", paste(unique(rv13$level), collapse = ", "), call. = FALSE)
# the model without the plot term must reproduce Fig 5 (tables/H3_variance_decomposition.csv, IHPS panel)
h3 <- readr::read_csv(p(cfg$paths$tables, "H3_variance_decomposition.csv"), show_col_types = FALSE) |>
  dplyr::filter(sample == "IHPS panel, main sample (L4)")
chk <- dplyr::inner_join(h3 |> dplyr::mutate(level = sub("Plot \\(residual\\)", "Residual", level)) |> dplyr::select(level, share_h3 = share_pct),
                         m13_0$tab |> dplyr::select(level, share_pct), by = "level", relationship = "one-to-one")
if (nrow(chk) != 5 || max(abs(chk$share_h3 - chk$share_pct)) > 0.1) {
  log_err("RV13", "IHPS panel", "model without the plot term does not reproduce H3 (Fig 5) shares: re-run 03_analyses.R first")
  stop("RV13: model without the plot term does not reproduce H3_variance_decomposition.csv (Fig 5); re-run 03_analyses.R", call. = FALSE)
}
tab(rv13, "RV13_panel_plot_variance"); print(as.data.frame(rv13), digits = 3)
say("RV13 done: ", m13_1$tab$plots_in_2plus_waves[1], " of ", m13_1$tab$plot_keys[1], " panel plots in 2+ waves; plot share ",
    round(m13_1$tab$share_pct[m13_1$tab$level == "Plot"], 1), "%, LRT p ", signif(l1[["p"]], 2), "; elapsed ", el(), " min")

# ---- RV10 PFP-N against N rate: plot-level points and fitted curves (C73) --------------------------------
# crop-cut surveys (round 2 task 2, owner R5): EiA 2022/23 + AIDI 2023/24 (01h) pooled as one group, same filters;
# the curves are fitted to the pooled group; rv10_points.rds keeps the survey column
f_aidi <- p(cfg$paths$interim, "aidi_crop_cuts.rds")
if (!file.exists(f_aidi)) { log_err("RV10", "AIDI", paste("not found:", f_aidi)); stop("run 01h_aidi_crop_cuts.R first: ", f_aidi, call. = FALSE) }
u <- readRDS(p(cfg$paths$unified)) |> bind_crop_cuts(readRDS(f_aidi)) |> dplyr::filter(crop == cfg$focus_crop)
n_win <- cfg$filters$n_window_kg_ha   # 10-300 kg N/ha, as the main sample
pts <- dplyr::bind_rows(
  cs |> dplyr::transmute(group = "National surveys (IHS)", period = paste("IHS", wave), N_rate, pfp),
  u |> dplyr::filter(source %in% CROP_CUT_SOURCES, N_fertilizer > 0) |> dplyr::transmute(group = CROP_CUT_LABEL, survey, period = survey, N_rate = N_fertilizer, pfp = pfp_n)) |>
  dplyr::filter(is.finite(pfp), is.finite(N_rate), pfp > 0,
                # same N window for both sources (the survey sample is already restricted to it);
                # crop cuts with a few kg N have PFP-N in the thousands and would dominate the fit
                N_rate >= n_win[1], N_rate <= n_win[2])
say("RV10 points: ", paste(names(table(pts$survey)), as.integer(table(pts$survey)), sep = " ", collapse = "; "), " crop-cut plots in the N window")
saveRDS(pts, p(cfg$paths$interim, "rv10_points.rds"))   # plot-level values: interim only (survey terms of use)
# fit_x(): both curves on one set of plots x, labelled g; fit_src(g) = the pooled source (RV10), RV10b = per period
fit_x <- function(x, g) {
  hyp <- tryCatch(stats::nls(log(pfp) ~ log(a / N_rate + b), x, start = list(a = 1000, b = 10),
                             algorithm = "port", lower = c(1e-6, -1e3)),
                  error = function(e) { log_err("RV10", g, paste("hyperbola:", conditionMessage(e))); NULL })
  pw <- stats::lm(log(pfp) ~ log(N_rate), x)
  r2 <- function(obs, fit) 1 - sum((obs - fit)^2) / sum((obs - mean(obs))^2)
  one <- function(m, form, pr_fun, co) {
    lf <- stats::fitted(m)
    tibble::tibble(group = g, curve = form, n = nrow(x), term = co$term, estimate = co$estimate, ci_low = co$lo, ci_high = co$hi,
                   r2_log = r2(log(x$pfp), lf), r2_pfp = r2(x$pfp, exp(lf)), rmse_log = sqrt(mean((log(x$pfp) - lf)^2)),
                   rmse_pfp = sqrt(mean((x$pfp - exp(lf))^2)), aic = stats::AIC(m))
  }
  out <- list()
  if (!is.null(hyp)) {
    s <- summary(hyp)$coefficients
    out$h <- one(hyp, "hyperbola PFP = a/N + b (yield = a + bN)", NULL,
                 tibble::tibble(term = c("a (yield without N, kg/ha)", "b (grain per extra kg N, kg/kg)"),
                                estimate = s[, 1], lo = s[, 1] - 1.96 * s[, 2], hi = s[, 1] + 1.96 * s[, 2]))
  }
  ci <- stats::confint(pw)
  out$p <- one(pw, "power PFP = a N^c", NULL,
               tibble::tibble(term = c("a (PFP-N at 1 kg N/ha, kg/kg)", "c (exponent)"),
                              estimate = c(exp(stats::coef(pw)[1]), stats::coef(pw)[2]), lo = c(exp(ci[1, 1]), ci[2, 1]), hi = c(exp(ci[1, 2]), ci[2, 2])))
  grid <- tibble::tibble(N_rate = seq(max(10, min(x$N_rate)), min(150, max(x$N_rate)), by = 1))
  lines <- dplyr::bind_rows(
    if (!is.null(hyp)) tibble::tibble(grid, curve = "hyperbola", pfp = exp(stats::predict(hyp, grid))),
    tibble::tibble(grid, curve = "power", pfp = exp(stats::predict(pw, grid)))) |> dplyr::mutate(group = g)
  list(fit = dplyr::bind_rows(out), lines = lines)
}
fit_src <- function(g) fit_x(pts[pts$group == g, ], g)
rv10 <- purrr::map(unique(pts$group), fit_src)
tab(dplyr::bind_rows(purrr::map(rv10, "fit")), "RV10_pfp_curve_fits")
tab(dplyr::bind_rows(purrr::map(rv10, "lines")), "RV10_pfp_curve_lines")
print(as.data.frame(dplyr::bind_rows(purrr::map(rv10, "fit"))), digits = 3)
say("RV10 done; elapsed ", el(), " min")
# RV10b (owner 2026-12-22): the same two curves per IHS wave and per crop-cut survey (harvest year), report figure R23_2b
per <- unique(pts[, c("group", "period")]) |> dplyr::arrange(group, period)
rv10b <- purrr::map(seq_len(nrow(per)), function(i) {
  r <- fit_x(pts[pts$group == per$group[i] & pts$period == per$period[i], ], per$period[i])
  list(fit = dplyr::mutate(r$fit, source = per$group[i], .before = 1), lines = dplyr::mutate(r$lines, source = per$group[i]))
})
tab(dplyr::bind_rows(purrr::map(rv10b, "fit")) |> dplyr::rename(period = group), "RV10b_pfp_curve_fits_by_period")
tab(dplyr::bind_rows(purrr::map(rv10b, "lines")) |> dplyr::rename(period = group), "RV10b_pfp_curve_lines_by_period")
say("RV10b: curves for ", paste(per$period, as.integer(table(paste(pts$period))[per$period]), sep = " n=", collapse = "; "))

# ---- RV11 shape of the N response in the response-curve model (SI C0) -------------------------------------
# data exactly as in 03f (cross-section sole maize, fertilised main sample + unfertilised plots)
sv <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))[, c(key, "improved", "seed")]
rn <- readRDS(p(cfg$paths$interim, "rain_jfm_now_plots.rds"))[, c(key, "clim_loc", "cell", "rain_JFM", "dekcv_JFM")]
ea <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon))
dist_xy <- ea |> dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
d <- a |>
  dplyr::filter(!panel, sole, !is.na(yield), yield > 0, !is.na(area_ha), area_ha > 0, (N_kg == 0) | L4) |>
  dplyr::left_join(sv, by = key, relationship = "one-to-one") |>
  dplyr::left_join(rn, by = key, relationship = "one-to-one") |>
  dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(N = dplyr::if_else(N_kg > 0, N_rate, 0), R = rain_JFM / 100, R2 = R^2, CV = dekcv_JFM, t = (wave - 2017) / 10,
                improved = as.numeric(dplyr::coalesce(as.logical(improved), as.logical(hybrid), FALSE)),
                # seed classes (owner 2026-12-15, comment C46); unmatched plots: hybrid flag of the compile, else local
                seed = dplyr::coalesce(as.character(seed), dplyr::if_else(as.logical(hybrid) %in% TRUE, "hybrid", "local")),
                seed_OPV = as.numeric(seed == "OPV"), seed_hybrid = as.numeric(seed == "hybrid"),
                OM_used = as.numeric(dplyr::coalesce(as.logical(OM_used), FALSE)), log_area = log(area_ha),
                ea_lat = dplyr::if_else(clim_loc %in% "EA", lat, dlat), ea_lon = dplyr::if_else(clim_loc %in% "EA", lon, dlon))
to_km <- function(lon, lat) {
  ok <- !is.na(lon) & !is.na(lat); out <- matrix(NA_real_, length(lon), 2)
  v <- terra::project(terra::vect(cbind(lon[ok], lat[ok]), crs = "EPSG:4326"), cfg$climate$model$crs)
  out[ok, ] <- as.matrix(terra::crds(v)) / 1000; out
}
k_d <- to_km(d$dlon, d$dlat); k_e <- to_km(d$ea_lon, d$ea_lat)
d$X <- k_d[, 1]; d$Y <- k_d[, 2]; d$Xe <- k_e[, 1]; d$Ye <- k_e[, 2]
bad <- !stats::complete.cases(d[, c("yield", "N", "R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area", "X", "Y", "Xe", "Ye")])
if (any(bad)) log_err("RV11", "sample", paste(sum(bad), "plots without rainfall or location: excluded (as in 03f)"))
d <- d[!bad, ]
say("RV11 sample: ", nrow(d), " plots (03f: 16,613)")
mesh <- sdmTMB::make_mesh(d, c("X", "Y"), cutoff = cfg$climate$model$mesh_cutoff_km)

# basis B(N) for each shape; the response terms are B, B x R and B x CV, the spatially varying slope is on B
basis <- function(shape, N, k) switch(shape,
  quadratic = cbind(B1 = N / 100, B2 = (N / 100)^2),
  `linear-plateau` = cbind(B1 = pmin(N, k) / 100),
  exponential = cbind(B1 = 1 - exp(-N / k)))
add_basis <- function(dat, shape, k) {
  B <- basis(shape, dat$N, k); dat$B1 <- B[, "B1"]; dat$B2 <- if (ncol(B) > 1) B[, "B2"] else 0
  dat$B1R <- dat$B1 * dat$R; dat$B1CV <- dat$B1 * dat$CV; dat
}
rhs_of <- function(shape) paste(if (shape == "quadratic") "B1 + B2" else "B1",
                                "+ R + R2 + CV + B1R + B1CV + seed_OPV + seed_hybrid + OM_used + log_area + t")
fit_shape <- function(shape, k) {
  dk <- add_basis(d, shape, k)
  m <- tryCatch(sdmTMB::sdmTMB(stats::as.formula(paste("log(yield) ~", rhs_of(shape))), dk, mesh = mesh,
                               spatial = "on", spatial_varying = ~ 0 + B1),
                error = function(e) { log_err("RV11", paste(shape, k), conditionMessage(e)); NULL })
  m
}
grid_k <- list(quadratic = NA_real_, `linear-plateau` = seq(30, 150, 10), exponential = c(20, 30, 40, 50, 60, 80, 100, 125, 150, 200))
prof <- list()
for (sh in names(grid_k)) for (k in grid_k[[sh]]) {
  m <- fit_shape(sh, k)
  ll <- if (is.null(m)) NA_real_ else as.numeric(stats::logLik(m))
  npar <- if (is.null(m)) NA_real_ else attr(stats::logLik(m), "df") + !is.na(k)
  prof[[length(prof) + 1]] <- tibble::tibble(shape = sh, k = k, logLik = ll, df = npar, AIC = 2 * npar - 2 * ll,
                                             converged = !is.null(m) && isTRUE(sdmTMB::sanity(m, silent = TRUE)$hessian_ok))
  say("RV11 ", sh, " k = ", k, ": logLik ", round(ll, 1), "; elapsed ", el(), " min")
}
prof <- dplyr::bind_rows(prof); tab(prof, "RV11_shape_profile")
choice <- prof |> dplyr::filter(!is.na(AIC)) |> dplyr::slice_min(AIC, n = 1, by = shape) |>
  dplyr::mutate(dAIC = AIC - min(AIC)) |> dplyr::arrange(AIC)
tab(choice, "RV11_shape_choice"); print(as.data.frame(choice))

# curves for today's rainfall, three areas, each shape at its best k
cells <- readRDS(p(cfg$paths$interim, "rain2050_cells.rds"))
scen <- cells |> dplyr::summarise(R = mean(rain_JFM) / 100, CV = mean(dekcv_JFM), .by = c(cell, el_nino)) |>
  dplyr::mutate(scenario = ifelse(el_nino, "now, El Nino", "now, no El Nino"))
centres <- tibble::tibble(area = names(rp$areas), lon = vapply(rp$areas, `[`, 0, 1), lat = vapply(rp$areas, `[`, 0, 2))
ck <- to_km(centres$lon, centres$lat)
ngrid <- n_grid_seq(cfg)   # 0 to the upper end of filters: n_window_kg_ha (owner R4-12)
pc <- d |> dplyr::filter(!is.na(cell))
curves <- list(); mech <- list()
for (j in seq_len(nrow(choice))) {
  sh <- choice$shape[j]; k <- choice$k[j]
  m <- fit_shape(sh, k); phi <- sdmTMB::tidy(m, effects = "ran_pars") |> dplyr::filter(term == "phi") |> dplyr::pull(estimate)
  for (i in seq_len(nrow(centres))) {
    set.seed(cfg$seed)
    inn <- sqrt((pc$Xe - ck[i, 1])^2 + (pc$Ye - ck[i, 2])^2) <= rp$radius_km
    pa <- pc[inn, ]; if (nrow(pa) > 400) pa <- pa[sample(nrow(pa), 400), ]
    nd <- tidyr::expand_grid(pa |> dplyr::select(cell, seed_OPV, seed_hybrid, OM_used, log_area, X, Y), scenario = unique(scen$scenario), N = ngrid) |>
      dplyr::left_join(scen[, c("cell", "scenario", "R", "CV")], by = c("cell", "scenario"), relationship = "many-to-one") |>
      dplyr::mutate(t = 0, R2 = R^2)
    nd <- nd[!is.na(nd$R), ]
    nd <- add_basis(nd, sh, k)
    S <- exp(stats::predict(m, newdata = nd, nsim = rp$nsim) + phi^2 / 2)
    ids <- paste(nd$scenario, nd$N, sep = "|")
    S <- rowsum(S, ids) / as.vector(table(ids)[rownames(rowsum(S, ids))])
    rid <- do.call(rbind, strsplit(rownames(S), "|", fixed = TRUE))
    curves[[length(curves) + 1]] <- tibble::tibble(shape = sh, k = k, area = centres$area[i], scenario = rid[, 1], N = as.numeric(rid[, 2]),
                                                   yield = rowMeans(S), low = apply(S, 1, stats::quantile, .025), high = apply(S, 1, stats::quantile, .975))
    for (s in unique(scen$scenario)) {
      y0 <- S[paste(s, 0, sep = "|"), ]; y60 <- S[paste(s, 60, sep = "|"), ]; y150 <- S[paste(s, 150, sep = "|"), ]
      mech[[length(mech) + 1]] <- tibble::tibble(shape = sh, k = k, area = centres$area[i], scenario = s,
        metric = c("yield at zero N (kg/ha)", "AE-N at 60 kg N/ha (kg/kg)", "yield at 150 kg N/ha (kg/ha)"),
        estimate = c(mean(y0), mean((y60 - y0) / 60), mean(y150)),
        low = c(stats::quantile(y0, .025), stats::quantile((y60 - y0) / 60, .025), stats::quantile(y150, .025)),
        high = c(stats::quantile(y0, .975), stats::quantile((y60 - y0) / 60, .975), stats::quantile(y150, .975)))
    }
  }
  say("RV11 curves for ", sh, " (k = ", k, ") done; elapsed ", el(), " min")
}
tab(dplyr::bind_rows(curves), "RV11_shape_curves")
tab(dplyr::bind_rows(mech), "RV11_shape_mechanisms")
print(as.data.frame(dplyr::bind_rows(mech) |> dplyr::filter(grepl("AE-N", metric))), digits = 3)
say("done in ", el(), " min")
# ------------------------------- END OF SCRIPT --------------------------------
