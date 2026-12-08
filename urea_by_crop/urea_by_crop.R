# =============================================================================
# urea_by_crop.R — national urea use by crop, Malawi LSMS (IHS3-IHS6)
# Question: what share of N fertilizer (urea as proxy) goes to maize?
# Design: 2026-11-14-urea-by-crop-design.md (this folder)
#   - rainy season plots (ag_mod_d fertilizer, ag_mod_g crops)
#   - urea kg per plot = enumerator total kg over 2 fertilizer slots (type == UREA),
#     fallback amount x unit factor
#   - allocation: plot with maize -> all urea to maize; otherwise all to the main
#     crop (largest planted share; ties/unknown -> first crop listed)
#   - national totals with household weights (hh_wgt)
# Raw zips are read, never modified. Outputs go to ./output/
# =============================================================================
suppressPackageStartupMessages(library(data.table))

root <- "C:/Users/DHOUGNI/OneDrive - CIMMYT/Documents/Harare 2023"
raw  <- file.path(root, "Farm sizes across Africa/data/raw/web_scrapped/survey_data")
here <- file.path(root, "Sustainable_Farming_Science_Prgm/PFP_N_MWI/urea_by_crop")
out  <- file.path(here, "output"); dir.create(out, showWarnings = FALSE)
tmp  <- file.path(tempdir(), "urea_mwi"); dir.create(tmp, showWarnings = FALSE)

KG_CAP <- 1000   # urea kg per plot above this is treated as implausible (sensitivity)

# ---- wave configuration ------------------------------------------------------
waves <- list(
  list(wave = "IHS3 2010/11", zip = "LSMS_Malawi_2010/MWI_2010_IHS-III_v01_M_CSV.zip",
       sub = "Full_Sample", fd = "ag_mod_d.csv", fg = "ag_mod_g.csv", fh = "hh_mod_a_filt.csv",
       hh = "case_id", pd = "ag_d00", pg = "ag_g0b", crop = "ag_g0d",
       type = c("ag_d39a", "ag_d39f"), kg = c("ag_d39d", "ag_d39i"),
       amt = c("ag_d39b", "ag_d39g"), unit = c("ag_d39c", "ag_d39h")),
  list(wave = "IHPS 2013", zip = "LSMS_Malawi_2013/MWI_2010-2013-2016_IHPS_v03_M_CSV.zip",
       sub = "", fd = "ag_mod_d_13.csv", fg = "ag_mod_g_13.csv", fh = "hh_mod_a_filt_13.csv",
       hh = "y2_hhid", pd = "ag_d00", pg = "ag_g00", crop = "ag_g0b",
       type = c("ag_d39a", "ag_d39f"), kg = c("ag_d39d", "ag_d39i"),
       amt = c("ag_d39b", "ag_d39g"), unit = c("ag_d39c", "ag_d39h")),
  list(wave = "IHS4 2016/17", zip = "LSMS_Malawi_2016/MWI_2016_IHS-IV_v04_M_CSV.zip",
       sub = "", fd = "ag_mod_d.csv", fg = "ag_mod_g.csv", fh = "hh_mod_a_filt.csv",
       hh = "case_id", pd = c("gardenid", "plotid"), pg = c("gardenid", "plotid"), crop = "crop_code",
       type = c("ag_d39a", "ag_d39g"), kg = c("ag_d39d", "ag_d39j"),
       amt = c("ag_d39b", "ag_d39h"), unit = c("ag_d39c", "ag_d39i")),
  list(wave = "IHS5 2019/20", zip = "LSMS_Malawi_2019/MWI_2019_IHS-V_v06_M_CSV.zip",
       sub = "", fd = "ag_mod_d.csv", fg = "ag_mod_g.csv", fh = "hh_mod_a_filt.csv",
       hh = "case_id", pd = c("gardenid", "plotid"), pg = c("gardenid", "plotid"), crop = "crop_code",
       type = c("ag_d39a", "ag_d39g"), kg = c("ag_d39d", "ag_d39j"),
       amt = c("ag_d39b", "ag_d39h"), unit = c("ag_d39c", "ag_d39i")),
  list(wave = "IHS6 2024/25", zip = "LSMS_Malawi_2024/MWI_2024-2025_IHS-VI_v01_M_CSV.zip",
       sub = "", fd = "ag_mod_d.csv", fg = "ag_mod_g.csv", fh = "hh_mod_a_filt.csv",
       hh = "case_id", pd = c("gardenid", "plotid"), pg = c("gardenid", "plotid"), crop = "crop_code",
       type = c("ag_d39a", "ag_d39g"), kg = c("ag_d39d", "ag_d39j"),
       amt = c("ag_d39b", "ag_d39h"), unit = c("ag_d39c", "ag_d39i"))
)

