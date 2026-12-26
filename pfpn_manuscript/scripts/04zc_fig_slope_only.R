# ==============================================================================
# 04zc_fig_slope_only.R - predicted yield curves when classes may differ in level only, in slope only, or in both
#                         (owner DH 2026-12-26; personal report only)
# ------------------------------------------------------------------------------
# What it does
#   Refits the models of 03x (same plots, covariates and random effects) and draws their predicted curves, 95% CI band,
#   covariates at the sample mean. x = N rate (straight line) or sqrt(N rate) (flattening).
#     row 1  B  yield = a_class + b x          levels only      R: yield ~ N + soil + R + CV + ... + (1 | wave) + (1 | adm2) + (1 | ea_w) + (1 | hh_w)
#     row 2  D  yield = a + b_class x          slopes only      R: yield ~ N + N:soil + ...
#     row 3  C  yield = a_class + b_class x    both             R: yield ~ N * soil + ...
#   Columns: farmer-rated soil quality and erosion, seed rate, number of weedings, first weeding, SoilGrids soil carbon.
#   The likelihood ratio tests are recomputed and must equal those of RV18 (the script stops if not).
#   p_level_wald and p_slope_wald test the same class terms inside model C alone (joint Wald test), without fitting D or B.
#   Associations in survey data, not causal effects.
# Reads   interim/rc_model_choice.rds (03f), interim/survey_covariates.rds (01c), SoilGrids SOC, params/config.yml, tables/RV18_slope_level_tests.csv (03x)
# Writes  tables/RV24_curves_three_models.csv, RV24b_slopes_only_vs_after_level.csv;
#         figures/report/RV24_curves_three_models.{png,pdf}, RV24_curves_three_models_flattening.{png,pdf},
#         RV24_level_and_slope_talk.png (model C only, large text, for the talk)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04zc_fig_slope_only.R")   (about 2 minutes; after 03x)
# Needs   install.packages(c("dplyr", "readr", "tibble", "yaml", "here", "lme4", "terra", "ggplot2", "patchwork", "scales", "ragg"))
#         base packages: stats, parallel, grid, grDevices. Font Arial
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "tibble", "yaml", "here", "lme4", "terra", "ggplot2", "patchwork", "scales", "ragg")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
source(here::here("pfpn_manuscript", "scripts", "lib_slope_level.R"))   # slope_level_data()
cfg <- load_cfg(); p <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # theme_nf()

# ---- 1. data (as in 03x) -------------------------------------------------------------------------------------------------
d <- slope_level_data(cfg, c("source", "hhid", "plot_id"))
FAC <- c(soil = "farmer soil quality", eros = "farmer-reported erosion", seedr = "seed rate tercile", weed = "number of weedings",
         early = "first weeding", socc = "SoilGrids SOC tercile (EA)")
XF <- c(N = "straight line", sqN = "flattening (sqrt N)"); d$sqN <- sqrt(d$N)
cov <- c("R", "CV", "seed_OPV", "seed_hybrid", "OM_used", "log_area")
d <- d[stats::complete.cases(d[, c(cov, "adm2")]), ]
MOD <- c(B = "Levels only", D = "Slopes only", C = "Levels and slopes")

