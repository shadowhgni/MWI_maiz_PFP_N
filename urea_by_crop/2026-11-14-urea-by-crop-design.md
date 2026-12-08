# Urea consumption by crop, Malawi LSMS — short design

Date: 2026-11-14

## Intent
Answer one national question: what share of Malawi's N fertilizer goes to maize?
Urea is used as the proxy to keep the story simple. Output: a quick table of the
top 3 crops by urea use, per wave, with maize's share.

## Goals / non-goals
- Goal: weighted national total urea (kg) by crop and its share, per wave.
- Non-goals: N from other products (NPK 23:21:0+4S, CAN, DAP...), rates per ha,
  yields, district breakdowns, the 2004 IHS2 wave (excluded by the user: early
  questionnaire, not detailed enough).
- Anti-goal: a maize share that depends on unstated allocation choices.

## Scope
Waves (cross-sections where both exist, for national representativeness):
IHS3 2010/11, IHPS 2013 (panel, nationally representative), IHS4 2016/17,
IHS5 2019/20, IHS6 2024/25. Raw zips:
`Farm sizes across Africa/data/raw/web_scrapped/survey_data/LSMS_Malawi_*`.
Rainy season only (ag_mod_d fertilizer, ag_mod_g crops); dimba gardens excluded (my call).

## Approaches considered
1. Split plot urea by each crop's share of the plot: neutral, but understates maize.
2. **All urea to maize when maize is on the plot (chosen by the user)**: matches
   practice (urea is top-dressed on maize); upper bound for maize.
3. Report both as a range: dropped by the user's choice.

## Method
- Urea kg per plot = sum over the 2 fertilizer slots in ag_mod_d (ag_d39a..d,
  ag_d39g..j) where the type is urea; quantity = enumerator total kg, falling back
  to amount x unit factor (fert_unit_kg.csv from PFP_N_MWI) when missing.
- Allocation: plot has maize (any maize code) -> 100% to maize.
  Plot without maize -> 100% to the main crop (user decision, 2026-11-14).
  Main crop = largest planted share on the plot; ties or unknown share -> first
  crop listed for the plot (my call). Share = ag_g03 category, else whole plot = 1.
  IHS6 ag_g11_2 is not used: it contradicts ag_g03 (found during build).

## Plan (native execution, user said "build it")
1. Probe each wave's zip: file names, urea code in fertilizer-type labels, weight var.
2. Write `urea_by_crop.R` (wave config list -> read -> urea kg per plot -> allocate
   -> weight -> totals); print diagnostics per wave.
3. Sanity checks: weighted national urea totals vs known Malawi imports scale
   (~100-200 kt urea/yr), share of plots with urea, unallocated share.
  Urea on plots with no crop record -> "unallocated" row.
- National totals with household sampling weights from that wave's household file.
- Crop codes harmonised with PFP_N_MWI `pfpn_config/crop_map.csv`
  (all maize varieties -> "maize").

## Output
- `urea_by_crop_top3.csv` and a printed table: wave | rank | crop | urea (t) | share %,
  plus maize share and n plots with urea per wave.
- Script `urea_by_crop.R` in this folder; raw zips are read, never modified.

## Left to the builder
Wave-specific urea type codes and weight variable names (check value labels per wave);
light QC (cap absurd kg values, report how many).
