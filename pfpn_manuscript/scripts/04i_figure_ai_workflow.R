# ==============================================================================
# 04i_figure_ai_workflow.R - workflow diagram for the CGSpace report on AI use
#                            (owner 2026-12-15 22h: "data preparation, then AI-assisted analytics")
# ------------------------------------------------------------------------------
# What it does
#   Figure A1  two lanes. Left, data preparation: the harmonisation pipeline on the GitHub main branch
#              (source files -> variable lookup checked against the DDI codebooks -> mapping and
#              conversion tables kept by the scientist -> compilation to TERMINAG names -> one
#              plot-level dataset). Right, AI-assisted analytics: question -> decision cards ->
#              decision -> decision log replayed into the analysis sample -> models, checks, figures,
#              results -> review and reply, which loops back to a refined question. Box colour = who
#              does the step (scientist, AI agent, code and configuration under git, data).
# Reads   nothing (the boxes are defined below)
# Writes  pfpn_manuscript/figures/cgspace/A1_ai_workflow.{png,pdf} (+ _data.csv: boxes and arrows)
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/04i_figure_ai_workflow.R")   (seconds)
# Needs   install.packages(c("ggplot2", "readr", "yaml", "here", "ragg", "dplyr"))
#         base packages: grDevices, grid, utils; font Arial
# ==============================================================================

rm(list = ls())

pkgs <- c("ggplot2", "readr", "yaml", "here", "ragg", "dplyr")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
out <- here::here(cfg$paths$figures, "cgspace"); dir.create(out, showWarnings = FALSE, recursive = TRUE)
ink <- "#191919"; ink2 <- "#666666"; fam <- "Arial"

# ---- boxes: lane, centre (x, y), label, who does the step ----------------------------------------
bw <- 3.6; bh <- 1.15   # box width and height (plot units)
box <- tibble::tribble(
  ~id,  ~x,  ~y,   ~who,                            ~label,
  "L1", 2.2, 9.0,  "Data",                          "Survey and trial files\nIHS 2010-2024, IHPS panel,\nLCAS, CAROB, EiA, RHoMIS",
  "L2", 2.2, 7.0,  "Code and configuration (git)",  "Variable lookup checked\nagainst DDI codebooks",
  "L3", 2.2, 5.0,  "Scientists",                    "Mapping and conversion tables\n(roles, units, % N, crops)",
  "L4", 2.2, 3.0,  "Code and configuration (git)",  "Compilation to\nTERMINAG names",
  "L5", 2.2, 1.0,  "Data",                          "Harmonized plot-level\ndataset",
  "R1", 7.4, 9.0,  "Scientists",                    "Research question\n(claim to test)",
  "R2", 7.4, 7.4,  "AI agent",                      "Decision cards\n(evidence, options, pick)",
  "R3", 7.4, 5.8,  "Scientists",                    "Decision\n(one letter in chat)",
  "R4", 7.4, 4.2,  "Code and configuration (git)",  "Decision log replayed\ninto analysis sample",
  "R5", 7.4, 2.6,  "AI agent",                      "Models, checks,\nfigures",
  "R6", 7.4, 1.0,  "Scientists",                    "Review of results,\nreply to every comment"
)
stopifnot(!anyDuplicated(box$id))
pos <- function(id) box[match(id, box$id), ]
# arrows: from the bottom of one box to the top of the next in each lane, and across the lanes
down <- function(a, b) data.frame(from = a, to = b, x = pos(a)$x, y = pos(a)$y - bh / 2, xend = pos(b)$x, yend = pos(b)$y + bh / 2)
arr <- rbind(down("L1", "L2"), down("L2", "L3"), down("L3", "L4"), down("L4", "L5"),
             down("R1", "R2"), down("R2", "R3"), down("R3", "R4"), down("R4", "R5"), down("R5", "R6"),
             data.frame(from = "L5", to = "R4", x = pos("L5")$x + bw / 2, y = pos("L5")$y,
                        xend = pos("R4")$x - bw / 2, yend = pos("R4")$y))
# feedback loop: review -> refined question, drawn along the right edge
xr <- pos("R1")$x + bw / 2 + 0.45
loop <- data.frame(x = c(pos("R6")$x + bw / 2, xr, xr), y = c(pos("R6")$y, pos("R6")$y, pos("R1")$y),
                   xend = c(xr, xr, pos("R1")$x + bw / 2), yend = c(pos("R6")$y, pos("R1")$y, pos("R1")$y),
                   head = c(FALSE, FALSE, TRUE))
readr::write_csv(box, file.path(out, "A1_ai_workflow_data.csv"))

pal <- c(Scientists = "#f9c9a8", `AI agent` = "#a9cbf2", `Code and configuration (git)` = "#e6e6e6", Data = "#bfe6dc")
box$who <- factor(box$who, names(pal))
g <- ggplot2::ggplot() +
  ggplot2::annotate("text", x = c(2.2, 7.4), y = 10.35, label = c("1  Data preparation", "2  AI-assisted analytics"),
                    family = fam, fontface = "bold", size = 3.1, colour = ink) +
  ggplot2::geom_segment(data = arr, ggplot2::aes(x, y, xend = xend, yend = yend), colour = ink2, linewidth = 0.35,
                        arrow = grid::arrow(length = grid::unit(1.6, "mm"), type = "closed")) +
  ggplot2::geom_segment(data = loop[!loop$head, ], ggplot2::aes(x, y, xend = xend, yend = yend), colour = ink2, linewidth = 0.35, linetype = "22") +
  ggplot2::geom_segment(data = loop[loop$head, ], ggplot2::aes(x, y, xend = xend, yend = yend), colour = ink2, linewidth = 0.35, linetype = "22",
                        arrow = grid::arrow(length = grid::unit(1.6, "mm"), type = "closed")) +
  ggplot2::annotate("text", x = xr + 0.15, y = 5, label = "question refined", angle = 270, family = fam, size = 2.4, colour = ink2) +
  ggplot2::geom_rect(data = box, ggplot2::aes(xmin = x - bw / 2, xmax = x + bw / 2, ymin = y - bh / 2, ymax = y + bh / 2, fill = who),
                     colour = "white", linewidth = 0.4) +
  ggplot2::geom_text(data = box, ggplot2::aes(x, y, label = label), family = fam, size = 2.35, colour = ink, lineheight = 0.9) +
  ggplot2::scale_fill_manual(values = pal, name = NULL, drop = FALSE) +
  ggplot2::coord_cartesian(xlim = c(0.2, 10.2), ylim = c(0.3, 10.6), expand = FALSE) +
  ggplot2::theme_void(base_family = fam, base_size = 8) +
  ggplot2::theme(legend.position = "bottom", legend.text = ggplot2::element_text(size = 7, colour = ink),
                 legend.key.size = grid::unit(3.5, "mm"))
ggplot2::ggsave(file.path(out, "A1_ai_workflow.png"), g, width = 160, height = 125, units = "mm", dpi = 600, device = ragg::agg_png, bg = "white")
ggplot2::ggsave(file.path(out, "A1_ai_workflow.pdf"), g, width = 160, height = 125, units = "mm", device = grDevices::cairo_pdf, bg = "white")
message("written ", file.path(out, "A1_ai_workflow"), ".png and .pdf")

# ------------------------------- END OF SCRIPT --------------------------------
