# ==============================================================================
# 03k_oxcart_options.R - unshelled ox-cart harvests: the main value (D), the checks, and the evidence
# ------------------------------------------------------------------------------
# What it does
#   Owner decision D10 (2026-12-19): the main sample converts an unshelled ox-cart harvest at a fixed
#   200 kg of GRAIN per cart in every region (config harvest$oxcart_grain_kg_per_cart). This script
#   (a) compares the survey-weighted cross-section trend of PFP-N, yield and N rate (log scale, % per
#   year) under the five treatments built in 02_build_sample.R:
#       D  main: 200 kg grain per ox-cart
#       A  World Bank factor x shelling ratio (the old main)
#       B  unshelled ox-cart harvests dropped
#       150 kg and 250 kg grain per ox-cart (checks; range of the neighbour estimates)
#      by region and nationally, plus the number of plots per wave and region;
#   (b) writes the EVIDENCE for 200 kg, which is NOT used to set the value: for each region, how much
#      grain an ox-cart holds if ox-cart plots yield the same as their neighbours. Model on L4
#      cross-section plots, per region (same-EA-and-wave neighbours; EA x wave fixed effects):
#         log(yield) = b * ox + c1 * log(area) + c2 * log(N rate) + c3 * hybrid + c4 * manure | EA x wave
#      implied grain per cart = (grain per cart used in the main sample) / exp(b). 95% CI: cluster
#      bootstrap over EAs (B = config revision$bootstrap_B, seed = config seed).
# Reads   pfpn_manuscript/params/config.yml
#         pfpn_manuscript/interim/analysis_plots.rds (from 02_build_sample.R)
# Writes  pfpn_manuscript/tables/RV12_oxcart_options.csv (trends; aggregates only)
#         pfpn_manuscript/tables/RV12_oxcart_counts.csv (plots per wave and region)
#         pfpn_manuscript/tables/RV12_oxcart_implied.csv (implied grain per cart by region)
#         logs/errors.csv (rows appended if a region cannot be estimated)
#         In a variant run with the ox-cart plots dropped (harvest$main_sample_oxcart = drop, PFPN_VARIANT=nooxcart),
#         nothing is recomputed: the three tables of the MAIN analysis are copied to the variant's tables folder with
#         a column computed_in, and logs/run_log.txt says so (section 0).
# Run     open R in the project root (PFP_N_MWI/), then
#           source("pfpn_manuscript/scripts/03k_oxcart_options.R")
#         run by run_all.R as step 03k; a few minutes (bootstrap).
# Needs   install.packages(c("dplyr", "readr", "yaml", "here", "fixest"))
#         base packages: stats, utils, tools.
# ==============================================================================

rm(list = ls())

pkgs <- c("dplyr", "readr", "yaml", "here", "fixest")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss) > 0) stop("Install first: install.packages(c(\"", paste(miss, collapse = "\", \""), "\"))", call. = FALSE)

source(here::here("pfpn_manuscript", "scripts", "lib_nf_revision.R"))   # load_cfg()
cfg <- load_cfg()   # params/config.yml, plus params/variants/<PFPN_VARIANT>.yml when that variable is set
p   <- function(...) here::here(...)
say <- function(...) message(format(Sys.time(), "%H:%M:%S"), " | ", ...)
set.seed(cfg$seed)
kg_main <- cfg$harvest$oxcart_grain_kg_per_cart
kg_chk  <- unlist(cfg$harvest$oxcart_check_kg)
stopifnot(is.numeric(kg_main), length(kg_chk) == 2)
log_err <- function(step, unit, err) {            # failures are loud: logs/errors.csv + message
  f <- p("logs", "errors.csv"); dir.create(dirname(f), showWarnings = FALSE)
  row <- data.frame(time = format(Sys.time(), "%Y-%m-%d %H:%M:%S"), skill = "pfpn", step = step, unit = unit,
                    file = "03k_oxcart_options.R", error = err)
  utils::write.table(row, f, sep = ",", row.names = FALSE, col.names = !file.exists(f), append = file.exists(f), qmethod = "double")
  warning(step, " ", unit, ": ", err, call. = FALSE)
}