# ---- 2. fits, tests and curves -------------------------------------------------------------------------------------------
one <- function(v) {
  x <- d[!is.na(d[[v]]), ]; x[[v]] <- droplevels(x[[v]]); lv <- levels(x[[v]]); k <- lv[-1]
  for (i in seq_along(k)) x[[paste0("a", i)]] <- as.numeric(x[[v]] == k[i])               # level of class i against the reference
  re <- "(1 | wave) + (1 | adm2) + (1 | ea_w) + (1 | hh_w)"; ctl <- lme4::lmerControl(calc.derivs = FALSE, check.conv.singular = "ignore")
  cu <- te <- list()
  for (f in names(XF)) {
    for (i in seq_along(k)) x[[paste0("b", i)]] <- x[[paste0("a", i)]] * x[[f]]             # slope of class i against the reference
    a <- paste0("a", seq_along(k)); b <- paste0("b", seq_along(k)); tm <- list(A = NULL, B = a, D = b, C = c(a, b))
    m <- lapply(tm, function(z) suppressMessages(lme4::lmer(stats::as.formula(paste("yield ~", paste(c(f, z, cov, re), collapse = " + "))), x, REML = FALSE, control = ctl)))
    lr <- function(u, w) { l1 <- stats::logLik(m[[u]]); l0 <- stats::logLik(m[[w]])
      stats::pchisq(max(0, 2 * (as.numeric(l1) - as.numeric(l0))), attr(l1, "df") - attr(l0, "df"), lower.tail = FALSE) }
    wd <- function(u, q) { e <- lme4::fixef(m[[u]])[b]; s <- sqrt(diag(as.matrix(stats::vcov(m[[u]]))))[match(b, names(lme4::fixef(m[[u]])))]
      stats::setNames(data.frame(unname(e), unname(e - 1.96 * s), unname(e + 1.96 * s)), paste0(q, c("", "_low", "_high"))) }
    # joint Wald test inside one model: are all these class coefficients zero? For the levels this needs no slopes-only model
    wj <- function(u, q) { e <- lme4::fixef(m[[u]]); i <- match(q, names(e)); W <- as.matrix(stats::vcov(m[[u]]))[i, i, drop = FALSE]
      stats::pchisq(drop(t(e[i]) %*% solve(W, e[i])), length(i), lower.tail = FALSE) }
    te[[f]] <- dplyr::bind_cols(tibble::tibble(factor = FAC[[v]], form = XF[[f]], class = k, reference = lv[1]), wd("D", "slope_diff_slopes_only"), wd("C", "slope_diff_after_level"),
      tibble::tibble(p_slopes_only = lr("D", "A"), p_slope_after_level = lr("C", "B"), p_level_after_slope = lr("C", "D"), p_level_wald = wj("C", a), p_slope_wald = wj("C", b), AIC_both = stats::AIC(m$C),
                     dAIC_levels_only = stats::AIC(m$B) - stats::AIC(m$C), dAIC_slopes_only = stats::AIC(m$D) - stats::AIC(m$C)))
    for (u in names(MOD)) { be <- lme4::fixef(m[[u]]); V <- as.matrix(stats::vcov(m[[u]])); xo <- colMeans(x[, cov])
      for (l in lv) for (n in c(0, .25, .5, 1:4, seq(5, 150, by = 5))) {
        z <- if (f == "N") n else sqrt(n); g <- stats::setNames(numeric(length(be)), names(be)); g["(Intercept)"] <- 1; g[f] <- z; g[cov] <- xo
        i <- match(l, k); if (!is.na(i)) { if (u != "D") g[a[i]] <- 1; if (u != "B") g[b[i]] <- z }
        e <- sum(g * be); s <- sqrt(drop(t(g) %*% V %*% g))
        cu[[length(cu) + 1]] <- data.frame(factor = FAC[[v]], form = XF[[f]], model = MOD[[u]], class = l, class_no = match(l, lv), N = n, yield = e, low = e - 1.96 * s, high = e + 1.96 * s) } }
  }
  list(cu = dplyr::bind_rows(cu), te = dplyr::bind_rows(te))
}
cl <- parallel::makePSOCKcluster(min(cfg$slope_test$workers, length(FAC)))
parallel::clusterExport(cl, c("d", "FAC", "XF", "cov", "MOD")); out <- parallel::parLapplyLB(cl, names(FAC), one); parallel::stopCluster(cl)
cu <- dplyr::bind_rows(lapply(out, `[[`, "cu")); te <- dplyr::bind_rows(lapply(out, `[[`, "te"))
# same tests as 03x?
old <- readr::read_csv(p(cfg$paths$tables, "RV18_slope_level_tests.csv"), show_col_types = FALSE)
ck <- dplyr::inner_join(te, old, by = c("factor", "form"), relationship = "many-to-one"); stopifnot(nrow(ck) == nrow(te))
df <- max(abs(log(ck$p_level_wald) - log(ck$p_level_given_slope)), abs(log(ck$p_slope_after_level) - log(ck$p_slope_given_level)))
if (df > 0.05) stop("the tests differ from RV18 (largest difference in log p ", signif(df, 3), "): rerun 03x first", call. = FALSE)
message("tests equal to RV18 (largest difference in log p: ", signif(df, 2), ")")
readr::write_csv(cu, p(cfg$paths$tables, "RV24_curves_three_models.csv")); readr::write_csv(te, p(cfg$paths$tables, "RV24b_slopes_only_vs_after_level.csv"))

