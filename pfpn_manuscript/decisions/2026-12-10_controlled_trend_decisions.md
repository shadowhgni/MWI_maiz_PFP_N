# Controlled trend: decisions and technical choices (2026-12-10)

Owner decisions (DH, in conversation):
- **A. The controlled trend leads the paper.** Uncontrolled trend, ladder and sources stay as supporting evidence.
- **Two tiers of controls:**
  - Tier 1, all rounds: climate index (+ square), growing degree days (GDD) planting -> harvest, organic fertiliser, planting half-month, improved seed.
  - Tier 2, 2013/2019/2024 only: crop left in field (previous-crop proxy), plot cultivated last season, burning, residue removed, tillage.
- **Model design A ("Yes, go with A"):**
  - Model 1 (inference): sdmTMB with round fixed effects and a spatial random field. It reports the 2010 -> 2024 change and a per-year trend as a contrast of the round effects.
  - Model 2 (map only): continuous time with a spatially varying slope, no round fixed effects.
  - fixest models are kept as the design-based check; the panel uses household fixed effects and no spatial field.
- **Units:** trends are reported per year (not per decade). The owner asked "why per decade".

Technical choices made by Claude under decide-by-evidence or house rules (reversible; config switches in `params/config.yml`):

| # | Choice | Options considered | Picked | Why | Switch |
|---|---|---|---|---|---|
| T1 | Climate source | Z: CHIRPS daily cache (too slow to read from PC); Z: SPEI 0.25 deg (stops 2021, axes swapped); CHIRPS monthly + TerraClimate | CHIRPS v2 monthly (IRI) + TerraClimate pet/tmax/tmin | covers 1981-2025, so every survey season and a 1991-2020 baseline | `climate:` paths |
| T2 | Grid | 0.05 deg native; 0.1 deg | 0.1 deg (cell mean) | owner asked ~10 x 10 km | `grid_res_deg` |
| T3 | Climate index | spi / spei / rainfall anomaly x Jan-Feb / Jan-Mar / Dec-Apr (9) | **spei_JFM** | leave-one-season-out RMSE of log yield. spei_JFM is tied (within 0.5%) with spei_DJFMA, the best, so the tie rule picked SPEI with the shorter window (criteria fixed before results; `decisions/climate_index_selection.yml`). All gains are small (<= 0.6% of RMSE). | `main_index`, `robust_indices` |
| T4 | Location without EA coordinates | drop plots; district centroid; mean over the district's surveyed EA cells | district EA-cell mean (all 2024 plots; 7-16% of 2010-2019 plots) | keeps the sample; weights the district by where maize is surveyed | `fallback`; robustness rows "EA coordinates only" and "district-mean climate for every plot" |
| T5 | Season of a plot | survey round year; planting-date season | planting-date season (Aug+ -> next year); round year if unknown (86 plots, flagged) | rounds mix two seasons (2016: 36% previous season) | `season_start_month`; robustness row "season known" |
| T6 | GDD | daily (not available); monthly approximation | monthly: days x max(0, (min(tmax,30)+max(tmin,10))/2 - 10) | TerraClimate is monthly | `gdd_base_c`, `gdd_cap_c` |
| T7 | Tier-1 missing controls | impute; complete cases | complete cases (241 of 11,622 plots lost, logged) | small loss; the uncontrolled model is refitted on the same plots | - |
| T8 | Spatial mesh | cutoff 10 km | 10 km in UTM 36S | the estimated range is about 11-14 km, so a coarser mesh would smooth over it | `model: mesh_cutoff_km` |

Nothing in this file changes data values or drops raw rows; the complete-case loss (T7) is logged in `logs/errors.csv`.

## Revisions after the independent review (2026-12-10, later the same day)

New rows; the rows above are kept as first written.

| # | Change | Why | Effect | Switch |
|---|---|---|---|---|
| T5-r | The robustness row "season known from planting date" is removed. | After the tier-1 complete-case filter, no plot with an imputed season is left, so the row repeated the main run and tested nothing. | none | - |
| T8-r | Corrected reason for the 10 km mesh cutoff. | With the field at district level (`field_location: district`), the estimated range is 130-206 km for PFP-N and yield (67-91 km for N rate; table C4). The 11-14 km range applies only to the EA-coordinate check. A 10 km cutoff is finer than needed but harmless. | none | `model: mesh_cutoff_km` |
| T9 | **Planting control = month, not half-month.** Owner asked for half-months. The 2010 survey never asks the half of the month, so every 2010 plot had been coded "1st half" (day 15 < 16): a coding error tied to the base round. Now `plant_period` = month from 1 Oct (before Nov, Nov, Dec, Jan, Feb or later), comparable in all rounds. `plant_half` keeps the half-month where it is known (2013-2024) for a check. | PFP-N tier 1 trend -2.28 -> **-2.16 %/yr** (-2.53 to -1.78). Half-month vs month on 2013-2024 plots: -2.39 vs -2.38 %/yr; half-month on all rounds with "half unknown" as its own level (all 2010 plots): -2.35 (-3.11 to -1.57) vs -2.15 with month (C5, fixest district FE). **Owner to confirm** that month replaces half-month in the main model. | `covariates: tier1` (term names); 01c `plant_period` / `plant_half` |
| T10 | N-rate tier-2 sdmTMB fit is unusable. | sanity() FALSE; range 7 km, below the 10 km mesh cutoff. Logged in errors.csv with its sample label. Not cited in any draft. | none on PFP-N | - |
| T9-d | **Owner decision (DH, 2026-12-10): option A, keep planting month as the main planting control.** Half-month stays as two robustness rows (2013-2024 with half known; all rounds with "half unknown" level). | Options shown: A month; B half-month with "unknown" level; C half-month on 2013-2024 only. | none: main model already uses month | `covariates: tier1` |
| T11 | Tier lists are read from config (`covariates: tier1`, `tier2_extra`), not hard-coded in 03c. The module-D duplicate-key count in 01c runs before de-duplication: 1 duplicate in LSMS 2010, first row kept, logged. | Review items 10. | none | config |
