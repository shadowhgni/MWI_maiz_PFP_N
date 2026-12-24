% style: nature
% title: NF Analysis Supplementary Information
% wordcount:
% supplement_numbering: use

# Supplementary Information

**No robust evidence that maize response to nitrogen is declining in Malawi's maize fields**

D-G J M Hougni [co-authors to be confirmed]. DRAFT for internal review.

This file contains the Supplementary Notes, the Supplementary Figures and the titles of the Supplementary Tables. The tables themselves are provided in the workbook Supplementary_Tables.xlsx, one sheet per table (sheet ST01 holds Supplementary Table 1, and so on). All tables are aggregates; none contains household identifiers or coordinates. Items are numbered in the order in which the main text first cites them.

# Supplementary Notes

## [[SN#prodfn]]. Production-function agronomic efficiency (robustness check)

This estimate is a robustness check and is not drawn in Fig. 8 (Methods, Production-function AE). A production function in the style of Burke et al. [@burke2022wd], quadratic in N with a soil-carbon threshold, EA effects and controls for seed type, organic fertilizer, plot area and January–March rainfall, gave {{pf_2010}} kg kg^^−1^^ in 2010 (95% CI {{pf_2010_lo}}–{{pf_2010_hi}}), {{pf_2013}} in 2013, {{pf_2016}} in 2016, {{pf_2019}} in 2019 and {{pf_2024}} in 2024 ({{pf_2024_lo}}–{{pf_2024_hi}}), and {{pf_pooled}} ({{pf_pooled_lo}}–{{pf_pooled_hi}}) within panel households ([[ST:burke_type]]); with the threshold fixed at {{pf_fixed_hi}} g kg^^−1^^ instead of the estimated {{pf_threshold}} g kg^^−1^^, AE ranged from {{pf20_min}} to {{pf20_max}} kg kg^^−1^^; a threshold of {{pf_fixed_lo}} g kg^^−1^^ could not be estimated, because in every wave fewer than 50 plots have mapped soil organic carbon below it ([[ST:burke_threshold]]).

## [[SN#thresholds]]. Thresholds and options used to build the sample

Plot area. GPS and farmer-reported areas were considered to disagree when they differed by more than a factor of 3. A yield was plausible when it lay between one-quarter and four times the reference yield, defined as the median GPS-based yield of the plots of the same survey data set (each wave of the cross-section and of the panel, nationally) whose two area measurements agreed (at least 10 such plots required). A recorded GPS area was tested for a unit confusion (square metres recorded as hectares or acres, and the reverse) and accepted as corrected when the corrected area lay within a factor of 2 of the reported area. Plot areas above 200 ha and yields above 12,000 kg ha^^−1^^ were set to missing.

Harvest. World Bank conversion factors for the plot's region; the mean of the other regions where a region has no factor for a maize type, unit and condition (main-sample plot records: {{wb_fallback_records_L4}}). Shelling ratio for unshelled harvests other than ox-carts: {{shelling_ratio_main}} kg grain kg^^−1^^ World Bank unshelled (cob) weight, the median of the 2022 Excellence in Agronomy crop cuts in Kasungu and Lilongwe, Malawi; robustness values {{shelling_ratios_s5}}; full rebuilds for every ratio from 0.45 to 1.00 in steps of 0.05, and at {{shelling_ratio_main}}. Unshelled ox-carts: {{oxcart_grain_kg_main}} kg of grain per cart in every region (main sample); checks with {{oxcart_check_kg_low}} and {{oxcart_check_kg_high}} kg per cart, with the World Bank factor times the shelling ratio, and without these harvests.

Sample filters. N rate between 10 and 300 kg N ha^^−1^^. Robust outliers: |z| > 4 on log PFP-N within each survey wave, with z computed from the median and the median absolute deviation.

Covariates. Plots planted from August onwards belong to the season ending the following year. Planting month in five classes (before November, November, December, January, February and later). Seed type in three classes (local or traditional, open-pollinated variety, hybrid). Durations from planting to harvest outside 60–300 days were set to missing. Seed rates below {{seed_rate_min}} or above {{seed_rate_max}} kg ha^^−1^^ were set to missing (never capped or imputed); the plots concerned leave the models that use the seed rate.

Weather. 0.1° grid (CHIRPS averaged in blocks of 2 × 2 cells; TerraClimate resampled by area-weighted averaging); baseline 1981–2020 for SPI, SPEI and rainfall anomalies; windows January–February, January–March and December–April (monthly indices), January–March and December–March (dekadal indices), January–March and November–April (aridity index); dry dekad: less than 20 mm.

Spatial model. Projection WGS 84 / UTM zone 36S in km; mesh cutoff 10 km; spatial field located at the mean of each district's surveyed EA coordinates. Map of local trends: cells within 60 km of a field location and with at least 1% of their area under maize in MapSPAM (mean of the 2010, 2017 and 2020 releases).

