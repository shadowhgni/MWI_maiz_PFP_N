# ==============================================================================
# 04g_figures_cgspace.R - figures and small tables for the CGSpace working paper
#                         (owner 2026-12-14 19h: not the same graphs and maps as the paper)
# ------------------------------------------------------------------------------
# What it does
#   Figure C1  map: median PFP-N (kg grain per kg N) of each district, all five survey
#              rounds together (cross-section plots of the main sample), in four classes.
#   Figure C2  national geometric means of PFP-N, maize yield and N rate in each survey
#              round, each as a percentage of its 2010 value, with 95% intervals: shows
#              which of the two (yield or N rate) moved.
#   Figure C3  the published Malawi series (Burke et al. 2022 STOTEN Fig. 2) with its
#              straight line extended until it reaches zero, for all seven points and
#              without the earliest study, against this study's approximate AE-N by round
#              (unadjusted regression, 95% CI) and the trial AE-N (on-station, on-farm).
#   Figure C4  local trend of PFP-N from the varying-slope model (cells of Fig. 4a of the paper) with the
#              districts of the Burke et al. research panel outlined: shows that their sample sits where the
#              decline is steepest. Table T_svc_burke_districts.csv: cells, mean local trend and share of cells
#              whose 95% interval is below zero, inside those districts and in the rest of Malawi.
#   Tables for the report text: T_region_rounds.csv (PFP-N by region and round, survey-
#   weighted geometric mean and 95% CI) and T_ae_rounds.csv (AE-N by round, three methods).
# Reads   pfpn_manuscript/interim/analysis_plots.rds (02/03), pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds,
#         tables/RV1_median_ci_by_round.csv, H1_wave_levels.csv, H5_agronomic_efficiency.csv,
#         RV8_stoten_line_zero.csv (03, 03h), params/stoten2022_points.csv; config.yml (burke_type: sample_districts);
#         figures/Fig4a_local_trend_masked.csv (04b)
# Writes  pfpn_manuscript/figures/cgspace/C1_district_pfpn_map.{png,pdf} (+ _data.csv, .gpkg: district
#         polygons and medians, no plot or household data), C2_index_by_round.{png,pdf} (+ _data.csv),
#         C3_published_line.{png,pdf} (+ _data.csv), C4_local_trend_burke.{png,pdf} (+ _data.csv: grid cells, no
#         plot data); tables/T_region_rounds.csv, T_ae_rounds.csv, T_svc_burke_districts.csv
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04g_figures_cgspace.R")   (seconds), after 03, 03h and 04b
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "sf", "terra", "ragg", "tibble", "tidyr", "scales"))
#         base packages: stats, grDevices, grid, tools, utils; font Arial
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "sf", "terra", "ragg", "tibble", "tidyr", "scales")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
tb  <- function(f) readr::read_csv(p(cfg$paths$tables, f), show_col_types = FALSE)
out <- p(cfg$paths$figures, "cgspace"); dir.create(out, showWarnings = FALSE, recursive = TRUE)
log_err <- function(step, unit, msg) {
  f <- p(cfg$paths$logs, "errors.csv"); new <- !file.exists(f)
  utils::write.table(data.frame(time = format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), skill = "04g_figures_cgspace", step = step, unit = unit, file = "", error = msg),
                     f, sep = ",", row.names = FALSE, col.names = new, append = !new)
}
ink <- "#191919"; ink2 <- "#666666"; grid_col <- "#e6e6e6"; fam <- "Arial"
col <- c(blue = "#257de0", orange = "#f47230", aqua = "#1baf9b", grey = "#8c8c8c")
theme_pub <- function() {
  ggplot2::theme_classic(base_size = 8, base_family = fam) +
    ggplot2::theme(text = ggplot2::element_text(colour = ink), axis.text = ggplot2::element_text(colour = ink2, size = 7),
                   axis.line = ggplot2::element_line(colour = ink2, linewidth = 0.3), axis.ticks = ggplot2::element_line(colour = ink2, linewidth = 0.3),
                   panel.grid.major.y = ggplot2::element_line(colour = grid_col, linewidth = 0.25),
                   legend.text = ggplot2::element_text(size = 7), legend.key.width = grid::unit(6, "mm"))
}
save_fig <- function(g, file, w_mm, h_mm) {
  ggplot2::ggsave(paste0(file, ".png"), g, width = w_mm, height = h_mm, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
  ggplot2::ggsave(paste0(file, ".pdf"), g, width = w_mm, height = h_mm, units = "mm", device = grDevices::cairo_pdf, bg = "white")
  message("written ", file, ".png and .pdf")
}
d <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |> dplyr::filter(L4, !panel)
check_l4_cross_section(nrow(d), cfg, "04g")   # L4 cross-section plots: 11646 main (200 kg per ox-cart), 9918 nooxcart (config harvest)

# ---- C1 district map ----------------------------------------------------------------------------
adm <- sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds"))))
key <- function(x) toupper(gsub("[^A-Za-z]", "", x))
dm <- d |> dplyr::filter(!is.na(adm2)) |> dplyr::summarise(plots = dplyr::n(), median_pfp = stats::median(pfp), .by = adm2) |>
  dplyr::mutate(k = key(adm2))
adm$k <- key(adm$NAME_1)
unmatched <- setdiff(dm$k, adm$k)
if (length(unmatched) > 0) { log_err("C1", "districts", paste("not in GADM:", paste(unmatched, collapse = ", "))); stop("district names not matched to GADM: ", paste(unmatched, collapse = ", ")) }
stopifnot(!anyDuplicated(dm$k), !anyDuplicated(adm$k))
mp <- dplyr::left_join(adm, dm, by = "k", relationship = "one-to-one") |>
  dplyr::mutate(cls = cut(median_pfp, c(0, 15, 20, 25, Inf), labels = c("< 15", "15-20", "20-25", "> 25"), right = FALSE),
                cls = factor(ifelse(is.na(cls) | plots < 30, "fewer than 30 plots", as.character(cls)), c("< 15", "15-20", "20-25", "> 25", "fewer than 30 plots")))
if (any(is.na(mp$median_pfp))) log_err("C1", "districts", paste("no plots:", paste(mp$NAME_1[is.na(mp$median_pfp)], collapse = ", ")))
sf::st_write(mp[, c("NAME_1", "plots", "median_pfp", "cls")], file.path(out, "C1_district_pfpn_map.gpkg"), delete_dsn = TRUE, quiet = TRUE)
readr::write_csv(sf::st_drop_geometry(mp)[, c("NAME_1", "plots", "median_pfp", "cls")], file.path(out, "C1_district_pfpn_map_data.csv"))
pal <- c(`< 15` = "#fde0c5", `15-20` = "#f9a66c", `20-25` = "#e8622c", `> 25` = "#a83213", `fewer than 30 plots` = "#e9e9e9")
g1 <- ggplot2::ggplot(mp) + ggplot2::geom_sf(ggplot2::aes(fill = cls), colour = "white", linewidth = 0.2) +
  ggplot2::scale_fill_manual(values = pal, name = "Median PFP-N\n(kg grain per kg N)", drop = FALSE) +
  ggplot2::coord_sf(expand = FALSE) + theme_pub() +
  ggplot2::theme(axis.line = ggplot2::element_blank(), axis.text = ggplot2::element_blank(), axis.ticks = ggplot2::element_blank(),
                 panel.grid.major.y = ggplot2::element_blank(), legend.position = "right")
save_fig(g1, file.path(out, "C1_district_pfpn_map"), 90, 120)

# ---- C2 index by round --------------------------------------------------------------------------
rv1 <- tb("RV1_median_ci_by_round.csv")
ix <- rv1 |> dplyr::mutate(var = dplyr::case_when(grepl("^PFP", variable) ~ "Grain per kg N (PFP-N)", grepl("^yield", variable) ~ "Maize yield",
                                                  grepl("^N rate", variable) ~ "N rate"))
stopifnot(!anyNA(ix$var), nrow(ix) == 15)
ix <- ix |> dplyr::group_by(var) |> dplyr::mutate(base = gmean[wave == 2010], idx = 100 * gmean / base, lo = 100 * gmean_low / base, hi = 100 * gmean_high / base) |>
  dplyr::ungroup() |> dplyr::mutate(var = factor(var, c("Grain per kg N (PFP-N)", "Maize yield", "N rate")))
readr::write_csv(ix, file.path(out, "C2_index_by_round_data.csv"))
vc <- stats::setNames(col[c("blue", "orange", "grey")], levels(ix$var))
pd <- ggplot2::position_dodge(width = 0.9)
g2 <- ggplot2::ggplot(ix, ggplot2::aes(wave, idx, colour = var)) +
  ggplot2::geom_hline(yintercept = 100, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_line(position = pd, linewidth = 0.4) +
  ggplot2::geom_errorbar(ggplot2::aes(ymin = lo, ymax = hi), width = 0, position = pd, linewidth = 0.4) +
  ggplot2::geom_point(position = pd, size = 1.8) +
  ggplot2::scale_colour_manual(values = vc, name = NULL) +
  ggplot2::scale_x_continuous(breaks = c(2010, 2013, 2016, 2019, 2024)) +
  ggplot2::labs(x = "Survey year (season ending)", y = "Percentage of the 2010 value") +
  theme_pub() + ggplot2::theme(legend.position = "top")
save_fig(g2, file.path(out, "C2_index_by_round"), 120, 85)

# ---- C3 published line extended to zero ----------------------------------------------------------
st <- readr::read_csv(p(cfg$paths$stoten_points), show_col_types = FALSE) |>
  dplyr::mutate(mid = (period_start + period_end) / 2, point = dplyr::coalesce(response_point, (response_low + response_high) / 2))
fit_line <- function(s) stats::coef(stats::lm(point ~ mid, s))
lines <- dplyr::bind_rows(lapply(list(`All seven published points` = st, `Without the earliest study` = st[st$study != "Wiyo & Feyen", ]), function(s) {
  b <- fit_line(s); x0 <- -b[[1]] / b[[2]]; tibble::tibble(x = c(min(s$mid), x0), y = c(b[[1]] + b[[2]] * min(s$mid), 0))
}), .id = "line")
rv8 <- tb("RV8_stoten_line_zero.csv")
chk <- lines |> dplyr::filter(y == 0) |> dplyr::pull(x)
stopifnot(abs(chk[1] - rv8$year_zero[1]) < 0.01, abs(chk[2] - rv8$year_zero[2]) < 0.01)
ae <- tb("H5_agronomic_efficiency.csv")
ae_r <- ae |> dplyr::filter(model == "unadjusted regression", wave %in% c("2010", "2013", "2016", "2019", "2024")) |>
  dplyr::transmute(year = as.numeric(wave), ae = estimate, lo = ci_low, hi = ci_high)
stopifnot(nrow(ae_r) == 5)
tri <- ae |> dplyr::filter(grepl("trials", model)) |> dplyr::transmute(what = model, ae = estimate)
stopifnot(nrow(tri) == 2)
readr::write_csv(dplyr::bind_rows(dplyr::mutate(st[, c("study", "period_start", "period_end", "mid", "point")], series = "published"),
                                  dplyr::mutate(ae_r, series = "this study, approximate AE-N"),
                                  dplyr::mutate(lines, series = "straight line")), file.path(out, "C3_published_line_data.csv"))
lc <- c(`All seven published points` = ink, `Without the earliest study` = ink2)
g3 <- ggplot2::ggplot() +
  ggplot2::annotate("rect", xmin = -Inf, xmax = Inf, ymin = min(tri$ae), ymax = max(tri$ae), fill = "#dcdcdc", alpha = 0.6) +
  ggplot2::geom_hline(yintercept = 0, colour = ink2, linewidth = 0.3) +
  ggplot2::geom_line(data = lines, ggplot2::aes(x, y, linetype = line), colour = ink, linewidth = 0.5) +
  ggplot2::geom_errorbarh(data = st, ggplot2::aes(y = point, xmin = period_start, xmax = period_end), height = 0, colour = ink, linewidth = 0.35) +
  ggplot2::geom_point(data = st, ggplot2::aes(mid, point, shape = "Published estimates"), colour = ink, size = 1.8) +
  ggplot2::geom_errorbar(data = ae_r, ggplot2::aes(x = year, ymin = lo, ymax = hi), width = 0, colour = col[["orange"]], linewidth = 0.45) +
  ggplot2::geom_point(data = ae_r, ggplot2::aes(year, ae, shape = "This study (national surveys)"), colour = col[["orange"]], size = 2) +
  ggplot2::annotate("text", x = 1984.5, y = mean(tri$ae), label = "Trials", hjust = 0, size = 2.5, family = fam, colour = ink2) +
  ggplot2::scale_linetype_manual(values = c(`All seven published points` = "solid", `Without the earliest study` = "22"), name = "Straight line") +
  ggplot2::scale_shape_manual(values = c(`Published estimates` = 16, `This study (national surveys)` = 15), name = NULL) +
  ggplot2::scale_x_continuous(breaks = seq(1985, 2025, 5), limits = c(1984, 2026)) +
  ggplot2::labs(x = "Year", y = "Extra grain per kg N (kg/kg)") +
  ggplot2::guides(shape = ggplot2::guide_legend(override.aes = list(colour = c(ink, col[["orange"]])), order = 1), linetype = ggplot2::guide_legend(order = 2)) +
  theme_pub() + ggplot2::theme(legend.position = "top", legend.box = "vertical", legend.spacing.y = grid::unit(0, "mm"))
save_fig(g3, file.path(out, "C3_published_line"), 150, 95)

# ---- tables for the report --------------------------------------------------------------------------
wl <- tb("H1_wave_levels.csv") |> dplyr::filter(model == "cross-section", outcome == "PFP-N") |>
  dplyr::transmute(region = tools::toTitleCase(tolower(region)), wave = as.integer(sub("factor\\(wave\\)", "", term)),
                   pfp = exp(estimate), lo = exp(ci_low), hi = exp(ci_high), plots = n)
stopifnot(nrow(wl) == 20)
readr::write_csv(wl, p(cfg$paths$tables, "T_region_rounds.csv"))
aet <- ae |> dplyr::filter(wave %in% c("2010", "2013", "2016", "2019", "2024")) |>
  dplyr::transmute(method = model, wave = as.integer(wave), ae = estimate, lo = ci_low, hi = ci_high, plots = n)
stopifnot(nrow(aet) == 15)
readr::write_csv(aet, p(cfg$paths$tables, "T_ae_rounds.csv"))
print(as.data.frame(wl), digits = 3); print(as.data.frame(aet), digits = 3)
print(sf::st_drop_geometry(mp)[, c("NAME_1", "plots", "median_pfp")], digits = 3)

# ---- C4 local trend with the Burke et al. panel districts ---------------------------------------------------
# cells of the varying-slope map (Fig. 4a: maize mask, 95% interval from 500 draws) assigned to districts
svc <- readr::read_csv(p(cfg$paths$figures, "Fig4a_local_trend_masked.csv"), show_col_types = FALSE)
bd <- cfg$burke_type$sample_districts
if (!all(key(bd) %in% adm$k)) stop("burke_type: sample_districts not in GADM: ", paste(bd[!key(bd) %in% adm$k], collapse = ", "))
pts <- sf::st_as_sf(svc, coords = c("lon", "lat"), crs = sf::st_crs(adm), remove = FALSE)
hit <- sf::st_join(pts, adm[, c("NAME_1", "k")], join = sf::st_intersects, left = TRUE)
if (nrow(hit) != nrow(svc)) stop("C4: a grid cell fell in two districts")
n_out <- sum(is.na(hit$k))
if (n_out > 0) log_err("C4", "grid cells", paste(n_out, "cells outside GADM districts (lake shore) left out of the summary"))
hit <- hit[!is.na(hit$k), ] |> sf::st_drop_geometry() |>
  dplyr::mutate(group = ifelse(k %in% key(bd), "Burke et al. panel districts", "Rest of Malawi"),
                below = class != "interval includes zero" & pct_high < 0)
sm <- dplyr::bind_rows(hit, dplyr::mutate(hit, group = "Malawi")) |>
  dplyr::summarise(cells = dplyr::n(), mean_trend = mean(pct_year), median_trend = stats::median(pct_year),
                   share_below_zero = mean(below), .by = group)
sm_d <- hit |> dplyr::filter(group == "Burke et al. panel districts") |>
  dplyr::summarise(cells = dplyr::n(), mean_trend = mean(pct_year), median_trend = stats::median(pct_year),
                   share_below_zero = mean(below), .by = NAME_1) |> dplyr::rename(group = NAME_1)
tsv <- dplyr::bind_rows(sm, sm_d)
readr::write_csv(tsv, p(cfg$paths$tables, "T_svc_burke_districts.csv"))
readr::write_csv(hit[, c("lon", "lat", "pct_year", "pct_low", "pct_high", "class", "NAME_1", "group")], file.path(out, "C4_local_trend_burke_data.csv"))
ixx <- round((svc$lon - min(svc$lon)) / 0.05); iyy <- round((svc$lat - min(svc$lat)) / 0.05)
dots <- svc[svc$class != "interval includes zero" & ixx %% 2 == 0 & iyy %% 2 == 0, ] |> dplyr::mutate(key = "95% interval excludes 0")
lim <- max(abs(stats::quantile(svc$pct_year, c(.02, .98))))
bpol <- adm[adm$k %in% key(bd), ] |> dplyr::mutate(key = "Districts of the Burke et al. panel")
g4 <- ggplot2::ggplot() +
  ggplot2::geom_raster(data = svc, ggplot2::aes(lon, lat, fill = pct_year)) +
  ggplot2::geom_sf(data = adm, fill = NA, colour = ink2, linewidth = 0.15) +
  ggplot2::geom_sf(data = bpol, ggplot2::aes(linetype = key), fill = NA, colour = ink, linewidth = 0.7) +
  ggplot2::geom_point(data = dots, ggplot2::aes(lon, lat, shape = key), size = 0.12, colour = ink) +
  ggplot2::scale_shape_manual(values = c(`95% interval excludes 0` = 16), name = NULL,
                              guide = ggplot2::guide_legend(override.aes = list(size = 0.8), order = 2)) +
  ggplot2::scale_linetype_manual(values = c(`Districts of the Burke et al. panel` = "solid"), name = NULL,
                                 guide = ggplot2::guide_legend(order = 3, override.aes = list(fill = NA))) +
  ggplot2::scale_fill_gradient2(low = "#b2182b", mid = "#f2f2f2", high = "#2166ac", midpoint = 0, limits = c(-lim, lim),
                                oob = scales::squish, name = "Local trend\nof PFP-N\n(% per year)", guide = ggplot2::guide_colourbar(order = 1)) +
  ggplot2::scale_x_continuous(breaks = c(33, 34, 35, 36)) +
  ggplot2::coord_sf(expand = FALSE) + ggplot2::labs(x = NULL, y = NULL) +
  theme_pub() + ggplot2::theme(axis.line = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_blank(),
                               legend.position = "right", legend.key.size = grid::unit(4, "mm"))
save_fig(g4, file.path(out, "C4_local_trend_burke"), 120, 140)
print(as.data.frame(tsv), digits = 3)

# ------------------------------- END OF SCRIPT --------------------------------
