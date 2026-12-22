# =============================================================================
# 03b.frontier_linear_y.R
# What it does: redraws figure 1_5 "Survey plots against the trial yield
#   frontier" (made by 03.pfpn_analysis.R, log y axis) with a LINEAR y axis.
#   Survey plots: 2-D bin counts (colour, log colour scale); trial plots: open
#   circles; red lines: trial yield quantiles (q50, q90, q95) given N, the
#   same quantile-regression curves as the original (read, not refitted).
#   The y axis stops at the maize yield cap (12,000 kg/ha, owner rule); the
#   number of survey and trial plots above it is printed in the console and
#   in the subtitle-free caption line of the log.
# Reads:  pfpn_analysis/tables/fig_1_5_survey_vs_trial_frontier.csv    (survey plots)
#         pfpn_analysis/tables/fig_1_5_survey_vs_trial_frontier_2.csv  (trial plots)
#         pfpn_analysis/tables/fig_1_5_survey_vs_trial_frontier_3.csv  (quantile curves)
# Writes: pfpn_analysis/figures/1_5_survey_vs_trial_frontier_linear.png
#         pfpn_analysis/tables/fig_1_5_survey_vs_trial_frontier_linear_bins.csv
#           (bin counts drawn, no plot ids or coordinates)
# Run:    open R in the project folder (PFP_N_MWI), then
#           source("pfpn_scripts/03b.frontier_linear_y.R")
#         or "C:/Program Files/R/R-4.6.1/bin/Rscript.exe" pfpn_scripts/03b.frontier_linear_y.R
# Needs:  install.packages(c("ggplot2", "here", "readr")) once; base packages
#         stats, utils. No drive mapping needed.
# =============================================================================

rm(list = ls())

pk <- c("ggplot2", "here", "readr")
miss <- pk[!vapply(pk, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss)) stop("install first: install.packages(c(", paste0('"', miss, '"', collapse = ", "), "))", call. = FALSE)

y_max <- 12000   # maize yield cap used in the project (kg/ha)
tab   <- here::here("pfpn_analysis", "tables")
fig   <- here::here("pfpn_analysis", "figures")

rd <- function(f) readr::read_csv(file.path(tab, f), show_col_types = FALSE, progress = FALSE)
sv <- rd("fig_1_5_survey_vs_trial_frontier.csv")[, c("N_fertilizer", "yield")]
tr <- rd("fig_1_5_survey_vs_trial_frontier_2.csv")[, c("N_fertilizer", "yield")]
cv <- rd("fig_1_5_survey_vs_trial_frontier_3.csv")

sv <- sv[is.finite(sv$N_fertilizer) & is.finite(sv$yield), ]
tr <- tr[is.finite(tr$N_fertilizer) & is.finite(tr$yield), ]
n_sv_above <- sum(sv$yield > y_max); n_tr_above <- sum(tr$yield > y_max)
message(sprintf("survey plots: %d drawn, %d above %s kg/ha not shown; trial plots: %d drawn, %d above",
                sum(sv$yield <= y_max), n_sv_above, format(y_max, big.mark = ","),
                sum(tr$yield <= y_max), n_tr_above))
sv <- sv[sv$yield <= y_max, ]
tr <- tr[tr$yield <= y_max, ]

p <- ggplot2::ggplot() +
  ggplot2::geom_bin_2d(data = sv, ggplot2::aes(N_fertilizer, yield), bins = 50) +
  ggplot2::geom_point(data = tr, ggplot2::aes(N_fertilizer, yield), shape = 21, colour = "black",
                      fill = "white", size = 1.2, alpha = 0.7) +
  ggplot2::geom_line(data = cv, ggplot2::aes(N_fertilizer, yield, linetype = quantile),
                     colour = "firebrick", linewidth = 0.8) +
  ggplot2::scale_fill_viridis_c(trans = "log10", name = "Survey plots\nper bin") +
  ggplot2::scale_y_continuous(labels = function(x) format(x, big.mark = ",", scientific = FALSE),
                              limits = c(0, y_max), expand = ggplot2::expansion(mult = c(0, 0.02))) +
  ggplot2::labs(x = expression("N applied (kg N ha"^-1*")"), y = expression("Maize yield (kg ha"^-1*")"),
                linetype = "Trial yield\nquantile") +
  ggplot2::theme_minimal(base_size = 12)

ggplot2::ggsave(file.path(fig, "1_5_survey_vs_trial_frontier_linear.png"), p, width = 8, height = 5, dpi = 300, bg = "white")
bins <- ggplot2::layer_data(p, 1)[, c("xmin", "xmax", "ymin", "ymax", "count")]
utils::write.csv(bins, file.path(tab, "fig_1_5_survey_vs_trial_frontier_linear_bins.csv"), row.names = FALSE)
message("written: ", file.path(fig, "1_5_survey_vs_trial_frontier_linear.png"))
# ------------------------------- END OF SCRIPT --------------------------------