Agronomic efficiency. Propensity-score caliper 0.2 s.d. of the logit, matching with replacement; entropy-balancing weights not trimmed; comparability bands |SMD| < {{smd_band_similar}} similar, ≥ {{smd_band_different}} different; extended balancing set used in a wave only if at least 50 unfertilized plots have every added variable; spatial designs restricted to the same region, district or 0.1° cell, or to 50 or 100 km. Production function: soil-carbon threshold by grid search between the 15th and 85th percentiles in steps of two percentiles; fixed threshold of {{pf_fixed_hi}} g kg^^−1^^ as a check ({{pf_fixed_lo}} g kg^^−1^^ could not be estimated); 200 bootstrap resamples of EAs.

Model choice and model-based AE. Candidates M2–M4 and M6 (M1, a linear model with region effects, as a baseline; M5, a random forest, as a benchmark only, because it has no fitted response to N to extrapolate to zero N), all fitted to fertilized plots only ({{n_window_lo}}–{{n_window_hi}} kg N ha^^−1^^, *n* = {{mc_n_fit}}; unfertilized plots only predicted, so that their yield is an extrapolation of the fitted N response; configuration option response: fit_sample); {{mc_blocks}} *k*-means spatial blocks of plot locations; best = lowest mean RMSE across blocks; candidates within {{mc_tol_pct}}% of it tied; tie broken by the smallest absolute out-of-fold bias on unfertilized plots (configuration option; the picks under the reweighted and fertilized-plot biases are reported in [[ST:model_choice]]). Geo-additive model M6: smooth functions of the N rate and of January–March rainfall with {{mc_gam_kN}} and {{mc_gam_kR}} basis functions, spatial surface with {{mc_gam_kxy}}, restricted maximum likelihood. Random forest M5: {{mc_rf_trees}} trees, at least {{mc_rf_min_node}} plots per terminal node. Entropy-balancing weights for the reweighted bias: unfertilized plots balanced to fertilized plots on rainfall, its unevenness, seed type, organic fertilizer, log plot area, survey year, region and coordinates; one set of pooled weights is used for the pooled, wave and region rows. Spatial-model counterfactual: {{ma_nsim}} parameter draws of the chosen model. Causal forest: {{cf_trees}} trees, EAs as clusters, plots and covariates of the random-forest AE.

Sources. Same sample rule for every source (maize, N rate 10–300 kg N ha^^−1^^, yield above zero, one value per plot); IHS plots near a source: EA within {{match_radius_km}} km of a site of that source in the same region, 2010–2019 waves; trial = data set × place × season × setting (on farm or on station); trial years with fewer than {{trial_year_min_n}} trials pooled into {{trial_year_bin_width}}-year windows. Crop-cut surveys: EiA 2022/23 and AIDI 2023/24 pooled ({{aidi_area_note}}); AIDI dry-grain yields converted to {{aidi_moisture}}% moisture; AIDI fields with a yield above {{aidi_yield_cap}} kg ha^^−1^^ or an N rate above {{aidi_n_cap}} kg N ha^^−1^^ left out; measured and ratio-estimated AIDI yields both kept (measured-only check in [[ST:aidi_measured]]). Fig. 1a: hexagons of {{fig1_hex_km}} km, hexagons with fewer than {{fig1_hex_min_eas}} EAs not shown.

Weather re-test and random forest. Random forest with 500 trees, minimum node size 20, default number of candidate predictors per split, no depth limit and no tuning; 10 k-means spatial blocks; SHAP values on 1,500 randomly sampled plots. Random-forest trend (Fig. 4b): SHAP values on {{rf_tr_shap_main}} plots (equal numbers per wave) in the main fit and {{rf_tr_shap_refit}} per bootstrap refit; {{rf_tr_boot}} refits on resamples of {{rf_tr_blocks}} k-means spatial blocks of {{rf_tr_locations}} locations. Random-forest AE (Fig. 8): yield in kg ha^^−1^^, N rates 0–{{rfae_n_max}} kg N ha^^−1^^, {{rfae_boot}} block-bootstrap refits; log yield with Duan's smearing factor as a check. 2050 curves: survey year held at {{s50_year_held}} in both forms; 2050 El Niño dekadal CV at the {{s50_cv_pct}}th percentile of each cell's observed seasons. Bootstrap of medians and geometric means: 1,000 resamples of EAs. Random seed 20261208.

\newpage

# Supplementary Figures

[[FIG:figures/supplement/SR5_controlled_trend.png|165]]

