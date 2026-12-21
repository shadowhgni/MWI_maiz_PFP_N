# ==============================================================================
# run_models_hpc.R - run the slow model steps of the PFP-N manuscript pipeline on the HPC (or on the PC)
#                    and write the list of files to copy back
# ------------------------------------------------------------------------------
# What it does
#   1. Reads the steps from PFPN_ONLY (default "03f,03r,03s": the spatial CV and response curves, then the
#      model counterfactual and causal forest, then the per-wave response curves of every model M1-M6, round 4
#      task 3) and the analysis from PFPN_VARIANT ("" = main, "nooxcart").
#   2. Runs check_hpc.R first (packages, smoke test, inputs, output folders): stops in about a minute if
#      anything is missing.
#   3. Pins the thread settings of ranger to the cores SLURM gave (R_RANGER_NUM_THREADS); sdmTMB runs on one core.
#   4. Snapshots every file of the output folders, runs run_all.R (which prints "step i of N [id] ...",
#      elapsed minutes and steps left; 03f prints "CV block i of 10 ... about X min left"), then
#   5. writes pfpn_manuscript/hpc/hpc_outputs_<main|variant>.txt: every output file that is new or changed
#      since the snapshot (tables, interim rds, figures, decisions, logs) with size and md5 = the copy-back list.
#      The list is written also when a step fails (status FAILED, with the step), and the run then stops with
#      an error so SLURM marks the job FAILED.
# Reads   whatever check_hpc.R lists (interim/*.rds of earlier steps, params/config.yml)
# Writes  what 03f / 03r / 03s write (tables RC*, MA1*, CF1*, RC7*, interim rds incl. interim/fits/<id>.rds, decisions row) in the main folders or in
#         pfpn_manuscript/variants/<variant>/...; logs/run_log.txt, logs/errors.csv;
#         pfpn_manuscript/hpc/hpc_outputs_<main|variant>.txt
# Run     open R in the project root (the project folder on the cluster, set in the job script), then
#           Sys.setenv(PFPN_ONLY = "03f,03r,03s", PFPN_VARIANT = "")    # optional; these are the defaults
#           source("pfpn_manuscript/hpc/run_models_hpc.R")
#         from PuTTY: sbatch jobs/pfpn_models_main.sh (see README.md); the job runs
#           R --vanilla -e "source('pfpn_manuscript/hpc/run_models_hpc.R')"
#         Do NOT run the main and the variant analysis at the same time: run_all.R stops a variant run when any
#         file of the main output folders changes (see README.md, "why chained").
# Needs   the packages of check_hpc.R; the files of COPY_LIST.md under the project folder; logs/ is created here
# ==============================================================================

rm(list = ls())

pk0 <- c("here", "yaml", "tools")
miss0 <- pk0[!vapply(pk0, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss0) > 0) stop("Install first: install.packages(c(\"", paste(miss0, collapse = "\", \""), "\"))", call. = FALSE)
if (!file.exists(file.path("pfpn_manuscript", "hpc", "run_models_hpc.R")))
  stop("Open R in the project root (the folder that holds pfpn_manuscript/): getwd() is ", getwd(), call. = FALSE)
here::i_am("pfpn_manuscript/hpc/run_models_hpc.R")

only    <- Sys.getenv("PFPN_ONLY", "")
if (!nzchar(only)) only <- "03f,03r,03s"
variant <- trimws(Sys.getenv("PFPN_VARIANT", ""))
lab     <- if (nzchar(variant)) variant else "main"
Sys.setenv(PFPN_ONLY = only)
Sys.unsetenv("PFPN_FROM")                       # PFPN_ONLY decides; a stray PFPN_FROM would only confuse the log
dir.create(here::here("logs"), showWarnings = FALSE)
t0 <- Sys.time()
say <- function(...) {
  msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [run_models_hpc ", lab, "] ", ...)
  message(msg); cat(msg, "\n", file = here::here("logs", "run_log.txt"), append = TRUE)
}
mins <- function() round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
say("start: steps ", only, "; analysis ", lab, "; node ", Sys.info()[["nodename"]], "; job ", Sys.getenv("SLURM_JOB_ID", "none"),
    "; cpus ", Sys.getenv("SLURM_CPUS_PER_TASK", "?"), "; ", R.version.string)

# ---- 1. pre-flight ------------------------------------------------------------------------------------------------------
Sys.setenv(PFPN_CHECK_VARIANTS = lab)           # this run only needs its own analysis (check_hpc.R default checks all)
ck <- tryCatch({ source(here::here("pfpn_manuscript", "hpc", "check_hpc.R"), local = new.env(parent = globalenv())); TRUE },
               error = function(e) e)