# ---- 0. Variant without the ox-cart plots (harvest: main_sample_oxcart = drop, e.g. PFPN_VARIANT=nooxcart) ----------
# The options differ only in how ox-cart plots are converted, and the evidence compares ox-cart plots with their
# neighbours: with the ox-cart plots dropped every option is the same sample and the evidence cannot be estimated.
# The comparison is a property of the full survey data, so the three RV12 tables of the MAIN analysis are copied into
# this run's tables folder, with a column computed_in saying so (05 and 06 read them as in the main run). Logged to
# logs/run_log.txt; stops if the main tables are missing (run the main analysis, step 03k, first).
oxcart_dropped <- identical(cfg$harvest$main_sample_oxcart, "drop")
if (oxcart_dropped) {
  base_tables <- load_cfg("")$paths$tables
  if (identical(p(base_tables), p(cfg$paths$tables))) stop("harvest$main_sample_oxcart = drop in the main config: 03k has no main tables to copy", call. = FALSE)
  note <- "main analysis (all L4 plots): the ox-cart options cannot be compared once the ox-cart plots are dropped"
  for (f in c("RV12_oxcart_options.csv", "RV12_oxcart_counts.csv", "RV12_oxcart_implied.csv")) {
    src <- p(base_tables, f)
    if (!file.exists(src)) stop("ox-cart plots dropped in this run: 03k copies ", src, " from the main analysis, which is missing (run the main analysis step 03k first)", call. = FALSE)
    x <- readr::read_csv(src, show_col_types = FALSE)
    x$computed_in <- note
    readr::write_csv(x, p(cfg$paths$tables, f))
    msg <- paste0(format(Sys.time(), "%Y-%m-%dT%H:%M:%S"), " [03k_oxcart_options ", attr(cfg, "variant"), "] NOT RECOMPUTED (ox-cart plots dropped): ",
                  f, " copied from ", base_tables, " (md5 ", unname(tools::md5sum(src)), ")")
    message(msg); cat(msg, "\n", file = p("logs", "run_log.txt"), append = TRUE)
  }
}