**[[SF#ctrl_trend]] | Change in PFP-N, yield and N rate relative to 2010, unadjusted and covariate-adjusted.** Change from 2010 (%, 95% CI) in each wave from a spatial model with wave effects and a spatial random field (equation (3); survey weights, *n* = {{ctrl_plots_c1}} cross-section plots). Blue, unadjusted; orange, covariate-adjusted (January–March SPEI and its square, organic fertilizer, planting month, seed type and log seed rate). Crosses, reference wave; filled circles, CI excludes zero; open circles, CI includes zero. Per-year trends (least-squares slope through the wave effects; % per year, 95% CI), unadjusted and adjusted: PFP-N {{ctrl_PFPN_unc}} ({{ctrl_PFPN_unc_lo}} to {{ctrl_PFPN_unc_hi}}) and {{ctrl_PFPN_t1}} ({{ctrl_PFPN_t1_lo}} to {{ctrl_PFPN_t1_hi}}); yield {{ctrl_Yield_unc}} ({{ctrl_Yield_unc_lo}} to {{ctrl_Yield_unc_hi}}) and {{ctrl_Yield_t1}} ({{ctrl_Yield_t1_lo}} to {{ctrl_Yield_t1_hi}}); N rate {{ctrl_Nrate_unc}} ({{ctrl_Nrate_unc_lo}} to {{ctrl_Nrate_unc_hi}}) and {{ctrl_Nrate_t1}} ({{ctrl_Nrate_t1_lo}} to {{ctrl_Nrate_t1_hi}}).

[[FIG:figures/supplement/SR3_weather_retest.png|165]]

**[[SF#weather_retest]] | Weather indices and the trend in PFP-N.** **a**, Change in PFP-N (%, 95% CI) associated with a move from the 10th to the 90th percentile of each of 18 weather indices, with survey-wave and district fixed effects (blue) or with a linear time trend and district fixed effects (orange); linear and quadratic terms of the index, cross-section plots with complete covariates, survey weights, standard errors clustered by EA × wave. Filled symbols, CI excludes zero; open symbols, CI includes zero. SPEI, Standardised Precipitation-Evapotranspiration Index; SPI, Standardised Precipitation Index; dekadal rain CV, coefficient of variation of 10-day rainfall totals; aridity index, rainfall divided by reference evapotranspiration. **b**, Mean residual of each survey wave (%) after the linear-time model without weather (crosses) and with each of the three single indices that most reduce the 2016 and 2024 departures.

[[FIG:figures/supplement/SR4_rf_shap.png|165]]

**[[SF#rf_shap]] | Spatial random forest.** **a**, Mean absolute SHAP value of the 12 most important predictors of log PFP-N and log yield (random forest with projected coordinates, survey year, 18 weather indices and management covariates; 500 trees; SHAP values on 1,500 randomly sampled plots). **b**, Mean SHAP contribution (%) of the survey year and of all weather indices together, by survey wave.

[[FIG:figures/supplement/Fig3_pfpn_by_wave_trend_lines.png|165]]

**[[SF#pfp_by_wave]] | PFP-N by survey wave in Malawi and its regions, with fitted trends.** Survey-weighted geometric mean PFP-N with 95% CI for Malawi and its three regions (cross-sections, blue) and for the IHPS panel (orange, national only). Crosses, reference wave (2010); filled circles, waves whose difference from 2010 has a 95% CI that excludes zero; open circles, waves whose difference does not. Dashed lines with bands, fitted log-linear trends of the cross-sections (95% CI): Malawi {{reg_D_Malawi_PFPN}}% per year ({{reg_D_Malawi_PFPN_lo}} to {{reg_D_Malawi_PFPN_hi}}); North {{reg_D_North_PFPN}} ({{reg_D_North_PFPN_lo}} to {{reg_D_North_PFPN_hi}}); Central {{reg_D_Central_PFPN}} ({{reg_D_Central_PFPN_lo}} to {{reg_D_Central_PFPN_hi}}); South {{reg_D_South_PFPN}} ({{reg_D_South_PFPN_lo}} to {{reg_D_South_PFPN_hi}}); IHPS panel with household fixed effects {{h1_fe_w_PFPN}} ({{h1_fe_w_PFPN_lo}} to {{h1_fe_w_PFPN_hi}}). The 2016 and 2024 waves followed El Niño seasons. Cross-sections, *n* = {{L4_plots_cs}} plots; panel, *n* = {{L4_panel_plots_with_weight}} plots with a panel weight.

[[FIG:figures/supplement/FigS6_yield_and_N_rate.png|165]]

**[[SF#pfp_yield_n]] | PFP-N, yield and N rate by survey wave.** Survey-weighted geometric means with 95% CI for the cross-sections (blue; *n* = {{L4_plots_cs}} plots) and the IHPS panel (orange; *n* = {{L4_panel_plots_with_weight}} plots).

[[FIG:figures/supplement/SR7_local_trend_regions.png|165]]

**[[SF#svc_regions]] | Local trend of PFP-N by region.** **a**, Mean of the local trends of Fig. 4a over the mapped cells of each region (% per year; median and 95% interval of 500 draws of the spatially varying slope and of its mean). **b**, Differences between regions (percentage points per year). Filled symbols, interval excludes zero; open symbols, interval includes zero.

[[FIG:figures/supplement/SR8_ladder_orders.png|165]]

**[[SF#ladder_orders]] | Order of the robustness ladder.** **a**, Trend of PFP-N (% per year) as four decisions are added one at a time: H, World Bank conversion factors; M, area corrections, yield caps and N window; S, sole maize only; F, flagged plots and robust outliers removed. Every path starts at the trend of the sample built from label units only (L1, step 0) and ends at the trend with all four decisions applied (step 4, the strict sample L5). Each step to the right adds one more decision, and the four decisions can be added in 24 different orders; each grey path is one order, and the black path is the order used in the paper (H, M, S, F, i.e. rungs L2–L5). Where paths diverge, the effect of a decision depends on which decisions were applied before it. **b**, Effect of each decision on the trend (percentage points per year): average over the 24 orders (Shapley value; black point), effect in the order used in the paper (orange cross) and range across orders (grey bar).

[[FIG:figures/supplement/FigS3_shelling_ratio_evidence.png|120]]

**[[SF#shelling_ratios]] | Shelling ratios measured in Malawi.** Distribution of the grain-to-cob weight ratio in the 2022 Excellence in Agronomy crop cuts in Kasungu and Lilongwe (five dehusked cobs per quadrant, fresh weights; *n* = {{eia_shell_used}} samples from {{eia_shell_farms}} farms; blue, Kasungu; orange, Lilongwe). Solid line, median and main assumption ({{shelling_ratio_main}}); dotted line, ratio implied by the survey across all harvest units ({{implied_allunits}}; main sample, ox-carts at {{oxcart_grain_kg_main}} kg of grain per cart).

[[FIG:figures/supplement/FigS4_shelling_sensitivity_full.png|165]]

**[[SF#shelling_all]] | Trend in PFP-N against the shelling ratio.** Trend (% per year, 95% CI) with the sample rebuilt from raw data for each ratio applied to unshelled harvests other than ox-carts (ox-carts at {{oxcart_grain_kg_main}} kg of grain per cart), for cross-sections (weighted and unweighted) and the panel with household fixed effects, in three samples: all main-sample plots, unshelled ox-cart harvests removed, and all unshelled harvests removed. Filled symbols, CI excludes zero. Vertical line, main assumption ({{shelling_ratio_main}}).

[[FIG:figures/supplement/FigS9_implied_ratio_by_unit.png|120]]

**[[SF#implied_ratio]] | Grain per kilogram of World Bank cob weight implied by the survey, by harvest unit.** Estimates (95% CI) from a regression of log yield on an unshelled indicator with EA × wave fixed effects, main sample (ox-carts at {{oxcart_grain_kg_main}} kg of grain per cart). Grey band, interquartile range of the ratios measured in Malawi ({{eia_shell_q25}}–{{eia_shell_q75}}); vertical line, main assumption ({{shelling_ratio_main}}). Units with fewer than 100 unshelled plots are omitted and reported in [[ST:implied_ratio]].

[[FIG:figures/supplement/FigS5_heaping.png|165]]

**[[SF#heaping]] | Rounding of reported quantities.** Distribution of N applied (kg N per plot) and of converted harvest (kg grain per plot) on main-sample plots. Grey vertical lines, multiples of 11.5 kg N (one 50 kg bag of 23:21:0) and of 50 kg of grain. Harvests converted from unshelled ox-carts ({{oxcart_grain_kg_main}} kg of grain per cart) are multiples of 50 kg by construction.

[[FIG:figures/report/R23_1_fig7b_axes.png|165]]

**[[SF#fig7b_log]] | PFP-N against N rate on linear and log axes.** Same data as Fig. 7b. **a**, both axes linear (as in Fig. 7b); **b**, linear N rate and log PFP-N; **c**, log N rate and log PFP-N. Lines, median of IHS plots within ±15% of each N rate; bands, interquartile range; crop-cut surveys and trials, medians with interquartile-range bars.

[[FIG:figures/supplement/SR1_yield_unfertilised.png|165]]

**[[SF#yield_unfert]] | Yields of unfertilized and fertilized plots (log axis).** Distribution of maize yield (log scale) on sole-maize plots without N (grey) and on main-sample fertilized plots (blue), by survey wave; points and bars, median and interquartile range. Unfertilized plots, *n* = {{ae_controls}}; fertilized plots, *n* = {{ae_treated}}.

[[FIG:figures/report/R23_4_yield_unfertilised_linear.png|165]]

**[[SF#yield_unfert_linear]] | Yields of unfertilized and fertilized plots (linear axis).** Same data as [[SF:yield_unfert]] on a linear yield axis.

[[FIG:figures/supplement/FigS8_ae_balance.png|165]]

**[[SF#ae_balance]] | Covariate balance for agronomic efficiency.** Absolute standardized mean difference between fertilized and unfertilized plots before (grey) and after (blue) propensity-score matching and entropy balancing, by survey wave. Dashed line, 0.1. Entropy-balancing weights were not trimmed.

[[FIG:figures/supplement/SR2_ae_spatial.png|165]]

**[[SF#ae_spatial]] | Agronomic efficiency with spatially restricted comparisons.** AE (95% CI) by survey wave and pooled, after propensity-score matching with comparison plots restricted to the same region, the same district, the same 0.1° cell, or a distance of 50 or 100 km, with soil organic carbon, clay and pH (0–5 cm) added to the propensity model. Cell- and distance-based designs exclude 2024, which has no EA coordinates; for 2024 only {{aesp_2024_designs}} of the {{aesp_designs}} designs are estimated.

[[FIG:figures/supplement/SR6_response_curves.png|165]]

**[[SF#resp_curves]] | Predicted yield response to N in three areas.** **a**, Areas: survey plots within 60 km of Mzimba (North), Lilongwe (Central) and Zomba–Machinga (South). **b**, Predicted maize yield (kg ha^^−1^^) against N rate, mean over the area's plots (up to 400 per area), with 95% bands from {{s50_exp_draws}} draws of the model. Ticks on the x axis, the observed N rates of all plots within {{curve_radius_km}} km of the area's centre (not only the sampled plots of the curve), one tick per plot at the centre of its {{curve_n_step}} kg N ha^^−1^^ bin; where they are sparse, the curve rests on few plots. Model: log(yield) = b~~0~~ + b~~1~~B + c~~1~~R + c~~2~~R^^2^^ + c~~3~~CV + d~~1~~B×R + d~~2~~B×CV + seed type + organic fertilizer + log plot area + f*t*, with B = 1 − exp(−N/k), k = {{shape_k}} kg N ha^^−1^^, R January–March rainfall, CV the coefficient of variation of its nine dekads and *t* the survey year, a spatial random field and a spatially varying slope of B (district locations). Predictions are back-transformed per plot and then averaged; survey year held at {{s50_year_held}}. Grey, seasons without El Niño (mean rainfall of 2010, 2013 and 2019); dark red, El Niño seasons (2016 and 2024). Solid lines, today; dashed lines, 2050 SSP2-4.5 rainfall (CHC-CMIP6 daily change factors [ref: Williams et al. 2024 CHC-CMIP6 — to add]); in 2050 El Niño seasons, the coefficient of variation is that of each cell's {{s50_cv_pct}}th percentile. One scenario; other weather variables and management held at present values; El Niño frequency unchanged.

[[FIG:figures/report/R23_3_response_shapes.png|165]]

**[[SF#resp_shapes]] | Predicted yield response to N for three response shapes.** Same areas, data and terms as [[SF:resp_curves]], for a quadratic response, the exponential rise to a plateau of [[SF:resp_curves]] (1 − exp(−N/k), k = {{shape_k}} kg N ha^^−1^^), and a linear response with a plateau; today's rainfall without El Niño (blue) and with El Niño (orange); 95% bands. The exponential shape fitted best (AIC {{shape_dAIC_quad}} lower than the quadratic) and the linear-plateau worst (AIC {{shape_dAIC_lp_vs_quad}} higher than the quadratic). In all three shapes and areas, El Niño rainfall lowered the predicted yield without N by {{shape_y0_min}}–{{shape_y0_max}} kg ha^^−1^^ and left AE at 60 kg N ha^^−1^^ within {{shape_ae_absmax}} kg kg^^−1^^ of its value without El Niño.

[[FIG:figures/supplement/SR6b_curves_2050_shapes.png|165]]

**[[SF#curves_2050_shapes]] | Predicted yield response to N today and in 2050, exponential form and spatial random forest.** Same three areas and plots as [[SF:resp_curves]]. Top row, exponential response (rise to a plateau, 1 − exp(−N/k), k = {{shape_k}} kg N ha^^−1^^; spatial model of log yield as in [[SF:resp_shapes]]); 95% bands from {{s50_exp_draws}} draws of the model. Bottom row, spatial random forest of yield (kg ha^^−1^^) of Fig. 8; bands, 2.5th to 97.5th percentiles of predictions from {{s50_rf_boot}} refits on bootstrap resamples of spatial blocks. A refit band shows the spread of the refits, not a confidence interval centred on the curve, and can sit off-centre. Grey, seasons without El Niño; dark red, El Niño seasons. Solid lines, today (mean of 2010, 2013 and 2019 without El Niño; of 2016 and 2024 with El Niño); dashed lines, 2050 SSP2-4.5 rainfall (January–March rainfall {{s50_rain_min}}–{{s50_rain_max}}% above today's). 2050 El Niño: 2050 rainfall of the El Niño seasons, with each cell's coefficient of variation of dekadal January–March rainfall set to the {{s50_cv_pct}}th percentile of its observed seasons ({{s50_cv_2050_en_min}}–{{s50_cv_2050_en_max}}, against {{s50_cv_now_en_min}}–{{s50_cv_now_en_max}} today with El Niño). Survey year held at {{s50_year_held}} in both forms and in both periods (a forest cannot extrapolate time), so the exponential curves lie about {{s50_exp_offset_pct}}% below those of [[SF:resp_shapes]] (year at 2017). At 100 kg N ha^^−1^^, 2050 El Niño differs from today without El Niño by {{s50_exp_enx_min}}% to {{s50_exp_enx_max}}% (exponential) and {{s50_rf_enx_min}}% to {{s50_rf_enx_max}}% (forest). The forest curves are stepped because a forest predicts piecewise-constant values.

[[FIG:figures/supplement/SR10_dumbbells_trials_2010on.png|165]]

**[[SF#dumbbells_2010on]] | Sources against nearby national-survey plots, trials from 2010 on.** As Fig. 1b, with trials harvested before 2010 and trials without a harvest year left out, and the nearby IHS plots (EAs within {{match_radius_km}} km, same region, 2010–2019) recomputed from the sites of the remaining trials. Median N rate, yield and PFP-N with 95% CI. On-farm trials, {{near10_onfarm_plots}} plots; on-station trials, {{near10_onstation_plots}} plots. Crop-cut surveys as in Fig. 1 of the main text. {{aidi_area_note}}

[[FIG:figures/report/Fig1b_zeroN.png|165]]

**[[SF#zero_n]] | Sources against nearby national-survey plots, plots with 0 N added.** As Fig. 1b (circles: plots with {{n_window_lo}}–{{n_window_hi}} kg N ha^^−1^^). Triangles, median yield of plots that received 0 N and its 95% CI: filled, the source; open, IHS plots with 0 N within 20 km of its sites. N rate and PFP-N are not defined for these plots. All 0 N plots of each source are drawn; some trial plots with 0 N received P, manure or *Gliricidia*. Without these, the median is {{zn_ofs}} kg ha^^−1^^ on farm ({{zn_ofs_n}} plots) and {{zn_oss}} on station ({{zn_oss_n}} plots) ([[ST:zero_n_sources]]).

[[FIG:figures/supplement/SR11_subsidy_maps.png|165]]

**[[SF#subsidy_maps]] | Distribution of subsidized fertilizer, 2010–2024.** **a**, Subsidized fertilizer (kg of product) per farm household in each district, divided by the national mean of the same wave; below 1, less than the national mean. Districts with fewer than 30 farm households in the wave are grey. **b**, Subsidized fertilizer per farm household by region. **c**, Share of farm households that bought subsidized fertilizer. Bars, 95% CI (bootstrap of EAs). Survey-weighted; Farm Input Subsidy Programme in 2010–2019, Affordable Inputs Programme in 2024; the 2013 wave (IHPS) is not designed to represent districts. The order of districts was similar between waves from 2010 to 2019 (rank correlations {{sub_rank_old_min}}–{{sub_rank_old_max}}) but not between these waves and 2024 ({{sub_rank_new_min}} to {{sub_rank_new_max}}). In official records of the 2023/24 season, {{sub_off_Central}}% of beneficiaries were in the Central Region and {{sub_off_South}}% in the South [@ombudsman2024aip], close to the shares of fertilizer in the 2024 survey ({{sub_share_kg_Central_2024}}% and {{sub_share_kg_South_2024}}%) ([[ST:subsidy_region]]).

[[FIG:figures/report/RV21_nue_probability.png|165]]

**[[SF#nue_probability]] | Share of plots that reach a given efficiency of N.** Share of plots at or above each value of PFP-N (left) and AE (right). **a**, **b**, By source. **c**, **d**, National cross-sections by region. **e**, **f**, By survey wave. Bars, 95% CI (bootstrap over EAs, crop-cut sites or trials); lines only join the points of a group. AE of trials, against the mean yield without N of the same trial; AE of survey plots, against the yield predicted at N = 0 by the spatial random forest, for plots with at least {{pr_ae_min_n}} kg N ha^^−1^^, so it carries the noise of single-plot yields. Crop-cut fields have no paired yield without N. Sources differ in N rate, which itself affects PFP-N ([[ST:nue_probability]]).

[[FIG:supplement/SR9_love_plot.png|165]]

**[[SF#love_plot]] | Comparability of fertilized and unfertilized plots.** Standardized mean difference (SMD, fertilized minus unfertilized, divided by the pooled standard deviation) of each covariate, raw, within EA, after propensity-score matching and after entropy balancing, for 2010–2019 and 2024. Balancing set: plot area, organic manure, seed type and region; added plot variables: seed rate, number of weedings, weeks to first weeding, farmer-rated soil quality, soil type, erosion, slope and wetland (diagnostic only). Vertical lines, SMD = 0 and |SMD| = {{smd_band_similar}} and {{smd_band_different}}; points beyond the axis limits are drawn at the edge. The 2024 wave records neither soil quality nor soil type, and 2010 has no weeding question; within EA in 2024 means within district. Plots lacking a covariate leave only that covariate's SMD ({{cmp_missing_seed_1019}} plots without a seed rate in 2010–2019 and {{cmp_missing_seed_24}} in 2024).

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

[[ST#pfp_windows]]. PFP-N (median and interquartile range) of national-survey and crop-cut plots within ±15% of each N rate, and of trials at their tested rates. {{aidi_area_note}}

[[ST#burke_type]]. Robustness check, not drawn in Fig. 8 ([[SN:prodfn]]): approximate agronomic efficiency and marginal product of N from a quadratic production function with a soil-carbon threshold and EA effects, in the style of Burke et al. (2022, World Development): by wave in the cross-sections and pooled within panel households, with 95% CI from 200 EA bootstrap resamples and the soil-carbon threshold.

[[ST#stoten_loo]]. Slope of the published Malawi series when each study is omitted.

[[ST#stoten_zero]]. Straight line through the published Malawi series: slope, year at which it reaches zero response (95% interval from 10,000 draws of the line coefficients) and value predicted for 2024, for all seven points and without the earliest studies.

[[ST#ae]]. Approximate agronomic efficiency of N in the surveys (three estimators, by wave and pooled; unfertilized plots as the zero-N counterfactual).

[[ST#ae_spatial]]. Agronomic efficiency under five spatial matching designs with soil covariates.

[[ST#ae_drought]]. Approximate agronomic efficiency of N in the El Niño waves (2016, 2024) and in the other waves, by estimator, and linear trend in AE across waves.

[[ST#unfert]]. Yields and organic fertilizer use on unfertilized and fertilized plots, by survey wave.

[[ST#trial_ae_season]]. Agronomic efficiency in trials by season.

[[ST#harvest_units]]. Harvest units and conversion route by survey wave.

[[ST#carob_studies]]. CAROB data sets for maize in Malawi used for trial agronomic efficiency and source comparisons: data set, title, authors, publication, design, on-farm or on-station, rows, fertilized and zero-N rows, licence.

[[ST#oxcart_options]]. Unshelled ox-cart harvests: survey-weighted trends of PFP-N, yield and N rate by region under five options (D, {{oxcart_grain_kg_main}} kg of grain per cart, main; A, World Bank factor times the shelling ratio; B, unshelled ox-cart harvests dropped; {{oxcart_check_kg_low}} and {{oxcart_check_kg_high}} kg per cart), plots by region and wave, and grain per cart implied by same-EA neighbours by region.

[[ST#burke_threshold]]. Production-function AE with the soil-carbon threshold estimated by grid search or fixed at {{pf_fixed_hi}} g kg^^−1^^ (no estimate at {{pf_fixed_lo}} g kg^^−1^^: fewer than 50 plots below it in every wave).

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

[[ST#sources_region]]. Table 1 by region: plots, sites, trials and median N rate, yield and PFP-N (95% CI) of each source, and of IHS plots within {{match_radius_km}} km of its sites in the same region.

[[ST#dumbbells_2010on]]. Sources against IHS plots within {{match_radius_km}} km, with trials harvested before 2010 and undated trials left out (numbers behind [[SF:dumbbells_2010on]]).

[[ST#matched_counts]]. IHS plots and EAs within {{match_radius_km}} km of each source's sites, same region, by survey wave.

[[ST#seed_drops]]. Plots leaving the covariate-adjusted models, by wave: seed rate outside {{seed_rate_min}}–{{seed_rate_max}} kg ha^^−1^^ (set to missing), seed quantity not convertible to kilograms, another covariate missing.

[[ST#ae_comparability]]. Standardized mean differences between fertilized and unfertilized plots, by covariate, stage and period (numbers behind [[SF:love_plot]]).

[[ST#ae_extended]]. Approximate AE with seed rate, weedings, soil quality and erosion added to the balancing set, and with the original set on the same plots, by wave and pooled.

[[ST#trial_ae]]. Agronomic efficiency in trials: median over all trials with a zero-N control and bootstrap 95% CI, numbers of dated and undated trials, years covered, by setting.

[[ST#rf_trend]]. Trend of PFP-N from the spatial random forest: SHAP-year slope (main) and prediction ratio (check), with 95% CI from the spatial-block bootstrap; forest fit and settings; SHAP of survey year by wave.

[[ST#rf_ae]]. Approximate AE of N from the spatial random forest of yield, by wave and pooled, in kg ha^^−1^^ (main) and from log yield (check), with 95% CI from the spatial-block bootstrap; plots used and dropped, forest fit.

[[ST#rf_shap_n]]. SHAP value of the N rate in the forest of yield (kg ha^^−1^^), by N-rate bin and wave: plots, mean and 5th and 95th percentiles (blank where a bin has fewer than five plots).

[[ST#curves_2050_shapes]]. Predicted yield against N rate today and in 2050, exponential form and spatial random forest, by area and scenario (numbers behind [[SF:curves_2050_shapes]]); rainfall and dekadal CV of each scenario; model coefficients and settings.

[[ST#aidi_filter]]. AIDI 2023/24 crop cuts: fields read, left out and counted at each filtering step.

[[ST#aidi_measured]]. Crop-cut surveys: plots, sites and median N rate, yield and PFP-N by survey (EiA 2022/23, AIDI 2023/24, pooled), for all yields, measured yields only and ratio-estimated yields only. {{aidi_area_note}}

[[ST#aidi_area]]. AIDI 2023/24 crop cuts with the N rate expressed on the farmer-reported maize field size (main) and on the GPS-traced area (sensitivity): fields with an N rate of {{n_window_lo}}–{{n_window_hi}} kg N ha^^−1^^ and a yield above zero on each area, both rows taken from the fields kept after the yield cap and the N cap and missing-value rules applied to the N rate on the reported size, sites, and median N rate, yield and PFP-N with 95% CI (cluster bootstrap over sites, as in Table 1); and checks of the GPS traces for all Malawi fields, the fields kept after the yield and N caps and the analysed fields: number of fields whose GPS area is below {{a3_band_lo}} or above {{a3_band_hi}} times the reported size, median ratio (interquartile range), traces whose boundary crosses itself, and points per trace.

[[ST#model_choice]]. Choice of the yield model for the spatial-model counterfactual: for each model (M1 baseline, M5 benchmark, candidates M2–M4 and M6), its label, root mean squared error of spatial-block cross-validation on withheld fertilized plots (kg ha^^−1^^; models fitted to fertilized plots only, column fit_sample, plots in the fit n_fit), failed blocks, out-of-fold bias on unfertilized plots (kg ha^^−1^^ and % of the observed mean), whether it is tied within {{mc_tol_pct}}% of the lowest RMSE, the rule applied and the model chosen; the tie-break target used and the model that each of the three targets would choose (unfertilized plots, unfertilized plots reweighted to fertilized plots, fertilized plots at observed N); the model used for the response curves; the cross-validated R^^2^^ (1 − SSE/SST of the out-of-fold predictions) over all plots, over fertilized plots and over unfertilized plots (where the predictions are extrapolations); and, for the sdmTMB models M2–M4, whether the full-sample fit passed all convergence checks of sdmTMB::sanity() and which checks failed (not applicable to the other models).

[[ST#oof_bias]]. Out-of-fold prediction bias of each yield model (mean predicted − observed yield, kg ha^^−1^^ and % of the observed mean, with RMSE) on unfertilized plots, on unfertilized plots reweighted by entropy balancing to resemble fertilized plots (with effective sample size) and on fertilized plots at their observed N rate, pooled, by survey wave and by region. The models were fitted to fertilized plots only, so the biases on unfertilized plots measure the extrapolation of the fitted N response to zero N. The reweighted target uses the pooled entropy-balancing weights in every wave and region (no per-group rebalancing).

[[ST#model_ae]]. Spatial-model counterfactual AE of N by survey wave and pooled: chosen model with 95% CI from parameter draws (main) and the other candidate models and the forest benchmark M5 (which cannot extrapolate below the lowest fitted N), all fitted to fertilized plots only with the zero-N yield extrapolated (column fit_sample) (sensitivity, point estimates), with plots, method of the interval, whether the sdmTMB refit passed sdmTMB::sanity() (and the failed checks) and a note on which interactions of N each model contains (survey year enters every model except the random forest only additively, so none of them can show a change of the N response over time; for a parametric pick, the interval treats plots as independent, with no clustering by EA); settings, run times and AE diagnostics (median AE, ratio of mean gain to mean N, share of plots with negative AE).

[[ST#causal_forest]]. Causal forest: average partial effect of N (kg kg^^−1^^) by survey wave and pooled, with standard error and 95% CI, estimand, trees and clusters; plots and the forest's calibration test.

[[ST#slope_level]]. Level or slope: tests and AIC of four nested models (one response; level; slope; both) for six soil and management factors, with N linear, with the square root of N and in percent (log yield); plots and plots with 0 N; Holm correction over the six factors.

[[ST#slope_level_est]]. Differences between classes in yield without N and in the response to N: each factor alone, within communities, and with six factors together, with 95% CI (Fig. 9d).

[[ST#slope_level_wave]]. Differences in level and slope by survey wave, for soil quality, erosion and seed rate.

[[ST#slope_level_trials]]. Level and slope in the trials that cross a practice with N and keep a zero-N plot (Fig. 9e).

[[ST#ae_by_class]]. Approximate AE within classes of farmer-rated soil quality and erosion (Fig. 8b).

[[ST#trend_soil]]. Trend of PFP-N from the main model with and without farmer-rated soil quality and erosion, on the same plots.

[[ST#zero_n_sources]]. Median yield of plots with 0 N by source, against national-survey plots with 0 N within 20 km; all 0 N plots and strict controls (numbers behind [[SF:zero_n]]).

[[ST#nue_probability]]. Share of plots at or above given values of PFP-N and AE, by source and, for the national cross-sections, by region and survey wave, with 95% CI (numbers behind [[SF:nue_probability]]).

[[ST#subsidy_region]]. Subsidized fertilizer by region and survey wave: share of farm households reached, quantity of product and of N per farm household, share of the national quantity and of farm households, with 95% CI; quantity per farm household by district (numbers behind [[SF:subsidy_maps]]).