# ---- 3. figures ------------------------------------------------------------------------------------------------------------
TIT <- c("Soil quality", "Erosion", "Seed rate", "Weedings", "First weeding", "Soil organic C"); names(TIT) <- FAC
short <- function(x) sub("<= ", "\u2264 ", sub(" weedings$", "", sub("^(erosion|seed rate|SOC|first weeding) ", "", x)))
COL <- c("#1B7837", "#E08214", "#762A83")                                    # reference class, second, third
panel <- function(q, u, fo, top, left, bottom) {
  z <- cu[cu$factor == q & cu$model == u & cu$form == fo, ]; z$class <- factor(short(z$class), short(unique(z$class[order(z$class_no)])))
  ggplot2::ggplot(z, ggplot2::aes(N, yield, colour = class, fill = class)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = low, ymax = high), alpha = .13, colour = NA) + ggplot2::geom_line(linewidth = .7) +
    ggplot2::scale_colour_manual(NULL, values = COL, aesthetics = c("colour", "fill")) +
    ggplot2::scale_x_continuous(breaks = c(0, 50, 100, 150)) + ggplot2::scale_y_continuous(breaks = seq(0, 2500, 500), labels = scales::comma) +
    ggplot2::coord_cartesian(ylim = c(0, 2400)) +
    ggplot2::labs(title = if (top) TIT[[q]], x = if (bottom) "N rate (kg N ha\u207b\u00b9)", y = if (left) paste0(u, "\nYield (kg ha\u207b\u00b9)")) +
    theme_nf() + ggplot2::theme(legend.position = if (bottom) "bottom" else "none", legend.direction = "vertical", plot.title = ggplot2::element_text(size = 8, face = "bold", hjust = .5))
}
for (fo in XF) {
  g <- list(); for (u in MOD) for (q in FAC) g[[length(g) + 1]] <- panel(q, u, fo, u == MOD[[1]], q == FAC[[1]], u == MOD[[3]])
  w <- patchwork::wrap_plots(g, ncol = length(FAC)); f <- p(cfg$paths$figures, "report", paste0("RV24_curves_three_models", if (fo != XF[[1]]) "_flattening"))
  ggplot2::ggsave(paste0(f, ".png"), w, width = 270, height = 175, units = "mm", dpi = 300, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(paste0(f, ".pdf"), w, width = 270, height = 175, units = "mm", device = grDevices::cairo_pdf)
}
# talk: levels and slopes free (model C), straight line, six factors in two rows
g <- lapply(FAC, function(q) panel(q, MOD[["C"]], XF[["N"]], TRUE, q %in% FAC[c(1, 4)], TRUE) +
  ggplot2::labs(y = if (q %in% FAC[c(1, 4)]) "Yield (kg ha\u207b\u00b9)", x = if (q %in% FAC[4:6]) "N rate (kg N ha\u207b\u00b9)") +
  ggplot2::theme(text = ggplot2::element_text(size = 13), axis.text = ggplot2::element_text(size = 11), axis.title = ggplot2::element_text(size = 12), plot.title = ggplot2::element_text(size = 14, face = "bold", hjust = .5),
                 legend.position = "inside", legend.position.inside = c(.02, 1), legend.justification = c(0, 1), legend.text = ggplot2::element_text(size = 11), legend.key.height = grid::unit(4.5, "mm"), legend.background = ggplot2::element_blank()))
g <- lapply(g, function(z) { z$layers[[2]]$aes_params$linewidth <- 1.1; z })
ggplot2::ggsave(p(cfg$paths$figures, "report", "RV24_level_and_slope_talk.png"), patchwork::wrap_plots(g, ncol = 3), width = 200, height = 140, units = "mm", dpi = 300, device = ragg::agg_png, bg = "white")
print(as.data.frame(te), digits = 2)
# ------------------------------- END OF SCRIPT --------------------------------
