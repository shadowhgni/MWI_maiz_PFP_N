% style: nature
% title: NF Analysis Supplementary Information
% wordcount:
% supplement_numbering: use

# Supplementary Information

**No robust evidence that maize response to nitrogen is declining in Malawi's maize fields**

D-G J M Hougni [co-authors to be confirmed]. DRAFT for internal review.

This file contains Supplementary Note 1, Supplementary Figs. 1–19 and the titles of Supplementary Tables 1–56. The tables themselves are provided in the workbook Supplementary_Tables.xlsx, one sheet per table (sheet ST01 holds Supplementary Table 1, and so on). All tables are aggregates; none contains household identifiers or coordinates. Items are numbered in the order in which the main text first cites them.

# Supplementary Note

## [[SN#thresholds]]. Thresholds and options used to build the sample

Plot area. GPS and farmer-reported areas were considered to disagree when they differed by more than a factor of 3. A yield was plausible when it lay between one-quarter and four times the reference yield, defined as the median GPS-based yield of the plots of the same survey data set (each wave of the cross-section and of the panel, nationally) whose two area measurements agreed (at least 10 such plots required). A recorded GPS area was tested for a unit confusion (square metres recorded as hectares or acres, and the reverse) and accepted as corrected when the corrected area lay within a factor of 2 of the reported area. Plot areas above 200 ha and yields above 12,000 kg ha^^−1^^ were set to missing.

Harvest. World Bank conversion factors for the plot's region; the mean of the other regions where a region has no factor for a unit and condition (4 plot records). Shelling ratio for unshelled harvests: 0.77 kg grain kg^^−1^^ World Bank unshelled (cob) weight, the median of the 2022 Excellence in Agronomy crop cuts in Kasungu and Lilongwe, Malawi; robustness values 0.60, 0.85 and 1.00; full rebuilds for every ratio from 0.45 to 1.00 in steps of 0.05, and at 0.77.

Sample filters. N rate between 10 and 300 kg N ha^^−1^^. Robust outliers: |z| > 4 on log PFP-N within each survey wave, with z computed from the median and the median absolute deviation.

Covariates. Plots planted from August onwards belong to the season ending the following year. Planting month in five classes (before November, November, December, January, February and later). Seed type in three classes (local or traditional, open-pollinated variety, hybrid). Durations from planting to harvest outside 60–300 days were set to missing.

Weather. 0.1° grid (CHIRPS averaged in blocks of 2 × 2 cells; TerraClimate resampled by area-weighted averaging); baseline 1981–2020 for SPI, SPEI and rainfall anomalies; windows January–February, January–March and December–April (monthly indices), January–March and December–March (dekadal indices), January–March and November–April (aridity index); dry dekad: less than 20 mm.

Spatial model. Projection WGS 84 / UTM zone 36S in km; mesh cutoff 10 km; spatial field located at the mean of each district's surveyed EA coordinates. Map of local trends: cells within 60 km of a field location and with at least 1% of their area under maize in MapSPAM (mean of the 2010, 2017 and 2020 releases).

Agronomic efficiency. Propensity-score caliper 0.2 s.d. of the logit, matching with replacement; spatial designs restricted to the same region, district or 0.1° cell, or to 50 or 100 km. Production function: soil-carbon threshold by grid search between the 15th and 85th percentiles in steps of two percentiles; fixed thresholds of 10 and 20 g kg^^−1^^ as checks; 200 bootstrap resamples of EAs.

Weather re-test and random forest. Random forest with 500 trees, minimum node size 20, default number of candidate predictors per split, no depth limit and no tuning; 10 k-means spatial blocks; SHAP values on 1,500 randomly sampled plots. Bootstrap of medians and geometric means: 1,000 resamples of EAs. Random seed 20261208.

\newpage

# Supplementary Figures

[[FIG:figures/supplement/SR5_controlled_trend.png|165]]

