# Cleaning decision cards: LSMS/IHPS maize plots (one batch, 2026-12-08)

Scope: farmer-reported maize plots of the 5 IHS cross-sections (2010, 2013, 2016, 2019, 2024) and the 5 IHPS panel rounds.
Evidence comes from `pfpn_manuscript/scripts/01_area_rules.R`, `01b_harvest_units.R` and checks run on 2026-12-08.
Counts are in `pfpn_manuscript/tables/area_rules_summary.csv`, `harvest_units_summary.csv` and `harvest_units_by_wave.csv`.
Nothing below has been applied: every value change waits for your decision.

Reminder on why area matters: PFP-N = yield / N rate. Both are divided by the same area, so a single plot's PFP-N does not change when its area changes. But area decides:
- which plots pass the yield cap and the N window;
- the partial-planting shares;
- the per-ha yields and N rates reported next to PFP-N.

## Already fixed (a mapping error, not a value decision)

**F1. IHS3 2010 plot area.** The source map read `ag_c04c` ("Area in Acres") as the farmer-reported area. It is in fact the GPS area:
- on 18,228 plots reported in acres, the ratio `ag_c04c / ag_c04a` runs from 0.01 to over 100 (median 0.96), so it is not the farmer's report converted to acres;
- in IHS4 and later, the same variable is labelled GPS.

Now `ag_c04a`/`ag_c04b` give the reported area and `ag_c04c` the GPS area. Fixed in `pfpn_scripts/01.pfpn_variable_lookup.R` and `pfpn_config/source_map.csv`.
- Effect: 2010 cross-section plots with PFP-N 3,117 → 3,188; IHPS 2010 768 → 827. Medians unchanged (17.4; 11.6 in the panel).
- 2010 can now go through the GPS vs reported checks (R1–R2) like the other waves.

**F2. IHPS 2013 panel weight.** The variable is `panelweight`, not `panelweight_2013`. Fixed in `02.pfpn_compile.R`; the compile needs one more run.

---

## Card A1: R1 GPS unit confusion, not supported by production (6 plots, 2 waves; WARN)
- **Evidence:** GPS and reported areas differ by more than ×3, and a unit swap (m²↔ha, acre↔m², …) would reconcile them within ×2. But the yield on the corrected area is not plausible, so the swap is not confirmed. No plot reached "R1 corrected".
- **Options:**
  - (a) keep as recorded and flag;
  - (b) set the area to NA (the plot is lost).
- **Pick: (a).** There is no production evidence for the swap, and 6 plots cannot move any result.

## Card A2: R2 reported area replaces GPS (432 plots, 8 waves, 1.7–5.8% per wave; destructive)
- **Evidence:** GPS and reported areas differ by more than ×3. The yield on the GPS area is outside ¼–4× the wave's typical yield, while the yield on the reported area is inside that band (typical yield = median on plots whose two areas agree). This is the LANDSTOCK rule.
- **Options:**
  - (a) use the reported area for these plots (LANDSTOCK);
  - (b) keep GPS everywhere and drop these plots;
  - (c) keep GPS everywhere and keep the plots.
- **What changes:** each plot's PFP-N stays the same. The plot's yield and N rate are rescaled, which decides whether it passes the yield cap and the N window (10–300 kg/ha).
- **Pick: (a), plus a robustness rung on GPS only.** It matches your earlier rule and keeps the plots.

## Card A3: R2 both areas implausible (147 plots, 8 waves; WARN)
- **Evidence:** GPS and reported areas disagree, and the yields on both are outside the plausible band.
- **Options:**
  - (a) keep the GPS area, flag, and drop in a robustness rung;
  - (b) drop now.
- **Pick: (a).**

## Card A4: R3 caps (destructive)
- **Yield above 12 t/ha: 400 plots.** 330 of them are in 2024/25 (261 cross-section, 69 IHPS); 2–25 per earlier wave.
  - In 2024/25, 97% of the capped plots have a planted share below 1 (median 3%): see Card P1.
- **Plot area above 200 ha: 1 plot.**
- **Options:**
  - (a) set yield, and therefore PFP-N, to NA above the cap;
  - (b) winsorise at the cap;
  - (c) keep.
