% style: nature
% title: NF Analysis Supplementary Information
% wordcount:
% supplement_numbering: use

# Supplementary Information

**No robust evidence that maize response to nitrogen is declining in Malawi's maize fields**

D-G J M Hougni [co-authors to be confirmed]. DRAFT 2026-12-14, for internal review.

This file contains Supplementary Note 1, Supplementary Figs. 1–14 and the titles of Supplementary Tables 1–49. The tables themselves are provided in the workbook Supplementary_Tables.xlsx, one sheet per table (sheet ST01 holds Supplementary Table 1, and so on). All tables are aggregates; none contains household identifiers or coordinates. Items are numbered in the order in which the main text first cites them.

# Supplementary Note

## [[SN#thresholds]]. Thresholds and options used to build the sample

Plot area. GPS and farmer-reported areas were considered to disagree when they differed by more than a factor of 3. A yield was plausible when it lay between one-quarter and four times the reference yield, defined as the median GPS-based yield of plots in the same survey round whose two area measurements agreed (at least 10 such plots required). A recorded GPS area was tested for a unit confusion (square metres recorded as hectares or acres, and the reverse) and accepted as corrected when the corrected area lay within a factor of 2 of the reported area. Plot areas above 200 ha and yields above 12,000 kg ha^^−1^^ were set to missing.

Harvest. Shelling ratio for unshelled harvests: 0.75 kg grain per kg of World Bank unshelled (cob) weight; robustness values 0.60, 0.85 and 1.00; full rebuilds for every ratio from 0.45 to 1.00 in steps of 0.05.

Sample filters. N rate between 10 and 300 kg N ha^^−1^^. Robust outliers: |z| > 4 on log PFP-N within each survey round, with z computed from the median and the median absolute deviation.

Covariates. Plots planted from August onwards belong to the season ending the following year. Planting day set to the 8th or 23rd for the first or second half of the month and to the 15th where the half was not recorded. Durations from planting to harvest outside 60–300 days were set to missing. Growing degree days with a base of 10 °C and a ceiling of 30 °C.

Weather. 0.1° grid; baseline 1991–2020 for SPI, SPEI and rainfall anomalies; windows January–February, January–March and December–April (monthly indices), January–March and December–March (dekadal indices), January–March and November–April (aridity index); dry dekad: less than 20 mm.

Spatial model. Projection WGS 84 / UTM zone 36S in km; mesh cutoff 10 km; spatial field located at the mean of each district's surveyed EA coordinates. Map of local trends: cells within 60 km of a field location and with at least 1% of their area under maize in MapSPAM (mean of the 2010, 2017 and 2020 releases).

Agronomic efficiency. Propensity-score caliper 0.2 s.d. of the logit, matching with replacement; spatial designs restricted to the same region, district or 0.1° cell, or to 50 or 100 km.

Weather re-test and random forest. Random forest with 500 trees and minimum node size 20; 10 k-means spatial blocks; SHAP values on 1,500 randomly sampled plots. Bootstrap of medians and geometric means: 1,000 resamples of EAs. Random seed 20261208.

\newpage

# Supplementary Figures

[[FIG:figures/supplement/SR5_controlled_trend.png|165]]

