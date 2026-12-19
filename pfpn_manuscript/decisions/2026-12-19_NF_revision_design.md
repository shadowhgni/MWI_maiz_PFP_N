# NF manuscript revision, round of 2026-12-19: design

Owner: DH. Written 2026-12-19 from the conversation of 17-19 December 2026.
Status: approved by the owner (DH) on 2026-12-19. Built 2026-12-19 (tasks 1-9): pipeline rerun on the 200 kg ox-cart sample; manuscript and SI with tracked changes in drafts/2026-12-19_12h.NF_analysis_PFPN_Malawi.docx and drafts/2026-12-19_12h.NF_analysis_PFPN_Malawi_SI.docx; numbers from tables/text_numbers.csv.
Scope: the Nature Food manuscript (`drafts/NF_analysis_PFPN_Malawi*`) and the owner's personal report.
The two CGSpace reports are frozen (sent to internal review): nothing here changes them.

## 1. Why

The paper says there is no robust evidence that maize response to N is declining in Malawi.
Three things in the current draft weaken that argument, and this round fixes them:

1. **The main sample carries a conversion artefact.** Unshelled maize reported in ox-carts is
   converted with a World Bank factor (Central 682 kg of cobs per cart, North/South 388 kg).
   Within the same EA and wave, ox-cart plots report 2.0-2.9 times the yield of other plots with
   similar area, N rate, hybrid use and manure. The grain per cart implied by those neighbours is
   about 211 kg in Central (199-225), 190 in North (158-228) and 240 in South (198-291), against
   525 and 299 kg now. These plots are 44% of Central plots in 2010 and 3% in 2024, so they create
   most of the national decline (option A -1.73%/yr; without them +0.44%/yr).
2. **Fertilized and unfertilized plots may not be comparable.** The approximate agronomic
   efficiency (AE-N, Fig. 8) treats unfertilized plots in the same places as the zero-N yield. If
   farmers put fertilizer on their better fields, or manage fertilized fields differently (seed
   rate, weeding), AE-N is biased. The paper must show how similar the two groups are, on
   management and on the farmer's view of the soil, before and after entropy balancing and PSM.
3. **Sources are compared where they do not overlap.** Table 1 and Fig. 7b compare national
   surveys (farmer-reported yield, whole country) with crop cuts and trials (measured yield, a few
   clusters). The gap may come from how yield is measured, from where it is measured, or both.
   Comparisons must be made in the same places.

## 2. Goals, non-goals, anti-goals

Goals
- Main sample L4 = option D with 200 kg of grain per unshelled ox-cart in every region (D10); B (ox-carts
  dropped) moves into L5; A stays a check; shelling-ratio sensitivity 0.45-1.
- New plot covariates extracted for all waves where the questionnaire has them.
- A comparability check of 0N vs >0N plots in the same places.
- Descriptive figures and Table 1 that compare sources in the same places.
- Fig. 8 on a time axis with bands, including trial trends.
- 2050 rainfall scenarios, as soon as the climate server can be read.

Non-goals
- No change to the CGSpace reports.
- No new data sources.
- No change to the research question or to the trend models' formulas apart from the covariates
  in D11, and no change to the main-vs-robustness split other than L4 and L5 (D10).

