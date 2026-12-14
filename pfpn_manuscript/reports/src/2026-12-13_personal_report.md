% style: elsevier
% title: Personal report
% wordcount:

**Personal working report, not for circulation. 13 December 2026.**

# PFP-N of maize in Malawi, 2010–2024: everything behind the revision of 13 December 2026

D-G J M Hougni (with Claude Code as coding assistant)

This report is for my own understanding. It gathers every result of the revision round that followed my comments of 10 December on the Nature Food draft, including the tests that will not appear in the paper or in the CGSpace report. Section 1 says what changed and why. Sections 2–8 go through each block of analysis. Annex A holds every result table produced by the pipeline (all files in `pfpn_manuscript/tables/`), and Annex B every figure and map (all PNG files in `pfpn_manuscript/figures/`, including supplementary and check figures).

# 1. What was done in this round

My 37 comments on `drafts/2026-12-10_12h.NF_analysis_PFPN_Malawi.docx` asked for four kinds of work:

1. **More analysis.** Re-test the weather, with rainfall distribution within the season (dekadal CV) and an aridity index, and try a spatial random forest with SHAP values. Restrict the agronomic-efficiency comparisons in space and match on soil. Bootstrap the medians. Check double counting between panel and cross-sections. Look at yields of unfertilized plots, PFP-N against N rate, and trial AE in El Niño seasons. Mask the local-trend map with MapSPAM maize area.
2. **Literature.** Context on subsidies, prices, soil effects and climate; the value and limits of LSMS-ISA; what Burke et al. 2022 actually plotted; the source of the Serenje data.
3. **Writing.** Restructure the introduction, use academic language, renumber figures in citation order, and add a Supplementary Information file.
4. **New products.** A CGSpace report (IMRaD, different structure and wording) and this report.

New scripts written in this round (all in `pfpn_manuscript/scripts/`):

| Script | What it does |
|---|---|
| `00_get_chirps_dekadal.R` | Downloads 240 CHIRPS v2 dekadal rainfall rasters for Africa (Dec–Mar, 2006–2025) from the Climate Hazards Center |
| `00_get_soilgrids_mwi.R` | Reads SoilGrids 2.0 SOC, clay and pH (0–5 cm) for Malawi over the web and writes local rasters |
| `01f_weather_extra.R` | Computes dekadal rain CV, dry dekads and the aridity index for each plot |
| `03d_weather_retest.R` | The weather re-test (W0–W5): 18 indices alone and in pairs, two model designs, sdmTMB, random forest + SHAP |
| `03e_revision_checks.R` | Checks R1–R7: bootstrap medians, panel overlap, N = 0 plots, PFP-N by N rate, trial AE by season, spatial AE with soil, MapSPAM mask |
| `04c_figures_revision.R` | Supplementary figures SR1–SR4 for those checks |
| `09_report_annex.py` | Builds this report with all tables and figures in annexes |

Changed scripts: `04_figures.R` and `04b_figures_controlled.R` (figures renumbered in citation order; Fig. 7a now shows our AE next to the published series; Fig. 7b redrawn as PFP-N against N rate; Fig. 4a masked); `05_supplement.R` (workbook sheets follow the manuscript numbering); `08_build_docx.py` (automatic numbering of supplementary items in citation order; dated outputs never overwritten).

# 2. Glossary

| Term or prefix | Meaning |
|---|---|
| PFP-N | Partial factor productivity of N: kg of maize harvested ÷ kg of N applied on the plot. Mixes what the field gives without N and what N adds. |
| AE, AE-N | Agronomic efficiency of N: extra kg of maize per kg of N compared with no N. In surveys: fertilized vs similar unfertilized plots; in trials: treatment vs zero-N control. |
| Geometric mean | The mean on the log scale, back-transformed. Used because PFP-N is skewed; it is close to the median but has a smooth confidence interval. |
| Cross-sections (CS) | The IHS surveys: a new sample of households in each round. |
| Panel | The IHPS: the same households (and households split from them) revisited in each round. |
| Round, wave | One survey year, named by the end year of the rainy season (2010 = 2009/10). |
| EA | Enumeration area, the survey's cluster of about 15–20 households (a village or part of one). |
| L1–L5 | Rungs of the robustness ladder (Section 6). L4 is the main sample. |
| S1–S8 | Sensitivity checks on L4 (GPS only, planted share, etc.; Section 6). |
| Round effects (round FE) | A separate level for each survey year in the model. They absorb anything common to all plots in a year, including a national drought. |
| Linear time | A straight-line trend instead of round effects, so that weather can explain why a whole year is above or below the line. |
| District FE | A separate level for each district; absorbs lasting differences between districts. |
| Spatial random field | A smooth surface over the map, estimated with the model, that plays the same role as district FE but lets nearby places share information. |
| sdmTMB | The R package we use for spatial models (the reference for inference). |
| fixest / feols | The R package and function for regressions with fixed effects and clustered standard errors. |
| SPI | Standardised Precipitation Index: rainfall of a period expressed as a standard score against 1991–2020. |
| SPEI | Same, for rainfall minus evaporative demand (climatic water balance). |
| Rain anomaly | Rainfall of the period minus its 1991–2020 mean. |
| Dekadal rain CV (`dekcv_`) | Coefficient of variation of 10-day rainfall totals in the period; high when rain comes in bursts with dry gaps. |
| Dry dekads (`drydek_`) | Number of 10-day periods with less than 20 mm. |
| Aridity index (`ai_`) | Rainfall ÷ reference evapotranspiration over the period; higher = wetter. |
| Window suffixes | `_JF` Jan–Feb, `_JFM` Jan–Mar, `_DJFM` Dec–Mar, `_DJFMA` Dec–Apr, `_NDJFMA` Nov–Apr. |
| `z_`, `q_` prefixes | Standardized index (z-score) and its square, used in the weather models. |
| GDD (`gdd_100`) | Growing degree days between planting and harvest, divided by 100. |
| Tier 1 covariates | SPEI Jan–Mar and its square, GDD, organic fertilizer, planting month, improved seed. |
| Tier 2 covariates | Tier 1 plus crop left in the field, previous cultivation, burning, residue removal and tillage (2013, 2019, 2024 only). |
| LOSO, LORO | Leave one season (round) out: fit on four rounds, predict the fifth. |
| Spatial-block CV | Cross-validation where whole groups of nearby locations are left out together, so the model cannot cheat by using neighbours. |
| Random forest | A machine-learning model made of many decision trees; finds non-linear patterns and interactions without a formula. Good for prediction, weak for inference. |
| SHAP | A way to split each prediction of a model into contributions of each variable. Mean \|SHAP\| measures a variable's importance. |
| PSM | Propensity-score matching: pair each fertilized plot with an unfertilized one that had the same estimated chance of being fertilized. |
| Entropy balancing | Reweight unfertilized plots so that their covariate means equal those of fertilized plots. |
| SMD | Standardized mean difference, the balance check after matching (below 0.1 is good). |
| Bootstrap | Resample EAs with replacement 1,000 times and recompute the statistic to get its confidence interval. |
| MapSPAM | Global maps of crop harvested area; used to mask map cells with little maize. |
| `R1`–`R7`, `W0`–`W5`, `C0`–`C6`, `H1`–`H5`, `S_` (table prefixes) | Result tables of 03e (revision checks), 03d (weather re-test), 03c (controlled trend), 03 (main hypotheses) and supplementary scripts. |

