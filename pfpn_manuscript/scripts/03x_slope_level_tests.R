# ==============================================================================
# 03x_slope_level_tests.R - do soil condition and management change the level of maize yield, its response to N,
#                           or both? (owner DH 2026-12-24, round 5; main message for the NF paper)
# ------------------------------------------------------------------------------
# What it does
#   Uses fertilised plots AND plots with 0 N (response sample of 03f: IHS cross-sections, sole maize), because only plots
#   with 0 N show the intercept. For each factor (farmer-rated soil quality and erosion, seed rate, number of weedings, date of
#   first weeding, SoilGrids soil carbon) four nested models of yield, with x = N rate (straight line) or sqrt(N rate) (curve
#   that flattens):
#     A  yield = a + b x                       one curve for all classes
#     B  yield = a_class + b x                 classes differ in level only
#     D  yield = a + b_class x                 same level at 0 N, classes differ in slope only
#     C  yield = a_class + b_class x           both
#   + R + CV + seed_OPV + seed_hybrid + OM_used + log_area + (1|wave) + (1|adm2) + (1|ea_w) + (1|hh_w)   [lme4, ML]
#   R line of C: lme4::lmer(yield ~ N * soil_quality + R + CV + ... + (1|wave) + (1|adm2) + (1|ea_w) + (1|hh_w))
#   Tests: likelihood ratio B vs A (level alone), D vs A (slope alone), C vs D (level, slope already in), C vs B (slope, level
#   already in); Holm correction over the six factors. AIC of the four models.
#   1. Each factor alone, on every wave where it is asked.        2. The same in % (log yield; F = 1 if N > 0, lN = log(N / 60)).
#   3. All six factors in one model (waves with all of them).     4. Within the same community (fixed effect of EA x wave).
#   5. Per wave, soil quality, erosion and seed rate.              6. Cluster bootstrap over EAs of the class estimates.
#   Associations in survey data, not causal effects of the soil or the practice.
# Reads   interim/rc_model_choice.rds (03f), interim/survey_covariates.rds (01c), SoilGrids SOC (config revision: soil_soc),
#         params/config.yml (slope_test:, covariates: seed_rate_flag_kg_ha, seed)
# Writes  tables/RV18_slope_level_tests.csv, RV18b_slope_level_estimates.csv, RV18c_joint_model.csv, RV18d_curves_by_class.csv,
#         RV18e_by_wave.csv, RV18f_slope_level_text.csv (no plot, household or coordinate)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03x_slope_level_tests.R")   (after 03f; time printed at the end)
#         without the bootstrap (quick check): Sys.setenv(PFPN_SLOPE_BOOT = "0") first
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here", "lme4", "fixest", "terra"))
#         base packages: stats, parallel
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "tibble", "yaml", "here", "lme4", "fixest", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
source(here::here("pfpn_manuscript", "scripts", "lib_slope_level.R"))   # slope_level_data()
cfg <- load_cfg(); p <- function(...) here::here(...); t0 <- Sys.time()
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
tab <- function(x, f) readr::write_csv(x, p(cfg$paths$tables, paste0(f, ".csv")))
st <- cfg$slope_test; B <- st$boot; if (nzchar(Sys.getenv("PFPN_SLOPE_BOOT"))) B <- as.integer(Sys.getenv("PFPN_SLOPE_BOOT"))
key <- c("source", "hhid", "plot_id")

# ---- 1. data -------------------------------------------------------------------------------------------------------------
d <- slope_level_data(cfg, key); n0 <- attr(d, "n_all")                        # lib_slope_level.R: plots with 0 N and with N, classes of the six factors
FAC <- c(soil = "farmer soil quality", eros = "farmer-reported erosion", seedr = "seed rate tercile", weed = "number of weedings",
         early = "first weeding", socc = "SoilGrids SOC tercile (EA)")
cov <- c("R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area"); cov1 <- paste(cov, collapse = " + ")
re <- "(1 | wave) + (1 | adm2) + (1 | ea_w) + (1 | hh_w)"
d <- d[stats::complete.cases(d[, c(cov, "adm2")]), ]
say(nrow(d), " plots (", sum(d$N == 0), " with 0 N), ", n0 - nrow(d), " without covariates left out")