Sys.unsetenv("PFPN_CHECK_VARIANTS")
if (!isTRUE(ck)) { say("pre-flight FAILED after ", mins(), " min: ", conditionMessage(ck)); stop("pre-flight failed (check_hpc.R): see the list above", call. = FALSE) }
say("pre-flight passed (", mins(), " min)")

# ---- 2. threads: take the cores SLURM gave; BLAS stays at 1 (set in the job script) ---------------------------------
ncpu <- suppressWarnings(as.integer(Sys.getenv("SLURM_CPUS_PER_TASK", "")))
if (!is.na(ncpu) && ncpu > 0 && !nzchar(Sys.getenv("R_RANGER_NUM_THREADS"))) Sys.setenv(R_RANGER_NUM_THREADS = ncpu)
say("ranger threads: ", Sys.getenv("R_RANGER_NUM_THREADS", "default (all visible cores)"),
    "; BLAS/OMP threads: ", Sys.getenv("OMP_NUM_THREADS", "unset"))

# ---- 3. snapshot of the output folders, then the run ----------------------------------------------------------------
lib_env <- new.env(); sys.source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"), envir = lib_env)
cfg <- lib_env$load_cfg()                       # PFPN_VARIANT as set in the environment
out_dirs <- unique(here::here(unlist(cfg$paths[c("interim", "tables", "figures", "supplement", "report_figures", "decisions_out")])))
out_dirs <- out_dirs[dir.exists(out_dirs)]
if (nzchar(variant)) out_dirs <- out_dirs[grepl(paste0("/variants/", variant, "(/|$)"), out_dirs)]   # a variant only lists its own folders
snap <- function() {
  fi <- unlist(lapply(out_dirs, list.files, recursive = TRUE, full.names = TRUE))
  fi <- fi[!grepl("MANIFEST\\.csv$", fi)]
  inf <- file.info(fi)
  stats::setNames(paste(inf$size, format(inf$mtime, "%Y-%m-%d %H:%M:%OS3")), fi)
}
snap0 <- snap()
say("snapshot of ", length(snap0), " files in ", length(out_dirs), " output folders")
res <- tryCatch({ source(here::here("pfpn_manuscript", "scripts", "run_all.R"), local = new.env(parent = globalenv())); TRUE },
                error = function(e) e)
status <- if (isTRUE(res)) "COMPLETED" else paste("FAILED:", conditionMessage(res))

# ---- 4. the copy-back list -------------------------------------------------------------------------------------------------
snap1 <- snap()
new_or_changed <- names(snap1)[!(names(snap1) %in% names(snap0)) | snap1 != snap0[names(snap1)]]
new_or_changed <- sort(new_or_changed[!is.na(new_or_changed)])
extra <- here::here("logs", c("run_log.txt", "errors.csv"))
extra <- extra[file.exists(extra)]
fi <- c(new_or_changed, extra)
rel <- function(x) sub(paste0("^", here::here(), "/"), "", x)
lst <- data.frame(file = rel(fi), bytes = file.size(fi), md5 = unname(tools::md5sum(fi)),
                  kind = ifelse(grepl("\\.rds$", fi), "model/interim (large: copy only what you need)",
                         ifelse(grepl("/decisions/", fi), "decision log: MERGE by hand, do not overwrite the PC file",
                         ifelse(grepl("/logs/", fi), "log (whole-file append: read, do not overwrite the PC log)", "result"))),
                  stringsAsFactors = FALSE)
outf <- here::here("pfpn_manuscript", "hpc", paste0("hpc_outputs_", lab, ".txt"))
hdr <- c(paste0("# hpc_outputs_", lab, ".txt: files written by run_models_hpc.R (copy-back list)"),
         paste0("# analysis: ", lab, " | steps: ", only, " | status: ", status),
         paste0("# finished: ", format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " | wall time: ", mins(), " min | node ", Sys.info()[["nodename"]],
                " | job ", Sys.getenv("SLURM_JOB_ID", "none"), " | ", R.version.string),
         paste0("# files new or changed since the start (", length(new_or_changed), ") + the two logs; paths relative to the project root"),
         "# columns (tab-separated): file, bytes, md5, kind")
writeLines(c(hdr, "file\tbytes\tmd5\tkind", paste(lst$file, lst$bytes, lst$md5, lst$kind, sep = "\t")), outf)
say("copy-back list: ", rel(outf), " (", nrow(lst), " files, ", round(sum(lst$bytes) / 1e6, 1), " MB); status ", status, "; total ", mins(), " min")
if (!isTRUE(res)) stop("run_all.R failed: ", conditionMessage(res), " (the partial copy-back list is in ", rel(outf), ")", call. = FALSE)

# ------------------------------- END OF SCRIPT --------------------------------