# 3. Data and sample

The main sample (L4) has 15,185 plot records: 11,622 in the cross-sections and 3,563 in the panel. My comment 77 was right: in 2013 the IHS cross-section is the panel round, and 633 L4 plots of 519 households are the same records in both. In 2010 the IHS3 records of the 1,219 panel households have no N at all (1,726 records), so they never reach L4; 2016, 2019 and 2024 have no overlap. I decided to report **14,552 unique plots**. Models are unaffected (cross-section and panel models are estimated separately). Table A-R2_cs_panel_overlap.

Medians (Table A-R1_medians_bootstrap): PFP-N median 21.74, but its bootstrap CI collapses onto that value because 5.3% of plots sit exactly at 21.74 = 500 kg ÷ 23 kg N (ten 50 kg bags of maize and one bag of urea-equivalent N). That is why I report the geometric mean: 20.02 (19.54–20.53) on 15,185 plots and 19.85 (19.36–20.39) on the 14,552 unique plots. Median yield 1,236 kg/ha (1,236–1,286); median N rate 60.5 kg/ha (58.4–61.8).

Duplicate harvest lines (decision D1, comment 116): 17 of 15,185 plots (0.1%), almost all 2010, had two or three maize harvest lines for the same plot, usually in the same unit. They were added up.

# 4. The trend and the controls

## 4.1 Models

Simple survey-weighted trend (cross-sections):

log PFP-N~i~ = α + β·t~i~ + ε~i~, with t = year − 2010

`fixest::feols(log_pfp ~ year_t, data = cs, weights = ~w_cs, cluster = ~ea_w)`

Panel, household fixed effects (each household compared with itself):

log PFP-N~it~ = α~h(i)~ + β·t + ε~it~

`fixest::feols(log_pfp ~ year_t | hh_lineage, data = panel, weights = ~w_panel, cluster = ~hh_lineage)`

Controlled spatial model (Model 1):

log PFP-N~i~ = β~round~ + γ~1~ SPEI + γ~2~ SPEI^^2^^ + γ~3~ GDD + γ~4~ OM + δ~planting month~ + γ~5~ improved + ω(s~i~) + ε~i~

`sdmTMB::sdmTMB(log_pfp ~ 0 + factor(wave) + spei + I(spei^2) + gdd_100 + OM_used + plant_period + improved, data = d, mesh = sdmTMB::make_mesh(d, c("X","Y"), cutoff = 10), spatial = "on", weights = d$w)`

Covariates: SPEI Jan–Mar is read from a raster (0.1° grid, CHIRPS + TerraClimate), at the EA location or the district mean of EA cells; GDD is computed from TerraClimate temperature between the plot's own planting and harvest months; OM (organic fertilizer used, 0/1), planting month and improved seed (hybrid or OPV, not recycled) are plot-level survey answers. The spatial field ω is located at the district mean of EA coordinates in every round, because 2024 has district locations only.

Model 2 (map only) replaces round effects with continuous time and lets the time slope vary in space (`spatial_varying = ~ year_t`).

## 4.2 Results

