# Decisions for draft 2026-12-14_13h (comments on 2026-12-14_09h)

Date: 2026-12-14. Each entry: what was decided, the evidence, who decided, how to undo it.

## D13h-1 Growing degree days removed from the tier 1 covariates (comment 87)

- **Decision.** `params/config.yml` → `covariates: tier1: [clim, clim2, OM_used, plant_period, improved]` (gdd_100 removed).
- **Who.** DH asked for the test and delegated the choice in comment 87 ("first check variation ..., then you may do further tests before deciding to keep or remove. My guts feel we can remove"). Tests run by Claude, choice follows the owner's stated preference and the evidence.
- **Evidence (03h_review_checks.R, tables RV2_*).**
  - Trend of PFP-N, spatial model: with GDD −2.156% per year (11,381 plots); without GDD on the same plots −2.162%; without GDD on all plots complete without GDD −2.159% (11,609 plots) before the rerun; after the rerun with the new config, −2.16% (−2.53 to −1.79).
  - GDD coefficient +0.32% per 100 GDD (95% CI −0.26 to +0.90); ΔAIC −0.86 when GDD is dropped.
  - GDD needs planting and harvest dates known only to the month (half-month from 2013), so it adds noise; 241 plots lacked it.
- **Effect.** Controlled sample rises from 11,381 to 11,609 plots; all controlled-trend numbers in the text updated (03c, 03d, 03h reruns of 2026-12-14 afternoon).
- **Undo.** Put `gdd_100` back in `tier1` and rerun 03c, 03d, 03h, 04b, 05, 06.

## D13h-2 Malawi shelling ratio reported as support for 0.75, main ratio unchanged (comment 98)

- **Decision.** Keep 0.75 (Serenje) as the main ratio; report the Malawi EiA 2022 median 0.77 (IQR 0.57–0.83; 95% CI 0.73–0.79; 533 samples, 182 farms, Kasungu and Lilongwe) as independent support.
- **Why not switch.** The two values are within each other's CI and the trend is reported for every ratio from 0.45 to 1.0 anyway. AIDI crop-cut data were not usable for a ratio: they record fresh cob weight against dry grain (ratios from 0.19 to 1.25).
- **Owner to confirm.** Whether to make 0.77 the main value (changes trend by about −0.1 points per year; see shelling sensitivity table).

## D13h-3 Order of the robustness ladder kept; all orders reported (comment 97)

- **Decision.** Keep the processing order (H → M → S → F); add all 16 combinations and 24 orders with Shapley values (RV4, Supplementary Fig. SR8).
- **Evidence.** H, M and F keep their sign in every order; only S changes sign (−0.72 to +0.15).

## D13h-4 Fig. 7b redesigned (comments 100, 124)

- **Decision.** Linear N axis (PFP-N kept on a log axis because PFP-N ∝ 1/N would otherwise compress the high-rate end); surveys and crop cuts drawn as lines with interquartile bands from plots within ±15% of each rate, with points at the N rates tested in trials; trials as points with interquartile bars.
- **Undo.** Previous design is in git (commit 71bac0c, `04_figures.R`).

## D13h-5 Owner's insertion on the sources of the published series corrected (tracked edit, comment 104)

- **Owner's text.** "historical ones were agronomic efficiencies of N derived from on-farm trials while the most recent were marginal products computed from farmer-reported surveys."
- **Correction.** Per `params/stoten2022_points.csv`, all earlier points come from farmer-reported household surveys and the most recent (Burke et al. 2020/2022, 2014–2018) from crop cuts and soil tests on a research panel; none comes from on-farm trials. Text rewritten accordingly; flagged in the response table.

## D13h-6 Abstract AE wording (tracked edit)

- **Owner's text.** "stagnated at about 10 kg grain per kg N".
- **Correction.** AE rose significantly (+0.19 kg kg⁻¹ per year, 0.15–0.23; RV6). Wording "did not decline, ranging from 8 to 11 kg grain per kg N" is used; flagged for the owner.

## D13h-7 2050 response curves: present coefficients and weather plus the survey-year slope (owner, 2026-12-14 afternoon)

- **Decision (DH, in chat).** "if future climate data is not yet available, just use present model's coef for current weather in future, but obviously the time slope will have its effect". Config `response: future_time_trend: true`; `03f_response_curves.R` sets t = (2050 − 2017)/10 for the 2050 scenarios.
- **Effect.** The slope is additive (−271 kg/ha per decade, model M3), so every 2050 curve is about 900 kg/ha lower with an unchanged N response; predicted yields at low N fall below zero in the North and South (logged to logs/errors.csv, flagged `below_zero` in RC3_curves.csv). Reported as such in the text and SI legend ("cannot be extrapolated linearly over three decades").
- **Open for DH.** A log-yield version of the model would make the trend proportional (no negative yields) but changes the model formula, so it is your call.
- **Undo.** `future_time_trend: false`, rerun 03f and 04e.

## D13h-8 Response curves on log yield in the manuscript; additive version in the personal report (owner, 2026-12-14 16h)

- **Decision (DH, in chat).** "you can try log-yield model and add the "additive" to my personal". This answers the open point of D13h-7 (a new entry, D13h-7 is not edited).
- **What changed.** Config `response: curve_scale: log`. `03f_response_curves.R` fits M3 twice, on log(yield) and on yield. The log fit writes RC2/RC3/RC4 without a suffix (SR6, main text, SI legend); the additive fit writes RC2/RC3/RC4 with `_additive` (personal report Fig. R-additive, `04e`). Log predictions are back-transformed per plot as exp(eta + phi^2/2) and then averaged. The model choice by spatial CV (M3) was made on additive yield and was not redone on log yield.
- **Effect.** Year trend −22% per decade; in 2050 the curves sit at about 44% of today's, with the N response scaled down in proportion; no negative yields. El Niño at N = 0: −49 (North), −46 (Central), −64 (South) kg/ha; no change in AE60.
- **Undo.** `curve_scale: additive`, then rerun 03f and 04e and restore the additive sentence in the text.

## D13h-9 Year at which the straight line through the published series reaches zero (owner, 2026-12-14 16h)

- **Request (DH, in chat).** Show that the published slope, even without Wiyo & Feyen and without Chibwana and Holden, predicts zero or negative AE-N within the study period.
- **What changed.** `03h_review_checks.R` RV8 → `tables/RV8_stoten_line_zero.csv` (Supplementary Table "stoten_zero"); Results sentence after the leave-one-out sentence; personal report Section 0.6.
- **Result.** Zero in 2025 (2019–2038) with all seven points; 2019 (2015–2026) without Wiyo & Feyen, where the line predicts −4.1 for 2024; 2019 (2015–2061) without the three earliest studies. Observed 2024 AE: 10.8 (9.7–12.0) in the survey, 20–32 in trials.
