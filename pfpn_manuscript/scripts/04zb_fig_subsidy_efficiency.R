# ==============================================================================
# 04zb_fig_subsidy_efficiency.R - subsidised fertilizer next to N use efficiency and food shortage (owner DH 2026-12-24; PERSONAL REPORT ONLY)
# ------------------------------------------------------------------------------
# What it does, three figures
#   RV23_subsidy_scatter   one dot per district: PFP-N, AE-N, yield and food shortage (y) against subsidised fertilizer per farm household (x, national
#                          mean of the wave = 1), one column per survey wave.
#   RV23c_subsidy_rank     a  rank correlation over districts between the subsidy and each measure, with 95% CI (solid = CI excludes zero);
#                          b  mean AE-N of the places served if only the regional shares of the fertilizer changed.
#   RV23b_subsidy_maps     district maps per wave: subsidy (national mean = 1), PFP-N, AE-N, food shortage. Grey = too few households or plots.
# Reads   tables/RV22_subsidy_region.csv, RV22b_subsidy_district.csv (03zb), RV23b, RV23c, RV23d (03zc); pfpn_compiled/raw/gadm/gadm41_MWI_1_pk.rds; params/config.yml
# Writes  figures/report/RV23_subsidy_scatter, RV23c_subsidy_rank, RV23b_subsidy_maps .{png,pdf,csv}; RV23b_subsidy_maps.gpkg (district values only)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04zb_fig_subsidy_efficiency.R")   (about 20 seconds; after 03zc)
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg", "scales", "sf", "terra"))
#         base packages: grDevices, grid. Font Arial
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg", "scales", "sf", "terra")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg(); p <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # theme_nf(), theme_map_nf(), scale_bar_nf(), save_fig_nf()
out <- p(cfg$paths$figures, "report"); rt <- function(f) readr::read_csv(p(cfg$paths$tables, paste0(f, ".csv")), show_col_types = FALSE)
r22 <- rt("RV22_subsidy_region"); nat <- r22[r22$region == "Malawi" & r22$measure == "kg_hh", c("wave", "estimate")]; names(nat)[2] <- "national_kg_hh"
d <- dplyr::left_join(rt("RV23b_subsidy_efficiency_district"), nat, by = "wave", relationship = "many-to-one") |> dplyr::mutate(ratio = kg_hh / national_kg_hh)
W <- sort(unique(d$wave)); COL <- c(North = "#1b9e77", Central = "#7570b3", South = "#d95f02")
MS <- c(pfp_gm = "PFP-N\n(kg grain per kg N)", ae_mean = "AE-N\n(kg grain per kg N)", yield_gm = "Yield\n(kg per ha)", food_short_pct = "Farm households\nshort of food (%)")

# ---- 1. districts, every wave ------------------------------------------------------------------------------------------
sc <- lapply(names(MS), function(m) { i <- match(m, names(MS))
  ggplot2::ggplot(dplyr::mutate(d, region = factor(region, names(COL))), ggplot2::aes(ratio, .data[[m]], colour = region)) + ggplot2::geom_vline(xintercept = 1, linewidth = 0.25, colour = "grey70") + ggplot2::geom_point(size = 1.1, alpha = 0.9) +
    ggplot2::facet_wrap(~wave, nrow = 1) + ggplot2::scale_colour_manual(values = COL, name = "Region") + ggplot2::scale_x_continuous(breaks = c(0, 1, 2)) +
    ggplot2::labs(x = if (i == length(MS)) "Subsidised fertilizer per farm household (national mean of the year = 1)" else NULL, y = MS[[m]], tag = letters[i]) + theme_nf() +
    ggplot2::theme(strip.text = if (i == 1) ggplot2::element_text(size = 6.5, face = "bold") else ggplot2::element_blank()) }) |> patchwork::wrap_plots(ncol = 1, guides = "collect") & ggplot2::theme(legend.position = "bottom")
save_fig_nf(sc, "RV23_subsidy_scatter", out, w_mm = 183, h_mm = 185, data = d)

# ---- 2. rank correlations, and the value of the map ------------------------------------------------------------------------
k <- rt("RV23c_subsidy_efficiency_rank"); old <- paste0(min(W), "-", max(W[W < max(W)])); LX <- c(as.character(W), "2024 vs\nearlier")
k <- dplyr::mutate(k, x = factor(ifelse(value_waves == old, LX[length(LX)], value_waves), LX), sig = ifelse(low > 0 | high < 0, "excludes zero", "includes zero"), panel = factor(c(pfp_gm = "PFP-N", ae_mean = "AE-N", yield_gm = "Yield", food_short_pct = "Food shortage")[measure], c("PFP-N", "AE-N", "Yield", "Food shortage")))
ra <- ggplot2::ggplot(k, ggplot2::aes(x, rank_correlation)) + ggplot2::geom_hline(yintercept = 0, linewidth = 0.3, colour = "grey50") + ggplot2::geom_linerange(ggplot2::aes(ymin = low, ymax = high), linewidth = 0.5, colour = "#2166ac") +
  ggplot2::geom_point(ggplot2::aes(shape = sig), size = 1.8, colour = "#2166ac", fill = "white", stroke = 0.6) + ggplot2::scale_shape_manual(values = c("excludes zero" = 19, "includes zero" = 21), name = "95% CI") + ggplot2::facet_wrap(~panel, nrow = 2) +
  ggplot2::scale_y_continuous(limits = c(-1, 1), breaks = seq(-1, 1, 0.5)) + ggplot2::labs(x = "Survey year", y = "Rank correlation with subsidised\nfertilizer per farm household", tag = "a") + theme_nf() + ggplot2::theme(legend.position = "bottom", axis.text.x = ggplot2::element_text(size = 5.2))