- Cross-sections, uncontrolled: −1.67%/yr (−2.29 to −1.05), significant.
- Model 1 with tier 1 covariates: −2.16%/yr (−2.53 to −1.78); change 2010–2024 −29% (−33 to −24). Same plots without covariates: −2.06% (−2.39 to −1.73). So **the controls do not reduce the decline** (comment 49).
- Yield −2.23%/yr (−2.61 to −1.86) and N rate −0.08% (−0.38 to +0.22): the fall is in yield.
- Covariates (comment 82, all significant except seed): organic fertilizer +16.6% (11.9–21.7); planting in November −11.9%, December −13.5%, January −16.8%, February or later −34%, vs before November; improved seed not significant.
- Panel, weighted: −0.94%/yr (−2.20 to +0.33), p = 0.146, **not significant** (comment 50); unweighted −1.78% (−2.74 to −0.81). On 2,772 panel plots with complete covariates: −1.27% uncontrolled, −0.48% controlled, neither significant.
- Panel N rate with household FE, weighted: −1.2%/yr (−2.11 to −0.28), p = 0.011, **significant** (comment 93).
- Variance of log PFP-N: plots 55%, households 25%, EAs 11%, districts 7%, rounds 1.3%.

Estimator vs robustness check (comment 76): an **estimator** is the method that turns data into a number (OLS with survey weights, fixed effects, the spatial model). A **robustness check** keeps the method and changes one choice (data, sample, covariate, index) to see whether the number holds. Fig. 4b shows both: the top rows are estimators, the bottom rows checks.

# 5. Weather re-test (my comments 24, 55, 76)

## 5.1 Why weather looked "not significant" before

With round effects in the model, everything common to a year, including a national El Niño drought, is absorbed by the round effect. The weather coefficient can then only use differences between places within the same year. A drought that hits the whole country shows up in the round effect, not in the SPEI coefficient. That is why 2016 and 2024 are low while SPEI was not significant. To let weather explain the bad years, the round effects must be replaced by a smooth time trend.

## 5.2 What was run

Indices (18): SPI, SPEI and rain anomaly for Jan–Feb, Jan–Mar, Dec–Apr; rainfall total for the same windows; dekadal rain CV and dry dekads for Jan–Mar and Dec–Mar; aridity index for Jan–Mar and Nov–Apr. Round means: Table A-W0_index_round_means and A-S_weather_extra_by_round. All plots got values (0% missing).

| Block | Model | R line |
|---|---|---|
| W1 | Prediction of a left-out round | `feols(log_y ~ z_v + q_v \| adm2)` fitted on 4 rounds, RMSE on the 5th |
| W2 | Round FE | `feols(log_pfp ~ z_v + q_v + gdd_100 + OM_used + plant_period + improved \| wave + adm2, weights = ~w, cluster = ~ea_w)` |
| W3 | Linear time | `feols(log_pfp ~ year_t + z_v + q_v + gdd_100 + OM_used + plant_period + improved \| adm2, ...)`; plus all 153 pairs of indices |
| W4 | Spatial model | Model 1 with the index replaced, with round effects or with `year_t` |
| W5 | Random forest | `ranger::ranger(x = d[, c("X","Y","wave", indices, "gdd_100","OM_used","plant_period","improved")], y = d$log_pfp, num.trees = 500, min.node.size = 20)`; SHAP with `treeshap` |

