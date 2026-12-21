# ==============================================================================
# 03q_curves_2050_shapes.R - maize yield response to N today and in 2050, with and
#                            without El Nino, in two forms: the exponential
#                            (Mitscherlich) model and the spatial random forest
#                            (NF round 2, task 6, decision R4; owner 2026-12-20)
# ------------------------------------------------------------------------------
# What it does
#   For the three areas of SR6 (config response: areas; plots within radius_km of each centre, at most 400 drawn
#   per area, as 03f and 03i RV11), predicted yield (kg/ha) at N = 0, 5, ..., upper end of filters: n_window_kg_ha (response: n_grid; owner R4-12)
#   under four rainfall scenarios at each plot's own 0.1 deg cell (scenarios_2050_cells() in lib_nf_revision.R):
#     now, no El Nino     mean Jan-Mar rain and dekadal CV of the 2010, 2013, 2019 seasons (CHIRPS, 01g)
#     now, El Nino        mean of the El Nino seasons 2016 and 2024 (config rain2050: el_nino)
#     2050, no El Nino    the same seasons x CHC-CMIP6 2050 SSP2-4.5 change factors (01g): 2050 rain and 2050 CV
#     2050, El Nino       2050 rain of the El Nino seasons, and a higher unevenness: CV = the cell's
#                         response: rain2050_cv_pct (0.9 = 90th percentile) of its observed Jan-Mar dekadal CV
#                         over all five survey seasons (decision R4)
#   Everything else (seed type, manure, plot area, location) as observed on the area's plots; the survey year is
#   held at response: shapes_year (2024, the last survey year) in BOTH forms, now and 2050: a forest cannot
#   extrapolate time (controller ruling, round 2 task 6), and the exponential uses the same year so that the two
#   rows of the figure compare like with like.
#   Form 1, exponential (Mitscherlich; 03i RV11, the best shape by AIC, k read from tables/RV11_shape_choice.csv):
#     log(yield) = b0 + b1 B + c1 R + c2 R^2 + c3 CV + d1 B x R + d2 B x CV + e1 OPV + e1h hybrid + e2 OM_used
#                  + e3 log(area) + f t + omega(s) + zeta(s) B + error,      B = 1 - exp(-N / k)
#     R = Jan-Mar rain (100 mm, raster), CV = dekadal CV (raster), t = (year - 2017) / 10, omega = spatial field,
#     zeta = spatially varying slope of B (district locations, mesh config climate: model: mesh_cutoff_km)
#     R: sdmTMB::sdmTMB(log(yield) ~ B1 + R + R2 + CV + B1R + B1CV + seed_OPV + seed_hybrid + OM_used + log_area + t,
#                       data, mesh, spatial = "on", spatial_varying = ~ 0 + B1)
#     Curves and 95% band as in 03f: response: nsim draws from the fitted model, each back-transformed per plot
#     (exp(eta + phi^2 / 2), the mean of a log-normal), averaged over the area's plots; 2.5 / 97.5 percentiles.
#   Form 2, random forest: the kg/ha (level) forest of 03p (interim/rf_ae_model.rds; features N, rain_JFM (mm),
#     dekcv_JFM, seed 1/2/3, OM_used, log_area, year, X, Y), predicted for every plot x scenario x N and averaged
#     over the area's plots. Band: spatial-block bootstrap as 03p - the rf: blocks k-means blocks of the field
#     locations drawn with replacement, the forest refitted (rf: trees_boot trees, same training table and blocks
#     as 03p, seed cfg$seed + refit), the curves predicted again (prediction only); 2.5 / 97.5 percentiles of
#     rf: boot refits on rf: workers R processes. Test run: Sys.setenv(PFPN_RF_BOOT = "4") runs 4 refits and writes
#     the tables to <logs>/03q_test/[<variant>] instead of tables/; Sys.unsetenv("PFPN_RF_BOOT") afterwards.
#   Checks: the training table rebuilt here (rf_ae_data()) has the 03p plot count, and a refit with the 03p seed
#   reproduces the saved forest's predictions; 2050 rain outside the forest's training range is counted (a forest
#   predicts flat beyond the range it saw).
# Reads   <interim>/analysis_plots.rds, survey_covariates.rds, rain_jfm_now_plots.rds, rain2050_cells.rds (01g),
#         rf_ae_model.rds (03p); <tables>/RV11_shape_choice.csv (03i); params/config.yml (response:, rain2050:, rf:, rf_ae:)
# Writes  <tables>/RC5_curves_2050_shapes.csv   form, area, scenario, when, el_nino, N, yield, low, high (kg/ha),
#                                               plots, year_held, k, band, n_band
#         <tables>/RC5b_scenarios_2050_shapes.csv  mean rain (mm) and dekadal CV per area and scenario, plots, cv_pct
#         <tables>/RC5c_shapes_2050_fit.csv     exponential coefficients (log scale), sanity, settings, run times
#         logs/run_log.txt, logs/errors.csv; test run: the three tables in <logs>/03q_test/
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03q_curves_2050_shapes.R")    (after 01g, 03i, 03p; about 10-15 min with rf: boot 200)
#         or Sys.setenv(PFPN_ONLY = "03q"); source("pfpn_manuscript/scripts/run_all.R")
#         Worked example of a test run: Sys.setenv(PFPN_RF_BOOT = "4"); source("pfpn_manuscript/scripts/03q_curves_2050_shapes.R")
# Needs   install.packages(c("dplyr", "tidyr", "sdmTMB", "fmesher", "ranger", "terra", "yaml", "here", "readr", "tibble"))
#         base packages: stats, utils, parallel
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "tidyr", "sdmTMB", "fmesher", "ranger", "terra", "yaml", "here", "readr", "tibble", "parallel")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg(), scenarios_2050_cells(), rf_ae_data(), spatial_blocks(), block_boot_rows()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
variant <- attr(cfg, "variant")
rp <- cfg$response; rf <- cfg$rf; ra <- cfg$rf_ae
boot_env <- Sys.getenv("PFPN_RF_BOOT", "")
out_dir <- if (nzchar(boot_env)) p(cfg$paths$logs, "03q_test", variant) else p(cfg$paths$tables)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
tab <- function(x, f) readr::write_csv(x, file.path(out_dir, paste0(f, ".csv")))
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03q_curves_2050_shapes", if (nzchar(variant)) paste0(" ", variant), "] ", ...)
  message(msg); cat(msg, "\n", file = p(cfg$paths$logs, "run_log.txt"), append = TRUE)
}
log_err <- function(step, unit, msg) {
  f <- p(cfg$paths$logs, "errors.csv")
  row <- data.frame(time = format(Sys.time()), skill = "pfpn_manuscript", step = step, unit = unit,
                    file = paste0("03q_curves_2050_shapes.R", if (nzchar(variant)) paste0(" [", variant, "]")), error = msg)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f))
}
set.seed(cfg$seed); t0 <- Sys.time(); key <- c("source", "hhid", "plot_id")
el <- function() round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
for (k_ in c("rain2050_cv_pct", "shapes_year", "areas", "radius_km", "n_grid", "nsim"))
  if (is.null(rp[[k_]])) stop("config response: ", k_, " missing", call. = FALSE)