a4 <- rt("RV23d_subsidy_allocation"); a4 <- a4[a4$measure == "ae_places_served" & a4$shares_of %in% as.character(W), ]
rb <- ggplot2::ggplot(a4, ggplot2::aes(shares_of, estimate)) + ggplot2::geom_linerange(ggplot2::aes(ymin = low, ymax = high), linewidth = 0.5, colour = "#2166ac") + ggplot2::geom_point(size = 1.8, colour = "#2166ac") +
  ggplot2::scale_y_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.05))) + ggplot2::labs(x = "Year of the regional shares", y = "AE-N of the places served\n(kg grain per kg N)", tag = "b") + theme_nf()
save_fig_nf(patchwork::wrap_plots(ra, rb, nrow = 1, widths = c(2.4, 1)), "RV23c_subsidy_rank", out, w_mm = 183, h_mm = 100, data = k |> dplyr::mutate(x = gsub("\n", " ", as.character(x))))

# ---- 3. maps -----------------------------------------------------------------------------------------------------------------
g <- sf::st_transform(sf::st_as_sf(terra::unwrap(readRDS(p(cfg$paths$gadm, "gadm41_MWI_1_pk.rds")))), 32736); g$district <- g$NAME_1; stopifnot(all(d$district %in% g$district)); bb <- sf::st_bbox(g); sb <- scale_bar_nf(bb, g, breaks_km = c(0, 100))
s22 <- dplyr::left_join(rt("RV22b_subsidy_district"), nat, by = "wave", relationship = "many-to-one") |> dplyr::transmute(wave, district = district_name, subsidy_ratio = kg_hh / national_kg_hh)
lay <- lapply(W, function(w) { z <- dplyr::left_join(g["district"], s22[s22$wave == w, -1], by = "district", relationship = "one-to-one") |> dplyr::left_join(d[d$wave == w, c("district", "households", "plots", "kg_hh", "pfp_gm", "ae_mean", "yield_gm", "food_short_pct")], by = "district", relationship = "one-to-one"); z$wave <- w; z }) |> do.call(what = rbind)
SP <- list(subsidy_ratio = list("Subsidy\n(national\nmean = 1)", c(-Inf, 0.5, 0.75, 1, 1.25, 1.5, Inf), c("below 0.5", "0.5 to 0.75", "0.75 to 1", "1 to 1.25", "1.25 to 1.5", "above 1.5"), c("#8c510a", "#d8b365", "#f6e8c3", "#c7eae5", "#5ab4ac", "#01665e")),
           pfp_gm = list("PFP-N\n(kg grain\nper kg N)", c(-Inf, 12, 16, 20, 24, Inf), c("below 12", "12 to 16", "16 to 20", "20 to 24", "above 24"), c("#feedde", "#fdbe85", "#fd8d3c", "#e6550d", "#a63603")),
           ae_mean = list("AE-N\n(kg grain\nper kg N)", c(-Inf, 3, 6, 9, 12, Inf), c("below 3", "3 to 6", "6 to 9", "9 to 12", "above 12"), c("#eff3ff", "#bdd7e7", "#6baed6", "#3182bd", "#08519c")),
           food_short_pct = list("Households\nshort of\nfood (%)", c(-Inf, 45, 60, 75, 90, Inf), c("below 45", "45 to 60", "60 to 75", "75 to 90", "above 90"), c("#f2f0f7", "#cbc9e2", "#9e9ac8", "#756bb1", "#54278f")))
row_of <- function(i) { v <- names(SP)[i]; sp <- SP[[i]]; cl <- c(stats::setNames(sp[[4]], sp[[3]]), "no data" = "#d9d9d9"); f <- as.character(cut(lay[[v]], sp[[2]], labels = sp[[3]])); f[is.na(f)] <- "no data"; lay$f <- factor(f, names(cl))
  lapply(W, function(w) { a <- ggplot2::ggplot(lay[lay$wave == w, ]) + ggplot2::geom_sf(ggplot2::aes(fill = f), colour = "white", linewidth = 0.12, show.legend = TRUE) + ggplot2::scale_fill_manual(values = cl, drop = FALSE, name = sp[[1]]) +
      ggplot2::labs(subtitle = if (i == 1) w else NULL, tag = if (w == W[1]) letters[i] else NULL) + theme_map_nf() + ggplot2::theme(plot.subtitle = ggplot2::element_text(size = 6.5, hjust = 0.5, face = "bold"), legend.position = "right", legend.direction = "vertical", legend.key.size = grid::unit(3, "mm"))
    if (i == 1 && w == W[1]) a <- a + sb$layers
    a + ggplot2::coord_sf(xlim = bb[c("xmin", "xmax")], ylim = bb[c("ymin", "ymax")], datum = NA) }) |> patchwork::wrap_plots(nrow = 1, guides = "collect") }
save_fig_nf(patchwork::wrap_plots(lapply(seq_along(SP), function(i) patchwork::wrap_elements(row_of(i))), ncol = 1), "RV23b_subsidy_maps", out, w_mm = 165, h_mm = 225, data = sf::st_drop_geometry(lay))
sf::st_write(lay, file.path(out, "RV23b_subsidy_maps.gpkg"), delete_dsn = TRUE, quiet = TRUE)
# ------------------------------- END OF SCRIPT --------------------------------