Here z_v is the standardized index (read from the rasters at each plot's location) and q_v its square. Effects are reported for moving from the 10th to the 90th percentile of the index.

## 5.3 Results

- **W1 (prediction):** the best index gains less than 1% in RMSE over no weather (PFP-N: dekadal CV Dec–Mar, 0.84%; yield: aridity Nov–Apr, 0.97%). Weather barely helps to predict a year that was left out. Table A-W1_loso_all_indices.
- **W2 (round FE):** only dekadal rain CV Dec–Mar is significant: −16.5% PFP-N (−24 to −8.2) from the 10th to the 90th percentile, joint p < 0.001. SPEI Jan–Mar: +0.3% (−9.3 to +11). Rainfall totals had significant joint tests but effect CIs crossing zero. Table A-W2_index_round_fe.
- **W3 (linear time):** trend without weather −2.38%/yr (−2.97 to −1.79). Significant indices: SPEI Dec–Apr +13.9% (trend −2.05), aridity Jan–Mar +13% (trend −2.15), aridity Nov–Apr +13.8% (trend −2.10), dekadal CV Dec–Mar −14.9% (trend −1.77, CI −2.37 to −1.18), SPEI Jan–Mar +10.3% (CI 0.9 to 20.5; joint p 0.099). Table A-W3_index_linear_time.
- **Round residuals:** relative to the linear trend, 2016 is 11% below and 2024 about 3% above. Single indices bring 2016 to −7 to −9%; the best pairs (SPI + SPEI Dec–Apr) to −4%. 2024 is never far from the line. The trend stays between −1.8 and −2.1%/yr in all pairs. Tables A-W3_round_residuals and A-W3_pairs.
- **W4 (sdmTMB):** with round effects, SPEI and aridity linear terms are not significant (the quadratic term of aridity is); with linear time, they are significant and the trend is −2.1 to −2.15%/yr. Table A-W4_sdmtmb_weather.
- **W5 (random forest):** out-of-sample R² is only about 0.05 with spatial blocks and about 0 when a whole year is left out; removing the weather indices does not lower it (it even helps for a left-out year, a sign of overfitting). SHAP: location (northing, easting) is the most important, then year and dekadal rain CV for PFP-N; for yield, location, improved seed, year and aridity. Weather SHAP is −9.4% in 2016 and −6.8% in 2024, larger than the year SHAP (−3.0% and −3.3%), so the forest gives the drought dips mostly to weather; but the year SHAP still goes from +5.7% (2010) to −3.3% (2024). This agrees with the regressions: weather explains the dips, not all of the slope. Remember the forest is a prediction tool with low accuracy here; sdmTMB stays the reference for inference. Tables A-W5_rf_cv, A-W5_rf_shap_importance, A-W5_rf_shap_year; figure SR4.

So: weather explains part of the 2016 dip, mostly through seasonal water balance and the unevenness of rain, but not the downward slope. A "climate-smart subsidy" message can rest on the within-season unevenness effect and on the low PFP-N of drought years, but not on weather explaining the trend.

# 6. Robustness ladder and conversion choices (comments 51, 94, 95)

The ladder is cumulative and follows the order in which decisions are applied to the raw data:

| Rung | Adds | All plots | CS plots | Panel plots (weighted) | CS trend %/yr |
|---|---|---|---|---|---|
| L1 | Harvest converted only where the unit label states a weight; any maize plot | 35,302 | 27,423 | 7,334 | +1.09 (0.53–1.65) |
| L2 | + World Bank factors for other units | 41,145 | 32,052 | 8,531 | −0.51 (ns) |
| L3 | + area rules, yield cap, N window 10–300 | 38,447 | 30,008 | 7,932 | −1.14 |
| L4 | + sole maize only (main) | 15,185 | 11,622 | 3,341 | −1.67 |
| L5 | + no flagged plots, no unshelled, no robust outliers | 12,229 | 9,391 | 2,637 | +0.80 (0.24–1.36) |

L2 has more plots than L1 because the World Bank factors make more units convertible.

Shelling ratio: rebuilding from raw data for each ratio 0.45–1.0 moves the CS trend from −0.56%/yr (ns) to −2.30%/yr. Dropping unshelled ox-cart harvests: +0.45%/yr (ns) in CS, +0.84% (ns) in the panel. Survey-implied grain per kg cob weight: 0.91 for 50 kg bags vs 0.34 for ox-carts. Tables A-S_shelling_sensitivity, A-S_unshelled_implied_ratio, A-ladder_trend_verdicts.

Serenje (comment 96): there is no publication. The data are `MAIZE COBS SAMPLES (1).xlsx` (372 dehusked ears, season 2023/24), received 2025-03-31 through the Mazvita/Hambulo folder. I must ask the data owner for the project name and permission; the manuscript says "unpublished data".

# 7. Sources and the published series (comments 97–100)

**What Burke et al. 2022 plotted.** The literature check (full text of Burke et al. 2022 and Snapp et al. 2014) found that the caption says "average product of N", but the plotted values are estimated increments (extra grain per extra kg N from regressions), several rebuilt by Burke et al. from fertilizer coefficients with an assumed N content. So they are AE-like, not PFP-N. Fig. 7a now shows both our PFP-N and our AE. Our AE (8.1–10.8) sits near the 2002–2010 published values and does not fall.

**PFP-N against N rate (comment 99).** Table A-R4_pfp_by_n_rate. At 60–90 kg N/ha: IHS 18.6, crop cuts 42.2; on-farm trials 56.3 at 69 kg N/ha, 26 at 100 kg N/ha (IHS about 15). Crop-cut bins below 10 kg N are unstable and not drawn. Trials are shown as points at their tested rates.

**Leave-one-out slope:** −0.37 (without Burke 2020, the crop-cut study) to −0.74 (without Wiyo and Feyen).

# 8. Agronomic efficiency (comments 101–103, 108)

Main AE model (cross-sections, no survey weights):

yield~i~ = β·N rate~i~ + γ~1~ log area + γ~2~ OM + γ~3~ hybrid + α~round~ + α~region~ + ε~i~

`fixest::feols(yield ~ N_rate0 + log_area + OM_used + hybrid | wave + region, data = ae_d, cluster = ~ea_w)`

N_rate0 is 0 for unfertilized plots. 11,622 fertilized + 4,991 unfertilized plots. AE: 8.1 (2010) → 10.8 (2024) unadjusted; 8.9 → 11.3 matched; 8.2 → 11.1 entropy balancing.

**Spatial designs with soil (R6).** Matching restricted to the same region, district or 0.1° cell, or within 50 or 100 km; soil SOC, clay, pH (SoilGrids, rasters at 0–5 cm read at EA locations) added to the propensity score. Custom nearest-neighbour matching with replacement, caliper 0.2 sd of the logit. Distance designs exclude 2024 (no EA coordinates).

| Design | 2010 | Last round | Pooled |
|---|---|---|---|
| Region | 8.5 | 11.1 (2024) | 9.8 |
| District | 8.7 | 11.2 (2024) | 9.8 |
| 0.1° cell | 7.1 | 11.7 (2019) | 8.8 |
| Within 50 km | 8.9 | 10.5 (2019) | 9.3 |
| Within 100 km | 9.2 | 10.5 (2019) | 9.3 |

2016 (El Niño) is not lower than 2013 (9.4 vs 9.5 under regional matching). Tables A-R6_ae_spatial_soil and A-R6_ae_balance.

**Unfertilized plots (R3).** Median yield of N = 0 plots is about half that of fertilized plots in every round (2010: 815 vs 1,404 kg/ha; 2016: 603 vs 1,102; 2024: 562 vs 1,191). Organic fertilizer is used more on N = 0 plots (2024: 45% vs 31%). About 60–70% of both groups report harvests that are exact multiples of 50 kg. Table A-R3_unfertilised_plots; figure SR1.

**Trial AE by season (R5).** 242 trial-seasons with a zero-N control. 2016 on-farm: median 28.5 (25 trials); 2010 on-farm: 6.7 (26 trials); 2020 on-farm: 50.1 (59 trials); 104 on-farm trials have no season. The "El Niño vs other" contrast (28.5 vs 43.7) is driven by which trials were run in which year, not by drought. Table A-R5_trial_ae_by_season.

# 9. Maps

Fig. 1 (EA map), Fig. 4a (local trend, now masked to MapSPAM maize: cells with ≥ 1% maize area, mean of 2010, 2017 and 2020; 3,161 of 3,909 map cells kept; 2,734 of 3,394 raster cells of the mask itself) and FigS7 (GAM surface) are in Annex B. No 2014 MapSPAM release was on disk, so 2010 replaced it.

# 10. Register of every analysis run

How to read it. Each row is one model fit. "Changed vs row above" says exactly what differs from the previous row, so a robustness check can be read as one change against its reference. Result = trend in % per year with 95% CI, unless stated; "decline" or "increase" = the CI excludes zero, "ns" = not significant (CI includes zero). CS = cross-sections; t = year − 2010; w = survey weights; FE = fixed effects; cl = clustered standard errors. Tier 1 x = SPEI Jan–Mar + SPEI² + GDD + organic fertilizer (OM) + planting month + improved seed. Tier 2 x = tier 1 + crop left in field + previous cultivation + burning + residue removed + tillage. Unless stated, the sample is L4 (sole maize, N 10–300 kg/ha, area and yield rules, shelling ratio 0.75), all yields above 12,000 kg/ha set to missing, plot areas above 200 ha set to missing.

## 10.1 Uncontrolled trend: robustness ladder and sensitivity checks (script 03, 03b; Table A-ladder_trend_verdicts)

Model for all rows: `feols(log_pfp ~ year_t, weights = ~w, cluster = ~ea_w)` (CS) or `feols(log_pfp ~ year_t | hh_lineage, weights = ~w_panel, cluster = ~hh_lineage)` (panel). y = log PFP-N; x = t only.

| # | Design | Sample / check | Changed vs row above | Plots | Result %/yr (95% CI) | Verdict |
|---|---|---|---|---|---|---|
| 1 | CS, w | L1: harvest converted only where unit label states kg; any maize plot | (start of ladder) | 27,423 | +1.09 (0.53 to 1.65) | increase |
| 2 | Panel FE, w | L1 | design: panel with household FE instead of CS | 7,334 | +0.55 (−0.31 to 1.42) | ns |
| 3 | CS, w | L2 | + World Bank factors for units without a stated weight | 32,052 | −0.51 (−1.10 to 0.08) | ns |
| 4 | Panel FE, w | L2 | design: panel | 8,531 | −0.69 (−1.44 to 0.07) | ns |
| 5 | CS, w | L3 | + area rules (A1–A3), yield cap 12 t/ha, area cap 200 ha, N 10–300 kg/ha | 30,008 | −1.14 (−1.69 to −0.59) | decline |
| 6 | Panel FE, w | L3 | design: panel | 7,932 | −1.36 (−2.08 to −0.63) | decline |
| 7 | **CS, w** | **L4 (main)** | + sole maize only (intercrops removed) | 11,622 | **−1.67 (−2.29 to −1.05)** | **decline** |
| 8 | CS, unweighted | L4 | survey weights removed | 11,622 | −1.36 (−1.85 to −0.86) | decline |
| 9 | Panel FE, w | L4 | design: panel, weighted (222 plots without panel weight drop out) | 3,341 | −0.94 (−2.20 to 0.33) | ns |
| 10 | Panel FE, unweighted | L4 | weights removed | 3,563 | −1.78 (−2.74 to −0.81) | decline |
| 11 | CS, w | L5 | from L4: flagged plots, all unshelled harvests and robust outliers (\|z\| > 4 on log PFP-N within round, median/MAD) removed | 9,391 | +0.80 (0.24 to 1.36) | increase |
| 12 | Panel FE, w | L5 | design: panel | 2,637 | +1.38 (−0.14 to 2.92) | ns |
| 13 | CS, w | S1: GPS area only | from L4: rule A2 (reported area replaces implausible GPS) switched off | 11,530 | −1.65 (−2.28 to −1.02) | decline |
| 14 | CS, w | S2: planted share used | from L4: area × planted share (asked in 2024 only; other rounds unchanged) | 11,263 | −0.35 (−0.96 to 0.26) | ns |
| 15 | CS, w | S3: World Bank factors for all units | from L4: label weights not used; WB factor for every unit | 10,823 | −1.39 (−1.98 to −0.80) | decline |
| 16 | CS, w | S4: label units only | from L4: only harvests in units stating a weight | 8,930 | +0.41 (−0.23 to 1.05) | ns |
| 17 | CS, w | S5: shelling ratio 0.60 | from L4: ratio 0.75 → 0.60 (sample rebuilt) | 11,622 | −1.19 (−1.79 to −0.59) | decline |
| 18 | Panel FE, w | S5: 0.60 | design: panel | 3,341 | −0.48 (−1.71 to 0.77) | ns |
| 19 | CS, w | S5: shelling ratio 0.85 | ratio 0.60 → 0.85 | 11,622 | −1.94 (−2.58 to −1.30) | decline |
| 20 | Panel FE, w | S5: 0.85 | design: panel | 3,341 | −1.21 (−2.49 to 0.09) | ns |
| 21 | CS, w | S5: shelling ratio 1.00 (cobs counted as grain) | ratio 0.85 → 1.00 | 11,622 | −2.29 (−2.96 to −1.63) | decline |
| 22 | Panel FE, w | S5: 1.00 | design: panel | 3,341 | −1.54 (−2.86 to −0.21) | decline |
| 23 | CS, w | Full grid 0.45–1.00 (12 rebuilds, Table A-S_shelling_sensitivity) | ratio varied in steps of 0.05 | 11,622 | from −0.56 (ns) at 0.45 to −2.30 at 1.00 | decline at ≥ 0.50 |
| 24 | CS, w | S6: all unshelled harvests dropped | from L4: plots with unshelled harvest removed | 9,516 | +0.66 (0.05 to 1.27) | increase |
| 25 | Panel FE, w | S6 | design: panel | 2,667 | +1.17 (−0.49 to 2.85) | ns |
| 26 | CS, w | S7: households with GPS only | from L4: households without any GPS area removed | 10,129 | −1.33 (−1.97 to −0.69) | decline |
| 27 | CS, w | S8: unshelled ox-cart harvests dropped | from L4: only unshelled harvests measured in ox-carts removed | 9,912 | +0.45 (−0.16 to 1.05) | ns |
| 28 | Panel FE, w | S8 | design: panel | 2,784 | +0.84 (−0.70 to 2.41) | ns |
| 29 | Panel FE, unweighted | S8 | weights removed | 3,001 | +0.22 (−0.87 to 1.32) | ns |

## 10.2 Controlled trend: estimators (script 03c; Table A-C1_controlled_trend)

y = log PFP-N (also log yield and log N rate where stated). Same 11,381 CS plots (L4 minus 241 plots missing a covariate) unless stated. The trend is the slope through the five round effects (round-effect models) or the coefficient on t (continuous year).

| # | y | x | Model | Changed vs row above | Plots | Result %/yr (95% CI) | Verdict |
|---|---|---|---|---|---|---|---|
| 30 | log PFP-N | round effects only | sdmTMB, spatial field at district-mean EA location, w | (reference, uncontrolled) | 11,381 | −2.06 (−2.39 to −1.73) | decline |
| 31 | log PFP-N | round effects + tier 1 | sdmTMB, same | + tier 1 covariates | 11,381 | **−2.16 (−2.53 to −1.78)** | decline |
| 32 | log yield | round effects + tier 1 | sdmTMB | outcome: yield | 11,381 | −2.23 (−2.61 to −1.86) | decline |
| 33 | log N rate | round effects + tier 1 | sdmTMB | outcome: N rate | 11,381 | −0.08 (−0.38 to 0.22) | ns |
| 34 | log PFP-N | round effects + tier 2 | sdmTMB | 2013, 2019, 2024 rounds only, tier 2 covariates (uncontrolled on same plots: −2.38) | 4,870 | −2.74 (−3.31 to −2.16) | decline |
| 35 | log PFP-N | round effects + tier 1 | sdmTMB, field on EA coordinates | 2010–2019 EA-located plots only (2024 out); uncontrolled −1.33 | 7,172 | −1.35 (−2.32 to −0.38) | decline |
| 36 | log PFP-N | round effects + tier 1 | `feols(... \| wave + adm2, w, cl ea_w)` | estimator: district FE instead of spatial field (uncontrolled −2.08) | 11,381 | −2.16 (−2.75 to −1.57) | decline |
| 37 | log PFP-N | t + tier 1 | `feols(log_pfp ~ year_t + tier1 \| adm2)` | continuous year instead of round effects (uncontrolled −2.20) | 11,381 | −2.15 (−2.79 to −1.52) | decline |
| 38 | log PFP-N | round effects + tier 1 | `feols(... \| wave)` | district FE removed (uncontrolled −1.61) | 11,381 | −1.48 (−2.13 to −0.83) | decline |
| 39 | log PFP-N | t + tier 1 | `feols(... \| hh_lineage)`, panel | design: panel with household FE, complete covariates (uncontrolled −1.27, ns) | 2,772 | −0.48 (−1.97 to 1.03) | ns |
| 40 | log N rate | t | panel household FE, w | outcome: N rate in panel | 3,341 | −1.2 (−2.11 to −0.28) | decline |
| 41 | log yield | t + tier 1 | panel household FE | outcome: yield in panel (uncontrolled −2.50) | 2,772 | −1.41 (−2.73 to −0.08) | decline |

## 10.3 Controlled trend: specification checks (script 03c; Table A-C5_robustness_controlled; Fig. 4b)

Model for all rows: `feols(log_pfp ~ round effects + tier 1 | adm2, weights = ~w, cluster = ~ea_w)`; trend = slope through round effects. Each row changes one thing against the main controlled fixest model (row 36, −2.16).

| # | Check | Changed vs reference (row 36) | Plots | Uncontrolled %/yr | Tier 1 %/yr (95% CI) | Verdict (tier 1) |
|---|---|---|---|---|---|---|
| 42 | Rung L1 | sample L1 instead of L4 | 26,951 | +0.43 (ns) | +0.45 (−0.10 to 1.00) | ns |
| 43 | Rung L2 | sample L2 | 31,511 | −1.03 | −0.95 (−1.47 to −0.43) | decline |
| 44 | Rung L3 | sample L3 | 29,506 | −1.62 | −1.46 (−1.94 to −0.98) | decline |
| 45 | Rung L4 | none (reference, district FE) | 11,381 | −2.20 | −2.15 (−2.79 to −1.52) | decline |
| 46 | Rung L5 | sample L5 (flagged, unshelled, outliers out) | 9,188 | +0.37 (ns) | +0.65 (0.05 to 1.24) | increase |
| 47 | S6 | all unshelled harvests dropped | 9,311 | +0.22 (ns) | +0.48 (−0.17 to 1.14) | ns |
| 48 | S8 | unshelled ox-cart harvests dropped | 9,692 | +0.09 (ns) | +0.36 (−0.28 to 1.01) | ns |
| 49 | EA-located only | 2024 and plots without EA coordinates dropped | 7,172 | −2.12 | −1.94 (−3.04 to −0.82) | decline |
| 50 | Planting month, 2013–24 | rounds with half-month known, month kept | 7,549 | −2.11 | −2.38 (−3.26 to −1.49) | decline |
| 51 | Planting half-month, 2013–24 | month → half-month, same plots as row 50 | 7,549 | −2.11 | −2.39 (−3.27 to −1.50) | decline |
| 52 | Half-month, unknown as level | all rounds; 2010 half = "unknown" level | 11,381 | −2.20 | −2.35 (−3.11 to −1.57) | decline |
| 53 | District-mean climate | weather from district mean for every plot | 11,381 | −2.20 | −2.12 (−2.75 to −1.49) | decline |
| 54 | No district FE | adm2 FE removed | 11,381 | −1.62 | −1.39 (−2.07 to −0.71) | decline |
| 55 | Unweighted | survey weights removed | 11,381 | −1.77 | −1.64 (−2.11 to −1.17) | decline |
| 56 | SPEI Dec–Apr | climate index spei_JFM → spei_DJFMA | 11,381 | −2.20 | −2.05 (−2.66 to −1.43) | decline |
| 57 | SPEI Jan–Feb | index → spei_JF | 11,381 | −2.20 | −2.16 (−2.75 to −1.57) | decline |
| 58 | SPI Jan–Feb | index → spi_JF | 11,381 | −2.20 | −2.35 (−2.95 to −1.74) | decline |
| 59 | SPI Jan–Mar | index → spi_JFM | 11,381 | −2.20 | −2.35 (−2.99 to −1.70) | decline |
| 60 | SPI Dec–Apr | index → spi_DJFMA | 11,381 | −2.20 | −2.24 (−2.85 to −1.62) | decline |
| 61 | Rain anomaly Jan–Feb | index → anom_JF | 11,381 | −2.20 | −2.35 (−2.96 to −1.74) | decline |
| 62 | Rain anomaly Jan–Mar | index → anom_JFM | 11,381 | −2.20 | −2.31 (−2.95 to −1.66) | decline |
| 63 | Rain anomaly Dec–Apr | index → anom_DJFMA | 11,381 | −2.20 | −2.17 (−2.78 to −1.55) | decline |

## 10.4 Weather re-test (script 03d; Tables A-W1 to A-W5)

y = log PFP-N unless stated; same 11,381 plots; x = z_v + q_v (standardized index and its square) + GDD + OM + planting month + improved seed. Effect = change from the 10th to the 90th percentile of the index.

| # | Model | Changed vs row above | Result | Verdict |
|---|---|---|---|---|
| 64 | W1: `feols(log_y ~ z_v + q_v \| adm2)` on 4 rounds, predict the 5th; 18 indices | (prediction test) | best RMSE gain < 1% (PFP-N: dekcv_DJFM 0.84%; yield: ai_NDJFMA 0.97%) | weather barely predicts a left-out year |
| 65 | W2: round FE + district FE, each index alone | (reference for weather) | only dekcv_DJFM significant: −16.5% (−24 to −8.2); SPEI Jan–Mar +0.3% (−9.3 to 11) | 1 of 18 significant |
| 66 | W3: linear time + district FE, each index alone | round FE → linear t | trend without weather −2.38 (−2.97 to −1.79); with SPEI Dec–Apr −2.05, aridity Jan–Mar −2.15, aridity Nov–Apr −2.10, dekcv_DJFM −1.77 (−2.37 to −1.18) | 6 indices significant; decline remains |
| 67 | W3 residuals | same, mean residual per round | 2016: −11.1% without weather → −7 to −9% with one index; 2024: +2.6% → +1.4 to +3% | weather closes part of 2016 |
| 68 | W3 pairs (153) | two indices instead of one | best pair (SPI + SPEI Dec–Apr): 2016 residual −4.0%, trend −1.92 (−2.53 to −1.31) | decline remains in all pairs (−1.8 to −2.1) |
| 69 | W4: sdmTMB, round FE, spei_JFM / ai_NDJFMA / ai_JFM | estimator: spatial model | linear terms ns; quadratic aridity terms significant | ns for linear weather |
| 70 | W4: sdmTMB, linear time | round FE → linear t | index linear terms significant (e.g. ai_NDJFMA z +0.058, 0.032–0.084); trend −2.10 to −2.15 | decline remains |
| 71 | W5: random forest, all predictors, spatial-block CV (10 blocks) | estimator: machine learning | PFP-N R² 0.049; yield R² 0.047 | low predictive power |
| 72 | W5: same, leave-one-round-out CV | CV scheme: leave a year out | PFP-N R² −0.012; yield R² 0.007 | cannot predict a new year |
| 73 | W5: no weather predictors, spatial-block CV | weather indices removed | PFP-N R² 0.047; yield R² 0.051 | weather adds nothing out of sample |
| 74 | W5: no weather, leave-one-round-out | CV scheme: leave a year out | PFP-N R² 0.031; yield R² 0.018 | better without weather (overfitting) |
| 75 | W5: no survey year, spatial-block CV | year removed | PFP-N R² 0.046; yield R² 0.043 | year adds little |
| 76 | W5: SHAP on full model (1,500 plots) | decomposition | PFP-N year SHAP: 2010 +5.7%, 2013 +3.0%, 2016 −3.0%, 2019 −1.2%, 2024 −3.3%; weather SHAP: +9.0, +3.9, −9.4, +4.3, −6.8%. Top features: northing, easting, year, dekadal CV | weather carries most of the 2016/2024 dip; a year effect of about −9 points 2010→2024 remains |

## 10.5 Agronomic efficiency (scripts 03, 03e; Tables A-H5_agronomic_efficiency, A-R6_ae_spatial_soil)

y = yield (kg/ha); x = N rate (0 for unfertilized) + log area + OM + hybrid; FE round + region; 11,622 fertilized + 4,991 unfertilized plots; no weights; cl EA × round.

| # | Model | Changed vs row above | Result 2010 → 2024 (kg grain per kg N) | Verdict |
|---|---|---|---|---|
| 77 | `feols(yield ~ N_rate0 + log_area + OM_used + hybrid \| wave + region)` | (reference, unadjusted) | 8.1 (7.0–9.3) → 10.8 (9.7–12.0) | increase |
| 78 | PSM nearest neighbour, caliper 0.2 sd, with replacement | matching instead of regression adjustment | 8.9 → 11.3 | increase |
| 79 | Entropy balancing (ATT) | reweighting instead of matching | 8.2 → 11.1 | increase |
| 80 | PSM within region + soil SOC, clay, pH | + soil in propensity score | 8.5 → 11.1; pooled 9.8 | increase |
| 81 | PSM within district + soil | comparison restricted to district | 8.7 → 11.2; pooled 9.8 | increase |
| 82 | PSM within 0.1° cell + soil | restricted to same 10 km cell (2024 out) | 7.1 → 11.7 (2019); pooled 8.8 | increase |
| 83 | PSM within 50 km + soil | restricted by distance (2024 out) | 8.9 → 10.5 (2019); pooled 9.3 | increase |
| 84 | PSM within 100 km + soil | distance 50 → 100 km | 9.2 → 10.5 (2019); pooled 9.3 | increase |
| 85 | Trial AE: (yield~N~ − yield~0~) / N per trial, median | data: CAROB trials instead of surveys | on-farm 31.5 (2,181 trials); on-station 20.0 (57) | higher than surveys |
| 86 | Trial AE by season | split by season | 2010: 6.7 (26 trials); 2016 El Niño: 28.5 (25); 2020: 50.1 (59) | confounded by trial set; no drought effect identifiable |

## 10.6 Other checks (script 03e)

| # | Check | Result |
|---|---|---|
| 87 | R1: EA bootstrap (1,000) of median and geometric mean PFP-N | median 21.74, CI degenerate (5.3% of plots at that value); geometric mean 20.02 (19.54–20.53); unique plots 19.85 (19.36–20.39) |
| 88 | R2: cross-section/panel overlap | 633 plots (519 households) in 2013 are the same records; unique plots 14,552 |
| 89 | R3: yields of N = 0 plots | median about half of fertilized plots in every round (2024: 562 vs 1,191 kg/ha) |
| 90 | R4: PFP-N by N-rate bin | at 60–90 kg N/ha: IHS 18.6, crop cuts 42.2; on-farm trials 56.3 at 69 kg N/ha |
| 91 | R7: MapSPAM maize mask | 2,734 of 3,394 mask cells with ≥ 1% maize; 3,161 of 3,909 map cells kept |
| 92 | Leave-one-out slope of the published series | −0.37 (without Burke 2020) to −0.74 (without Wiyo & Feyen); all 7 points −0.44 kg/kg per year |
| 93 | Variance decomposition, `lmer(log_pfp ~ 1 + (1\|wave) + (1\|adm2) + (1\|ea_w) + (1\|hh_w))` | plots 55%, households 25%, EAs 11%, districts 7%, rounds 1.3% |

# 11. Open points

1. Serenje data: project name and permission to cite.
2. Fertilizer real prices (PPP 2021): needs the World Bank Pink Sheet workbooks downloaded (about 2 MB).
3. 2023/24 Malawi drought: no peer-reviewed Malawi source; text cites southern Africa (Mugiyo 2023; Mulungu 2026).
4. Burke et al. 2022: the estimators of Chirwa and Dorward 2013 and Ricker-Gilbert and Jayne 2017 are not checked in the originals.
5. Eight main figures are over the Nature Food limit of six display items.

# Annex A. All result tables

Numbers rounded to three significant digits. Table names are the csv file names in `pfpn_manuscript/tables/`.

[[ANNEX_TABLES]]

\newpage

# Annex B. All figures and maps

[[ANNEX_FIGURES]]

# References

[[REFERENCES]]
