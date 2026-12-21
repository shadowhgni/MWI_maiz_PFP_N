# ==============================================================================
# check_hpc.R - pre-flight for the model steps of the PFP-N manuscript pipeline on the HPC
#               (03f response curves + model choice, 03r model AE-N / causal forest, 03s per-wave curves of M1-M6)
# ------------------------------------------------------------------------------
# What it does (in about 1 minute; it must fail here, not after hours)
#   1. R version, platform, node, cores and memory given by SLURM (if any).
#   2. Packages: every package that run_all.R, lib_nf_revision.R, 03f and 03r load (read from their code,
#      2026-12-21): installed? version? Packages that only OTHER steps need (sf, MatchIt, fixest, testthat) are
#      listed as optional: a warning, not a failure.
#   3. A 10-second smoke test of the model engines on synthetic data (sdmTMB with a spatial field, mgcv gam,
#      ranger, grf causal forest). Switch off with PFPN_CHECK_SMOKE=0.
#   4. Inputs, for the main analysis AND for every variant in params/variants/ (now: nooxcart), read from
#      params/config.yml with load_cfg() (never typed paths): the files that 03f / 03r read and that EARLIER steps
#      wrote (interim/analysis_plots.rds, survey_covariates.rds, rain_jfm_now_plots.rds, rain2050_cells.rds; for a
#      variant also the base tables of steps 01 / 01b that run_all.R checks; for 03r alone also the 03f outputs
#      rc_model_choice.rds and RC1_model_choice.csv), the columns of the three plot tables that the steps use,
#      the step scripts (run_all.R stops if ANY of its step scripts is missing), the config keys, and that
#      the output folders exist (created if missing) and can be written.
#   5. Prints one table, and STOPS with a non-zero exit status if anything required is missing.
# Reads   params/config.yml, params/variants/*.yml, the files listed in 4 (the three plot tables are opened
#         with readRDS to check their columns; nothing is written except empty output folders and a test file)
# Writes  nothing but the output folders (if missing) and a temporary file in each (removed at once)
# Run     open R in the project root (PFP_N_MWI/ on the PC, the project folder on the cluster), not as
#         Administrator, then
#           source("pfpn_manuscript/hpc/check_hpc.R")
#         steps to check (default "03f,03r,03s"; same variable as run_all.R):
#           Sys.setenv(PFPN_ONLY = "03r"); source("pfpn_manuscript/hpc/check_hpc.R")
#         one variant only (default: main + every variant found): Sys.setenv(PFPN_CHECK_VARIANTS = "nooxcart")
#         ("main" for the main analysis only).
#         PuTTY, one line (the same check, from the project folder):
#           R --vanilla -e "source('pfpn_manuscript/hpc/check_hpc.R')"
#         PC (PowerShell): & "C:\Program Files\R\R-4.6.1\bin\R.exe" --vanilla -e "source('pfpn_manuscript/hpc/check_hpc.R')"
# Needs   install.packages(c("here", "yaml", "dplyr", "tidyr", "tibble", "readr", "rlang", "sdmTMB", "TMB",
#           "fmesher", "ranger", "mgcv", "WeightIt", "terra", "grf"))
#         base packages: stats, utils, tools, parallel
#         The project folder must hold pfpn_manuscript/ (scripts, params, interim, tables); see COPY_LIST.md.
# ==============================================================================

rm(list = ls())

# ---- 0. the two packages this script itself needs: checked first, in the first second ------------------
pk0 <- c("here", "yaml")
miss0 <- pk0[!vapply(pk0, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss0) > 0) stop("Install first: install.packages(c(\"", paste(miss0, collapse = "\", \""), "\"))", call. = FALSE)
if (!file.exists(file.path("pfpn_manuscript", "hpc", "check_hpc.R")))
  stop("Open R in the project root (the folder that holds pfpn_manuscript/): getwd() is ", getwd(), call. = FALSE)
here::i_am("pfpn_manuscript/hpc/check_hpc.R")
t0 <- Sys.time()
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " [check_hpc] ", ...)
bad <- character(0)      # required things that are missing (printed at the end, then stop())
warn <- character(0)     # optional things that are missing
add_bad  <- function(...) bad  <<- c(bad,  paste0(...))
add_warn <- function(...) warn <<- c(warn, paste0(...))