# ---- 2. helpers ------------------------------------------------------------------------------------------------------------
ctl <- lme4::lmerControl(calc.derivs = FALSE, check.conv.singular = "ignore")
fit <- function(y, rhs, dat, start = NULL) lme4::lmer(stats::as.formula(paste(y, "~", rhs, "+", cov1, "+", re)), data = dat, REML = FALSE, control = ctl, start = start)
rhs_abcd <- function(x, v) c(A = x, B = paste(x, "+", v), D = paste0(x, " + ", x, ":", v), C = paste0(x, " * ", v))
lr_p <- function(m1, m0) { l1 <- stats::logLik(m1); l0 <- stats::logLik(m0)
  stats::pchisq(max(0, 2 * (as.numeric(l1) - as.numeric(l0))), attr(l1, "df") - attr(l0, "df"), lower.tail = FALSE) }
# D has the slopes x:v without the main effect of v; R codes it with one slope per class next to x, i.e. rank deficient by one:
# lme4 drops that column, so the number of parameters is right
four <- function(y, x, v, dat) lapply(rhs_abcd(x, v), function(r) suppressMessages(fit(y, r, dat)))
wald <- function(m, term) { b <- lme4::fixef(m); s <- sqrt(diag(as.matrix(stats::vcov(m)))); i <- match(term, names(b)); stopifnot(!anyNA(i))
  tibble::tibble(estimate = unname(b[i]), low = unname(b[i] - 1.96 * s[i]), high = unname(b[i] + 1.96 * s[i])) }
int_name <- function(b, x, v, l) { a <- paste0(x, ":", v, l); ifelse(a %in% names(b), a, paste0(v, l, ":", x)) }
pc <- function(x) 100 * (exp(x) - 1)