Anti-goals (failure even if the code runs)
- A figure that again compares national surveys with trials across different places.
- A matched comparison that silently drops 2024, or undated trials, without saying so in the caption.
- New covariates whose cleaning drops or changes values without a logged owner decision.
- A 2050 figure built on the placeholder (today's rainfall) presented as a projection.

## 3. Decisions taken by the owner (this round)

| # | Decision | Date |
|---|---|---|
| D1 | L4 (main sample) = option B: unshelled maize reported in ox-carts is dropped. A (World Bank factors) and D (grain per cart calibrated on same-EA neighbours) are robustness checks. | 2026-12-19 |
| D2 | Shelling-ratio sensitivity from 0.45 to 1 (current 0.77). | 2026-12-19 |
| D3 | New covariates: maize seed rate (grams converted to kg where clear; values that cannot be converted dropped), number of complete weedings, weeks from planting to the end of the first weeding, and the farmer's view of the plot (soil quality, erosion; "qualitative and dodgy"). | 2026-12-19 |
| D4 | Purpose of D3: check whether 0N and >0N plots in the same places are comparable in management and soil perception, before and after entropy balancing and PSM. | 2026-12-19 |
| D5 | Matching rule between sources: within 20 km. | 2026-12-19 |
| D6 | Descriptive figure: option C (map + dumbbells) in the paper; option B (one panel per source vs nearby IHS) in the personal report. Fig. 3 and Fig. 8 as sketched on 2026-12-19. | 2026-12-19 |
| D7 | Fig. 7b in four panels: North, Central, South, Malawi. | 2026-12-19 |
| D8 | RHoMIS and the IFPRI survey (CAROB) are not shown as categories in the figures (few plots; yields not from crop cuts). They appear only in tables, at region level, with the caption pointing to the map for how far they overlap with the crop-cut sources. | 2026-12-19 |
| D9 | Table 1 (national, by source) stays in the main text for now, with median N rate, yield and PFP-N, each with its 95% CI; the owner decides later whether to keep it. Expanded and regional versions go to the Supplement and the personal report. | 2026-12-19 |

| D10 | **Reverses D1.** Main sample L4 = option D: unshelled ox-cart harvests stay in L4, converted at a fixed 200 kg of grain per cart in every region (config value, not estimated per run). Dropping unshelled ox-cart harvests (B) becomes part of L5, the strict rung. A (World Bank factors) stays a check. | 2026-12-19 |
| D11 | Seed rate and weeding enter the trend models as well as the comparability check: log seed rate in the tier-1 controls (all waves); number of weedings and weeks to the end of the first weeding in the tier-2 controls (2013 onward). | 2026-12-19 |
| D12 | Plots with no usable seed rate are dropped from the controlled models, not filled in ("drop missing seed rates instead of fabricating data"). | 2026-12-19 |

Recorded facts behind D1, D8 and D10 (checked 2026-12-17/19):
- The World Bank factor for an unshelled ox-cart is 682 kg in Central (collected in 2016 and 2019)
  and 388.44 kg in North and South (2016 only; exactly 0.83 x the shelled cart of 468 kg, so
  probably calculated, not weighed). The 90 kg bag unshelled factor is also exactly 0.83 x shelled.
- RHoMIS yield is farmer-reported (`yield_source = farmer_report`). The IFPRI survey's yield method
  is not recorded in CAROB; it is a household survey, so most likely recall (unverified).

## 4. The five pieces

### 4.1 Main sample L4 = D (200 kg of grain per ox-cart), with B in L5 and A and the shelling grid as checks

What changes
- `02_build_sample.R`: unshelled ox-cart harvests in L4 are converted at 200 kg of grain per cart
  in every region (owner D10), in place of World Bank factor x shelling ratio. L4 keeps the same
  plots as now. L5 drops unshelled ox-cart harvests (B), on top of its current flags.
- `params/config.yml`: `oxcart_grain_kg_per_cart: 200` and a `main_sample_oxcart` key
  (`fixed_grain` = D, main; `wb_factor` = A; `drop` = B), so the main option can be switched by one line.
- Evidence for 200 kg, written as a table (not used to set the value): the grain per cart implied by
  same-EA-and-wave neighbours per region (log yield on an ox-cart indicator, log area, log N rate,
  hybrid, manure, EA x wave fixed effects; implied grain = current grain per cart / exp(coefficient)).
  On 2026-12-17 this gave about 211 (Central), 190 (North), 240 (South).
- Shelling grid: 0.45, 0.50, ..., 1.00 (config). Under D it applies to the unshelled plots reported
  in units other than ox-carts (bags, other units); the ox-cart value is already grain. Under A it
  applies to all unshelled plots.
- The robustness ladder (Fig. 6) and its tables: L4 = D (main); A as a check; B in the L5 rung;
  the shelling grid; a check with 150 and 250 kg per cart (the range of the neighbour estimates).
- All downstream steps rerun (`run_all` from 02): trends, controlled models, AE, variance,
  weather re-test, response curves, figures, supplement, text numbers.
- A decision-log entry for D1-D2 in `decisions/` (new dated file; the 2026-12-15 note on option A is
  kept, not edited).

Check before done: the national and regional trends under D (200 kg) match those computed on
2026-12-17 (Malawi +0.23%/yr, 95% CI -0.32 to +0.77; North +1.37; South -2.13), and under B
(+0.44, -0.16 to +1.05), or the difference is explained.

### 4.2 New plot covariates and the comparability check

Extraction (`01c_survey_covariates.R`, same keys and join checks as now; all ten sources, IHS and IHPS):

| Variable | Question | Waves | Rule |
|---|---|---|---|
| `seed_kg_ha` | ag_g04a/b, maize rows | all | kilogram as is; gram / 1000; "N kg bag" x N; "other (specify)" and unknown units = NA (dropped, counted per wave in the log). Rate = plot sum / plot area. |
| `weedings` | ag_d39_1 | 2013-2024 | count; 2010 = NA (not asked) |
| `weeks_first_weeding` | ag_d39_2 | 2013-2024 | weeks after planting to the end of the first weeding; 2010 = NA |
| `soil_quality` | ag_d22 | 2010-2019 | good / fair / poor; 2024 = NA (not asked) |
| `soil_type` | ag_d21 | 2010-2019 | sandy / loam / clay / other; 2024 = NA |
| `erosion` | ag_d23 | all | none / low / high (labels per wave mapped to these three) |
| `slope` | ag_d26 | all | flat / slight / moderate / steep |
| `wetland` | ag_d27 | all except 2016-2019 if absent | yes / no (builder checks each wave's file) |

Seed-rate plausibility (proposal, for the owner's decision card): rates outside 5-100 kg/ha are
flagged, not changed; a decision card in `decisions/` lists the counts per wave and the options
(keep / set NA / cap). On 2026-12-17, 2.4-7.3% of plots were above 100 kg/ha and the 2010 IHPS
file had very small values (5th percentile 0.0145 kg/ha), probably grams recorded as kilograms.

Use in models (owner D11)
- `seed_kg_ha` (log) joins the tier-1 controls (all waves).
- `weedings` and `weeks_first_weeding` join the tier-2 controls (2013 onwards, like residue and tillage).
- Plots with no usable seed rate are dropped from the controlled models (owner D12); no value is
  filled in. The number dropped per wave is logged and given in the Methods, and the
  uncontrolled trend is also shown on the same reduced sample so the two can be compared.
- Soil perception is used only in the comparability check, not as a trend control (it is subjective
  and not asked in 2024).

Comparability check (new step after AE estimation)
- Groups: 0N plots vs >0N plots, cross-section, main sample, in the same places: same EA and wave
  (2010-2019) or same district and wave (2024).
- For every covariate above plus the current balance set (plot area, manure, intercrop share,
  district, wave, female head, household size): standardized mean difference
  (a) raw, (b) within EA (EA x wave fixed-effect regression of the covariate on the >0N indicator),
  (c) after PSM, (d) after entropy balancing, both as currently fitted (the new variables are
  diagnostics, not balancing variables).
- A second AE run that also balances on seed rate, weedings and soil perception, as a check
  (2013-2019 for the full set).
- Outputs: a balance table (Supplement), a love plot (Supplement figure), two sentences in the
  Results and Methods. Reading rule stated in advance: |SMD| < 0.1 = similar; 0.1-0.25 = some
  difference; > 0.25 = farmers choose or manage fertilized plots differently.

### 4.3 Fig. 8 on a time axis

- x axis: harvest year 1993-2024. y axis: AE-N (kg grain per kg N).
- Survey estimates (regression, PSM, entropy balancing, Burke-type): one line per method across the
  five waves, joined, each with a 95% CI band (not error bars). Colour and line type per method.
- On-farm and on-station trials: median AE per harvest year, joined by a line in the source colour,
  with a 95% CI band of the median (bootstrap over trials). A year is drawn only with at least 10
  trials; otherwise years are pooled into 3-year bins (rule in config). Undated trials are left out
  of this figure; their number is in the caption.
- If the six series overlap too much to read, split into four small panels (one per survey method)
  with the two trial bands repeated in each. The builder renders both and keeps the readable one.

### 4.4 Descriptive figures and tables

Source groups used in the figures: national survey (IHS cross-section; IHPS only where stated),
crop cuts (EiA 2023), on-farm trials (CAROB), on-station trials (CAROB). RHoMIS and IFPRI only in tables (D8).
"Nearby IHS" = IHS plots within 20 km of at least one site of the source (EA coordinates,
2010-2019; 2024 has district locations only and is excluded from matching, stated in every caption).

**New Fig. 1 (option C)** - replaces the current Fig. 1 (survey map).
- a, map: IHS EAs (small dots; 2024 as open circles at district locations), EiA, on-farm and
  on-station sites; shape = source, colour = harvest year (one continuous scale, grey = year
  unknown); region borders; scale bar; legend once.
- b, dumbbells: rows = EiA, on-farm, on-station; columns = N rate, yield, PFP-N; each row joins the
  source median (95% CI) to the nearby-IHS median (95% CI). National pooling.

**Table 1** (main text, D9): rows = IHS cross-section, IHPS panel, RHoMIS, IFPRI survey, EiA crop
cuts, on-farm trials, on-station trials; columns = period, plots, sites (and, for trials, trials
with a zero-N control), median N rate, median yield, median PFP-N, each with a 95% CI
(cluster bootstrap: EA for surveys, site for crop cuts, trial for trials). Supplement: the same by
region, plus a "nearby IHS" row under each non-IHS source; RHoMIS and IFPRI at region level with
the caption pointing to the map.

**Fig. 3** (redrawn): rows = N rate, yield, PFP-N; columns = Malawi, North, Central, South;
x = harvest year (1993-2024); series = IHS all (points + 95% CI at the five waves), IHS near the
crop-cut and trial sites (open points + CI), on-farm and on-station trials (yearly medians joined
by a line with a band, same 10-trial rule as Fig. 8), EiA (one point, 2023). IHPS in the Malawi
column only, as now. Statistic: geometric mean with 95% CI for every source (survey-weighted for
IHS; bootstrap by trial or site for the others) - proposal, see section 6.

**Fig. 7b** (redrawn, D7): four panels (North, Central, South, Malawi); PFP-N against N rate, both
axes linear; IHS all plots in the region (solid line, IQR band); for each crop-cut or trial source
present in the region: IHS within 20 km of that source's sites (dashed line in that source's
colour, IQR band) and the source itself (points and IQR bars at the tested rates, as now). No
scatter. North has on-farm trials only; South has no crop cuts; the caption says so.

**Personal report**: option B (one panel per source: the source's PFP-N vs N-rate line against
nearby IHS) for each region; Table 1 by region; Fig. 7b by region.

Counts behind the design (sketch, 2026-12-19, approximate: maize plots with N 10-300 kg/ha from the
compiled file, not yet the exact main sample): IHS plots within 20 km of on-farm sites, Central
2,009, South 1,339, North 219; of EiA sites 492 (Central only); of on-station sites 128 (Central)
and 196 (South). About 3,850 of 6,100 IHS plots (2010-2019) lie within 20 km of some site.
The 3,543 on-farm "plots" in Table 1 are experimental plots (replicate x treatment), from 16 data
sets and fewer than 200 locations; the sketch counted 3,920 with other filters - to reconcile.

### 4.5 2050 rainfall scenarios

- The pipeline exists (`01g_rain_2050.R`, `03f_response_curves.R`, `04e_figures_response_curves.R`):
  CHC-CMIP6 daily rainfall change factors for 2050 under SSP2-4.5, applied to the CHIRPS
  January-March rainfall of each survey season; El Nino = seasons ending 2016 and 2024
  (`rain2050: el_nino`); curves of yield and PFP-N against N rate with and without El Nino seasons.
- It still runs on a placeholder (`rain2050: use_placeholder: true`): 2050 = today's rainfall,
  because the server could not be reached on 2026-12-14. Claude cannot test the server from this
  PC (the web call was refused).
- To unblock: the owner opens the folder link in a browser; if a file downloads, set
  `use_placeholder: false` and run steps 01g, 03f, 04e (first run reads 91 files, 5-15 min).
- Limitation to state in the paper: the change factors shift mean rainfall; they do not change how
  often El Nino seasons occur. "With El Nino" means 2050 rainfall applied to the 2016 and 2024
  seasons.

## 5. Approaches considered

For the descriptive figure (decided, D6):
- A (owner's first layout): map, table, three regional curves, national curve. Compares national
  surveys with trials across different places.
- B: one panel per source, each against nearby IHS. Clear per source, but many panels.
- C (chosen for the paper): map plus dumbbells of N rate, yield and PFP-N, source vs nearby IHS.
  One panel answers whether the gap sits in N rate or in yield. B goes to the personal report.

For L4 (decided, D1):
- A: World Bank factors (previous main). Central ox-cart plots report about 2.5 times their neighbours.
- B (first chosen, D1; moved to L5 by D10): drop unshelled ox-cart harvests. Needs no factor, but
  drops plots unevenly over waves (44% of Central plots in 2010, 3% in 2024).
- C: North/South factor for Central. Dropped: the North/South value looks calculated, not weighed.
- D (chosen, D10): a fixed 200 kg of grain per cart in every region. Keeps every plot; the value
  sits inside the range implied by same-EA neighbours (190-240 kg). Its weakness: the neighbour
  estimates assume cart users do not truly farm better, so a check at 150 and 250 kg is reported.

## 6. Left to the builder (marked as Claude's calls)

- Script layout: new steps get their own numbers (e.g. `03l_comparability.R`, `04j_...`),
  registered in `run_all.R`; existing scripts edited in place; outputs to `tables/`, `figures/`,
  `supplement/`, each figure with its data (.csv, .gpkg).
- Colours: one fixed colour per source across all figures (IHS blue, EiA orange, on-farm teal,
  on-station yellow); line types as a second cue.
- Fig. 3 statistic (proposal): geometric mean for all sources, so the IHS series stays as now.
  If the owner prefers medians, switch in config.
- Bootstrap details (replicates from config `revision: bootstrap_B`, cluster definitions above).
- The 10-trial and 3-year pooling rule (config).
- Whether Fig. 8 is one panel or four small ones (render both, keep the readable one, say which).

Settled after the builder check (Claude's calls, 2026-12-19; the owner can overturn any of them):
- **Which observations enter Table 1, Fig. 1b, Fig. 3 and Fig. 7b.** Every source uses the same
  N window as the IHS main sample (`n_window_kg_ha`, 10-300 kg N/ha), one value per plot
  (experimental plot for trials, crop-cut plot for EiA). 0-N plots are used only for AE (Fig. 8,
  comparability check). The geometric mean is therefore always defined. Table 1 also gives the
  number of sites and, for trials, of trials with a zero-N control.
- **Time in the 20 km matching.** Space only, as decided (D5). Captions state the years of each
  side (nearby IHS 2010-2019; trial years per source). A check limited to trials from 2010 on goes
  to the Supplement.
- **"IHS near ..." series in Fig. 3.** One series per source, dashed, in that source's colour, as in
  Fig. 7b (same rule in both figures).
- **Ladder rungs (Fig. 6), after owner D10.** L4 = D. S8 ("unshelled ox-cart dropped") stays as a
  check and is also part of L5. S6 ("all unshelled dropped") is kept. A enters as a check.
- **2024 in the comparability check.** Main balance table: 2010-2019 within EA. 2024 (within
  district only) in a separate column, flagged as coarser.
- **Files that receive text changes.** New dated copies (`drafts/2026-12-<dd>_<hh>h.NF_analysis_PFPN_Malawi.docx`
  and `_SI`) built from the latest owner-edited version found at build time, with tracked
  changes; the owner's files are never overwritten. The personal report goes to a new dated file
  in `reports/src/`, built from the latest personal report.

## 7. Order of work

1. 4.2 extraction (`01c`) and the seed-rate decision card for the owner (seed rate now enters the
   trend models, D11, so it must exist before the rerun).
2. 4.1 L4 = D and L5 with B, then rerun from 02 (trends, controlled models with the new
   covariates, AE, ladder, figures). Then the comparability check (rest of 4.2).
3. 4.3 Fig. 8.
4. 4.4 descriptive set (Table 1, Fig. 1, Fig. 3, Fig. 7b, Supplement, personal report).
5. 4.5 when the server is reachable.

Pieces 3 and 4 touch different scripts and can run in parallel once 1 is done.
Text and numbers (`06_text_numbers.R`, manuscript Markdown, docx build) are updated at the end
of each piece; the owner edits the Word files by hand, so changes go in with tracked changes.

## 8. Done means

- `run_all` from 02 finishes on the real data with no new rows in `logs/errors.csv` other than
  the expected, explained ones (2010 weeding, 2024 soil questions, placeholder if still on).
- Every figure opened and checked: all regions, all waves, all sources present where the data allow.
- Trend numbers under D (main), A, B, 150 and 250 kg per cart, and the shelling grid reported in one table.
- Balance table and love plot written; AE with and without the new balancing variables.
- Captions say what is excluded (2024 from matching, undated trials, RHoMIS/IFPRI from figures).