- **Pick: (a)**, as in LANDSTOCK. Re-check after P1, because P1 removes most of these.

## Card P1: planted share of the plot, used only in 2024/25 (a wave-comparability break)
- **Evidence:**
  - IHS6 asks "what percentage of the plot was planted with [crop]" (`ag_g11_2`), and the compile divides harvest by area × share. Earlier waves have no share, so the whole plot is used.
  - In 2024/25, 8% of maize plots have a share below 10% and 20% below 25%.
  - The answers include 0% (3,603 crop rows) and an impossible 600,000.
  - Median yield in 2024/25 is 2,162 kg/ha with the share, and 1,901 kg/ha without plots under 25%.
  - Median PFP-N barely moves (21.7 in both cases), because the N rate is divided by the same share.
- **Options:**
  - (a) ignore the share in every wave (whole plot area): comparable across waves;
  - (b) use the share where it exists, but treat 0% and >100% as missing;
  - (c) use the share and drop plots under 25%.
- **What changes:** the level of 2024/25 yields and N rates, and which plots hit the cap and the N window. Each plot's PFP-N stays the same.
- **Pick: (a) for the main results, (b) as a robustness rung.** The trend across waves must not move because one survey added a question.

## Card H1: maize harvest units with no kg factor (5,755 sole-maize plot-crops; destructive by omission)
- **Evidence:** only units whose label states a weight (50 kg bag, kg) are converted. Pails, ox-carts, plates and pieces get no yield, and the plot leaves the sample. Share of plots lost:

  | Wave | Lost now | Still lost with WB factors |
  |---|---|---|
  | 2010 | 32% | 8% |
  | 2013 | 33% | 3% |
  | 2016 | 19% | 16% |
  | 2019 | 16% | 12% |
  | 2024 | 17% | 13% |

  The panel rounds look the same. The loss is largest in 2010 and 2013, so it is uneven across waves, and that can bias the trend.
- **Proposed source:** the World Bank IHS seasonal-crop conversion factors (`ihs_seasonalcropconversion_factor_2020.dta`, in the IHPS v07 zip), kg per region × crop × unit × shelled/unshelled, with the national mean where a region is missing.
- **Options:**
  - (a) adopt the WB factors for every unit;
  - (b) use WB only for units the label does not convert, and keep the label-based kg for the rest;
  - (c) keep the current conversion.
- **What changes:** with (a), median yield on the same plots rises 1–10% depending on the wave, and the number of plots in 2010/2013 rises by about a quarter.
- **Not verified:** whether the WB unshelled factors give grain weight or cob weight. I have not found the documentation note yet.
- **Pick: (b) for the main results, (a) and (c) as robustness rungs.**

## Card H2: unshelled harvest counted at shelled weight (924 plots now converted; destructive)
- **Evidence:**
  - 7–30% of maize harvests are reported unshelled (highest in 2010/2013).
  - Most of them are in non-kg units and are lost today (H1). The 924 that are converted are counted as if a "50 kg bag" of cobs held 50 kg of grain.
  - The WB factors for the 50 kg bag, unshelled, are about 44–46 kg, which is not a grain-to-cob ratio (that would be about 0.6–0.8).
- **Options:**
  - (a) use the WB condition-specific factor;
  - (b) apply a shelling ratio to unshelled harvests (you choose the value, e.g. 0.7);
  - (c) leave as is and flag.
- **Pick: (a) + flag, with (b) at 0.7 as a robustness rung,** until the WB factor basis is confirmed.

## Card D1: same maize recorded twice on a plot (23 rows: IHS3 2010, IHPS 2010, IHPS 2019; WARN)
- **Evidence:** two harvest records for the same crop and plot, with different quantities (e.g. 2 + 3 bags).
- **Options:**
  - (a) sum them (one crop per plot, as in LANDSTOCK);
  - (b) keep the first;
  - (c) drop the plot.
- **Pick: (a).** It is used provisionally in `01_area_rules.R`.

---
**Your answer:** one letter per card (A1, A2, A3, A4, P1, H1, H2, D1), plus your initials. For H2(b), also give a shelling ratio. I will log each answer with `log_decision.R` and apply it in `02_build_sample.R`.