if (!oxcart_dropped) {   # the comparison itself (main analysis and any variant that keeps the ox-cart plots)
# ---- 1. Main-sample cross-section plots ----------------------------------------------------------------
d <- readRDS(p(cfg$paths$interim, "analysis_plots.rds")) |>
  dplyr::filter(L4 %in% TRUE, !panel) |>
  dplyr::mutate(t = wave - 2010, ea_w = paste(source, ea_id), region = tools::toTitleCase(tolower(region)),
                log_area = log(area_ha), log_N = log(N_rate), OM_used = dplyr::coalesce(as.logical(OM_used), FALSE))
stopifnot(all(c("pfp", "yield", "N_rate", "w_cs", "ox", "pfp_oxA", "pfp_ox150", "pfp_ox250",
                "harvest_kg", "harvest_kg_oxA", "harvest_kg_ox150", "harvest_kg_ox250") %in% names(d)),
          !anyNA(d$ox))
alt <- function(h) { x <- d; x$pfp <- x$pfp * h / x$harvest_kg; x$yield <- x$yield * h / x$harvest_kg; x }
opts <- list(`D main (200 kg grain per ox-cart)` = d,
             `A World Bank factor x shelling ratio` = alt(d$harvest_kg_oxA),
             `B unshelled ox-cart dropped` = d[!d$ox, ],
             `150 kg grain per ox-cart` = alt(d$harvest_kg_ox150),
             `250 kg grain per ox-cart` = alt(d$harvest_kg_ox250))
names(opts)[2:5] <- c("A World Bank factor x shelling ratio", "B unshelled ox-cart dropped",
                      sprintf("%d kg grain per ox-cart", as.integer(kg_chk[1])), sprintf("%d kg grain per ox-cart", as.integer(kg_chk[2])))
names(opts)[1] <- sprintf("D main (%d kg grain per ox-cart)", as.integer(kg_main))

# ---- 2. Trends ---------------------------------------------------------------------------------------
trend <- function(x, y) {
  m <- fixest::feols(stats::as.formula(paste0("log(", y, ") ~ t")), x, weights = ~w_cs, cluster = ~ea_w, notes = FALSE)
  ci <- stats::confint(m)["t", ]
  data.frame(n = stats::nobs(m), pct = 100 * (exp(stats::coef(m)[["t"]]) - 1),
             pct_low = 100 * (exp(ci[[1]]) - 1), pct_high = 100 * (exp(ci[[2]]) - 1))
}
out <- list()
for (o in names(opts)) for (r in c("Malawi", "North", "Central", "South")) for (y in c("pfp", "yield", "N_rate")) {
  x <- opts[[o]]; if (r != "Malawi") x <- x[x$region == r, ]
  out[[length(out) + 1]] <- cbind(data.frame(option = o, region = r, outcome = c(pfp = "PFP-N", yield = "yield", N_rate = "N rate")[[y]]), trend(x, y))
}
out <- dplyr::bind_rows(out)
readr::write_csv(out, p(cfg$paths$tables, "RV12_oxcart_options.csv"))

cnt <- d |>
  dplyr::summarise(plots = dplyr::n(), oxcart_unshelled = sum(ox), share_oxcart = mean(ox), .by = c(wave, region)) |>
  dplyr::arrange(wave, region)
readr::write_csv(cnt, p(cfg$paths$tables, "RV12_oxcart_counts.csv"))

# ---- 3. Evidence: grain per cart implied by same-EA neighbours, per region -----------------------------
fit_b <- function(x) {                                        # coefficient of ox in the neighbour model
  m <- fixest::feols(log(yield) ~ ox + log_area + log_N + hybrid + OM_used | ea_w, x, notes = FALSE, warn = FALSE)
  unname(stats::coef(m)[["oxTRUE"]])
}
B <- cfg$revision$bootstrap_B
stopifnot(is.numeric(B), B >= 100)
imp <- list()
for (r in c("Central", "North", "South")) {
  x <- d |> dplyr::filter(region == r, is.finite(yield), yield > 0, is.finite(log_area), is.finite(log_N))
  both <- x |> dplyr::summarise(has_ox = any(ox), has_other = any(!ox), .by = ea_w) |> dplyr::filter(has_ox, has_other)
  res <- tryCatch({
    b0 <- fit_b(x)
    eas <- split(x, x$ea_w)
    bs <- vapply(seq_len(B), function(i) {                    # cluster bootstrap over EAs; copies of an EA get their own fixed effect
      pick <- sample(length(eas), replace = TRUE)
      xb <- dplyr::bind_rows(lapply(seq_along(pick), function(j) { z <- eas[[pick[j]]]; z$ea_w <- paste(z$ea_w, j); z }))
      tryCatch(fit_b(xb), error = function(e) NA_real_)
    }, numeric(1))
    if (mean(is.na(bs)) > 0.05) stop("more than 5% of bootstrap fits failed")
    list(b0 = b0, bs = bs[!is.na(bs)])
  }, error = function(e) { log_err("RV12_implied_grain", r, conditionMessage(e)); NULL })
  if (is.null(res)) {
    imp[[r]] <- data.frame(region = r, grain_per_cart_kg = NA_real_, ci_low = NA_real_, ci_high = NA_real_,
                           n_oxcart_plots = sum(x$ox), n_eas_both = nrow(both), note = "estimation failed, see logs/errors.csv")
    next
  }
  q <- stats::quantile(kg_main / exp(res$bs), c(.025, .975))
  imp[[r]] <- data.frame(region = r, grain_per_cart_kg = kg_main / exp(res$b0), ci_low = q[[1]], ci_high = q[[2]],
                         n_oxcart_plots = sum(x$ox), n_eas_both = nrow(both), note = "")
  say("implied grain per ox-cart, ", r, ": ", round(imp[[r]]$grain_per_cart_kg), " kg (", round(q[[1]]), " to ", round(q[[2]]), ")")
}
imp <- dplyr::bind_rows(imp) |> dplyr::mutate(dplyr::across(c(grain_per_cart_kg, ci_low, ci_high), ~ round(.x, 1)))
readr::write_csv(imp, p(cfg$paths$tables, "RV12_oxcart_implied.csv"))
say("ox-cart options written: ", nrow(out), " trends")
print(out[out$outcome == "PFP-N", ], digits = 3)
print(as.data.frame(imp))
}   # end of if (!oxcart_dropped)

# ------------------------------- END OF SCRIPT --------------------------------