# ---- 3. each factor alone: tests and estimates -----------------------------------------------------------------------------
XF <- c(N = "straight line", sqN = "flattening (sqrt N)"); d$sqN <- sqrt(d$N)
one_factor <- function(v) {
  tests <- est <- curves <- bywave <- keep <- list()
  x <- d[!is.na(d[[v]]), ]; x[[v]] <- droplevels(x[[v]]); lv <- levels(x[[v]]); wv <- sort(unique(x$wave))
  info <- tibble::tibble(factor = FAC[[v]], waves = paste(wv, collapse = ", "), plots = nrow(x), plots_0N = sum(x$N == 0))
  for (f in names(XF)) {
    m <- four("yield", f, v, x); aic <- vapply(m, stats::AIC, numeric(1))
    tests[[paste(v, f)]] <- dplyr::bind_cols(info, tibble::tibble(form = XF[[f]], p_level_alone = lr_p(m$B, m$A), p_slope_alone = lr_p(m$D, m$A),
      p_level_given_slope = lr_p(m$C, m$D), p_slope_given_level = lr_p(m$C, m$B), dAIC_A = aic[["A"]] - min(aic), dAIC_B = aic[["B"]] - min(aic),
      dAIC_D = aic[["D"]] - min(aic), dAIC_C = aic[["C"]] - min(aic), best = names(aic)[which.min(aic)]))
    b <- lme4::fixef(m$C)
    est[[paste(v, f)]] <- dplyr::bind_rows(lapply(lv[-1], function(l) dplyr::bind_rows(
      wald(m$C, paste0(v, l)) |> dplyr::mutate(quantity = "gap at 0 N (kg/ha)"),
      wald(m$C, int_name(b, f, v, l)) |> dplyr::mutate(quantity = "slope difference")) |> dplyr::mutate(class = l))) |>
      dplyr::mutate(factor = FAC[[v]], reference = lv[1], form = XF[[f]], model = "alone, mixed model")
    est[[paste(v, f, "ref")]] <- wald(m$C, f) |> dplyr::mutate(quantity = "slope of the reference class", class = lv[1], factor = FAC[[v]], reference = lv[1], form = XF[[f]], model = "alone, mixed model")
    # curves of model C at the mean of the covariates
    V <- as.matrix(stats::vcov(m$C)); xo <- colMeans(x[, cov])
    curves[[paste(v, f)]] <- dplyr::bind_rows(lapply(lv, function(l) dplyr::bind_rows(lapply(seq(0, 150, by = 5), function(n) {
      z <- if (f == "N") n else sqrt(n); g <- stats::setNames(rep(0, length(b)), names(b)); g["(Intercept)"] <- 1; g[f] <- z; g[cov] <- xo
      if (l != lv[1]) { g[paste0(v, l)] <- 1; g[int_name(b, f, v, l)] <- z }
      e <- sum(g * b); s <- sqrt(drop(t(g) %*% V %*% g))
      tibble::tibble(factor = FAC[[v]], class = l, form = XF[[f]], N = n, yield = e, low = e - 1.96 * s, high = e + 1.96 * s, plots = sum(x[[v]] == l), plots_0N = sum(x[[v]] == l & x$N == 0)) }))))
    if (f == "N") keep[[v]] <- list(x = x, theta = lme4::getME(m$C, "theta"))
  }
  # in %: gap at 0 N, and how the gap changes once N is applied
  h <- c(A = "fert + lN", B = paste("fert + lN +", v), D = paste0("fert + lN + fert:", v), C = paste0("fert + lN + ", v, " + fert:", v))
  m <- lapply(h, function(r) suppressMessages(fit("log_yield", r, x))); aic <- vapply(m, stats::AIC, numeric(1))
  tests[[paste(v, "pct")]] <- dplyr::bind_cols(info, tibble::tibble(form = "in % (log yield)", p_level_alone = lr_p(m$B, m$A), p_slope_alone = lr_p(m$D, m$A),
    p_level_given_slope = lr_p(m$C, m$D), p_slope_given_level = lr_p(m$C, m$B), dAIC_A = aic[["A"]] - min(aic), dAIC_B = aic[["B"]] - min(aic),
    dAIC_D = aic[["D"]] - min(aic), dAIC_C = aic[["C"]] - min(aic), best = names(aic)[which.min(aic)]))
  b <- lme4::fixef(m$C); keep[[v]]$theta_pct <- lme4::getME(m$C, "theta")
  est[[paste(v, "pct")]] <- dplyr::bind_rows(lapply(lv[-1], function(l) dplyr::bind_rows(
    wald(m$C, paste0(v, l)) |> dplyr::mutate(quantity = "gap at 0 N (%)"), wald(m$C, int_name(b, "fert", v, l)) |> dplyr::mutate(quantity = "change of the gap with N (%)")) |>
    dplyr::mutate(class = l))) |> dplyr::mutate(dplyr::across(c(estimate, low, high), pc), factor = FAC[[v]], reference = lv[1], form = "in % (log yield)", model = "alone, mixed model")
  # same community, same year: fixed effect of EA x wave, errors clustered by EA
  m <- fixest::feols(stats::as.formula(paste("yield ~ N *", v, "+", cov1, "| ea_w")), x, cluster = ~ea_w, notes = FALSE)
  ct <- stats::confint(m); b <- stats::coef(m); it <- vapply(lv[-1], function(l) int_name(b, "N", v, l), "")
  w <- fixest::wald(m, keep = paste0("^(", paste(gsub("([+<>=. ])", "\\\\\\1", it), collapse = "|"), ")$"), print = FALSE)
  mk <- function(tm, q) { i <- match(tm, names(b)); tibble::tibble(estimate = unname(b[i]), low = ct[i, 1], high = ct[i, 2], quantity = q, class = lv[-1]) }
  has_lv <- all(paste0(v, lv[-1]) %in% names(b))                       # SOC is one value per EA: its level is inside the fixed effect
  est[[paste(v, "fe")]] <- dplyr::bind_rows(if (has_lv) mk(paste0(v, lv[-1]), "gap at 0 N (kg/ha)"), mk(it, "slope difference")) |>
    dplyr::mutate(factor = FAC[[v]], reference = lv[1], form = XF[["N"]], model = "alone, within the same community", p_joint = ifelse(quantity == "slope difference", w$p, NA))
  # per wave (needs both 0 N and fertilised plots in the smallest class)
  if (v %in% c("soil", "eros", "seedr")) for (yy in wv) {
    z <- x[x$wave == yy, ]; if (min(table(z[[v]], z$N == 0)) < st$min_plots_cell) { say(v, " ", yy, ": a class has fewer than ", st$min_plots_cell, " plots with or without N, wave not fitted"); next }
    mw <- suppressMessages(lme4::lmer(stats::as.formula(paste("yield ~ N *", v, "+", cov1, "+ (1 | adm2) + (1 | ea_w) + (1 | hh_w)")), z, REML = FALSE, control = ctl)); bw <- lme4::fixef(mw)
    bywave[[paste(v, yy)]] <- dplyr::bind_rows(lapply(lv[-1], function(l) dplyr::bind_rows(wald(mw, paste0(v, l)) |> dplyr::mutate(quantity = "gap at 0 N (kg/ha)"),
      wald(mw, int_name(bw, "N", v, l)) |> dplyr::mutate(quantity = "slope difference")) |> dplyr::mutate(class = l, plots = sum(z[[v]] == l), plots_0N = sum(z[[v]] == l & z$N == 0)))) |>
      dplyr::mutate(factor = FAC[[v]], reference = lv[1], wave = yy)
  }
  list(tests = tests, est = est, curves = curves, bywave = bywave, keep = keep)
}
# one R process per factor (each keeps one maths thread)
cl <- parallel::makePSOCKcluster(min(st$workers, length(FAC)))
parallel::clusterExport(cl, c("d", "FAC", "XF", "cov", "cov1", "re", "ctl", "st", "fit", "rhs_abcd", "lr_p", "four", "wald", "int_name", "pc", "say"))
out <- parallel::parLapplyLB(cl, names(FAC), one_factor); parallel::stopCluster(cl)
grab <- function(k) unlist(lapply(out, `[[`, k), recursive = FALSE)
tests <- grab("tests"); est <- grab("est"); curves <- grab("curves"); bywave <- grab("bywave"); keep <- grab("keep")
stopifnot(length(tests) == 3 * length(FAC), setequal(names(keep), names(FAC))); say("factors alone: done")