cv_pct <- rp$rain2050_cv_pct; year_held <- rp$shapes_year; t_held <- (year_held - 2017) / 10

# ---- inputs from 03i (k) and 03p (forest) ---------------------------------------------------------------------------
ch <- readr::read_csv(p(cfg$paths$tables, "RV11_shape_choice.csv"), show_col_types = FALSE)
k_exp <- ch$k[ch$shape == "exponential"]
if (length(k_exp) != 1 || is.na(k_exp)) stop("tables/RV11_shape_choice.csv has no exponential k: run 03i first", call. = FALSE)
mf <- p(cfg$paths$interim, "rf_ae_model.rds")
if (!file.exists(mf)) stop("interim/rf_ae_model.rds missing: run 03p first", call. = FALSE)
mdl <- readRDS(mf)
rfm <- mdl$forest$level
if (is.null(rfm) || !identical(mdl$features, rf_ae_features)) stop("rf_ae_model.rds: no level forest or other features than rf_ae_features", call. = FALSE)
fl <- mdl$field_location
say("exponential k = ", k_exp, " kg N/ha (RV11); level forest of 03p (", mdl$n_plots, " plots, made ", mdl$made, "); year held at ", year_held)

# ---- data for the exponential fit and the area plots: exactly as 03f and 03i RV11 ---------------------------------------
a  <- readRDS(p(cfg$paths$interim, "analysis_plots.rds"))
sv_all <- readRDS(p(cfg$paths$interim, "survey_covariates.rds"))
rn_all <- readRDS(p(cfg$paths$interim, "rain_jfm_now_plots.rds"))
sv <- sv_all[, c(key, "improved", "seed")]
rn <- rn_all[, c(key, "clim_loc", "cell", "rain_JFM", "dekcv_JFM")]
ea <- a |> dplyr::filter(geo_level %in% "EA (modified coordinates)", !is.na(lat), !is.na(lon))
dist_xy <- ea |> dplyr::distinct(adm2, lat, lon) |> dplyr::summarise(dlat = mean(lat), dlon = mean(lon), .by = adm2)
d <- a |>
  dplyr::filter(!panel, sole, !is.na(yield), yield > 0, !is.na(area_ha), area_ha > 0, (N_kg == 0) | L4) |>
  dplyr::left_join(sv, by = key, relationship = "one-to-one") |>
  dplyr::left_join(rn, by = key, relationship = "one-to-one") |>
  dplyr::left_join(dist_xy, by = "adm2", relationship = "many-to-one") |>
  dplyr::mutate(N = dplyr::if_else(N_kg > 0, N_rate, 0), R = rain_JFM / 100, R2 = R^2, CV = dekcv_JFM, t = (wave - 2017) / 10,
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
if (any(bad)) { log_err("sample", "incomplete", paste(sum(bad), "plots without rainfall or location: excluded (as in 03f)")); say("excluded (no rainfall / location): ", sum(bad)) }
d <- d[!bad, ]
say("exponential sample: ", nrow(d), " plots (", sum(d$N > 0), " fertilised, ", sum(d$N == 0), " unfertilised)")

# ---- form 1: exponential (Mitscherlich) sdmTMB fit, as 03i RV11 at k = k_exp ---------------------------------------------
add_basis <- function(dat) { dat$B1 <- 1 - exp(-dat$N / k_exp); dat$B1R <- dat$B1 * dat$R; dat$B1CV <- dat$B1 * dat$CV; dat }
d <- add_basis(d)
mesh <- sdmTMB::make_mesh(d, c("X", "Y"), cutoff = cfg$climate$model$mesh_cutoff_km)
m_exp <- sdmTMB::sdmTMB(log(yield) ~ B1 + R + R2 + CV + B1R + B1CV + seed_OPV + seed_hybrid + OM_used + log_area + t, d,
                        mesh = mesh, spatial = "on", spatial_varying = ~ 0 + B1)
san <- sdmTMB::sanity(m_exp, silent = TRUE)
if (!isTRUE(san$all_ok)) { log_err("fit", "exponential", "sdmTMB sanity check not all ok"); say("WARNING: sanity() not all ok for the exponential model") }
phi <- sdmTMB::tidy(m_exp, effects = "ran_pars") |> dplyr::filter(term == "phi") |> dplyr::pull(estimate)
co <- sdmTMB::tidy(m_exp, conf.int = TRUE)
say("exponential model fitted (logLik ", round(as.numeric(stats::logLik(m_exp)), 1), ", sanity all ok: ", isTRUE(san$all_ok), "); ", el(), " min")

# ---- scenarios per cell ----------------------------------------------------------------------------------------------------
cells <- readRDS(p(cfg$paths$interim, "rain2050_cells.rds"))
if ("source_2050" %in% names(cells) && any(grepl("placeholder", cells$source_2050))) {
  log_err("scenarios", "rain2050_cells.rds", "2050 rainfall is a placeholder (today's rain): no 2050 curves")
  stop("interim/rain2050_cells.rds holds placeholder 2050 rainfall: run 01g with the CHC-CMIP6 data first", call. = FALSE)
}
sc <- scenarios_2050_cells(cells, cv_pct)
sc_lev <- c("now, no El Nino", "now, El Nino", "2050, no El Nino", "2050, El Nino")
stopifnot(setequal(unique(sc$scenario), sc_lev), !anyDuplicated(sc[, c("cell", "scenario")]))

# ---- area plots x scenario x N (one table for both forms) ----------------------------------------------------------------
centres <- tibble::tibble(area = names(rp$areas), lon = vapply(rp$areas, `[`, 0, 1), lat = vapply(rp$areas, `[`, 0, 2))
ck <- to_km(centres$lon, centres$lat)
ngrid <- n_grid_seq(cfg)   # 0 to the upper end of filters: n_window_kg_ha (owner R4-12)
pc <- d |> dplyr::filter(!is.na(cell))
nd <- list()
for (i in seq_len(nrow(centres))) {
  set.seed(cfg$seed)                                   # as 03i RV11: the same 400 plots per area
  inn <- sqrt((pc$Xe - ck[i, 1])^2 + (pc$Ye - ck[i, 2])^2) <= rp$radius_km
  pa <- pc[inn, ]
  if (nrow(pa) < 50) { log_err("area", centres$area[i], paste("only", nrow(pa), "plots within radius")); say("WARNING: ", centres$area[i], " has only ", nrow(pa), " plots") }
  if (nrow(pa) > 400) pa <- pa[sample(nrow(pa), 400), ]
  g <- tidyr::expand_grid(pa |> dplyr::select(cell, seed_OPV, seed_hybrid, OM_used, log_area, X, Y, Xe, Ye) |> dplyr::mutate(pid = dplyr::row_number()),
                          scenario = sc_lev, N = ngrid) |>
    dplyr::left_join(sc[, c("cell", "scenario", "when", "el_nino", "rain_JFM", "dekcv_JFM")], by = c("cell", "scenario"), relationship = "many-to-one")
  if (anyNA(g$rain_JFM)) { log_err("scenario", centres$area[i], paste(sum(is.na(g$rain_JFM)), "rows without scenario rainfall: out")); g <- g[!is.na(g$rain_JFM), ] }
  nd[[i]] <- dplyr::mutate(g, area = centres$area[i], plots = nrow(pa))
}
nd <- dplyr::bind_rows(nd) |>
  dplyr::mutate(R = rain_JFM / 100, R2 = R^2, CV = dekcv_JFM, t = t_held, id = paste(area, scenario, N, sep = "|"))
nd <- add_basis(nd)
ids <- nd$id
id_n <- table(ids)
grp_mean <- function(v) { s <- rowsum(v, ids); s / as.vector(id_n[rownames(s)]) }   # mean over the area's plots, per id
sc_tab <- nd |> dplyr::filter(N == 0) |>
  dplyr::summarise(plots = dplyr::n(), rain_JFM_mm = mean(rain_JFM), dekcv_JFM = mean(dekcv_JFM), .by = c(area, scenario, when, el_nino)) |>
  dplyr::mutate(cv_pct = cv_pct)

# ---- exponential curves: model draws ------------------------------------------------------------------------------------------
set.seed(cfg$seed)
S <- do.call(rbind, lapply(centres$area, function(ar) {   # one area at a time (memory: rows x nsim draws)
  j <- nd$area == ar
  Sa <- exp(stats::predict(m_exp, newdata = nd[j, ], nsim = rp$nsim) + phi^2 / 2)
  s <- rowsum(Sa, ids[j]); s / as.vector(id_n[rownames(s)])
}))
S <- S[sort(rownames(S)), , drop = FALSE]               # the id order of grp_mean()
cur_exp <- tibble::tibble(id = rownames(S), yield = rowMeans(S), low = apply(S, 1, stats::quantile, .025),
                          high = apply(S, 1, stats::quantile, .975), form = "exponential", band = "model draws", n_band = rp$nsim)
say("exponential curves done (", rp$nsim, " draws); ", el(), " min")

# ---- forest curves: the 03p forest, year held at year_held ----------------------------------------------------------------------
xf <- data.frame(N = nd$N, rain_JFM = nd$rain_JFM, dekcv_JFM = nd$dekcv_JFM, seed = as.integer(1L + nd$seed_OPV + 2L * nd$seed_hybrid),
                 OM_used = as.integer(nd$OM_used), log_area = nd$log_area, year = year_held,
                 X = if (fl == "district") nd$X else nd$Xe, Y = if (fl == "district") nd$Y else nd$Ye)
stopifnot(identical(names(xf), rf_ae_features), !anyNA(xf), all(xf$seed %in% 1:3))
nthr <- max(1, rf$workers)
pred_mean <- function(m, threads) as.vector(grp_mean(stats::predict(m, xf, num.threads = threads)$predictions))
fy <- pred_mean(rfm, nthr)

# training table of 03p, rebuilt (same rows, blocks and seeds), for the bootstrap refits
tr <- rf_ae_data(a, sv_all, rn_all, ra$n_max, cfg$climate$model$crs, fl)
if (nrow(tr) != mdl$n_plots) stop("rebuilt forest training table has ", nrow(tr), " plots, 03p used ", mdl$n_plots, ": rerun 03p", call. = FALSE)
x <- as.data.frame(tr[, rf_ae_features]); yl <- tr$yield
chk <- ranger::ranger(x = x, y = yl, num.trees = rf$trees, min.node.size = rf$min_node, seed = cfg$seed, num.threads = nthr)
dchk <- max(abs(pred_mean(chk, nthr) - fy))
if (dchk > 1e-6) stop("a refit with the 03p seed does not reproduce the saved forest (max difference ", signif(dchk, 3), " kg/ha): rerun 03p", call. = FALSE)
out_rng <- c(rain_below = mean(xf$rain_JFM < min(x$rain_JFM)), rain_above = mean(xf$rain_JFM > max(x$rain_JFM)),
             cv_above = mean(xf$dekcv_JFM > max(x$dekcv_JFM)))
say("forest: training table and saved forest reproduced (max difference ", signif(dchk, 2), " kg/ha); scenario rows outside the training range: ",
    paste(names(out_rng), sprintf("%.1f%%", 100 * out_rng), collapse = ", "))
set.seed(cfg$seed)
block <- spatial_blocks(x$X, x$Y, rf$blocks)          # the same blocks as 03p (same seed, same locations)

B <- rf$boot
if (nzchar(boot_env)) {
  B <- suppressWarnings(as.integer(boot_env))
  if (is.na(B) || B < 2) stop("PFPN_RF_BOOT = '", boot_env, "' is not a whole number >= 2", call. = FALSE)
  say("TEST RUN: PFPN_RF_BOOT = ", B, " refits instead of config rf: boot = ", rf$boot, "; tables go to ", out_dir)
}
nw <- max(1, min(rf$workers, B))
say("forest band: ", B, " spatial-block bootstrap refits on ", nw, " parallel workers (", rf$trees_boot, " trees each, prediction only)")
draw_rows <- lapply(seq_len(B), function(b) { set.seed(cfg$seed + b); block_boot_rows(block) })
wenv <- new.env(parent = globalenv())   # the workers get only what a refit needs
for (v in c("x", "yl", "xf", "ids", "id_n", "rf", "cfg", "draw_rows")) assign(v, get(v), envir = wenv)
boot_one <- function(b) {
  tryCatch({
    r <- draw_rows[[b]]
    m <- ranger::ranger(x = x[r, , drop = FALSE], y = yl[r], num.trees = rf$trees_boot, min.node.size = rf$min_node, seed = cfg$seed + b, num.threads = 1)
    s <- rowsum(stats::predict(m, xf, num.threads = 1)$predictions, ids)
    list(b = b, ok = TRUE, v = as.vector(s / as.vector(id_n[rownames(s)])), err = "")
  }, error = function(e) list(b = b, ok = FALSE, v = NULL, err = conditionMessage(e)))
}
environment(boot_one) <- wenv
cl <- parallel::makePSOCKcluster(nw)
bt <- list(); tb0 <- Sys.time()
tryCatch({
  for (st in seq(1, B, by = nw)) {          # one batch = one refit per worker; a progress line after each batch
    bt <- c(bt, parallel::parLapply(cl, st:min(B, st + nw - 1), boot_one))
    done <- length(bt); eb <- as.numeric(difftime(Sys.time(), tb0, units = "mins"))
    say("refit ", done, " of ", B, "; elapsed ", round(eb, 1), " min; estimated time left ", round(eb / done * (B - done), 1), " min")
  }
}, finally = parallel::stopCluster(cl))
t_boot <- as.numeric(difftime(Sys.time(), tb0, units = "mins"))
bad_b <- Filter(function(r) !r$ok, bt)
for (r in bad_b) log_err("forest_bootstrap", paste("refit", r$b), r$err)
if (length(bad_b) > 0) say("WARNING: ", length(bad_b), " of ", B, " refits failed (logs/errors.csv); the band uses the others")
okb <- Filter(function(r) r$ok, bt)
if (length(okb) < 0.9 * B) stop(length(bad_b), " of ", B, " bootstrap refits failed: see logs/errors.csv", call. = FALSE)
BM <- do.call(cbind, lapply(okb, `[[`, "v"))
rid <- rownames(grp_mean(rep(0, length(ids))))        # id order of grp_mean / rowsum (sorted ids)
cur_rf <- tibble::tibble(id = rid, yield = fy, low = apply(BM, 1, stats::quantile, .025), high = apply(BM, 1, stats::quantile, .975),
                         form = "random forest", band = "spatial-block bootstrap refits", n_band = length(okb))
stopifnot(identical(rid, cur_exp$id))

# ---- tables -----------------------------------------------------------------------------------------------------------------------
meta <- nd |> dplyr::distinct(id, area, scenario, when, el_nino, N, plots)
curves <- dplyr::bind_rows(cur_exp, cur_rf) |>
  dplyr::left_join(meta, by = "id", relationship = "many-to-one") |>
  dplyr::mutate(year_held = year_held, k = ifelse(form == "exponential", k_exp, NA_real_),
                area = factor(area, centres$area), scenario = factor(scenario, sc_lev)) |>
  dplyr::arrange(form, area, scenario, N) |>
  dplyr::mutate(area = as.character(area), scenario = as.character(scenario)) |>
  dplyr::select(form, area, scenario, when, el_nino, N, yield, low, high, plots, year_held, k, band, n_band)
stopifnot(nrow(curves) == 2 * nrow(centres) * length(sc_lev) * length(ngrid), !anyNA(curves$low))
tab(curves, "RC5_curves_2050_shapes")
tab(sc_tab, "RC5b_scenarios_2050_shapes")
fit_tab <- dplyr::bind_rows(
  tibble::tibble(part = "exponential", term = co$term, estimate = co$estimate, std.error = co$std.error, note = "log yield scale"),
  tibble::tibble(part = "exponential", term = c("k (kg N/ha, RV11)", "phi (residual SD, log scale)", "sanity all ok", "plots", "draws"),
                 estimate = c(k_exp, phi, as.numeric(isTRUE(san$all_ok)), nrow(d), rp$nsim), std.error = NA_real_, note = ""),
  tibble::tibble(part = "random forest", term = c("training plots (03p)", "trees (main)", "trees per refit", "blocks", "refits requested",
                                                  "refits used", "parallel workers", "share of scenario rows with rain below the training range",
                                                  "share with rain above the training range", "share with CV above the training range",
                                                  "bootstrap (min)", "whole script (min)"),
                 estimate = c(nrow(x), rf$trees, rf$trees_boot, rf$blocks, B, length(okb), nw, out_rng, t_boot, el()), std.error = NA_real_,
                 note = c(rep("", 10), paste(round(t_boot / B * nw, 3), "min per refit per worker"), "")),
  tibble::tibble(part = "settings", term = c("year held (both forms)", "rain2050_cv_pct"), estimate = c(year_held, cv_pct), std.error = NA_real_,
                 note = c("a forest cannot extrapolate time; the exponential uses the same year", "2050 El Nino CV quantile of observed CV")))
tab(fit_tab, "RC5c_shapes_2050_fit")
show <- curves |> dplyr::filter(N %in% c(0, 50, 100)) |>
  dplyr::mutate(v = sprintf("%.0f (%.0f-%.0f)", yield, low, high)) |> dplyr::select(form, area, scenario, N, v)
print(as.data.frame(tidyr::pivot_wider(show, names_from = N, values_from = v, names_prefix = "N")))
say("done in ", el(), " min (forest bootstrap ", round(t_boot, 1), " min, ", round(t_boot / B * nw, 2), " min per refit per worker)")
# ------------------------------- END OF SCRIPT --------------------------------