# ---- 1. where are we ------------------------------------------------------------------------------------
say("project root: ", here::here())
say("R: ", R.version.string, " | platform ", R.version$platform, " | node ", Sys.info()[["nodename"]])
say("SLURM: job ", Sys.getenv("SLURM_JOB_ID", "none (not in a job)"), " | cpus-per-task ", Sys.getenv("SLURM_CPUS_PER_TASK", "?"),
    " | mem (MB) ", Sys.getenv("SLURM_MEM_PER_NODE", "?"), " | OMP_NUM_THREADS ", Sys.getenv("OMP_NUM_THREADS", "unset"))
only <- Sys.getenv("PFPN_ONLY", "03f,03r,03s")
steps_sel <- trimws(strsplit(only, ",")[[1]])
say("steps checked: ", paste(steps_sel, collapse = ", "))
if (!all(steps_sel %in% c("03f", "03r", "03s")))
  say("note: this check knows the inputs of 03f, 03r and 03s only; other steps in PFPN_ONLY are not checked: ",
      paste(setdiff(steps_sel, c("03f", "03r", "03s")), collapse = ", "))
if (nzchar(Sys.getenv("PFPN_FROM", ""))) say("note: PFPN_FROM is set (", Sys.getenv("PFPN_FROM"), "); PFPN_ONLY takes precedence in run_all.R")

# ---- 2. packages ------------------------------------------------------------------------------------------
# needed_by: the scripts that load them (grep of pkg:: in run_all.R, lib_nf_revision.R, 03f, 03r, 2026-12-21)
pk <- data.frame(
  pkg = c("here", "yaml", "dplyr", "tidyr", "tibble", "readr", "rlang", "sdmTMB", "TMB", "fmesher", "ranger", "mgcv",
          "WeightIt", "terra", "grf", "sf", "MatchIt", "fixest", "testthat"),
  required = c(rep(TRUE, 15), rep(FALSE, 4)),
  needed_by = c("run_all, 03f, 03r", "load_cfg (lib)", "03f, 03r", "03f", "03f, 03r", "03f, 03r", "03f (rlang::hash)",
                "03f, 03r (M2-M4)", "sdmTMB engine", "03f (mesh)", "03f, 03r (M5)", "03f, 03r (M6)",
                "03f (entropy balancing)", "03f, 03r (locations in km)", "03r (causal forest)",
                "other steps only (lib helper, not on the 03f / 03r path)", "other steps only (03l)",
                "other steps only (03l)", "tests only"),
  stringsAsFactors = FALSE)
pk$version <- vapply(pk$pkg, function(x) if (requireNamespace(x, quietly = TRUE)) as.character(utils::packageVersion(x)) else NA_character_, "")
for (i in seq_len(nrow(pk))) {
  if (is.na(pk$version[i])) {
    if (pk$required[i]) add_bad("package missing: ", pk$pkg[i], " (", pk$needed_by[i], ")")
    else add_warn("optional package missing: ", pk$pkg[i], " (", pk$needed_by[i], ")")
  }
}
options(width = 220)
say("packages (required first):")
print(pk[order(!pk$required, pk$pkg), c("pkg", "version", "required", "needed_by")], row.names = FALSE, right = FALSE)
if (any(pk$required & is.na(pk$version))) {
  mp <- pk$pkg[pk$required & is.na(pk$version)]
  say("install with: install.packages(c(\"", paste(mp, collapse = "\", \""), "\"))")
}
# the whole pipeline needs every step script to exist (run_all.R stops otherwise)
lib_file <- here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R")
ra_file  <- here::here("pfpn_manuscript", "scripts", "run_all.R")
for (f in c(ra_file, lib_file, here::here("pfpn_manuscript", "scripts", c("03f_response_curves.R", "03r_model_ae.R", "03s_curves_by_wave.R"))))
  if (!file.exists(f)) add_bad("script missing: ", sub(paste0("^", here::here(), "/"), "", f))
if (file.exists(ra_file)) {
  txt <- paste(readLines(ra_file, warn = FALSE), collapse = "\n")
  m <- regmatches(txt, regexpr("file = c\\(.*?\\),\\s*stringsAsFactors", txt))   # the step script names in run_all.R
  fl <- if (length(m) == 1) regmatches(m, gregexpr("\"[0-9A-Za-z_]+\\.R\"", m))[[1]] else character(0)
  fl <- gsub("\"", "", fl)
  if (length(fl) < 30) add_warn("could not read the step script names from run_all.R (found ", length(fl), "): the all-scripts check was skipped")
  else for (f in fl) if (!file.exists(here::here("pfpn_manuscript", "scripts", f))) add_bad("step script missing (run_all.R stops if any is absent): scripts/", f)
}