# ---- 4. all factors in one model ---------------------------------------------------------------------------------------------
x <- d[stats::complete.cases(d[, names(FAC)]), ]; for (v in names(FAC)) x[[v]] <- droplevels(x[[v]])
lev_t <- names(FAC); slo_t <- paste0("N:", names(FAC)); full <- c("N", lev_t, slo_t)
mf <- suppressMessages(fit("yield", paste(full, collapse = " + "), x)); bf <- lme4::fixef(mf)
joint <- dplyr::bind_rows(lapply(names(FAC), function(v) {
  p_s <- lr_p(mf, suppressMessages(fit("yield", paste(setdiff(full, paste0("N:", v)), collapse = " + "), x)))
  # level: leave the factor's intercepts out, keep its slopes
  p_l <- lr_p(mf, suppressMessages(fit("yield", paste(setdiff(full, v), collapse = " + "), x)))
  dplyr::bind_rows(lapply(levels(x[[v]])[-1], function(l) dplyr::bind_rows(
    wald(mf, paste0(v, l)) |> dplyr::mutate(quantity = "gap at 0 N (kg/ha)", p = p_l), wald(mf, int_name(bf, "N", v, l)) |> dplyr::mutate(quantity = "slope difference", p = p_s)) |>
    dplyr::mutate(factor = FAC[[v]], class = l, reference = levels(x[[v]])[1]))) })) |>
  dplyr::mutate(waves = paste(sort(unique(x$wave)), collapse = ", "), plots = nrow(x), plots_0N = sum(x$N == 0))
say("joint model: done (", nrow(x), " plots, ", sum(x$N == 0), " with 0 N)")

# ---- 5. cluster bootstrap over EAs (within wave) of the model C estimates --------------------------------------------------------
boot <- NULL
if (B > 0) {
  jobs <- expand.grid(b = seq_len(B), v = names(FAC), stringsAsFactors = FALSE)
  one <- function(i) {
    v <- jobs$v[i]; x <- keep[[v]]$x; set.seed(cfg$seed + jobs$b[i]); eas <- split(seq_len(nrow(x)), x$ea_w); wv <- vapply(eas, function(k) x$wave[k[1]], numeric(1))
    pick <- unlist(lapply(split(names(eas), wv), function(g) sample(g, replace = TRUE)), use.names = FALSE)
    idx <- eas[pick]; z <- x[unlist(idx, use.names = FALSE), ]; cp <- rep(seq_along(idx), lengths(idx))         # a community drawn twice counts as two
    z$ea_w <- paste(z$ea_w, cp); z$hh_w <- paste(z$hh_w, cp); lv <- levels(x[[v]])
    r <- tryCatch({ m <- suppressMessages(fit("yield", paste("N *", v), z, start = keep[[v]]$theta)); b <- lme4::fixef(m)
      m2 <- suppressMessages(fit("log_yield", paste0("fert + lN + ", v, " + fert:", v), z, start = keep[[v]]$theta_pct)); b2 <- lme4::fixef(m2)
      c(b[paste0(v, lv[-1])], b[vapply(lv[-1], function(l) int_name(b, "N", v, l), "")], pc(b2[paste0(v, lv[-1])]), pc(b2[vapply(lv[-1], function(l) int_name(b2, "fert", v, l), "")])) },
      error = function(e) rep(NA_real_, 4 * (length(lv) - 1)))
    data.frame(v = v, b = jobs$b[i], class = rep(lv[-1], 4), quantity = rep(c("gap at 0 N (kg/ha)", "slope difference", "gap at 0 N (%)", "change of the gap with N (%)"), each = length(lv) - 1), value = unname(r))
  }
  cl <- parallel::makePSOCKcluster(st$workers); parallel::clusterExport(cl, c("jobs", "keep", "cfg", "fit", "int_name", "pc", "ctl", "cov1", "re"))
  say("bootstrap: ", nrow(jobs), " refits on ", st$workers, " workers"); res <- list(); ch <- split(seq_len(nrow(jobs)), ceiling(seq_len(nrow(jobs)) / 100)); tb <- Sys.time()
  for (k in seq_along(ch)) { res[[k]] <- do.call(rbind, parallel::parLapplyLB(cl, ch[[k]], one)); el <- as.numeric(difftime(Sys.time(), tb, units = "mins"))
    say("  part ", k, " of ", length(ch), ", ", round(el, 1), " min, about ", round(el / k * (length(ch) - k), 1), " min left") }
  parallel::stopCluster(cl); res <- do.call(rbind, res)
  boot <- res |> dplyr::summarise(boot_low = stats::quantile(value, .025, na.rm = TRUE), boot_high = stats::quantile(value, .975, na.rm = TRUE), boot_fits = sum(!is.na(value)), .by = c(v, class, quantity)) |>
    dplyr::mutate(factor = unname(FAC[v])) |> dplyr::select(-v)
  if (any(boot$boot_fits < 0.95 * B)) stop("more than 5% of the bootstrap fits failed", call. = FALSE)
}