# ---- lookups (IHS crop and unit codes; identical across IHS3-IHS6) ----------
crop_lab <- c("MAIZE LOCAL","MAIZE COMPOSITE/OPV","MAIZE HYBRID","MAIZE HYBRID RECYCLED",
  "TOBACCO BURLEY","TOBACCO FLUE CURED","TOBACCO NNDF","TOBACCO SDF","TOBACCO ORIENTAL",
  "OTHER TOBACCO","GROUNDNUT CHALIMBANA","GROUNDNUT CG7","GROUNDNUT MANI-PINTAR",
  "GROUNDNUT MAWANGA","GROUNDNUT JL24","OTHER GROUNDNUT","RICE LOCAL","RICE FAYA","RICE PUSA",
  "RICE TCG10","RICE IET4094 (SENGA)","RICE WAMBONE","RICE KILOMBERO","RICE ITA",
  "RICE MTUPATUPA","OTHER RICE","GROUND BEAN(NZAMA)","SWEET POTATO","IRISH [MALAWI] POTATO",
  "WHEAT","FINGER MILLET(MAWERE)","SORGHUM","PEARL MILLET(MCHEWERE)","BEANS","SOYABEAN",
  "PIGEONPEA(NANDOLO)","COTTON","SUNFLOWER","SUGAR CANE","CABBAGE","TANAPOSI","NKHWANI",
  "THERERE/OKRA","TOMATO","ONION","GREEN PEA (NSAWAWA)","PAPRIKA","OTHER 1","OTHER 2",
  "COW PEAS (KHOBWE)")
crop_group <- function(code) {
  g <- fcase(code %in% 1:4, "Maize", code %in% 5:10, "Tobacco", code %in% 11:16, "Groundnut",
             code %in% 17:26, "Rice", code %in% c(48, 49), "Other",
             code >= 1 & code <= 50, tools::toTitleCase(tolower(sub("\\(.*", "", crop_lab[pmax(1, pmin(50, code))]))),
             default = NA_character_)
  trimws(g)
}
unit_kg <- c(`1` = 0.001, `2` = 1, `3` = 2, `4` = 3, `5` = 5, `6` = 10, `7` = 50)
unit_lab_kg <- c(GRAM = 0.001, KILOGRAM = 1, `2 KG BAG` = 2, `3 KG BAG` = 3, `5 KG BAG` = 5,
                 `10 KG BAG` = 10, `50 KG BAG` = 50)
share_cat <- c(`1` = 0.125, `2` = 0.25, `3` = 0.5, `4` = 0.75, `5` = 0.9,
               `LESS THAN 1/4` = 0.125, `1/4` = 0.25, `1/2` = 0.5, `3/4` = 0.75, `MORE THAN 3/4` = 0.9)

num  <- function(x) suppressWarnings(as.numeric(x))
code <- function(x) { x <- trimws(toupper(x)); n <- num(x); ifelse(is.na(n), x, as.character(n)) }

read_from_zip <- function(zip, file, sub) {
  z <- file.path(raw, zip)
  nm <- unzip(z, list = TRUE)$Name
  hit <- nm[basename(nm) == file & (sub == "" | grepl(sub, nm, fixed = TRUE))]
  if (length(hit) != 1) stop(zip, ": expected 1 match for ", file, ", got ", length(hit))
  unzip(z, files = hit, exdir = tmp, junkpaths = TRUE, overwrite = TRUE)
  fread(file.path(tmp, file), colClasses = "character", na.strings = c("", "NA", "."))
}