# ---- 3. smoke test of the model engines (synthetic data, seconds) ---------------------------------------------
if (!identical(Sys.getenv("PFPN_CHECK_SMOKE", "1"), "0") && !any(pk$required & is.na(pk$version))) {
  say("smoke test of sdmTMB, mgcv, ranger, grf on synthetic data ...")
  smoke <- function(label, expr) {
    ts <- Sys.time()
    r <- tryCatch({ suppressWarnings(force(expr)); "ok" }, error = function(e) paste("FAILED:", conditionMessage(e)))
    say("  ", label, ": ", r, " (", round(as.numeric(difftime(Sys.time(), ts, units = "secs")), 1), " s)")
    if (r != "ok") add_bad("smoke test failed: ", label, " ", r)
  }
  set.seed(1); n <- 120
  sd_ <- data.frame(x = stats::runif(n), y = stats::runif(n), n = stats::runif(n, 0, 100))
  sd_$z <- 2 + sd_$n / 50 + stats::rnorm(n); sd_$w <- sd_$n
  smoke("sdmTMB (spatial field)", {
    mesh <- sdmTMB::make_mesh(sd_, c("x", "y"), cutoff = 0.2)
    m <- sdmTMB::sdmTMB(z ~ n, data = sd_, mesh = mesh, spatial = "on")
    stopifnot(is.numeric(stats::predict(m, newdata = sd_)$est))
  })
  smoke("mgcv gam (REML)", stopifnot(is.numeric(stats::predict(mgcv::gam(z ~ s(n, k = 5) + s(x, y, k = 10), data = sd_, method = "REML")))))
  smoke("ranger", stopifnot(is.numeric(ranger::ranger(z ~ n + x + y, data = sd_, num.trees = 50, num.threads = 1)$predictions)))
  smoke("grf causal_forest", {
    cf <- grf::causal_forest(as.matrix(sd_[, c("x", "y")]), Y = sd_$z, W = sd_$w, num.trees = 100, num.threads = 1, seed = 1)
    stopifnot(is.numeric(stats::predict(cf)$predictions))
  })
} else say("smoke test skipped")

