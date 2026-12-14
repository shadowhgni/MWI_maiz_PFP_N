% style: elsevier
% title: Personal report
% wordcount:

**Personal working report, not for circulation. 14 December 2026 (second round; the round of 13 December follows from Section 1).**

# PFP-N of maize in Malawi, 2010–2024: everything behind the revisions of 13 and 14 December 2026

D-G J M Hougni (with Claude Code as coding assistant)

This report is for my own understanding. It gathers every result of the revision round that followed my comments of 10 December on the Nature Food draft, including the tests that will not appear in the paper or in the CGSpace report. Section 1 says what changed and why. Sections 2–8 go through each block of analysis. Annex A holds every result table produced by the pipeline (all files in `pfpn_manuscript/tables/`), and Annex B every figure and map (all PNG files in `pfpn_manuscript/figures/`, including supplementary and check figures).

# 0. Second round, 14 December 2026

My questions and decisions of 14 December, and what was done for each. Decisions are logged in `decisions/2026-12-14_03h_revision_decisions.md`.

## 0.1 Burke et al. 2022 (STOTEN) Fig. 2: what it mixes, and whether the authors warned about it (decision 1A)

**What the series mixes.** I read the STOTEN article (Burke, Snapp, Peter, Jayne 2022, *Sci. Total Environ.* 155758) and the World Development article behind its last point (Burke, Jayne, Snapp 2022, *World Dev.* 105792). The Fig. 2 caption calls the values "estimates of the average product of N on maize (kgs of maize produced per kg of N) on farmer-managed fields". The values are not average products. They are increments from regressions, closer to AE-N or to the marginal physical product (MPP, the extra grain from the last kilogram of N). Footnotes a and b say that two values were "not computed by original authors": the synthesis authors derived them from coefficients on fertilizer with an assumed N content (Holden and Lunduka: equal urea and 23:21:0 shares). Footnote c says an intercrop/monocrop average was weighted at 41.7%; footnotes d and e say negative values were not shown. The seven points also differ in sample (national, district, research panel), in harvest measurement (farmer recall vs crop cuts) and in estimator (yield functions, production functions with soil thresholds, simple comparisons).

**Disclaimers by the authors.** STOTEN says the trend "would be less steep if not for this latest estimate" and that it is "important to see whether these results can be corroborated". The World Development article mentions three caveats: recall-based and crop-cut yields could differ; researcher-managed plots give higher responses; and a well-managed subsample gives more than three times the average (but drops more than 80% of plots). **Neither article warns that it compares increments of different kinds or average products with marginal ones.** The other chatbot's point is right in substance, with one correction: for the last point, MPP and AE differ little (see below), so the problem with that point is not MPP versus AE but the estimate itself.

**Why the last point is implausible (my argument, decision 1A).** From the World Development Table 1 (means by region and season):

| Region, season | Yield (kg/ha) | N rate (kg/ha) | Mean yield ÷ mean N (kg/kg) |
|---|---|---|---|
| Central 2015 | 1,998 | 86.1 | 23.2 |
| Central 2016 | 2,246 | 75.9 | 29.6 |
| Central 2017 | 2,316 | 82.1 | 28.2 |
| Central 2018 | 2,279 | 63.0 | 36.2 |
| South 2017 | 1,843 | 37.7 | 48.9 |
| South 2018 | 1,800 | 43.9 | 41.0 |

(Ratio of means, not the mean of plot ratios, which the article does not give.) PFP-N does not fall between seasons. An AE of 2.06 kg/kg at the mean N rate (57.3 kg/ha on low-carbon plots, 66.3 on high-carbon plots, their Table 3) means that N adds about 120–135 kg/ha, so unfertilized plots would yield only about 6% less than fertilized ones. Their Fig. 6 (LOWESS of fertilized and counterfactual yields) shows the same gap of about 120–180 kg/ha. In the national surveys unfertilized plots yield about half as much as fertilized ones (Table A-R3_unfertilised_plots), and trials give AE of 20–32 kg/kg.

**Back-calculation from their Table 2 (for my understanding only; I do not trust these coefficients).** Their model is quadratic in N with interactions, estimated separately below and above a POXC threshold of 288.73 mg/kg (n = 851 and 2,071 plots). Main terms: N 2.5 (low POXC) and 1.4 (high), N² −0.003 in both. With the main terms only, AE at the mean rate = b~1~ + b~2~N̄ = 2.5 − 0.003 × 57.3 = 2.33 (low POXC) and 1.4 − 0.003 × 66.3 = 1.20 (high); MPP = b~1~ + 2b~2~N̄ = 2.16 and 1.00. Adding the interaction terms (N × early weeding 2.6 / −0.1, N × continuous maize 1.4 / 0.8, N × weedy −4.7 / 0.1) at the sample shares gives AE 3.1 / 1.7 and MPP 2.9 / 1.5, weighted 2.1 / 1.9, which reproduces their reported mean of 2.06. So the quantity they report is an average effect, and its marginal version is only about 10% lower.

**What a Burke-type model gives on the national surveys (`03g_burke_type.R`).** Same structure as far as the surveys allow: yield = b~1~N + b~2~N² + improved seed + organic fertilizer + log area + Jan–Mar rainfall + EA effects, separately in two soil regimes. The surveys have no POXC, so I used SoilGrids soil organic carbon (0–5 cm) and chose the threshold the way they did, by minimizing the pooled residual sum of squares over the 15th–85th percentiles: 15.6 g/kg (6,432 plots below, 7,842 above). AE and MPP averaged over fertilized plots; 95% CI from 200 EA bootstrap resamples. 2,881 plots without a location were dropped (logged).

`fixest::feols(yield ~ N + N2 + improved + OM_used + log_area + rain100 | ea_w, data = d_round_regime, weights = ~w_cs)`

| Round | AE-N (95% CI) | MPP | Plots (fertilized) |
|---|---|---|---|
| 2010 | 9.48 (7.85–11.07) | 9.27 | 3,816 (2,807) |
| 2013 | 8.94 (6.49–11.53) | 8.42 | 1,506 (1,136) |
| 2016 | 9.92 (8.38–11.72) | 8.95 | 2,893 (1,885) |
| 2019 | 10.31 (8.44–11.67) | 10.12 | 2,160 (1,374) |
| 2024 | 10.24 (8.56–11.79) | 10.48 | 3,899 (2,828) |
| Panel, correlated random effects, pooled | 7.44 (5.77–8.76) | 7.22 | 4,276 (3,151) |

This is "what Burke et al. could have reported" with national data and their method: about 9–10 kg/kg, no decline, and MPP close to AE. It is now the fourth method in Fig. 8 (yellow). Tables A-B1_burke_type_ae, A-B1_burke_type_coefs, A-B1_burke_type_threshold.

**Fig. 7c removed** (decision 1A). The leave-one-out slopes stay in Supplementary Table [stoten_loo] and in one sentence of the text.

## 0.2 "AE-N from this study" is an approximation

Everywhere (text, captions, axis titles), our survey AE-N is now called *approximate*: the yield the fertilized plots would have had without N is not observed; comparable unfertilized plots stand in for it (a counterfactual zero-N yield). The same holds for the Burke-type estimate, which extrapolates the fitted function to N = 0.

## 0.3 Why AE-N looked as if it rose sharply in Fig. 7a but gently in Fig. 8

The numbers are the same (8.1 in 2010 to 10.8 in 2024, unadjusted regression). Fig. 7a spans 40 years on the x axis (1985–2025) and 0–25 on the y axis, so 14 years take a third of the width and the rise looks steep. Fig. 8 spans only the five survey rounds on a categorical axis and 0–33 on the y axis (to include the trial bands), so the same rise looks gentle. Nothing differs but the frame.

## 0.4 Figure changes

- Fig. 1a: points coloured by survey year (circles: EAs, 2010–2019; triangles: districts, 2024), no PFP-N.
- New Fig. 2 (`04d_figures_descriptive_maps.R`): 5 × 3 maps of the median N rate, yield and PFP-N per round. EA medians (2024: district medians) interpolated with a thin-plate spline (TPS: a smooth surface that bends as little as possible while passing near the points; `fields::Tps`, smoothing chosen by generalized cross-validation) fitted to log medians weighted by plots, back-transformed, masked to MapSPAM maize and 60 km. One colour scale per variable. 2024 has only 27 district locations, so its surfaces are smoother. National medians: N rate 58.6, 66.6, 56.8, 61.5, 60.9 kg/ha; yield 1,334, 1,324, 1,039, 1,352, 1,123 kg/ha; PFP-N 21.7, 21.7, 17.6, 21.7, 20.3 kg/kg (2010 to 2024). The surfaces are saved as tif next to the figure.
- Old Fig. 2 (PFP-N by round) is now Fig. 3. The controlled-trend figure (old Fig. 3) moved to the Supplement (SR5; decision 3A); −2.2% per year stays in the text.
- Fig. 7b: national surveys drawn as a line with an interquartile band; crop cuts and trials keep points with bars.
- Fig. 8: fourth method (Burke-type production function).

## 0.5 Yield response to N in three areas, now and in 2050 (scripts 01g, 03f, 04e; Fig. SR6)

**Important (placeholder).** The Climate Hazards Center server that holds the CHC-CMIP6 2050 rainfall change factors could not be reached on 14 December (10 attempts, no file). As you asked, the 2050 curves use *today's* rainfall for now (config `rain2050: use_placeholder: true`). They therefore lie exactly on today's curves. Every output table says so in the column `future_basis`. When the server answers: set `use_placeholder: false`, then re-run `01g`, `03f`, `04e` (the cross-validation is reused, about 3 minutes in total) and rebuild this report.

**Question.** In three areas of 60 km radius (North: Mzimba; Central: Lilongwe; South: Zomba–Machinga), how does maize yield respond to N in seasons without El Niño (2010, 2013, 2019) and with El Niño (2016, 2024), now and in 2050? And which of the mechanisms in van Ittersum et al. 2025 (Global Food Security 45:100857, Fig. 2) do we see?

**Sample.** Cross-section plots (no panel duplicates), sole maize, yield and area > 0, fertilized plots that pass ladder level L4 plus all unfertilized plots: 16,613 plots (11,622 fertilized, 4,991 unfertilized), all five rounds.

**Rainfall.** Total January–March rainfall (mm) and its dekadal coefficient of variation (CV: standard deviation of the nine 10-day totals divided by their mean; high CV = uneven rain), from CHIRPS dekadal rasters at the 0.05° cell of each plot, read from raster. Round means (L4 plots): 686 mm (2010), 568 (2013), 545 (2016), 784 (2019), 579 (2024); `tables/S_rain2050_by_round.csv`.

**Model choice (`decide-by-evidence`, criterion fixed first: lowest error on held-out areas).** Five models were compared by spatial-block cross-validation (the plot locations cut into 10 geographic blocks with k-means; each block predicted by a model fitted on the other nine, so a model cannot do well by memorizing nearby plots). Error = root mean squared error (RMSE, kg/ha). You asked for "spatial RF or sdmTMB with spatially varying coefficients", so the choice was among M3, M4 and M5; M1 and M2 stay as baselines.

| Model | What it is | RMSE (kg/ha) | vs best |
|---|---|---|---|
| M3 | sdmTMB, spatial field + spatially varying N slope, district locations | 1,138.6 | best, **chosen** |
| M5 | random forest (`ranger`) with coordinates | 1,139.8 | +0.1% |
| M1 | linear model with region effects | 1,143.0 | +0.4% |
| M2 | sdmTMB, spatial field only | 1,175.6 | +3.3% |
| M4 | as M3, at EA locations | 1,176.8 | +3.4% |

The differences are small: all models predict yield about equally badly (yields vary a lot between neighbouring plots). M3 was kept because it is the best and, unlike the forest, gives parameter uncertainty for the curves. Table A-RC1_model_choice; decision log rows R2-T1 and R2-T2.

**Model M3.** Yield of plot *i* (kg/ha):

yield = b0 + b1·N + b2·N²/100 + b3·R + b4·R² + b5·CV + b6·N·R/100 + b7·N·CV/100 + b8·improved + b9·OM_used + b10·log(area) + b11·t + ω(s) + ζ(s)·N + ε

- N: N rate, kg/ha (survey); R: Jan–Mar rainfall /100 mm (CHIRPS raster); CV: dekadal rainfall CV (CHIRPS raster); improved: improved seed (0/1, survey); OM_used: manure or compost (0/1, survey); area: plot area, ha (survey, GPS when available); t: (year − 2017)/10, a linear time trend per decade.
- ω(s): a smooth spatial field (unexplained differences between places); ζ(s): a spatial field on the N slope (the response to N differs by place); both on a mesh of district-mean locations (cutoff 10 km).

```r
mesh <- sdmTMB::make_mesh(d, c("X", "Y"), cutoff = 10)
m <- sdmTMB::sdmTMB(yield ~ N + N2 + R + R2 + CV + NR + NCV + improved + OM_used + log_area + t,
                    data = d, mesh = mesh, spatial = "on", spatial_varying = ~ 0 + N)
```

Main coefficients (Table A-RC2_coefficients): N 10.7 kg/kg (SE 1.9); N²/100 −0.54 (0.21); rain: yield at zero N rises with rain up to about 750 mm and falls beyond; N × rain −31.7 (14.1), so wetter seasons give a slightly *smaller* N slope; CV −221 (102); time −271 kg/ha per decade (19). `sdmTMB::sanity()` flags large standard errors for the intercept, CV and N × CV; the fit converged, and this comes from the kg/ha scale (logged as a warning).

**Curves.** For each area, up to 400 plots within 60 km were taken; for each plot, yield was predicted at N = 0 to 150 kg/ha with the rainfall of its cell averaged over the El Niño rounds or over the other rounds, then averaged over plots. Bands: 2.5–97.5% of 500 draws from the fitted model. Year set to 2017 (the middle of the series).

| Area (plots) | Season | Yield at N = 0 | Approx. AE-N at 60 kg N | Yield at N = 150 |
|---|---|---|---|---|
| North, Mzimba (376) | no El Niño | 836 | 8.2 | 1,992 |
| | El Niño | 793 | 8.5 | 2,000 |
| Central, Lilongwe (400) | no El Niño | 1,158 | 13.2 | 3,074 |
| | El Niño | 1,131 | 13.6 | 3,095 |
| South, Zomba–Machinga (400) | no El Niño | 747 | 7.3 | 1,766 |
| | El Niño | 681 | 7.8 | 1,776 |

El Niño minus no El Niño (95% interval), Table A-RC4_mechanisms:

| Area | Yield at N = 0 (kg/ha) | AE-N at 60 kg N (kg/kg) | Yield at N = 150 (kg/ha) |
|---|---|---|---|
| North | −43 (−67 to −19) | +0.3 (0.0 to 0.6) | +8 (−33 to 42) |
| Central | −27 (−55 to +1) | +0.3 (0.0 to 0.7) | +21 (−24 to 66) |
| South | −66 (−102 to −26) | +0.5 (0.0 to 1.0) | +10 (−57 to 73) |

**Which mechanism.** El Niño seasons lower the yield *without* N (the intercept) by 27–66 kg/ha, clearly in North and South, and leave the yield at 150 kg N unchanged; the N slope is, if anything, slightly steeper. So the curves move down at the low-N end and converge at high N: the drought acts on the yield that the soil supports, not on the return to N or on the attainable maximum. In the terms of van Ittersum et al. 2025 Fig. 2 this is the intercept (soil-supply) shift, not a slope or plateau change (I recorded it earlier as their panel b; please check the panel letter in the paper). Two cautions: (1) the effect is small, because the El Niño rounds had only about 17% less January–March rain than the others (round means 562 vs 679 mm nationally); (2) within 0–150 kg N the curves are almost straight (N² term small), so no plateau is reached and a plateau mechanism could not be seen even if it existed.

**Option C (personal report only; `figures/report/RC_trend2050.png`, Table A-RC5_curves_trend2050).** Same curves with today's rainfall but the time trend extended to 2050 (t = 3.3 decades). The whole curve drops by about 900 kg/ha in every area. At N = 0 the predicted yield becomes negative in North (−71 to −114) and South (−148 to −214); at 150 kg N it is 1,100 (North), 2,180–2,200 (Central), 870–880 (South). The negative values show that a straight-line time trend cannot be extended 26 years: it is shown only to make that point, not as a projection.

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
| Approximate AE-N | Our survey AE-N: the zero-N yield of fertilized plots is not observed and comparable unfertilized plots (or the fitted function at N = 0) stand in for it. |
| MPP | Marginal physical product of N: extra grain from the last kilogram of N (slope of the response curve at the applied rate). AE is the average slope from 0 to the applied rate. |
| POXC | Permanganate-oxidizable carbon, the labile soil carbon that Burke et al. measured on each plot; the surveys do not have it, so SoilGrids SOC replaces it. |
| CRE | Correlated random effects (Mundlak): a panel model with household means of the regressors added, close to household fixed effects. |
| TPS | Thin-plate spline: smooth interpolation surface between points (Fig. 2). |
| SVC | Spatially varying coefficient: a coefficient (here the N slope) that is allowed to change smoothly over the map in sdmTMB. |
| CHC-CMIP6 | Climate Hazards Center product: daily change factors of rainfall for 2050 under SSP2-4.5, from CMIP6 climate models, on the CHIRPS grid. |
| SSP2-4.5 | "Middle of the road" emission scenario used for 2050. |
| `rain_JFM`, `dekcv_JFM` | Total January–March CHIRPS rainfall (mm, sum of nine dekads) and the CV of the nine dekads; `_2050` suffix = after applying the 2050 change factors. |
| `B1_`, `RC1`–`RC5` (table prefixes) | Burke-type production function (03g) and response-curve model (03f). |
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

## 10.7 Second round, 14 December (scripts 03g, 03f, 04d, 04e)

| # | Model | Changed vs row above | Result | Verdict |
|---|---|---|---|---|
| 94 | Burke-type: `feols(yield ~ N + N2 + improved + OM_used + log_area + rain100 \| ea_w)`, per round and SOC regime, CS | (reference: production function instead of comparison) | AE 9.48 (2010) → 10.24 (2024); MPP 9.27 → 10.48 | no decline |
| 95 | Burke-type, panel CRE with round effects | design: panel, pooled | AE 7.44 (5.77–8.76); MPP 7.22 | lower than CS, positive |
| 96 | Threshold search, SOC 15th–85th percentile | (how the regimes were set) | 15.6 g/kg minimizes the pooled SSE | — |
| 97 | Response curves, model choice: M1–M5 by 10-block spatial CV | (new analysis) | M3 1,138.6; M5 +0.1%; M1 +0.4%; M2 +3.3%; M4 +3.4% | M3 kept (owner's candidates M3–M5) |
| 98 | M3 `sdmTMB(yield ~ N + N2 + R + R2 + CV + NR + NCV + improved + OM_used + log_area + t, spatial_varying = ~0 + N)` | fitted on all 16,613 plots | N 10.7 (SE 1.9); N×R −31.7; t −271 kg/ha per decade | sanity(): large SE warnings (scale) |
| 99 | Curves, El Niño vs no El Niño, 3 areas | scenario contrast | intercept −27 to −66 kg/ha; AE60 +0.3 to +0.5; yield at 150 kg N unchanged | intercept shift |
| 100 | 2050 curves | rainfall = today (placeholder) | identical to now | to redo with CHC-CMIP6 |
| 101 | Option C: time trend to 2050 | t = 3.3 decades | about −900 kg/ha at all N; negative at N = 0 in North and South | linear trend not extrapolable |

# 11. Open points

1. Serenje data: project name and permission to cite.
2. Fertilizer real prices (PPP 2021): needs the World Bank Pink Sheet workbooks downloaded (about 2 MB).
3. 2023/24 Malawi drought: no peer-reviewed Malawi source; text cites southern Africa (Mugiyo 2023; Mulungu 2026).
4. Burke et al. 2022: the estimators of Chirwa and Dorward 2013 and Ricker-Gilbert and Jayne 2017 are not checked in the originals.
5. Eight main figures are over the Nature Food limit of six display items.
6. Whether the response-curve figure (SR6) becomes main Fig. 3a, and which figure then goes to the Supplement.
7. Burke et al. 2022 World Development: the exact sample means of the interacted variables are not in the article; the back-calculation with interactions reproduces their mean of 2.06 but rests on my reading of their Table 2 signs.

# Annex A. All result tables

Numbers rounded to three significant digits. Table names are the csv file names in `pfpn_manuscript/tables/`.

**Table A-area_rules_summary.**  File `tables/area_rules_summary.csv`, 72 rows.

| source | rule | plots | share pct |
|---|---|---|---|
| IHPS_2010 | R2 GPS kept (GPS yield plausible) | 35 | 5.27 |
| IHPS_2010 | R2 both implausible: GPS kept, flagged | 3 | 0.45 |
| IHPS_2010 | R2 reported area replaces GPS | 17 | 2.56 |
| IHPS_2010 | R3 cap: maize yield > cap | 2 | NA |
| IHPS_2010 | R3 cap: plot area > cap | 0 | NA |
| IHPS_2010 | agree or GPS only: unchanged | 548 | 82.5 |
| IHPS_2010 | no GPS: reported area | 61 | 9.19 |
| IHPS_2013 | R2 GPS kept (GPS yield plausible) | 40 | 6.49 |
| IHPS_2013 | R2 both implausible: GPS kept, flagged | 6 | 0.97 |
| IHPS_2013 | R2 reported area replaces GPS | 36 | 5.84 |
| IHPS_2013 | R3 cap: maize yield > cap | 11 | NA |
| IHPS_2013 | R3 cap: plot area > cap | 0 | NA |
| IHPS_2013 | agree or GPS only: unchanged | 478 | 77.6 |
| IHPS_2013 | no GPS: reported area | 56 | 9.09 |
| IHPS_2016 | R2 GPS kept (GPS yield plausible) | 71 | 6.58 |
| IHPS_2016 | R2 both implausible: GPS kept, flagged | 10 | 0.93 |
| IHPS_2016 | R2 reported area replaces GPS | 21 | 1.95 |
| IHPS_2016 | R3 cap: maize yield > cap | 1 | NA |
| IHPS_2016 | R3 cap: plot area > cap | 0 | NA |
| IHPS_2016 | agree or GPS only: unchanged | 888 | 82.3 |
| IHPS_2016 | no GPS: reported area | 89 | 8.25 |
| IHPS_2019 | R2 GPS kept (GPS yield plausible) | 84 | 10.5 |
| IHPS_2019 | R2 both implausible: GPS kept, flagged | 15 | 1.88 |
| IHPS_2019 | R2 reported area replaces GPS | 27 | 3.38 |
| IHPS_2019 | R3 cap: maize yield > cap | 7 | NA |
| IHPS_2019 | R3 cap: plot area > cap | 0 | NA |
| IHPS_2019 | agree or GPS only: unchanged | 613 | 76.8 |
| IHPS_2019 | no GPS: reported area | 59 | 7.39 |
| IHPS_2024 | R2 GPS kept (GPS yield plausible) | 69 | 6.82 |
| IHPS_2024 | R2 both implausible: GPS kept, flagged | 8 | 0.79 |
| IHPS_2024 | R2 reported area replaces GPS | 23 | 2.27 |
| IHPS_2024 | R3 cap: maize yield > cap | 69 | NA |
| IHPS_2024 | R3 cap: plot area > cap | 0 | NA |
| IHPS_2024 | agree or GPS only: unchanged | 739 | 73.1 |
| IHPS_2024 | no GPS: reported area | 172 | 17 |
| LSMS_1003_2010-2011 | R2 GPS kept (GPS yield plausible) | 147 | 4.61 |
| LSMS_1003_2010-2011 | R2 both implausible: GPS kept, flagged | 13 | 0.41 |
| LSMS_1003_2010-2011 | R2 reported area replaces GPS | 57 | 1.79 |
| LSMS_1003_2010-2011 | R3 cap: maize yield > cap | 19 | NA |
| LSMS_1003_2010-2011 | R3 cap: plot area > cap | 0 | NA |
| LSMS_1003_2010-2011 | agree or GPS only: unchanged | 2897 | 90.8 |
| LSMS_1003_2010-2011 | no GPS: reported area | 76 | 2.38 |
| LSMS_2248_2013 | R2 GPS kept (GPS yield plausible) | 107 | 8.16 |
| LSMS_2248_2013 | R2 both implausible: GPS kept, flagged | 16 | 1.22 |
| LSMS_2248_2013 | R2 reported area replaces GPS | 70 | 5.34 |
| LSMS_2248_2013 | R3 cap: maize yield > cap | 15 | NA |
| LSMS_2248_2013 | R3 cap: plot area > cap | 1 | NA |
| LSMS_2248_2013 | agree or GPS only: unchanged | 1009 | 76.9 |
| LSMS_2248_2013 | no GPS: reported area | 110 | 8.38 |
| LSMS_2936_2016-2017 | R1 unit confusion not supported by production | 3 | 0.11 |
| LSMS_2936_2016-2017 | R2 GPS kept (GPS yield plausible) | 151 | 5.36 |
| LSMS_2936_2016-2017 | R2 both implausible: GPS kept, flagged | 21 | 0.75 |
| LSMS_2936_2016-2017 | R2 reported area replaces GPS | 55 | 1.95 |
| LSMS_2936_2016-2017 | R3 cap: maize yield > cap | 4 | NA |
| LSMS_2936_2016-2017 | R3 cap: plot area > cap | 0 | NA |
| LSMS_2936_2016-2017 | agree or GPS only: unchanged | 2301 | 81.7 |
| LSMS_2936_2016-2017 | no GPS: reported area | 285 | 10.1 |
| LSMS_3818_2019-2020 | R2 GPS kept (GPS yield plausible) | 178 | 8.31 |
| LSMS_3818_2019-2020 | R2 both implausible: GPS kept, flagged | 14 | 0.65 |
| LSMS_3818_2019-2020 | R2 reported area replaces GPS | 58 | 2.71 |
| LSMS_3818_2019-2020 | R3 cap: maize yield > cap | 11 | NA |
| LSMS_3818_2019-2020 | R3 cap: plot area > cap | 0 | NA |
| LSMS_3818_2019-2020 | agree or GPS only: unchanged | 1746 | 81.5 |
| LSMS_3818_2019-2020 | no GPS: reported area | 147 | 6.86 |
| LSMS_8507_2024-2025 | R1 unit confusion not supported by production | 3 | 0.07 |
| LSMS_8507_2024-2025 | R2 GPS kept (GPS yield plausible) | 254 | 6.2 |
| LSMS_8507_2024-2025 | R2 both implausible: GPS kept, flagged | 41 | 1 |
| LSMS_8507_2024-2025 | R2 reported area replaces GPS | 68 | 1.66 |
| LSMS_8507_2024-2025 | R3 cap: maize yield > cap | 261 | NA |
| LSMS_8507_2024-2025 | R3 cap: plot area > cap | 0 | NA |
| LSMS_8507_2024-2025 | agree or GPS only: unchanged | 2879 | 70.3 |
| LSMS_8507_2024-2025 | no GPS: reported area | 850 | 20.8 |

**Table A-B1_burke_type_ae.**  File `tables/B1_burke_type_ae.csv`, 12 rows.

| design | wave | measure | estimate | ci low | ci high | plots | fertilised | soc threshold |
|---|---|---|---|---|---|---|---|---|
| cross-section, EA effects | 2010 | AE-N (average effect) | 9.48 | 7.85 | 11.1 | 3816 | 2807 | 15.6 |
| cross-section, EA effects | 2010 | MPP (marginal product) | 9.27 | 8.05 | 10.4 | 3816 | 2807 | 15.6 |
| cross-section, EA effects | 2013 | AE-N (average effect) | 8.94 | 6.49 | 11.5 | 1506 | 1136 | 15.6 |
| cross-section, EA effects | 2013 | MPP (marginal product) | 8.42 | 6.78 | 10.3 | 1506 | 1136 | 15.6 |
| cross-section, EA effects | 2016 | AE-N (average effect) | 9.92 | 8.38 | 11.7 | 2893 | 1885 | 15.6 |
| cross-section, EA effects | 2016 | MPP (marginal product) | 8.95 | 7.82 | 10.2 | 2893 | 1885 | 15.6 |
| cross-section, EA effects | 2019 | AE-N (average effect) | 10.3 | 8.44 | 11.7 | 2160 | 1374 | 15.6 |
| cross-section, EA effects | 2019 | MPP (marginal product) | 10.1 | 9 | 11.4 | 2160 | 1374 | 15.6 |
| cross-section, EA effects | 2024 | AE-N (average effect) | 10.2 | 8.56 | 11.8 | 3899 | 2828 | 15.6 |
| cross-section, EA effects | 2024 | MPP (marginal product) | 10.5 | 9.43 | 11.6 | 3899 | 2828 | 15.6 |
| panel, correlated random effects | pooled 2010-2024 | AE-N (average effect) | 7.44 | 5.77 | 8.76 | 4276 | 3151 | 15.6 |
| panel, correlated random effects | pooled 2010-2024 | MPP (marginal product) | 7.22 | 6.16 | 8.29 | 4276 | 3151 | 15.6 |

**Table A-B1_burke_type_coefs.**  File `tables/B1_burke_type_coefs.csv`, 84 rows.

| regime | term | estimate | se | n | design | wave |
|---|---|---|---|---|---|---|
| low SOC | N | 9.85 | 1.26 | 1705 | cross-section | 2010 |
| low SOC | N2 | -0.00533 | 0.00638 | 1705 | cross-section | 2010 |
| low SOC | improved | 155 | 52.6 | 1705 | cross-section | 2010 |
| low SOC | OM_used | 110 | 78.7 | 1705 | cross-section | 2010 |
| low SOC | log_area | -170 | 44.6 | 1705 | cross-section | 2010 |
| low SOC | rain100 | 24.9 | 134 | 1705 | cross-section | 2010 |
| high SOC | N | 9.54 | 1.35 | 2055 | cross-section | 2010 |
| high SOC | N2 | -0.00104 | 0.00647 | 2055 | cross-section | 2010 |
| high SOC | improved | 132 | 59.8 | 2055 | cross-section | 2010 |
| high SOC | OM_used | 89.1 | 91.6 | 2055 | cross-section | 2010 |
| high SOC | log_area | -169 | 47 | 2055 | cross-section | 2010 |
| high SOC | rain100 | -54.7 | 161 | 2055 | cross-section | 2010 |
| low SOC | N | 8.21 | 2.32 | 631 | cross-section | 2013 |
| low SOC | N2 | 0.000341 | 0.0103 | 631 | cross-section | 2013 |
| low SOC | improved | 183 | 111 | 631 | cross-section | 2013 |
| low SOC | OM_used | 193 | 145 | 631 | cross-section | 2013 |
| low SOC | log_area | -177 | 75.4 | 631 | cross-section | 2013 |
| low SOC | rain100 | 56.9 | 181 | 631 | cross-section | 2013 |
| high SOC | N | 10.5 | 2 | 824 | cross-section | 2013 |
| high SOC | N2 | -0.0123 | 0.00895 | 824 | cross-section | 2013 |
| high SOC | improved | 318 | 94.9 | 824 | cross-section | 2013 |
| high SOC | OM_used | 37.1 | 140 | 824 | cross-section | 2013 |
| high SOC | log_area | -382 | 66 | 824 | cross-section | 2013 |
| high SOC | rain100 | -103 | 153 | 824 | cross-section | 2013 |
| low SOC | N | 8.92 | 1.39 | 1354 | cross-section | 2016 |
| low SOC | N2 | -0.01 | 0.00682 | 1354 | cross-section | 2016 |
| low SOC | improved | 86.3 | 64.4 | 1354 | cross-section | 2016 |
| low SOC | OM_used | 112 | 72.5 | 1354 | cross-section | 2016 |
| low SOC | log_area | -151 | 39.5 | 1354 | cross-section | 2016 |
| low SOC | rain100 | 97.5 | 103 | 1354 | cross-section | 2016 |
| high SOC | N | 12.6 | 1.67 | 1413 | cross-section | 2016 |
| high SOC | N2 | -0.0172 | 0.00898 | 1413 | cross-section | 2016 |
| high SOC | improved | 200 | 75 | 1413 | cross-section | 2016 |
| high SOC | OM_used | 165 | 88.2 | 1413 | cross-section | 2016 |
| high SOC | log_area | -222 | 47.1 | 1413 | cross-section | 2016 |
| high SOC | rain100 | 196 | 136 | 1413 | cross-section | 2016 |
| low SOC | N | 11.1 | 1.83 | 942 | cross-section | 2019 |
| low SOC | N2 | -0.00541 | 0.00924 | 942 | cross-section | 2019 |
| low SOC | improved | 75.9 | 76.9 | 942 | cross-section | 2019 |
| low SOC | OM_used | -28.3 | 93.5 | 942 | cross-section | 2019 |
| low SOC | log_area | -146 | 49.4 | 942 | cross-section | 2019 |
| low SOC | rain100 | -34.7 | 59.6 | 942 | cross-section | 2019 |
| high SOC | N | 9.94 | 1.67 | 1082 | cross-section | 2019 |
| high SOC | N2 | -2.32e-06 | 0.00801 | 1082 | cross-section | 2019 |
| high SOC | improved | 420 | 81.2 | 1082 | cross-section | 2019 |
| high SOC | OM_used | 53.4 | 92 | 1082 | cross-section | 2019 |
| high SOC | log_area | -280 | 47.5 | 1082 | cross-section | 2019 |
| high SOC | rain100 | 22.8 | 45.8 | 1082 | cross-section | 2019 |
| low SOC | N | 6.95 | 1.22 | 1575 | cross-section | 2024 |
| low SOC | N2 | 0.00272 | 0.00602 | 1575 | cross-section | 2024 |
| low SOC | improved | 193 | 57.2 | 1575 | cross-section | 2024 |
| low SOC | OM_used | 40.2 | 57.6 | 1575 | cross-section | 2024 |
| low SOC | log_area | -260 | 31.9 | 1575 | cross-section | 2024 |
| low SOC | rain100 | -43.9 | 35.5 | 1575 | cross-section | 2024 |
| high SOC | N | 11.6 | 1.33 | 2222 | cross-section | 2024 |
| high SOC | N2 | 0.00338 | 0.00631 | 2222 | cross-section | 2024 |
| high SOC | improved | 401 | 61.3 | 2222 | cross-section | 2024 |
| high SOC | OM_used | 85.2 | 59.1 | 2222 | cross-section | 2024 |
| high SOC | log_area | -222 | 35 | 2222 | cross-section | 2024 |
| high SOC | rain100 | 45.2 | 56 | 2222 | cross-section | 2024 |
| low SOC | N | 4.39 | 1.56 | 1910 | panel CRE | pooled |
| low SOC | N2 | 0.00727 | 0.00733 | 1910 | panel CRE | pooled |
| low SOC | improved | 146 | 71 | 1910 | panel CRE | pooled |
| low SOC | OM_used | 66.7 | 79.9 | 1910 | panel CRE | pooled |
| low SOC | log_area | -282 | 43.9 | 1910 | panel CRE | pooled |
| low SOC | rain100 | 138 | 34.4 | 1910 | panel CRE | pooled |
| low SOC | m_N | 10.4 | 2.44 | 1910 | panel CRE | pooled |
| low SOC | m_N2 | -0.0346 | 0.0122 | 1910 | panel CRE | pooled |
| low SOC | m_improved | 147 | 108 | 1910 | panel CRE | pooled |
| low SOC | m_OM_used | -30.7 | 124 | 1910 | panel CRE | pooled |
| low SOC | m_log_area | 128 | 61.4 | 1910 | panel CRE | pooled |
| low SOC | m_rain100 | 70.8 | 37.6 | 1910 | panel CRE | pooled |
| high SOC | N | 10.3 | 1.67 | 2366 | panel CRE | pooled |
| high SOC | N2 | -0.0103 | 0.00806 | 2366 | panel CRE | pooled |
| high SOC | improved | 295 | 74.4 | 2366 | panel CRE | pooled |
| high SOC | OM_used | 293 | 87.5 | 2366 | panel CRE | pooled |
| high SOC | log_area | -263 | 45.2 | 2366 | panel CRE | pooled |
| high SOC | rain100 | 25.1 | 38 | 2366 | panel CRE | pooled |
| high SOC | m_N | 3.81 | 2.55 | 2366 | panel CRE | pooled |
| high SOC | m_N2 | -0.00868 | 0.0128 | 2366 | panel CRE | pooled |
| high SOC | m_improved | 47.7 | 115 | 2366 | panel CRE | pooled |
| high SOC | m_OM_used | -192 | 136 | 2366 | panel CRE | pooled |
| high SOC | m_log_area | 231 | 62.7 | 2366 | panel CRE | pooled |
| high SOC | m_rain100 | 108 | 35.5 | 2366 | panel CRE | pooled |

**Table A-B1_burke_type_threshold.**  File `tables/B1_burke_type_threshold.csv`, 35 rows.

| soc threshold | sse | chosen |
|---|---|---|
| 13.6 | 1.38e+10 | FALSE |
| 13.8 | 1.38e+10 | FALSE |
| 13.9 | 1.38e+10 | FALSE |
| 14 | 1.38e+10 | FALSE |
| 14.2 | 1.38e+10 | FALSE |
| 14.4 | 1.38e+10 | FALSE |
| 14.5 | 1.38e+10 | FALSE |
| 14.7 | 1.38e+10 | FALSE |
| 14.7 | 1.38e+10 | FALSE |
| 14.9 | 1.38e+10 | FALSE |
| 14.9 | 1.38e+10 | FALSE |
| 15 | 1.38e+10 | FALSE |
| 15.1 | 1.37e+10 | FALSE |
| 15.2 | 1.37e+10 | FALSE |
| 15.4 | 1.37e+10 | FALSE |
| 15.6 | 1.37e+10 | TRUE |
| 15.6 | 1.38e+10 | FALSE |
| 15.7 | 1.38e+10 | FALSE |
| 15.9 | 1.38e+10 | FALSE |
| 16 | 1.38e+10 | FALSE |
| 16.1 | 1.38e+10 | FALSE |
| 16.3 | 1.38e+10 | FALSE |
| 16.3 | 1.38e+10 | FALSE |
| 16.4 | 1.38e+10 | FALSE |
| 16.6 | 1.38e+10 | FALSE |
| 16.8 | 1.38e+10 | FALSE |
| 17 | 1.38e+10 | FALSE |
| 17.1 | 1.38e+10 | FALSE |
| 17.3 | 1.38e+10 | FALSE |
| 17.5 | 1.38e+10 | FALSE |
| 17.7 | 1.38e+10 | FALSE |
| 17.8 | 1.38e+10 | FALSE |
| 18.1 | 1.38e+10 | FALSE |
| 18.7 | 1.38e+10 | FALSE |
| 18.9 | 1.38e+10 | FALSE |

**Table A-C0_sample_controlled.**  File `tables/C0_sample_controlled.csv`, 18 rows.

| wave | plots | sample |
|---|---|---|
| 2010 | 3284 | main sample L4, cross-sections |
| 2013 | 1375 | main sample L4, cross-sections |
| 2016 | 2115 | main sample L4, cross-sections |
| 2019 | 1507 | main sample L4, cross-sections |
| 2024 | 3341 | main sample L4, cross-sections |
| 2010 | 3262 | tier 1 controls complete |
| 2013 | 1349 | tier 1 controls complete |
| 2016 | 2097 | tier 1 controls complete |
| 2019 | 1495 | tier 1 controls complete |
| 2024 | 3178 | tier 1 controls complete |
| 2013 | 1109 | tier 2 controls complete (2013, 2019, 2024) |
| 2019 | 1241 | tier 2 controls complete (2013, 2019, 2024) |
| 2024 | 2520 | tier 2 controls complete (2013, 2019, 2024) |
| 2010 | 625 | panel, tier 1 complete |
| 2013 | 621 | panel, tier 1 complete |
| 2016 | 843 | panel, tier 1 complete |
| 2019 | 590 | panel, tier 1 complete |
| 2024 | 452 | panel, tier 1 complete |

**Table A-C1_controlled_trend.**  File `tables/C1_controlled_trend.csv`, 83 rows.

| outcome | controls | model | quantity | estimate | se | ci low | ci high | pct | pct low | pct high | plots | sanity ok | verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | uncontrolled | Model 1 sdmTMB, spatial field | per-year trend | -0.0208 | 0.00171 | -0.0242 | -0.0175 | -2.06 | -2.39 | -1.73 | 11381 | TRUE | decline |
| PFP-N | uncontrolled | Model 1 sdmTMB, spatial field | change 2010 to 2024 | -0.316 | 0.0262 | -0.367 | -0.265 | -27.1 | -30.8 | -23.3 | 11381 | TRUE | decline |
| PFP-N | tier 1 | Model 1 sdmTMB, spatial field | per-year trend | -0.0218 | 0.00196 | -0.0256 | -0.018 | -2.16 | -2.53 | -1.78 | 11381 | TRUE | decline |
| PFP-N | tier 1 | Model 1 sdmTMB, spatial field | change 2010 to 2024 | -0.338 | 0.0313 | -0.4 | -0.277 | -28.7 | -33 | -24.2 | 11381 | TRUE | decline |
| Yield | uncontrolled | Model 1 sdmTMB, spatial field | per-year trend | -0.0222 | 0.00171 | -0.0256 | -0.0189 | -2.2 | -2.53 | -1.87 | 11381 | TRUE | decline |
| Yield | uncontrolled | Model 1 sdmTMB, spatial field | change 2010 to 2024 | -0.308 | 0.0263 | -0.36 | -0.257 | -26.5 | -30.2 | -22.6 | 11381 | TRUE | decline |
| Yield | tier 1 | Model 1 sdmTMB, spatial field | per-year trend | -0.0226 | 0.00195 | -0.0264 | -0.0187 | -2.23 | -2.61 | -1.86 | 11381 | TRUE | decline |
| Yield | tier 1 | Model 1 sdmTMB, spatial field | change 2010 to 2024 | -0.323 | 0.0313 | -0.385 | -0.262 | -27.6 | -31.9 | -23.1 | 11381 | TRUE | decline |
| N rate | uncontrolled | Model 1 sdmTMB, spatial field | per-year trend | -0.00136 | 0.00134 | -0.00399 | 0.00128 | -0.136 | -0.399 | 0.128 | 11381 | TRUE | no significant trend |
| N rate | uncontrolled | Model 1 sdmTMB, spatial field | change 2010 to 2024 | 0.00784 | 0.0206 | -0.0326 | 0.0483 | 0.787 | -3.21 | 4.95 | 11381 | TRUE | no significant trend |
| N rate | tier 1 | Model 1 sdmTMB, spatial field | per-year trend | -0.000791 | 0.00153 | -0.00378 | 0.0022 | -0.0791 | -0.377 | 0.22 | 11381 | TRUE | no significant trend |
| N rate | tier 1 | Model 1 sdmTMB, spatial field | change 2010 to 2024 | 0.0146 | 0.0244 | -0.0332 | 0.0624 | 1.47 | -3.27 | 6.44 | 11381 | TRUE | no significant trend |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.0241 | 0.00265 | -0.0293 | -0.0189 | -2.38 | -2.88 | -1.87 | 4870 | TRUE | decline |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.268 | 0.0291 | -0.325 | -0.211 | -23.5 | -27.7 | -19 | 4870 | TRUE | decline |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.0277 | 0.00301 | -0.0336 | -0.0218 | -2.74 | -3.31 | -2.16 | 4870 | TRUE | decline |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.309 | 0.0329 | -0.374 | -0.245 | -26.6 | -31.2 | -21.7 | 4870 | TRUE | decline |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.0293 | 0.00268 | -0.0345 | -0.024 | -2.89 | -3.4 | -2.37 | 4870 | TRUE | decline |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.323 | 0.0294 | -0.381 | -0.265 | -27.6 | -31.7 | -23.3 | 4870 | TRUE | decline |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.0328 | 0.00302 | -0.0387 | -0.0269 | -3.23 | -3.8 | -2.65 | 4870 | TRUE | decline |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.364 | 0.033 | -0.429 | -0.299 | -30.5 | -34.9 | -25.9 | 4870 | TRUE | decline |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.0051 | 0.00215 | -0.00931 | -0.000899 | -0.509 | -0.927 | -0.0899 | 4870 | TRUE | decline |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.0541 | 0.0235 | -0.1 | -0.00797 | -5.27 | -9.54 | -0.794 | 4870 | TRUE | decline |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.0048 | 0.00241 | -0.00952 | -7.77e-05 | -0.479 | -0.947 | -0.00777 | 4870 | FALSE | decline |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.0518 | 0.0263 | -0.103 | -0.000215 | -5.05 | -9.83 | -0.0215 | 4870 | FALSE | decline |
| PFP-N | uncontrolled (2010-2019 rounds, EA located) | Model 1 sdmTMB, spatial field on EA coordinates | per-year trend | -0.0134 | 0.00425 | -0.0217 | -0.00505 | -1.33 | -2.15 | -0.503 | 7172 | TRUE | decline |
| PFP-N | uncontrolled (2010-2019 rounds, EA located) | Model 1 sdmTMB, spatial field on EA coordinates | change 2010 to 2019 | -0.0476 | 0.0405 | -0.127 | 0.0318 | -4.65 | -11.9 | 3.23 | 7172 | TRUE | no significant trend |
| PFP-N | tier 1 (2010-2019 rounds, EA located) | Model 1 sdmTMB, spatial field on EA coordinates | per-year trend | -0.0136 | 0.00501 | -0.0235 | -0.0038 | -1.35 | -2.32 | -0.379 | 7172 | TRUE | decline |
| PFP-N | tier 1 (2010-2019 rounds, EA located) | Model 1 sdmTMB, spatial field on EA coordinates | change 2010 to 2019 | -0.0542 | 0.0465 | -0.145 | 0.037 | -5.28 | -13.5 | 3.77 | 7172 | TRUE | no significant trend |
| PFP-N | uncontrolled | fixest, no district effects | per-year trend | -0.0163 | 0.00305 | -0.0222 | -0.0103 | -1.61 | -2.2 | -1.02 | 11381 | NA | decline |
| PFP-N | uncontrolled | fixest, no district effects | change 2010 to 2024 | -0.259 | 0.0426 | -0.343 | -0.176 | -22.8 | -29 | -16.1 | 11381 | NA | decline |
| PFP-N | uncontrolled | fixest, no district effects (continuous year) | per-year trend | -0.0164 | 0.00325 | -0.0227 | -0.01 | -1.62 | -2.25 | -0.996 | 11381 | NA | decline |
| PFP-N | uncontrolled | fixest panel, household fixed effects (continuous year) | per-year trend | -0.0128 | 0.0068 | -0.0261 | 0.000513 | -1.27 | -2.58 | 0.0513 | 2772 | NA | no significant trend |
| PFP-N | uncontrolled | fixest, district fixed effects | per-year trend | -0.021 | 0.00282 | -0.0265 | -0.0155 | -2.08 | -2.62 | -1.54 | 11381 | NA | decline |
| PFP-N | uncontrolled | fixest, district fixed effects | change 2010 to 2024 | -0.318 | 0.0378 | -0.393 | -0.244 | -27.3 | -32.5 | -21.7 | 11381 | NA | decline |
| PFP-N | uncontrolled | fixest, district fixed effects (continuous year) | per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | -2.2 | -2.78 | -1.62 | 11381 | NA | decline |
| PFP-N | tier 1 | fixest, no district effects | per-year trend | -0.0149 | 0.00335 | -0.0215 | -0.00838 | -1.48 | -2.13 | -0.835 | 11381 | NA | decline |
| PFP-N | tier 1 | fixest, no district effects | change 2010 to 2024 | -0.218 | 0.0484 | -0.313 | -0.123 | -19.6 | -26.9 | -11.6 | 11381 | NA | decline |
| PFP-N | tier 1 | fixest, no district effects (continuous year) | per-year trend | -0.014 | 0.00352 | -0.0209 | -0.00708 | -1.39 | -2.07 | -0.706 | 11381 | NA | decline |
| PFP-N | tier 1 | fixest panel, household fixed effects (continuous year) | per-year trend | -0.00481 | 0.00768 | -0.0199 | 0.0102 | -0.48 | -1.97 | 1.03 | 2772 | NA | no significant trend |
| PFP-N | tier 1 | fixest, district fixed effects | per-year trend | -0.0218 | 0.00308 | -0.0279 | -0.0158 | -2.16 | -2.75 | -1.57 | 11381 | NA | decline |
| PFP-N | tier 1 | fixest, district fixed effects | change 2010 to 2024 | -0.34 | 0.0439 | -0.426 | -0.254 | -28.8 | -34.7 | -22.4 | 11381 | NA | decline |
| PFP-N | tier 1 | fixest, district fixed effects (continuous year) | per-year trend | -0.0218 | 0.00332 | -0.0283 | -0.0153 | -2.15 | -2.79 | -1.52 | 11381 | NA | decline |
| Yield | uncontrolled | fixest, no district effects | per-year trend | -0.0168 | 0.003 | -0.0227 | -0.0109 | -1.67 | -2.24 | -1.09 | 11381 | NA | decline |
| Yield | uncontrolled | fixest, no district effects | change 2010 to 2024 | -0.237 | 0.0406 | -0.317 | -0.158 | -21.1 | -27.1 | -14.6 | 11381 | NA | decline |
| Yield | uncontrolled | fixest, no district effects (continuous year) | per-year trend | -0.0177 | 0.00331 | -0.0242 | -0.0112 | -1.76 | -2.39 | -1.12 | 11381 | NA | decline |
| Yield | uncontrolled | fixest panel, household fixed effects (continuous year) | per-year trend | -0.0253 | 0.00677 | -0.0386 | -0.0121 | -2.5 | -3.79 | -1.2 | 2772 | NA | decline |
| Yield | uncontrolled | fixest, district fixed effects | per-year trend | -0.0225 | 0.0029 | -0.0281 | -0.0168 | -2.22 | -2.77 | -1.66 | 11381 | NA | decline |
| Yield | uncontrolled | fixest, district fixed effects | change 2010 to 2024 | -0.312 | 0.0382 | -0.387 | -0.237 | -26.8 | -32.1 | -21.1 | 11381 | NA | decline |
| Yield | uncontrolled | fixest, district fixed effects (continuous year) | per-year trend | -0.0241 | 0.00317 | -0.0303 | -0.0178 | -2.38 | -2.98 | -1.77 | 11381 | NA | decline |
| Yield | tier 1 | fixest, no district effects | per-year trend | -0.0147 | 0.00321 | -0.021 | -0.00843 | -1.46 | -2.08 | -0.839 | 11381 | NA | decline |
| Yield | tier 1 | fixest, no district effects | change 2010 to 2024 | -0.186 | 0.0467 | -0.278 | -0.0946 | -17 | -24.2 | -9.03 | 11381 | NA | decline |
| Yield | tier 1 | fixest, no district effects (continuous year) | per-year trend | -0.0144 | 0.00354 | -0.0214 | -0.00749 | -1.43 | -2.11 | -0.747 | 11381 | NA | decline |
| Yield | tier 1 | fixest panel, household fixed effects (continuous year) | per-year trend | -0.0142 | 0.00684 | -0.0277 | -0.000834 | -1.41 | -2.73 | -0.0834 | 2772 | NA | decline |
| Yield | tier 1 | fixest, district fixed effects | per-year trend | -0.0228 | 0.00304 | -0.0288 | -0.0169 | -2.26 | -2.84 | -1.67 | 11381 | NA | decline |
| Yield | tier 1 | fixest, district fixed effects | change 2010 to 2024 | -0.328 | 0.0436 | -0.414 | -0.243 | -28 | -33.9 | -21.6 | 11381 | NA | decline |
| Yield | tier 1 | fixest, district fixed effects (continuous year) | per-year trend | -0.0232 | 0.00336 | -0.0298 | -0.0166 | -2.29 | -2.93 | -1.65 | 11381 | NA | decline |
| N rate | uncontrolled | fixest, no district effects | per-year trend | -0.000544 | 0.00209 | -0.00464 | 0.00355 | -0.0544 | -0.462 | 0.355 | 11381 | NA | no significant trend |
| N rate | uncontrolled | fixest, no district effects | change 2010 to 2024 | 0.022 | 0.0297 | -0.0362 | 0.0803 | 2.23 | -3.56 | 8.36 | 11381 | NA | no significant trend |
| N rate | uncontrolled | fixest, no district effects (continuous year) | per-year trend | -0.00136 | 0.00221 | -0.00569 | 0.00297 | -0.136 | -0.567 | 0.298 | 11381 | NA | no significant trend |
| N rate | uncontrolled | fixest panel, household fixed effects (continuous year) | per-year trend | -0.0125 | 0.00512 | -0.0226 | -0.0025 | -1.25 | -2.23 | -0.249 | 2772 | NA | decline |
| N rate | uncontrolled | fixest, district fixed effects | per-year trend | -0.00146 | 0.002 | -0.00539 | 0.00247 | -0.146 | -0.537 | 0.247 | 11381 | NA | no significant trend |
| N rate | uncontrolled | fixest, district fixed effects | change 2010 to 2024 | 0.00639 | 0.0291 | -0.0507 | 0.0635 | 0.641 | -4.94 | 6.55 | 11381 | NA | no significant trend |
| N rate | uncontrolled | fixest, district fixed effects (continuous year) | per-year trend | -0.00185 | 0.00212 | -0.006 | 0.00231 | -0.185 | -0.599 | 0.231 | 11381 | NA | no significant trend |
| N rate | tier 1 | fixest, no district effects | per-year trend | 0.000228 | 0.00224 | -0.00416 | 0.00462 | 0.0228 | -0.415 | 0.463 | 11381 | NA | no significant trend |
| N rate | tier 1 | fixest, no district effects | change 2010 to 2024 | 0.0318 | 0.0333 | -0.0335 | 0.0972 | 3.23 | -3.3 | 10.2 | 11381 | NA | no significant trend |
| N rate | tier 1 | fixest, no district effects (continuous year) | per-year trend | -0.000447 | 0.00232 | -0.00499 | 0.00409 | -0.0447 | -0.498 | 0.41 | 11381 | NA | no significant trend |
| N rate | tier 1 | fixest panel, household fixed effects (continuous year) | per-year trend | -0.00943 | 0.00588 | -0.021 | 0.00209 | -0.939 | -2.07 | 0.209 | 2772 | NA | no significant trend |
| N rate | tier 1 | fixest, district fixed effects | per-year trend | -0.000966 | 0.00214 | -0.00515 | 0.00322 | -0.0966 | -0.514 | 0.322 | 11381 | NA | no significant trend |
| N rate | tier 1 | fixest, district fixed effects | change 2010 to 2024 | 0.0118 | 0.0326 | -0.0521 | 0.0757 | 1.19 | -5.07 | 7.86 | 11381 | NA | no significant trend |
| N rate | tier 1 | fixest, district fixed effects (continuous year) | per-year trend | -0.0014 | 0.0022 | -0.00571 | 0.00291 | -0.14 | -0.569 | 0.292 | 11381 | NA | no significant trend |
| PFP-N | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.0242 | 0.00539 | -0.0348 | -0.0137 | -2.4 | -3.42 | -1.36 | 4870 | NA | decline |
| PFP-N | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.27 | 0.0587 | -0.385 | -0.155 | -23.6 | -31.9 | -14.3 | 4870 | NA | decline |
| PFP-N | tier 2 (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.0279 | 0.00553 | -0.0387 | -0.0171 | -2.75 | -3.8 | -1.69 | 4870 | NA | decline |
| PFP-N | tier 2 (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.312 | 0.0603 | -0.43 | -0.193 | -26.8 | -34.9 | -17.6 | 4870 | NA | decline |
| Yield | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.0295 | 0.00562 | -0.0405 | -0.0185 | -2.9 | -3.97 | -1.83 | 4870 | NA | decline |
| Yield | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.325 | 0.0613 | -0.445 | -0.205 | -27.8 | -35.9 | -18.5 | 4870 | NA | decline |
| Yield | tier 2 (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.0331 | 0.00554 | -0.044 | -0.0223 | -3.26 | -4.3 | -2.2 | 4870 | NA | decline |
| Yield | tier 2 (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.368 | 0.0604 | -0.486 | -0.25 | -30.8 | -38.5 | -22.1 | 4870 | NA | decline |
| N rate | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.00523 | 0.00323 | -0.0116 | 0.00111 | -0.522 | -1.15 | 0.111 | 4870 | NA | no significant trend |
| N rate | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.0555 | 0.0355 | -0.125 | 0.0142 | -5.39 | -11.8 | 1.43 | 4870 | NA | no significant trend |
| N rate | tier 2 (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.00523 | 0.00333 | -0.0118 | 0.0013 | -0.522 | -1.17 | 0.13 | 4870 | NA | no significant trend |
| N rate | tier 2 (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.0565 | 0.0364 | -0.128 | 0.0149 | -5.49 | -12 | 1.5 | 4870 | NA | no significant trend |
| PFP-N | tier 1 | Model 2 sdmTMB, spatially varying slope | per-year trend (mean of local slopes) | -0.0176 | 0.0139 | -0.0448 | 0.00956 | -1.75 | -4.38 | 0.96 | 11381 | TRUE | no significant trend |

**Table A-C2_wave_effects.**  File `tables/C2_wave_effects.csv`, 108 rows.

| outcome | controls | model | wave | estimate | se | ci low | ci high | pct | pct low | pct high |
|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | uncontrolled | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | uncontrolled | Model 1 sdmTMB | 2013 | -0.0403 | 0.027 | -0.0932 | 0.0127 | -3.95 | -8.9 | 1.28 |
| PFP-N | uncontrolled | Model 1 sdmTMB | 2016 | -0.311 | 0.0305 | -0.371 | -0.251 | -26.7 | -31 | -22.2 |
| PFP-N | uncontrolled | Model 1 sdmTMB | 2019 | -0.116 | 0.0329 | -0.181 | -0.0517 | -11 | -16.5 | -5.04 |
| PFP-N | uncontrolled | Model 1 sdmTMB | 2024 | -0.316 | 0.0262 | -0.367 | -0.265 | -27.1 | -30.8 | -23.3 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2013 | -0.0416 | 0.0297 | -0.0998 | 0.0166 | -4.07 | -9.5 | 1.68 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2016 | -0.307 | 0.0362 | -0.378 | -0.236 | -26.4 | -31.5 | -21 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2019 | -0.0945 | 0.0376 | -0.168 | -0.0208 | -9.02 | -15.5 | -2.06 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2024 | -0.338 | 0.0313 | -0.4 | -0.277 | -28.7 | -33 | -24.2 |
| Yield | uncontrolled | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | uncontrolled | Model 1 sdmTMB | 2013 | 0.0233 | 0.0271 | -0.0298 | 0.0764 | 2.36 | -2.94 | 7.94 |
| Yield | uncontrolled | Model 1 sdmTMB | 2016 | -0.304 | 0.0306 | -0.364 | -0.244 | -26.2 | -30.5 | -21.6 |
| Yield | uncontrolled | Model 1 sdmTMB | 2019 | -0.117 | 0.033 | -0.182 | -0.0523 | -11 | -16.6 | -5.09 |
| Yield | uncontrolled | Model 1 sdmTMB | 2024 | -0.308 | 0.0263 | -0.36 | -0.257 | -26.5 | -30.2 | -22.6 |
| Yield | tier 1 | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | tier 1 | Model 1 sdmTMB | 2013 | 0.0211 | 0.0297 | -0.0371 | 0.0793 | 2.13 | -3.64 | 8.25 |
| Yield | tier 1 | Model 1 sdmTMB | 2016 | -0.306 | 0.0362 | -0.376 | -0.235 | -26.3 | -31.4 | -20.9 |
| Yield | tier 1 | Model 1 sdmTMB | 2019 | -0.0916 | 0.0376 | -0.165 | -0.018 | -8.75 | -15.2 | -1.78 |
| Yield | tier 1 | Model 1 sdmTMB | 2024 | -0.323 | 0.0313 | -0.385 | -0.262 | -27.6 | -31.9 | -23.1 |
| N rate | uncontrolled | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | uncontrolled | Model 1 sdmTMB | 2013 | 0.0629 | 0.0213 | 0.0212 | 0.105 | 6.49 | 2.14 | 11 |
| N rate | uncontrolled | Model 1 sdmTMB | 2016 | 0.00761 | 0.024 | -0.0394 | 0.0547 | 0.764 | -3.87 | 5.62 |
| N rate | uncontrolled | Model 1 sdmTMB | 2019 | -0.000664 | 0.0259 | -0.0514 | 0.0501 | -0.0664 | -5.01 | 5.14 |
| N rate | uncontrolled | Model 1 sdmTMB | 2024 | 0.00784 | 0.0206 | -0.0326 | 0.0483 | 0.787 | -3.21 | 4.95 |
| N rate | tier 1 | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | tier 1 | Model 1 sdmTMB | 2013 | 0.0613 | 0.0232 | 0.0158 | 0.107 | 6.32 | 1.59 | 11.3 |
| N rate | tier 1 | Model 1 sdmTMB | 2016 | 0.00112 | 0.0282 | -0.0542 | 0.0565 | 0.112 | -5.28 | 5.81 |
| N rate | tier 1 | Model 1 sdmTMB | 2019 | 0.00205 | 0.0293 | -0.0554 | 0.0595 | 0.205 | -5.39 | 6.13 |
| N rate | tier 1 | Model 1 sdmTMB | 2024 | 0.0146 | 0.0244 | -0.0332 | 0.0624 | 1.47 | -3.27 | 6.44 |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.0992 | 0.0384 | -0.174 | -0.0239 | -9.44 | -16 | -2.37 |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.268 | 0.0291 | -0.325 | -0.211 | -23.5 | -27.7 | -19 |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.0999 | 0.0498 | -0.198 | -0.00224 | -9.51 | -17.9 | -0.224 |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.309 | 0.0329 | -0.374 | -0.245 | -26.6 | -31.2 | -21.7 |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.164 | 0.0388 | -0.24 | -0.0876 | -15.1 | -21.3 | -8.39 |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.323 | 0.0294 | -0.381 | -0.265 | -27.6 | -31.7 | -23.3 |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.145 | 0.0499 | -0.243 | -0.0475 | -13.5 | -21.6 | -4.64 |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.364 | 0.033 | -0.429 | -0.299 | -30.5 | -34.9 | -25.9 |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.0631 | 0.0311 | -0.124 | -0.00224 | -6.12 | -11.7 | -0.224 |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.0541 | 0.0235 | -0.1 | -0.00797 | -5.27 | -9.54 | -0.794 |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.044 | 0.0398 | -0.122 | 0.0341 | -4.3 | -11.5 | 3.46 |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.0518 | 0.0263 | -0.103 | -0.000215 | -5.05 | -9.83 | -0.0215 |
| PFP-N | uncontrolled | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | uncontrolled | fixest, no district effects | 2013 | -0.0794 | 0.0609 | -0.199 | 0.0399 | -7.64 | -18 | 4.07 |
| PFP-N | uncontrolled | fixest, no district effects | 2016 | -0.298 | 0.047 | -0.391 | -0.206 | -25.8 | -32.3 | -18.6 |
| PFP-N | uncontrolled | fixest, no district effects | 2019 | -0.125 | 0.0466 | -0.217 | -0.0338 | -11.8 | -19.5 | -3.32 |
| PFP-N | uncontrolled | fixest, no district effects | 2024 | -0.259 | 0.0426 | -0.343 | -0.176 | -22.8 | -29 | -16.1 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2013 | -0.0401 | 0.052 | -0.142 | 0.0617 | -3.93 | -13.2 | 6.37 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2016 | -0.313 | 0.0424 | -0.397 | -0.23 | -26.9 | -32.7 | -20.6 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2019 | -0.116 | 0.0426 | -0.2 | -0.0328 | -11 | -18.1 | -3.23 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2024 | -0.318 | 0.0378 | -0.393 | -0.244 | -27.3 | -32.5 | -21.7 |
| PFP-N | tier 1 | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | tier 1 | fixest, no district effects | 2013 | -0.0338 | 0.0627 | -0.157 | 0.0891 | -3.33 | -14.5 | 9.32 |
| PFP-N | tier 1 | fixest, no district effects | 2016 | -0.222 | 0.0565 | -0.333 | -0.111 | -19.9 | -28.3 | -10.5 |
| PFP-N | tier 1 | fixest, no district effects | 2019 | -0.115 | 0.0532 | -0.219 | -0.0104 | -10.8 | -19.6 | -1.03 |
| PFP-N | tier 1 | fixest, no district effects | 2024 | -0.218 | 0.0484 | -0.313 | -0.123 | -19.6 | -26.9 | -11.6 |
| PFP-N | tier 1 | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | tier 1 | fixest, district fixed effects | 2013 | -0.041 | 0.0528 | -0.144 | 0.0626 | -4.01 | -13.5 | 6.45 |
| PFP-N | tier 1 | fixest, district fixed effects | 2016 | -0.308 | 0.051 | -0.408 | -0.208 | -26.5 | -33.5 | -18.8 |
| PFP-N | tier 1 | fixest, district fixed effects | 2019 | -0.0915 | 0.0501 | -0.19 | 0.00671 | -8.74 | -17.3 | 0.674 |
| PFP-N | tier 1 | fixest, district fixed effects | 2024 | -0.34 | 0.0439 | -0.426 | -0.254 | -28.8 | -34.7 | -22.4 |
| Yield | uncontrolled | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | uncontrolled | fixest, no district effects | 2013 | 0.0096 | 0.0592 | -0.106 | 0.126 | 0.965 | -10.1 | 13.4 |
| Yield | uncontrolled | fixest, no district effects | 2016 | -0.305 | 0.0451 | -0.393 | -0.217 | -26.3 | -32.5 | -19.5 |
| Yield | uncontrolled | fixest, no district effects | 2019 | -0.0987 | 0.0416 | -0.18 | -0.0171 | -9.4 | -16.5 | -1.7 |
| Yield | uncontrolled | fixest, no district effects | 2024 | -0.237 | 0.0406 | -0.317 | -0.158 | -21.1 | -27.1 | -14.6 |
| Yield | uncontrolled | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | uncontrolled | fixest, district fixed effects | 2013 | 0.0218 | 0.0518 | -0.0797 | 0.123 | 2.2 | -7.66 | 13.1 |
| Yield | uncontrolled | fixest, district fixed effects | 2016 | -0.305 | 0.0411 | -0.385 | -0.224 | -26.3 | -32 | -20.1 |
| Yield | uncontrolled | fixest, district fixed effects | 2019 | -0.118 | 0.0405 | -0.198 | -0.0391 | -11.2 | -18 | -3.83 |
| Yield | uncontrolled | fixest, district fixed effects | 2024 | -0.312 | 0.0382 | -0.387 | -0.237 | -26.8 | -32.1 | -21.1 |
| Yield | tier 1 | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | tier 1 | fixest, no district effects | 2013 | 0.0551 | 0.0619 | -0.0663 | 0.176 | 5.66 | -6.42 | 19.3 |
| Yield | tier 1 | fixest, no district effects | 2016 | -0.232 | 0.0557 | -0.341 | -0.123 | -20.7 | -28.9 | -11.6 |
| Yield | tier 1 | fixest, no district effects | 2019 | -0.0826 | 0.0492 | -0.179 | 0.0138 | -7.93 | -16.4 | 1.39 |
| Yield | tier 1 | fixest, no district effects | 2024 | -0.186 | 0.0467 | -0.278 | -0.0946 | -17 | -24.2 | -9.03 |
| Yield | tier 1 | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | tier 1 | fixest, district fixed effects | 2013 | 0.0186 | 0.053 | -0.0854 | 0.123 | 1.88 | -8.18 | 13 |
| Yield | tier 1 | fixest, district fixed effects | 2016 | -0.307 | 0.0502 | -0.406 | -0.209 | -26.5 | -33.4 | -18.9 |
| Yield | tier 1 | fixest, district fixed effects | 2019 | -0.0915 | 0.0479 | -0.185 | 0.00227 | -8.75 | -16.9 | 0.227 |
| Yield | tier 1 | fixest, district fixed effects | 2024 | -0.328 | 0.0436 | -0.414 | -0.243 | -28 | -33.9 | -21.6 |
| N rate | uncontrolled | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | uncontrolled | fixest, no district effects | 2013 | 0.089 | 0.0354 | 0.0197 | 0.158 | 9.31 | 1.99 | 17.2 |
| N rate | uncontrolled | fixest, no district effects | 2016 | -0.00644 | 0.032 | -0.0691 | 0.0562 | -0.642 | -6.68 | 5.79 |
| N rate | uncontrolled | fixest, no district effects | 2019 | 0.0265 | 0.0343 | -0.0407 | 0.0937 | 2.68 | -3.99 | 9.82 |
| N rate | uncontrolled | fixest, no district effects | 2024 | 0.022 | 0.0297 | -0.0362 | 0.0803 | 2.23 | -3.56 | 8.36 |
| N rate | uncontrolled | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | uncontrolled | fixest, district fixed effects | 2013 | 0.0619 | 0.0321 | -0.00101 | 0.125 | 6.38 | -0.101 | 13.3 |
| N rate | uncontrolled | fixest, district fixed effects | 2016 | 0.00863 | 0.0303 | -0.0508 | 0.0681 | 0.867 | -4.96 | 7.05 |
| N rate | uncontrolled | fixest, district fixed effects | 2019 | -0.00227 | 0.033 | -0.067 | 0.0624 | -0.227 | -6.48 | 6.44 |
| N rate | uncontrolled | fixest, district fixed effects | 2024 | 0.00639 | 0.0291 | -0.0507 | 0.0635 | 0.641 | -4.94 | 6.55 |
| N rate | tier 1 | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | tier 1 | fixest, no district effects | 2013 | 0.0889 | 0.0375 | 0.0153 | 0.162 | 9.3 | 1.54 | 17.6 |
| N rate | tier 1 | fixest, no district effects | 2016 | -0.0101 | 0.0396 | -0.0877 | 0.0675 | -1.01 | -8.4 | 6.98 |
| N rate | tier 1 | fixest, no district effects | 2019 | 0.0319 | 0.0401 | -0.0466 | 0.111 | 3.25 | -4.56 | 11.7 |
| N rate | tier 1 | fixest, no district effects | 2024 | 0.0318 | 0.0333 | -0.0335 | 0.0972 | 3.23 | -3.3 | 10.2 |
| N rate | tier 1 | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | tier 1 | fixest, district fixed effects | 2013 | 0.0596 | 0.0342 | -0.00756 | 0.127 | 6.14 | -0.753 | 13.5 |
| N rate | tier 1 | fixest, district fixed effects | 2016 | 0.000954 | 0.0376 | -0.0727 | 0.0746 | 0.0954 | -7.02 | 7.75 |
| N rate | tier 1 | fixest, district fixed effects | 2019 | -4.46e-05 | 0.039 | -0.0766 | 0.0765 | -0.00446 | -7.37 | 7.95 |
| N rate | tier 1 | fixest, district fixed effects | 2024 | 0.0118 | 0.0326 | -0.0521 | 0.0757 | 1.19 | -5.07 | 7.86 |

**Table A-C3_covariate_effects.**  File `tables/C3_covariate_effects.csv`, 81 rows.

| term | estimate | std.error | conf.low | conf.high | fit |
|---|---|---|---|---|---|
| clim | 0.00291 | 0.0161 | -0.0287 | 0.0345 | log_pfp tier 1 |
| clim2 | -0.0182 | 0.013 | -0.0436 | 0.00722 | log_pfp tier 1 |
| gdd_100 | 0.00316 | 0.00295 | -0.00263 | 0.00894 | log_pfp tier 1 |
| OM_usedTRUE | 0.154 | 0.0214 | 0.112 | 0.196 | log_pfp tier 1 |
| plant_periodb_Nov | -0.127 | 0.0595 | -0.243 | -0.0104 | log_pfp tier 1 |
| plant_periodc_Dec | -0.145 | 0.0606 | -0.264 | -0.0266 | log_pfp tier 1 |
| plant_periodd_Jan | -0.184 | 0.0711 | -0.324 | -0.045 | log_pfp tier 1 |
| plant_periode_Feb_or_later | -0.416 | 0.2 | -0.809 | -0.0239 | log_pfp tier 1 |
| improvedTRUE | 0.001 | 0.0173 | -0.0329 | 0.0349 | log_pfp tier 1 |
| clim | -0.0125 | 0.0161 | -0.0441 | 0.019 | log_yield tier 1 |
| clim2 | -0.0173 | 0.013 | -0.0427 | 0.00813 | log_yield tier 1 |
| gdd_100 | 0.00389 | 0.00297 | -0.00193 | 0.00971 | log_yield tier 1 |
| OM_usedTRUE | 0.0353 | 0.0214 | -0.00661 | 0.0772 | log_yield tier 1 |
| plant_periodb_Nov | 0.0716 | 0.0595 | -0.0449 | 0.188 | log_yield tier 1 |
| plant_periodc_Dec | 0.0456 | 0.0608 | -0.0736 | 0.165 | log_yield tier 1 |
| plant_periodd_Jan | -0.0173 | 0.0714 | -0.157 | 0.123 | log_yield tier 1 |
| plant_periode_Feb_or_later | -0.254 | 0.2 | -0.646 | 0.138 | log_yield tier 1 |
| improvedTRUE | 0.197 | 0.0173 | 0.163 | 0.23 | log_yield tier 1 |
| clim | -0.0158 | 0.0126 | -0.0404 | 0.0088 | log_nrate tier 1 |
| clim2 | 0.00141 | 0.0101 | -0.0184 | 0.0212 | log_nrate tier 1 |
| gdd_100 | 0.000878 | 0.00231 | -0.00364 | 0.0054 | log_nrate tier 1 |
| OM_usedTRUE | -0.118 | 0.0167 | -0.151 | -0.0854 | log_nrate tier 1 |
| plant_periodb_Nov | 0.207 | 0.0465 | 0.115 | 0.298 | log_nrate tier 1 |
| plant_periodc_Dec | 0.201 | 0.0475 | 0.108 | 0.294 | log_nrate tier 1 |
| plant_periodd_Jan | 0.177 | 0.0557 | 0.0682 | 0.287 | log_nrate tier 1 |
| plant_periode_Feb_or_later | 0.172 | 0.156 | -0.134 | 0.478 | log_nrate tier 1 |
| improvedTRUE | 0.196 | 0.0135 | 0.17 | 0.223 | log_nrate tier 1 |
| clim | 0.000692 | 0.0256 | -0.0494 | 0.0508 | log_pfp tier 2 (2013-2024 rounds) |
| clim2 | -0.0143 | 0.02 | -0.0535 | 0.0249 | log_pfp tier 2 (2013-2024 rounds) |
| gdd_100 | 0.00712 | 0.00442 | -0.00154 | 0.0158 | log_pfp tier 2 (2013-2024 rounds) |
| OM_usedTRUE | 0.147 | 0.0304 | 0.0877 | 0.207 | log_pfp tier 2 (2013-2024 rounds) |
| plant_periodb_Nov | -0.128 | 0.083 | -0.291 | 0.0346 | log_pfp tier 2 (2013-2024 rounds) |
| plant_periodc_Dec | -0.134 | 0.0842 | -0.299 | 0.0307 | log_pfp tier 2 (2013-2024 rounds) |
| plant_periodd_Jan | -0.141 | 0.0985 | -0.334 | 0.052 | log_pfp tier 2 (2013-2024 rounds) |
| plant_periode_Feb_or_later | -0.384 | 0.252 | -0.877 | 0.109 | log_pfp tier 2 (2013-2024 rounds) |
| improvedTRUE | 0.0379 | 0.0261 | -0.0132 | 0.089 | log_pfp tier 2 (2013-2024 rounds) |
| cover_leftTRUE | -0.0752 | 0.0537 | -0.18 | 0.03 | log_pfp tier 2 (2013-2024 rounds) |
| cultivated_prevTRUE | 0.744 | 0.627 | -0.486 | 1.97 | log_pfp tier 2 (2013-2024 rounds) |
| burnedTRUE | 0.0799 | 0.0349 | 0.0115 | 0.148 | log_pfp tier 2 (2013-2024 rounds) |
| residue_removedTRUE | 0.078 | 0.0412 | -0.00272 | 0.159 | log_pfp tier 2 (2013-2024 rounds) |
| tillageconservation | 0.148 | 0.122 | -0.0899 | 0.386 | log_pfp tier 2 (2013-2024 rounds) |
| tillageother | -0.00592 | 0.353 | -0.697 | 0.685 | log_pfp tier 2 (2013-2024 rounds) |
| clim | -0.0135 | 0.0258 | -0.064 | 0.0369 | log_yield tier 2 (2013-2024 rounds) |
| clim2 | -0.0238 | 0.0201 | -0.0631 | 0.0155 | log_yield tier 2 (2013-2024 rounds) |
| gdd_100 | 0.0178 | 0.00447 | 0.00898 | 0.0265 | log_yield tier 2 (2013-2024 rounds) |
| OM_usedTRUE | 0.0498 | 0.0305 | -0.00992 | 0.109 | log_yield tier 2 (2013-2024 rounds) |
| plant_periodb_Nov | 0.145 | 0.0834 | -0.0187 | 0.308 | log_yield tier 2 (2013-2024 rounds) |
| plant_periodc_Dec | 0.145 | 0.085 | -0.0218 | 0.312 | log_yield tier 2 (2013-2024 rounds) |
| plant_periodd_Jan | 0.125 | 0.0998 | -0.0703 | 0.321 | log_yield tier 2 (2013-2024 rounds) |
| plant_periode_Feb_or_later | -0.103 | 0.253 | -0.598 | 0.392 | log_yield tier 2 (2013-2024 rounds) |
| improvedTRUE | 0.253 | 0.0261 | 0.201 | 0.304 | log_yield tier 2 (2013-2024 rounds) |
| cover_leftTRUE | -0.109 | 0.0537 | -0.215 | -0.00403 | log_yield tier 2 (2013-2024 rounds) |
| cultivated_prevTRUE | 1.15 | 0.628 | -0.0811 | 2.38 | log_yield tier 2 (2013-2024 rounds) |
| burnedTRUE | 0.0826 | 0.0349 | 0.0141 | 0.151 | log_yield tier 2 (2013-2024 rounds) |
| residue_removedTRUE | 0.0897 | 0.0412 | 0.00891 | 0.171 | log_yield tier 2 (2013-2024 rounds) |
| tillageconservation | -0.0403 | 0.122 | -0.279 | 0.198 | log_yield tier 2 (2013-2024 rounds) |
| tillageother | -0.0163 | 0.353 | -0.708 | 0.675 | log_yield tier 2 (2013-2024 rounds) |
| clim | -0.00941 | 0.0206 | -0.0498 | 0.031 | log_nrate tier 2 (2013-2024 rounds) |
| clim2 | -0.0123 | 0.0161 | -0.0438 | 0.0192 | log_nrate tier 2 (2013-2024 rounds) |
| gdd_100 | 0.0115 | 0.00354 | 0.00454 | 0.0184 | log_nrate tier 2 (2013-2024 rounds) |
| OM_usedTRUE | -0.0989 | 0.0243 | -0.147 | -0.0512 | log_nrate tier 2 (2013-2024 rounds) |
| plant_periodb_Nov | 0.295 | 0.0666 | 0.164 | 0.425 | log_nrate tier 2 (2013-2024 rounds) |
| plant_periodc_Dec | 0.309 | 0.0678 | 0.176 | 0.442 | log_nrate tier 2 (2013-2024 rounds) |
| plant_periodd_Jan | 0.299 | 0.0794 | 0.143 | 0.454 | log_nrate tier 2 (2013-2024 rounds) |
| plant_periode_Feb_or_later | 0.318 | 0.201 | -0.0772 | 0.712 | log_nrate tier 2 (2013-2024 rounds) |
| improvedTRUE | 0.216 | 0.0208 | 0.175 | 0.257 | log_nrate tier 2 (2013-2024 rounds) |
| cover_leftTRUE | -0.0264 | 0.0428 | -0.11 | 0.0575 | log_nrate tier 2 (2013-2024 rounds) |
| cultivated_prevTRUE | 0.427 | 0.501 | -0.554 | 1.41 | log_nrate tier 2 (2013-2024 rounds) |
| burnedTRUE | 0.00631 | 0.0279 | -0.0483 | 0.0609 | log_nrate tier 2 (2013-2024 rounds) |
| residue_removedTRUE | 0.0122 | 0.0329 | -0.0523 | 0.0766 | log_nrate tier 2 (2013-2024 rounds) |
| tillageconservation | -0.192 | 0.0969 | -0.382 | -0.00248 | log_nrate tier 2 (2013-2024 rounds) |
| tillageother | 0.0148 | 0.282 | -0.538 | 0.567 | log_nrate tier 2 (2013-2024 rounds) |
| clim | 0.0255 | 0.0222 | -0.018 | 0.069 | log_pfp tier 1 (EA field, 2010-2019) |
| clim2 | -0.00891 | 0.0167 | -0.0416 | 0.0238 | log_pfp tier 1 (EA field, 2010-2019) |
| gdd_100 | -0.000634 | 0.00392 | -0.00832 | 0.00705 | log_pfp tier 1 (EA field, 2010-2019) |
| OM_usedTRUE | 0.143 | 0.0281 | 0.0875 | 0.198 | log_pfp tier 1 (EA field, 2010-2019) |
| plant_periodb_Nov | -0.127 | 0.0803 | -0.285 | 0.03 | log_pfp tier 1 (EA field, 2010-2019) |
| plant_periodc_Dec | -0.128 | 0.0827 | -0.29 | 0.0342 | log_pfp tier 1 (EA field, 2010-2019) |
| plant_periodd_Jan | -0.193 | 0.1 | -0.39 | 0.00296 | log_pfp tier 1 (EA field, 2010-2019) |
| plant_periode_Feb_or_later | -0.161 | 0.263 | -0.676 | 0.355 | log_pfp tier 1 (EA field, 2010-2019) |
| improvedTRUE | 0.0128 | 0.0211 | -0.0285 | 0.054 | log_pfp tier 1 (EA field, 2010-2019) |

**Table A-C4_spatial_parameters.**  File `tables/C4_spatial_parameters.csv`, 42 rows.

| term | estimate | std.error | conf.low | conf.high | fit | plots |
|---|---|---|---|---|---|---|
| range | 206 | 70.4 | 105 | 402 | log_pfp uncontrolled | 11381 |
| phi | 0.911 | 0.00604 | 0.899 | 0.922 | log_pfp uncontrolled | 11381 |
| sigma_O | 0.197 | 0.0391 | 0.134 | 0.291 | log_pfp uncontrolled | 11381 |
| range | 201 | 68.6 | 103 | 393 | log_pfp tier 1 | 11381 |
| phi | 0.908 | 0.00602 | 0.896 | 0.92 | log_pfp tier 1 | 11381 |
| sigma_O | 0.194 | 0.0378 | 0.133 | 0.284 | log_pfp tier 1 | 11381 |
| range | 140 | 43 | 76.6 | 256 | log_yield uncontrolled | 11381 |
| phi | 0.912 | 0.00605 | 0.9 | 0.924 | log_yield uncontrolled | 11381 |
| sigma_O | 0.209 | 0.0358 | 0.149 | 0.292 | log_yield uncontrolled | 11381 |
| range | 130 | 40.8 | 70.5 | 241 | log_yield tier 1 | 11381 |
| phi | 0.906 | 0.00601 | 0.894 | 0.918 | log_yield tier 1 | 11381 |
| sigma_O | 0.215 | 0.0363 | 0.154 | 0.299 | log_yield tier 1 | 11381 |
| range | 91.3 | 33.2 | 44.8 | 186 | log_nrate uncontrolled | 11381 |
| phi | 0.716 | 0.00475 | 0.706 | 0.725 | log_nrate uncontrolled | 11381 |
| sigma_O | 0.185 | 0.0334 | 0.129 | 0.263 | log_nrate uncontrolled | 11381 |
| range | 67.4 | 26 | 31.6 | 144 | log_nrate tier 1 | 11381 |
| phi | 0.707 | 0.00469 | 0.698 | 0.716 | log_nrate tier 1 | 11381 |
| sigma_O | 0.2 | 0.0431 | 0.131 | 0.305 | log_nrate tier 1 | 11381 |
| range | 146 | 56.5 | 68.2 | 312 | log_pfp uncontrolled (2013-2024 rounds) | 4870 |
| phi | 0.896 | 0.0091 | 0.879 | 0.914 | log_pfp uncontrolled (2013-2024 rounds) | 4870 |
| sigma_O | 0.173 | 0.0326 | 0.119 | 0.25 | log_pfp uncontrolled (2013-2024 rounds) | 4870 |
| range | 130 | 51.4 | 59.7 | 282 | log_pfp tier 2 (2013-2024 rounds) | 4870 |
| phi | 0.892 | 0.00906 | 0.874 | 0.91 | log_pfp tier 2 (2013-2024 rounds) | 4870 |
| sigma_O | 0.178 | 0.0333 | 0.123 | 0.257 | log_pfp tier 2 (2013-2024 rounds) | 4870 |
| range | 114 | 46.8 | 50.8 | 255 | log_yield uncontrolled (2013-2024 rounds) | 4870 |
| phi | 0.905 | 0.0092 | 0.887 | 0.924 | log_yield uncontrolled (2013-2024 rounds) | 4870 |
| sigma_O | 0.198 | 0.0386 | 0.135 | 0.29 | log_yield uncontrolled (2013-2024 rounds) | 4870 |
| range | 78.6 | 33.6 | 34.1 | 182 | log_yield tier 2 (2013-2024 rounds) | 4870 |
| phi | 0.892 | 0.00907 | 0.875 | 0.91 | log_yield tier 2 (2013-2024 rounds) | 4870 |
| sigma_O | 0.224 | 0.0493 | 0.145 | 0.345 | log_yield tier 2 (2013-2024 rounds) | 4870 |
| range | 43.1 | 26.4 | 12.9 | 144 | log_nrate uncontrolled (2013-2024 rounds) | 4870 |
| phi | 0.723 | 0.00735 | 0.709 | 0.738 | log_nrate uncontrolled (2013-2024 rounds) | 4870 |
| sigma_O | 0.256 | 0.106 | 0.114 | 0.576 | log_nrate uncontrolled (2013-2024 rounds) | 4870 |
| range | 7.26 | 80.9 | 2.4e-09 | 2.19e+10 | log_nrate tier 2 (2013-2024 rounds) | 4870 |
| phi | 0.712 | 0.00723 | 0.698 | 0.726 | log_nrate tier 2 (2013-2024 rounds) | 4870 |
| sigma_O | 1.1 | 12.1 | 5.62e-10 | 2.17e+09 | log_nrate tier 2 (2013-2024 rounds) | 4870 |
| range | 12.4 | 1.33 | 10 | 15.3 | log_pfp uncontrolled (EA field, 2010-2019) | 7172 |
| phi | 0.808 | 0.00749 | 0.794 | 0.823 | log_pfp uncontrolled (EA field, 2010-2019) | 7172 |
| sigma_O | 0.44 | 0.019 | 0.404 | 0.478 | log_pfp uncontrolled (EA field, 2010-2019) | 7172 |
| range | 12.1 | 1.32 | 9.77 | 15 | log_pfp tier 1 (EA field, 2010-2019) | 7172 |
| phi | 0.807 | 0.00746 | 0.792 | 0.821 | log_pfp tier 1 (EA field, 2010-2019) | 7172 |
| sigma_O | 0.437 | 0.0189 | 0.401 | 0.475 | log_pfp tier 1 (EA field, 2010-2019) | 7172 |

**Table A-C5_robustness_controlled.**  File `tables/C5_robustness_controlled.csv`, 44 rows.

| quantity | estimate | se | ci low | ci high | plots | check | controls | pct | pct low | pct high | verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|
| per-year trend | 0.00425 | 0.00272 | -0.00109 | 0.00959 | 26951 | rung L1  | uncontrolled | 0.426 | -0.109 | 0.964 | no significant trend |
| per-year trend | 0.00448 | 0.00279 | -0.000987 | 0.00995 | 26951 | rung L1  | tier 1 | 0.449 | -0.0987 | 1 | no significant trend |
| per-year trend | -0.0103 | 0.0026 | -0.0154 | -0.00521 | 31511 | rung L2  | uncontrolled | -1.03 | -1.53 | -0.52 | decline |
| per-year trend | -0.00957 | 0.00269 | -0.0148 | -0.00429 | 31511 | rung L2  | tier 1 | -0.952 | -1.47 | -0.429 | decline |
| per-year trend | -0.0164 | 0.0024 | -0.0211 | -0.0117 | 29506 | rung L3  | uncontrolled | -1.62 | -2.09 | -1.16 | decline |
| per-year trend | -0.0147 | 0.00249 | -0.0196 | -0.00987 | 29506 | rung L3  | tier 1 | -1.46 | -1.94 | -0.982 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | rung L4 (main) | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0218 | 0.00332 | -0.0283 | -0.0153 | 11381 | rung L4 (main) | tier 1 | -2.15 | -2.79 | -1.52 | decline |
| per-year trend | 0.00374 | 0.00287 | -0.00188 | 0.00936 | 9188 | rung L5  | uncontrolled | 0.375 | -0.188 | 0.94 | no significant trend |
| per-year trend | 0.00644 | 0.00302 | 0.000522 | 0.0124 | 9188 | rung L5  | tier 1 | 0.646 | 0.0522 | 1.24 | increase |
| per-year trend | 0.00216 | 0.00322 | -0.00414 | 0.00847 | 9311 | S6 unshelled harvests dropped | uncontrolled | 0.217 | -0.413 | 0.851 | no significant trend |
| per-year trend | 0.0048 | 0.00332 | -0.0017 | 0.0113 | 9311 | S6 unshelled harvests dropped | tier 1 | 0.482 | -0.17 | 1.14 | no significant trend |
| per-year trend | 0.000883 | 0.00315 | -0.00529 | 0.00706 | 9692 | S8 unshelled ox-cart harvests dropped | uncontrolled | 0.0883 | -0.528 | 0.708 | no significant trend |
| per-year trend | 0.00364 | 0.00326 | -0.00276 | 0.01 | 9692 | S8 unshelled ox-cart harvests dropped | tier 1 | 0.365 | -0.276 | 1.01 | no significant trend |
| per-year trend | -0.0214 | 0.00486 | -0.0309 | -0.0119 | 7172 | plots with EA coordinates only (no 2024) | uncontrolled | -2.12 | -3.05 | -1.18 | decline |
| per-year trend | -0.0196 | 0.00579 | -0.0309 | -0.0082 | 7172 | plots with EA coordinates only (no 2024) | tier 1 | -1.94 | -3.04 | -0.817 | decline |
| per-year trend | -0.0214 | 0.00469 | -0.0305 | -0.0122 | 7549 | planting month, 2013-2024 plots with half-month known | uncontrolled | -2.11 | -3.01 | -1.21 | decline |
| per-year trend | -0.0241 | 0.00462 | -0.0331 | -0.015 | 7549 | planting month, 2013-2024 plots with half-month known | tier 1 | -2.38 | -3.26 | -1.49 | decline |
| per-year trend | -0.0214 | 0.00469 | -0.0305 | -0.0122 | 7549 | planting half-month, 2013-2024 plots with half-month known | uncontrolled | -2.11 | -3.01 | -1.21 | decline |
| per-year trend | -0.0242 | 0.00464 | -0.0333 | -0.0151 | 7549 | planting half-month, 2013-2024 plots with half-month known | tier 1 | -2.39 | -3.27 | -1.5 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | planting half-month, half unknown as own level (all rounds) | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0237 | 0.00403 | -0.0316 | -0.0158 | 11381 | planting half-month, half unknown as own level (all rounds) | tier 1 | -2.35 | -3.11 | -1.57 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | district-mean climate for every plot | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0214 | 0.00329 | -0.0279 | -0.015 | 11381 | district-mean climate for every plot | tier 1 | -2.12 | -2.75 | -1.49 | decline |
| per-year trend | -0.0164 | 0.00325 | -0.0227 | -0.01 | 11381 | no district fixed effects | uncontrolled | -1.62 | -2.25 | -0.996 | decline |
| per-year trend | -0.014 | 0.00352 | -0.0209 | -0.00708 | 11381 | no district fixed effects | tier 1 | -1.39 | -2.07 | -0.706 | decline |
| per-year trend | -0.0179 | 0.00229 | -0.0224 | -0.0134 | 11381 | unweighted | uncontrolled | -1.77 | -2.21 | -1.33 | decline |
| per-year trend | -0.0166 | 0.00243 | -0.0213 | -0.0118 | 11381 | unweighted | tier 1 | -1.64 | -2.11 | -1.17 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | climate index spei_DJFMA | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0207 | 0.00323 | -0.027 | -0.0144 | 11381 | climate index spei_DJFMA | tier 1 | -2.05 | -2.66 | -1.43 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | climate index spei_JF | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0218 | 0.00309 | -0.0279 | -0.0158 | 11381 | climate index spei_JF | tier 1 | -2.16 | -2.75 | -1.57 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | climate index spi_JF | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0238 | 0.00317 | -0.03 | -0.0176 | 11381 | climate index spi_JF | tier 1 | -2.35 | -2.95 | -1.74 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | climate index spi_JFM | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0238 | 0.00337 | -0.0304 | -0.0172 | 11381 | climate index spi_JFM | tier 1 | -2.35 | -2.99 | -1.7 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | climate index spi_DJFMA | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0227 | 0.00321 | -0.0289 | -0.0164 | 11381 | climate index spi_DJFMA | tier 1 | -2.24 | -2.85 | -1.62 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | climate index anom_JF | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0238 | 0.00319 | -0.03 | -0.0175 | 11381 | climate index anom_JF | tier 1 | -2.35 | -2.96 | -1.74 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | climate index anom_JFM | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0233 | 0.00338 | -0.0299 | -0.0167 | 11381 | climate index anom_JFM | tier 1 | -2.31 | -2.95 | -1.66 | decline |
| per-year trend | -0.0222 | 0.00303 | -0.0281 | -0.0163 | 11381 | climate index anom_DJFMA | uncontrolled | -2.2 | -2.78 | -1.62 | decline |
| per-year trend | -0.0219 | 0.0032 | -0.0282 | -0.0157 | 11381 | climate index anom_DJFMA | tier 1 | -2.17 | -2.78 | -1.55 | decline |

**Table A-C6_svc_slope_summary.**  File `tables/C6_svc_slope_summary.csv`, 1 rows.

| grid cells | median pct year | p10 pct year | p90 pct year | share cells negative | sd zeta per year | sanity ok |
|---|---|---|---|---|---|---|
| 3909 | -1.37 | -5.12 | 0.747 | 0.732 | 0.0298 | TRUE |

**Table A-decision_effects.**  File `tables/decision_effects.csv`, 9 rows.

| step | rows before | rows after |
|---|---|---|
| apply_H1_H2 | 64224 | 64224 |
| apply_P1 | 64224 | 64224 |
| apply_D1 | 64224 | 63820 |
| apply_A | 63820 | 63820 |
| apply_A4 | 63820 | 63820 |
| A2 reported area replaces GPS: 1338 | NA | NA |
| A1/A3 flagged: 618 | NA | NA |
| A4 yield cap: 265; area cap: 2 | NA | NA |
| unshelled plots: 8213 | NA | NA |

**Table A-Fig2_wave_contrasts.**  File `tables/Fig2_wave_contrasts.csv`, 25 rows.

| wave | gm | lo | hi | diff lo | diff hi | sig | trend | b | b lo | b hi | n | area | design |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2010 | 25 | 23.5 | 26.6 | NA | NA | TRUE | -1.67% per year (-2.29 to -1.05) | -0.0169 | -0.0232 | -0.0106 | 11622 | Malawi | Cross-sections |
| 2013 | 23.2 | 21 | 25.6 | -0.194 | 0.0418 | FALSE | -1.67% per year (-2.29 to -1.05) | -0.0169 | -0.0232 | -0.0106 | 11622 | Malawi | Cross-sections |
| 2016 | 18.5 | 17.3 | 19.8 | -0.394 | -0.21 | TRUE | -1.67% per year (-2.29 to -1.05) | -0.0169 | -0.0232 | -0.0106 | 11622 | Malawi | Cross-sections |
| 2019 | 22.1 | 20.6 | 23.6 | -0.217 | -0.0349 | TRUE | -1.67% per year (-2.29 to -1.05) | -0.0169 | -0.0232 | -0.0106 | 11622 | Malawi | Cross-sections |
| 2024 | 19.2 | 18.2 | 20.3 | -0.348 | -0.182 | TRUE | -1.67% per year (-2.29 to -1.05) | -0.0169 | -0.0232 | -0.0106 | 11622 | Malawi | Cross-sections |
| 2010 | 18.9 | 17.4 | 20.6 | NA | NA | TRUE | -0.94% per year (-2.20 to +0.33) | -0.00621 | -0.0184 | 0.00603 | 3341 | Malawi | IHPS panel |
| 2013 | 23.1 | 21.1 | 25.4 | 0.0844 | 0.32 | TRUE | -0.94% per year (-2.20 to +0.33) | -0.00621 | -0.0184 | 0.00603 | 3341 | Malawi | IHPS panel |
| 2016 | 15.7 | 14.2 | 17.3 | -0.312 | -0.0618 | TRUE | -0.94% per year (-2.20 to +0.33) | -0.00621 | -0.0184 | 0.00603 | 3341 | Malawi | IHPS panel |
| 2019 | 21.6 | 19.2 | 24.2 | -0.0124 | 0.277 | FALSE | -0.94% per year (-2.20 to +0.33) | -0.00621 | -0.0184 | 0.00603 | 3341 | Malawi | IHPS panel |
| 2024 | 17.6 | 15 | 20.7 | -0.249 | 0.108 | FALSE | -0.94% per year (-2.20 to +0.33) | -0.00621 | -0.0184 | 0.00603 | 3341 | Malawi | IHPS panel |
| 2010 | 16.2 | 15 | 17.6 | NA | NA | TRUE | +0.75% per year (-0.26 to +1.77) | 0.00743 | -0.00264 | 0.0175 | 2799 | North | Cross-sections |
| 2013 | 15.9 | 14.1 | 17.9 | -0.164 | 0.12 | FALSE | +0.75% per year (-0.26 to +1.77) | 0.00743 | -0.00264 | 0.0175 | 2799 | North | Cross-sections |
| 2016 | 16.4 | 14.4 | 18.8 | -0.145 | 0.169 | FALSE | +0.75% per year (-0.26 to +1.77) | 0.00743 | -0.00264 | 0.0175 | 2799 | North | Cross-sections |
| 2019 | 20.6 | 17.6 | 24.2 | 0.0619 | 0.416 | TRUE | +0.75% per year (-0.26 to +1.77) | 0.00743 | -0.00264 | 0.0175 | 2799 | North | Cross-sections |
| 2024 | 17.2 | 15.6 | 18.9 | -0.0686 | 0.181 | FALSE | +0.75% per year (-0.26 to +1.77) | 0.00743 | -0.00264 | 0.0175 | 2799 | North | Cross-sections |
| 2010 | 31.5 | 29.4 | 33.7 | NA | NA | TRUE | -2.87% per year (-3.62 to -2.11) | -0.0291 | -0.0369 | -0.0214 | 6312 | Central | Cross-sections |
| 2013 | 29.9 | 25.8 | 34.7 | -0.215 | 0.111 | FALSE | -2.87% per year (-3.62 to -2.11) | -0.0291 | -0.0369 | -0.0214 | 6312 | Central | Cross-sections |
| 2016 | 21.6 | 19.7 | 23.6 | -0.49 | -0.267 | TRUE | -2.87% per year (-3.62 to -2.11) | -0.0291 | -0.0369 | -0.0214 | 6312 | Central | Cross-sections |
| 2019 | 23.8 | 21.8 | 26 | -0.389 | -0.169 | TRUE | -2.87% per year (-3.62 to -2.11) | -0.0291 | -0.0369 | -0.0214 | 6312 | Central | Cross-sections |
| 2024 | 20.9 | 19.6 | 22.3 | -0.504 | -0.317 | TRUE | -2.87% per year (-3.62 to -2.11) | -0.0291 | -0.0369 | -0.0214 | 6312 | Central | Cross-sections |
| 2010 | 17.6 | 15.5 | 19.9 | NA | NA | TRUE | -2.24% per year (-3.46 to -1.01) | -0.0227 | -0.0352 | -0.0101 | 2511 | South | Cross-sections |
| 2013 | 18.8 | 17.1 | 20.6 | -0.0922 | 0.221 | FALSE | -2.24% per year (-3.46 to -1.01) | -0.0227 | -0.0352 | -0.0101 | 2511 | South | Cross-sections |
| 2016 | 13.4 | 12.3 | 14.7 | -0.424 | -0.115 | TRUE | -2.24% per year (-3.46 to -1.01) | -0.0227 | -0.0352 | -0.0101 | 2511 | South | Cross-sections |
| 2019 | 18.4 | 16.2 | 20.8 | -0.131 | 0.22 | FALSE | -2.24% per year (-3.46 to -1.01) | -0.0227 | -0.0352 | -0.0101 | 2511 | South | Cross-sections |
| 2024 | 13.1 | 11.3 | 15.3 | -0.488 | -0.097 | TRUE | -2.24% per year (-3.46 to -1.01) | -0.0227 | -0.0352 | -0.0101 | 2511 | South | Cross-sections |

**Table A-H1_trend_models.**  File `tables/H1_trend_models.csv`, 60 rows.

| model | term | estimate | se | p | ci low | ci high | n | outcome | pct per year | pct low | pct high | verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| lev_w | factor(wave)2010 | 3.22 | 0.0314 | 0 | 3.16 | 3.28 | 11622 | PFP-N | NA | NA | NA | NA |
| lev_w | factor(wave)2013 | 3.14 | 0.0511 | 0 | 3.04 | 3.24 | 11622 | PFP-N | NA | NA | NA | NA |
| lev_w | factor(wave)2016 | 2.92 | 0.0349 | 0 | 2.85 | 2.99 | 11622 | PFP-N | NA | NA | NA | NA |
| lev_w | factor(wave)2019 | 3.09 | 0.0341 | 0 | 3.03 | 3.16 | 11622 | PFP-N | NA | NA | NA | NA |
| lev_w | factor(wave)2024 | 2.96 | 0.0284 | 0 | 2.9 | 3.01 | 11622 | PFP-N | NA | NA | NA | NA |
| lin_w | (Intercept) | 3.18 | 0.0321 | 0 | 3.12 | 3.24 | 11622 | PFP-N | NA | NA | NA | NA |
| lin_w | year_t | -0.0169 | 0.00322 | 1.71e-07 | -0.0232 | -0.0106 | 11622 | PFP-N | -1.67 | -2.29 | -1.05 | decline |
| lin_u | (Intercept) | 3.1 | 0.0234 | 0 | 3.06 | 3.15 | 11622 | PFP-N | NA | NA | NA | NA |
| lin_u | year_t | -0.0137 | 0.00253 | 7.87e-08 | -0.0186 | -0.00869 | 11622 | PFP-N | -1.36 | -1.85 | -0.865 | decline |
| plev_w | factor(wave)2010 | 2.94 | 0.0431 | 0 | 2.85 | 3.02 | 3341 | PFP-N | NA | NA | NA | NA |
| plev_w | factor(wave)2013 | 3.14 | 0.047 | 0 | 3.05 | 3.23 | 3341 | PFP-N | NA | NA | NA | NA |
| plev_w | factor(wave)2016 | 2.75 | 0.0493 | 4.35e-322 | 2.65 | 2.85 | 3341 | PFP-N | NA | NA | NA | NA |
| plev_w | factor(wave)2019 | 3.07 | 0.0586 | 2.07e-300 | 2.96 | 3.19 | 3341 | PFP-N | NA | NA | NA | NA |
| plev_w | factor(wave)2024 | 2.87 | 0.0824 | 4.49e-179 | 2.71 | 3.03 | 3341 | PFP-N | NA | NA | NA | NA |
| fe_w | year_t | -0.00949 | 0.00652 | 0.146 | -0.0223 | 0.00331 | 2987 | PFP-N | -0.945 | -2.2 | 0.331 | no significant trend |
| fe_u | year_t | -0.018 | 0.005 | 0.000346 | -0.0278 | -0.00816 | 3083 | PFP-N | -1.78 | -2.74 | -0.813 | decline |
| fei_w | wave::2013 | 0.167 | 0.0681 | 0.0143 | 0.0336 | 0.301 | 2987 | PFP-N | NA | NA | NA | NA |
| fei_w | wave::2016 | -0.261 | 0.0763 | 0.000649 | -0.411 | -0.111 | 2987 | PFP-N | NA | NA | NA | NA |
| fei_w | wave::2019 | -0.00225 | 0.0908 | 0.98 | -0.18 | 0.176 | 2987 | PFP-N | NA | NA | NA | NA |
| fei_w | wave::2024 | -0.0923 | 0.103 | 0.368 | -0.294 | 0.109 | 2987 | PFP-N | NA | NA | NA | NA |
| lev_w | factor(wave)2010 | 7.22 | 0.0261 | 0 | 7.17 | 7.27 | 11622 | Yield | NA | NA | NA | NA |
| lev_w | factor(wave)2013 | 7.23 | 0.0528 | 0 | 7.13 | 7.33 | 11622 | Yield | NA | NA | NA | NA |
| lev_w | factor(wave)2016 | 6.91 | 0.0365 | 0 | 6.84 | 6.98 | 11622 | Yield | NA | NA | NA | NA |
| lev_w | factor(wave)2019 | 7.12 | 0.0325 | 0 | 7.05 | 7.18 | 11622 | Yield | NA | NA | NA | NA |
| lev_w | factor(wave)2024 | 6.98 | 0.0304 | 0 | 6.92 | 7.04 | 11622 | Yield | NA | NA | NA | NA |
| lin_w | (Intercept) | 7.22 | 0.0322 | 0 | 7.15 | 7.28 | 11622 | Yield | NA | NA | NA | NA |
| lin_w | year_t | -0.0178 | 0.00328 | 6.68e-08 | -0.0242 | -0.0114 | 11622 | Yield | -1.76 | -2.39 | -1.13 | decline |
| lin_u | (Intercept) | 7.17 | 0.0196 | 0 | 7.13 | 7.21 | 11622 | Yield | NA | NA | NA | NA |
| lin_u | year_t | -0.0158 | 0.00236 | 3.01e-11 | -0.0204 | -0.0111 | 11622 | Yield | -1.56 | -2.02 | -1.11 | decline |
| plev_w | factor(wave)2010 | 7.06 | 0.0432 | 0 | 6.98 | 7.15 | 3341 | Yield | NA | NA | NA | NA |
| plev_w | factor(wave)2013 | 7.22 | 0.0492 | 0 | 7.12 | 7.32 | 3341 | Yield | NA | NA | NA | NA |
| plev_w | factor(wave)2016 | 6.83 | 0.0523 | 0 | 6.72 | 6.93 | 3341 | Yield | NA | NA | NA | NA |
| plev_w | factor(wave)2019 | 7.03 | 0.0575 | 0 | 6.92 | 7.14 | 3341 | Yield | NA | NA | NA | NA |
| plev_w | factor(wave)2024 | 6.85 | 0.0867 | 0 | 6.68 | 7.02 | 3341 | Yield | NA | NA | NA | NA |
| fe_w | year_t | -0.0216 | 0.00649 | 0.00093 | -0.0343 | -0.00883 | 2987 | Yield | -2.13 | -3.37 | -0.88 | decline |
| fe_u | year_t | -0.026 | 0.00497 | 2.17e-07 | -0.0358 | -0.0163 | 3083 | Yield | -2.57 | -3.51 | -1.61 | decline |
| fei_w | wave::2013 | 0.0998 | 0.064 | 0.12 | -0.0259 | 0.225 | 2987 | Yield | NA | NA | NA | NA |
| fei_w | wave::2016 | -0.302 | 0.0687 | 1.24e-05 | -0.437 | -0.167 | 2987 | Yield | NA | NA | NA | NA |
| fei_w | wave::2019 | -0.134 | 0.0726 | 0.065 | -0.277 | 0.00837 | 2987 | Yield | NA | NA | NA | NA |
| fei_w | wave::2024 | -0.265 | 0.1 | 0.00857 | -0.462 | -0.0675 | 2987 | Yield | NA | NA | NA | NA |
| lev_w | factor(wave)2010 | 4 | 0.0197 | 0 | 3.96 | 4.04 | 11622 | N rate | NA | NA | NA | NA |
| lev_w | factor(wave)2013 | 4.09 | 0.0297 | 0 | 4.03 | 4.14 | 11622 | N rate | NA | NA | NA | NA |
| lev_w | factor(wave)2016 | 3.99 | 0.0251 | 0 | 3.94 | 4.04 | 11622 | N rate | NA | NA | NA | NA |
| lev_w | factor(wave)2019 | 4.02 | 0.0279 | 0 | 3.97 | 4.08 | 11622 | N rate | NA | NA | NA | NA |
| lev_w | factor(wave)2024 | 4.03 | 0.0218 | 0 | 3.99 | 4.07 | 11622 | N rate | NA | NA | NA | NA |
| lin_w | (Intercept) | 4.04 | 0.0196 | 0 | 4 | 4.08 | 11622 | N rate | NA | NA | NA | NA |
| lin_w | year_t | -0.000906 | 0.0022 | 0.68 | -0.00521 | 0.0034 | 11622 | N rate | -0.0906 | -0.52 | 0.341 | no significant trend |
| lin_u | (Intercept) | 4.07 | 0.0152 | 0 | 4.04 | 4.1 | 11622 | N rate | NA | NA | NA | NA |
| lin_u | year_t | -0.0021 | 0.00171 | 0.22 | -0.00545 | 0.00126 | 11622 | N rate | -0.209 | -0.544 | 0.126 | no significant trend |
| plev_w | factor(wave)2010 | 4.13 | 0.0329 | 0 | 4.06 | 4.19 | 3341 | N rate | NA | NA | NA | NA |
| plev_w | factor(wave)2013 | 4.08 | 0.037 | 0 | 4.01 | 4.15 | 3341 | N rate | NA | NA | NA | NA |
| plev_w | factor(wave)2016 | 4.08 | 0.035 | 0 | 4.01 | 4.14 | 3341 | N rate | NA | NA | NA | NA |
| plev_w | factor(wave)2019 | 3.96 | 0.0546 | 0 | 3.85 | 4.06 | 3341 | N rate | NA | NA | NA | NA |
| plev_w | factor(wave)2024 | 3.99 | 0.0688 | 0 | 3.85 | 4.12 | 3341 | N rate | NA | NA | NA | NA |
| fe_w | year_t | -0.0121 | 0.00473 | 0.0109 | -0.0214 | -0.00279 | 2987 | N rate | -1.2 | -2.11 | -0.279 | decline |
| fe_u | year_t | -0.00803 | 0.00367 | 0.029 | -0.0152 | -0.000823 | 3083 | N rate | -0.8 | -1.51 | -0.0822 | decline |
| fei_w | wave::2013 | -0.0676 | 0.0539 | 0.21 | -0.173 | 0.0381 | 2987 | N rate | NA | NA | NA | NA |
| fei_w | wave::2016 | -0.0409 | 0.0488 | 0.402 | -0.137 | 0.055 | 2987 | N rate | NA | NA | NA | NA |
| fei_w | wave::2019 | -0.132 | 0.0683 | 0.0536 | -0.266 | 0.00203 | 2987 | N rate | NA | NA | NA | NA |
| fei_w | wave::2024 | -0.172 | 0.0736 | 0.0194 | -0.317 | -0.028 | 2987 | N rate | NA | NA | NA | NA |

**Table A-H1_wave_levels.**  File `tables/H1_wave_levels.csv`, 75 rows.

| model | term | estimate | se | p | ci low | ci high | n | region | outcome | wave | gmean | gm low | gm high |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| cross-section | factor(wave)2010 | 3.22 | 0.0314 | 0 | 3.16 | 3.28 | 11622 | Malawi | PFP-N | 2010 | 25 | 23.5 | 26.6 |
| cross-section | factor(wave)2013 | 3.14 | 0.0511 | 0 | 3.04 | 3.24 | 11622 | Malawi | PFP-N | 2013 | 23.2 | 21 | 25.6 |
| cross-section | factor(wave)2016 | 2.92 | 0.0349 | 0 | 2.85 | 2.99 | 11622 | Malawi | PFP-N | 2016 | 18.5 | 17.3 | 19.8 |
| cross-section | factor(wave)2019 | 3.09 | 0.0341 | 0 | 3.03 | 3.16 | 11622 | Malawi | PFP-N | 2019 | 22.1 | 20.6 | 23.6 |
| cross-section | factor(wave)2024 | 2.96 | 0.0284 | 0 | 2.9 | 3.01 | 11622 | Malawi | PFP-N | 2024 | 19.2 | 18.2 | 20.3 |
| panel | factor(wave)2010 | 2.94 | 0.0431 | 0 | 2.85 | 3.02 | 3341 | Malawi | PFP-N | 2010 | 18.9 | 17.4 | 20.6 |
| panel | factor(wave)2013 | 3.14 | 0.047 | 0 | 3.05 | 3.23 | 3341 | Malawi | PFP-N | 2013 | 23.1 | 21.1 | 25.4 |
| panel | factor(wave)2016 | 2.75 | 0.0493 | 4.35e-322 | 2.65 | 2.85 | 3341 | Malawi | PFP-N | 2016 | 15.7 | 14.2 | 17.3 |
| panel | factor(wave)2019 | 3.07 | 0.0586 | 2.07e-300 | 2.96 | 3.19 | 3341 | Malawi | PFP-N | 2019 | 21.6 | 19.2 | 24.2 |
| panel | factor(wave)2024 | 2.87 | 0.0824 | 4.49e-179 | 2.71 | 3.03 | 3341 | Malawi | PFP-N | 2024 | 17.6 | 15 | 20.7 |
| cross-section | factor(wave)2010 | 3.45 | 0.0345 | 0 | 3.38 | 3.52 | 6312 | CENTRAL | PFP-N | 2010 | 31.5 | 29.4 | 33.7 |
| cross-section | factor(wave)2013 | 3.4 | 0.0756 | 1.14e-240 | 3.25 | 3.55 | 6312 | CENTRAL | PFP-N | 2013 | 29.9 | 25.8 | 34.7 |
| cross-section | factor(wave)2016 | 3.07 | 0.0452 | 0 | 2.98 | 3.16 | 6312 | CENTRAL | PFP-N | 2016 | 21.6 | 19.7 | 23.6 |
| cross-section | factor(wave)2019 | 3.17 | 0.0442 | 0 | 3.08 | 3.26 | 6312 | CENTRAL | PFP-N | 2019 | 23.8 | 21.8 | 26 |
| cross-section | factor(wave)2024 | 3.04 | 0.0328 | 0 | 2.97 | 3.1 | 6312 | CENTRAL | PFP-N | 2024 | 20.9 | 19.6 | 22.3 |
| cross-section | factor(wave)2010 | 2.79 | 0.0402 | 1.21e-254 | 2.71 | 2.87 | 2799 | NORTH | PFP-N | 2010 | 16.2 | 15 | 17.6 |
| cross-section | factor(wave)2013 | 2.77 | 0.0598 | 2.09e-180 | 2.65 | 2.88 | 2799 | NORTH | PFP-N | 2013 | 15.9 | 14.1 | 17.9 |
| cross-section | factor(wave)2016 | 2.8 | 0.0689 | 8.13e-159 | 2.66 | 2.94 | 2799 | NORTH | PFP-N | 2016 | 16.4 | 14.4 | 18.8 |
| cross-section | factor(wave)2019 | 3.03 | 0.0807 | 6.17e-146 | 2.87 | 3.19 | 2799 | NORTH | PFP-N | 2019 | 20.6 | 17.6 | 24.2 |
| cross-section | factor(wave)2024 | 2.84 | 0.0491 | 6.99e-221 | 2.75 | 2.94 | 2799 | NORTH | PFP-N | 2024 | 17.2 | 15.6 | 18.9 |
| cross-section | factor(wave)2010 | 2.87 | 0.0631 | 1.09e-228 | 2.74 | 2.99 | 2511 | SOUTH | PFP-N | 2010 | 17.6 | 15.5 | 19.9 |
| cross-section | factor(wave)2013 | 2.93 | 0.0487 | 3.03e-307 | 2.84 | 3.03 | 2511 | SOUTH | PFP-N | 2013 | 18.8 | 17.1 | 20.6 |
| cross-section | factor(wave)2016 | 2.6 | 0.047 | 4.03e-282 | 2.51 | 2.69 | 2511 | SOUTH | PFP-N | 2016 | 13.4 | 12.3 | 14.7 |
| cross-section | factor(wave)2019 | 2.91 | 0.0631 | 1.78e-232 | 2.79 | 3.04 | 2511 | SOUTH | PFP-N | 2019 | 18.4 | 16.2 | 20.8 |
| cross-section | factor(wave)2024 | 2.58 | 0.077 | 1.41e-156 | 2.42 | 2.73 | 2511 | SOUTH | PFP-N | 2024 | 13.1 | 11.3 | 15.3 |
| cross-section | factor(wave)2010 | 7.22 | 0.0261 | 0 | 7.17 | 7.27 | 11622 | Malawi | Yield | 2010 | 1.37e+03 | 1.3e+03 | 1.44e+03 |
| cross-section | factor(wave)2013 | 7.23 | 0.0528 | 0 | 7.13 | 7.33 | 11622 | Malawi | Yield | 2013 | 1.38e+03 | 1.24e+03 | 1.53e+03 |
| cross-section | factor(wave)2016 | 6.91 | 0.0365 | 0 | 6.84 | 6.98 | 11622 | Malawi | Yield | 2016 | 1e+03 | 934 | 1.08e+03 |
| cross-section | factor(wave)2019 | 7.12 | 0.0325 | 0 | 7.05 | 7.18 | 11622 | Malawi | Yield | 2019 | 1.23e+03 | 1.16e+03 | 1.32e+03 |
| cross-section | factor(wave)2024 | 6.98 | 0.0304 | 0 | 6.92 | 7.04 | 11622 | Malawi | Yield | 2024 | 1.08e+03 | 1.02e+03 | 1.14e+03 |
| panel | factor(wave)2010 | 7.06 | 0.0432 | 0 | 6.98 | 7.15 | 3341 | Malawi | Yield | 2010 | 1.17e+03 | 1.07e+03 | 1.27e+03 |
| panel | factor(wave)2013 | 7.22 | 0.0492 | 0 | 7.12 | 7.32 | 3341 | Malawi | Yield | 2013 | 1.37e+03 | 1.24e+03 | 1.51e+03 |
| panel | factor(wave)2016 | 6.83 | 0.0523 | 0 | 6.72 | 6.93 | 3341 | Malawi | Yield | 2016 | 923 | 833 | 1.02e+03 |
| panel | factor(wave)2019 | 7.03 | 0.0575 | 0 | 6.92 | 7.14 | 3341 | Malawi | Yield | 2019 | 1.13e+03 | 1.01e+03 | 1.26e+03 |
| panel | factor(wave)2024 | 6.85 | 0.0867 | 0 | 6.68 | 7.02 | 3341 | Malawi | Yield | 2024 | 947 | 799 | 1.12e+03 |
| cross-section | factor(wave)2010 | 7.39 | 0.0313 | 0 | 7.33 | 7.45 | 6312 | CENTRAL | Yield | 2010 | 1.62e+03 | 1.52e+03 | 1.72e+03 |
| cross-section | factor(wave)2013 | 7.43 | 0.0832 | 0 | 7.27 | 7.6 | 6312 | CENTRAL | Yield | 2013 | 1.69e+03 | 1.44e+03 | 1.99e+03 |
| cross-section | factor(wave)2016 | 7.08 | 0.0437 | 0 | 6.99 | 7.16 | 6312 | CENTRAL | Yield | 2016 | 1.19e+03 | 1.09e+03 | 1.29e+03 |
| cross-section | factor(wave)2019 | 7.15 | 0.0403 | 0 | 7.07 | 7.23 | 6312 | CENTRAL | Yield | 2019 | 1.27e+03 | 1.18e+03 | 1.38e+03 |
| cross-section | factor(wave)2024 | 7.05 | 0.0363 | 0 | 6.98 | 7.12 | 6312 | CENTRAL | Yield | 2024 | 1.15e+03 | 1.08e+03 | 1.24e+03 |
| cross-section | factor(wave)2010 | 7.09 | 0.0569 | 0 | 6.97 | 7.2 | 2799 | NORTH | Yield | 2010 | 1.19e+03 | 1.07e+03 | 1.34e+03 |
| cross-section | factor(wave)2013 | 7.03 | 0.0512 | 0 | 6.93 | 7.13 | 2799 | NORTH | Yield | 2013 | 1.13e+03 | 1.02e+03 | 1.25e+03 |
| cross-section | factor(wave)2016 | 6.94 | 0.0686 | 0 | 6.8 | 7.07 | 2799 | NORTH | Yield | 2016 | 1.03e+03 | 901 | 1.18e+03 |
| cross-section | factor(wave)2019 | 7.2 | 0.0813 | 7.35e-303 | 7.04 | 7.36 | 2799 | NORTH | Yield | 2019 | 1.34e+03 | 1.15e+03 | 1.58e+03 |
| cross-section | factor(wave)2024 | 6.98 | 0.0519 | 0 | 6.88 | 7.08 | 2799 | NORTH | Yield | 2024 | 1.08e+03 | 971 | 1.19e+03 |
| cross-section | factor(wave)2010 | 6.88 | 0.0414 | 0 | 6.8 | 6.96 | 2511 | SOUTH | Yield | 2010 | 969 | 894 | 1.05e+03 |
| cross-section | factor(wave)2013 | 6.99 | 0.0617 | 0 | 6.87 | 7.11 | 2511 | SOUTH | Yield | 2013 | 1.08e+03 | 961 | 1.22e+03 |
| cross-section | factor(wave)2016 | 6.51 | 0.0611 | 0 | 6.39 | 6.63 | 2511 | SOUTH | Yield | 2016 | 672 | 596 | 757 |
| cross-section | factor(wave)2019 | 6.93 | 0.0696 | 0 | 6.79 | 7.06 | 2511 | SOUTH | Yield | 2019 | 1.02e+03 | 890 | 1.17e+03 |
| cross-section | factor(wave)2024 | 6.54 | 0.0763 | 0 | 6.39 | 6.69 | 2511 | SOUTH | Yield | 2024 | 691 | 595 | 803 |
| cross-section | factor(wave)2010 | 4 | 0.0197 | 0 | 3.96 | 4.04 | 11622 | Malawi | N rate | 2010 | 54.7 | 52.6 | 56.8 |
| cross-section | factor(wave)2013 | 4.09 | 0.0297 | 0 | 4.03 | 4.14 | 11622 | Malawi | N rate | 2013 | 59.5 | 56.1 | 63.1 |
| cross-section | factor(wave)2016 | 3.99 | 0.0251 | 0 | 3.94 | 4.04 | 11622 | Malawi | N rate | 2016 | 54.2 | 51.6 | 57 |
| cross-section | factor(wave)2019 | 4.02 | 0.0279 | 0 | 3.97 | 4.08 | 11622 | Malawi | N rate | 2019 | 55.9 | 53 | 59.1 |
| cross-section | factor(wave)2024 | 4.03 | 0.0218 | 0 | 3.99 | 4.07 | 11622 | Malawi | N rate | 2024 | 56.1 | 53.8 | 58.6 |
| panel | factor(wave)2010 | 4.13 | 0.0329 | 0 | 4.06 | 4.19 | 3341 | Malawi | N rate | 2010 | 61.9 | 58 | 66 |
| panel | factor(wave)2013 | 4.08 | 0.037 | 0 | 4.01 | 4.15 | 3341 | Malawi | N rate | 2013 | 59.1 | 55 | 63.6 |
| panel | factor(wave)2016 | 4.08 | 0.035 | 0 | 4.01 | 4.14 | 3341 | Malawi | N rate | 2016 | 58.9 | 55 | 63.1 |
| panel | factor(wave)2019 | 3.96 | 0.0546 | 0 | 3.85 | 4.06 | 3341 | Malawi | N rate | 2019 | 52.3 | 47 | 58.3 |
| panel | factor(wave)2024 | 3.99 | 0.0688 | 0 | 3.85 | 4.12 | 3341 | Malawi | N rate | 2024 | 53.8 | 47 | 61.6 |
| cross-section | factor(wave)2010 | 3.94 | 0.0224 | 0 | 3.89 | 3.98 | 6312 | CENTRAL | N rate | 2010 | 51.4 | 49.2 | 53.7 |
| cross-section | factor(wave)2013 | 4.03 | 0.0389 | 0 | 3.96 | 4.11 | 6312 | CENTRAL | N rate | 2013 | 56.5 | 52.4 | 61 |
| cross-section | factor(wave)2016 | 4.01 | 0.0335 | 0 | 3.94 | 4.07 | 6312 | CENTRAL | N rate | 2016 | 55 | 51.5 | 58.8 |
| cross-section | factor(wave)2019 | 3.98 | 0.0347 | 0 | 3.91 | 4.05 | 6312 | CENTRAL | N rate | 2019 | 53.5 | 50 | 57.3 |
| cross-section | factor(wave)2024 | 4.01 | 0.0269 | 0 | 3.96 | 4.07 | 6312 | CENTRAL | N rate | 2024 | 55.3 | 52.5 | 58.3 |
| cross-section | factor(wave)2010 | 4.3 | 0.0428 | 0 | 4.21 | 4.38 | 2799 | NORTH | N rate | 2010 | 73.5 | 67.6 | 79.9 |
| cross-section | factor(wave)2013 | 4.27 | 0.0515 | 1.28e-289 | 4.16 | 4.37 | 2799 | NORTH | N rate | 2013 | 71.2 | 64.4 | 78.8 |
| cross-section | factor(wave)2016 | 4.14 | 0.0425 | 1.11e-321 | 4.05 | 4.22 | 2799 | NORTH | N rate | 2016 | 62.7 | 57.7 | 68.2 |
| cross-section | factor(wave)2019 | 4.18 | 0.0711 | 1.59e-223 | 4.04 | 4.32 | 2799 | NORTH | N rate | 2019 | 65.1 | 56.6 | 74.9 |
| cross-section | factor(wave)2024 | 4.14 | 0.0486 | 7.12e-295 | 4.04 | 4.23 | 2799 | NORTH | N rate | 2024 | 62.6 | 56.9 | 68.8 |
| cross-section | factor(wave)2010 | 4.01 | 0.046 | 0 | 3.92 | 4.1 | 2511 | SOUTH | N rate | 2010 | 55.1 | 50.3 | 60.3 |
| cross-section | factor(wave)2013 | 4.06 | 0.0654 | 6.14e-316 | 3.93 | 4.19 | 2511 | SOUTH | N rate | 2013 | 57.8 | 50.8 | 65.7 |
| cross-section | factor(wave)2016 | 3.91 | 0.0449 | 0 | 3.82 | 4 | 2511 | SOUTH | N rate | 2016 | 50 | 45.8 | 54.6 |
| cross-section | factor(wave)2019 | 4.02 | 0.0627 | 0 | 3.89 | 4.14 | 2511 | SOUTH | N rate | 2019 | 55.5 | 49 | 62.7 |
| cross-section | factor(wave)2024 | 3.96 | 0.0499 | 0 | 3.87 | 4.06 | 2511 | SOUTH | N rate | 2024 | 52.6 | 47.7 | 58 |

**Table A-H3_variance_decomposition.**  File `tables/H3_variance_decomposition.csv`, 15 rows.

| sample | level | variance | share pct | plots |
|---|---|---|---|---|
| cross-sections, main sample (L4) | Household | 0.233 | 25.2 | 11622 |
| cross-sections, main sample (L4) | Enumeration area | 0.106 | 11.4 | 11622 |
| cross-sections, main sample (L4) | District | 0.0659 | 7.11 | 11622 |
| cross-sections, main sample (L4) | Wave | 0.0121 | 1.3 | 11622 |
| cross-sections, main sample (L4) | Plot (residual) | 0.509 | 55 | 11622 |
| cross-sections, strict (L5) | Household | 0.202 | 29.5 | 9391 |
| cross-sections, strict (L5) | Enumeration area | 0.0716 | 10.5 | 9391 |
| cross-sections, strict (L5) | District | 0.0285 | 4.16 | 9391 |
| cross-sections, strict (L5) | Wave | 0.00389 | 0.568 | 9391 |
| cross-sections, strict (L5) | Plot (residual) | 0.378 | 55.3 | 9391 |
| IHPS panel, main sample (L4) | Household | 0.198 | 19.5 | 3563 |
| IHPS panel, main sample (L4) | Enumeration area | 0.0937 | 9.26 | 3563 |
| IHPS panel, main sample (L4) | District | 0.0734 | 7.25 | 3563 |
| IHPS panel, main sample (L4) | Wave | 0.0283 | 2.8 | 3563 |
| IHPS panel, main sample (L4) | Plot (residual) | 0.619 | 61.2 | 3563 |

**Table A-H4_pfp_by_source.**  File `tables/H4_pfp_by_source.csv`, 6 rows.

| group | n | median | q25 | q75 | ci low | ci high |
|---|---|---|---|---|---|---|
| National surveys (IHS, farmer-reported) | 11622 | 21.7 | 12.2 | 37.1 | 21.7 | 21.7 |
| RHoMIS (farmer-reported) | 26 | 14.9 | 8.97 | 23.4 | 10.9 | 20.7 |
| Other surveys (carob) | 19 | 15.6 | 9.36 | 27.5 | 10.1 | 26.1 |
| Crop cuts (EiA 2022) | 145 | 53 | 31 | 118 | 45.1 | 62 |
| On-farm trials (carob) | 3543 | 55.2 | 33.1 | 81.2 | 53.6 | 56.7 |
| On-station trials (carob) | 127 | 55.3 | 33.9 | 70.8 | 47.1 | 59.9 |

**Table A-H4_stoten_slope_leave_one_out.**  File `tables/H4_stoten_slope_leave_one_out.csv`, 9 rows.

| dropped | slope per year | r2 | n |
|---|---|---|---|
| none | -0.435 | 0.817 | 7 |
| Wiyo & Feyen | -0.738 | 0.829 | 6 |
| Chibwana et al. | -0.423 | 0.843 | 6 |
| Holden & Lunduka | -0.44 | 0.845 | 6 |
| 2008-10 national survey (3 studies) | -0.427 | 0.819 | 6 |
| Snapp et al. (monocrop) | -0.423 | 0.83 | 6 |
| Snapp et al. (intercrop) | -0.451 | 0.866 | 6 |
| Burke et al. | -0.372 | 0.76 | 6 |
| all crop-cut / soil-test studies (Burke et al.) | -0.372 | 0.76 | 6 |

**Table A-H5_agronomic_efficiency.**  File `tables/H5_agronomic_efficiency.csv`, 20 rows.

| model | term | estimate | se | p | ci low | ci high | n | wave | treated | controls |
|---|---|---|---|---|---|---|---|---|---|---|
| unadjusted regression | N_rate0 | 8.11 | 0.582 | 1.17e-37 | 6.97 | 9.26 | 4535 | 2010 | 3284 | 1251 |
| propensity-score matching | N_rate0 | 8.89 | 0.643 | 4.67e-37 | 7.63 | 10.2 | 4202 | 2010 | 3284 | 1251 |
| entropy balancing | N_rate0 | 8.22 | 0.605 | 4.37e-36 | 7.03 | 9.41 | 4535 | 2010 | 3284 | 1251 |
| unadjusted regression | N_rate0 | 9.03 | 0.674 | 1.66e-29 | 7.7 | 10.4 | 1826 | 2013 | 1375 | 451 |
| propensity-score matching | N_rate0 | 9.53 | 0.765 | 1.24e-26 | 8.02 | 11 | 1714 | 2013 | 1375 | 451 |
| entropy balancing | N_rate0 | 8.92 | 0.698 | 1.21e-27 | 7.54 | 10.3 | 1826 | 2013 | 1375 | 451 |
| unadjusted regression | N_rate0 | 9.11 | 0.605 | 3.47e-44 | 7.92 | 10.3 | 3263 | 2016 | 2115 | 1148 |
| propensity-score matching | N_rate0 | 9.31 | 0.635 | 3.61e-42 | 8.07 | 10.6 | 2861 | 2016 | 2115 | 1148 |
| entropy balancing | N_rate0 | 9.24 | 0.597 | 2.99e-46 | 8.07 | 10.4 | 3263 | 2016 | 2115 | 1148 |
| unadjusted regression | N_rate0 | 10 | 0.654 | 1.1e-44 | 8.75 | 11.3 | 2366 | 2019 | 1507 | 859 |
| propensity-score matching | N_rate0 | 10.8 | 0.714 | 3.75e-43 | 9.37 | 12.2 | 2058 | 2019 | 1507 | 859 |
| entropy balancing | N_rate0 | 10.7 | 0.636 | 6.13e-52 | 9.46 | 12 | 2366 | 2019 | 1507 | 859 |
| unadjusted regression | N_rate0 | 10.8 | 0.583 | 1.15e-62 | 9.67 | 12 | 4623 | 2024 | 3341 | 1282 |
| propensity-score matching | N_rate0 | 11.3 | 0.615 | 1.87e-61 | 10.1 | 12.5 | 4227 | 2024 | 3341 | 1282 |
| entropy balancing | N_rate0 | 11.1 | 0.573 | 7.04e-67 | 9.95 | 12.2 | 4623 | 2024 | 3341 | 1282 |
| unadjusted regression | N_rate0 | 9.37 | 0.284 | 9.78e-200 | 8.81 | 9.93 | 16613 | pooled | 11622 | 4991 |
| propensity-score matching | N_rate0 | 10 | 0.307 | 1.1e-195 | 9.42 | 10.6 | 15084 | pooled | 11622 | 4991 |
| entropy balancing | N_rate0 | 9.58 | 0.292 | 2.96e-198 | 9.01 | 10.2 | 16613 | pooled | 11622 | 4991 |
| On-farm trials | NA | 31.5 | NA | NA | 30 | 32.9 | 2181 | trials (no year) | NA | NA |
| On-station trials | NA | 20 | NA | NA | 14.9 | 29 | 57 | trials (no year) | NA | NA |

**Table A-H5_balance.**  File `tables/H5_balance.csv`, 80 rows.

| wave | method | covariate | smd before | smd after |
|---|---|---|---|---|
| 2010 | PSM | distance | 0.492 | -1.5e-05 |
| 2010 | PSM | log_area | 0.313 | 0.0544 |
| 2010 | PSM | OM_used | -0.0262 | 0.0158 |
| 2010 | PSM | hybrid | 0.158 | -0.0165 |
| 2010 | PSM | region_CENTRAL | 0.0867 | -0.0183 |
| 2010 | PSM | region_NORTH | 0.00197 | 0.0351 |
| 2010 | PSM | region_SOUTH | -0.0887 | -0.0168 |
| 2010 | entropy balancing | log_area | 0.313 | -4.59e-08 |
| 2010 | entropy balancing | OM_used | -0.0262 | -3.2e-07 |
| 2010 | entropy balancing | hybrid | 0.158 | 2.16e-07 |
| 2010 | entropy balancing | region_CENTRAL | 0.0867 | -3.28e-07 |
| 2010 | entropy balancing | region_NORTH | 0.00197 | -4.27e-07 |
| 2010 | entropy balancing | region_SOUTH | -0.0887 | 7.55e-07 |
| 2013 | PSM | distance | 0.483 | 0.000247 |
| 2013 | PSM | log_area | 0.358 | 0.0838 |
| 2013 | PSM | OM_used | -0.0362 | 0.0271 |
| 2013 | PSM | hybrid | 0.0976 | -0.0388 |
| 2013 | PSM | region_CENTRAL | 0.0112 | -0.0234 |
| 2013 | PSM | region_NORTH | -0.0078 | 0.0469 |
| 2013 | PSM | region_SOUTH | -0.00342 | -0.0234 |
| 2013 | entropy balancing | log_area | 0.358 | 4.8e-07 |
| 2013 | entropy balancing | OM_used | -0.0362 | -5.66e-07 |
| 2013 | entropy balancing | hybrid | 0.0976 | -7.77e-07 |
| 2013 | entropy balancing | region_CENTRAL | 0.0112 | -1.2e-07 |
| 2013 | entropy balancing | region_NORTH | -0.0078 | 6.4e-08 |
| 2013 | entropy balancing | region_SOUTH | -0.00342 | 5.64e-08 |
| 2016 | PSM | distance | 0.515 | 3.08e-05 |
| 2016 | PSM | log_area | 0.284 | 0.0463 |
| 2016 | PSM | OM_used | -0.0824 | 0.0327 |
| 2016 | PSM | hybrid | 0.166 | 0.000473 |
| 2016 | PSM | region_CENTRAL | 0.0301 | -0.0341 |
| 2016 | PSM | region_NORTH | 0.0517 | 0.0213 |
| 2016 | PSM | region_SOUTH | -0.0818 | 0.0128 |
| 2016 | entropy balancing | log_area | 0.284 | 3.06e-08 |
| 2016 | entropy balancing | OM_used | -0.0824 | -1.59e-06 |
| 2016 | entropy balancing | hybrid | 0.166 | 1.37e-06 |
| 2016 | entropy balancing | region_CENTRAL | 0.0301 | 1.96e-07 |
| 2016 | entropy balancing | region_NORTH | 0.0517 | 1.25e-07 |
| 2016 | entropy balancing | region_SOUTH | -0.0818 | -3.21e-07 |
| 2019 | PSM | distance | 0.638 | 0.000795 |
| 2019 | PSM | log_area | 0.502 | 0.0184 |
| 2019 | PSM | OM_used | -0.0348 | 0.0232 |
| 2019 | PSM | hybrid | 0.2 | -0.0106 |
| 2019 | PSM | region_CENTRAL | 0.0508 | 0.00929 |
| 2019 | PSM | region_NORTH | 0.0706 | 0.00597 |
| 2019 | PSM | region_SOUTH | -0.121 | -0.0153 |
| 2019 | entropy balancing | log_area | 0.502 | 3.27e-07 |
| 2019 | entropy balancing | OM_used | -0.0348 | -1.98e-06 |
| 2019 | entropy balancing | hybrid | 0.2 | -6.97e-07 |
| 2019 | entropy balancing | region_CENTRAL | 0.0508 | 2.98e-06 |
| 2019 | entropy balancing | region_NORTH | 0.0706 | 6.88e-07 |
| 2019 | entropy balancing | region_SOUTH | -0.121 | -3.66e-06 |
| 2024 | PSM | distance | 0.9 | 0.00064 |
| 2024 | PSM | log_area | 0.519 | 0.0944 |
| 2024 | PSM | OM_used | -0.142 | 0.0195 |
| 2024 | PSM | hybrid | 0.234 | -0.00928 |
| 2024 | PSM | region_CENTRAL | 0.122 | -0.0024 |
| 2024 | PSM | region_NORTH | 0.0629 | -0.00838 |
| 2024 | PSM | region_SOUTH | -0.185 | 0.0108 |
| 2024 | entropy balancing | log_area | 0.519 | -4.7e-08 |
| 2024 | entropy balancing | OM_used | -0.142 | 2.01e-06 |
| 2024 | entropy balancing | hybrid | 0.234 | -4.57e-07 |
| 2024 | entropy balancing | region_CENTRAL | 0.122 | 4.38e-07 |
| 2024 | entropy balancing | region_NORTH | 0.0629 | -1.04e-06 |
| 2024 | entropy balancing | region_SOUTH | -0.185 | 6.02e-07 |
| pooled | PSM | distance | 0.618 | 0.000211 |
| pooled | PSM | log_area | 0.416 | 0.04 |
| pooled | PSM | OM_used | -0.0722 | 0.0256 |
| pooled | PSM | hybrid | 0.18 | -0.011 |
| pooled | PSM | region_CENTRAL | 0.0703 | -0.0111 |
| pooled | PSM | region_NORTH | 0.0435 | 0.0214 |
| pooled | PSM | region_SOUTH | -0.114 | -0.0103 |
| pooled | PSM | wave | -0.0286 | 0 |
| pooled | entropy balancing | log_area | 0.416 | -7.93e-08 |
| pooled | entropy balancing | OM_used | -0.0722 | 5.59e-07 |
| pooled | entropy balancing | hybrid | 0.18 | -5.56e-09 |
| pooled | entropy balancing | region_CENTRAL | 0.0703 | -1.55e-07 |
| pooled | entropy balancing | region_NORTH | 0.0435 | -2.39e-07 |
| pooled | entropy balancing | region_SOUTH | -0.114 | 3.94e-07 |
| pooled | entropy balancing | wave | -0.0286 | -5.65e-07 |

**Table A-harvest_units_by_wave.**  File `tables/harvest_units_by_wave.csv`, 166 rows.

| source | unit | cond | status | n |
|---|---|---|---|---|
| IHPS_2010 | 50 KG BAG | S | converted now; WB factor exists | 549 |
| IHPS_2010 | OX-CART | U | NOT converted now; WB factor exists | 200 |
| IHPS_2010 | 50 KG BAG | U | converted now; WB factor exists | 56 |
| IHPS_2010 | KILOGRAM | S | converted now; no WB factor | 33 |
| IHPS_2010 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 31 |
| IHPS_2010 | 90 KG BAG | S | converted now; WB factor exists | 29 |
| IHPS_2010 | OX-CART | NA | not converted by either | 8 |
| IHPS_2010 | OX-CART | S | NOT converted now; WB factor exists | 7 |
| IHPS_2010 | BASKET (DENGU) | U | not converted by either | 5 |
| IHPS_2010 | 50 KG BAG | NA | not converted by either | 2 |
| IHPS_2010 | 90 KG BAG | U | converted now; WB factor exists | 2 |
| IHPS_2010 | BASKET (DENGU) | S | not converted by either | 2 |
| IHPS_2010 | KILOGRAM | U | converted now; no WB factor | 2 |
| IHPS_2010 | OTHER (SPECIFY) | U | not converted by either | 1 |
| IHPS_2010 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 1 |
| IHPS_2013 | 50 KG BAG | S | converted now; WB factor exists | 592 |
| IHPS_2013 | OX-CART | U | NOT converted now; WB factor exists | 265 |
| IHPS_2013 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 28 |
| IHPS_2013 | KILOGRAM | S | converted now; no WB factor | 20 |
| IHPS_2013 | 50 KG BAG | U | converted now; WB factor exists | 6 |
| IHPS_2013 | OX-CART | S | NOT converted now; WB factor exists | 6 |
| IHPS_2013 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 4 |
| IHPS_2013 | OXCART | U | not converted by either | 3 |
| IHPS_2013 | OTHER (SPECIFY) | S | not converted by either | 2 |
| IHPS_2013 | 25 | S | not converted by either | 1 |
| IHPS_2013 | KILOGRAM | NA | not converted by either | 1 |
| IHPS_2013 | NA | NA | not converted by either | 1 |
| IHPS_2016 | 50 KG BAG | S | converted now; WB factor exists | 807 |
| IHPS_2016 | KILOGRAM | S | converted now; no WB factor | 157 |
| IHPS_2016 | OX-CART | U | NOT converted now; WB factor exists | 135 |
| IHPS_2016 | 50 KG BAG | U | converted now; WB factor exists | 60 |
| IHPS_2016 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 41 |
| IHPS_2016 | OTHER (SPECIFY) | S | not converted by either | 12 |
| IHPS_2016 | OTHER (SPECIFY) | U | not converted by either | 12 |
| IHPS_2016 | KILOGRAM | U | converted now; no WB factor | 11 |
| IHPS_2016 | PAIL (LARGE) | U | NOT converted now; WB factor exists | 7 |
| IHPS_2016 | OX-CART | S | NOT converted now; WB factor exists | 5 |
| IHPS_2016 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 3 |
| IHPS_2016 | BALE | U | not converted by either | 1 |
| IHPS_2016 | PAIL (SMALL) | U | NOT converted now; WB factor exists | 1 |
| IHPS_2019 | 50 KG BAG | S | converted now; WB factor exists | 675 |
| IHPS_2019 | KILOGRAM | S | converted now; no WB factor | 100 |
| IHPS_2019 | OX-CART | U | NOT converted now; WB factor exists | 70 |
| IHPS_2019 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 35 |
| IHPS_2019 | 50 KG BAG | U | converted now; WB factor exists | 18 |
| IHPS_2019 | OTHER (SPECIFY) | S | not converted by either | 12 |
| IHPS_2019 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 9 |
| IHPS_2019 | OX-CART | S | NOT converted now; WB factor exists | 6 |
| IHPS_2019 | KILOGRAM | U | converted now; no WB factor | 5 |
| IHPS_2019 | 50 KG BAG | NA | converted now; no WB factor | 3 |
| IHPS_2019 | PAIL (LARGE) | U | NOT converted now; WB factor exists | 2 |
| IHPS_2019 | 50 KG BAG | NA | not converted by either | 1 |
| IHPS_2019 | OTHER (SPECIFY) | U | not converted by either | 1 |
| IHPS_2019 | OX-CART | NA | not converted by either | 1 |
| IHPS_2019 | PAIL (SMALL) | U | NOT converted now; WB factor exists | 1 |
| IHPS_2024 | 50 KG BAG | S | converted now; WB factor exists | 799 |
| IHPS_2024 | KILOGRAM | S | converted now; no WB factor | 148 |
| IHPS_2024 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 57 |
| IHPS_2024 | OX-CART | U | NOT converted now; WB factor exists | 37 |
| IHPS_2024 | 50 KG BAG | U | converted now; WB factor exists | 33 |
| IHPS_2024 | 50 KG BAG | NA | converted now; no WB factor | 26 |
| IHPS_2024 | KILOGRAM | U | converted now; no WB factor | 5 |
| IHPS_2024 | OX-CART | S | NOT converted now; WB factor exists | 5 |
| IHPS_2024 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 3 |
| IHPS_2024 | OTHER (SPECIFY) | S | not converted by either | 2 |
| IHPS_2024 | KILOGRAM | NA | converted now; no WB factor | 1 |
| IHPS_2024 | NO 12 PLATE | U | not converted by either | 1 |
| IHPS_2024 | PAIL (LARGE) | NA | not converted by either | 1 |
| IHPS_2024 | PAIL (LARGE) | U | NOT converted now; WB factor exists | 1 |
| IHPS_2024 | PAIL (SMALL) | U | NOT converted now; WB factor exists | 1 |
| IHPS_2024 | PIECE | U | not converted by either | 1 |
| LSMS_1003_2010-2011 | 50 KG BAG | S | converted now; WB factor exists | 3738 |
| LSMS_1003_2010-2011 | OX-CART | U | NOT converted now; WB factor exists | 1476 |
| LSMS_1003_2010-2011 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 440 |
| LSMS_1003_2010-2011 | KILOGRAM | S | converted now; no WB factor | 347 |
| LSMS_1003_2010-2011 | 50 KG BAG | U | converted now; WB factor exists | 276 |
| LSMS_1003_2010-2011 | 90 KG BAG | S | converted now; WB factor exists | 237 |
| LSMS_1003_2010-2011 | BASKET (DENGU) | U | not converted by either | 73 |
| LSMS_1003_2010-2011 | OX-CART | NA | not converted by either | 56 |
| LSMS_1003_2010-2011 | OX-CART | S | NOT converted now; WB factor exists | 33 |
| LSMS_1003_2010-2011 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 24 |
| LSMS_1003_2010-2011 | 90 KG BAG | U | converted now; WB factor exists | 12 |
| LSMS_1003_2010-2011 | OTHER (SPECIFY) | U | not converted by either | 10 |
| LSMS_1003_2010-2011 | BASKET (DENGU) | S | not converted by either | 9 |
| LSMS_1003_2010-2011 | KILOGRAM | U | converted now; no WB factor | 9 |
| LSMS_1003_2010-2011 | 50 KG BAG | NA | not converted by either | 6 |
| LSMS_1003_2010-2011 | KILOGRAM | NA | not converted by either | 6 |
| LSMS_1003_2010-2011 | OTHER (SPECIFY) | NA | not converted by either | 3 |
| LSMS_1003_2010-2011 | PAIL (LARGE) | NA | not converted by either | 3 |
| LSMS_1003_2010-2011 | BALE | NA | not converted by either | 2 |
| LSMS_1003_2010-2011 | BASKET (DENGU) | NA | not converted by either | 2 |
| LSMS_1003_2010-2011 | OTHER (SPECIFY) | S | not converted by either | 2 |
| LSMS_1003_2010-2011 | PAIL (LARGE) | U | NOT converted now; WB factor exists | 2 |
| LSMS_1003_2010-2011 | BUNCH | S | not converted by either | 1 |
| LSMS_1003_2010-2011 | NO. 12 PLATE | S | not converted by either | 1 |
| LSMS_1003_2010-2011 | PAIL (SMALL) | U | NOT converted now; WB factor exists | 1 |
| LSMS_1003_2010-2011 | PIECE | S | not converted by either | 1 |
| LSMS_1003_2010-2011 | PIECE | U | not converted by either | 1 |
| LSMS_2248_2013 | 50 KG BAG | S | converted now; WB factor exists | 1256 |
| LSMS_2248_2013 | OX-CART | U | NOT converted now; WB factor exists | 510 |
| LSMS_2248_2013 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 109 |
| LSMS_2248_2013 | KILOGRAM | S | converted now; no WB factor | 44 |
| LSMS_2248_2013 | 50 KG BAG | U | converted now; WB factor exists | 14 |
| LSMS_2248_2013 | OX-CART | S | NOT converted now; WB factor exists | 10 |
| LSMS_2248_2013 | OTHER (SPECIFY) | U | not converted by either | 5 |
| LSMS_2248_2013 | OXCART | U | not converted by either | 5 |
| LSMS_2248_2013 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 5 |
| LSMS_2248_2013 | OTHER (SPECIFY) | S | not converted by either | 2 |
| LSMS_2248_2013 | OX-CART | NA | not converted by either | 2 |
| LSMS_2248_2013 | 25 | S | not converted by either | 1 |
| LSMS_2248_2013 | 50 KG BAG | NA | converted now; no WB factor | 1 |
| LSMS_2248_2013 | BUNCH | S | not converted by either | 1 |
| LSMS_2248_2013 | KILOGRAM | NA | not converted by either | 1 |
| LSMS_2248_2013 | KILOGRAM | U | converted now; no WB factor | 1 |
| LSMS_2248_2013 | OXCART | NA | not converted by either | 1 |
| LSMS_2248_2013 | NA | NA | not converted by either | 1 |
| LSMS_2936_2016-2017 | 50 KG BAG | S | converted now; WB factor exists | 2260 |
| LSMS_2936_2016-2017 | KILOGRAM | S | converted now; no WB factor | 409 |
| LSMS_2936_2016-2017 | OX-CART | U | NOT converted now; WB factor exists | 398 |
| LSMS_2936_2016-2017 | 50 KG BAG | U | converted now; WB factor exists | 120 |
| LSMS_2936_2016-2017 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 99 |
| LSMS_2936_2016-2017 | OTHER (SPECIFY) | S | not converted by either | 54 |
| LSMS_2936_2016-2017 | OX-CART | S | NOT converted now; WB factor exists | 31 |
| LSMS_2936_2016-2017 | OTHER (SPECIFY) | U | not converted by either | 22 |
| LSMS_2936_2016-2017 | OX-CART | NA | not converted by either | 20 |
| LSMS_2936_2016-2017 | KILOGRAM | U | converted now; no WB factor | 19 |
| LSMS_2936_2016-2017 | PAIL (LARGE) | U | NOT converted now; WB factor exists | 17 |
| LSMS_2936_2016-2017 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 10 |
| LSMS_2936_2016-2017 | 50 KG BAG | NA | converted now; no WB factor | 9 |
| LSMS_2936_2016-2017 | KILOGRAM | NA | converted now; no WB factor | 2 |
| LSMS_2936_2016-2017 | PAIL (SMALL) | U | NOT converted now; WB factor exists | 2 |
| LSMS_2936_2016-2017 | PAIL (LARGE) | NA | not converted by either | 1 |
| LSMS_2936_2016-2017 | PIECE | U | not converted by either | 1 |
| LSMS_3818_2019-2020 | 50 KG BAG | S | converted now; WB factor exists | 1873 |
| LSMS_3818_2019-2020 | KILOGRAM | S | converted now; no WB factor | 210 |
| LSMS_3818_2019-2020 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 166 |
| LSMS_3818_2019-2020 | OX-CART | U | NOT converted now; WB factor exists | 148 |
| LSMS_3818_2019-2020 | OTHER (SPECIFY) | S | not converted by either | 58 |
| LSMS_3818_2019-2020 | 50 KG BAG | U | converted now; WB factor exists | 53 |
| LSMS_3818_2019-2020 | 50 KG BAG | NA | converted now; no WB factor | 10 |
| LSMS_3818_2019-2020 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 9 |
| LSMS_3818_2019-2020 | OTHER (SPECIFY) | U | not converted by either | 7 |
| LSMS_3818_2019-2020 | OX-CART | S | NOT converted now; WB factor exists | 5 |
| LSMS_3818_2019-2020 | PAIL (LARGE) | U | NOT converted now; WB factor exists | 5 |
| LSMS_3818_2019-2020 | OX-CART | NA | not converted by either | 4 |
| LSMS_3818_2019-2020 | KILOGRAM | NA | converted now; no WB factor | 2 |
| LSMS_3818_2019-2020 | KILOGRAM | U | converted now; no WB factor | 1 |
| LSMS_3818_2019-2020 | PIECE | S | not converted by either | 1 |
| LSMS_8507_2024-2025 | 50 KG BAG | S | converted now; WB factor exists | 3308 |
| LSMS_8507_2024-2025 | PAIL (LARGE) | S | NOT converted now; WB factor exists | 658 |
| LSMS_8507_2024-2025 | KILOGRAM | S | converted now; no WB factor | 449 |
| LSMS_8507_2024-2025 | 50 KG BAG | U | converted now; WB factor exists | 198 |
| LSMS_8507_2024-2025 | 50 KG BAG | NA | converted now; no WB factor | 117 |
| LSMS_8507_2024-2025 | OX-CART | U | NOT converted now; WB factor exists | 106 |
| LSMS_8507_2024-2025 | KILOGRAM | U | converted now; no WB factor | 23 |
| LSMS_8507_2024-2025 | PAIL (LARGE) | U | NOT converted now; WB factor exists | 21 |
| LSMS_8507_2024-2025 | OTHER (SPECIFY) | S | not converted by either | 19 |
| LSMS_8507_2024-2025 | OX-CART | S | NOT converted now; WB factor exists | 19 |
| LSMS_8507_2024-2025 | PAIL (SMALL) | S | NOT converted now; WB factor exists | 17 |
| LSMS_8507_2024-2025 | KILOGRAM | NA | converted now; no WB factor | 8 |
| LSMS_8507_2024-2025 | OX-CART | NA | not converted by either | 7 |
| LSMS_8507_2024-2025 | OTHER (SPECIFY) | U | not converted by either | 6 |
| LSMS_8507_2024-2025 | PAIL (LARGE) | NA | not converted by either | 3 |
| LSMS_8507_2024-2025 | PIECE | U | not converted by either | 2 |
| LSMS_8507_2024-2025 | NO 10 PLATE | S | not converted by either | 1 |
| LSMS_8507_2024-2025 | OTHER (SPECIFY) | NA | not converted by either | 1 |

**Table A-harvest_units_summary.**  File `tables/harvest_units_summary.csv`, 10 rows.

| source | plots | pct not converted now | pct not converted wb | pct unshelled | pct unshelled converted now | median y now | median y wb | median y wb same plots |
|---|---|---|---|---|---|---|---|---|
| IHPS_2010 | 928 | 27.7 | 5.7 | 28.7 | 6.5 | 1021 | 1257 | 1032 |
| IHPS_2013 | 929 | 33.5 | 3 | 29.5 | 0.6 | 1111 | 1685 | 1180 |
| IHPS_2016 | 1252 | 17.3 | 15.4 | 18.1 | 5.7 | 886 | 1106 | 988 |
| IHPS_2019 | 939 | 14.7 | 13.1 | 10.3 | 2.4 | 979 | 1196 | 1098 |
| IHPS_2024 | 1121 | 9.7 | 16.5 | 7 | 3.4 | 2059 | 2162 | 2118 |
| LSMS_1003_2010-2011 | 6771 | 31.8 | 7.9 | 27.5 | 4.4 | 1008 | 1309 | 1047 |
| LSMS_2248_2013 | 1969 | 33.2 | 3.3 | 27.2 | 0.8 | 1030 | 1575 | 1077 |
| LSMS_2936_2016-2017 | 3474 | 18.9 | 15.5 | 16.7 | 4 | 824 | 1020 | 911 |
| LSMS_3818_2019-2020 | 2552 | 15.8 | 11.5 | 8.4 | 2.1 | 1063 | 1228 | 1146 |
| LSMS_8507_2024-2025 | 4963 | 17.3 | 12.8 | 7.2 | 4.5 | 2162 | 2252 | 2265 |

**Table A-ladder_plots_per_rung.**  File `tables/ladder_plots_per_rung.csv`, 5 rows.

| rung | plots | pct of L1 |
|---|---|---|
| L1 | 35302 | NA |
| L2 | 41145 | NA |
| L3 | 38447 | NA |
| L4 | 15185 | NA |
| L5 | 12229 | NA |

**Table A-ladder_trend_verdicts.**  File `tables/ladder_trend_verdicts.csv`, 50 rows.

| model | term | estimate | se | p | ci low | ci high | n | rung | weighted | design | plots used | pct per year | pct low | pct high | verdict | share of L1 plots |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| L1 as compiled (label units only, any maize plot) | year_t | 0.0108 | 0.00281 | 0.000117 | 0.00533 | 0.0163 | 27423 | L1 | TRUE | cross-sections | 27423 | 1.09 | 0.534 | 1.65 | increase | NA |
| L1 as compiled (label units only, any maize plot) | year_t | 0.00551 | 0.00439 | 0.209 | -0.0031 | 0.0141 | 7164 | L1 | TRUE | panel, household FE | 7334 | 0.552 | -0.309 | 1.42 | no significant trend | NA |
| L1 as compiled (label units only, any maize plot) | year_t | 0.0112 | 0.00232 | 1.62e-06 | 0.00662 | 0.0157 | 27423 | L1 | FALSE | cross-sections | 27423 | 1.12 | 0.664 | 1.59 | increase | NA |
| L1 as compiled (label units only, any maize plot) | year_t | 0.0025 | 0.00358 | 0.486 | -0.00453 | 0.00952 | 7436 | L1 | FALSE | panel, household FE | 7879 | 0.25 | -0.452 | 0.957 | no significant trend | NA |
| L2 + harvest conversion (World Bank factors) | year_t | -0.00512 | 0.00301 | 0.0894 | -0.011 | 0.000788 | 32052 | L2 | TRUE | cross-sections | 32052 | -0.51 | -1.1 | 0.0788 | no significant trend | NA |
| L2 + harvest conversion (World Bank factors) | year_t | -0.00689 | 0.00388 | 0.0758 | -0.0145 | 0.000716 | 8383 | L2 | TRUE | panel, household FE | 8531 | -0.687 | -1.44 | 0.0716 | no significant trend | NA |
| L2 + harvest conversion (World Bank factors) | year_t | -0.00129 | 0.00237 | 0.587 | -0.00595 | 0.00337 | 32052 | L2 | FALSE | cross-sections | 32052 | -0.129 | -0.593 | 0.337 | no significant trend | NA |
| L2 + harvest conversion (World Bank factors) | year_t | -0.0123 | 0.00326 | 0.000181 | -0.0187 | -0.00585 | 8669 | L2 | FALSE | panel, household FE | 9093 | -1.22 | -1.85 | -0.584 | decline | NA |
| L3 + measurement-error corrections on yield and N rate | year_t | -0.0115 | 0.00283 | 4.93e-05 | -0.017 | -0.00594 | 30008 | L3 | TRUE | cross-sections | 30008 | -1.14 | -1.69 | -0.593 | decline | NA |
| L3 + measurement-error corrections on yield and N rate | year_t | -0.0137 | 0.00376 | 0.000295 | -0.021 | -0.00628 | 7755 | L3 | TRUE | panel, household FE | 7932 | -1.36 | -2.08 | -0.626 | decline | NA |
| L3 + measurement-error corrections on yield and N rate | year_t | -0.00748 | 0.0023 | 0.00118 | -0.012 | -0.00296 | 30008 | L3 | FALSE | cross-sections | 30008 | -0.745 | -1.19 | -0.296 | decline | NA |
| L3 + measurement-error corrections on yield and N rate | year_t | -0.0181 | 0.0032 | 1.98e-08 | -0.0243 | -0.0118 | 8005 | L3 | FALSE | panel, household FE | 8439 | -1.79 | -2.4 | -1.17 | decline | NA |
| L4 + sole maize only (main) | year_t | -0.0169 | 0.00322 | 1.71e-07 | -0.0232 | -0.0106 | 11622 | L4 | TRUE | cross-sections | 11622 | -1.67 | -2.29 | -1.05 | decline | NA |
| L4 + sole maize only (main) | year_t | -0.00949 | 0.00652 | 0.146 | -0.0223 | 0.00331 | 2987 | L4 | TRUE | panel, household FE | 3341 | -0.945 | -2.2 | 0.331 | no significant trend | NA |
| L4 + sole maize only (main) | year_t | -0.0137 | 0.00253 | 7.87e-08 | -0.0186 | -0.00869 | 11622 | L4 | FALSE | cross-sections | 11622 | -1.36 | -1.85 | -0.865 | decline | NA |
| L4 + sole maize only (main) | year_t | -0.018 | 0.005 | 0.000346 | -0.0278 | -0.00816 | 3083 | L4 | FALSE | panel, household FE | 3563 | -1.78 | -2.74 | -0.813 | decline | NA |
| L5 + flagged plots and outliers dropped | year_t | 0.00796 | 0.00285 | 0.00535 | 0.00236 | 0.0136 | 9391 | L5 | TRUE | cross-sections | 9391 | 0.799 | 0.236 | 1.36 | increase | NA |
| L5 + flagged plots and outliers dropped | year_t | 0.0137 | 0.00769 | 0.0754 | -0.0014 | 0.0288 | 2262 | L5 | TRUE | panel, household FE | 2637 | 1.38 | -0.14 | 2.92 | no significant trend | NA |
| L5 + flagged plots and outliers dropped | year_t | 0.00783 | 0.00216 | 0.000297 | 0.00359 | 0.0121 | 9391 | L5 | FALSE | cross-sections | 9391 | 0.786 | 0.36 | 1.21 | increase | NA |
| L5 + flagged plots and outliers dropped | year_t | 0.00685 | 0.00525 | 0.193 | -0.00346 | 0.0172 | 2346 | L5 | FALSE | panel, household FE | 2838 | 0.687 | -0.346 | 1.73 | no significant trend | NA |
| S1 GPS area only (no A2 replacement) | year_t | -0.0167 | 0.00327 | 3.88e-07 | -0.0231 | -0.0102 | 11530 | S | TRUE | cross-sections | 11530 | -1.65 | -2.28 | -1.02 | decline | NA |
| S1 GPS area only (no A2 replacement) | year_t | -0.0133 | 0.00256 | 2.02e-07 | -0.0184 | -0.00832 | 11530 | S | FALSE | cross-sections | 11530 | -1.33 | -1.82 | -0.829 | decline | NA |
| S2 planted share used (P1 option b) | year_t | -0.00355 | 0.00313 | 0.258 | -0.0097 | 0.0026 | 11263 | S | TRUE | cross-sections | 11263 | -0.354 | -0.965 | 0.26 | no significant trend | NA |
| S2 planted share used (P1 option b) | year_t | -0.00157 | 0.0025 | 0.529 | -0.00647 | 0.00332 | 11263 | S | FALSE | cross-sections | 11263 | -0.157 | -0.645 | 0.333 | no significant trend | NA |
| S3 World Bank factors for all units (H1 a) | year_t | -0.014 | 0.00304 | 4.23e-06 | -0.02 | -0.00807 | 10823 | S | TRUE | cross-sections | 10823 | -1.39 | -1.98 | -0.804 | decline | NA |
| S3 World Bank factors for all units (H1 a) | year_t | -0.0107 | 0.0024 | 9.59e-06 | -0.0154 | -0.00594 | 10823 | S | FALSE | cross-sections | 10823 | -1.06 | -1.52 | -0.593 | decline | NA |
| S4 label units only (H1 c) | year_t | 0.0041 | 0.00324 | 0.206 | -0.00226 | 0.0105 | 8930 | S | TRUE | cross-sections | 8930 | 0.411 | -0.225 | 1.05 | no significant trend | NA |
| S4 label units only (H1 c) | year_t | 0.0029 | 0.00258 | 0.26 | -0.00215 | 0.00795 | 8930 | S | FALSE | cross-sections | 8930 | 0.291 | -0.214 | 0.799 | no significant trend | NA |
| S7 households with GPS only | year_t | -0.0134 | 0.00332 | 5.56e-05 | -0.0199 | -0.00689 | 10129 | S | TRUE | cross-sections | 10129 | -1.33 | -1.97 | -0.686 | decline | NA |
| S7 households with GPS only | year_t | -0.0121 | 0.0027 | 7.2e-06 | -0.0174 | -0.00685 | 10129 | S | FALSE | cross-sections | 10129 | -1.21 | -1.73 | -0.683 | decline | NA |
| S6 unshelled harvests dropped | year_t | 0.00657 | 0.00308 | 0.0329 | 0.000533 | 0.0126 | 9516 | S | TRUE | cross-sections | 9516 | 0.659 | 0.0533 | 1.27 | increase | NA |
| S6 unshelled harvests dropped | year_t | 0.0116 | 0.00841 | 0.167 | -0.00489 | 0.0281 | 2289 | S | TRUE | panel, household FE | 2667 | 1.17 | -0.487 | 2.85 | no significant trend | NA |
| S6 unshelled harvests dropped | year_t | 0.00605 | 0.00234 | 0.0096 | 0.00147 | 0.0106 | 9516 | S | FALSE | cross-sections | 9516 | 0.607 | 0.147 | 1.07 | increase | NA |
| S6 unshelled harvests dropped | year_t | 0.00454 | 0.00575 | 0.431 | -0.00676 | 0.0158 | 2376 | S | FALSE | panel, household FE | 2872 | 0.455 | -0.674 | 1.6 | no significant trend | NA |
| S8 unshelled ox-cart harvests dropped | year_t | 0.00445 | 0.00307 | 0.147 | -0.00157 | 0.0105 | 9912 | S | TRUE | cross-sections | 9912 | 0.446 | -0.157 | 1.05 | no significant trend | NA |
| S8 unshelled ox-cart harvests dropped | year_t | 0.00841 | 0.00785 | 0.285 | -0.00701 | 0.0238 | 2416 | S | TRUE | panel, household FE | 2784 | 0.844 | -0.699 | 2.41 | no significant trend | NA |
| S8 unshelled ox-cart harvests dropped | year_t | 0.00427 | 0.00236 | 0.0703 | -0.000353 | 0.0089 | 9912 | S | FALSE | cross-sections | 9912 | 0.428 | -0.0353 | 0.894 | no significant trend | NA |
| S8 unshelled ox-cart harvests dropped | year_t | 0.00219 | 0.00556 | 0.694 | -0.00874 | 0.0131 | 2507 | S | FALSE | panel, household FE | 3001 | 0.219 | -0.87 | 1.32 | no significant trend | NA |
| S5 shelling ratio 0.60 (main 0.75) | year_t | -0.012 | 0.00308 | 0.000103 | -0.018 | -0.00594 | 11622 | S5 | TRUE | cross-sections | 11622 | -1.19 | -1.79 | -0.593 | decline | NA |
| S5 shelling ratio 0.60 (main 0.75) | year_t | -0.00478 | 0.00634 | 0.451 | -0.0172 | 0.00767 | 2987 | S5 | TRUE | panel, household FE | 3341 | -0.477 | -1.71 | 0.77 | no significant trend | NA |
| S5 shelling ratio 0.60 (main 0.75) | year_t | -0.00978 | 0.00241 | 5.08e-05 | -0.0145 | -0.00506 | 11622 | S5 | FALSE | cross-sections | 11622 | -0.973 | -1.44 | -0.504 | decline | NA |
| S5 shelling ratio 0.60 (main 0.75) | year_t | -0.0127 | 0.00483 | 0.00885 | -0.0222 | -0.0032 | 3083 | S5 | FALSE | panel, household FE | 3563 | -1.26 | -2.19 | -0.319 | decline | NA |
| S5 shelling ratio 0.85 (main 0.75) | year_t | -0.0196 | 0.00332 | 3.69e-09 | -0.0261 | -0.0131 | 11622 | S5 | TRUE | cross-sections | 11622 | -1.94 | -2.58 | -1.3 | decline | NA |
| S5 shelling ratio 0.85 (main 0.75) | year_t | -0.0121 | 0.00665 | 0.0683 | -0.0252 | 0.000912 | 2987 | S5 | TRUE | panel, household FE | 3341 | -1.21 | -2.49 | 0.0913 | no significant trend | NA |
| S5 shelling ratio 0.85 (main 0.75) | year_t | -0.0158 | 0.00262 | 1.71e-09 | -0.021 | -0.0107 | 11622 | S5 | FALSE | cross-sections | 11622 | -1.57 | -2.07 | -1.06 | decline | NA |
| S5 shelling ratio 0.85 (main 0.75) | year_t | -0.021 | 0.00512 | 4.71e-05 | -0.031 | -0.0109 | 3083 | S5 | FALSE | panel, household FE | 3563 | -2.07 | -3.05 | -1.08 | decline | NA |
| S5 shelling ratio 1.00 (main 0.75) | year_t | -0.0232 | 0.00346 | 2.47e-11 | -0.03 | -0.0164 | 11622 | S5 | TRUE | cross-sections | 11622 | -2.29 | -2.96 | -1.63 | decline | NA |
| S5 shelling ratio 1.00 (main 0.75) | year_t | -0.0156 | 0.00684 | 0.023 | -0.029 | -0.00215 | 2987 | S5 | TRUE | panel, household FE | 3341 | -1.54 | -2.86 | -0.215 | decline | NA |
| S5 shelling ratio 1.00 (main 0.75) | year_t | -0.0187 | 0.00274 | 1.18e-11 | -0.024 | -0.0133 | 11622 | S5 | FALSE | cross-sections | 11622 | -1.85 | -2.37 | -1.32 | decline | NA |
| S5 shelling ratio 1.00 (main 0.75) | year_t | -0.0248 | 0.00529 | 3.24e-06 | -0.0352 | -0.0144 | 3083 | S5 | FALSE | panel, household FE | 3563 | -2.45 | -3.46 | -1.43 | decline | NA |

**Table A-R1_medians_bootstrap.**  File `tables/R1_medians_bootstrap.csv`, 8 rows.

| variable | median | median ci low | median ci high | gmean | gmean ci low | gmean ci high | pct at median value | plots | sample |
|---|---|---|---|---|---|---|---|---|---|
| pfp | 21.7 | 21.7 | 21.7 | 20 | 19.5 | 20.5 | 5.27 | 15185 | main sample as reported (15,185 plots, 2013 panel plots counted twice) |
| yield | 1.24e+03 | 1.24e+03 | 1.29e+03 | 1.16e+03 | 1.13e+03 | 1.19e+03 | 1.72 | 15185 | main sample as reported (15,185 plots, 2013 panel plots counted twice) |
| N_rate | 60.5 | 58.4 | 61.8 | 58 | 57 | 58.9 | 0.0527 | 15185 | main sample as reported (15,185 plots, 2013 panel plots counted twice) |
| area_ha | 0.368 | 0.364 | 0.38 | 0.332 | 0.325 | 0.339 | 0.171 | 15185 | main sample as reported (15,185 plots, 2013 panel plots counted twice) |
| pfp | 21.7 | 21.7 | 21.7 | 19.9 | 19.4 | 20.4 | 5.26 | 14552 | unique plots (2013 panel duplicates removed) |
| yield | 1.24e+03 | 1.24e+03 | 1.27e+03 | 1.15e+03 | 1.12e+03 | 1.18e+03 | 1.76 | 14552 | unique plots (2013 panel duplicates removed) |
| N_rate | 60 | 58.4 | 61.8 | 57.9 | 56.9 | 58.9 | 0.0275 | 14552 | unique plots (2013 panel duplicates removed) |
| area_ha | 0.372 | 0.364 | 0.38 | 0.332 | 0.325 | 0.339 | 0.337 | 14552 | unique plots (2013 panel duplicates removed) |

**Table A-R2_cs_panel_overlap.**  File `tables/R2_cs_panel_overlap.csv`, 5 rows.

| wave | cs households all | panel households all | panel households also in cs | cs records of panel households | of which N missing | L4 households in both | L4 plots in both | L4 plots identical |
|---|---|---|---|---|---|---|---|---|
| 2010 | 9567 | 1219 | 1219 | 1726 | 1726 | 0 | 0 | 0 |
| 2013 | 2922 | 1442 | 1442 | 2056 | 0 | 519 | 633 | 633 |
| 2016 | 8635 | 1711 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2019 | 8046 | 2163 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2024 | 8416 | 1883 | 0 | 0 | 0 | 0 | 0 | 0 |

**Table A-R3_unfertilised_plots.**  File `tables/R3_unfertilised_plots.csv`, 10 rows.

| wave | group | plots | yield q10 | yield q25 | yield median | yield q75 | yield q90 | pct yield multiple 50kg | pct OM | pct hybrid | median area ha | pct of round |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2010 | fertilised (main sample) | 3284 | 494 | 825 | 1.4e+03 | 2.35e+03 | 3.53e+03 | 59.2 | 11.1 | 59.6 | 0.405 | 72.4 |
| 2010 | unfertilised (N = 0) | 1251 | 215 | 412 | 815 | 1.58e+03 | 2.71e+03 | 58.8 | 13.7 | 43.8 | 0.336 | 27.6 |
| 2013 | fertilised (main sample) | 1375 | 458 | 747 | 1.44e+03 | 2.6e+03 | 4.01e+03 | 62.8 | 13.2 | 58.8 | 0.348 | 75.3 |
| 2013 | unfertilised (N = 0) | 451 | 247 | 465 | 824 | 1.66e+03 | 2.65e+03 | 69.2 | 16.9 | 49 | 0.283 | 24.7 |
| 2016 | fertilised (main sample) | 2115 | 307 | 590 | 1.1e+03 | 1.98e+03 | 3.22e+03 | 71.6 | 18.2 | 63.5 | 0.364 | 64.8 |
| 2016 | unfertilised (N = 0) | 1148 | 145 | 317 | 603 | 1.09e+03 | 1.86e+03 | 69.6 | 26.4 | 46.9 | 0.308 | 35.2 |
| 2019 | fertilised (main sample) | 1507 | 420 | 730 | 1.37e+03 | 2.26e+03 | 3.46e+03 | 79 | 20.5 | 60.7 | 0.324 | 63.7 |
| 2019 | unfertilised (N = 0) | 859 | 183 | 356 | 686 | 1.27e+03 | 2.32e+03 | 71.1 | 24 | 40.7 | 0.202 | 36.3 |
| 2024 | fertilised (main sample) | 3341 | 319 | 618 | 1.19e+03 | 2.05e+03 | 3.28e+03 | 73.1 | 30.5 | 65.4 | 0.405 | 72.3 |
| 2024 | unfertilised (N = 0) | 1282 | 137 | 283 | 562 | 1.05e+03 | 1.85e+03 | 60.9 | 44.8 | 42 | 0.247 | 27.7 |

**Table A-R4_pfp_by_n_rate.**  File `tables/R4_pfp_by_n_rate.csv`, 42 rows.

| kind | group | bin | N mid | n | median | q25 | q75 |
|---|---|---|---|---|---|---|---|
| survey, binned N rate | National surveys (IHS) | [60,90) | 75.6 | 2562 | 18.6 | 10.9 | 29.7 |
| survey, binned N rate | National surveys (IHS) | [10,20) | 15.3 | 1005 | 43.5 | 22.5 | 81.5 |
| survey, binned N rate | National surveys (IHS) | [45,60) | 53.1 | 1673 | 22.2 | 13.5 | 39.1 |
| survey, binned N rate | National surveys (IHS) | [90,150) | 114 | 2210 | 15.2 | 9.76 | 25.1 |
| survey, binned N rate | National surveys (IHS) | [30,45) | 37.9 | 1787 | 26.1 | 15.5 | 44.5 |
| survey, binned N rate | National surveys (IHS) | [20,30) | 25.1 | 1349 | 32.6 | 18.5 | 55.6 |
| survey, binned N rate | National surveys (IHS) | [150,1e+03] | 183 | 1036 | 13 | 7.25 | 20.3 |
| survey, binned N rate | RHoMIS | [10,20) | 17.1 | 3 | 29 | 22.1 | 30.8 |
| survey, binned N rate | RHoMIS | [45,60) | 56.8 | 10 | 9.24 | 8.7 | 12.8 |
| survey, binned N rate | RHoMIS | [20,30) | 28.4 | 3 | 14.7 | 7.34 | 14.9 |
| survey, binned N rate | RHoMIS | [60,90) | 75.8 | 1 | 10.9 | 10.9 | 10.9 |
| survey, binned N rate | RHoMIS | [30,45) | 37.9 | 6 | 23.4 | 12.2 | 32.1 |
| survey, binned N rate | RHoMIS | [0,10) | 8.12 | 1 | 65.2 | 65.2 | 65.2 |
| survey, binned N rate | RHoMIS | [90,150) | 114 | 2 | 22.8 | 22.3 | 23.4 |
| survey, binned N rate | Other surveys (CAROB) | [45,60) | 56.8 | 5 | 15.6 | 8.57 | 21.7 |
| survey, binned N rate | Other surveys (CAROB) | [30,45) | 34.1 | 3 | 10.1 | 7.88 | 40.2 |
| survey, binned N rate | Other surveys (CAROB) | [150,1e+03] | 194 | 2 | 9.13 | 7.17 | 11.1 |
| survey, binned N rate | Other surveys (CAROB) | [10,20) | 16.2 | 4 | 37.8 | 33.3 | 52.3 |
| survey, binned N rate | Other surveys (CAROB) | [90,150) | 114 | 3 | 10.9 | 7.07 | 15.8 |
| survey, binned N rate | Other surveys (CAROB) | [60,90) | 75.8 | 1 | 25.3 | 25.3 | 25.3 |
| survey, binned N rate | Other surveys (CAROB) | [20,30) | 29.9 | 1 | 13 | 13 | 13 |
| survey, binned N rate | Crop cuts (EiA 2022) | [0,10) | 1.79 | 17 | 1.65e+03 | 383 | 1.03e+04 |
| survey, binned N rate | Crop cuts (EiA 2022) | [90,150) | 115 | 26 | 28.4 | 23.1 | 39.1 |
| survey, binned N rate | Crop cuts (EiA 2022) | [60,90) | 75.4 | 35 | 42.2 | 33 | 52.7 |
| survey, binned N rate | Crop cuts (EiA 2022) | [10,20) | 13.3 | 12 | 182 | 134 | 244 |
| survey, binned N rate | Crop cuts (EiA 2022) | [20,30) | 24 | 12 | 123 | 93.6 | 142 |
| survey, binned N rate | Crop cuts (EiA 2022) | [30,45) | 35.2 | 20 | 85.6 | 53.3 | 96.7 |
| survey, binned N rate | Crop cuts (EiA 2022) | [45,60) | 53 | 14 | 52.6 | 46 | 60.9 |
| survey, binned N rate | Crop cuts (EiA 2022) | [150,1e+03] | 202 | 9 | 9.36 | 7.73 | 12 |
| trial, tested rate | On-farm trials | NA | 69 | 1069 | 56.3 | 40.8 | 71.7 |
| trial, tested rate | On-station trials | NA | 69 | 82 | 58.2 | 33.4 | 67.8 |
| trial, tested rate | On-farm trials | NA | 92 | 145 | 43.8 | 33.5 | 61.3 |
| trial, tested rate | On-farm trials | NA | 100 | 976 | 26.3 | 16.1 | 44.9 |
| trial, tested rate | On-farm trials | NA | 120 | 28 | 36.8 | 26.7 | 44.5 |
| trial, tested rate | On-station trials | NA | 92 | 171 | 62.2 | 39.3 | 76.5 |
| trial, tested rate | On-station trials | NA | 130 | 48 | 33.5 | 16.6 | 55.5 |
| trial, tested rate | On-station trials | NA | 100 | 240 | 20.9 | 12.3 | 39.5 |
| trial, tested rate | On-station trials | NA | 80 | 36 | 43.8 | 28.8 | 51.6 |
| trial, tested rate | On-farm trials | NA | 34 | 324 | 86.4 | 54.9 | 118 |
| trial, tested rate | On-farm trials | NA | 80 | 16 | 46.9 | 43.1 | 53.8 |
| trial, tested rate | On-farm trials | NA | 46 | 810 | 91.1 | 66 | 121 |
| trial, tested rate | On-farm trials | NA | 23 | 138 | 53.7 | 19.1 | 80.3 |

**Table A-R5_trial_ae_by_season.**  File `tables/R5_trial_ae_by_season.csv`, 32 rows.

| setting | season lab | el nino | trials | obs | ae median | ae q25 | ae q75 | ae mean |
|---|---|---|---|---|---|---|---|---|
| on-farm | 1996 | FALSE | 1 | 2 | 10.5 | 8.8 | 12.1 | 10.5 |
| on-farm | 2002 | FALSE | 1 | 2 | 58 | 49 | 67 | 58 |
| on-farm | 2003 | FALSE | 1 | 2 | 56 | 46 | 66 | 56 |
| on-farm | 2004 | FALSE | 1 | 2 | 105 | 85.5 | 124 | 105 |
| on-farm | 2005 | FALSE | 1 | 2 | 94 | 85 | 103 | 94 |
| on-farm | 2008 | FALSE | 1 | 5 | 20.3 | 20.3 | 21.9 | 21.8 |
| on-farm | 2009 | FALSE | 1 | 5 | 23.1 | 23.1 | 40.2 | 29 |
| on-farm | 2010 | FALSE | 26 | 139 | 6.72 | 1.93 | 11.5 | 9.13 |
| on-farm | 2011 | FALSE | 1 | 15 | 44.1 | 35.6 | 59.8 | 47.5 |
| on-farm | 2012 | FALSE | 1 | 15 | 39.8 | 36.2 | 49.9 | 43.5 |
| on-farm | 2016 | TRUE | 25 | 208 | 28.5 | 13.4 | 43.4 | 28.9 |
| on-farm | 2020 | FALSE | 59 | 1023 | 50.1 | 35 | 66.5 | 51.7 |
| on-farm | unknown | FALSE | 104 | 652 | 9.54 | 2.39 | 22.5 | 13.3 |
| on-station | 1990 | FALSE | 3 | 12 | 19.7 | 5.94 | 29.1 | 16.8 |
| on-station | 1991 | FALSE | 3 | 24 | 28.1 | 16.2 | 38.8 | 26.6 |
| on-station | 1994 | FALSE | 1 | 6 | 39.6 | 26 | 51.4 | 39.2 |
| on-station | 1995 | FALSE | 1 | 6 | 6.25 | -0.906 | 12.5 | 8.06 |
| on-station | 1996 | FALSE | 1 | 6 | 4.01 | -0.152 | 12 | 4.52 |
| on-station | 1997 | FALSE | 1 | 6 | 41.2 | 26.6 | 47.2 | 36 |
| on-station | 1998 | FALSE | 1 | 6 | 17.7 | 12.6 | 19 | 15.8 |
| on-station | 1999 | FALSE | 1 | 6 | 42 | 35 | 53.5 | 45 |
| on-station | 2000 | FALSE | 1 | 6 | 35 | 30.2 | 39.8 | 33.1 |
| on-station | 2001 | FALSE | 1 | 6 | 8.66 | 1.57 | 16.8 | 12.9 |
| on-station | 2002 | FALSE | 1 | 6 | 29.4 | 10.1 | 43.6 | 24.3 |
| on-station | 2003 | FALSE | 1 | 6 | -0.0598 | -7.71 | 18.2 | 8.75 |
| on-station | 2004 | FALSE | 1 | 6 | -3.53 | -20.4 | 10.3 | -2.32 |
| on-station | 2005 | FALSE | 1 | 6 | 21 | -0.262 | 41.3 | 20.9 |
| on-station | 2006 | FALSE | 1 | 6 | 25.8 | 10.5 | 33.7 | 23.5 |
| on-station | 2009 | FALSE | 1 | 5 | 30 | 30 | 31.7 | 28.3 |
| on-station | 2010 | FALSE | 1 | 5 | 43.2 | 43.2 | 44.5 | 44.5 |
| all trials | other seasons | FALSE | 113 | 1336 | 43.7 | NA | NA | 44.4 |
| all trials | El Nino seasons | TRUE | 25 | 208 | 28.5 | NA | NA | 28.9 |

**Table A-R6_ae_balance.**  File `tables/R6_ae_balance.csv`, 162 rows.

| design | wave | covariate | smd before | smd after |
|---|---|---|---|---|
| region | 2010 | log_area | 0.313 | 0.023 |
| region | 2010 | OM_used | -0.0834 | -0.00978 |
| region | 2010 | hybrid | 0.322 | -0.035 |
| region | 2010 | soc | -0.103 | -0.032 |
| region | 2010 | clay | -0.0711 | 0.0604 |
| region | 2010 | ph | -0.182 | -0.0238 |
| region | 2013 | log_area | 0.358 | -0.0455 |
| region | 2013 | OM_used | -0.107 | 0.00216 |
| region | 2013 | hybrid | 0.198 | 0.0403 |
| region | 2013 | soc | -0.0926 | 0.00733 |
| region | 2013 | clay | -0.0942 | 0.0183 |
| region | 2013 | ph | -0.17 | -0.0352 |
| region | 2016 | log_area | 0.284 | 0.0231 |
| region | 2016 | OM_used | -0.214 | 0.0271 |
| region | 2016 | hybrid | 0.345 | 0.0305 |
| region | 2016 | soc | -0.0156 | -0.0658 |
| region | 2016 | clay | 0.0259 | -0.0446 |
| region | 2016 | ph | -0.233 | 0.0607 |
| region | 2019 | log_area | 0.502 | -0.0177 |
| region | 2019 | OM_used | -0.0861 | -0.015 |
| region | 2019 | hybrid | 0.409 | 0.0302 |
| region | 2019 | soc | -0.0545 | -0.0182 |
| region | 2019 | clay | 0.0841 | 0.0335 |
| region | 2019 | ph | -0.175 | 0.0328 |
| region | 2024 | log_area | 0.519 | -7.9e-05 |
| region | 2024 | OM_used | -0.309 | 0.0242 |
| region | 2024 | hybrid | 0.491 | 0.0057 |
| region | 2024 | soc | -0.199 | -0.0994 |
| region | 2024 | clay | -0.107 | 0.0319 |
| region | 2024 | ph | 0.15 | -0.0454 |
| region | pooled | log_area | 0.416 | -0.00537 |
| region | pooled | OM_used | -0.182 | 0.0103 |
| region | pooled | hybrid | 0.371 | -0.00785 |
| region | pooled | soc | -0.0767 | -0.0354 |
| region | pooled | clay | -0.0351 | 0.0255 |
| region | pooled | ph | -0.131 | -0.0193 |
| district | 2010 | log_area | 0.313 | 0.0853 |
| district | 2010 | OM_used | -0.0834 | -0.0747 |
| district | 2010 | hybrid | 0.322 | -0.0135 |
| district | 2010 | soc | -0.103 | -0.00443 |
| district | 2010 | clay | -0.0711 | 0.074 |
| district | 2010 | ph | -0.182 | 0.0443 |
| district | 2013 | log_area | 0.358 | -0.0545 |
| district | 2013 | OM_used | -0.107 | -0.13 |
| district | 2013 | hybrid | 0.198 | 0.00371 |
| district | 2013 | soc | -0.0926 | 0.101 |
| district | 2013 | clay | -0.0942 | 0.0718 |
| district | 2013 | ph | -0.17 | -0.0781 |
| district | 2016 | log_area | 0.284 | 0.056 |
| district | 2016 | OM_used | -0.214 | -0.0567 |
| district | 2016 | hybrid | 0.345 | -0.0149 |
| district | 2016 | soc | -0.0156 | 0.0823 |
| district | 2016 | clay | 0.0259 | 0.0457 |
| district | 2016 | ph | -0.233 | 0.0364 |
| district | 2019 | log_area | 0.502 | 0.0217 |
| district | 2019 | OM_used | -0.0861 | -0.0513 |
| district | 2019 | hybrid | 0.409 | -0.0182 |
| district | 2019 | soc | -0.0545 | 0.0415 |
| district | 2019 | clay | 0.0841 | 0.0602 |
| district | 2019 | ph | -0.175 | 0.013 |
| district | 2024 | log_area | 0.519 | -0.00303 |
| district | 2024 | OM_used | -0.309 | 0.00068 |
| district | 2024 | hybrid | 0.491 | 0.0105 |
| district | 2024 | soc | -0.199 | 0 |
| district | 2024 | clay | -0.107 | 0 |
| district | 2024 | ph | 0.15 | 0 |
| district | pooled | log_area | 0.416 | 0.0195 |
| district | pooled | OM_used | -0.182 | -0.0634 |
| district | pooled | hybrid | 0.371 | -0.0207 |
| district | pooled | soc | -0.0767 | 0.0384 |
| district | pooled | clay | -0.0351 | 0.0506 |
| district | pooled | ph | -0.131 | -0.00603 |
| cell_0.1deg | 2010 | log_area | 0.31 | 0.006 |
| cell_0.1deg | 2010 | OM_used | -0.0659 | -0.0764 |
| cell_0.1deg | 2010 | hybrid | 0.296 | 0.0214 |
| cell_0.1deg | 2010 | soc | -0.102 | 0.0427 |
| cell_0.1deg | 2010 | clay | -0.0864 | 0.0228 |
| cell_0.1deg | 2010 | ph | -0.202 | 0.012 |
| cell_0.1deg | 2013 | log_area | 0.34 | -0.0196 |
| cell_0.1deg | 2013 | OM_used | -0.0888 | -0.0772 |
| cell_0.1deg | 2013 | hybrid | 0.237 | -0.0226 |
| cell_0.1deg | 2013 | soc | -0.0797 | 0.0398 |
| cell_0.1deg | 2013 | clay | -0.0955 | 0.0422 |
| cell_0.1deg | 2013 | ph | -0.208 | -0.0562 |
| cell_0.1deg | 2016 | log_area | 0.287 | 0.0486 |
| cell_0.1deg | 2016 | OM_used | -0.251 | -0.0706 |
| cell_0.1deg | 2016 | hybrid | 0.341 | -0.084 |
| cell_0.1deg | 2016 | soc | -0.0175 | -0.00123 |
| cell_0.1deg | 2016 | clay | 0.0327 | 0.005 |
| cell_0.1deg | 2016 | ph | -0.25 | -0.00264 |
| cell_0.1deg | 2019 | log_area | 0.481 | -0.0121 |
| cell_0.1deg | 2019 | OM_used | -0.0905 | -0.0365 |
| cell_0.1deg | 2019 | hybrid | 0.418 | 0.016 |
| cell_0.1deg | 2019 | soc | -0.0581 | -0.00768 |
| cell_0.1deg | 2019 | clay | 0.074 | 0.0212 |
| cell_0.1deg | 2019 | ph | -0.178 | -0.00169 |
| cell_0.1deg | pooled | log_area | 0.375 | 0.0173 |
| cell_0.1deg | pooled | OM_used | -0.162 | -0.017 |
| cell_0.1deg | pooled | hybrid | 0.327 | -0.00191 |
| cell_0.1deg | pooled | soc | -0.0528 | 0.0246 |
| cell_0.1deg | pooled | clay | -0.0121 | 0.021 |
| cell_0.1deg | pooled | ph | -0.212 | -0.00178 |
| within_50km | 2010 | log_area | 0.31 | 0.00914 |
| within_50km | 2010 | OM_used | -0.0659 | -0.0144 |
| within_50km | 2010 | hybrid | 0.296 | 0.0812 |
| within_50km | 2010 | soc | -0.102 | -0.0572 |
| within_50km | 2010 | clay | -0.0864 | 0.0745 |
| within_50km | 2010 | ph | -0.202 | 0.0585 |
| within_50km | 2013 | log_area | 0.34 | -0.00836 |
| within_50km | 2013 | OM_used | -0.0888 | -0.0648 |
| within_50km | 2013 | hybrid | 0.237 | -0.00619 |
| within_50km | 2013 | soc | -0.0797 | 0.0923 |
| within_50km | 2013 | clay | -0.0955 | 0.0143 |
| within_50km | 2013 | ph | -0.208 | -0.029 |
| within_50km | 2016 | log_area | 0.287 | 0.0534 |
| within_50km | 2016 | OM_used | -0.251 | -0.0244 |
| within_50km | 2016 | hybrid | 0.341 | -0.0091 |
| within_50km | 2016 | soc | -0.0175 | 0.00767 |
| within_50km | 2016 | clay | 0.0327 | 0.03 |
| within_50km | 2016 | ph | -0.25 | 0.044 |
| within_50km | 2019 | log_area | 0.481 | -0.00125 |
| within_50km | 2019 | OM_used | -0.0905 | -0.0135 |
| within_50km | 2019 | hybrid | 0.418 | 0.00322 |
| within_50km | 2019 | soc | -0.0581 | 0.000661 |
| within_50km | 2019 | clay | 0.074 | 0.0582 |
| within_50km | 2019 | ph | -0.178 | 0.0136 |
| within_50km | pooled | log_area | 0.375 | 0.00551 |
| within_50km | pooled | OM_used | -0.162 | -0.0314 |
| within_50km | pooled | hybrid | 0.327 | 0.0222 |
| within_50km | pooled | soc | -0.0528 | -0.00705 |
| within_50km | pooled | clay | -0.0121 | 0.0475 |
| within_50km | pooled | ph | -0.212 | 0.0268 |
| within_100km | 2010 | log_area | 0.31 | 0.0141 |
| within_100km | 2010 | OM_used | -0.0659 | 0.00811 |
| within_100km | 2010 | hybrid | 0.296 | 0.0455 |
| within_100km | 2010 | soc | -0.102 | -0.0438 |
| within_100km | 2010 | clay | -0.0864 | 0.0789 |
| within_100km | 2010 | ph | -0.202 | 0.0261 |
| within_100km | 2013 | log_area | 0.34 | 0.0655 |
| within_100km | 2013 | OM_used | -0.0888 | -0.0305 |
| within_100km | 2013 | hybrid | 0.237 | 0.0145 |
| within_100km | 2013 | soc | -0.0797 | -0.036 |
| within_100km | 2013 | clay | -0.0955 | -0.032 |
| within_100km | 2013 | ph | -0.208 | 0.109 |
| within_100km | 2016 | log_area | 0.287 | 0.00413 |
| within_100km | 2016 | OM_used | -0.251 | 0.0197 |
| within_100km | 2016 | hybrid | 0.341 | 0.0277 |
| within_100km | 2016 | soc | -0.0175 | -0.0311 |
| within_100km | 2016 | clay | 0.0327 | 0.0335 |
| within_100km | 2016 | ph | -0.25 | 0.0228 |
| within_100km | 2019 | log_area | 0.481 | -0.0299 |
| within_100km | 2019 | OM_used | -0.0905 | 0.0716 |
| within_100km | 2019 | hybrid | 0.418 | -0.00459 |
| within_100km | 2019 | soc | -0.0581 | -0.0126 |
| within_100km | 2019 | clay | 0.074 | 0.0908 |
| within_100km | 2019 | ph | -0.178 | -0.0355 |
| within_100km | pooled | log_area | 0.375 | 0.00678 |
| within_100km | pooled | OM_used | -0.162 | -0.013 |
| within_100km | pooled | hybrid | 0.327 | 0.0133 |
| within_100km | pooled | soc | -0.0528 | -0.0185 |
| within_100km | pooled | clay | -0.0121 | 0.0677 |
| within_100km | pooled | ph | -0.212 | 0.0152 |

**Table A-R6_ae_spatial_soil.**  File `tables/R6_ae_spatial_soil.csv`, 54 rows.

| design | wave | estimate | ci low | ci high | treated used | controls used |
|---|---|---|---|---|---|---|
| region / unadjusted | 2010 | 8.28 | 7.13 | 9.43 | 3284 | 1251 |
| region / matched | 2010 | 8.51 | 7.26 | 9.77 | 3259 | 902 |
| region / unadjusted | 2013 | 9.01 | 7.68 | 10.3 | 1375 | 451 |
| region / matched | 2013 | 9.46 | 7.9 | 11 | 1358 | 352 |
| region / unadjusted | 2016 | 9.08 | 7.88 | 10.3 | 2115 | 1148 |
| region / matched | 2016 | 9.37 | 8.16 | 10.6 | 2107 | 765 |
| region / unadjusted | 2019 | 10.1 | 8.81 | 11.4 | 1507 | 859 |
| region / matched | 2019 | 10.9 | 9.63 | 12.1 | 1487 | 536 |
| region / unadjusted | 2024 | 10.8 | 9.65 | 12 | 3341 | 1282 |
| region / matched | 2024 | 11.1 | 9.92 | 12.3 | 3316 | 801 |
| region / unadjusted | pooled | 9.41 | 8.85 | 9.97 | 11622 | 4991 |
| region / matched | pooled | 9.84 | 9.25 | 10.4 | 11536 | 3386 |
| district / unadjusted | 2010 | 8.28 | 7.13 | 9.43 | 3284 | 1251 |
| district / matched | 2010 | 8.66 | 7.37 | 9.96 | 2989 | 829 |
| district / unadjusted | 2013 | 9.01 | 7.68 | 10.3 | 1375 | 451 |
| district / matched | 2013 | 8.34 | 6.79 | 9.88 | 1088 | 305 |
| district / unadjusted | 2016 | 9.08 | 7.88 | 10.3 | 2115 | 1148 |
| district / matched | 2016 | 9.28 | 7.73 | 10.8 | 1941 | 703 |
| district / unadjusted | 2019 | 10.1 | 8.81 | 11.4 | 1507 | 859 |
| district / matched | 2019 | 10.5 | 9.23 | 11.8 | 1336 | 505 |
| district / unadjusted | 2024 | 10.8 | 9.65 | 12 | 3341 | 1282 |
| district / matched | 2024 | 11.2 | 9.89 | 12.5 | 3178 | 749 |
| district / unadjusted | pooled | 9.41 | 8.85 | 9.97 | 11622 | 4991 |
| district / matched | pooled | 9.83 | 9.19 | 10.5 | 10558 | 3083 |
| cell_0.1deg / unadjusted | 2010 | 8.87 | 7.68 | 10.1 | 2813 | 1010 |
| cell_0.1deg / matched | 2010 | 7.09 | 5.54 | 8.65 | 935 | 468 |
| cell_0.1deg / unadjusted | 2013 | 8.86 | 7.44 | 10.3 | 1155 | 374 |
| cell_0.1deg / matched | 2013 | 9.33 | 6.85 | 11.8 | 269 | 150 |
| cell_0.1deg / unadjusted | 2016 | 8.83 | 7.73 | 9.93 | 1898 | 1021 |
| cell_0.1deg / matched | 2016 | 8.57 | 6.71 | 10.4 | 550 | 338 |
| cell_0.1deg / unadjusted | 2019 | 10.1 | 8.8 | 11.3 | 1378 | 786 |
| cell_0.1deg / matched | 2019 | 11.7 | 9.52 | 13.9 | 376 | 239 |
| cell_0.1deg / unadjusted | pooled | 9.01 | 8.39 | 9.64 | 7244 | 3191 |
| cell_0.1deg / matched | pooled | 8.81 | 7.69 | 9.93 | 2103 | 1184 |
| within_50km / unadjusted | 2010 | 8.87 | 7.68 | 10.1 | 2813 | 1010 |
| within_50km / matched | 2010 | 8.9 | 7.61 | 10.2 | 2642 | 742 |
| within_50km / unadjusted | 2013 | 8.86 | 7.44 | 10.3 | 1155 | 374 |
| within_50km / matched | 2013 | 9.1 | 7.56 | 10.6 | 988 | 276 |
| within_50km / unadjusted | 2016 | 8.83 | 7.73 | 9.93 | 1898 | 1021 |
| within_50km / matched | 2016 | 8.84 | 7.6 | 10.1 | 1810 | 687 |
| within_50km / unadjusted | 2019 | 10.1 | 8.8 | 11.3 | 1378 | 786 |
| within_50km / matched | 2019 | 10.5 | 9.35 | 11.7 | 1261 | 509 |
| within_50km / unadjusted | pooled | 9.01 | 8.39 | 9.64 | 7244 | 3191 |
| within_50km / matched | pooled | 9.33 | 8.65 | 10 | 6678 | 2213 |
| within_100km / unadjusted | 2010 | 8.87 | 7.68 | 10.1 | 2813 | 1010 |
| within_100km / matched | 2010 | 9.22 | 7.95 | 10.5 | 2767 | 757 |
| within_100km / unadjusted | 2013 | 8.86 | 7.44 | 10.3 | 1155 | 374 |
| within_100km / matched | 2013 | 9.78 | 8.29 | 11.3 | 1127 | 287 |
| within_100km / unadjusted | 2016 | 8.83 | 7.73 | 9.93 | 1898 | 1021 |
| within_100km / matched | 2016 | 8.56 | 7.28 | 9.84 | 1866 | 698 |
| within_100km / unadjusted | 2019 | 10.1 | 8.8 | 11.3 | 1378 | 786 |
| within_100km / matched | 2019 | 10.5 | 9.33 | 11.7 | 1333 | 504 |
| within_100km / unadjusted | pooled | 9.01 | 8.39 | 9.64 | 7244 | 3191 |
| within_100km / matched | pooled | 9.3 | 8.64 | 9.96 | 7086 | 2273 |

**Table A-RC1_model_choice.**  File `tables/RC1_model_choice.csv`, 5 rows.

| model | rmse | failed blocks | label | complexity | rmse vs best pct | chosen |
|---|---|---|---|---|---|---|
| M3 | 1.14e+03 | 0 | sdmTMB, spatial field + spatially varying N slope (district) | 3 | 0 | TRUE |
| M5 | 1.14e+03 | 0 | random forest (ranger) with coordinates | 5 | 0.1 | FALSE |
| M1 | 1.14e+03 | 0 | linear model, region effects | 1 | 0.39 | FALSE |
| M2 | 1.18e+03 | 0 | sdmTMB, spatial field (district locations) | 2 | 3.25 | FALSE |
| M4 | 1.18e+03 | 0 | sdmTMB, spatial field + varying N slope (EA locations) | 4 | 3.35 | FALSE |

**Table A-RC2_coefficients.**  File `tables/RC2_coefficients.csv`, 12 rows.

| term | estimate | std.error | conf.low | conf.high | model |
|---|---|---|---|---|---|
| (Intercept) | -243 | 188 | -612 | 126 | M3 |
| N | 10.7 | 1.86 | 7.01 | 14.3 | M3 |
| N2 | -0.54 | 0.212 | -0.955 | -0.125 | M3 |
| R | 248 | 48.3 | 153 | 343 | M3 |
| R2 | -16.5 | 3.38 | -23.2 | -9.91 | M3 |
| CV | -221 | 102 | -420 | -21.6 | M3 |
| NR | -31.7 | 14.1 | -59.2 | -4.1 | M3 |
| NCV | 9.95 | 134 | -253 | 273 | M3 |
| improved | 214 | 19.2 | 177 | 252 | M3 |
| OM_used | 111 | 23.3 | 65.6 | 157 | M3 |
| log_area | -202 | 12 | -226 | -179 | M3 |
| t | -271 | 18.6 | -307 | -234 | M3 |

**Table A-RC3_curves.**  File `tables/RC3_curves.csv`, 372 rows.

| area | scenario | N | yield | low | high | plots | future basis |
|---|---|---|---|---|---|---|---|
| North (Mzimba) | 2050, El Nino | 0 | 793 | 698 | 888 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 10 | 881 | 795 | 961 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 100 | 1.62e+03 | 1.55e+03 | 1.7e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 105 | 1.66e+03 | 1.59e+03 | 1.74e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 110 | 1.7e+03 | 1.63e+03 | 1.78e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 115 | 1.74e+03 | 1.66e+03 | 1.82e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 120 | 1.78e+03 | 1.69e+03 | 1.86e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 125 | 1.82e+03 | 1.73e+03 | 1.9e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 130 | 1.85e+03 | 1.77e+03 | 1.94e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 135 | 1.89e+03 | 1.8e+03 | 1.98e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 140 | 1.93e+03 | 1.83e+03 | 2.02e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 145 | 1.96e+03 | 1.86e+03 | 2.06e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 15 | 925 | 843 | 1e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 150 | 2e+03 | 1.9e+03 | 2.1e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 20 | 968 | 889 | 1.04e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 25 | 1.01e+03 | 935 | 1.08e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 30 | 1.05e+03 | 981 | 1.12e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 35 | 1.1e+03 | 1.03e+03 | 1.16e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 40 | 1.14e+03 | 1.07e+03 | 1.2e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 45 | 1.18e+03 | 1.12e+03 | 1.24e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 5 | 837 | 749 | 925 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 50 | 1.22e+03 | 1.16e+03 | 1.28e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 55 | 1.26e+03 | 1.2e+03 | 1.32e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 60 | 1.3e+03 | 1.24e+03 | 1.36e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 65 | 1.35e+03 | 1.28e+03 | 1.4e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 70 | 1.39e+03 | 1.32e+03 | 1.44e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 75 | 1.43e+03 | 1.36e+03 | 1.49e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 80 | 1.47e+03 | 1.4e+03 | 1.53e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 85 | 1.51e+03 | 1.44e+03 | 1.57e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 90 | 1.55e+03 | 1.48e+03 | 1.61e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino | 95 | 1.58e+03 | 1.52e+03 | 1.66e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 0 | 836 | 737 | 926 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 10 | 921 | 831 | 1e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 100 | 1.63e+03 | 1.56e+03 | 1.71e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 105 | 1.67e+03 | 1.59e+03 | 1.75e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 110 | 1.71e+03 | 1.62e+03 | 1.79e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 115 | 1.74e+03 | 1.65e+03 | 1.83e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 120 | 1.78e+03 | 1.69e+03 | 1.87e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 125 | 1.82e+03 | 1.72e+03 | 1.91e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 130 | 1.85e+03 | 1.75e+03 | 1.95e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 135 | 1.89e+03 | 1.79e+03 | 1.99e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 140 | 1.92e+03 | 1.82e+03 | 2.02e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 145 | 1.96e+03 | 1.85e+03 | 2.06e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 15 | 962 | 876 | 1.04e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 150 | 1.99e+03 | 1.88e+03 | 2.1e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 20 | 1e+03 | 922 | 1.08e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 25 | 1.05e+03 | 965 | 1.12e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 30 | 1.09e+03 | 1.01e+03 | 1.15e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 35 | 1.13e+03 | 1.05e+03 | 1.2e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 40 | 1.17e+03 | 1.1e+03 | 1.24e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 45 | 1.21e+03 | 1.14e+03 | 1.27e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 5 | 878 | 785 | 966 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 50 | 1.25e+03 | 1.18e+03 | 1.32e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 55 | 1.29e+03 | 1.22e+03 | 1.35e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 60 | 1.33e+03 | 1.26e+03 | 1.39e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 65 | 1.37e+03 | 1.3e+03 | 1.43e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 70 | 1.4e+03 | 1.34e+03 | 1.47e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 75 | 1.44e+03 | 1.38e+03 | 1.51e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 80 | 1.48e+03 | 1.41e+03 | 1.55e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 85 | 1.52e+03 | 1.45e+03 | 1.59e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 90 | 1.56e+03 | 1.49e+03 | 1.63e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino | 95 | 1.6e+03 | 1.52e+03 | 1.67e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 0 | 793 | 698 | 888 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 10 | 881 | 795 | 961 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 100 | 1.62e+03 | 1.55e+03 | 1.7e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 105 | 1.66e+03 | 1.59e+03 | 1.74e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 110 | 1.7e+03 | 1.63e+03 | 1.78e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 115 | 1.74e+03 | 1.66e+03 | 1.82e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 120 | 1.78e+03 | 1.69e+03 | 1.86e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 125 | 1.82e+03 | 1.73e+03 | 1.9e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 130 | 1.85e+03 | 1.77e+03 | 1.94e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 135 | 1.89e+03 | 1.8e+03 | 1.98e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 140 | 1.93e+03 | 1.83e+03 | 2.02e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 145 | 1.96e+03 | 1.86e+03 | 2.06e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 15 | 925 | 843 | 1e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 150 | 2e+03 | 1.9e+03 | 2.1e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 20 | 968 | 889 | 1.04e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 25 | 1.01e+03 | 935 | 1.08e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 30 | 1.05e+03 | 981 | 1.12e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 35 | 1.1e+03 | 1.03e+03 | 1.16e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 40 | 1.14e+03 | 1.07e+03 | 1.2e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 45 | 1.18e+03 | 1.12e+03 | 1.24e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 5 | 837 | 749 | 925 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 50 | 1.22e+03 | 1.16e+03 | 1.28e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 55 | 1.26e+03 | 1.2e+03 | 1.32e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 60 | 1.3e+03 | 1.24e+03 | 1.36e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 65 | 1.35e+03 | 1.28e+03 | 1.4e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 70 | 1.39e+03 | 1.32e+03 | 1.44e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 75 | 1.43e+03 | 1.36e+03 | 1.49e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 80 | 1.47e+03 | 1.4e+03 | 1.53e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 85 | 1.51e+03 | 1.44e+03 | 1.57e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 90 | 1.55e+03 | 1.48e+03 | 1.61e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino | 95 | 1.58e+03 | 1.52e+03 | 1.66e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 0 | 836 | 737 | 926 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 10 | 921 | 831 | 1e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 100 | 1.63e+03 | 1.56e+03 | 1.71e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 105 | 1.67e+03 | 1.59e+03 | 1.75e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 110 | 1.71e+03 | 1.62e+03 | 1.79e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 115 | 1.74e+03 | 1.65e+03 | 1.83e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 120 | 1.78e+03 | 1.69e+03 | 1.87e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 125 | 1.82e+03 | 1.72e+03 | 1.91e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 130 | 1.85e+03 | 1.75e+03 | 1.95e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 135 | 1.89e+03 | 1.79e+03 | 1.99e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 140 | 1.92e+03 | 1.82e+03 | 2.02e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 145 | 1.96e+03 | 1.85e+03 | 2.06e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 15 | 962 | 876 | 1.04e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 150 | 1.99e+03 | 1.88e+03 | 2.1e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 20 | 1e+03 | 922 | 1.08e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 25 | 1.05e+03 | 965 | 1.12e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 30 | 1.09e+03 | 1.01e+03 | 1.15e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 35 | 1.13e+03 | 1.05e+03 | 1.2e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 40 | 1.17e+03 | 1.1e+03 | 1.24e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 45 | 1.21e+03 | 1.14e+03 | 1.27e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 5 | 878 | 785 | 966 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 50 | 1.25e+03 | 1.18e+03 | 1.32e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 55 | 1.29e+03 | 1.22e+03 | 1.35e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 60 | 1.33e+03 | 1.26e+03 | 1.39e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 65 | 1.37e+03 | 1.3e+03 | 1.43e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 70 | 1.4e+03 | 1.34e+03 | 1.47e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 75 | 1.44e+03 | 1.38e+03 | 1.51e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 80 | 1.48e+03 | 1.41e+03 | 1.55e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 85 | 1.52e+03 | 1.45e+03 | 1.59e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 90 | 1.56e+03 | 1.49e+03 | 1.63e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, no El Nino | 95 | 1.6e+03 | 1.52e+03 | 1.67e+03 | 376 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 0 | 1.13e+03 | 1.08e+03 | 1.19e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 10 | 1.27e+03 | 1.22e+03 | 1.32e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 100 | 2.47e+03 | 2.41e+03 | 2.52e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 105 | 2.53e+03 | 2.47e+03 | 2.59e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 110 | 2.59e+03 | 2.53e+03 | 2.65e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 115 | 2.66e+03 | 2.6e+03 | 2.72e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 120 | 2.72e+03 | 2.66e+03 | 2.78e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 125 | 2.78e+03 | 2.72e+03 | 2.85e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 130 | 2.85e+03 | 2.78e+03 | 2.91e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 135 | 2.91e+03 | 2.84e+03 | 2.98e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 140 | 2.97e+03 | 2.9e+03 | 3.05e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 145 | 3.03e+03 | 2.96e+03 | 3.11e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 15 | 1.34e+03 | 1.29e+03 | 1.38e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 150 | 3.09e+03 | 3.02e+03 | 3.17e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 20 | 1.41e+03 | 1.36e+03 | 1.45e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 25 | 1.47e+03 | 1.43e+03 | 1.52e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 30 | 1.54e+03 | 1.5e+03 | 1.59e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 35 | 1.61e+03 | 1.57e+03 | 1.65e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 40 | 1.68e+03 | 1.64e+03 | 1.72e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 45 | 1.75e+03 | 1.71e+03 | 1.79e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 5 | 1.2e+03 | 1.15e+03 | 1.25e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 50 | 1.81e+03 | 1.77e+03 | 1.86e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 55 | 1.88e+03 | 1.84e+03 | 1.92e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 60 | 1.94e+03 | 1.9e+03 | 1.99e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 65 | 2.01e+03 | 1.97e+03 | 2.06e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 70 | 2.08e+03 | 2.03e+03 | 2.12e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 75 | 2.14e+03 | 2.1e+03 | 2.19e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 80 | 2.21e+03 | 2.16e+03 | 2.25e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 85 | 2.27e+03 | 2.22e+03 | 2.32e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 90 | 2.34e+03 | 2.29e+03 | 2.39e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino | 95 | 2.4e+03 | 2.35e+03 | 2.45e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 0 | 1.16e+03 | 1.11e+03 | 1.21e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 10 | 1.29e+03 | 1.25e+03 | 1.34e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 100 | 2.46e+03 | 2.4e+03 | 2.52e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 105 | 2.52e+03 | 2.47e+03 | 2.58e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 110 | 2.59e+03 | 2.53e+03 | 2.65e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 115 | 2.65e+03 | 2.59e+03 | 2.71e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 120 | 2.71e+03 | 2.65e+03 | 2.77e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 125 | 2.77e+03 | 2.7e+03 | 2.84e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 130 | 2.83e+03 | 2.76e+03 | 2.9e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 135 | 2.89e+03 | 2.82e+03 | 2.96e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 140 | 2.95e+03 | 2.88e+03 | 3.02e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 145 | 3.01e+03 | 2.93e+03 | 3.09e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 15 | 1.36e+03 | 1.32e+03 | 1.41e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 150 | 3.07e+03 | 2.99e+03 | 3.15e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 20 | 1.43e+03 | 1.38e+03 | 1.47e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 25 | 1.49e+03 | 1.45e+03 | 1.54e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 30 | 1.56e+03 | 1.52e+03 | 1.6e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 35 | 1.63e+03 | 1.59e+03 | 1.67e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 40 | 1.69e+03 | 1.65e+03 | 1.73e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 45 | 1.76e+03 | 1.72e+03 | 1.8e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 5 | 1.23e+03 | 1.18e+03 | 1.27e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 50 | 1.82e+03 | 1.78e+03 | 1.87e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 55 | 1.89e+03 | 1.85e+03 | 1.93e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 60 | 1.95e+03 | 1.91e+03 | 2e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 65 | 2.02e+03 | 1.97e+03 | 2.07e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 70 | 2.08e+03 | 2.04e+03 | 2.13e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 75 | 2.15e+03 | 2.1e+03 | 2.19e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 80 | 2.21e+03 | 2.16e+03 | 2.26e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 85 | 2.27e+03 | 2.22e+03 | 2.32e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 90 | 2.34e+03 | 2.28e+03 | 2.39e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino | 95 | 2.4e+03 | 2.34e+03 | 2.45e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 0 | 1.13e+03 | 1.08e+03 | 1.19e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 10 | 1.27e+03 | 1.22e+03 | 1.32e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 100 | 2.47e+03 | 2.41e+03 | 2.52e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 105 | 2.53e+03 | 2.47e+03 | 2.59e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 110 | 2.59e+03 | 2.53e+03 | 2.65e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 115 | 2.66e+03 | 2.6e+03 | 2.72e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 120 | 2.72e+03 | 2.66e+03 | 2.78e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 125 | 2.78e+03 | 2.72e+03 | 2.85e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 130 | 2.85e+03 | 2.78e+03 | 2.91e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 135 | 2.91e+03 | 2.84e+03 | 2.98e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 140 | 2.97e+03 | 2.9e+03 | 3.05e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 145 | 3.03e+03 | 2.96e+03 | 3.11e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 15 | 1.34e+03 | 1.29e+03 | 1.38e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 150 | 3.09e+03 | 3.02e+03 | 3.17e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 20 | 1.41e+03 | 1.36e+03 | 1.45e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 25 | 1.47e+03 | 1.43e+03 | 1.52e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 30 | 1.54e+03 | 1.5e+03 | 1.59e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 35 | 1.61e+03 | 1.57e+03 | 1.65e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 40 | 1.68e+03 | 1.64e+03 | 1.72e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 45 | 1.75e+03 | 1.71e+03 | 1.79e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 5 | 1.2e+03 | 1.15e+03 | 1.25e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 50 | 1.81e+03 | 1.77e+03 | 1.86e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 55 | 1.88e+03 | 1.84e+03 | 1.92e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 60 | 1.94e+03 | 1.9e+03 | 1.99e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 65 | 2.01e+03 | 1.97e+03 | 2.06e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 70 | 2.08e+03 | 2.03e+03 | 2.12e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 75 | 2.14e+03 | 2.1e+03 | 2.19e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 80 | 2.21e+03 | 2.16e+03 | 2.25e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 85 | 2.27e+03 | 2.22e+03 | 2.32e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 90 | 2.34e+03 | 2.29e+03 | 2.39e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino | 95 | 2.4e+03 | 2.35e+03 | 2.45e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 0 | 1.16e+03 | 1.11e+03 | 1.21e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 10 | 1.29e+03 | 1.25e+03 | 1.34e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 100 | 2.46e+03 | 2.4e+03 | 2.52e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 105 | 2.52e+03 | 2.47e+03 | 2.58e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 110 | 2.59e+03 | 2.53e+03 | 2.65e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 115 | 2.65e+03 | 2.59e+03 | 2.71e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 120 | 2.71e+03 | 2.65e+03 | 2.77e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 125 | 2.77e+03 | 2.7e+03 | 2.84e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 130 | 2.83e+03 | 2.76e+03 | 2.9e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 135 | 2.89e+03 | 2.82e+03 | 2.96e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 140 | 2.95e+03 | 2.88e+03 | 3.02e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 145 | 3.01e+03 | 2.93e+03 | 3.09e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 15 | 1.36e+03 | 1.32e+03 | 1.41e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 150 | 3.07e+03 | 2.99e+03 | 3.15e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 20 | 1.43e+03 | 1.38e+03 | 1.47e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 25 | 1.49e+03 | 1.45e+03 | 1.54e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 30 | 1.56e+03 | 1.52e+03 | 1.6e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 35 | 1.63e+03 | 1.59e+03 | 1.67e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 40 | 1.69e+03 | 1.65e+03 | 1.73e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 45 | 1.76e+03 | 1.72e+03 | 1.8e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 5 | 1.23e+03 | 1.18e+03 | 1.27e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 50 | 1.82e+03 | 1.78e+03 | 1.87e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 55 | 1.89e+03 | 1.85e+03 | 1.93e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 60 | 1.95e+03 | 1.91e+03 | 2e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 65 | 2.02e+03 | 1.97e+03 | 2.07e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 70 | 2.08e+03 | 2.04e+03 | 2.13e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 75 | 2.15e+03 | 2.1e+03 | 2.19e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 80 | 2.21e+03 | 2.16e+03 | 2.26e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 85 | 2.27e+03 | 2.22e+03 | 2.32e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 90 | 2.34e+03 | 2.28e+03 | 2.39e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, no El Nino | 95 | 2.4e+03 | 2.34e+03 | 2.45e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 0 | 681 | 603 | 747 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 10 | 762 | 694 | 824 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 100 | 1.44e+03 | 1.37e+03 | 1.51e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 105 | 1.47e+03 | 1.4e+03 | 1.54e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 110 | 1.51e+03 | 1.43e+03 | 1.58e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 115 | 1.54e+03 | 1.46e+03 | 1.62e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 120 | 1.58e+03 | 1.49e+03 | 1.66e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 125 | 1.61e+03 | 1.52e+03 | 1.7e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 130 | 1.64e+03 | 1.55e+03 | 1.73e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 135 | 1.68e+03 | 1.58e+03 | 1.77e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 140 | 1.71e+03 | 1.61e+03 | 1.81e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 145 | 1.74e+03 | 1.64e+03 | 1.84e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 15 | 802 | 737 | 861 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 150 | 1.78e+03 | 1.66e+03 | 1.88e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 20 | 842 | 779 | 899 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 25 | 881 | 822 | 938 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 30 | 920 | 863 | 976 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 35 | 959 | 905 | 1.01e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 40 | 997 | 943 | 1.05e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 45 | 1.04e+03 | 977 | 1.09e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 5 | 722 | 648 | 785 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 50 | 1.07e+03 | 1.02e+03 | 1.12e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 55 | 1.11e+03 | 1.05e+03 | 1.16e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 60 | 1.15e+03 | 1.09e+03 | 1.2e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 65 | 1.19e+03 | 1.13e+03 | 1.24e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 70 | 1.22e+03 | 1.17e+03 | 1.27e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 75 | 1.26e+03 | 1.2e+03 | 1.31e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 80 | 1.3e+03 | 1.23e+03 | 1.35e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 85 | 1.33e+03 | 1.27e+03 | 1.39e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 90 | 1.37e+03 | 1.3e+03 | 1.43e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino | 95 | 1.4e+03 | 1.33e+03 | 1.47e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 0 | 747 | 668 | 818 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 10 | 823 | 753 | 887 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 100 | 1.45e+03 | 1.38e+03 | 1.52e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 105 | 1.49e+03 | 1.41e+03 | 1.56e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 110 | 1.52e+03 | 1.44e+03 | 1.6e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 115 | 1.55e+03 | 1.47e+03 | 1.64e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 120 | 1.58e+03 | 1.49e+03 | 1.67e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 125 | 1.61e+03 | 1.52e+03 | 1.71e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 130 | 1.64e+03 | 1.55e+03 | 1.74e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 135 | 1.68e+03 | 1.58e+03 | 1.78e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 140 | 1.71e+03 | 1.61e+03 | 1.81e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 145 | 1.74e+03 | 1.64e+03 | 1.84e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 15 | 860 | 793 | 923 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 150 | 1.77e+03 | 1.66e+03 | 1.88e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 20 | 897 | 832 | 957 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 25 | 934 | 871 | 992 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 30 | 971 | 911 | 1.03e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 35 | 1.01e+03 | 951 | 1.06e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 40 | 1.04e+03 | 989 | 1.1e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 45 | 1.08e+03 | 1.02e+03 | 1.14e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 5 | 785 | 711 | 852 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 50 | 1.11e+03 | 1.06e+03 | 1.17e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 55 | 1.15e+03 | 1.09e+03 | 1.21e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 60 | 1.18e+03 | 1.13e+03 | 1.24e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 65 | 1.22e+03 | 1.16e+03 | 1.28e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 70 | 1.25e+03 | 1.19e+03 | 1.31e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 75 | 1.29e+03 | 1.22e+03 | 1.35e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 80 | 1.32e+03 | 1.25e+03 | 1.38e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 85 | 1.35e+03 | 1.29e+03 | 1.42e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 90 | 1.39e+03 | 1.32e+03 | 1.45e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino | 95 | 1.42e+03 | 1.35e+03 | 1.49e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 0 | 681 | 603 | 747 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 10 | 762 | 694 | 824 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 100 | 1.44e+03 | 1.37e+03 | 1.51e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 105 | 1.47e+03 | 1.4e+03 | 1.54e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 110 | 1.51e+03 | 1.43e+03 | 1.58e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 115 | 1.54e+03 | 1.46e+03 | 1.62e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 120 | 1.58e+03 | 1.49e+03 | 1.66e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 125 | 1.61e+03 | 1.52e+03 | 1.7e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 130 | 1.64e+03 | 1.55e+03 | 1.73e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 135 | 1.68e+03 | 1.58e+03 | 1.77e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 140 | 1.71e+03 | 1.61e+03 | 1.81e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 145 | 1.74e+03 | 1.64e+03 | 1.84e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 15 | 802 | 737 | 861 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 150 | 1.78e+03 | 1.66e+03 | 1.88e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 20 | 842 | 779 | 899 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 25 | 881 | 822 | 938 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 30 | 920 | 863 | 976 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 35 | 959 | 905 | 1.01e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 40 | 997 | 943 | 1.05e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 45 | 1.04e+03 | 977 | 1.09e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 5 | 722 | 648 | 785 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 50 | 1.07e+03 | 1.02e+03 | 1.12e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 55 | 1.11e+03 | 1.05e+03 | 1.16e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 60 | 1.15e+03 | 1.09e+03 | 1.2e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 65 | 1.19e+03 | 1.13e+03 | 1.24e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 70 | 1.22e+03 | 1.17e+03 | 1.27e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 75 | 1.26e+03 | 1.2e+03 | 1.31e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 80 | 1.3e+03 | 1.23e+03 | 1.35e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 85 | 1.33e+03 | 1.27e+03 | 1.39e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 90 | 1.37e+03 | 1.3e+03 | 1.43e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino | 95 | 1.4e+03 | 1.33e+03 | 1.47e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 0 | 747 | 668 | 818 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 10 | 823 | 753 | 887 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 100 | 1.45e+03 | 1.38e+03 | 1.52e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 105 | 1.49e+03 | 1.41e+03 | 1.56e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 110 | 1.52e+03 | 1.44e+03 | 1.6e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 115 | 1.55e+03 | 1.47e+03 | 1.64e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 120 | 1.58e+03 | 1.49e+03 | 1.67e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 125 | 1.61e+03 | 1.52e+03 | 1.71e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 130 | 1.64e+03 | 1.55e+03 | 1.74e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 135 | 1.68e+03 | 1.58e+03 | 1.78e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 140 | 1.71e+03 | 1.61e+03 | 1.81e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 145 | 1.74e+03 | 1.64e+03 | 1.84e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 15 | 860 | 793 | 923 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 150 | 1.77e+03 | 1.66e+03 | 1.88e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 20 | 897 | 832 | 957 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 25 | 934 | 871 | 992 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 30 | 971 | 911 | 1.03e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 35 | 1.01e+03 | 951 | 1.06e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 40 | 1.04e+03 | 989 | 1.1e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 45 | 1.08e+03 | 1.02e+03 | 1.14e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 5 | 785 | 711 | 852 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 50 | 1.11e+03 | 1.06e+03 | 1.17e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 55 | 1.15e+03 | 1.09e+03 | 1.21e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 60 | 1.18e+03 | 1.13e+03 | 1.24e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 65 | 1.22e+03 | 1.16e+03 | 1.28e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 70 | 1.25e+03 | 1.19e+03 | 1.31e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 75 | 1.29e+03 | 1.22e+03 | 1.35e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 80 | 1.32e+03 | 1.25e+03 | 1.38e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 85 | 1.35e+03 | 1.29e+03 | 1.42e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 90 | 1.39e+03 | 1.32e+03 | 1.45e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, no El Nino | 95 | 1.42e+03 | 1.35e+03 | 1.49e+03 | 400 | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |

**Table A-RC4_mechanisms.**  File `tables/RC4_mechanisms.csv`, 27 rows.

| area | contrast | metric | difference | low | high | ci excludes 0 | future basis |
|---|---|---|---|---|---|---|---|
| North (Mzimba) | now, El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -42.8 | -67.1 | -19.2 | TRUE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0.339 | 0.0347 | 0.629 | TRUE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | now, El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 8.05 | -33.3 | 41.9 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, no El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino vs now, El Nino | yield at zero N (intercept, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino vs now, El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| North (Mzimba) | 2050, El Nino vs now, El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -27.1 | -54.9 | 0.626 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0.321 | -0.00981 | 0.698 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | now, El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 21 | -24.3 | 66.4 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, no El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino vs now, El Nino | yield at zero N (intercept, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino vs now, El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| Central (Lilongwe) | 2050, El Nino vs now, El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -65.6 | -102 | -26.2 | TRUE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0.501 | -0.026 | 1 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | now, El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 9.47 | -57.1 | 72.6 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, no El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino vs now, El Nino | yield at zero N (intercept, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino vs now, El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |
| South (Zomba-Machinga) | 2050, El Nino vs now, El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 0 | 0 | 0 | FALSE | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year at 2017 level |

**Table A-RC5_curves_trend2050.**  File `tables/RC5_curves_trend2050.csv`, 186 rows.

| area | scenario | N | yield | low | high |
|---|---|---|---|---|---|
| North (Mzimba) | trend 2050, El Nino | 0 | -114 | -261 | 27.6 |
| North (Mzimba) | trend 2050, El Nino | 10 | -24.5 | -167 | 118 |
| North (Mzimba) | trend 2050, El Nino | 100 | 730 | 601 | 872 |
| North (Mzimba) | trend 2050, El Nino | 105 | 769 | 638 | 914 |
| North (Mzimba) | trend 2050, El Nino | 110 | 808 | 674 | 954 |
| North (Mzimba) | trend 2050, El Nino | 115 | 847 | 712 | 995 |
| North (Mzimba) | trend 2050, El Nino | 120 | 885 | 747 | 1.03e+03 |
| North (Mzimba) | trend 2050, El Nino | 125 | 923 | 784 | 1.07e+03 |
| North (Mzimba) | trend 2050, El Nino | 130 | 961 | 820 | 1.11e+03 |
| North (Mzimba) | trend 2050, El Nino | 135 | 999 | 855 | 1.15e+03 |
| North (Mzimba) | trend 2050, El Nino | 140 | 1.04e+03 | 890 | 1.19e+03 |
| North (Mzimba) | trend 2050, El Nino | 145 | 1.07e+03 | 925 | 1.23e+03 |
| North (Mzimba) | trend 2050, El Nino | 15 | 19.7 | -119 | 161 |
| North (Mzimba) | trend 2050, El Nino | 150 | 1.11e+03 | 960 | 1.26e+03 |
| North (Mzimba) | trend 2050, El Nino | 20 | 63.6 | -71.1 | 202 |
| North (Mzimba) | trend 2050, El Nino | 25 | 107 | -24 | 243 |
| North (Mzimba) | trend 2050, El Nino | 30 | 151 | 21.3 | 284 |
| North (Mzimba) | trend 2050, El Nino | 35 | 194 | 66.2 | 330 |
| North (Mzimba) | trend 2050, El Nino | 40 | 237 | 111 | 375 |
| North (Mzimba) | trend 2050, El Nino | 45 | 279 | 157 | 420 |
| North (Mzimba) | trend 2050, El Nino | 5 | -68.9 | -215 | 72.8 |
| North (Mzimba) | trend 2050, El Nino | 50 | 322 | 201 | 461 |
| North (Mzimba) | trend 2050, El Nino | 55 | 364 | 246 | 501 |
| North (Mzimba) | trend 2050, El Nino | 60 | 405 | 289 | 543 |
| North (Mzimba) | trend 2050, El Nino | 65 | 447 | 330 | 583 |
| North (Mzimba) | trend 2050, El Nino | 70 | 488 | 372 | 624 |
| North (Mzimba) | trend 2050, El Nino | 75 | 529 | 414 | 663 |
| North (Mzimba) | trend 2050, El Nino | 80 | 570 | 453 | 707 |
| North (Mzimba) | trend 2050, El Nino | 85 | 610 | 490 | 749 |
| North (Mzimba) | trend 2050, El Nino | 90 | 650 | 527 | 788 |
| North (Mzimba) | trend 2050, El Nino | 95 | 690 | 564 | 829 |
| North (Mzimba) | trend 2050, no El Nino | 0 | -70.9 | -219 | 72 |
| North (Mzimba) | trend 2050, no El Nino | 10 | 14.8 | -131 | 156 |
| North (Mzimba) | trend 2050, no El Nino | 100 | 737 | 598 | 886 |
| North (Mzimba) | trend 2050, no El Nino | 105 | 775 | 634 | 926 |
| North (Mzimba) | trend 2050, no El Nino | 110 | 812 | 670 | 966 |
| North (Mzimba) | trend 2050, no El Nino | 115 | 849 | 708 | 1e+03 |
| North (Mzimba) | trend 2050, no El Nino | 120 | 886 | 741 | 1.04e+03 |
| North (Mzimba) | trend 2050, no El Nino | 125 | 922 | 777 | 1.08e+03 |
| North (Mzimba) | trend 2050, no El Nino | 130 | 958 | 812 | 1.12e+03 |
| North (Mzimba) | trend 2050, no El Nino | 135 | 994 | 847 | 1.15e+03 |
| North (Mzimba) | trend 2050, no El Nino | 140 | 1.03e+03 | 881 | 1.19e+03 |
| North (Mzimba) | trend 2050, no El Nino | 145 | 1.07e+03 | 916 | 1.23e+03 |
| North (Mzimba) | trend 2050, no El Nino | 15 | 57.2 | -87.8 | 197 |
| North (Mzimba) | trend 2050, no El Nino | 150 | 1.1e+03 | 950 | 1.27e+03 |
| North (Mzimba) | trend 2050, no El Nino | 20 | 99.4 | -44.5 | 240 |
| North (Mzimba) | trend 2050, no El Nino | 25 | 141 | -1.85 | 283 |
| North (Mzimba) | trend 2050, no El Nino | 30 | 183 | 40.8 | 325 |
| North (Mzimba) | trend 2050, no El Nino | 35 | 224 | 84.4 | 367 |
| North (Mzimba) | trend 2050, no El Nino | 40 | 265 | 130 | 408 |
| North (Mzimba) | trend 2050, no El Nino | 45 | 306 | 175 | 451 |
| North (Mzimba) | trend 2050, no El Nino | 5 | -27.9 | -175 | 115 |
| North (Mzimba) | trend 2050, no El Nino | 50 | 347 | 219 | 492 |
| North (Mzimba) | trend 2050, no El Nino | 55 | 387 | 262 | 530 |
| North (Mzimba) | trend 2050, no El Nino | 60 | 427 | 302 | 571 |
| North (Mzimba) | trend 2050, no El Nino | 65 | 467 | 345 | 612 |
| North (Mzimba) | trend 2050, no El Nino | 70 | 506 | 384 | 654 |
| North (Mzimba) | trend 2050, no El Nino | 75 | 545 | 420 | 691 |
| North (Mzimba) | trend 2050, no El Nino | 80 | 584 | 455 | 730 |
| North (Mzimba) | trend 2050, no El Nino | 85 | 623 | 493 | 770 |
| North (Mzimba) | trend 2050, no El Nino | 90 | 661 | 529 | 807 |
| North (Mzimba) | trend 2050, no El Nino | 95 | 699 | 564 | 846 |
| Central (Lilongwe) | trend 2050, El Nino | 0 | 234 | 122 | 359 |
| Central (Lilongwe) | trend 2050, El Nino | 10 | 373 | 259 | 493 |
| Central (Lilongwe) | trend 2050, El Nino | 100 | 1.57e+03 | 1.45e+03 | 1.7e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 105 | 1.64e+03 | 1.51e+03 | 1.76e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 110 | 1.7e+03 | 1.58e+03 | 1.83e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 115 | 1.76e+03 | 1.64e+03 | 1.89e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 120 | 1.83e+03 | 1.7e+03 | 1.95e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 125 | 1.89e+03 | 1.77e+03 | 2.01e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 130 | 1.95e+03 | 1.83e+03 | 2.08e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 135 | 2.01e+03 | 1.9e+03 | 2.14e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 140 | 2.08e+03 | 1.96e+03 | 2.21e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 145 | 2.14e+03 | 2.01e+03 | 2.27e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 15 | 442 | 327 | 560 |
| Central (Lilongwe) | trend 2050, El Nino | 150 | 2.2e+03 | 2.07e+03 | 2.34e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 20 | 511 | 395 | 630 |
| Central (Lilongwe) | trend 2050, El Nino | 25 | 579 | 462 | 700 |
| Central (Lilongwe) | trend 2050, El Nino | 30 | 647 | 529 | 769 |
| Central (Lilongwe) | trend 2050, El Nino | 35 | 715 | 597 | 836 |
| Central (Lilongwe) | trend 2050, El Nino | 40 | 782 | 666 | 904 |
| Central (Lilongwe) | trend 2050, El Nino | 45 | 850 | 734 | 973 |
| Central (Lilongwe) | trend 2050, El Nino | 5 | 304 | 191 | 427 |
| Central (Lilongwe) | trend 2050, El Nino | 50 | 917 | 801 | 1.04e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 55 | 983 | 869 | 1.11e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 60 | 1.05e+03 | 936 | 1.18e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 65 | 1.12e+03 | 1e+03 | 1.24e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 70 | 1.18e+03 | 1.07e+03 | 1.31e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 75 | 1.25e+03 | 1.13e+03 | 1.38e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 80 | 1.31e+03 | 1.2e+03 | 1.44e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 85 | 1.38e+03 | 1.26e+03 | 1.5e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 90 | 1.44e+03 | 1.32e+03 | 1.57e+03 |
| Central (Lilongwe) | trend 2050, El Nino | 95 | 1.51e+03 | 1.39e+03 | 1.63e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 0 | 259 | 144 | 384 |
| Central (Lilongwe) | trend 2050, no El Nino | 10 | 395 | 281 | 519 |
| Central (Lilongwe) | trend 2050, no El Nino | 100 | 1.56e+03 | 1.45e+03 | 1.69e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 105 | 1.63e+03 | 1.51e+03 | 1.75e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 110 | 1.69e+03 | 1.57e+03 | 1.81e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 115 | 1.75e+03 | 1.63e+03 | 1.88e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 120 | 1.81e+03 | 1.69e+03 | 1.94e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 125 | 1.87e+03 | 1.75e+03 | 2.01e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 130 | 1.93e+03 | 1.82e+03 | 2.07e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 135 | 2e+03 | 1.88e+03 | 2.13e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 140 | 2.06e+03 | 1.93e+03 | 2.19e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 145 | 2.12e+03 | 1.99e+03 | 2.25e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 15 | 462 | 348 | 587 |
| Central (Lilongwe) | trend 2050, no El Nino | 150 | 2.18e+03 | 2.05e+03 | 2.31e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 20 | 529 | 415 | 654 |
| Central (Lilongwe) | trend 2050, no El Nino | 25 | 596 | 483 | 721 |
| Central (Lilongwe) | trend 2050, no El Nino | 30 | 663 | 548 | 789 |
| Central (Lilongwe) | trend 2050, no El Nino | 35 | 729 | 614 | 855 |
| Central (Lilongwe) | trend 2050, no El Nino | 40 | 795 | 679 | 919 |
| Central (Lilongwe) | trend 2050, no El Nino | 45 | 860 | 744 | 985 |
| Central (Lilongwe) | trend 2050, no El Nino | 5 | 327 | 212 | 453 |
| Central (Lilongwe) | trend 2050, no El Nino | 50 | 926 | 809 | 1.05e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 55 | 991 | 874 | 1.12e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 60 | 1.06e+03 | 938 | 1.18e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 65 | 1.12e+03 | 1e+03 | 1.24e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 70 | 1.18e+03 | 1.07e+03 | 1.31e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 75 | 1.25e+03 | 1.13e+03 | 1.37e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 80 | 1.31e+03 | 1.19e+03 | 1.43e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 85 | 1.38e+03 | 1.26e+03 | 1.5e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 90 | 1.44e+03 | 1.32e+03 | 1.56e+03 |
| Central (Lilongwe) | trend 2050, no El Nino | 95 | 1.5e+03 | 1.39e+03 | 1.62e+03 |
| South (Zomba-Machinga) | trend 2050, El Nino | 0 | -214 | -350 | -80.9 |
| South (Zomba-Machinga) | trend 2050, El Nino | 10 | -133 | -272 | 3.32 |
| South (Zomba-Machinga) | trend 2050, El Nino | 100 | 541 | 388 | 701 |
| South (Zomba-Machinga) | trend 2050, El Nino | 105 | 576 | 423 | 739 |
| South (Zomba-Machinga) | trend 2050, El Nino | 110 | 610 | 456 | 776 |
| South (Zomba-Machinga) | trend 2050, El Nino | 115 | 644 | 489 | 814 |
| South (Zomba-Machinga) | trend 2050, El Nino | 120 | 678 | 521 | 850 |
| South (Zomba-Machinga) | trend 2050, El Nino | 125 | 712 | 553 | 887 |
| South (Zomba-Machinga) | trend 2050, El Nino | 130 | 746 | 586 | 923 |
| South (Zomba-Machinga) | trend 2050, El Nino | 135 | 779 | 617 | 958 |
| South (Zomba-Machinga) | trend 2050, El Nino | 140 | 812 | 649 | 993 |
| South (Zomba-Machinga) | trend 2050, El Nino | 145 | 844 | 681 | 1.03e+03 |
| South (Zomba-Machinga) | trend 2050, El Nino | 15 | -93.5 | -232 | 41.1 |
| South (Zomba-Machinga) | trend 2050, El Nino | 150 | 877 | 713 | 1.06e+03 |
| South (Zomba-Machinga) | trend 2050, El Nino | 20 | -53.9 | -193 | 78.4 |
| South (Zomba-Machinga) | trend 2050, El Nino | 25 | -14.7 | -155 | 116 |
| South (Zomba-Machinga) | trend 2050, El Nino | 30 | 24.3 | -116 | 155 |
| South (Zomba-Machinga) | trend 2050, El Nino | 35 | 62.9 | -77.8 | 195 |
| South (Zomba-Machinga) | trend 2050, El Nino | 40 | 101 | -40.9 | 236 |
| South (Zomba-Machinga) | trend 2050, El Nino | 45 | 139 | -3.18 | 276 |
| South (Zomba-Machinga) | trend 2050, El Nino | 5 | -173 | -313 | -38.3 |
| South (Zomba-Machinga) | trend 2050, El Nino | 50 | 177 | 33.7 | 313 |
| South (Zomba-Machinga) | trend 2050, El Nino | 55 | 215 | 67.9 | 350 |
| South (Zomba-Machinga) | trend 2050, El Nino | 60 | 252 | 103 | 388 |
| South (Zomba-Machinga) | trend 2050, El Nino | 65 | 289 | 138 | 429 |
| South (Zomba-Machinga) | trend 2050, El Nino | 70 | 326 | 175 | 469 |
| South (Zomba-Machinga) | trend 2050, El Nino | 75 | 363 | 211 | 509 |
| South (Zomba-Machinga) | trend 2050, El Nino | 80 | 399 | 247 | 548 |
| South (Zomba-Machinga) | trend 2050, El Nino | 85 | 435 | 283 | 588 |
| South (Zomba-Machinga) | trend 2050, El Nino | 90 | 470 | 318 | 625 |
| South (Zomba-Machinga) | trend 2050, El Nino | 95 | 506 | 353 | 663 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 0 | -148 | -298 | -11.4 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 10 | -72.5 | -226 | 63.3 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 100 | 558 | 399 | 737 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 105 | 590 | 432 | 773 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 110 | 622 | 465 | 808 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 115 | 654 | 498 | 842 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 120 | 686 | 527 | 876 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 125 | 717 | 556 | 910 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 130 | 748 | 584 | 943 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 135 | 779 | 611 | 976 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 140 | 809 | 638 | 1.01e+03 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 145 | 839 | 665 | 1.04e+03 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 15 | -35.1 | -186 | 103 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 150 | 869 | 691 | 1.07e+03 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 20 | 1.94 | -148 | 141 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 25 | 38.7 | -110 | 180 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 30 | 75.3 | -73.1 | 219 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 35 | 111 | -37.5 | 257 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 40 | 147 | -3.48 | 295 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 45 | 183 | 30.3 | 331 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 5 | -110 | -262 | 26.4 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 50 | 219 | 62.8 | 367 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 55 | 254 | 96.3 | 405 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 60 | 289 | 130 | 443 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 65 | 323 | 163 | 479 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 70 | 358 | 196 | 512 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 75 | 392 | 230 | 550 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 80 | 425 | 263 | 590 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 85 | 459 | 297 | 627 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 90 | 492 | 331 | 664 |
| South (Zomba-Machinga) | trend 2050, no El Nino | 95 | 525 | 365 | 701 |

**Table A-S_climate_by_round.**  File `tables/S_climate_by_round.csv`, 5 rows.

| wave | plots | pct EA | pct district mean | pct centroid | pct none | pct season imputed | spi JF | spi JFM | spi DJFMA | spei JF | spei JFM | spei DJFMA | anom JF | anom JFM | anom DJFMA | rain mm JF | rain mm JFM | rain mm DJFMA | gdd | pct gdd missing |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2010 | 3990 | 86 | 14 | 0 | 0 | 1.85 | 0.52 | 0.48 | 0.39 | 0.47 | 0.5 | 0.42 | 0.45 | 0.51 | 0.5 | 511 | 690 | 946 | 1.99e+03 | 0 |
| 2013 | 2008 | 83.9 | 16.1 | 0 | 0 | 0.55 | -0.2 | -0.39 | -0.02 | -0.13 | -0.31 | 0.06 | -0.2 | -0.54 | -0.09 | 439 | 571 | 866 | 1.86e+03 | 0 |
| 2016 | 2968 | 90.6 | 9.43 | 0 | 0 | 0.03 | -0.7 | -0.65 | -0.66 | -0.75 | -0.73 | -0.78 | -0.66 | -0.86 | -1.04 | 401 | 546 | 775 | 1.88e+03 | 0 |
| 2019 | 2100 | 92.6 | 7.43 | 0 | 0 | 0 | 0.42 | 1.01 | 1.46 | 0.54 | 0.94 | 1.41 | 0.43 | 1.46 | 2.48 | 513 | 788 | 1.15e+03 | 1.89e+03 | 0 |
| 2024 | 4119 | 0 | 100 | 0 | 0 | 0 | -0.3 | -0.4 | -0.39 | -0.28 | -0.35 | -0.39 | -0.34 | -0.56 | -0.67 | 432 | 583 | 829 | 1.91e+03 | 0 |

**Table A-S_climate_index_selection.**  File `tables/S_climate_index_selection.csv`, 18 rows.

| outcome | index | rmse | rmse no climate | gain pct | family | window | win len | plots | tied | selected |
|---|---|---|---|---|---|---|---|---|---|---|
| log_pfp | spei_JFM | 0.948 | 0.95 | 0.193 | spei | JFM | 3 | 15185 | TRUE | TRUE |
| log_pfp | spei_DJFMA | 0.95 | 0.95 | -0.0605 | spei | DJFMA | 5 | 15185 | TRUE | FALSE |
| log_pfp | spei_JF | 0.952 | 0.95 | -0.179 | spei | JF | 2 | 15185 | FALSE | FALSE |
| log_pfp | anom_JFM | 0.952 | 0.95 | -0.274 | anom | JFM | 3 | 15185 | FALSE | FALSE |
| log_pfp | spi_JFM | 0.953 | 0.95 | -0.288 | spi | JFM | 3 | 15185 | TRUE | FALSE |
| log_pfp | anom_JF | 0.955 | 0.95 | -0.525 | anom | JF | 2 | 15185 | FALSE | FALSE |
| log_pfp | spi_JF | 0.955 | 0.95 | -0.543 | spi | JF | 2 | 15185 | FALSE | FALSE |
| log_pfp | spi_DJFMA | 0.957 | 0.95 | -0.748 | spi | DJFMA | 5 | 15185 | TRUE | FALSE |
| log_pfp | anom_DJFMA | 0.959 | 0.95 | -0.941 | anom | DJFMA | 5 | 15185 | FALSE | FALSE |
| log_yield | spei_DJFMA | 0.937 | 0.942 | 0.522 | spei | DJFMA | 5 | 15185 | TRUE | FALSE |
| log_yield | spei_JFM | 0.938 | 0.942 | 0.468 | spei | JFM | 3 | 15185 | TRUE | TRUE |
| log_yield | spi_JFM | 0.941 | 0.942 | 0.113 | spi | JFM | 3 | 15185 | TRUE | FALSE |
| log_yield | spi_DJFMA | 0.941 | 0.942 | 0.0928 | spi | DJFMA | 5 | 15185 | TRUE | FALSE |
| log_yield | spei_JF | 0.943 | 0.942 | -0.091 | spei | JF | 2 | 15185 | FALSE | FALSE |
| log_yield | anom_JFM | 0.943 | 0.942 | -0.11 | anom | JFM | 3 | 15185 | FALSE | FALSE |
| log_yield | anom_DJFMA | 0.944 | 0.942 | -0.219 | anom | DJFMA | 5 | 15185 | FALSE | FALSE |
| log_yield | anom_JF | 0.947 | 0.942 | -0.48 | anom | JF | 2 | 15185 | FALSE | FALSE |
| log_yield | spi_JF | 0.947 | 0.942 | -0.516 | spi | JF | 2 | 15185 | FALSE | FALSE |

**Table A-S_covariates_by_round.**  File `tables/S_covariates_by_round.csv`, 5 rows.

| wave | n plots | pct matched | pct season is round | pct season round minus1 | pct season other | pct season unknown | pct OM used | pct improved | pct half month known | median plant doy from 1Oct | median duration days | pct duration known | pct cover left | pct cultivated prev | pct burned | pct residue removed | pct conservation tillage |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2010 | 3990 | 100 | 83.9 | 15.3 | 0.8 | 1.9 | 11.4 | 53.6 | 0 | 75 | 151 | 97.4 | NA | NA | NA | NA | NA |
| 2013 | 2008 | 100 | 96.7 | 1.2 | 2.1 | 0.5 | 13.7 | 50 | 88.2 | 68 | 158 | 98.1 | 10.7 | 80.7 | 17.3 | 0 | 0.5 |
| 2016 | 2968 | 100 | 62.8 | 35.9 | 1.3 | 0 | 19.3 | 49.7 | 91.4 | 68 | 144 | 99.1 | 8.1 | 81.1 | NA | NA | 1.7 |
| 2019 | 2100 | 100 | 71.8 | 26 | 2.2 | 0 | 20.7 | 55.4 | 92.4 | 68 | 158 | 99.3 | 10.1 | 82.7 | 18 | 17 | 3 |
| 2024 | 4119 | 100 | 90.9 | 4.6 | 4.5 | 0 | 30.6 | 56.2 | 94.1 | 68 | 158 | 93.5 | 3.7 | 80.3 | 13.4 | 20.6 | 1.2 |

**Table A-S_gam_spatial.**  File `tables/S_gam_spatial.csv`, 7 rows.

| term | estimate or edf | se or refdf | p | dev expl | n |
|---|---|---|---|---|---|
| (Intercept) | 3.03 | 0.0242 | 0 | 0.237 | 10129 |
| wave_f2013 | -0.0568 | 0.0413 | 0.169 | 0.237 | 10129 |
| wave_f2016 | -0.15 | 0.0325 | 3.98e-06 | 0.237 | 10129 |
| wave_f2019 | -0.00447 | 0.0348 | 0.898 | 0.237 | 10129 |
| wave_f2024 | -0.18 | 0.0321 | 1.89e-08 | 0.237 | 10129 |
| s(lon,lat) | 28.1 | 32.6 | 0 | 0.237 | 10129 |
| s(ea_f) | 998 | 2083 | 0.946 | 0.237 | 10129 |

**Table A-S_heaping.**  File `tables/S_heaping.csv`, 10 rows.

| source | plots | pct N multiple 11.5kg | pct harvest multiple 50kg | pct pfp on top5 values | top values |
|---|---|---|---|---|---|
| LSMS_1003_2010-2011 | 3284 | 71.8 | 59.2 | 19.8 | 44.48; 17.39; 21.74; 8.7; 13.04 |
| LSMS_2936_2016-2017 | 2115 | 56.1 | 71.6 | 22.8 | 21.74; 14.49; 8.7; 17.39; 13.04 |
| LSMS_3818_2019-2020 | 1507 | 52 | 79 | 23.4 | 21.74; 14.49; 43.48; 17.39; 8.7 |
| LSMS_8507_2024-2025 | 3341 | 51.2 | 73.1 | 20.9 | 21.74; 14.49; 43.48; 17.39; 28.99 |
| LSMS_2248_2013 | 1375 | 62.2 | 62.8 | 20.4 | 21.74; 8.7; 17.39; 13.04; 14.49 |
| IHPS_2010 | 706 | 64.2 | 63.5 | 17.4 | 21.74; 10.87; 8.7; 13.04; 26.09 |
| IHPS_2013 | 633 | 61.5 | 62.2 | 23.1 | 21.74; 44.48; 8.7; 17.39; 88.96 |
| IHPS_2016 | 853 | 52.8 | 69.6 | 18.9 | 8.7; 21.74; 14.49; 17.39; 13.04 |
| IHPS_2019 | 593 | 49.6 | 78.6 | 22.4 | 21.74; 13.04; 14.49; 8.7; 17.39 |
| IHPS_2024 | 778 | 49.2 | 81.2 | 23.1 | 21.74; 14.49; 8.7; 17.39; 43.48 |

**Table A-S_rain2050_by_round.**  File `tables/S_rain2050_by_round.csv`, 5 rows.

| wave | plots | rain JFM | dekcv JFM | rain JFM 2050 | dekcv JFM 2050 | pct change rain | factor op |
|---|---|---|---|---|---|---|---|
| 2010 | 3990 | 686 | 0.502 | 686 | 0.502 | 0 | none (placeholder: current rainfall) |
| 2013 | 2008 | 568 | 0.548 | 568 | 0.548 | 0 | none (placeholder: current rainfall) |
| 2016 | 2968 | 545 | 0.412 | 545 | 0.412 | 0 | none (placeholder: current rainfall) |
| 2019 | 2100 | 784 | 0.492 | 784 | 0.492 | 0 | none (placeholder: current rainfall) |
| 2024 | 4119 | 579 | 0.545 | 579 | 0.545 | 0 | none (placeholder: current rainfall) |

**Table A-S_shelling_sensitivity.**  File `tables/S_shelling_sensitivity.csv`, 108 rows.

| shelling ratio | sample | design | weighted | plots | estimate | ci low | ci high | unshelled share | pct per decade | pct low | pct high | verdict | main ratio |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.45 | all L4 plots | cross-sections | TRUE | 11637 | -0.0557 | -0.114 | 0.00239 | 0.182 | -5.41 | -10.7 | 0.24 | no trend | FALSE |
| 0.45 | all L4 plots | cross-sections | FALSE | 11637 | -0.0482 | -0.0932 | -0.00313 | 0.182 | -4.7 | -8.9 | -0.313 | decline | FALSE |
| 0.45 | all L4 plots | IHPS panel, household FE | TRUE | 2996 | 0.0202 | -0.103 | 0.143 | 0.195 | 2.04 | -9.76 | 15.4 | no trend | FALSE |
| 0.45 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9915 | 0.0522 | -0.00824 | 0.113 | 0.04 | 5.36 | -0.821 | 11.9 | no trend | FALSE |
| 0.45 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9915 | 0.0465 | 1.01e-05 | 0.0931 | 0.04 | 4.76 | 0.00101 | 9.75 | increase | FALSE |
| 0.45 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2419 | 0.108 | -0.0473 | 0.262 | 0.0436 | 11.4 | -4.62 | 30 | no trend | FALSE |
| 0.45 | all unshelled harvests dropped | cross-sections | TRUE | 9518 | 0.0678 | 0.00734 | 0.128 | 0 | 7.02 | 0.737 | 13.7 | increase | FALSE |
| 0.45 | all unshelled harvests dropped | cross-sections | FALSE | 9518 | 0.0625 | 0.0166 | 0.108 | 0 | 6.44 | 1.68 | 11.4 | increase | FALSE |
| 0.45 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2290 | 0.117 | -0.0478 | 0.283 | 0 | 12.5 | -4.66 | 32.7 | no trend | FALSE |
| 0.5 | all L4 plots | cross-sections | TRUE | 11638 | -0.0789 | -0.138 | -0.0202 | 0.182 | -7.59 | -12.9 | -2 | decline | FALSE |
| 0.5 | all L4 plots | cross-sections | FALSE | 11638 | -0.0666 | -0.112 | -0.0208 | 0.182 | -6.44 | -10.6 | -2.06 | decline | FALSE |
| 0.5 | all L4 plots | IHPS panel, household FE | TRUE | 2994 | -0.00364 | -0.127 | 0.12 | 0.195 | -0.363 | -12 | 12.8 | no trend | FALSE |
| 0.5 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9916 | 0.0514 | -0.00892 | 0.112 | 0.04 | 5.27 | -0.888 | 11.8 | no trend | FALSE |
| 0.5 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9916 | 0.0462 | -0.000178 | 0.0926 | 0.04 | 4.73 | -0.0178 | 9.7 | no trend | FALSE |
| 0.5 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2418 | 0.102 | -0.0528 | 0.256 | 0.0436 | 10.7 | -5.15 | 29.2 | no trend | FALSE |
| 0.5 | all unshelled harvests dropped | cross-sections | TRUE | 9519 | 0.0678 | 0.00734 | 0.128 | 0 | 7.02 | 0.737 | 13.7 | increase | FALSE |
| 0.5 | all unshelled harvests dropped | cross-sections | FALSE | 9519 | 0.0624 | 0.0166 | 0.108 | 0 | 6.44 | 1.67 | 11.4 | increase | FALSE |
| 0.5 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |
| 0.55 | all L4 plots | cross-sections | TRUE | 11634 | -0.0999 | -0.159 | -0.0405 | 0.182 | -9.51 | -14.7 | -3.97 | decline | FALSE |
| 0.55 | all L4 plots | cross-sections | FALSE | 11634 | -0.0825 | -0.129 | -0.0361 | 0.182 | -7.92 | -12.1 | -3.54 | decline | FALSE |
| 0.55 | all L4 plots | IHPS panel, household FE | TRUE | 2994 | -0.0233 | -0.148 | 0.102 | 0.195 | -2.3 | -13.8 | 10.7 | no trend | FALSE |
| 0.55 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9914 | 0.05 | -0.0102 | 0.11 | 0.04 | 5.13 | -1.01 | 11.7 | no trend | FALSE |
| 0.55 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9914 | 0.0456 | -0.000657 | 0.092 | 0.04 | 4.67 | -0.0656 | 9.63 | no trend | FALSE |
| 0.55 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2418 | 0.0973 | -0.057 | 0.252 | 0.0436 | 10.2 | -5.54 | 28.6 | no trend | FALSE |
| 0.55 | all unshelled harvests dropped | cross-sections | TRUE | 9517 | 0.0671 | 0.0067 | 0.128 | 0 | 6.94 | 0.672 | 13.6 | increase | FALSE |
| 0.55 | all unshelled harvests dropped | cross-sections | FALSE | 9517 | 0.0621 | 0.0163 | 0.108 | 0 | 6.41 | 1.65 | 11.4 | increase | FALSE |
| 0.55 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |
| 0.6 | all L4 plots | cross-sections | TRUE | 11629 | -0.118 | -0.179 | -0.0579 | 0.182 | -11.1 | -16.3 | -5.62 | decline | FALSE |
| 0.6 | all L4 plots | cross-sections | FALSE | 11629 | -0.097 | -0.144 | -0.0498 | 0.182 | -9.24 | -13.4 | -4.85 | decline | FALSE |
| 0.6 | all L4 plots | IHPS panel, household FE | TRUE | 2995 | -0.0414 | -0.168 | 0.0848 | 0.196 | -4.06 | -15.4 | 8.85 | no trend | FALSE |
| 0.6 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9911 | 0.0492 | -0.011 | 0.109 | 0.0401 | 5.04 | -1.09 | 11.6 | no trend | FALSE |
| 0.6 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9911 | 0.0453 | -0.000967 | 0.0915 | 0.0401 | 4.63 | -0.0967 | 9.58 | no trend | FALSE |
| 0.6 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2418 | 0.0933 | -0.0609 | 0.248 | 0.0436 | 9.78 | -5.91 | 28.1 | no trend | FALSE |
| 0.6 | all unshelled harvests dropped | cross-sections | TRUE | 9514 | 0.0669 | 0.00652 | 0.127 | 0 | 6.92 | 0.654 | 13.6 | increase | FALSE |
| 0.6 | all unshelled harvests dropped | cross-sections | FALSE | 9514 | 0.062 | 0.0162 | 0.108 | 0 | 6.4 | 1.63 | 11.4 | increase | FALSE |
| 0.6 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |
| 0.65 | all L4 plots | cross-sections | TRUE | 11629 | -0.138 | -0.199 | -0.0766 | 0.182 | -12.9 | -18.1 | -7.37 | decline | FALSE |
| 0.65 | all L4 plots | cross-sections | FALSE | 11629 | -0.112 | -0.16 | -0.0637 | 0.182 | -10.6 | -14.8 | -6.17 | decline | FALSE |
| 0.65 | all L4 plots | IHPS panel, household FE | TRUE | 2995 | -0.058 | -0.185 | 0.0696 | 0.195 | -5.63 | -16.9 | 7.2 | no trend | FALSE |
| 0.65 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9913 | 0.0464 | -0.0138 | 0.107 | 0.04 | 4.75 | -1.37 | 11.3 | no trend | FALSE |
| 0.65 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9913 | 0.044 | -0.00232 | 0.0903 | 0.04 | 4.49 | -0.231 | 9.45 | no trend | FALSE |
| 0.65 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2418 | 0.0896 | -0.0646 | 0.244 | 0.0433 | 9.38 | -6.25 | 27.6 | no trend | FALSE |
| 0.65 | all unshelled harvests dropped | cross-sections | TRUE | 9516 | 0.0668 | 0.00636 | 0.127 | 0 | 6.9 | 0.638 | 13.6 | increase | FALSE |
| 0.65 | all unshelled harvests dropped | cross-sections | FALSE | 9516 | 0.0615 | 0.0157 | 0.107 | 0 | 6.35 | 1.59 | 11.3 | increase | FALSE |
| 0.65 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |
| 0.7 | all L4 plots | cross-sections | TRUE | 11627 | -0.154 | -0.216 | -0.0916 | 0.182 | -14.3 | -19.4 | -8.75 | decline | FALSE |
| 0.7 | all L4 plots | cross-sections | FALSE | 11627 | -0.124 | -0.173 | -0.0755 | 0.182 | -11.7 | -15.9 | -7.27 | decline | FALSE |
| 0.7 | all L4 plots | IHPS panel, household FE | TRUE | 2988 | -0.0814 | -0.208 | 0.0455 | 0.194 | -7.81 | -18.8 | 4.66 | no trend | FALSE |
| 0.7 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9913 | 0.0458 | -0.0144 | 0.106 | 0.04 | 4.69 | -1.43 | 11.2 | no trend | FALSE |
| 0.7 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9913 | 0.0437 | -0.00256 | 0.09 | 0.04 | 4.47 | -0.256 | 9.42 | no trend | FALSE |
| 0.7 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2416 | 0.0872 | -0.067 | 0.241 | 0.043 | 9.11 | -6.48 | 27.3 | no trend | FALSE |
| 0.7 | all unshelled harvests dropped | cross-sections | TRUE | 9516 | 0.0668 | 0.00636 | 0.127 | 0 | 6.9 | 0.638 | 13.6 | increase | FALSE |
| 0.7 | all unshelled harvests dropped | cross-sections | FALSE | 9516 | 0.0615 | 0.0157 | 0.107 | 0 | 6.35 | 1.59 | 11.3 | increase | FALSE |
| 0.7 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |
| 0.75 | all L4 plots | cross-sections | TRUE | 11622 | -0.169 | -0.232 | -0.106 | 0.181 | -15.5 | -20.7 | -10 | decline | TRUE |
| 0.75 | all L4 plots | cross-sections | FALSE | 11622 | -0.137 | -0.186 | -0.0869 | 0.181 | -12.8 | -17 | -8.32 | decline | TRUE |
| 0.75 | all L4 plots | IHPS panel, household FE | TRUE | 2987 | -0.0949 | -0.223 | 0.0331 | 0.194 | -9.06 | -20 | 3.36 | no trend | TRUE |
| 0.75 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9912 | 0.0445 | -0.0157 | 0.105 | 0.04 | 4.55 | -1.56 | 11 | no trend | TRUE |
| 0.75 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9912 | 0.0427 | -0.00353 | 0.089 | 0.04 | 4.36 | -0.353 | 9.3 | no trend | TRUE |
| 0.75 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2416 | 0.0841 | -0.0701 | 0.238 | 0.043 | 8.77 | -6.77 | 26.9 | no trend | TRUE |
| 0.75 | all unshelled harvests dropped | cross-sections | TRUE | 9516 | 0.0657 | 0.00533 | 0.126 | 0 | 6.79 | 0.534 | 13.4 | increase | TRUE |
| 0.75 | all unshelled harvests dropped | cross-sections | FALSE | 9516 | 0.0605 | 0.0147 | 0.106 | 0 | 6.24 | 1.48 | 11.2 | increase | TRUE |
| 0.75 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | TRUE |
| 0.8 | all L4 plots | cross-sections | TRUE | 11619 | -0.183 | -0.247 | -0.119 | 0.181 | -16.8 | -21.9 | -11.2 | decline | FALSE |
| 0.8 | all L4 plots | cross-sections | FALSE | 11619 | -0.148 | -0.198 | -0.0971 | 0.181 | -13.7 | -18 | -9.25 | decline | FALSE |
| 0.8 | all L4 plots | IHPS panel, household FE | TRUE | 2987 | -0.109 | -0.238 | 0.0207 | 0.194 | -10.3 | -21.2 | 2.09 | no trend | FALSE |
| 0.8 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9911 | 0.0433 | -0.017 | 0.104 | 0.04 | 4.42 | -1.68 | 10.9 | no trend | FALSE |
| 0.8 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9911 | 0.0423 | -0.00391 | 0.0886 | 0.04 | 4.33 | -0.391 | 9.27 | no trend | FALSE |
| 0.8 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2416 | 0.0812 | -0.0731 | 0.235 | 0.043 | 8.45 | -7.05 | 26.5 | no trend | FALSE |
| 0.8 | all unshelled harvests dropped | cross-sections | TRUE | 9515 | 0.065 | 0.00455 | 0.125 | 0 | 6.71 | 0.456 | 13.4 | increase | FALSE |
| 0.8 | all unshelled harvests dropped | cross-sections | FALSE | 9515 | 0.0604 | 0.0146 | 0.106 | 0 | 6.22 | 1.47 | 11.2 | increase | FALSE |
| 0.8 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |
| 0.85 | all L4 plots | cross-sections | TRUE | 11618 | -0.197 | -0.262 | -0.132 | 0.181 | -17.9 | -23 | -12.3 | decline | FALSE |
| 0.85 | all L4 plots | cross-sections | FALSE | 11618 | -0.158 | -0.209 | -0.107 | 0.181 | -14.6 | -18.9 | -10.1 | decline | FALSE |
| 0.85 | all L4 plots | IHPS panel, household FE | TRUE | 2986 | -0.117 | -0.246 | 0.0124 | 0.194 | -11 | -21.8 | 1.25 | no trend | FALSE |
| 0.85 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9912 | 0.0431 | -0.0173 | 0.103 | 0.0401 | 4.4 | -1.71 | 10.9 | no trend | FALSE |
| 0.85 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9912 | 0.0425 | -0.00376 | 0.0888 | 0.0401 | 4.34 | -0.375 | 9.29 | no trend | FALSE |
| 0.85 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2416 | 0.0784 | -0.076 | 0.233 | 0.043 | 8.16 | -7.31 | 26.2 | no trend | FALSE |
| 0.85 | all unshelled harvests dropped | cross-sections | TRUE | 9515 | 0.0651 | 0.00472 | 0.126 | 0 | 6.73 | 0.473 | 13.4 | increase | FALSE |
| 0.85 | all unshelled harvests dropped | cross-sections | FALSE | 9515 | 0.0607 | 0.0149 | 0.107 | 0 | 6.26 | 1.5 | 11.2 | increase | FALSE |
| 0.85 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |
| 0.9 | all L4 plots | cross-sections | TRUE | 11613 | -0.209 | -0.275 | -0.143 | 0.181 | -18.9 | -24.1 | -13.4 | decline | FALSE |
| 0.9 | all L4 plots | cross-sections | FALSE | 11613 | -0.167 | -0.219 | -0.115 | 0.181 | -15.4 | -19.7 | -10.9 | decline | FALSE |
| 0.9 | all L4 plots | IHPS panel, household FE | TRUE | 2985 | -0.128 | -0.258 | 0.00286 | 0.193 | -12 | -22.7 | 0.286 | no trend | FALSE |
| 0.9 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9912 | 0.0426 | -0.0178 | 0.103 | 0.0401 | 4.35 | -1.76 | 10.8 | no trend | FALSE |
| 0.9 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9912 | 0.0423 | -0.00398 | 0.0887 | 0.0401 | 4.33 | -0.397 | 9.27 | no trend | FALSE |
| 0.9 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2416 | 0.0758 | -0.0786 | 0.23 | 0.043 | 7.88 | -7.56 | 25.9 | no trend | FALSE |
| 0.9 | all unshelled harvests dropped | cross-sections | TRUE | 9515 | 0.0651 | 0.00472 | 0.126 | 0 | 6.73 | 0.473 | 13.4 | increase | FALSE |
| 0.9 | all unshelled harvests dropped | cross-sections | FALSE | 9515 | 0.0607 | 0.0149 | 0.107 | 0 | 6.26 | 1.5 | 11.2 | increase | FALSE |
| 0.9 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |
| 0.95 | all L4 plots | cross-sections | TRUE | 11608 | -0.221 | -0.288 | -0.154 | 0.18 | -19.9 | -25 | -14.3 | decline | FALSE |
| 0.95 | all L4 plots | cross-sections | FALSE | 11608 | -0.177 | -0.23 | -0.124 | 0.18 | -16.2 | -20.5 | -11.7 | decline | FALSE |
| 0.95 | all L4 plots | IHPS panel, household FE | TRUE | 2985 | -0.139 | -0.271 | -0.00727 | 0.193 | -13 | -23.7 | -0.724 | decline | FALSE |
| 0.95 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9911 | 0.0421 | -0.0183 | 0.103 | 0.0401 | 4.3 | -1.81 | 10.8 | no trend | FALSE |
| 0.95 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9911 | 0.0421 | -0.00427 | 0.0885 | 0.0401 | 4.3 | -0.426 | 9.25 | no trend | FALSE |
| 0.95 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2416 | 0.0733 | -0.0812 | 0.228 | 0.043 | 7.61 | -7.8 | 25.6 | no trend | FALSE |
| 0.95 | all unshelled harvests dropped | cross-sections | TRUE | 9514 | 0.0651 | 0.00468 | 0.126 | 0 | 6.73 | 0.469 | 13.4 | increase | FALSE |
| 0.95 | all unshelled harvests dropped | cross-sections | FALSE | 9514 | 0.0606 | 0.0148 | 0.106 | 0 | 6.25 | 1.5 | 11.2 | increase | FALSE |
| 0.95 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |
| 1 | all L4 plots | cross-sections | TRUE | 11603 | -0.233 | -0.3 | -0.165 | 0.18 | -20.8 | -26 | -15.2 | decline | FALSE |
| 1 | all L4 plots | cross-sections | FALSE | 11603 | -0.186 | -0.24 | -0.133 | 0.18 | -17 | -21.3 | -12.4 | decline | FALSE |
| 1 | all L4 plots | IHPS panel, household FE | TRUE | 2984 | -0.149 | -0.282 | -0.016 | 0.193 | -13.8 | -24.6 | -1.59 | decline | FALSE |
| 1 | unshelled ox-cart harvests dropped | cross-sections | TRUE | 9909 | 0.041 | -0.0195 | 0.102 | 0.0401 | 4.19 | -1.93 | 10.7 | no trend | FALSE |
| 1 | unshelled ox-cart harvests dropped | cross-sections | FALSE | 9909 | 0.0416 | -0.00478 | 0.088 | 0.0401 | 4.25 | -0.477 | 9.2 | no trend | FALSE |
| 1 | unshelled ox-cart harvests dropped | IHPS panel, household FE | TRUE | 2416 | 0.071 | -0.0837 | 0.226 | 0.043 | 7.36 | -8.03 | 25.3 | no trend | FALSE |
| 1 | all unshelled harvests dropped | cross-sections | TRUE | 9512 | 0.0643 | 0.00397 | 0.125 | 0 | 6.65 | 0.398 | 13.3 | increase | FALSE |
| 1 | all unshelled harvests dropped | cross-sections | FALSE | 9512 | 0.0603 | 0.0145 | 0.106 | 0 | 6.22 | 1.46 | 11.2 | increase | FALSE |
| 1 | all unshelled harvests dropped | IHPS panel, household FE | TRUE | 2289 | 0.116 | -0.0489 | 0.281 | 0 | 12.3 | -4.77 | 32.5 | no trend | FALSE |

**Table A-S_unshelled_implied_ratio.**  File `tables/S_unshelled_implied_ratio.csv`, 5 rows.

| unshelled unit | unshelled plots | plots | extra factor | extra low | extra high | implied grain per wb cob | implied low | implied high |
|---|---|---|---|---|---|---|---|---|
| all units | 2797 | 14683 | 0.612 | 0.575 | 0.651 | 0.459 | 0.431 | 0.488 |
| ox-cart | 2272 | 14152 | 0.459 | 0.435 | 0.485 | 0.345 | 0.327 | 0.364 |
| 50 kg bag | 448 | 12292 | 1.21 | 1.1 | 1.32 | 0.907 | 0.828 | 0.993 |
| kilogram | 37 | 11878 | 5.92 | 2.86 | 12.3 | 4.44 | 2.14 | 9.2 |
| other unit | 40 | 11881 | 2.18 | 1.48 | 3.2 | 1.63 | 1.11 | 2.4 |

**Table A-S_wb_maize_factors.**  File `tables/S_wb_maize_factors.csv`, 6 rows.

| unit name | kg median shelled | kg min shelled | kg max shelled | n region variety shelled | kg median unshelled | kg min unshelled | kg max unshelled | n region variety unshelled | unshelled over shelled | grain from unshelled main | source |
|---|---|---|---|---|---|---|---|---|---|---|---|
| OX-CART | 468 | 468 | 468 | 12 | 388 | 388 | 682 | 12 | 0.83 | 291 | World Bank LSMS, Malawi IHPS 2010-2019 v07, file ihs_seasonalcropconversion_factor_2020.dta, variable 'conversion' (KG-Equivalent Weight For Region-Crop-Unit-Condition Combo); medians over IHS regions and maize types |
| PAIL (MEDIUM) | 8.94 | 8.05 | 10 | 12 | NA | NA | NA | NA | NA | NA | World Bank LSMS, Malawi IHPS 2010-2019 v07, file ihs_seasonalcropconversion_factor_2020.dta, variable 'conversion' (KG-Equivalent Weight For Region-Crop-Unit-Condition Combo); medians over IHS regions and maize types |
| 50 KG BAG | 51 | 50 | 51.6 | 12 | 44.3 | 44.2 | 46.1 | 12 | 0.87 | 33.2 | World Bank LSMS, Malawi IHPS 2010-2019 v07, file ihs_seasonalcropconversion_factor_2020.dta, variable 'conversion' (KG-Equivalent Weight For Region-Crop-Unit-Condition Combo); medians over IHS regions and maize types |
| 90 KG BAG | 96 | 95.9 | 99.9 | 12 | 79.7 | 79.6 | 82.9 | 12 | 0.83 | 59.8 | World Bank LSMS, Malawi IHPS 2010-2019 v07, file ihs_seasonalcropconversion_factor_2020.dta, variable 'conversion' (KG-Equivalent Weight For Region-Crop-Unit-Condition Combo); medians over IHS regions and maize types |
| PAIL (SMALL) | 5.25 | 4.44 | 5.29 | 12 | 3.83 | 3.83 | 3.83 | 4 | 0.73 | 2.9 | World Bank LSMS, Malawi IHPS 2010-2019 v07, file ihs_seasonalcropconversion_factor_2020.dta, variable 'conversion' (KG-Equivalent Weight For Region-Crop-Unit-Condition Combo); medians over IHS regions and maize types |
| PAIL (LARGE) | 18 | 16.7 | 18.7 | 12 | 14.7 | 14.4 | 15 | 12 | 0.82 | 11 | World Bank LSMS, Malawi IHPS 2010-2019 v07, file ihs_seasonalcropconversion_factor_2020.dta, variable 'conversion' (KG-Equivalent Weight For Region-Crop-Unit-Condition Combo); medians over IHS regions and maize types |

**Table A-S_weather_extra_by_round.**  File `tables/S_weather_extra_by_round.csv`, 5 rows.

| wave | plots | dekcv JFM | dekcv DJFM | drydek JFM | drydek DJFM | ai JFM | ai NDJFMA | pct missing |
|---|---|---|---|---|---|---|---|---|
| 2010 | 3990 | 0.502 | 0.522 | 0.404 | 0.839 | 2.4 | 1.64 | 0 |
| 2013 | 2008 | 0.548 | 0.498 | 0.787 | 0.847 | 2.05 | 1.42 | 0 |
| 2016 | 2968 | 0.412 | 0.451 | 0.348 | 0.809 | 1.77 | 1.16 | 0 |
| 2019 | 2100 | 0.492 | 0.463 | 0.497 | 0.567 | 2.79 | 1.98 | 0 |
| 2024 | 4119 | 0.545 | 0.589 | 0.819 | 1.29 | 2.04 | 1.32 | 0 |

**Table A-sample_ladder.**  File `tables/sample_ladder.csv`, 50 rows.

| source | wave | panel | plots | households | median pfp | rung |
|---|---|---|---|---|---|---|
| LSMS_1003_2010-2011 | 2010 | FALSE | 5304 | 4066 | 17.4 | L1 |
| LSMS_1003_2010-2011 | 2010 | FALSE | 6774 | 5317 | 19.6 | L2 |
| LSMS_1003_2010-2011 | 2010 | FALSE | 6529 | 5179 | 19.6 | L3 |
| LSMS_1003_2010-2011 | 2010 | FALSE | 3284 | 2930 | 23.2 | L4 |
| LSMS_1003_2010-2011 | 2010 | FALSE | 2325 | 2073 | 18.3 | L5 |
| LSMS_2248_2013 | 2013 | FALSE | 2308 | 1719 | 17.4 | L1 |
| LSMS_2248_2013 | 2013 | FALSE | 3092 | 2321 | 21.7 | L2 |
| LSMS_2248_2013 | 2013 | FALSE | 2878 | 2189 | 21.7 | L3 |
| LSMS_2248_2013 | 2013 | FALSE | 1375 | 1135 | 21.7 | L4 |
| LSMS_2248_2013 | 2013 | FALSE | 943 | 795 | 17.4 | L5 |
| LSMS_2936_2016-2017 | 2016 | FALSE | 6343 | 5178 | 17.4 | L1 |
| LSMS_2936_2016-2017 | 2016 | FALSE | 7126 | 5814 | 17.4 | L2 |
| LSMS_2936_2016-2017 | 2016 | FALSE | 6793 | 5578 | 17.4 | L3 |
| LSMS_2936_2016-2017 | 2016 | FALSE | 2115 | 1857 | 19.6 | L4 |
| LSMS_2936_2016-2017 | 2016 | FALSE | 1694 | 1505 | 17.4 | L5 |
| LSMS_3818_2019-2020 | 2019 | FALSE | 6806 | 5050 | 21.7 | L1 |
| LSMS_3818_2019-2020 | 2019 | FALSE | 7490 | 5534 | 21.7 | L2 |
| LSMS_3818_2019-2020 | 2019 | FALSE | 6946 | 5204 | 20.4 | L3 |
| LSMS_3818_2019-2020 | 2019 | FALSE | 1507 | 1286 | 21.7 | L4 |
| LSMS_3818_2019-2020 | 2019 | FALSE | 1358 | 1174 | 21.7 | L5 |
| LSMS_8507_2024-2025 | 2024 | FALSE | 6662 | 5060 | 19.8 | L1 |
| LSMS_8507_2024-2025 | 2024 | FALSE | 7570 | 5693 | 20.3 | L2 |
| LSMS_8507_2024-2025 | 2024 | FALSE | 6862 | 5223 | 18.1 | L3 |
| LSMS_8507_2024-2025 | 2024 | FALSE | 3341 | 2702 | 21.3 | L4 |
| LSMS_8507_2024-2025 | 2024 | FALSE | 3071 | 2500 | 21.7 | L5 |
| IHPS_2010 | 2010 | TRUE | 1090 | 789 | 14.5 | L1 |
| IHPS_2010 | 2010 | TRUE | 1377 | 1003 | 17.4 | L2 |
| IHPS_2010 | 2010 | TRUE | 1304 | 954 | 17.4 | L3 |
| IHPS_2010 | 2010 | TRUE | 706 | 572 | 21.7 | L4 |
| IHPS_2010 | 2010 | TRUE | 511 | 412 | 17.4 | L5 |
| IHPS_2013 | 2013 | TRUE | 1203 | 875 | 18.1 | L1 |
| IHPS_2013 | 2013 | TRUE | 1578 | 1163 | 21.7 | L2 |
| IHPS_2013 | 2013 | TRUE | 1461 | 1085 | 21.7 | L3 |
| IHPS_2013 | 2013 | TRUE | 633 | 519 | 23.4 | L4 |
| IHPS_2013 | 2013 | TRUE | 418 | 349 | 18.6 | L5 |
| IHPS_2016 | 2016 | TRUE | 1689 | 1192 | 14.5 | L1 |
| IHPS_2016 | 2016 | TRUE | 1898 | 1333 | 15.2 | L2 |
| IHPS_2016 | 2016 | TRUE | 1784 | 1269 | 14.5 | L3 |
| IHPS_2016 | 2016 | TRUE | 853 | 665 | 17.4 | L4 |
| IHPS_2016 | 2016 | TRUE | 672 | 538 | 16.3 | L5 |
| IHPS_2019 | 2019 | TRUE | 2184 | 1508 | 17.4 | L1 |
| IHPS_2019 | 2019 | TRUE | 2389 | 1610 | 17.4 | L2 |
| IHPS_2019 | 2019 | TRUE | 2210 | 1510 | 17.4 | L3 |
| IHPS_2019 | 2019 | TRUE | 593 | 471 | 21.7 | L4 |
| IHPS_2019 | 2019 | TRUE | 518 | 425 | 19.6 | L5 |
| IHPS_2024 | 2024 | TRUE | 1713 | 1240 | 17.4 | L1 |
| IHPS_2024 | 2024 | TRUE | 1851 | 1327 | 18.6 | L2 |
| IHPS_2024 | 2024 | TRUE | 1680 | 1218 | 17.4 | L3 |
| IHPS_2024 | 2024 | TRUE | 778 | 607 | 20.3 | L4 |
| IHPS_2024 | 2024 | TRUE | 719 | 567 | 20.3 | L5 |

**Table A-text_numbers.**  File `tables/text_numbers.csv`, 59 rows.

| name | value | note |
|---|---|---|
| plots_all_maize_with_harvest | 63820 | all LSMS/IHPS maize plots with a harvest, 10 sources |
| plots_L1 | 35302 |  |
| plots_L2 | 41145 |  |
| plots_L3 | 38447 |  |
| plots_L4 | 15185 |  |
| plots_L5 | 12229 |  |
| L4_plots_cs | 11622 |  |
| L4_households_cs | 9910 |  |
| L4_eas_cs | 2288 |  |
| L4_districts_cs | 28 |  |
| L4_plots_cs_2010 | 3284 |  |
| L4_unshelled_pct_cs_2010 | 28.8 |  |
| L4_oxcart_unshelled_pct_cs_2010 | 25 |  |
| L4_plots_cs_2013 | 1375 |  |
| L4_unshelled_pct_cs_2013 | 30.9 |  |
| L4_oxcart_unshelled_pct_cs_2013 | 30.1 |  |
| L4_plots_cs_2016 | 2115 |  |
| L4_unshelled_pct_cs_2016 | 18 |  |
| L4_oxcart_unshelled_pct_cs_2016 | 13.6 |  |
| L4_plots_cs_2019 | 1507 |  |
| L4_unshelled_pct_cs_2019 | 8.9 |  |
| L4_oxcart_unshelled_pct_cs_2019 | 7 |  |
| L4_plots_cs_2024 | 3341 |  |
| L4_unshelled_pct_cs_2024 | 6.6 |  |
| L4_oxcart_unshelled_pct_cs_2024 | 2.5 |  |
| L4_plots_panel | 3563 |  |
| L4_households_panel | 2834 |  |
| L4_eas_panel | 469 |  |
| L4_districts_panel | 27 |  |
| L4_panel_lineages | 1256 | IHPS household lineages (2010 case_id) |
| L4_panel_plots_with_weight | 3341 |  |
| L4_plots_panel_2010 | 706 |  |
| L4_unshelled_pct_panel_2010 | 27.5 |  |
| L4_oxcart_unshelled_pct_panel_2010 | 22.4 |  |
| L4_plots_panel_2013 | 633 |  |
| L4_unshelled_pct_panel_2013 | 33.8 |  |
| L4_oxcart_unshelled_pct_panel_2013 | 33.2 |  |
| L4_plots_panel_2016 | 853 |  |
| L4_unshelled_pct_panel_2016 | 19.5 |  |
| L4_oxcart_unshelled_pct_panel_2016 | 13.1 |  |
| L4_plots_panel_2019 | 593 |  |
| L4_unshelled_pct_panel_2019 | 11.6 |  |
| L4_oxcart_unshelled_pct_panel_2019 | 9.1 |  |
| L4_plots_panel_2024 | 778 |  |
| L4_unshelled_pct_panel_2024 | 6.2 |  |
| L4_oxcart_unshelled_pct_panel_2024 | 3.6 |  |
| L4_unshelled_pct_all | 18.4 |  |
| L4_unshelled_oxcart_share_of_unshelled_pct | 81.2 |  |
| L4_gps_area_pct | 89.4 | plots with a GPS area |
| L4_hybrid_pct | 61.5 |  |
| L4_manure_pct | 19.8 |  |
| L4_median_N_rate | 60.5 | kg N per ha |
| L4_median_yield | 1236 | kg per ha |
| L4_median_pfp | 21.7 | kg grain per kg N |
| L4_median_area_ha | 0.37 |  |
| L4_N_multiple_11.5_pct | 58.3 | N kg exact multiple of 11.5 |
| L4_harvest_multiple_50_pct | 69.1 | harvest kg exact multiple of 50 (after conversion) |
| shelling_ratio_main | 0.75 |  |
| waves | 2010, 2013, 2016, 2019, 2024 |  |

**Table A-W0_index_round_means.**  File `tables/W0_index_round_means.csv`, 5 rows.

| wave | spi JF | spi JFM | spi DJFMA | spei JF | spei JFM | spei DJFMA | anom JF | anom JFM | anom DJFMA | rain mm JF | rain mm JFM | rain mm DJFMA | dekcv JFM | dekcv DJFM | drydek JFM | drydek DJFM | ai JFM | ai NDJFMA | plots |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2010 | 0.503 | 0.499 | 0.36 | 0.449 | 0.516 | 0.4 | 0.432 | 0.524 | 0.464 | 510 | 694 | 949 | 0.494 | 0.522 | 0.37 | 0.859 | 2.42 | 1.64 | 3262 |
| 2013 | -0.218 | -0.395 | -0.0156 | -0.147 | -0.313 | 0.0624 | -0.207 | -0.538 | -0.0847 | 436 | 572 | 870 | 0.538 | 0.493 | 0.742 | 0.807 | 2.06 | 1.43 | 1349 |
| 2016 | -0.614 | -0.683 | -0.682 | -0.629 | -0.722 | -0.771 | -0.57 | -0.882 | -1.05 | 411 | 548 | 782 | 0.437 | 0.484 | 0.419 | 0.992 | 1.81 | 1.18 | 2097 |
| 2019 | 0.143 | 0.74 | 1.22 | 0.266 | 0.681 | 1.21 | 0.175 | 1.07 | 2.05 | 487 | 752 | 1.11e+03 | 0.493 | 0.469 | 0.51 | 0.608 | 2.65 | 1.93 | 1495 |
| 2024 | -0.271 | -0.396 | -0.385 | -0.235 | -0.341 | -0.383 | -0.316 | -0.552 | -0.654 | 435 | 585 | 833 | 0.541 | 0.585 | 0.791 | 1.27 | 2.05 | 1.33 | 3178 |

**Table A-W1_loso_all_indices.**  File `tables/W1_loso_all_indices.csv`, 38 rows.

| outcome | index | rmse | bias 2016 | bias 2024 | rmse gain pct |
|---|---|---|---|---|---|
| PFP-N | dekcv_DJFM | 0.945 | -0.15 | -0.163 | 0.843 |
| PFP-N | ai_NDJFMA | 0.948 | -0.0446 | -0.155 | 0.507 |
| PFP-N | ai_JFM | 0.949 | -0.055 | -0.168 | 0.388 |
| PFP-N | dekcv_JFM | 0.952 | -0.2 | -0.198 | 0.161 |
| PFP-N | rain_mm_DJFMA | 0.952 | -0.0936 | -0.172 | 0.146 |
| PFP-N | spei_JF | 0.952 | -0.0744 | -0.168 | 0.127 |
| PFP-N | rain_mm_JFM | 0.953 | -0.0842 | -0.173 | 0.0572 |
| PFP-N | none | 0.953 | -0.126 | -0.176 | 0 |
| PFP-N | spi_JF | 0.954 | -0.0955 | -0.173 | -0.0658 |
| PFP-N | spei_JFM | 0.954 | -0.00447 | -0.165 | -0.0663 |
| PFP-N | rain_mm_JF | 0.954 | -0.104 | -0.181 | -0.0817 |
| PFP-N | anom_JF | 0.954 | -0.0984 | -0.172 | -0.0939 |
| PFP-N | spei_DJFMA | 0.955 | -0.0051 | -0.15 | -0.199 |
| PFP-N | anom_JFM | 0.956 | -0.052 | -0.166 | -0.309 |
| PFP-N | spi_JFM | 0.957 | -0.044 | -0.17 | -0.362 |
| PFP-N | drydek_DJFM | 0.958 | -0.151 | -0.188 | -0.492 |
| PFP-N | spi_DJFMA | 0.96 | -0.0487 | -0.166 | -0.716 |
| PFP-N | drydek_JFM | 0.962 | -0.163 | -0.198 | -0.887 |
| PFP-N | anom_DJFMA | 0.962 | -0.0541 | -0.159 | -0.922 |
| Yield | ai_NDJFMA | 0.93 | -0.0753 | -0.18 | 0.972 |
| Yield | ai_JFM | 0.933 | -0.0912 | -0.202 | 0.684 |
| Yield | rain_mm_DJFMA | 0.936 | -0.124 | -0.201 | 0.428 |
| Yield | spei_DJFMA | 0.936 | -0.0363 | -0.189 | 0.423 |
| Yield | rain_mm_JFM | 0.937 | -0.118 | -0.207 | 0.265 |
| Yield | spei_JFM | 0.937 | -0.0486 | -0.211 | 0.25 |
| Yield | spei_JF | 0.938 | -0.116 | -0.215 | 0.115 |
| Yield | spi_DJFMA | 0.939 | -0.0806 | -0.205 | 0.0966 |
| Yield | spi_JFM | 0.939 | -0.0844 | -0.214 | 0.0611 |
| Yield | dekcv_DJFM | 0.939 | -0.196 | -0.224 | 0.0375 |
| Yield | rain_mm_JF | 0.94 | -0.139 | -0.22 | 0.00189 |
| Yield | none | 0.94 | -0.166 | -0.219 | 0 |
| Yield | spi_JF | 0.941 | -0.137 | -0.222 | -0.119 |
| Yield | anom_JF | 0.941 | -0.141 | -0.221 | -0.137 |
| Yield | anom_JFM | 0.941 | -0.0967 | -0.212 | -0.167 |
| Yield | anom_DJFMA | 0.942 | -0.0924 | -0.205 | -0.238 |
| Yield | dekcv_JFM | 0.945 | -0.232 | -0.242 | -0.559 |
| Yield | drydek_DJFM | 0.945 | -0.182 | -0.239 | -0.589 |
| Yield | drydek_JFM | 0.949 | -0.203 | -0.246 | -1 |

**Table A-W2_index_round_fe.**  File `tables/W2_index_round_fe.csv`, 36 rows.

| outcome | index | design | b lin | p lin | b sq | p sq | p joint | dropped | eff pct | eff low | eff high | n |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | spi_JF | round FE + district FE | -0.0165 | 0.298 | -0.0115 | 0.304 | 0.265 |  | -4.78 | -12.4 | 3.44 | 11381 |
| PFP-N | spi_JFM | round FE + district FE | -0.0286 | 0.203 | -0.000365 | 0.973 | 0.25 |  | -6.54 | -15.1 | 2.92 | 11381 |
| PFP-N | spi_DJFMA | round FE + district FE | -0.0323 | 0.14 | 0.00542 | 0.579 | 0.319 |  | -7.32 | -16.1 | 2.35 | 11381 |
| PFP-N | spei_JF | round FE + district FE | 0.00851 | 0.6 | -0.0209 | 0.0792 | 0.208 |  | 1.25 | -6.74 | 9.94 | 11381 |
| PFP-N | spei_JFM | round FE + district FE | 0.00399 | 0.856 | -0.0148 | 0.263 | 0.443 |  | 0.332 | -9.33 | 11 | 11381 |
| PFP-N | spei_DJFMA | round FE + district FE | -0.0111 | 0.631 | 0.005 | 0.69 | 0.88 |  | -2.68 | -13.2 | 9.08 | 11381 |
| PFP-N | anom_JF | round FE + district FE | -0.02 | 0.221 | -0.0126 | 0.201 | 0.116 |  | -5.79 | -12.8 | 1.74 | 11381 |
| PFP-N | anom_JFM | round FE + district FE | -0.0199 | 0.391 | -0.00712 | 0.464 | 0.14 |  | -4.83 | -13.5 | 4.67 | 11381 |
| PFP-N | anom_DJFMA | round FE + district FE | -0.0205 | 0.365 | -0.00302 | 0.743 | 0.358 |  | -4.8 | -14 | 5.34 | 11381 |
| PFP-N | rain_mm_JF | round FE + district FE | -0.0149 | 0.417 | -0.0326 | 0.00156 | 0.00111 |  | -5.6 | -13.9 | 3.55 | 11381 |
| PFP-N | rain_mm_JFM | round FE + district FE | -0.0116 | 0.607 | -0.0188 | 0.0464 | 0.0129 |  | -3.69 | -12.6 | 6.1 | 11381 |
| PFP-N | rain_mm_DJFMA | round FE + district FE | -0.0149 | 0.483 | -0.0156 | 0.097 | 0.0559 |  | -4.74 | -13.7 | 5.18 | 11381 |
| PFP-N | dekcv_JFM | round FE + district FE | -0.0267 | 0.18 | -0.0675 | 2.74e-08 | 1.78e-08 |  | -5.99 | -15 | 3.96 | 11381 |
| PFP-N | dekcv_DJFM | round FE + district FE | -0.0543 | 0.00247 | -0.0598 | 6.59e-06 | 3.34e-07 |  | -16.5 | -24 | -8.19 | 11381 |
| PFP-N | drydek_JFM | round FE + district FE | 0.00849 | 0.76 | -0.0109 | 0.452 | 0.713 |  | -0.952 | -10.7 | 9.85 | 11381 |
| PFP-N | drydek_DJFM | round FE + district FE | 0.0144 | 0.534 | 0.00166 | 0.902 | 0.603 |  | 3.1 | -5.94 | 13 | 11381 |
| PFP-N | ai_JFM | round FE + district FE | 0.0204 | 0.335 | -0.0262 | 0.00522 | 0.0143 |  | 3.88 | -5.39 | 14.1 | 11381 |
| PFP-N | ai_NDJFMA | round FE + district FE | 0.00178 | 0.94 | -0.0208 | 0.0524 | 0.067 |  | -1.61 | -11.9 | 9.85 | 11381 |
| Yield | spi_JF | round FE + district FE | -0.0244 | 0.12 | -0.0193 | 0.073 | 0.0292 |  | -7.05 | -14.3 | 0.853 | 11381 |
| Yield | spi_JFM | round FE + district FE | -0.0317 | 0.148 | -0.00266 | 0.794 | 0.0994 |  | -7.35 | -15.7 | 1.77 | 11381 |
| Yield | spi_DJFMA | round FE + district FE | -0.0347 | 0.111 | -0.000642 | 0.946 | 0.128 |  | -8.19 | -16.8 | 1.28 | 11381 |
| Yield | spei_JF | round FE + district FE | -0.00702 | 0.669 | -0.0213 | 0.071 | 0.0687 |  | -2.96 | -10.7 | 5.41 | 11381 |
| Yield | spei_JFM | round FE + district FE | -0.0107 | 0.623 | -0.0134 | 0.292 | 0.194 |  | -3.22 | -12.4 | 6.95 | 11381 |
| Yield | spei_DJFMA | round FE + district FE | -0.0254 | 0.273 | 0.00148 | 0.909 | 0.458 |  | -6.43 | -16.5 | 4.88 | 11381 |
| Yield | anom_JF | round FE + district FE | -0.028 | 0.081 | -0.0178 | 0.0568 | 0.0108 |  | -8.02 | -14.7 | -0.798 | 11381 |
| Yield | anom_JFM | round FE + district FE | -0.0362 | 0.108 | -0.00334 | 0.721 | 0.0381 |  | -8.05 | -16.2 | 0.84 | 11381 |
| Yield | anom_DJFMA | round FE + district FE | -0.0355 | 0.108 | -0.00353 | 0.696 | 0.0605 |  | -8.11 | -16.8 | 1.43 | 11381 |
| Yield | rain_mm_JF | round FE + district FE | 0.00135 | 0.94 | -0.0384 | 0.000101 | 0.000271 |  | -1.75 | -10.2 | 7.52 | 11381 |
| Yield | rain_mm_JFM | round FE + district FE | 0.0167 | 0.439 | -0.0273 | 0.00296 | 0.00551 |  | 2.34 | -6.65 | 12.2 | 11381 |
| Yield | rain_mm_DJFMA | round FE + district FE | 0.015 | 0.462 | -0.0242 | 0.0126 | 0.0362 |  | 2.09 | -7.13 | 12.2 | 11381 |
| Yield | dekcv_JFM | round FE + district FE | -0.0218 | 0.275 | -0.0412 | 0.000676 | 0.000841 |  | -5.05 | -14.2 | 5.04 | 11381 |
| Yield | dekcv_DJFM | round FE + district FE | -0.0293 | 0.0974 | -0.028 | 0.026 | 0.0159 |  | -9.03 | -17.1 | -0.228 | 11381 |
| Yield | drydek_JFM | round FE + district FE | 0.0357 | 0.225 | -0.0232 | 0.0637 | 0.167 |  | 2.68 | -7.74 | 14.3 | 11381 |
| Yield | drydek_DJFM | round FE + district FE | 0.0279 | 0.278 | -0.00395 | 0.785 | 0.398 |  | 5.98 | -4.34 | 17.4 | 11381 |
| Yield | ai_JFM | round FE + district FE | 0.0397 | 0.0568 | -0.0293 | 0.00193 | 0.00816 |  | 8.55 | -0.96 | 19 | 11381 |
| Yield | ai_NDJFMA | round FE + district FE | 0.0326 | 0.153 | -0.0246 | 0.0209 | 0.0693 |  | 6.26 | -4.37 | 18.1 | 11381 |

**Table A-W3_index_linear_time.**  File `tables/W3_index_linear_time.csv`, 38 rows.

| outcome | index | design | trend pct | trend low | trend high | n | b lin | p lin | b sq | p sq | p joint | dropped | eff pct | eff low | eff high |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | none | linear time + district FE | -2.38 | -2.97 | -1.79 | 11381 | NA | NA | NA | NA | NA | NA | NA | NA | NA |
| PFP-N | spi_JF | linear time + district FE | -2.35 | -2.95 | -1.74 | 11381 | 0.00717 | 0.634 | 0.00271 | 0.805 | 0.838 |  | 2.06 | -5.63 | 10.4 |
| PFP-N | spi_JFM | linear time + district FE | -2.35 | -2.99 | -1.7 | 11381 | 0.00919 | 0.65 | 0.00192 | 0.844 | 0.682 |  | 2.31 | -6.11 | 11.5 |
| PFP-N | spi_DJFMA | linear time + district FE | -2.24 | -2.85 | -1.62 | 11381 | 0.0269 | 0.161 | -0.00201 | 0.83 | 0.192 |  | 6.69 | -1.94 | 16.1 |
| PFP-N | spei_JF | linear time + district FE | -2.16 | -2.75 | -1.57 | 11381 | 0.0326 | 0.0363 | -0.0136 | 0.263 | 0.109 |  | 8.53 | 0.346 | 17.4 |
| PFP-N | spei_JFM | linear time + district FE | -2.15 | -2.79 | -1.52 | 11381 | 0.0419 | 0.0323 | -0.0152 | 0.207 | 0.0988 |  | 10.3 | 0.878 | 20.5 |
| PFP-N | spei_DJFMA | linear time + district FE | -2.05 | -2.66 | -1.43 | 11381 | 0.0511 | 0.00775 | -0.0106 | 0.373 | 0.0113 |  | 13.9 | 3.86 | 24.9 |
| PFP-N | anom_JF | linear time + district FE | -2.35 | -2.96 | -1.74 | 11381 | 0.00498 | 0.748 | -0.00183 | 0.853 | 0.946 |  | 1.1 | -5.97 | 8.7 |
| PFP-N | anom_JFM | linear time + district FE | -2.31 | -2.95 | -1.66 | 11381 | 0.0174 | 0.414 | -0.00421 | 0.644 | 0.691 |  | 3.73 | -4.8 | 13 |
| PFP-N | anom_DJFMA | linear time + district FE | -2.17 | -2.78 | -1.55 | 11381 | 0.0385 | 0.0533 | -0.00903 | 0.314 | 0.113 |  | 9.18 | 0.00601 | 19.2 |
| PFP-N | rain_mm_JF | linear time + district FE | -2.33 | -2.94 | -1.73 | 11381 | 0.00968 | 0.585 | -0.0216 | 0.0403 | 0.121 |  | 1.39 | -7.26 | 10.8 |
| PFP-N | rain_mm_JFM | linear time + district FE | -2.3 | -2.91 | -1.68 | 11381 | 0.0244 | 0.257 | -0.0148 | 0.112 | 0.283 |  | 4.95 | -4.19 | 15 |
| PFP-N | rain_mm_DJFMA | linear time + district FE | -2.25 | -2.84 | -1.65 | 11381 | 0.0344 | 0.0729 | -0.0163 | 0.0814 | 0.148 |  | 7.81 | -1.18 | 17.6 |
| PFP-N | dekcv_JFM | linear time + district FE | -2.44 | -3.05 | -1.82 | 11381 | 0.0135 | 0.502 | -0.0781 | 4.52e-12 | 3.95e-11 |  | 4.36 | -5.74 | 15.5 |
| PFP-N | dekcv_DJFM | linear time + district FE | -1.77 | -2.37 | -1.18 | 11381 | -0.044 | 0.00771 | -0.0754 | 1.75e-08 | 1.96e-09 |  | -14.9 | -22 | -7.22 |
| PFP-N | drydek_JFM | linear time + district FE | -2.48 | -3.11 | -1.86 | 11381 | 0.0223 | 0.37 | -0.0085 | 0.539 | 0.669 |  | 3.46 | -5.71 | 13.5 |
| PFP-N | drydek_DJFM | linear time + district FE | -2.45 | -3.02 | -1.87 | 11381 | 0.0144 | 0.489 | -0.00665 | 0.587 | 0.78 |  | 2.95 | -5.25 | 11.9 |
| PFP-N | ai_JFM | linear time + district FE | -2.15 | -2.76 | -1.54 | 11381 | 0.0565 | 0.00475 | -0.0264 | 0.00362 | 0.00708 |  | 13 | 3.56 | 23.4 |
| PFP-N | ai_NDJFMA | linear time + district FE | -2.1 | -2.71 | -1.49 | 11381 | 0.0618 | 0.00189 | -0.0323 | 0.00279 | 0.00335 |  | 13.8 | 4.01 | 24.5 |
| Yield | none | linear time + district FE | -2.44 | -3.04 | -1.84 | 11381 | NA | NA | NA | NA | NA | NA | NA | NA | NA |
| Yield | spi_JF | linear time + district FE | -2.44 | -3.05 | -1.83 | 11381 | -0.00411 | 0.781 | -0.0105 | 0.333 | 0.552 |  | -1.49 | -8.76 | 6.35 |
| Yield | spi_JFM | linear time + district FE | -2.46 | -3.11 | -1.8 | 11381 | -0.0042 | 0.835 | -0.000917 | 0.924 | 0.917 |  | -1.04 | -9.15 | 7.8 |
| Yield | spi_DJFMA | linear time + district FE | -2.28 | -2.9 | -1.65 | 11381 | 0.0244 | 0.208 | -0.0115 | 0.231 | 0.418 |  | 5.42 | -3.17 | 14.8 |
| Yield | spei_JF | linear time + district FE | -2.27 | -2.87 | -1.68 | 11381 | 0.0172 | 0.275 | -0.0219 | 0.0722 | 0.192 |  | 3.61 | -4.22 | 12.1 |
| Yield | spei_JFM | linear time + district FE | -2.29 | -2.93 | -1.65 | 11381 | 0.0235 | 0.233 | -0.0183 | 0.13 | 0.31 |  | 5.17 | -3.83 | 15 |
| Yield | spei_DJFMA | linear time + district FE | -2.11 | -2.74 | -1.48 | 11381 | 0.0423 | 0.0308 | -0.0204 | 0.106 | 0.0962 |  | 10.8 | 0.878 | 21.8 |
| Yield | anom_JF | linear time + district FE | -2.44 | -3.05 | -1.82 | 11381 | -0.00617 | 0.686 | -0.0122 | 0.204 | 0.318 |  | -2.47 | -9.18 | 4.75 |
| Yield | anom_JFM | linear time + district FE | -2.47 | -3.12 | -1.81 | 11381 | -0.00765 | 0.715 | -0.000558 | 0.95 | 0.813 |  | -1.75 | -9.73 | 6.94 |
| Yield | anom_DJFMA | linear time + district FE | -2.27 | -2.89 | -1.65 | 11381 | 0.0253 | 0.2 | -0.0123 | 0.173 | 0.369 |  | 5.75 | -3.08 | 15.4 |
| Yield | rain_mm_JF | linear time + district FE | -2.35 | -2.96 | -1.74 | 11381 | 0.0192 | 0.263 | -0.033 | 0.00129 | 0.00558 |  | 3.34 | -5.25 | 12.7 |
| Yield | rain_mm_JFM | linear time + district FE | -2.32 | -2.95 | -1.69 | 11381 | 0.0333 | 0.113 | -0.023 | 0.0114 | 0.0404 |  | 6.61 | -2.47 | 16.5 |
| Yield | rain_mm_DJFMA | linear time + district FE | -2.23 | -2.84 | -1.62 | 11381 | 0.0499 | 0.00864 | -0.0276 | 0.005 | 0.0104 |  | 11.2 | 2.06 | 21.3 |
| Yield | dekcv_JFM | linear time + district FE | -2.54 | -3.17 | -1.91 | 11381 | 0.0321 | 0.124 | -0.0583 | 3.52e-08 | 1.38e-07 |  | 9.25 | -1.68 | 21.4 |
| Yield | dekcv_DJFM | linear time + district FE | -2.08 | -2.67 | -1.48 | 11381 | -0.0196 | 0.225 | -0.0535 | 2.92e-05 | 4.37e-05 |  | -8.05 | -15.5 | 0.0288 |
| Yield | drydek_JFM | linear time + district FE | -2.72 | -3.33 | -2.1 | 11381 | 0.0607 | 0.0172 | -0.0239 | 0.0448 | 0.0553 |  | 9.5 | -0.24 | 20.2 |
| Yield | drydek_DJFM | linear time + district FE | -2.59 | -3.16 | -2.01 | 11381 | 0.0331 | 0.144 | -0.0158 | 0.217 | 0.325 |  | 6.9 | -2.32 | 17 |
| Yield | ai_JFM | linear time + district FE | -2.17 | -2.79 | -1.55 | 11381 | 0.0648 | 0.00114 | -0.0322 | 0.000611 | 0.00116 |  | 15 | 5.42 | 25.5 |
| Yield | ai_NDJFMA | linear time + district FE | -2.12 | -2.73 | -1.5 | 11381 | 0.0706 | 0.00035 | -0.0375 | 0.000662 | 0.000597 |  | 15.9 | 6.02 | 26.6 |

**Table A-W3_pairs.**  File `tables/W3_pairs.csv`, 306 rows.

| outcome | index 1 | index 2 | p joint 1 | p joint 2 | trend pct | trend low | trend high | resid 2016 | resid 2024 | r2 within |
|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | spi_DJFMA | spei_DJFMA | 1.35e-10 | 1.43e-11 | -1.92 | -2.53 | -1.31 | -4.04 | 1.12 | 0.0311 |
| PFP-N | spei_DJFMA | anom_DJFMA | 1.39e-05 | 8.47e-05 | -1.94 | -2.56 | -1.32 | -4.64 | 0.842 | 0.0264 |
| PFP-N | spei_JFM | anom_JFM | 2.47e-06 | 3.32e-05 | -2.07 | -2.7 | -1.44 | -6.03 | -0.118 | 0.0265 |
| PFP-N | spi_JFM | spei_JFM | 9.65e-10 | 4.7e-11 | -2.03 | -2.64 | -1.42 | -6.14 | -0.338 | 0.0315 |
| PFP-N | rain_mm_DJFMA | ai_NDJFMA | 0.00131 | 5.45e-05 | -1.96 | -2.58 | -1.33 | -4.83 | 1.66 | 0.0264 |
| PFP-N | rain_mm_JFM | ai_JFM | 0.00525 | 0.000352 | -2.06 | -2.65 | -1.48 | -7.34 | 0.341 | 0.0268 |
| PFP-N | spei_JF | anom_JF | 2.46e-10 | 3.73e-09 | -2.38 | -2.98 | -1.77 | -7.86 | -0.366 | 0.0295 |
| PFP-N | spei_DJFMA | drydek_DJFM | 0.00391 | 0.239 | -2.14 | -2.77 | -1.52 | -6.14 | 2.21 | 0.0237 |
| PFP-N | drydek_DJFM | ai_NDJFMA | 0.252 | 0.00138 | -2.19 | -2.78 | -1.59 | -7.09 | 1.76 | 0.0243 |
| PFP-N | spei_JF | ai_NDJFMA | 0.643 | 0.0148 | -2.03 | -2.63 | -1.43 | -7.27 | 1.68 | 0.0239 |
| PFP-N | spei_DJFMA | rain_mm_DJFMA | 0.00101 | 0.0112 | -1.99 | -2.61 | -1.37 | -6.99 | 1.96 | 0.0244 |
| PFP-N | drydek_JFM | ai_NDJFMA | 0.507 | 0.0024 | -2.21 | -2.85 | -1.57 | -7 | 2 | 0.0241 |
| PFP-N | spei_DJFMA | drydek_JFM | 0.00412 | 0.383 | -2.22 | -2.88 | -1.55 | -6.51 | 2.58 | 0.0236 |
| PFP-N | drydek_JFM | ai_JFM | 0.537 | 0.00633 | -2.26 | -2.9 | -1.62 | -7.63 | 1.49 | 0.0238 |
| PFP-N | spei_JFM | rain_mm_JFM | 0.00366 | 0.0112 | -2.07 | -2.7 | -1.44 | -7.8 | 1.33 | 0.0239 |
| PFP-N | spei_DJFMA | anom_JFM | 2.66e-05 | 0.000797 | -2 | -2.61 | -1.39 | -6.98 | 2.18 | 0.0258 |
| PFP-N | rain_mm_JFM | ai_NDJFMA | 0.0458 | 0.00104 | -2.01 | -2.6 | -1.41 | -7.12 | 2.07 | 0.0253 |
| PFP-N | spei_DJFMA | rain_mm_JFM | 7.85e-05 | 0.0013 | -1.98 | -2.58 | -1.38 | -7.13 | 2.15 | 0.0252 |
| PFP-N | spei_JFM | ai_NDJFMA | 0.911 | 0.0192 | -2.08 | -2.71 | -1.44 | -7.55 | 1.77 | 0.0238 |
| PFP-N | spei_JFM | drydek_JFM | 0.0562 | 0.445 | -2.3 | -2.96 | -1.63 | -7.34 | 2 | 0.0229 |
| PFP-N | spei_JFM | drydek_DJFM | 0.0777 | 0.539 | -2.24 | -2.87 | -1.61 | -7.67 | 1.74 | 0.0228 |
| PFP-N | dekcv_DJFM | ai_NDJFMA | 3.94e-07 | 0.212 | -1.68 | -2.28 | -1.07 | -7.66 | 1.79 | 0.0297 |
| PFP-N | spi_JF | spei_JF | 1.03e-08 | 2.04e-09 | -2.18 | -2.8 | -1.55 | -8.12 | 1.34 | 0.0317 |
| PFP-N | spei_JFM | spei_DJFMA | 0.0344 | 0.00453 | -2.1 | -2.72 | -1.48 | -7.15 | 2.31 | 0.0241 |
| PFP-N | drydek_DJFM | ai_JFM | 0.461 | 0.00545 | -2.23 | -2.82 | -1.63 | -8.16 | 1.31 | 0.0238 |
| PFP-N | rain_mm_DJFMA | ai_JFM | 0.25 | 0.00586 | -2.19 | -2.79 | -1.58 | -8.33 | 1.15 | 0.0239 |
| PFP-N | spei_JF | spei_DJFMA | 0.116 | 0.00741 | -2.01 | -2.62 | -1.39 | -6.74 | 2.74 | 0.0239 |
| PFP-N | ai_JFM | ai_NDJFMA | 0.606 | 0.303 | -2.08 | -2.69 | -1.47 | -7.78 | 1.75 | 0.0239 |
| PFP-N | spei_DJFMA | rain_mm_JF | 7.94e-06 | 0.000164 | -2.09 | -2.7 | -1.47 | -6.73 | 2.81 | 0.0261 |
| PFP-N | dekcv_DJFM | ai_JFM | 2.24e-07 | 0.176 | -1.68 | -2.28 | -1.07 | -8.06 | 1.55 | 0.0297 |
| PFP-N | spei_JFM | dekcv_DJFM | 0.723 | 5.22e-08 | -1.71 | -2.34 | -1.08 | -7.69 | 1.93 | 0.0292 |
| PFP-N | spei_JF | rain_mm_JF | 7.17e-05 | 0.000107 | -2.18 | -2.76 | -1.58 | -8.67 | 0.956 | 0.0254 |
| PFP-N | spei_DJFMA | ai_JFM | 0.0257 | 0.00821 | -2.08 | -2.69 | -1.47 | -7.74 | 1.97 | 0.0245 |
| PFP-N | rain_mm_JF | ai_NDJFMA | 0.00118 | 7.67e-05 | -2.14 | -2.75 | -1.54 | -7.17 | 2.6 | 0.0262 |
| PFP-N | spei_DJFMA | ai_NDJFMA | 0.169 | 0.0161 | -2.09 | -2.7 | -1.47 | -7.64 | 2.13 | 0.0243 |
| PFP-N | spei_JF | ai_JFM | 0.983 | 0.0448 | -2.14 | -2.73 | -1.54 | -8.41 | 1.4 | 0.0235 |
| PFP-N | spei_JF | dekcv_DJFM | 0.575 | 2.11e-08 | -1.65 | -2.26 | -1.04 | -8.14 | 1.81 | 0.0293 |
| PFP-N | spei_DJFMA | dekcv_DJFM | 0.407 | 1.14e-07 | -1.76 | -2.38 | -1.12 | -7.65 | 2.32 | 0.0294 |
| PFP-N | spei_JFM | anom_DJFMA | 0.4 | 0.816 | -2.16 | -2.78 | -1.53 | -8.03 | 1.98 | 0.0225 |
| PFP-N | spei_JF | spei_JFM | 0.531 | 0.315 | -2.12 | -2.73 | -1.5 | -8 | 2.02 | 0.0227 |
| PFP-N | spei_JFM | rain_mm_DJFMA | 0.205 | 0.323 | -2.13 | -2.77 | -1.5 | -8.4 | 1.63 | 0.0228 |
| PFP-N | spei_JFM | rain_mm_JF | 0.000414 | 0.000605 | -2.22 | -2.85 | -1.58 | -7.88 | 2.16 | 0.0248 |
| PFP-N | dekcv_DJFM | drydek_JFM | 9.36e-11 | 0.054 | -1.83 | -2.43 | -1.22 | -7.69 | 2.42 | 0.0304 |
| PFP-N | spi_JFM | spei_DJFMA | 0.00083 | 1.2e-05 | -2.04 | -2.65 | -1.43 | -7.36 | 2.76 | 0.0259 |
| PFP-N | spei_DJFMA | anom_JF | 1.94e-05 | 0.0023 | -2.12 | -2.74 | -1.5 | -6.69 | 3.43 | 0.0253 |
| PFP-N | rain_mm_JF | ai_JFM | 6.59e-06 | 6.8e-07 | -2.34 | -2.95 | -1.73 | -7.76 | 2.37 | 0.0277 |
| PFP-N | spi_DJFMA | spei_JFM | 0.0617 | 0.0297 | -2.25 | -2.87 | -1.63 | -8.28 | 1.85 | 0.0231 |
| PFP-N | anom_JF | ai_NDJFMA | 0.163 | 0.000656 | -2.16 | -2.78 | -1.55 | -7.97 | 2.34 | 0.0244 |
| PFP-N | spei_JFM | ai_JFM | 0.668 | 0.0201 | -2.16 | -2.8 | -1.52 | -8.68 | 1.64 | 0.0236 |
| PFP-N | anom_JFM | ai_NDJFMA | 0.611 | 0.00221 | -2.14 | -2.78 | -1.5 | -8.3 | 2.04 | 0.024 |
| PFP-N | spei_JF | rain_mm_JFM | 0.116 | 0.227 | -2.14 | -2.74 | -1.55 | -9.28 | 1.1 | 0.0227 |
| PFP-N | spei_JFM | anom_JF | 0.000232 | 0.00367 | -2.28 | -2.91 | -1.65 | -7.73 | 2.66 | 0.0242 |
| PFP-N | anom_DJFMA | ai_NDJFMA | 0.632 | 0.00648 | -2.16 | -2.78 | -1.54 | -8.29 | 2.13 | 0.0239 |
| PFP-N | spei_JF | rain_mm_DJFMA | 0.363 | 0.483 | -2.13 | -2.72 | -1.53 | -8.92 | 1.54 | 0.0226 |
| PFP-N | anom_DJFMA | dekcv_DJFM | 0.913 | 3.02e-08 | -1.74 | -2.36 | -1.12 | -8.32 | 2.17 | 0.0291 |
| PFP-N | anom_DJFMA | drydek_DJFM | 0.0593 | 0.425 | -2.26 | -2.87 | -1.65 | -8.08 | 2.46 | 0.0226 |
| PFP-N | spi_JF | ai_NDJFMA | 0.354 | 0.00136 | -2.16 | -2.77 | -1.55 | -8.16 | 2.42 | 0.0241 |
| PFP-N | spei_JF | anom_DJFMA | 0.372 | 0.324 | -2.11 | -2.71 | -1.5 | -8.28 | 2.31 | 0.0227 |
| PFP-N | spi_JF | spei_DJFMA | 0.0116 | 0.000103 | -2.12 | -2.75 | -1.5 | -7 | 3.64 | 0.0247 |
| PFP-N | spei_JF | drydek_DJFM | 0.123 | 0.895 | -2.22 | -2.8 | -1.63 | -8.97 | 1.68 | 0.0224 |
| PFP-N | anom_DJFMA | ai_JFM | 0.215 | 0.0079 | -2.2 | -2.81 | -1.58 | -8.74 | 1.93 | 0.0238 |
| PFP-N | spei_JF | drydek_JFM | 0.12 | 0.788 | -2.27 | -2.91 | -1.63 | -8.87 | 1.84 | 0.0225 |
| PFP-N | rain_mm_JFM | dekcv_DJFM | 0.349 | 9.68e-09 | -1.73 | -2.34 | -1.12 | -9.01 | 1.77 | 0.0293 |
| PFP-N | rain_mm_DJFMA | dekcv_DJFM | 0.67 | 1.9e-08 | -1.74 | -2.34 | -1.14 | -8.86 | 1.95 | 0.0292 |
| PFP-N | spi_JF | spei_JFM | 0.0176 | 0.000931 | -2.26 | -2.9 | -1.62 | -7.95 | 2.91 | 0.0237 |
| PFP-N | spei_JF | anom_JFM | 0.166 | 0.857 | -2.18 | -2.8 | -1.56 | -9.33 | 1.57 | 0.0224 |
| PFP-N | rain_mm_JF | dekcv_DJFM | 0.0767 | 2.54e-09 | -1.75 | -2.35 | -1.14 | -9.21 | 1.76 | 0.0299 |
| PFP-N | anom_JFM | dekcv_DJFM | 0.957 | 1.02e-08 | -1.76 | -2.4 | -1.12 | -8.88 | 2.11 | 0.0291 |
| PFP-N | anom_JF | ai_JFM | 0.0456 | 0.000274 | -2.33 | -2.94 | -1.71 | -9.02 | 1.96 | 0.0245 |
| PFP-N | anom_DJFMA | drydek_JFM | 0.0587 | 0.481 | -2.31 | -2.97 | -1.66 | -8.27 | 2.74 | 0.0227 |
| PFP-N | spi_DJFMA | drydek_DJFM | 0.112 | 0.444 | -2.34 | -2.94 | -1.72 | -8.45 | 2.57 | 0.0225 |
| PFP-N | spei_DJFMA | dekcv_JFM | 0.0695 | 1.95e-10 | -2.2 | -2.87 | -1.54 | -7.97 | 3.05 | 0.0312 |
| PFP-N | anom_JFM | ai_JFM | 0.245 | 0.00144 | -2.26 | -2.9 | -1.61 | -9.38 | 1.67 | 0.024 |
| PFP-N | spi_DJFMA | spei_JF | 0.295 | 0.221 | -2.15 | -2.76 | -1.55 | -8.7 | 2.38 | 0.0227 |
| PFP-N | dekcv_JFM | ai_NDJFMA | 5.6e-10 | 0.03 | -2.21 | -2.85 | -1.58 | -8.56 | 2.58 | 0.0317 |
| PFP-N | spi_DJFMA | dekcv_DJFM | 0.612 | 1.32e-08 | -1.82 | -2.44 | -1.21 | -8.78 | 2.45 | 0.0292 |
| PFP-N | spi_DJFMA | ai_NDJFMA | 0.246 | 0.00194 | -2.23 | -2.85 | -1.61 | -9.01 | 2.24 | 0.0241 |
| PFP-N | spi_DJFMA | ai_JFM | 0.164 | 0.00273 | -2.25 | -2.86 | -1.64 | -9.39 | 1.88 | 0.0239 |
| PFP-N | spi_JF | dekcv_DJFM | 0.97 | 5.99e-09 | -1.79 | -2.4 | -1.18 | -9.01 | 2.26 | 0.0291 |
| PFP-N | spi_JFM | ai_NDJFMA | 0.334 | 0.00119 | -2.18 | -2.82 | -1.54 | -8.9 | 2.37 | 0.0242 |
| PFP-N | anom_JF | dekcv_DJFM | 0.79 | 4.32e-09 | -1.78 | -2.4 | -1.16 | -9.16 | 2.19 | 0.0292 |
| PFP-N | rain_mm_DJFMA | drydek_DJFM | 0.1 | 0.509 | -2.33 | -2.91 | -1.75 | -9.3 | 2.1 | 0.0225 |
| PFP-N | spi_JF | ai_JFM | 0.0914 | 0.000575 | -2.29 | -2.9 | -1.67 | -9.26 | 2.19 | 0.0244 |
| PFP-N | spi_JFM | dekcv_DJFM | 0.874 | 6.52e-09 | -1.81 | -2.44 | -1.17 | -9.08 | 2.4 | 0.0291 |
| PFP-N | rain_mm_DJFMA | drydek_JFM | 0.124 | 0.558 | -2.36 | -2.99 | -1.73 | -9.19 | 2.31 | 0.0225 |
| PFP-N | anom_DJFMA | rain_mm_DJFMA | 0.076 | 0.084 | -2.16 | -2.77 | -1.55 | -9.14 | 2.37 | 0.0228 |
| PFP-N | spi_DJFMA | drydek_JFM | 0.0954 | 0.434 | -2.39 | -3.04 | -1.74 | -8.68 | 2.88 | 0.0225 |
| PFP-N | spei_JFM | dekcv_JFM | 0.374 | 1.35e-10 | -2.3 | -2.96 | -1.64 | -8.91 | 2.7 | 0.0307 |
| PFP-N | rain_mm_JFM | drydek_JFM | 0.286 | 0.596 | -2.4 | -3.04 | -1.76 | -9.57 | 2.11 | 0.0222 |
| PFP-N | spi_JFM | spei_JF | 0.634 | 0.135 | -2.21 | -2.82 | -1.59 | -9.74 | 1.94 | 0.0225 |
| PFP-N | anom_DJFMA | rain_mm_JFM | 0.00247 | 0.0067 | -2.16 | -2.76 | -1.56 | -9.19 | 2.52 | 0.0236 |
| PFP-N | anom_DJFMA | rain_mm_JF | 0.000289 | 0.000985 | -2.23 | -2.84 | -1.61 | -8.7 | 3.05 | 0.0244 |
| PFP-N | anom_JFM | anom_DJFMA | 0.0276 | 0.00414 | -2.18 | -2.78 | -1.57 | -9.06 | 2.73 | 0.0233 |
| PFP-N | dekcv_JFM | ai_JFM | 1.57e-09 | 0.132 | -2.29 | -2.92 | -1.66 | -9.48 | 2.36 | 0.031 |
| PFP-N | rain_mm_JFM | drydek_DJFM | 0.286 | 0.722 | -2.37 | -2.96 | -1.77 | -9.9 | 1.94 | 0.0221 |
| PFP-N | spi_DJFMA | rain_mm_JF | 0.00301 | 0.00272 | -2.27 | -2.88 | -1.65 | -9.14 | 2.84 | 0.024 |
| PFP-N | spi_JF | anom_JF | 0.0236 | 0.0219 | -2.29 | -2.91 | -1.67 | -10.3 | 1.73 | 0.0228 |
| PFP-N | anom_JFM | drydek_DJFM | 0.59 | 0.674 | -2.39 | -3.02 | -1.75 | -9.64 | 2.39 | 0.0219 |
| PFP-N | anom_JFM | drydek_JFM | 0.483 | 0.524 | -2.43 | -3.1 | -1.75 | -9.43 | 2.6 | 0.022 |
| PFP-N | spi_DJFMA | rain_mm_JFM | 0.0213 | 0.0214 | -2.21 | -2.81 | -1.61 | -9.61 | 2.43 | 0.0231 |
| PFP-N | anom_DJFMA | dekcv_JFM | 0.228 | 6.96e-11 | -2.24 | -2.89 | -1.59 | -9.04 | 3.01 | 0.0308 |
| PFP-N | spi_DJFMA | rain_mm_DJFMA | 0.227 | 0.101 | -2.23 | -2.84 | -1.61 | -9.73 | 2.38 | 0.0226 |
| PFP-N | spi_DJFMA | anom_JFM | 0.0176 | 0.0438 | -2.22 | -2.83 | -1.61 | -9.61 | 2.52 | 0.023 |
| PFP-N | spi_JFM | ai_JFM | 0.0505 | 0.000282 | -2.3 | -2.94 | -1.65 | -10.2 | 1.96 | 0.0244 |
| PFP-N | anom_JFM | rain_mm_DJFMA | 0.954 | 0.17 | -2.26 | -2.89 | -1.61 | -10 | 2.25 | 0.0222 |
| PFP-N | dekcv_DJFM | drydek_DJFM | 6.58e-13 | 0.000964 | -1.78 | -2.36 | -1.2 | -9.96 | 2.33 | 0.0318 |
| PFP-N | rain_mm_JFM | rain_mm_DJFMA | 0.208 | 0.145 | -2.24 | -2.82 | -1.65 | -10 | 2.32 | 0.0227 |
| PFP-N | rain_mm_JF | drydek_DJFM | 0.172 | 0.97 | -2.36 | -2.94 | -1.77 | -10.6 | 1.85 | 0.0222 |
| PFP-N | anom_JF | anom_DJFMA | 0.0595 | 0.00375 | -2.24 | -2.86 | -1.62 | -8.9 | 3.57 | 0.0232 |
| PFP-N | spi_JF | anom_DJFMA | 0.273 | 0.0237 | -2.22 | -2.84 | -1.6 | -9.07 | 3.41 | 0.0227 |
| PFP-N | rain_mm_JF | drydek_JFM | 0.178 | 0.883 | -2.39 | -3.02 | -1.76 | -10.5 | 1.94 | 0.0223 |
| PFP-N | spi_JFM | spi_DJFMA | 0.0517 | 0.0112 | -2.27 | -2.88 | -1.65 | -9.64 | 2.85 | 0.023 |
| PFP-N | spi_JFM | drydek_DJFM | 0.547 | 0.656 | -2.43 | -3.06 | -1.8 | -9.96 | 2.61 | 0.0219 |
| PFP-N | spi_DJFMA | dekcv_JFM | 0.306 | 4.04e-11 | -2.33 | -2.98 | -1.68 | -9.33 | 3.24 | 0.0307 |
| PFP-N | anom_JF | rain_mm_JF | 0.0323 | 0.00149 | -2.37 | -2.98 | -1.75 | -10.7 | 1.92 | 0.0232 |
| PFP-N | anom_JFM | rain_mm_JFM | 0.191 | 0.0646 | -2.29 | -2.94 | -1.65 | -10.3 | 2.28 | 0.0224 |
| PFP-N | spi_JFM | drydek_JFM | 0.449 | 0.506 | -2.47 | -3.14 | -1.8 | -9.78 | 2.82 | 0.022 |
| PFP-N | spi_JF | rain_mm_JF | 0.0121 | 0.00036 | -2.34 | -2.95 | -1.74 | -10.7 | 1.91 | 0.0236 |
| PFP-N | spi_JFM | anom_DJFMA | 0.217 | 0.0284 | -2.18 | -2.79 | -1.56 | -9.52 | 3.12 | 0.0229 |
| PFP-N | spi_JF | rain_mm_JFM | 0.687 | 0.2 | -2.31 | -2.91 | -1.7 | -10.6 | 2.04 | 0.0221 |
| PFP-N | spi_DJFMA | anom_DJFMA | 0.157 | 0.0651 | -2.21 | -2.82 | -1.59 | -9.87 | 2.78 | 0.0226 |
| PFP-N | spi_DJFMA | anom_JF | 0.0142 | 0.0948 | -2.29 | -2.9 | -1.66 | -9.29 | 3.37 | 0.0229 |
| PFP-N | anom_JF | rain_mm_JFM | 0.94 | 0.292 | -2.33 | -2.94 | -1.72 | -10.5 | 2.13 | 0.022 |
| PFP-N | anom_JF | rain_mm_DJFMA | 0.649 | 0.0958 | -2.3 | -2.91 | -1.68 | -10.2 | 2.49 | 0.0223 |
| PFP-N | spei_JF | dekcv_JFM | 0.482 | 4.34e-10 | -2.29 | -2.92 | -1.65 | -10.1 | 2.62 | 0.0305 |
| PFP-N | anom_JFM | rain_mm_JF | 0.0231 | 0.00518 | -2.36 | -3 | -1.71 | -10 | 2.69 | 0.0232 |
| PFP-N | dekcv_JFM | dekcv_DJFM | 0.000223 | 0.0201 | -2.08 | -2.62 | -1.53 | -9.08 | 3.63 | 0.0321 |
| PFP-N | spi_JF | rain_mm_DJFMA | 0.85 | 0.13 | -2.28 | -2.89 | -1.67 | -10.3 | 2.46 | 0.0222 |
| PFP-N | rain_mm_JF | rain_mm_DJFMA | 0.00459 | 0.00482 | -2.35 | -2.95 | -1.73 | -9.78 | 2.99 | 0.0239 |
| PFP-N | spi_JF | drydek_DJFM | 0.741 | 0.707 | -2.45 | -3.03 | -1.86 | -10.3 | 2.47 | 0.0218 |
| PFP-N | spi_JF | spi_DJFMA | 0.301 | 0.0546 | -2.29 | -2.9 | -1.66 | -9.42 | 3.39 | 0.0225 |
| PFP-N | rain_mm_JF | rain_mm_JFM | 0.0123 | 0.0391 | -2.41 | -3.01 | -1.8 | -10.1 | 2.67 | 0.0231 |
| PFP-N | rain_mm_DJFMA | dekcv_JFM | 0.26 | 7.49e-11 | -2.33 | -2.95 | -1.7 | -10.1 | 2.78 | 0.0307 |
| PFP-N | anom_JF | drydek_DJFM | 0.944 | 0.795 | -2.43 | -3.02 | -1.83 | -10.5 | 2.41 | 0.0217 |
| PFP-N | spi_JF | anom_JFM | 0.941 | 0.712 | -2.32 | -2.96 | -1.68 | -10.3 | 2.61 | 0.0217 |
| PFP-N | spi_JF | drydek_JFM | 0.638 | 0.549 | -2.49 | -3.13 | -1.85 | -10.3 | 2.69 | 0.0219 |
| PFP-N | anom_JF | drydek_JFM | 0.896 | 0.657 | -2.48 | -3.13 | -1.83 | -10.5 | 2.61 | 0.0218 |
| PFP-N | spi_JFM | rain_mm_DJFMA | 0.641 | 0.0975 | -2.29 | -2.93 | -1.65 | -10.6 | 2.5 | 0.0223 |
| PFP-N | anom_JF | anom_JFM | 0.473 | 0.3 | -2.36 | -2.99 | -1.72 | -10.2 | 2.93 | 0.0219 |
| PFP-N | spi_JFM | rain_mm_JF | 0.0446 | 0.0075 | -2.37 | -3.01 | -1.73 | -10.5 | 2.68 | 0.0231 |
| PFP-N | rain_mm_JFM | dekcv_JFM | 0.328 | 5.99e-11 | -2.38 | -3.01 | -1.74 | -10.6 | 2.64 | 0.0306 |
| PFP-N | drydek_JFM | drydek_DJFM | 0.788 | 0.989 | -2.48 | -3.08 | -1.87 | -10.7 | 2.6 | 0.0217 |
| PFP-N | anom_JFM | dekcv_JFM | 0.891 | 4.81e-11 | -2.39 | -3.06 | -1.72 | -10.4 | 3.01 | 0.0303 |
| PFP-N | spi_JFM | rain_mm_JFM | 0.218 | 0.0566 | -2.34 | -2.98 | -1.69 | -11 | 2.43 | 0.0223 |
| PFP-N | spi_JF | spi_JFM | 0.939 | 0.751 | -2.36 | -3 | -1.73 | -10.6 | 2.84 | 0.0217 |
| PFP-N | spi_JFM | anom_JF | 0.302 | 0.448 | -2.38 | -3.01 | -1.74 | -10.6 | 3.03 | 0.0219 |
| PFP-N | spi_JFM | dekcv_JFM | 0.818 | 3.21e-11 | -2.43 | -3.09 | -1.76 | -10.4 | 3.25 | 0.0303 |
| PFP-N | rain_mm_JF | dekcv_JFM | 0.0409 | 4.78e-11 | -2.4 | -3.03 | -1.77 | -11.3 | 2.51 | 0.0312 |
| PFP-N | spi_JFM | anom_JFM | 0.188 | 0.148 | -2.31 | -2.96 | -1.66 | -11 | 2.76 | 0.022 |
| PFP-N | dekcv_JFM | drydek_JFM | 1.22e-11 | 0.179 | -2.51 | -3.12 | -1.9 | -10.6 | 3.2 | 0.0312 |
| PFP-N | spi_JF | dekcv_JFM | 0.987 | 4.52e-11 | -2.44 | -3.08 | -1.8 | -10.9 | 3.18 | 0.0303 |
| PFP-N | anom_JF | dekcv_JFM | 0.875 | 5.51e-11 | -2.44 | -3.09 | -1.78 | -11.1 | 3.08 | 0.0303 |
| PFP-N | dekcv_JFM | drydek_DJFM | 3.39e-11 | 0.579 | -2.52 | -3.09 | -1.94 | -11.3 | 3.07 | 0.0305 |
| Yield | drydek_JFM | ai_NDJFMA | 0.032 | 0.000204 | -2.4 | -3.02 | -1.77 | -8.85 | -0.206 | 0.0356 |
| Yield | rain_mm_DJFMA | ai_NDJFMA | 0.0148 | 0.000616 | -1.97 | -2.6 | -1.34 | -8.35 | -0.888 | 0.0355 |
| Yield | rain_mm_JF | ai_NDJFMA | 3.83e-05 | 3.43e-06 | -2.15 | -2.76 | -1.53 | -9.73 | 0.0426 | 0.0371 |
| Yield | drydek_DJFM | ai_NDJFMA | 0.0619 | 0.000125 | -2.29 | -2.87 | -1.69 | -9.09 | -0.713 | 0.035 |
| Yield | spei_DJFMA | drydek_JFM | 0.038 | 0.0422 | -2.43 | -3.08 | -1.78 | -9.69 | 0.129 | 0.0336 |
| Yield | spi_DJFMA | spei_DJFMA | 5.69e-06 | 3.22e-06 | -2.02 | -2.64 | -1.4 | -8.67 | -1.19 | 0.0361 |
| Yield | spei_DJFMA | anom_DJFMA | 2.95e-05 | 6.06e-05 | -2.01 | -2.63 | -1.38 | -8.14 | -1.77 | 0.0352 |
| Yield | dekcv_JFM | ai_NDJFMA | 1.95e-06 | 0.0044 | -2.25 | -2.89 | -1.61 | -9.91 | -0.0641 | 0.0376 |
| Yield | spei_DJFMA | drydek_DJFM | 0.0391 | 0.158 | -2.26 | -2.89 | -1.63 | -9.54 | -0.448 | 0.0327 |
| Yield | spei_JF | ai_NDJFMA | 0.00392 | 1.95e-05 | -2.06 | -2.66 | -1.45 | -9.92 | -0.0782 | 0.0352 |
| Yield | rain_mm_JFM | ai_NDJFMA | 0.00663 | 0.000159 | -2 | -2.59 | -1.4 | -9.83 | -0.489 | 0.0358 |
| Yield | drydek_JFM | ai_JFM | 0.0443 | 0.000758 | -2.46 | -3.08 | -1.83 | -9.6 | -0.839 | 0.0353 |
| Yield | anom_JF | ai_NDJFMA | 5.19e-05 | 1.6e-07 | -2.19 | -2.8 | -1.57 | -10.4 | 0.16 | 0.0367 |
| Yield | spei_DJFMA | anom_JFM | 0.000109 | 0.000634 | -2.06 | -2.67 | -1.45 | -10.5 | -0.169 | 0.035 |
| Yield | dekcv_DJFM | ai_NDJFMA | 0.00398 | 0.0223 | -1.92 | -2.52 | -1.31 | -10 | -0.657 | 0.0357 |
| Yield | spei_JF | spei_DJFMA | 0.0246 | 0.0101 | -2.08 | -2.7 | -1.46 | -10.4 | 0.41 | 0.033 |
| Yield | rain_mm_JF | ai_JFM | 9.94e-07 | 1.33e-07 | -2.36 | -2.99 | -1.74 | -10.6 | -0.26 | 0.038 |
| Yield | spi_JF | ai_NDJFMA | 0.000305 | 3.77e-07 | -2.19 | -2.8 | -1.58 | -10.5 | 0.315 | 0.0362 |
| Yield | spei_DJFMA | dekcv_JFM | 0.271 | 7.13e-07 | -2.3 | -2.96 | -1.62 | -10.6 | 0.218 | 0.036 |
| Yield | spei_JFM | spei_DJFMA | 0.036 | 0.0103 | -2.14 | -2.77 | -1.51 | -11 | 0.0551 | 0.0328 |
| Yield | spei_DJFMA | rain_mm_JF | 0.0145 | 0.00138 | -2.14 | -2.77 | -1.51 | -10.7 | -0.371 | 0.0338 |
| Yield | rain_mm_DJFMA | drydek_JFM | 0.00644 | 0.0406 | -2.52 | -3.14 | -1.9 | -11 | -0.0622 | 0.0341 |
| Yield | spei_DJFMA | anom_JF | 0.000113 | 0.000439 | -2.19 | -2.81 | -1.56 | -10.3 | 0.793 | 0.0344 |
| Yield | ai_JFM | ai_NDJFMA | 0.215 | 0.164 | -2.08 | -2.7 | -1.46 | -10.5 | -0.647 | 0.034 |
| Yield | dekcv_JFM | ai_JFM | 5.29e-06 | 0.0172 | -2.32 | -2.97 | -1.68 | -10.7 | -0.506 | 0.0371 |
| Yield | spei_JFM | drydek_JFM | 0.276 | 0.0613 | -2.57 | -3.22 | -1.92 | -11.1 | -0.165 | 0.0329 |
| Yield | spei_DJFMA | dekcv_DJFM | 0.634 | 0.000496 | -1.96 | -2.59 | -1.32 | -10.9 | -0.353 | 0.0343 |
| Yield | spi_JFM | spei_DJFMA | 0.00215 | 0.000329 | -2.1 | -2.72 | -1.47 | -11.1 | 0.265 | 0.0344 |
| Yield | spei_JFM | ai_NDJFMA | 0.0284 | 2.69e-05 | -2.14 | -2.77 | -1.5 | -11.1 | -0.366 | 0.0347 |
| Yield | spi_DJFMA | drydek_DJFM | 0.275 | 0.248 | -2.42 | -3.03 | -1.8 | -11.3 | -0.191 | 0.0319 |
| Yield | rain_mm_DJFMA | dekcv_JFM | 0.0214 | 3.04e-07 | -2.35 | -2.98 | -1.71 | -11.5 | -0.0296 | 0.0367 |
| Yield | spi_JF | spei_DJFMA | 0.0019 | 0.000269 | -2.2 | -2.83 | -1.56 | -10.6 | 1.02 | 0.0338 |
| Yield | spi_DJFMA | drydek_JFM | 0.245 | 0.0479 | -2.57 | -3.21 | -1.92 | -11.3 | 0.349 | 0.0328 |
| Yield | drydek_DJFM | ai_JFM | 0.178 | 0.000929 | -2.33 | -2.92 | -1.74 | -10.4 | -1.27 | 0.0343 |
| Yield | anom_DJFMA | drydek_DJFM | 0.279 | 0.284 | -2.42 | -3.03 | -1.81 | -11.6 | -0.165 | 0.0318 |
| Yield | dekcv_DJFM | ai_JFM | 0.00242 | 0.0211 | -1.93 | -2.53 | -1.32 | -10.7 | -1.08 | 0.0356 |
| Yield | spei_DJFMA | rain_mm_JFM | 0.122 | 0.0498 | -2.11 | -2.72 | -1.49 | -11.2 | -0.616 | 0.0325 |
| Yield | spei_DJFMA | ai_NDJFMA | 0.335 | 0.000434 | -2.18 | -2.81 | -1.55 | -11.3 | -0.481 | 0.034 |
| Yield | rain_mm_JFM | drydek_JFM | 0.0487 | 0.0523 | -2.6 | -3.23 | -1.97 | -11.5 | -0.308 | 0.0334 |
| Yield | rain_mm_DJFMA | drydek_DJFM | 0.0044 | 0.138 | -2.4 | -2.98 | -1.82 | -11.3 | -0.554 | 0.0333 |
| Yield | spei_JF | ai_JFM | 0.00429 | 4.09e-05 | -2.26 | -2.85 | -1.66 | -11.6 | -0.404 | 0.0348 |
| Yield | anom_JFM | ai_NDJFMA | 0.00109 | 5.04e-07 | -2.2 | -2.84 | -1.56 | -11.6 | -0.397 | 0.036 |
| Yield | dekcv_DJFM | drydek_JFM | 4.05e-06 | 0.0184 | -2.26 | -2.85 | -1.66 | -11.6 | 0.414 | 0.0366 |
| Yield | anom_DJFMA | drydek_JFM | 0.277 | 0.0563 | -2.57 | -3.21 | -1.93 | -11.6 | 0.352 | 0.0328 |
| Yield | spi_DJFMA | dekcv_JFM | 0.537 | 1.86e-07 | -2.4 | -3.06 | -1.74 | -11.7 | 0.354 | 0.0356 |
| Yield | spi_JFM | ai_NDJFMA | 0.00258 | 8.52e-07 | -2.22 | -2.85 | -1.57 | -12 | -0.107 | 0.0358 |
| Yield | spei_JFM | dekcv_JFM | 0.627 | 3.61e-07 | -2.45 | -3.11 | -1.78 | -12 | 0.107 | 0.0356 |
| Yield | rain_mm_DJFMA | dekcv_DJFM | 0.0852 | 0.000539 | -1.97 | -2.56 | -1.37 | -11.5 | -0.646 | 0.0349 |
| Yield | spi_DJFMA | spei_JF | 0.213 | 0.0997 | -2.21 | -2.82 | -1.59 | -12 | 0.176 | 0.0319 |
| Yield | spi_DJFMA | dekcv_DJFM | 0.884 | 0.000119 | -2.03 | -2.65 | -1.41 | -11.9 | -0.251 | 0.0342 |
| Yield | spei_JFM | drydek_DJFM | 0.403 | 0.381 | -2.44 | -3.06 | -1.81 | -11.6 | -0.593 | 0.0318 |
| Yield | anom_JF | ai_JFM | 2.71e-06 | 9.73e-09 | -2.44 | -3.06 | -1.82 | -11.9 | -0.317 | 0.0371 |
| Yield | anom_DJFMA | ai_NDJFMA | 0.0036 | 2.31e-06 | -2.23 | -2.85 | -1.6 | -11.4 | -0.813 | 0.035 |
| Yield | spi_JF | ai_JFM | 2.26e-05 | 5.4e-08 | -2.41 | -3.02 | -1.79 | -12.2 | 0.051 | 0.0365 |
| Yield | anom_DJFMA | dekcv_JFM | 0.445 | 2.12e-07 | -2.39 | -3.05 | -1.73 | -12 | 0.27 | 0.0357 |
| Yield | spei_JF | rain_mm_DJFMA | 0.0688 | 0.005 | -2.19 | -2.79 | -1.59 | -12.1 | -0.103 | 0.0331 |
| Yield | spei_JF | anom_DJFMA | 0.149 | 0.326 | -2.21 | -2.82 | -1.6 | -12.2 | 0.114 | 0.0318 |
| Yield | spei_DJFMA | rain_mm_DJFMA | 0.805 | 0.081 | -2.15 | -2.78 | -1.53 | -11.8 | -0.504 | 0.0324 |
| Yield | rain_mm_JFM | dekcv_JFM | 0.0582 | 2.1e-07 | -2.43 | -3.08 | -1.78 | -12.1 | -0.197 | 0.0362 |
| Yield | spei_JFM | anom_JFM | 9.36e-07 | 3.55e-06 | -2.22 | -2.85 | -1.59 | -9.93 | -2.41 | 0.0358 |
| Yield | spei_JF | spei_JFM | 0.192 | 0.457 | -2.24 | -2.86 | -1.62 | -12.2 | -0.127 | 0.0317 |
| Yield | spei_JFM | dekcv_DJFM | 0.647 | 0.000163 | -2.02 | -2.64 | -1.39 | -11.9 | -0.477 | 0.0343 |
| Yield | spi_DJFMA | spei_JFM | 0.23 | 0.163 | -2.29 | -2.92 | -1.66 | -12.2 | -0.251 | 0.0315 |
| Yield | spei_JFM | anom_JF | 0.00321 | 0.00246 | -2.4 | -3.03 | -1.76 | -12.2 | 0.297 | 0.0328 |
| Yield | spi_DJFMA | ai_NDJFMA | 0.00688 | 2.47e-06 | -2.27 | -2.89 | -1.64 | -11.9 | -0.562 | 0.035 |
| Yield | anom_DJFMA | dekcv_DJFM | 0.668 | 0.000107 | -2.01 | -2.62 | -1.39 | -12.2 | -0.362 | 0.0343 |
| Yield | spei_JF | drydek_JFM | 0.62 | 0.186 | -2.58 | -3.21 | -1.95 | -12.5 | -0.0573 | 0.0325 |
| Yield | rain_mm_DJFMA | ai_JFM | 0.786 | 0.0223 | -2.18 | -2.79 | -1.57 | -11.3 | -1.24 | 0.0335 |
| Yield | rain_mm_JFM | ai_JFM | 0.00344 | 0.000272 | -2.07 | -2.66 | -1.48 | -10.2 | -2.36 | 0.0373 |
| Yield | spei_JFM | anom_DJFMA | 0.522 | 0.749 | -2.27 | -2.9 | -1.64 | -12.3 | -0.285 | 0.0313 |
| Yield | spei_DJFMA | ai_JFM | 0.98 | 0.00408 | -2.2 | -2.82 | -1.57 | -11.6 | -1.02 | 0.0335 |
| Yield | spei_JF | dekcv_DJFM | 0.235 | 7.76e-05 | -1.95 | -2.55 | -1.35 | -12.2 | -0.399 | 0.0346 |
| Yield | spi_JFM | spei_JFM | 7.18e-06 | 2.79e-06 | -2.19 | -2.81 | -1.57 | -10.8 | -1.91 | 0.0366 |
| Yield | spi_DJFMA | rain_mm_JF | 0.198 | 0.00274 | -2.28 | -2.9 | -1.65 | -12.4 | -0.379 | 0.0328 |
| Yield | anom_DJFMA | rain_mm_JF | 0.155 | 0.00222 | -2.3 | -2.92 | -1.67 | -12.5 | -0.255 | 0.0328 |
| Yield | rain_mm_JF | rain_mm_DJFMA | 0.000288 | 0.000251 | -2.35 | -2.96 | -1.73 | -12.4 | 0.449 | 0.0348 |
| Yield | rain_mm_JFM | dekcv_DJFM | 0.0752 | 0.000163 | -1.99 | -2.6 | -1.38 | -12 | -0.82 | 0.0348 |
| Yield | dekcv_DJFM | drydek_DJFM | 2.6e-07 | 0.0259 | -2.14 | -2.71 | -1.56 | -12.8 | -0.0516 | 0.036 |
| Yield | spi_DJFMA | anom_DJFMA | 0.721 | 0.623 | -2.26 | -2.88 | -1.63 | -12.7 | -0.174 | 0.0312 |
| Yield | spi_JF | spei_JFM | 0.0144 | 0.00958 | -2.39 | -3.03 | -1.75 | -12.3 | 0.538 | 0.0323 |
| Yield | dekcv_JFM | dekcv_DJFM | 0.00034 | 0.0374 | -2.28 | -2.82 | -1.74 | -11.7 | 1.24 | 0.0368 |
| Yield | rain_mm_JFM | rain_mm_DJFMA | 0.0358 | 0.0155 | -2.22 | -2.81 | -1.62 | -12.8 | -0.146 | 0.0333 |
| Yield | rain_mm_JFM | drydek_DJFM | 0.0553 | 0.327 | -2.47 | -3.06 | -1.88 | -12.2 | -0.721 | 0.0324 |
| Yield | rain_mm_JF | rain_mm_JFM | 0.00317 | 0.0463 | -2.42 | -3.04 | -1.8 | -12.9 | -0.0347 | 0.0332 |
| Yield | spi_DJFMA | anom_JFM | 0.011 | 0.026 | -2.26 | -2.88 | -1.64 | -12.8 | 0.196 | 0.0325 |
| Yield | spei_JF | drydek_DJFM | 0.518 | 0.69 | -2.41 | -2.99 | -1.82 | -12.5 | -0.473 | 0.0317 |
| Yield | spi_JF | dekcv_DJFM | 0.352 | 3.63e-05 | -2.08 | -2.68 | -1.48 | -13 | -0.142 | 0.0345 |
| Yield | spei_JFM | rain_mm_DJFMA | 0.339 | 0.00766 | -2.25 | -2.88 | -1.6 | -12.7 | -0.379 | 0.0326 |
| Yield | spi_JFM | dekcv_DJFM | 0.774 | 4.86e-05 | -2.11 | -2.74 | -1.48 | -13.1 | -0.0366 | 0.0343 |
| Yield | spei_JF | dekcv_JFM | 0.373 | 8.33e-07 | -2.44 | -3.07 | -1.8 | -12.9 | 0.238 | 0.0357 |
| Yield | spei_JF | rain_mm_JFM | 0.336 | 0.199 | -2.26 | -2.85 | -1.66 | -12.6 | -0.58 | 0.032 |
| Yield | rain_mm_JF | dekcv_DJFM | 0.00568 | 6.5e-05 | -1.99 | -2.59 | -1.39 | -12.3 | -0.913 | 0.0356 |
| Yield | spi_DJFMA | anom_JF | 0.00845 | 0.0087 | -2.33 | -2.95 | -1.7 | -12.5 | 0.816 | 0.0326 |
| Yield | anom_JF | dekcv_DJFM | 0.167 | 2.95e-05 | -2.08 | -2.68 | -1.46 | -13.1 | -0.193 | 0.0348 |
| Yield | spei_JFM | rain_mm_JF | 0.365 | 0.0063 | -2.32 | -2.96 | -1.68 | -12.7 | -0.64 | 0.0326 |
| Yield | rain_mm_JF | drydek_JFM | 0.0409 | 0.171 | -2.57 | -3.19 | -1.96 | -12.8 | -0.524 | 0.0333 |
| Yield | spi_JF | spei_JF | 1.48e-05 | 8.36e-06 | -2.35 | -2.98 | -1.71 | -12.5 | -0.825 | 0.0367 |
| Yield | rain_mm_JF | dekcv_JFM | 0.0036 | 2.71e-07 | -2.45 | -3.09 | -1.8 | -13 | -0.348 | 0.0369 |
| Yield | spi_JFM | drydek_JFM | 0.827 | 0.0652 | -2.71 | -3.37 | -2.05 | -12.9 | 0.504 | 0.0324 |
| Yield | dekcv_JFM | drydek_DJFM | 4.23e-07 | 0.559 | -2.65 | -3.22 | -2.07 | -13 | 0.435 | 0.0358 |
| Yield | spi_JFM | drydek_DJFM | 0.98 | 0.371 | -2.6 | -3.22 | -1.97 | -13.4 | 0.103 | 0.0314 |
| Yield | spi_JF | spi_DJFMA | 0.0362 | 0.0196 | -2.34 | -2.96 | -1.7 | -12.5 | 0.912 | 0.0321 |
| Yield | spi_DJFMA | rain_mm_JFM | 0.778 | 0.0613 | -2.29 | -2.9 | -1.68 | -13 | -0.478 | 0.0318 |
| Yield | anom_DJFMA | rain_mm_JFM | 0.706 | 0.0568 | -2.29 | -2.9 | -1.68 | -13.1 | -0.441 | 0.0318 |
| Yield | spi_JFM | spi_DJFMA | 0.0572 | 0.0222 | -2.28 | -2.9 | -1.65 | -13 | 0.478 | 0.0322 |
| Yield | anom_JFM | dekcv_DJFM | 0.522 | 4.2e-05 | -2.12 | -2.75 | -1.49 | -13.4 | -0.114 | 0.0344 |
| Yield | anom_JF | rain_mm_DJFMA | 0.00194 | 5.98e-05 | -2.36 | -2.98 | -1.74 | -13.1 | 0.447 | 0.0341 |
| Yield | anom_DJFMA | ai_JFM | 0.184 | 0.000145 | -2.3 | -2.92 | -1.68 | -12.3 | -1.31 | 0.0339 |
| Yield | anom_JFM | anom_DJFMA | 0.0366 | 0.0141 | -2.26 | -2.87 | -1.64 | -13.1 | 0.473 | 0.0325 |
| Yield | spi_JF | drydek_DJFM | 0.878 | 0.507 | -2.59 | -3.17 | -2.01 | -13.6 | 0.0266 | 0.0314 |
| Yield | spi_JFM | spei_JF | 0.523 | 0.13 | -2.32 | -2.94 | -1.7 | -13.6 | -0.053 | 0.0317 |
| Yield | anom_JFM | drydek_DJFM | 0.975 | 0.393 | -2.61 | -3.23 | -1.98 | -13.5 | 0.094 | 0.0314 |
| Yield | spi_DJFMA | ai_JFM | 0.255 | 0.000168 | -2.3 | -2.92 | -1.68 | -12.5 | -1.18 | 0.0338 |
| Yield | anom_JFM | drydek_JFM | 0.918 | 0.0734 | -2.72 | -3.38 | -2.07 | -13.2 | 0.508 | 0.0324 |
| Yield | spi_JF | rain_mm_DJFMA | 0.0113 | 0.000173 | -2.35 | -2.96 | -1.74 | -13.2 | 0.492 | 0.0336 |
| Yield | spi_JF | anom_DJFMA | 0.067 | 0.0323 | -2.33 | -2.96 | -1.7 | -12.8 | 0.905 | 0.0319 |
| Yield | anom_DJFMA | rain_mm_DJFMA | 0.336 | 0.00432 | -2.3 | -2.92 | -1.68 | -13.3 | -0.45 | 0.0325 |
| Yield | drydek_JFM | drydek_DJFM | 0.056 | 0.718 | -2.69 | -3.29 | -2.1 | -13.2 | 0.556 | 0.0325 |
| Yield | spei_JFM | rain_mm_JFM | 0.975 | 0.151 | -2.31 | -2.94 | -1.67 | -13.1 | -0.629 | 0.0317 |
| Yield | anom_JF | rain_mm_JFM | 0.0203 | 0.0106 | -2.46 | -3.07 | -1.84 | -13.7 | 0.0922 | 0.0327 |
| Yield | anom_JF | drydek_DJFM | 0.667 | 0.55 | -2.58 | -3.17 | -1.99 | -13.7 | -0.0248 | 0.0315 |
| Yield | anom_JF | anom_DJFMA | 0.0111 | 0.00887 | -2.34 | -2.97 | -1.71 | -12.7 | 1.02 | 0.0325 |
| Yield | spi_JFM | dekcv_JFM | 0.966 | 1.37e-07 | -2.55 | -3.23 | -1.88 | -13.2 | 0.573 | 0.0354 |
| Yield | rain_mm_JF | drydek_DJFM | 0.028 | 0.689 | -2.45 | -3.02 | -1.87 | -13 | -0.848 | 0.0326 |
| Yield | spi_JF | rain_mm_JFM | 0.0979 | 0.0214 | -2.44 | -3.05 | -1.83 | -13.8 | 0.107 | 0.0323 |
| Yield | spei_JF | anom_JFM | 0.139 | 0.503 | -2.33 | -2.95 | -1.71 | -13.5 | -0.365 | 0.0317 |
| Yield | spi_JF | drydek_JFM | 0.986 | 0.108 | -2.73 | -3.35 | -2.11 | -13.5 | 0.456 | 0.0323 |
| Yield | spi_DJFMA | rain_mm_DJFMA | 0.376 | 0.00325 | -2.33 | -2.95 | -1.7 | -13.6 | -0.342 | 0.0326 |
| Yield | anom_JFM | rain_mm_DJFMA | 0.0259 | 0.000201 | -2.35 | -2.99 | -1.7 | -13.9 | -0.115 | 0.0335 |
| Yield | dekcv_JFM | drydek_JFM | 4.3e-06 | 0.178 | -2.73 | -3.34 | -2.13 | -13.2 | 0.789 | 0.0367 |
| Yield | spei_JFM | ai_JFM | 0.0151 | 7.54e-06 | -2.34 | -2.98 | -1.69 | -13.3 | -0.784 | 0.0347 |
| Yield | anom_JF | drydek_JFM | 0.884 | 0.129 | -2.73 | -3.36 | -2.1 | -13.7 | 0.403 | 0.0324 |
| Yield | spi_JFM | anom_DJFMA | 0.176 | 0.0569 | -2.28 | -2.9 | -1.66 | -13.5 | 0.565 | 0.0318 |
| Yield | spi_JF | dekcv_JFM | 0.531 | 1.43e-07 | -2.57 | -3.21 | -1.92 | -13.6 | 0.559 | 0.0356 |
| Yield | anom_JFM | dekcv_JFM | 0.777 | 1.43e-07 | -2.57 | -3.25 | -1.9 | -13.6 | 0.543 | 0.0355 |
| Yield | spei_JF | rain_mm_JF | 0.653 | 0.0167 | -2.35 | -2.94 | -1.75 | -13.3 | -0.909 | 0.0324 |
| Yield | anom_JF | dekcv_JFM | 0.242 | 1.47e-07 | -2.56 | -3.22 | -1.9 | -13.8 | 0.495 | 0.0359 |
| Yield | spi_JFM | rain_mm_DJFMA | 0.0438 | 0.00023 | -2.36 | -3 | -1.71 | -14.2 | 0.0907 | 0.0334 |
| Yield | spi_JFM | anom_JFM | 0.454 | 0.388 | -2.45 | -3.1 | -1.79 | -14.3 | 0.0121 | 0.0311 |
| Yield | spei_JF | anom_JF | 2.28e-07 | 4.45e-07 | -2.47 | -3.08 | -1.85 | -12.2 | -2.19 | 0.0362 |
| Yield | anom_JFM | ai_JFM | 0.000137 | 4.45e-08 | -2.39 | -3.03 | -1.74 | -13.1 | -1.26 | 0.0366 |
| Yield | anom_JFM | rain_mm_JF | 0.298 | 0.00156 | -2.45 | -3.09 | -1.8 | -14.1 | -0.342 | 0.0327 |
| Yield | spi_JF | anom_JF | 0.0594 | 0.0308 | -2.4 | -3.03 | -1.77 | -13.9 | -0.67 | 0.032 |
| Yield | spi_JFM | rain_mm_JF | 0.343 | 0.00185 | -2.43 | -3.07 | -1.78 | -14.3 | -0.316 | 0.0326 |
| Yield | spi_JFM | ai_JFM | 0.000318 | 9.7e-08 | -2.4 | -3.04 | -1.75 | -13.8 | -0.844 | 0.0364 |
| Yield | spi_JF | anom_JFM | 0.517 | 0.807 | -2.48 | -3.12 | -1.84 | -14.4 | 0.351 | 0.0311 |
| Yield | spi_JF | rain_mm_JF | 0.0352 | 3.2e-05 | -2.48 | -3.09 | -1.87 | -14.7 | -0.259 | 0.0336 |
| Yield | anom_JF | rain_mm_JF | 0.0412 | 0.000129 | -2.52 | -3.13 | -1.9 | -14.3 | -0.606 | 0.0333 |
| Yield | spi_JF | spi_JFM | 0.289 | 0.493 | -2.48 | -3.12 | -1.84 | -14.4 | 0.613 | 0.0312 |
| Yield | anom_JFM | rain_mm_JFM | 0.0469 | 0.00191 | -2.49 | -3.14 | -1.84 | -14.7 | -0.277 | 0.0327 |
| Yield | spi_JFM | anom_JF | 0.204 | 0.0643 | -2.48 | -3.12 | -1.84 | -14.4 | 0.7 | 0.0315 |
| Yield | anom_JF | anom_JFM | 0.118 | 0.346 | -2.5 | -3.13 | -1.85 | -14.4 | 0.644 | 0.0314 |
| Yield | spi_JFM | rain_mm_JFM | 0.0381 | 0.000912 | -2.51 | -3.16 | -1.85 | -15.3 | -0.0509 | 0.0327 |

**Table A-W3_round_residuals.**  File `tables/W3_round_residuals.csv`, 38 rows.

| outcome | index | resid 2010 | resid 2016 | resid 2019 | resid 2024 | resid 2013 |
|---|---|---|---|---|---|---|
| PFP-N | none | -2.83 | -11.1 | 9.53 | 2.55 | 0.571 |
| PFP-N | spi_JF | -3.09 | -10.7 | 8.75 | 2.5 | 0.911 |
| PFP-N | spi_JFM | -3.22 | -10.6 | 8.02 | 2.69 | 1.06 |
| PFP-N | spi_DJFMA | -2.92 | -9.42 | 6.03 | 2.68 | 1.01 |
| PFP-N | spei_JF | -3.38 | -9.04 | 9.7 | 1.7 | 0.695 |
| PFP-N | spei_JFM | -4.32 | -8.17 | 7.65 | 1.84 | 1.47 |
| PFP-N | spei_DJFMA | -2.98 | -7.24 | 4.18 | 2.37 | 0.865 |
| PFP-N | anom_JF | -2.93 | -10.8 | 9.58 | 2.44 | 0.617 |
| PFP-N | anom_JFM | -3.49 | -10.2 | 8.4 | 2.46 | 1.1 |
| PFP-N | anom_DJFMA | -2.93 | -8.94 | 6.05 | 2.54 | 0.87 |
| PFP-N | rain_mm_JF | -2.69 | -10.7 | 12 | 1.87 | 0.173 |
| PFP-N | rain_mm_JFM | -3.53 | -10.4 | 10.1 | 2.02 | 0.913 |
| PFP-N | rain_mm_DJFMA | -3.07 | -9.93 | 8.54 | 2.19 | 0.66 |
| PFP-N | dekcv_JFM | 1.41 | -10.9 | 7.46 | 3.15 | -2.1 |
| PFP-N | dekcv_DJFM | 1.25 | -8.81 | 5.92 | 2.19 | -1.72 |
| PFP-N | drydek_JFM | -2.62 | -10.8 | 10.2 | 2.59 | 0.022 |
| PFP-N | drydek_DJFM | -3.13 | -10.7 | 10.4 | 2.44 | 0.452 |
| PFP-N | ai_JFM | -3.97 | -8.51 | 9.48 | 1.44 | 0.841 |
| PFP-N | ai_NDJFMA | -3.6 | -7.88 | 6.6 | 1.91 | 0.665 |
| Yield | none | -3.65 | -14.2 | 9.04 | 0.278 | 7.72 |
| Yield | spi_JF | -3.4 | -14.3 | 11 | 0.0628 | 7.05 |
| Yield | spi_JFM | -3.47 | -14.4 | 9.74 | 0.214 | 7.48 |
| Yield | spi_DJFMA | -3.74 | -12.7 | 8.08 | -0.0378 | 7.56 |
| Yield | spei_JF | -3.75 | -12.9 | 11.2 | -0.448 | 7.01 |
| Yield | spei_JFM | -4.39 | -12.5 | 9.71 | -0.488 | 7.73 |
| Yield | spei_DJFMA | -3.79 | -10.9 | 6.78 | -0.268 | 7.3 |
| Yield | anom_JF | -3.21 | -14.4 | 11.5 | 0.0221 | 6.91 |
| Yield | anom_JFM | -3.37 | -14.6 | 10.2 | 0.185 | 7.36 |
| Yield | anom_DJFMA | -3.73 | -12.9 | 8.5 | -0.0602 | 7.57 |
| Yield | rain_mm_JF | -3.56 | -13.5 | 12.7 | -0.784 | 7.17 |
| Yield | rain_mm_JFM | -4.58 | -13.3 | 10.4 | -0.555 | 8.12 |
| Yield | rain_mm_DJFMA | -4.01 | -12.6 | 8.34 | -0.386 | 7.75 |
| Yield | dekcv_JFM | -0.603 | -13 | 7.89 | 0.586 | 4.85 |
| Yield | dekcv_DJFM | -1.24 | -12.3 | 7.17 | -0.11 | 5.91 |
| Yield | drydek_JFM | -3.1 | -13.4 | 11 | 0.389 | 6.13 |
| Yield | drydek_DJFM | -4.34 | -13.3 | 10.9 | 0.0274 | 7.41 |
| Yield | ai_JFM | -4.93 | -11.4 | 9.37 | -1.05 | 7.97 |
| Yield | ai_NDJFMA | -4.52 | -10.7 | 5.8 | -0.451 | 7.81 |

**Table A-W4_sdmtmb_weather.**  File `tables/W4_sdmtmb_weather.csv`, 30 rows.

| term | estimate | std.error | conf.low | conf.high | outcome | index | design | pct | pct low | pct high | sanity |
|---|---|---|---|---|---|---|---|---|---|---|---|
| z_spei_JFM | 0.00339 | 0.0142 | -0.0244 | 0.0312 | PFP-N | spei_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| q_spei_JFM | -0.0136 | 0.00967 | -0.0325 | 0.00538 | PFP-N | spei_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0217 | 0.00184 | -0.0253 | -0.0181 | PFP-N | spei_JFM | linear time + spatial field | -2.14 | -2.5 | -1.79 | TRUE |
| z_spei_JFM | 0.041 | 0.0126 | 0.0164 | 0.0657 | PFP-N | spei_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| q_spei_JFM | -0.0144 | 0.00859 | -0.0313 | 0.00242 | PFP-N | spei_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| z_ai_NDJFMA | -0.000783 | 0.0162 | -0.0325 | 0.0309 | PFP-N | ai_NDJFMA | round FE + spatial field | NA | NA | NA | TRUE |
| q_ai_NDJFMA | -0.0202 | 0.00784 | -0.0355 | -0.00478 | PFP-N | ai_NDJFMA | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0212 | 0.00178 | -0.0247 | -0.0177 | PFP-N | ai_NDJFMA | linear time + spatial field | -2.1 | -2.44 | -1.76 | TRUE |
| z_ai_NDJFMA | 0.0581 | 0.0131 | 0.0325 | 0.0838 | PFP-N | ai_NDJFMA | linear time + spatial field | NA | NA | NA | TRUE |
| q_ai_NDJFMA | -0.0313 | 0.00759 | -0.0461 | -0.0164 | PFP-N | ai_NDJFMA | linear time + spatial field | NA | NA | NA | TRUE |
| z_ai_JFM | 0.0195 | 0.0141 | -0.00809 | 0.0471 | PFP-N | ai_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| q_ai_JFM | -0.0253 | 0.00681 | -0.0386 | -0.0119 | PFP-N | ai_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0217 | 0.00176 | -0.0251 | -0.0182 | PFP-N | ai_JFM | linear time + spatial field | -2.15 | -2.48 | -1.81 | TRUE |
| z_ai_JFM | 0.0547 | 0.0129 | 0.0294 | 0.08 | PFP-N | ai_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| q_ai_JFM | -0.0254 | 0.00647 | -0.0381 | -0.0127 | PFP-N | ai_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| z_spei_JFM | -0.00997 | 0.0142 | -0.0378 | 0.0178 | Yield | spei_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| q_spei_JFM | -0.0129 | 0.00965 | -0.0318 | 0.00605 | Yield | spei_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0229 | 0.00184 | -0.0265 | -0.0193 | Yield | spei_JFM | linear time + spatial field | -2.26 | -2.62 | -1.91 | TRUE |
| z_spei_JFM | 0.0241 | 0.0126 | -0.000532 | 0.0488 | Yield | spei_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| q_spei_JFM | -0.0183 | 0.00859 | -0.0351 | -0.00143 | Yield | spei_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| z_ai_NDJFMA | 0.0397 | 0.0163 | 0.00782 | 0.0716 | Yield | ai_NDJFMA | round FE + spatial field | NA | NA | NA | TRUE |
| q_ai_NDJFMA | -0.0268 | 0.00785 | -0.0422 | -0.0114 | Yield | ai_NDJFMA | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0209 | 0.00178 | -0.0244 | -0.0174 | Yield | ai_NDJFMA | linear time + spatial field | -2.07 | -2.41 | -1.73 | TRUE |
| z_ai_NDJFMA | 0.0747 | 0.0131 | 0.049 | 0.1 | Yield | ai_NDJFMA | linear time + spatial field | NA | NA | NA | TRUE |
| q_ai_NDJFMA | -0.0394 | 0.00759 | -0.0543 | -0.0245 | Yield | ai_NDJFMA | linear time + spatial field | NA | NA | NA | TRUE |
| z_ai_JFM | 0.046 | 0.0141 | 0.0183 | 0.0737 | Yield | ai_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| q_ai_JFM | -0.0311 | 0.0068 | -0.0445 | -0.0178 | Yield | ai_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0215 | 0.00176 | -0.025 | -0.0181 | Yield | ai_JFM | linear time + spatial field | -2.13 | -2.47 | -1.79 | TRUE |
| z_ai_JFM | 0.0699 | 0.0129 | 0.0446 | 0.0953 | Yield | ai_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| q_ai_JFM | -0.0341 | 0.00647 | -0.0468 | -0.0215 | Yield | ai_JFM | linear time + spatial field | NA | NA | NA | TRUE |

**Table A-W5_rf_cv.**  File `tables/W5_rf_cv.csv`, 12 rows.

| outcome | features | cv | rmse | r2 |
|---|---|---|---|---|
| PFP-N | all | spatial blocks | 0.932 | 0.0488 |
| PFP-N | all | leave one round out | 0.961 | -0.0122 |
| PFP-N | no_weather | spatial blocks | 0.932 | 0.0475 |
| PFP-N | no_weather | leave one round out | 0.94 | 0.0312 |
| PFP-N | no_year | spatial blocks | 0.933 | 0.0461 |
| PFP-N | no_year | leave one round out | NA | NA |
| Yield | all | spatial blocks | 0.921 | 0.047 |
| Yield | all | leave one round out | 0.94 | 0.00734 |
| Yield | no_weather | spatial blocks | 0.92 | 0.0506 |
| Yield | no_weather | leave one round out | 0.935 | 0.0184 |
| Yield | no_year | spatial blocks | 0.923 | 0.0432 |
| Yield | no_year | leave one round out | NA | NA |

**Table A-W5_rf_shap_importance.**  File `tables/W5_rf_shap_importance.csv`, 50 rows.

| outcome | feature | mean abs shap |
|---|---|---|
| PFP-N | Y | 0.0907 |
| PFP-N | X | 0.0519 |
| PFP-N | wave | 0.0379 |
| PFP-N | dekcv_JFM | 0.0344 |
| PFP-N | dekcv_DJFM | 0.0277 |
| PFP-N | OM_used | 0.0244 |
| PFP-N | gdd_100 | 0.0238 |
| PFP-N | anom_JF | 0.0235 |
| PFP-N | spei_DJFMA | 0.0224 |
| PFP-N | ai_JFM | 0.0203 |
| PFP-N | spei_JF | 0.0192 |
| PFP-N | spei_JFM | 0.0185 |
| PFP-N | rain_mm_DJFMA | 0.0181 |
| PFP-N | rain_mm_JF | 0.018 |
| PFP-N | spi_JF | 0.0173 |
| PFP-N | ai_NDJFMA | 0.0139 |
| PFP-N | rain_mm_JFM | 0.0129 |
| PFP-N | anom_DJFMA | 0.0123 |
| PFP-N | anom_JFM | 0.0116 |
| PFP-N | spi_JFM | 0.0115 |
| PFP-N | spi_DJFMA | 0.0113 |
| PFP-N | improved | 0.00832 |
| PFP-N | plant_period | 0.00821 |
| PFP-N | drydek_JFM | 0.00702 |
| PFP-N | drydek_DJFM | 0.00672 |
| Yield | Y | 0.0649 |
| Yield | X | 0.064 |
| Yield | improved | 0.0628 |
| Yield | wave | 0.0553 |
| Yield | ai_JFM | 0.0368 |
| Yield | ai_NDJFMA | 0.0334 |
| Yield | gdd_100 | 0.0282 |
| Yield | dekcv_DJFM | 0.0236 |
| Yield | dekcv_JFM | 0.0232 |
| Yield | spei_JFM | 0.0211 |
| Yield | spei_DJFMA | 0.0176 |
| Yield | rain_mm_DJFMA | 0.0139 |
| Yield | spei_JF | 0.0132 |
| Yield | anom_JF | 0.0128 |
| Yield | rain_mm_JFM | 0.0124 |
| Yield | spi_JFM | 0.012 |
| Yield | anom_JFM | 0.0119 |
| Yield | spi_JF | 0.0115 |
| Yield | rain_mm_JF | 0.0112 |
| Yield | anom_DJFMA | 0.0107 |
| Yield | spi_DJFMA | 0.0101 |
| Yield | drydek_JFM | 0.01 |
| Yield | plant_period | 0.0076 |
| Yield | drydek_DJFM | 0.00744 |
| Yield | OM_used | 0.00529 |

**Table A-W5_rf_shap_year.**  File `tables/W5_rf_shap_year.csv`, 10 rows.

| outcome | wave | year effect pct | weather effect pct | n |
|---|---|---|---|---|
| PFP-N | 2010 | 5.74 | 8.96 | 447 |
| PFP-N | 2013 | 3.01 | 3.95 | 189 |
| PFP-N | 2016 | -3 | -9.39 | 275 |
| PFP-N | 2019 | -1.18 | 4.34 | 181 |
| PFP-N | 2024 | -3.3 | -6.76 | 408 |
| Yield | 2010 | 7.28 | 6.54 | 423 |
| Yield | 2013 | 6.64 | 7.64 | 215 |
| Yield | 2016 | -3.87 | -8.64 | 267 |
| Yield | 2019 | -1.87 | 6.07 | 187 |
| Yield | 2024 | -5.68 | -5.59 | 408 |


\newpage

# Annex B. All figures and maps

[[FIG:figures/Fig1_data_map.png|160]]

**Figure A-Fig1_data_map.** File `figures/Fig1_data_map.png`.

[[FIG:figures/Fig2_descriptive_maps.png|160]]

**Figure A-Fig2_descriptive_maps.** File `figures/Fig2_descriptive_maps.png`.

[[FIG:figures/Fig3_pfpn_by_wave.png|160]]

**Figure A-Fig3_pfpn_by_wave.** File `figures/Fig3_pfpn_by_wave.png`.

[[FIG:figures/Fig4_local_trend_and_checks.png|160]]

**Figure A-Fig4_local_trend_and_checks.** File `figures/Fig4_local_trend_and_checks.png`.

[[FIG:figures/Fig5_variance_decomposition.png|160]]

**Figure A-Fig5_variance_decomposition.** File `figures/Fig5_variance_decomposition.png`.

[[FIG:figures/Fig6_robustness_ladder.png|160]]

**Figure A-Fig6_robustness_ladder.** File `figures/Fig6_robustness_ladder.png`.

[[FIG:figures/Fig7_mixing_sources.png|160]]

**Figure A-Fig7_mixing_sources.** File `figures/Fig7_mixing_sources.png`.

[[FIG:figures/Fig8_agronomic_efficiency.png|160]]

**Figure A-Fig8_agronomic_efficiency.** File `figures/Fig8_agronomic_efficiency.png`.

[[FIG:figures/report/RC_trend2050.png|160]]

**Figure A-RC_trend2050.** File `figures/report/RC_trend2050.png`.

[[FIG:figures/supplement/FigS1_harvest_conversion_route.png|160]]

**Figure A-FigS1_harvest_conversion_route.** File `figures/supplement/FigS1_harvest_conversion_route.png`.

[[FIG:figures/supplement/FigS2_unshelled_by_unit.png|160]]

**Figure A-FigS2_unshelled_by_unit.** File `figures/supplement/FigS2_unshelled_by_unit.png`.

[[FIG:figures/supplement/FigS3_shelling_ratio_evidence.png|160]]

**Figure A-FigS3_shelling_ratio_evidence.** File `figures/supplement/FigS3_shelling_ratio_evidence.png`.

[[FIG:figures/supplement/FigS4_shelling_sensitivity_full.png|160]]

**Figure A-FigS4_shelling_sensitivity_full.** File `figures/supplement/FigS4_shelling_sensitivity_full.png`.

[[FIG:figures/supplement/FigS5_heaping.png|160]]

**Figure A-FigS5_heaping.** File `figures/supplement/FigS5_heaping.png`.

[[FIG:figures/supplement/FigS6_yield_and_N_rate.png|160]]

**Figure A-FigS6_yield_and_N_rate.** File `figures/supplement/FigS6_yield_and_N_rate.png`.

[[FIG:figures/supplement/FigS7_spatial_surface.png|160]]

**Figure A-FigS7_spatial_surface.** File `figures/supplement/FigS7_spatial_surface.png`.

[[FIG:figures/supplement/FigS8_ae_balance.png|160]]

**Figure A-FigS8_ae_balance.** File `figures/supplement/FigS8_ae_balance.png`.

[[FIG:figures/supplement/FigS9_implied_ratio_by_unit.png|160]]

**Figure A-FigS9_implied_ratio_by_unit.** File `figures/supplement/FigS9_implied_ratio_by_unit.png`.

[[FIG:figures/supplement/SR1_yield_unfertilised.png|160]]

**Figure A-SR1_yield_unfertilised.** File `figures/supplement/SR1_yield_unfertilised.png`.

[[FIG:figures/supplement/SR2_ae_spatial.png|160]]

**Figure A-SR2_ae_spatial.** File `figures/supplement/SR2_ae_spatial.png`.

[[FIG:figures/supplement/SR3_weather_retest.png|160]]

**Figure A-SR3_weather_retest.** File `figures/supplement/SR3_weather_retest.png`.

[[FIG:figures/supplement/SR4_rf_shap.png|160]]

**Figure A-SR4_rf_shap.** File `figures/supplement/SR4_rf_shap.png`.

[[FIG:figures/supplement/SR5_controlled_trend.png|160]]

**Figure A-SR5_controlled_trend.** File `figures/supplement/SR5_controlled_trend.png`.

[[FIG:figures/supplement/SR6_response_curves.png|160]]

**Figure A-SR6_response_curves.** File `figures/supplement/SR6_response_curves.png`.


# References

[[REFERENCES]]
