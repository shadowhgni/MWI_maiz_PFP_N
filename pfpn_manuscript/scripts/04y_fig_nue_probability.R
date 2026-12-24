# ==============================================================================
# 04y_fig_nue_probability.R - chance of reaching a given PFP-N or AE-N: farmers' fields, crop cuts and trials (round 5, personal report)
# ------------------------------------------------------------------------------
# What it does
#   a, b  share of plots (%) at or above each value of PFP-N (a) and AE-N (b), by source.   c, d  the same for the IHS, by region.
#   e, f  the same for the IHS, by survey wave. Points = the values of config nue_probability; bars = 95% CI (bootstrap over clusters).
#   The line only links the points of one group; it is not a model. AE-N of the IHS = forest prediction of the yield without N (03p), 0 N crop cuts have no pair.
# Reads   tables/RV21_nue_probability.csv (03za); params/config.yml
# Writes  figures/report/RV21_nue_probability.{png,pdf,csv}
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04y_fig_nue_probability.R")   (about 15 seconds; after 03za)
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg"))
#         base packages: grDevices, grid. Font Arial
# ==============================================================================
rm(list = ls())
pkgs <- c("dplyr", "readr", "yaml", "here", "ggplot2", "patchwork", "ragg")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)
source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg(); p <- function(...) here::here(...)
source(p("pfpn_manuscript", "scripts", "lib_fig_nf.R"))                 # theme_nf(), save_fig_nf(), NF
x <- readr::read_csv(p(cfg$paths$tables, "RV21_nue_probability.csv"), show_col_types = FALSE); CC <- unlist(cfg$sources$crop_cut_labels)
SRC <- c("IHS" = "Farmers' fields (IHS)"); SRC[CC[["eia"]]] <- "Crop cuts 2022/23"; SRC[CC[["aidi"]]] <- "Crop cuts 2023/24"; SRC["On-farm trials"] <- "On-farm trials"; SRC["On-station trials"] <- "On-station trials"
x <- x |> dplyr::mutate(lab = ifelse(group_type == "all", SRC[source], group)); stopifnot(!anyNA(x$lab))
COL <- list(all = stats::setNames(c("#0072B2", "#E69F00", "#D55E00", "#009E73", "#6D2202"), SRC), region = c(North = "#1b9e77", Central = "#7570b3", South = "#d95f02"),
            wave = stats::setNames(c("#bdd7e7", "#6baed6", "#3182bd", "#08519c", "#08234a"), c("2010", "2013", "2016", "2019", "2024")))
one <- function(gt, me, tag) {
  z <- x[x$group_type == gt & x$measure == me, ]; z$lab <- factor(z$lab, names(COL[[gt]])); stopifnot(!anyNA(z$lab), nrow(z) > 0); dg <- ggplot2::position_dodge(width = 1.6)
  ggplot2::ggplot(z, ggplot2::aes(at, estimate, colour = lab, group = lab)) + ggplot2::geom_line(linewidth = 0.4, position = dg, show.legend = TRUE) +
    ggplot2::geom_linerange(ggplot2::aes(ymin = low, ymax = high), linewidth = 0.4, position = dg, show.legend = TRUE) + ggplot2::geom_point(size = 1.2, position = dg, show.legend = TRUE) +
    ggplot2::scale_colour_manual(values = COL[[gt]], drop = FALSE, name = c(all = "Source", region = "Region (IHS)", wave = "Survey year (IHS)")[[gt]]) +
    ggplot2::scale_y_continuous(limits = c(0, 101), breaks = seq(0, 100, 25), expand = ggplot2::expansion(c(0, 0.02))) + ggplot2::scale_x_continuous(breaks = sort(unique(z$at))) +
    ggplot2::labs(x = if (me == "PFP-N") "PFP-N (kg grain per kg N)" else "AE-N (kg grain per kg N)", y = "Plots at or above (%)", tag = tag) + theme_nf() + ggplot2::theme(legend.position = if (me == "PFP-N") "none" else "right")
}
g <- patchwork::wrap_plots(one("all", "PFP-N", "a"), one("all", "AE-N", "b"), one("region", "PFP-N", "c"), one("region", "AE-N", "d"), one("wave", "PFP-N", "e"), one("wave", "AE-N", "f"), ncol = 2)
save_fig_nf(g, "RV21_nue_probability", p(cfg$paths$figures, "report"), w_mm = 183, h_mm = 165, data = dplyr::select(x, -lab))
# ------------------------------- END OF SCRIPT --------------------------------