# ---- 4. inputs, per analysis (main and each variant) --------------------------------------------------------------
lib_env <- new.env()
if (file.exists(lib_file)) sys.source(lib_file, envir = lib_env)
if (!is.function(lib_env$load_cfg)) {
  add_bad("lib_nf_revision.R has no load_cfg(): cannot read the configuration")
} else {
  vdir <- here::here("pfpn_manuscript", "params", "variants")
  found <- sub("\\.yml$", "", list.files(vdir, pattern = "\\.yml$"))
  want <- Sys.getenv("PFPN_CHECK_VARIANTS", "")
  analyses <- c("", found)
  if (nzchar(want)) analyses <- if (identical(want, "main")) "" else trimws(strsplit(want, ",")[[1]])
  key <- c("source", "hhid", "plot_id")
  cols_need <- list(
    analysis_plots.rds       = c(key, "geo_level", "lat", "lon", "adm2", "panel", "sole", "yield", "area_ha", "N_kg", "N_rate", "L4", "wave", "hybrid", "OM_used", "region"),
    survey_covariates.rds    = c(key, "improved", "seed"),
    rain_jfm_now_plots.rds   = c(key, "clim_loc", "cell", "rain_JFM", "dekcv_JFM"))
  cfg_keys <- list(response = c("n_grid", "cv_blocks", "nsim", "radius_km", "areas", "curve_candidates", "curve_model_candidates", "pick_tol", "gam", "fit_sample"),
                   rain2050 = NULL, model_ae = c("nsim", "cf_trees"), rf = c("trees", "blocks", "boot"), rf_ae = c("n_max"),
                   weather_retest = c("rf_trees", "rf_min_node"), filters = c("n_window_kg_ha"), climate = c("model"))
  rows <- list()
  for (v in analyses) {
    lab <- if (nzchar(v)) v else "main"
    cfg <- tryCatch(lib_env$load_cfg(v), error = function(e) { add_bad("[", lab, "] load_cfg failed: ", conditionMessage(e)); NULL })
    if (is.null(cfg)) next
    P <- function(...) here::here(...)
    need <- function(f, by, kind = "input") rows[[length(rows) + 1]] <<-
      data.frame(analysis = lab, file = sub(paste0("^", here::here(), "/"), "", f), needed_by = by, kind = kind, exists = file.exists(f),
                 bytes = if (file.exists(f)) file.size(f) else NA_real_, stringsAsFactors = FALSE)
    # step scripts and config
    need(P("pfpn_manuscript", "params", "config.yml"), "load_cfg")
    if (nzchar(v)) need(file.path(vdir, paste0(v, ".yml")), "load_cfg (variant overlay)")
    # plot tables from earlier steps
    for (f in c("analysis_plots.rds", "survey_covariates.rds", "rain_jfm_now_plots.rds"))
      need(P(cfg$paths$interim, f), paste0("03f, 03r; written by ", c(analysis_plots.rds = "02", survey_covariates.rds = "01c", rain_jfm_now_plots.rds = "01g")[[f]]))
    need(P(cfg$paths$interim, "rain2050_cells.rds"), "03f (scenarios); written by 01g")
    if (any(c("03r", "03s") %in% steps_sel) && !"03f" %in% steps_sel) {   # 03s (round 4 task 3) reads the same two 03f outputs
      need(P(cfg$paths$interim, "rc_model_choice.rds"), "03r, 03s; written by 03f (03f is not in PFPN_ONLY)", "from-earlier-step")
      need(P(cfg$paths$tables, "RC1_model_choice.csv"), "03r, 03s; written by 03f (03f is not in PFPN_ONLY)", "from-earlier-step")
    }
    if (nzchar(v)) for (f in c("harvest_units_by_wave.csv", "area_rules_summary.csv"))
      need(P(cfg$paths$tables_base, f), "run_all.R variant check (base table of step 01 / 01b)")
    # columns of the three plot tables
    for (f in names(cols_need)) {
      fp <- P(cfg$paths$interim, f)
      if (file.exists(fp)) {
        x <- tryCatch(readRDS(fp), error = function(e) { add_bad("[", lab, "] cannot read ", f, ": ", conditionMessage(e)); NULL })
        if (!is.null(x)) {
          ms <- setdiff(cols_need[[f]], names(x))
          if (length(ms) > 0) add_bad("[", lab, "] ", f, " lacks column(s) ", paste(ms, collapse = ", "), " (rerun the step that writes it)")
          else say("[", lab, "] ", f, ": ", nrow(x), " rows, columns ok")
        }
      }
    }
    # config keys
    for (k in names(cfg_keys)) {
      if (is.null(cfg[[k]])) { add_bad("[", lab, "] config section missing: ", k); next }
      ms <- setdiff(cfg_keys[[k]], names(cfg[[k]]))
      if (length(ms) > 0) add_bad("[", lab, "] config ", k, ": missing key(s) ", paste(ms, collapse = ", "))
    }
    if (is.null(cfg$seed)) add_bad("[", lab, "] config seed missing")
    # variant: the L4 count the steps check, and that a variant does not write into main folders (load_cfg stops if so)
    if (nzchar(v)) say("[", lab, "] outputs go to ", cfg$paths$interim, " and sibling folders")
    # output folders: exist (created if missing) and writable
    for (k in c("interim", "tables", "figures", "supplement", "report_figures", "decisions_out", "logs")) {
      dp <- P(cfg$paths[[k]])
      if (!dir.exists(dp)) { dir.create(dp, recursive = TRUE, showWarnings = FALSE); say("[", lab, "] created missing folder ", cfg$paths[[k]]) }
      tf <- file.path(dp, paste0(".check_hpc_", Sys.getpid()))
      ok <- tryCatch({ cat("x", file = tf); file.exists(tf) }, error = function(e) FALSE, warning = function(w) FALSE)
      if (file.exists(tf)) file.remove(tf)
      if (!isTRUE(ok)) add_bad("[", lab, "] output folder not writable: ", cfg$paths[[k]])
    }
  }
  if (length(rows) > 0) {
    tb <- do.call(rbind, rows)
    say("inputs (", sum(tb$exists), " of ", nrow(tb), " present):")
    tb$bytes <- ifelse(is.na(tb$bytes), "-", format(tb$bytes, big.mark = ",", scientific = FALSE, trim = TRUE))
    print(tb, row.names = FALSE, right = FALSE)
    for (i in which(!tb$exists)) add_bad("[", tb$analysis[i], "] input missing: ", tb$file[i], " (", tb$needed_by[i], ")")
  }
}

# ---- 5. verdict -----------------------------------------------------------------------------------------------------------
for (w in warn) say("WARNING: ", w)
secs <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")))
if (length(bad) > 0) {
  message("\n[check_hpc] FAILED (", length(bad), " problem(s), ", secs, " s):\n  - ", paste(bad, collapse = "\n  - "))
  stop("check_hpc: ", length(bad), " required item(s) missing; see the list above", call. = FALSE)
}
say("ALL CHECKS PASSED (", secs, " s)", if (length(warn) > 0) paste0("; ", length(warn), " warning(s)") else "")

# ------------------------------- END OF SCRIPT --------------------------------