**[[SF#ctrl_trend]] | Change in PFP-N, yield and N rate relative to 2010, unadjusted and covariate-adjusted.** Change from 2010 (%, 95% CI) in each wave from a spatial model with wave effects and a spatial random field (equation (3); survey weights, *n* = 11,609 cross-section plots). Blue, unadjusted; orange, covariate-adjusted (January–March SPEI and its square, organic fertilizer, planting month and seed type). Crosses, reference wave; filled circles, CI excludes zero; open circles, CI includes zero. Per-year trends (least-squares slope through the wave effects; % per year, 95% CI), unadjusted and adjusted: PFP-N −2.17 (−2.50 to −1.85) and −2.23 (−2.60 to −1.86); yield −2.27 and −2.32 (−2.69 to −1.95); N rate −0.10 and −0.09 (−0.38 to +0.21).

[[FIG:figures/supplement/SR3_weather_retest.png|165]]

**[[SF#weather_retest]] | Weather indices and the trend in PFP-N.** **a**, Change in PFP-N (%, 95% CI) associated with a move from the 10th to the 90th percentile of each of 18 weather indices, with survey-wave and district fixed effects (blue) or with a linear time trend and district fixed effects (orange); linear and quadratic terms of the index, cross-section plots with complete covariates, survey weights, standard errors clustered by EA × wave. Filled symbols, CI excludes zero; open symbols, CI includes zero. SPEI, Standardised Precipitation-Evapotranspiration Index; SPI, Standardised Precipitation Index; dekadal rain CV, coefficient of variation of 10-day rainfall totals; aridity index, rainfall divided by reference evapotranspiration. **b**, Mean residual of each survey wave (%) after the linear-time model without weather (crosses) and with each of the three single indices that most reduce the 2016 and 2024 departures.

[[FIG:figures/supplement/SR4_rf_shap.png|165]]

**[[SF#rf_shap]] | Spatial random forest.** **a**, Mean absolute SHAP value of the 12 most important predictors of log PFP-N and log yield (random forest with projected coordinates, survey year, 18 weather indices and management covariates; 500 trees; SHAP values on 1,500 randomly sampled plots). **b**, Mean SHAP contribution (%) of the survey year and of all weather indices together, by survey wave.

[[FIG:figures/supplement/FigS6_yield_and_N_rate.png|165]]

**[[SF#pfp_yield_n]] | PFP-N, yield and N rate by survey wave.** Survey-weighted geometric means with 95% CI for the cross-sections (blue; *n* = 11,622 plots) and the IHPS panel (orange; *n* = 3,563 plots).

[[FIG:figures/supplement/SR7_local_trend_regions.png|165]]

**[[SF#svc_regions]] | Local trend of PFP-N by region.** **a**, Mean of the local trends of Fig. 4a over the mapped cells of each region (% per year; median and 95% interval of 500 draws of the spatially varying slope and of its mean). **b**, Differences between regions (percentage points per year). Filled symbols, interval excludes zero; open symbols, interval includes zero.

[[FIG:figures/supplement/SR8_ladder_orders.png|165]]

**[[SF#ladder_orders]] | Order of the robustness ladder.** **a**, Trend of PFP-N (% per year) as four decisions are added one at a time: H, World Bank conversion factors; M, area corrections, yield caps and N window; S, sole maize only; F, flagged plots and robust outliers removed. Every path starts at the trend of the sample built from label units only (L1, step 0) and ends at the trend with all four decisions applied (step 4, the strict sample L5). Each step to the right adds one more decision, and the four decisions can be added in 24 different orders; each grey path is one order, and the black path is the order used in the paper (H, M, S, F, i.e. rungs L2–L5). Where paths diverge, the effect of a decision depends on which decisions were applied before it. **b**, Effect of each decision on the trend (percentage points per year): average over the 24 orders (Shapley value; black point), effect in the order used in the paper (orange cross) and range across orders (grey bar).

[[FIG:figures/supplement/FigS3_shelling_ratio_evidence.png|120]]

**[[SF#shelling_ratios]] | Shelling ratios measured in Malawi.** Distribution of the grain-to-cob weight ratio in the 2022 Excellence in Agronomy crop cuts in Kasungu and Lilongwe (five dehusked cobs per quadrant, fresh weights; *n* = 522 samples from 182 farms; blue, Kasungu; orange, Lilongwe). Solid line, median and main assumption (0.77); dotted line, ratio implied by the survey across all harvest units (0.46).

[[FIG:figures/supplement/FigS4_shelling_sensitivity_full.png|165]]

**[[SF#shelling_all]] | Trend in PFP-N against the shelling ratio.** Trend (% per year, 95% CI) with the sample rebuilt from raw data for each ratio, for cross-sections (weighted and unweighted) and the panel with household fixed effects, in three samples: all main-sample plots, unshelled ox-cart harvests removed, and all unshelled harvests removed. Filled symbols, CI excludes zero. Vertical line, main assumption (0.77).

[[FIG:figures/supplement/FigS9_implied_ratio_by_unit.png|120]]

**[[SF#implied_ratio]] | Grain per kilogram of World Bank cob weight implied by the survey, by harvest unit.** Estimates (95% CI) from a regression of log yield on an unshelled indicator with EA × wave fixed effects. Grey band, interquartile range of the ratios measured in Malawi (0.57–0.83); vertical line, main assumption (0.77). Units with fewer than 100 unshelled plots are omitted and reported in [[ST:implied_ratio]].

[[FIG:figures/supplement/FigS5_heaping.png|165]]

**[[SF#heaping]] | Rounding of reported quantities.** Distribution of N applied (kg N per plot) and of converted harvest (kg grain per plot) on main-sample plots. Grey vertical lines, multiples of 11.5 kg N (one 50 kg bag of 23:21:0) and of 50 kg of grain.

[[FIG:figures/report/R23_1_fig7b_axes.png|165]]

**[[SF#fig7b_log]] | PFP-N against N rate on linear and log axes.** Same data as Fig. 7b. **a**, both axes linear (as in Fig. 7b); **b**, linear N rate and log PFP-N; **c**, log N rate and log PFP-N. Lines, median of plots within ±15% of each N rate; bands, interquartile range; trials, medians with interquartile-range bars.

[[FIG:figures/supplement/SR1_yield_unfertilised.png|165]]

**[[SF#yield_unfert]] | Yields of unfertilized and fertilized plots (log axis).** Distribution of maize yield (log scale) on sole-maize plots without N (grey) and on main-sample fertilized plots (blue), by survey wave; points and bars, median and interquartile range. Unfertilized plots, *n* = 4,991; fertilized plots, *n* = 11,622.

[[FIG:figures/report/R23_4_yield_unfertilised_linear.png|165]]

**[[SF#yield_unfert_linear]] | Yields of unfertilized and fertilized plots (linear axis).** Same data as [[SF:yield_unfert]] on a linear yield axis.

[[FIG:figures/supplement/FigS8_ae_balance.png|165]]

**[[SF#ae_balance]] | Covariate balance for agronomic efficiency.** Absolute standardized mean difference between fertilized and unfertilized plots before (grey) and after (blue) propensity-score matching and entropy balancing, by survey wave. Dashed line, 0.1.

[[FIG:figures/supplement/SR2_ae_spatial.png|165]]

**[[SF#ae_spatial]] | Agronomic efficiency with spatially restricted comparisons.** AE (95% CI) by survey wave and pooled, after propensity-score matching with comparison plots restricted to the same region, the same district, the same 0.1° cell, or a distance of 50 or 100 km, with soil organic carbon, clay and pH (0–5 cm) added to the propensity model. Distance-based designs exclude 2024, which has no EA coordinates.

[[FIG:figures/supplement/SR6_response_curves.png|165]]

**[[SF#resp_curves]] | Predicted yield response to N in three areas.** **a**, Areas: survey plots within 60 km of Mzimba (North), Lilongwe (Central) and Zomba–Machinga (South). **b**, Predicted maize yield (kg ha^^−1^^) against N rate, mean over the area's plots (up to 400 per area), with 95% bands from 300 draws of the model. Model structure chosen among a spatial random forest and two spatial models by spatial-block cross-validation: sdmTMB with a spatial random field and a spatially varying N slope (district locations), fitted to log yield: log(yield) = b~~0~~ + b~~1~~N + b~~2~~N^^2^^ + c~~1~~R + c~~2~~R^^2^^ + c~~3~~CV + d~~1~~N×R + d~~2~~N×CV + seed type + organic fertilizer + log plot area + f*t*, where R is January–March rainfall, CV the coefficient of variation of its nine dekads and *t* the survey year (centred on 2017). Predictions are back-transformed per plot as exp(η + σ^^2^^/2) and then averaged. Solid lines, today: mean rainfall of the 2010, 2013 and 2019 seasons (blue, no El Niño) or of 2016 and 2024 (orange, El Niño), *t* at 2017. Dashed lines, 2050: the same rainfall and coefficients with the survey-year trend (−22% per decade) extended to 2050; projected 2050 rainfall was not yet available.

[[FIG:figures/report/R23_3_response_shapes.png|165]]

**[[SF#resp_shapes]] | Predicted yield response to N for three response shapes.** Same areas, data and terms as [[SF:resp_curves]], for the quadratic response (as in [[SF:resp_curves]]), an exponential rise to a plateau, 1 − exp(−N/k) with k = 100 kg N ha^^−1^^, and a linear response with a plateau; today's rainfall without El Niño (blue) and with El Niño (orange); 95% bands. The exponential shape fitted best (AIC 35 lower than the quadratic) and the linear-plateau worst (AIC 47 higher than the quadratic). In all three shapes and areas, El Niño rainfall lowered the predicted yield without N by 40–70 kg ha^^−1^^ and left AE at 60 kg N ha^^−1^^ within 0.3 kg kg^^−1^^ of its value without El Niño.

[[FIG:figures/supplement/FigS1_harvest_conversion_route.png|140]]

**[[SF#conversion_route]] | Conversion of harvest quantities to kilograms.** Share of maize plot harvests in each survey wave converted from a unit label that states a weight (blue), converted with a World Bank factor (green), or not convertible (grey).

[[FIG:figures/supplement/FigS2_unshelled_by_unit.png|120]]

**[[SF#unshelled_units]] | Unshelled harvests by unit.** Share of main-sample plots with an unshelled harvest, by survey wave and unit (ox-cart, 50 kg bag, kilogram, other).

\newpage

# Supplementary Tables

Provided in Supplementary_Tables.xlsx (sheet STnn holds Supplementary Table nn).

[[ST#sample_overlap]]. Plots shared by the cross-sections and the panel, by survey wave.

[[ST#medians]]. Medians and geometric means of PFP-N, yield, N rate and plot area, with 95% CI from 1,000 bootstrap resamples of EAs, and the share of plots exactly at the median.

[[ST#maps_medians]]. National median N rate, maize yield and PFP-N by survey wave, with the numbers of plots and of locations (numbers behind Fig. 2).

[[ST#median_ci]]. National median and geometric mean of N rate, maize yield and PFP-N by survey wave, with 95% confidence intervals from 1,000 bootstrap resamples of EAs, on the plots of the maps of Fig. 2.

[[ST#climate_round]]. Mean of each of the 18 weather indices by survey wave.

[[ST#ctrl_covariates]]. Coefficients of the covariates in the spatial model of log PFP-N (equation (3)).

[[ST#weather_retest]]. Each weather index with survey-wave and district fixed effects: change from the 10th to the 90th percentile and joint test of the linear and quadratic terms.

[[ST#weather_linear]]. Each weather index with a linear time trend and district fixed effects: index effect and remaining trend.

[[ST#weather_residuals]]. Mean residual of each survey wave after the linear-time model, for each index.

[[ST#sdmtmb_weather]]. Leading weather indices in the spatial model, with survey-wave effects or a linear time trend.

[[ST#index_loso]]. Prediction of log yield and log PFP-N in survey waves withheld from estimation, for each of the 18 indices.

[[ST#rf]]. Spatial random forest: out-of-sample root mean squared error and R^^2^^ under spatial-block and leave-one-wave-out validation, with all predictors, without weather and without survey year.

[[ST#rf_shap]]. Random forest SHAP values: mean absolute SHAP per predictor, and contributions of survey year and weather by wave.

[[ST#trend_models]]. Survey-weighted trends of PFP-N, yield and N rate in the cross-sections and the panel.

[[ST#ctrl_trend]]. Trend per year and change 2010–2024 of PFP-N, yield and N rate in all estimators, with and without covariates.

[[ST#ctrl_robust]]. Trend of PFP-N under specification checks.

[[ST#variance]]. Variance of log PFP-N by level.

[[ST#ladder]]. Trend of PFP-N at each rung of the robustness ladder and under sensitivity checks.

[[ST#wb_factors]]. World Bank conversion factors (kg per unit) for shelled and unshelled maize.

[[ST#shelling_evidence]]. Grain-to-cob weight ratios measured in Malawi (2022 Excellence in Agronomy crop cuts): samples, median, interquartile range and 95% CI of the median.

[[ST#shelling_eia]]. Grain-to-cob weight ratio in the 2022 Excellence in Agronomy survey in Kasungu and Lilongwe, Malawi.

[[ST#shelling_sens]]. Trend of PFP-N for each shelling ratio, with the sample rebuilt from raw data (estimates per decade; divide by 10 for per year).

[[ST#implied_ratio]]. Survey-implied grain per kilogram of World Bank cob weight, by harvest unit.

[[ST#heaping]]. Rounding of reported N and harvest quantities.

[[ST#stoten_points]]. Points of the published Malawi series as reported in the text of the source article.

[[ST#sources]]. PFP-N by data source.

[[ST#pfp_windows]]. PFP-N (median and interquartile range) of national-survey and crop-cut plots within ±15% of each N rate, and of trials at their tested rates.

[[ST#burke_type]]. Approximate agronomic efficiency and marginal product of N from a quadratic production function with a soil-carbon threshold and EA effects, in the style of Burke et al. (2022, World Development): by wave in the cross-sections and pooled within panel households, with 95% CI from 200 EA bootstrap resamples and the soil-carbon threshold.

[[ST#stoten_loo]]. Slope of the published Malawi series when each study is omitted.

[[ST#stoten_zero]]. Straight line through the published Malawi series: slope, year at which it reaches zero response (95% interval from 10,000 draws of the line coefficients) and value predicted for 2024, for all seven points and without the earliest studies.

[[ST#ae]]. Approximate agronomic efficiency of N in the surveys (three estimators, by wave and pooled; unfertilized plots as the zero-N counterfactual) and in trials.

[[ST#ae_spatial]]. Agronomic efficiency under five spatial matching designs with soil covariates.

[[ST#ae_drought]]. Approximate agronomic efficiency of N in the El Niño waves (2016, 2024) and in the other waves, by estimator, and linear trend in AE across waves.

[[ST#unfert]]. Yields and organic fertilizer use on unfertilized and fertilized plots, by survey wave.

[[ST#trial_ae_season]]. Agronomic efficiency in trials by season.

[[ST#harvest_units]]. Harvest units and conversion route by survey wave.

[[ST#carob_studies]]. CAROB data sets for maize in Malawi used for trial agronomic efficiency and source comparisons: data set, title, authors, publication, design, on-farm or on-station, rows, fertilized and zero-N rows, licence.

[[ST#oxcart_options]]. Unshelled ox-cart harvests: World Bank factors by region, plots by region and wave, and survey-weighted trends of PFP-N, yield and N rate by region under three options (A, main; B, unshelled ox-carts dropped; C, Central-Region factor replaced by the North/South factor).

[[ST#burke_threshold]]. Production-function AE with the soil-carbon threshold estimated by grid search or fixed at 10 or 20 g kg^^−1^^.

[[ST#decision_log]]. Cleaning decisions: evidence, options, decision, rationale and the person who decided.

[[ST#decision_effects]]. Records changed by each cleaning decision.

[[ST#area_rules]]. Plots affected by each plot-area rule.

[[ST#sample_ladder]]. Plots, households and median PFP-N by data source, survey wave and ladder rung.

[[ST#ladder_shapley]]. Robustness ladder in all orders: average effect of each decision over the 24 orders (Shapley value), smallest and largest effect, effect in the order used in the paper, and the trend for each of the 16 combinations of decisions.

[[ST#wave_levels]]. Survey-weighted geometric means by survey wave, for Malawi and its regions.

[[ST#wave_contrasts]]. Differences from 2010 by survey wave, for Malawi and its regions (numbers behind Fig. 3).

[[ST#covariates]]. Survey covariates by wave: planting month, crop duration and seed type (local, open-pollinated, hybrid).

[[ST#climate_location]]. Main climate indices by wave, and the way each plot was located (EA coordinates or district mean).

[[ST#index_selection]]. Selection of the main climate index by leave-one-season-out prediction, with the rule fixed in advance.

[[ST#ctrl_sample]]. Plots per wave in the models with covariates.

[[ST#ctrl_spatial]]. Range and standard deviation of the spatial random field.

[[ST#ctrl_waves]]. Survey-wave effects relative to 2010, with and without covariates (numbers behind [[SF:ctrl_trend]]).

[[ST#ctrl_svc]]. Summary of the spatially varying trend (Fig. 4a).

[[ST#svc_regions]]. Mean local trend of PFP-N in each region and differences between regions, from 500 draws of the spatially varying slope.

[[ST#ae_balance]]. Covariate balance for agronomic efficiency.

[[ST#ae_spatial_balance]]. Covariate balance of the spatial matching designs.