**[[SF#ctrl_trend]] | Change in PFP-N, yield and N rate relative to 2010, with and without covariates.** Change from 2010 (%, 95% CI) in each round from a spatial model with round effects and a spatial random field (survey weights, *n* = 11,381 cross-section plots). Blue, no covariates; orange, tier 1 covariates (January–March SPEI and its square, growing degree days between planting and harvest, organic fertilizer, planting month and improved seed). Crosses, reference round; filled circles, CI excludes zero; open circles, CI includes zero. Per-year trends (least-squares slope through the round effects; % per year, 95% CI), without and with covariates: PFP-N −2.06 (−2.39 to −1.73) and −2.16 (−2.53 to −1.78); yield −2.20 (−2.53 to −1.87) and −2.23 (−2.61 to −1.86); N rate −0.14 (−0.40 to +0.13) and −0.08 (−0.38 to +0.22).

[[FIG:figures/supplement/SR3_weather_retest.png|165]]

**[[SF#weather_retest]] | Weather indices and the trend in PFP-N.** **a**, Change in PFP-N (%, 95% CI) associated with a move from the 10th to the 90th percentile of each of 18 weather indices, with survey-round and district fixed effects (blue) or with a linear time trend and district fixed effects (orange); linear and quadratic terms of the index, cross-section plots of the controlled sample, survey weights, standard errors clustered by EA × round. Filled symbols, CI excludes zero; open symbols, CI includes zero. SPEI, Standardised Precipitation-Evapotranspiration Index; SPI, Standardised Precipitation Index; dekadal rain CV, coefficient of variation of 10-day rainfall totals; aridity index, rainfall divided by reference evapotranspiration. **b**, Mean residual of each survey round (%) after the linear-time model without weather (crosses) and with each of the three indices that most reduce the 2016 and 2024 departures.

[[FIG:figures/supplement/SR4_rf_shap.png|165]]

**[[SF#rf_shap]] | Spatial random forest.** **a**, Mean absolute SHAP value of the 12 most important predictors of log PFP-N and log yield (random forest with projected coordinates, survey year, 18 weather indices and management covariates; 500 trees; SHAP values on 1,500 randomly sampled plots). **b**, Mean SHAP contribution (%) of the survey year and of all weather indices together, by survey round.

[[FIG:figures/supplement/FigS6_yield_and_N_rate.png|165]]

**[[SF#pfp_yield_n]] | PFP-N, yield and N rate by survey round.** Survey-weighted geometric means with 95% CI for the cross-sections (blue; *n* = 11,622 plots) and the IHPS panel (orange; *n* = 3,563 plots).

[[FIG:figures/supplement/FigS3_shelling_ratio_evidence.png|165]]

**[[SF#shelling_ratios]] | Measured shelling ratios.** Grain-to-cob weight ratio (median and interquartile range) in trials and crop cuts in Zambia, by data set (number of samples in brackets). Solid line, main assumption (0.75); dashed line, 0.75 / 0.9, the ratio for a dehusked ear if husks make up about 10% of cob weight; dotted line, ratio implied by the survey across all harvest units.

[[FIG:figures/supplement/FigS4_shelling_sensitivity_full.png|165]]

**[[SF#shelling_all]] | Trend in PFP-N against the shelling ratio.** Trend (% per year, 95% CI) with the sample rebuilt from raw data for each ratio, for cross-sections (weighted and unweighted) and the panel with household fixed effects, in three samples: all main-sample plots, unshelled ox-cart harvests removed, and all unshelled harvests removed. Filled symbols, CI excludes zero. Vertical line, main assumption (0.75).

[[FIG:figures/supplement/FigS9_implied_ratio_by_unit.png|120]]

**[[SF#implied_ratio]] | Grain per kilogram of World Bank cob weight implied by the survey, by harvest unit.** Estimates (95% CI) from a regression of log yield on an unshelled indicator with EA × round fixed effects. Grey band, measured ratios allowing for husks (0.68–0.86); vertical line, main assumption (0.75). Units with fewer than 100 unshelled plots are omitted and reported in [[ST:implied_ratio]].

[[FIG:figures/supplement/FigS5_heaping.png|165]]

**[[SF#heaping]] | Rounding of reported quantities.** Distribution of N applied (kg N per plot) and of converted harvest (kg grain per plot) on main-sample plots. Grey vertical lines, multiples of 11.5 kg N (one 50 kg bag of 23:21:0) and of 50 kg of grain.

[[FIG:figures/supplement/SR1_yield_unfertilised.png|165]]

**[[SF#yield_unfert]] | Yields of unfertilized and fertilized plots.** Distribution of maize yield (log scale) on sole-maize plots without N (grey) and on main-sample fertilized plots (blue), by survey round; points and bars, median and interquartile range. Unfertilized plots, *n* = 4,991; fertilized plots, *n* = 11,622.

[[FIG:figures/supplement/FigS8_ae_balance.png|165]]

**[[SF#ae_balance]] | Covariate balance for agronomic efficiency.** Absolute standardized mean difference between fertilized and unfertilized plots before (grey) and after (blue) propensity-score matching and entropy balancing, by survey round. Dashed line, 0.1.

[[FIG:figures/supplement/SR2_ae_spatial.png|165]]

**[[SF#ae_spatial]] | Agronomic efficiency with spatially restricted comparisons.** AE (95% CI) by survey round and pooled, after propensity-score matching with comparison plots restricted to the same region, the same district, the same 0.1° cell, or a distance of 50 or 100 km, with soil organic carbon, clay and pH (0–5 cm) added to the propensity model. Distance-based designs exclude 2024, which has no EA coordinates.

[[FIG:figures/supplement/FigS1_harvest_conversion_route.png|140]]

**[[SF#conversion_route]] | Conversion of harvest quantities to kilograms.** Share of maize plot harvests in each survey round converted from a unit label that states a weight (blue), converted with a World Bank factor (green), or not convertible (grey).

[[FIG:figures/supplement/FigS2_unshelled_by_unit.png|120]]

**[[SF#unshelled_units]] | Unshelled harvests by unit.** Share of main-sample plots with an unshelled harvest, by survey round and unit (ox-cart, 50 kg bag, kilogram, other).

[[FIG:figures/supplement/FigS7_spatial_surface.png|89]]

**[[SF#gam]] | Persistent spatial pattern of PFP-N.** Smooth surface of longitude and latitude from a generalized additive model of log PFP-N with survey-round effects and an EA random effect, expressed as the percentage above or below the national level. White lines, regional boundaries.

\newpage

# Supplementary Tables

Provided in Supplementary_Tables.xlsx (sheet STnn holds Supplementary Table nn).

[[ST#sample_overlap]]. Plots shared by the cross-sections and the panel, by survey round.

[[ST#medians]]. Medians and geometric means of PFP-N, yield, N rate and plot area, with 95% CI from 1,000 bootstrap resamples of EAs, and the share of plots exactly at the median.

[[ST#maps_medians]]. National median N rate, maize yield and PFP-N by survey round, with the numbers of plots and of locations (numbers behind Fig. 2).

[[ST#climate_round]]. Mean of each of the 18 weather indices by survey round.

[[ST#ctrl_covariates]]. Coefficients of the covariates in the spatial model of log PFP-N (equation 1).

[[ST#weather_retest]]. Each weather index with survey-round and district fixed effects: change from the 10th to the 90th percentile and joint test of the linear and quadratic terms.

[[ST#weather_linear]]. Each weather index with a linear time trend and district fixed effects: index effect and remaining trend.

[[ST#weather_residuals]]. Mean residual of each survey round after the linear-time model, for each index.

[[ST#weather_pairs]]. All 153 pairs of weather indices in the linear-time model: joint tests, trend and residuals of 2016 and 2024.

[[ST#sdmtmb_weather]]. Leading weather indices in the spatial model, with survey-round effects or a linear time trend.

[[ST#index_loso]]. Prediction of log yield and log PFP-N in survey rounds withheld from estimation, for each of the 18 indices.

[[ST#rf]]. Spatial random forest: out-of-sample root mean squared error and R^^2^^ under spatial-block and leave-one-round-out validation, with all predictors, without weather and without survey year.

[[ST#rf_shap]]. Random forest SHAP values: mean absolute SHAP per predictor, and contributions of survey year and weather by round.

[[ST#trend_models]]. Survey-weighted trends of PFP-N, yield and N rate in the cross-sections and the panel.

[[ST#ctrl_trend]]. Trend per year and change 2010–2024 of PFP-N, yield and N rate in all estimators, with and without covariates.

[[ST#ctrl_robust]]. Trend of PFP-N under specification checks.

[[ST#variance]]. Variance of log PFP-N by level.

[[ST#ladder]]. Trend of PFP-N at each rung of the robustness ladder and under sensitivity checks.

[[ST#wb_factors]]. World Bank conversion factors (kg per unit) for shelled and unshelled maize.

[[ST#shelling_evidence]]. Measured grain-to-cob weight ratios in trials and crop cuts.

[[ST#shelling_sens]]. Trend of PFP-N for each shelling ratio, with the sample rebuilt from raw data (estimates per decade; divide by 10 for per year).

[[ST#implied_ratio]]. Survey-implied grain per kilogram of World Bank cob weight, by harvest unit.

[[ST#heaping]]. Rounding of reported N and harvest quantities.

[[ST#stoten_points]]. Points of the published Malawi series as reported in the text of the source article.

[[ST#sources]]. PFP-N by data source.

[[ST#pfp_by_n]]. PFP-N by N-rate class and data source; trials at their tested rates.

[[ST#burke_type]]. Approximate agronomic efficiency and marginal product of N from a quadratic production function with a soil-carbon threshold and EA effects, in the style of Burke et al. (2022, World Development): by round in the cross-sections and pooled within panel households, with 95% CI from 200 EA bootstrap resamples and the soil-carbon threshold.

[[ST#stoten_loo]]. Slope of the published Malawi series when each study is omitted.

[[ST#ae]]. Approximate agronomic efficiency of N in the surveys (three estimators, by round and pooled; unfertilized plots as the zero-N counterfactual) and in trials.

[[ST#ae_spatial]]. Agronomic efficiency under five spatial matching designs with soil covariates.

[[ST#unfert]]. Yields and organic fertilizer use on unfertilized and fertilized plots, by survey round.

[[ST#trial_ae_season]]. Agronomic efficiency in trials by season.

[[ST#harvest_units]]. Harvest units and conversion route by survey round.

[[ST#decision_log]]. Cleaning decisions: evidence, options, decision, rationale and the person who decided.

[[ST#decision_effects]]. Records changed by each cleaning decision.

[[ST#area_rules]]. Plots affected by each plot-area rule.

[[ST#sample_ladder]]. Plots, households and median PFP-N by data source, survey round and ladder rung.

[[ST#wave_levels]]. Survey-weighted geometric means by survey round, for Malawi and its regions.

[[ST#wave_contrasts]]. Differences from 2010 by survey round, for Malawi and its regions (numbers behind Fig. 3).

[[ST#gam]]. Generalized additive model of log PFP-N: smooth of longitude and latitude, round effects and EA random effect.

[[ST#covariates]]. Survey covariates by round: planting period, crop duration, seed, residues and tillage.

[[ST#climate_location]]. Main climate indices and growing degree days by round, and the way each plot was located.

[[ST#index_selection]]. Selection of the main climate index by leave-one-season-out prediction, with the rule fixed in advance.

[[ST#ctrl_sample]]. Plots per round in the models with covariates.

[[ST#ctrl_spatial]]. Range and standard deviation of the spatial random field.

[[ST#ctrl_waves]]. Survey-round effects relative to 2010, with and without covariates (numbers behind [[SF:ctrl_trend]]).

[[ST#ctrl_svc]]. Summary of the spatially varying trend (Fig. 4a).

[[ST#ae_balance]]. Covariate balance for agronomic efficiency.

[[ST#ae_spatial_balance]]. Covariate balance of the spatial matching designs.