# ---- 6. tables ---------------------------------------------------------------------------------------------------------------
tests <- dplyr::bind_rows(tests) |> dplyr::mutate(p_slope_given_level_holm = stats::p.adjust(p_slope_given_level, "holm"), p_level_given_slope_holm = stats::p.adjust(p_level_given_slope, "holm"), .by = form)
est <- dplyr::bind_rows(est); est$unit <- ifelse(grepl("%", est$quantity), "%", ifelse(est$quantity == "gap at 0 N (kg/ha)", "kg/ha", ifelse(est$form == XF[["N"]], "kg grain per kg N", "kg grain per sqrt(kg N)")))
if (!is.null(boot)) { n1 <- nrow(est); est <- dplyr::left_join(est, dplyr::mutate(boot, model = "alone, mixed model", form = ifelse(grepl("%", quantity), "in % (log yield)", XF[["N"]])),
  by = c("factor", "class", "quantity", "model", "form"), relationship = "many-to-one"); stopifnot(nrow(est) == n1) }
tab(tests, "RV18_slope_level_tests"); tab(est, "RV18b_slope_level_estimates"); tab(joint, "RV18c_joint_model"); tab(dplyr::bind_rows(curves), "RV18d_curves_by_class"); tab(dplyr::bind_rows(bywave), "RV18e_by_wave")
# one line per class as text, for the reports (bootstrap CI where it was run)
cit <- function(e, dg) { lo <- if ("boot_low" %in% names(e)) e$boot_low else e$low; hi <- if ("boot_high" %in% names(e)) e$boot_high else e$high
  f <- function(z) sub("^-(0(\\.0+)?)$", "\\1", formatC(z, format = "f", digits = dg, big.mark = ",")); paste0(f(e$estimate), " (", f(lo), " to ", f(hi), ")") }
pick <- function(q, dg) { e <- est[est$quantity == q & est$model == "alone, mixed model" & est$form %in% c(XF[["N"]], "in % (log yield)"), ]; stats::setNames(cit(e, dg), paste(e$factor, e$class)) }
pv <- function(z) ifelse(z < 0.001, "< 0.001", ifelse(z < 0.01, formatC(z, format = "f", digits = 3), formatC(z, format = "f", digits = 2)))
u <- dplyr::distinct(est[est$quantity == "gap at 0 N (%)", c("factor", "class", "reference")]); k <- paste(u$factor, u$class); tl <- tests[tests$form == XF[["N"]], ]; j <- match(u$factor, tl$factor)
tab(tibble::tibble(factor = u$factor, comparison = paste(u$class, "vs", u$reference), plots = tl$plots[j], plots_0N = tl$plots_0N[j], gap_0N_kg_ha = pick("gap at 0 N (kg/ha)", 0)[k], gap_0N_pct = pick("gap at 0 N (%)", 0)[k],
  slope_difference = pick("slope difference", 1)[k], p_level = pv(tl$p_level_given_slope)[j], p_slope = pv(tl$p_slope_given_level)[j], p_slope_holm = pv(tl$p_slope_given_level_holm)[j], best_model = tl$best[j]), "RV18f_slope_level_text")
print(as.data.frame(tests[, c(1, 3:5, 6:14)]), digits = 2); print(as.data.frame(est[est$form != XF[["sqN"]], setdiff(names(est), c("form", "unit"))]), digits = 3); print(as.data.frame(joint), digits = 3)
print(as.data.frame(dplyr::bind_rows(bywave)), digits = 3)
say("done in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")
# ------------------------------- END OF SCRIPT --------------------------------