# ---- one wave ------------------------------------------------------------------
run_wave <- function(w) {
  d <- read_from_zip(w$zip, w$fd, w$sub)
  g <- read_from_zip(w$zip, w$fg, w$sub)
  h <- read_from_zip(w$zip, w$fh, w$sub)

  d[, `:=`(hh = get(w$hh), plot = do.call(paste, c(.SD, sep = "_"))), .SDcols = w$pd]
  g[, `:=`(hh = get(w$hh), plot = do.call(paste, c(.SD, sep = "_"))), .SDcols = w$pg]
  n_dup <- sum(duplicated(d[, .(hh, plot)]))
  d <- unique(d, by = c("hh", "plot"))

  # urea kg per plot
  d[, urea_kg := 0]; d[, kg_fallback := 0L]
  for (i in seq_along(w$type)) {
    is_urea <- code(d[[w$type[i]]]) %in% c("4", "UREA")
    kg  <- num(d[[w$kg[i]]])
    u   <- code(d[[w$unit[i]]])
    alt <- num(d[[w$amt[i]]]) * fifelse(u %in% names(unit_kg), unit_kg[u], unit_lab_kg[u])
    use_alt <- is_urea & (is.na(kg) | kg <= 0) & !is.na(alt)
    kg2 <- fifelse(use_alt, alt, kg)
    d[is_urea & !is.na(kg2), urea_kg := urea_kg + kg2[is_urea & !is.na(kg2)]]
    d[use_alt, kg_fallback := kg_fallback + 1L]
  }
  d <- d[urea_kg > 0, .(hh, plot, urea_kg, kg_fallback)]

  # crops per plot, share of plot, main crop
  g[, crop_num := num(code(get(w$crop)))]
  if (anyNA(g$crop_num)) {               # label-coded wave (IHS5): map labels to codes
    idx <- which(is.na(g$crop_num))
    lab <- toupper(trimws(g[[w$crop]][idx]))
    set(g, i = idx, j = "crop_num", value = as.numeric(match(sub(" (SPECIFY)", "", lab, fixed = TRUE), toupper(crop_lab))))
  }
  g[, row := .I]
  n <- nrow(g)
  # Share of plot under the crop: ag_g03 category first, then "whole plot planted" = 1.
  # ag_g11_2 (IHS6) is NOT used: it contradicts ag_g03 (e.g. 90 vs "less than 1/4").
  whole <- if ("ag_g02" %in% names(g)) code(g$ag_g02) %in% c("1", "YES") else rep(FALSE, n)
  cat3  <- if ("ag_g03" %in% names(g)) unname(share_cat[code(g$ag_g03)]) else rep(NA_real_, n)
  g[, share := fcoalesce(cat3, fifelse(whole, 1, NA_real_))]
  g <- g[!is.na(crop_num)]
  g[, crop := crop_group(crop_num)]
  setorder(g, hh, plot, -share, row, na.last = TRUE)   # largest share first, then listing order
  pc <- g[, .(has_maize = any(crop == "Maize"), main_crop = crop[1],
              n_crops = uniqueN(crop)), by = .(hh, plot)]

  x <- merge(d, pc, by = c("hh", "plot"), all.x = TRUE)
  x[, crop_alloc := fcase(is.na(main_crop), "Unallocated (no crop record)",
                          has_maize, "Maize", default = main_crop)]
  x[, crop_strict := fifelse(is.na(main_crop), "Unallocated (no crop record)", main_crop)]

  h[, `:=`(hh = get(w$hh), wgt = num(hh_wgt))]
  x <- merge(x, unique(h[, .(hh, wgt)], by = "hh"), by = "hh", all.x = TRUE)

  diag <- data.table(wave = w$wave, plots_rainy = nrow(unique(g, by = c("hh", "plot"))),
                     plots_with_urea = nrow(x), dup_plot_rows_dropped = n_dup,
                     kg_from_fallback = sum(x$kg_fallback > 0),
                     median_kg = median(x$urea_kg), mean_kg = round(mean(x$urea_kg), 1),
                     wtd_urea_plots_k = round(sum(x$wgt, na.rm = TRUE) / 1000),
                     unalloc_plots = sum(is.na(x$main_crop)),
                     no_weight = sum(is.na(x$wgt)), plots_over_cap = sum(x$urea_kg > KG_CAP),
                     intercropped_maize_plots = sum(x$has_maize & x$n_crops > 1, na.rm = TRUE),
                     maize_not_main = sum(x$has_maize & x$main_crop != "Maize", na.rm = TRUE))
  x[, wave := w$wave]
  list(plots = x, diag = diag)
}

res   <- lapply(waves, run_wave)
plots <- rbindlist(lapply(res, `[[`, "plots"))
diag  <- rbindlist(lapply(res, `[[`, "diag"))

# ---- national totals -------------------------------------------------------------
tot <- function(p, by) p[!is.na(wgt), .(urea_t = sum(urea_kg * wgt) / 1000, n_plots = .N),
                         by = c("wave", by)][, share_pct := 100 * urea_t / sum(urea_t), by = wave][]
by_crop <- tot(plots, "crop_alloc")
setorder(by_crop, wave, -urea_t)
by_crop[, rank := seq_len(.N), by = wave]

capped <- tot(plots[urea_kg <= KG_CAP], "crop_alloc")[crop_alloc == "Maize", .(wave, maize_pct_capped = share_pct)]
strict <- tot(plots, "crop_strict")[crop_strict == "Maize", .(wave, maize_pct_main_crop_only = share_pct)]
unw    <- plots[, .(maize_pct_unweighted = 100 * sum(urea_kg[crop_alloc == "Maize"]) / sum(urea_kg)), by = wave]
natl   <- by_crop[, .(national_urea_t = sum(urea_t)), by = wave]

maize <- Reduce(function(a, b) merge(a, b, by = "wave"),
                list(natl, by_crop[crop_alloc == "Maize", .(wave, maize_pct = share_pct)],
                     strict, capped, unw))

top3 <- by_crop[rank <= 3 & !grepl("^Unallocated", crop_alloc),
                .(wave, rank, crop = crop_alloc, urea_t = round(urea_t), share_pct = round(share_pct, 1), n_plots)]

fwrite(by_crop, file.path(out, "urea_by_crop_all.csv"))
fwrite(top3,    file.path(out, "urea_by_crop_top3.csv"))
fwrite(maize,   file.path(out, "urea_maize_share_by_wave.csv"))
fwrite(diag,    file.path(out, "urea_diagnostics.csv"))

options(width = 200)
cat("\n== Top 3 crops by urea use (weighted, rainy season) ==\n"); print(top3)
cat("\n== Maize share of national urea ==\n"); print(maize[, lapply(.SD, function(v) if (is.numeric(v)) round(v, 1) else v)])
cat("\n== Diagnostics ==\n"); print(diag)
