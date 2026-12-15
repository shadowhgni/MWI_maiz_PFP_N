% style: elsevier
% title: Personal report
% wordcount:

**Personal working report, not for circulation. 14 December 2026, 23h (adds Section 0b, answers to the review of the 20h draft; Sections 0.1–0.6 are the 17h round; the round of 13 December follows from Section 1).**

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

**Two scales: log yield (manuscript) and additive yield (this report only), 14 December 17h.** The table and contrasts above are from the model of yield itself (additive). In that model the year term is a fixed number of kg/ha per decade (−271), so moving the year to 2050 (t = 3.3 decades) lowers every curve by about 900 kg/ha. At N = 0 the predicted yield then falls below zero in the North and South, which cannot happen. As you agreed, the manuscript figure (SR6) now uses the same predictors for **log(yield)**:

log(yield) = b0 + b1·N + b2·N²/100 + b3·R + b4·R² + b5·CV + b6·N·R/100 + b7·N·CV/100 + b8·improved + b9·OM_used + b10·log(area) + b11·t + ω(s) + ζ(s)·N + ε

```r
m_log <- sdmTMB::sdmTMB(log(yield) ~ N + N2 + R + R2 + CV + NR + NCV + improved + OM_used + log_area + t,
                        data = d, mesh = mesh, spatial = "on", spatial_varying = ~ 0 + N)
```

Here each coefficient is a proportional change. The year term is −0.249 per decade, so exp(−0.249) − 1 = **−22% per decade**. Predictions are turned back into kg/ha per plot as exp(η + σ²/2), the mean of a log-normal (η = the linear predictor, σ = the residual SD), and then averaged over the plots of the area. The CV model choice (M3) was made on additive yield and was not redone for log yield. `sanity()` gives the same large-SE warnings (intercept, CV, N × CV) on both scales. Config `response: curve_scale: log`; files `RC2_coefficients.csv`, `RC3_curves.csv`, `RC4_mechanisms.csv` (log) and the same names with `_additive`.

| Area | Season | Now, N = 0 | Now, N = 120 | 2050, N = 0 | 2050, N = 120 |
|---|---|---|---|---|---|
| North | no El Niño | 881 | 2,228 | 388 | 981 |
| | El Niño | 832 | 2,205 | 366 | 970 |
| Central | no El Niño | 1,143 | 3,311 | 503 | 1,455 |
| | El Niño | 1,098 | 3,292 | 482 | 1,447 |
| South | no El Niño | 749 | 1,852 | 331 | 817 |
| | El Niño | 686 | 1,803 | 302 | 796 |

El Niño minus no El Niño at N = 0 (log model): North −49 kg/ha (−64 to −36), Central −46 (−67 to −24), South −64 (−85 to −43). AE-N at 60 kg N: no change (−0.1 to 0.0). In 2050 every curve is at about 44% of today's (0.78^3.3), both its level and its slope. AE-N at 60 kg N falls by 5–9 kg/kg, because a proportional trend also scales the response to N.

**The two scales side by side.** Additive (`figures/report/RC_curves_additive.png`; dotted line = zero): the 2050 curves are today's curves shifted down by about 900 kg/ha, with the same slope; they cross zero at low N in the North and South. Log (SR6): the 2050 curves are today's curves shrunk to 44%, so they flatten and stay positive. Neither is a forecast. Both extend a 2010–2024 trend over 26 years, and the choice of scale decides whether the decline hits the yield level (additive) or the yield and the N response together (log). The data cannot tell the two apart beyond 2024.

**Why the El Niño and no-El-Niño curves nearly overlap (your remark on the figures).** The El Niño rounds had only about 17% less January–March rain than the others (562 vs 679 mm nationally), and the rain terms move yield by only 5–8% at that difference. So the orange curve sits 40–65 kg/ha below the blue one at low N and joins it at high N. On a 0–4,000 kg/ha axis that gap is about the width of the line. The small gap is the result, not a drawing problem.

[[FIG:figures/report/RC_curves_additive.png|160]]

**Figure R-additive.** Predicted maize yield against N rate in the three areas, from the additive model (yield in kg/ha), now (solid) and in 2050 with the survey-year trend and today's rainfall (dashed); blue, seasons without El Niño; orange, El Niño seasons; bands, 95% of 300 draws; dotted line, zero yield. Data: `figures/report/RC_curves_additive_data.csv`.

## 0.6 When the published straight line reaches zero (your argument, 14 December 17h; script 03h, Table A-RV8_stoten_line_zero)

**Question.** Burke et al. 2022 read the published series as a decline of about 0.4 kg grain per kg N per year. If that line is a real trend, where does it go?

**Method.** The seven points of their Fig. 2 (middle year of each study period; the study's point value or the middle of its range, as in H4) were fitted with a straight line, as in their figure. Year of zero response = −intercept/slope (the year in which N would add no grain). The 95% interval comes from 10,000 draws of the two line coefficients from their estimated joint normal distribution (draws with a rising line were left out: 0% for 6 and 7 points, 2% for 4 points). Fitted for all points, without Wiyo and Feyen 1999 (the 1984–95 point), and also without Chibwana et al. and Holden and Lunduka.

| Points used | n | Slope, kg/kg per year (95% CI) | Line reaches zero in (95% interval) | Line's value in 2024 |
|---|---|---|---|---|
| all seven | 7 | −0.44 (−0.67 to −0.20) | 2025 (2019–2038) | +0.3 |
| without Wiyo & Feyen | 6 | −0.74 (−1.20 to −0.27) | 2019 (2015–2026) | −4.1 |
| without Wiyo & Feyen, Chibwana, Holden & Lunduka | 4 | −0.65 (−2.00 to +0.71) | 2019 (2015–2061) | −3.1 |

**Reading.** The more early points are dropped, the steeper the line, not the flatter: the early studies hold the line *up*. On their own line, fertilizer N should already add nothing (2019–2025). Without the 1984–95 point it predicts −4 kg grain per kg N in 2024, meaning fertilizer would reduce yield. What we measure in 2024 is AE 10.8 kg/kg (9.7–12.0) on farmers' fields and 20–32 kg/kg in on-farm trials. So the line is contradicted by data collected after it was drawn. A straight-line decline cannot be a stable property of the soils; it reflects the mix of sources and quantities placed on one axis (Section 0.1). This argument is in the Results of the 13h draft, after the leave-one-out sentence, with the new Supplementary Table "stoten_zero".

**Caution.** With four points the interval is wide (to 2061) and 2% of the draws give a rising line. The argument does not need a precise zero year: every version puts zero before or near the date of our observations, which are far above zero.

# 0b. Third round, 14 December 2026, 23h (your review of the 20h draft)

Answers to your comments on `drafts/2026-12-14_20h.NF_analysis_PFPN_Malawi_deo.docx` and its SI that needed new analyses. New scripts: `03i_review_23h.R` (tables RV9–RV11) and `04h_figures_review_23h.R` (figures R23_1–R23_5, in `figures/report/`). The full reply to every comment is in `drafts/2026-12-14_23h_response_to_comments.md`.

## 0b.1 Fig. 7b with and without log axes (comment C73)

The manuscript Fig. 7b now has both axes linear. The three versions side by side:

[[FIG:figures/report/R23_1_fig7b_axes.png|165]]

**Figure R23-1.** PFP-N against N rate. **a**, both axes linear (manuscript, 23h); **b**, linear N and log PFP-N (20h draft); **c**, log N and log PFP-N. Lines, median of plots within ±15% of each N rate; bands, interquartile range; trials, median and interquartile bars at each tested rate. Data: `figures/report/R23_1_fig7b_axes_data.csv`.

**Reading.** On linear axes the gap between surveys and measured sources is largest at low N, where PFP-N is large for everyone; on log axes the gap looks constant, because it is roughly proportional. On log–log axes a source whose PFP-N falls exactly as 1/N (yield not responding to N at all) is a straight line of slope −1.

## 0b.2 Every plot, with fitted curves (comment C73)

Two curves were fitted, plot by plot, to the national-survey plots (main sample, 11,622) and to the EiA 2022 crop cuts (127 plots in the same 10–300 kg N ha^^−1^^ window as the survey sample), on the log scale (that is, assuming errors proportional to PFP-N, which suits a skewed ratio):

- **hyperbola**: PFP = a/N + b. Multiplying by N gives yield = a + b·N, so *a* is the yield the curve implies without N and *b* the extra grain per kilogram of N, i.e. a survey-wide agronomic efficiency. R: `nls(log(pfp) ~ log(a / N_rate + b), algorithm = "port")`.
- **power**: PFP = a·N^^c^^. R: `lm(log(pfp) ~ log(N_rate))`. *c* = −1 means yield does not change with N; *c* = 0 means yield rises in proportion to N.

| Source | Curve | Coefficients (95% CI) | R² (log) | R² (PFP-N) | RMSE (log) | AIC |
|---|---|---|---|---|---|---|
| National surveys | hyperbola | a = 562 kg ha^^−1^^ (533–590); b = 9.4 kg kg^^−1^^ (8.9–9.9) | 0.15 | 0.10 | 0.88 | 30,018 |
| National surveys | power | a = 169 (154–185); c = −0.52 (−0.54 to −0.50) | 0.16 | 0.09 | 0.88 | 29,970 |
| Crop cuts (EiA) | hyperbola | a = 2,651 kg ha^^−1^^ (2,238–3,064); b = 1.4 kg kg^^−1^^ (−3.5 to 6.3) | 0.66 | 0.72 | 0.48 | 180 |
| Crop cuts (EiA) | power | a = 2,008 (1,249–3,229); c = −0.92 (−1.04 to −0.81) | 0.67 | 0.72 | 0.48 | 178 |

[[FIG:figures/report/R23_2_pfp_cloud_fits.png|165]]

**Figure R23-2.** PFP-N of each plot against its N rate (points, low opacity; blue, national surveys; green, EiA crop cuts) with the fitted hyperbola (solid) and power curve (dashed); **a**, linear axes, PFP-N cut at its 99th percentile for display only; **b**, log PFP-N. Coefficients and fit statistics: `figures/report/R23_2_pfp_cloud_fits_data.csv` (= `tables/RV10_pfp_curve_fits.csv`). Plot-level points stay in `interim/rv10_points.rds` (survey terms of use).

**Reading.** (1) The hyperbola fitted to the surveys gives b = 9.4 kg kg^^−1^^, inside the range of our approximate AE (8–11): two different methods, one number. (2) The two curves fit the surveys equally badly (R² 0.15 on the log scale): N rate explains little of the plot-to-plot variation in PFP-N, consistent with the variance decomposition (55% between plots). (3) In the EiA crop cuts PFP-N falls almost as 1/N (c = −0.92), i.e. yield hardly changes with N (b = 1.4, not different from 0) across these 127 farmers' fields; their higher R² is largely mechanical (PFP = yield/N with yield nearly constant), not a sign of a good model. A first fit that also kept 17 crop cuts with less than 10 kg N ha^^−1^^ (PFP-N up to about 19,000) and one above 300 gave R² 0.91 and c = −0.98; restricting both sources to the same N window is the fair comparison. The crop cuts are a small, two-district, one-season sample, so this says nothing about the response to N in general.

## 0b.3 Shape of the yield response: quadratic, linear-plateau, exponential (SI comment C0)

The response-curve model (M3: sdmTMB, log yield, spatial field and spatially varying N slope, all 16,613 plots) was refitted with the N terms N + N² replaced by min(N, N~~k~~) (linear-plateau) or 1 − exp(−N/k) (exponential rise to a plateau, Mitscherlich form), keeping the rainfall interactions (each N term × January–March rainfall and × its dekadal CV) and putting the spatially varying slope on the new N term. N~~k~~ and k were chosen by profile likelihood on a grid (Table A-RV11_shape_profile). Parameters counted: the quadratic has one more coefficient; the other two have one estimated knot, so all three have 16 parameters and AIC compares them directly.

| Shape | Best knot | AIC | ΔAIC |
|---|---|---|---|
| Exponential, 1 − exp(−N/k) | k = 100 kg N ha^^−1^^ | 43,279 | 0 |
| Quadratic (manuscript) | — | 43,314 | +35 |
| Linear-plateau, min(N, N~~k~~) | N~~k~~ = 110 kg N ha^^−1^^ | 43,361 | +82 |

[[FIG:figures/report/R23_3_response_shapes.png|165]]

**Figure R23-3.** Predicted maize yield against N in the three areas (columns) for the three shapes (rows), today's rainfall: blue, seasons without El Niño; orange, El Niño seasons; bands, 95% of 300 draws. Data: `figures/report/R23_3_response_shapes_data.csv`; contrasts in Table A-RV11_shape_mechanisms.

| Area | Shape | Yield at N = 0, no El Niño → El Niño (kg ha^^−1^^) | AE-N at 60 kg N, no El Niño → El Niño (kg kg^^−1^^) |
|---|---|---|---|
| North | exponential | 858 → 802 | 11.5 → 11.8 |
| North | quadratic | 881 → 832 | 10.9 → 10.9 |
| Central | exponential | 1,125 → 1,077 | 18.7 → 18.9 |
| Central | quadratic | 1,168 → 1,124 | 16.8 → 16.8 |
| South | exponential | 751 → 682 | 9.0 → 9.3 |
| South | quadratic | 746 → 687 | 9.0 → 8.9 |

The shapes are fitted on log yield (as SR6), so in kg ha^^−1^^ each curve bends slightly upward: a straight line on the log scale is a constant percentage gain per kilogram of N. The plateau of the linear-plateau form is therefore a plateau in log yield, and the exponential form approaches its plateau slowly (k = 100 kg N ha^^−1^^ means 78% of the maximum gain is reached at 150 kg N ha^^−1^^).

**Reading.** The exponential (Mitscherlich) curve fits clearly better than the quadratic (ΔAIC 35; a difference above 10 is usually read as decisive), and the linear-plateau worst. The conclusion of SR6 does not depend on the shape: in every shape and area El Niño lowers the yield without N (by 50–70 kg ha^^−1^^) and does not lower the response to N. The exponential curve gives a slightly higher AE at 60 kg N in the North and Central Region and keeps rising more slowly at high N. **Your decision:** keep the quadratic in SR6 (as fitted, documented, used for the 2050 extrapolation), or switch SR6 to the exponential form (ΔAIC −35). Switching changes SR6 and the two numbers quoted in the Results (El Niño effect at zero N), not the conclusion.

## 0b.4 Variance with nested levels (comment C68)

You asked for (1|district/wave/EA/HH/plot) so that the plot level is not confounded with the residual. Two facts decide what is possible:

- Each cross-section plot is observed once; in the panel only 256 of 3,053 main-sample plots (8%) appear in two or more waves under the same plot identifier (Table A-RV9_plots_repeated). A plot variance can be separated from residual error only with repeated observations of the same plot, so the bottom level stays "plot and residual". This is now said in the text and in the Fig. 5 legend label ("Plot and residual").
- The other levels can be nested: `lmer(log_pfp ~ 1 + (1|adm2) + (1|adm2:wave) + (1|ea_w) + (1|hh_w))`, where EAs and households are already defined within a wave.

| Level | Cross-sections (11,622 plots) | Panel (3,563 plots) |
|---|---|---|
| District | 5.5% | 6.2% |
| District × wave | 6.3% | 8.7% |
| EA (within wave) | 7.5% | 5.8% |
| Household (within wave) | 25.6% | 19.6% |
| Plot and residual | 55.1% | 59.8% |

[[FIG:figures/report/R23_5_variance_nested.png|130]]

**Figure R23-5.** Shares of the variance of log PFP-N with nested levels. Data: `figures/report/R23_5_variance_nested_data.csv`.

**Reading.** Nesting moves part of the EA share (11% in the crossed model) to district × wave (6%), i.e. to seasons that differed between districts, and makes the wave-only share (1.3% in the crossed model) part of it. The plot-and-residual (55%) and household (25%) shares do not change. The manuscript keeps the crossed model (Fig. 5); the nested one could replace it if you prefer it, with the same message.

## 0b.5 Yields of unfertilized and fertilized plots on a linear axis (SI comment C1)

[[FIG:figures/report/R23_4_yield_unfertilised_linear.png|140]]

**Figure R23-4.** As Supplementary Fig. 10 but on a linear yield axis, cut at the 99th percentile for display. Points and bars, median and interquartile range. Data: `figures/report/R23_4_yield_unfertilised_linear_data.csv`.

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
| 101 | Additive model: time trend to 2050 | t = 3.3 decades | about −900 kg/ha at all N; negative at N = 0 in North and South | personal report only |
| 102 | M3 on log(yield) (manuscript SR6) | scale: log | t −22% per decade; El Niño at N = 0: −46 to −64 kg/ha; AE60 unchanged; 2050 = 44% of today | proportional trend; stays positive |
| 103 | Straight line through the published series, year of zero response | all 7 / without 1 / without 3 earliest | 2025 / 2019 / 2019; line in 2024 +0.3 / −4.1 / −3.1 | line contradicted by 2024 AE 10.8 |
| 104 | Nested variance, `lmer(log_pfp ~ 1 + (1\|adm2) + (1\|adm2:wave) + (1\|ea_w) + (1\|hh_w))` (03i RV9) | levels nested instead of crossed | plot+residual 55%, household 26%, EA 8%, district × wave 6%, district 6% | same message; plot not separable from residual |
| 105 | PFP-N ~ N, hyperbola a/N + b, IHS plots (03i RV10) | curve instead of window medians | a = 562 kg/ha, b = 9.4 kg/kg (8.9–9.9); R² log 0.15 | b equals survey AE |
| 106 | PFP-N ~ N, power a·N^c, IHS / EiA, 10–300 kg N (03i RV10) | functional form | c = −0.52 / −0.92 | EiA yields flat in N |
| 107 | M3 log yield, exponential 1 − exp(−N/k), k = 100 (03i RV11) | N shape | ΔAIC −35 vs quadratic; El Niño: y0 −48 to −69 kg/ha, AE60 unchanged | better fit, same conclusion |
| 108 | M3 log yield, linear-plateau, N~~k~~ = 110 (03i RV11) | N shape | ΔAIC +47 vs quadratic | worst of three |

# 11. Open points

1. Serenje data: project name and permission to cite.
2. Fertilizer real prices (PPP 2021): needs the World Bank Pink Sheet workbooks downloaded (about 2 MB).
3. 2023/24 Malawi drought: no peer-reviewed Malawi source; text cites southern Africa (Mugiyo 2023; Mulungu 2026).
4. Burke et al. 2022: the estimators of Chirwa and Dorward 2013 and Ricker-Gilbert and Jayne 2017 are not checked in the originals.
5. Eight main figures are over the Nature Food limit of six display items.
6. Whether the response-curve figure (SR6) becomes main Fig. 3a, and which figure then goes to the Supplement.
8. SR6 shape: quadratic (now) or exponential (better AIC; Section 0b.3).
9. Supplementary tables for submission: proposed subset in the 23h response file.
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
| 2010 | 3279 | tier 1 controls complete |
| 2013 | 1367 | tier 1 controls complete |
| 2016 | 2115 | tier 1 controls complete |
| 2019 | 1507 | tier 1 controls complete |
| 2024 | 3341 | tier 1 controls complete |
| 2013 | 1122 | tier 2 controls complete (2013, 2019, 2024) |
| 2019 | 1248 | tier 2 controls complete (2013, 2019, 2024) |
| 2024 | 2665 | tier 2 controls complete (2013, 2019, 2024) |
| 2010 | 637 | panel, tier 1 complete |
| 2013 | 630 | panel, tier 1 complete |
| 2016 | 852 | panel, tier 1 complete |
| 2019 | 593 | panel, tier 1 complete |
| 2024 | 556 | panel, tier 1 complete |

**Table A-C1_controlled_trend.**  File `tables/C1_controlled_trend.csv`, 83 rows.

| outcome | controls | model | quantity | estimate | se | ci low | ci high | pct | pct low | pct high | plots | sanity ok | verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | uncontrolled | Model 1 sdmTMB, spatial field | per-year trend | -0.0213 | 0.00169 | -0.0246 | -0.018 | -2.11 | -2.43 | -1.78 | 11609 | TRUE | decline |
| PFP-N | uncontrolled | Model 1 sdmTMB, spatial field | change 2010 to 2024 | -0.32 | 0.026 | -0.371 | -0.269 | -27.4 | -31 | -23.6 | 11609 | TRUE | decline |
| PFP-N | tier 1 | Model 1 sdmTMB, spatial field | per-year trend | -0.0218 | 0.00194 | -0.0256 | -0.018 | -2.16 | -2.53 | -1.79 | 11609 | TRUE | decline |
| PFP-N | tier 1 | Model 1 sdmTMB, spatial field | change 2010 to 2024 | -0.339 | 0.0309 | -0.399 | -0.278 | -28.7 | -32.9 | -24.3 | 11609 | TRUE | decline |
| Yield | uncontrolled | Model 1 sdmTMB, spatial field | per-year trend | -0.0223 | 0.00169 | -0.0256 | -0.0189 | -2.2 | -2.53 | -1.88 | 11609 | TRUE | decline |
| Yield | uncontrolled | Model 1 sdmTMB, spatial field | change 2010 to 2024 | -0.308 | 0.026 | -0.359 | -0.257 | -26.5 | -30.1 | -22.6 | 11609 | TRUE | decline |
| Yield | tier 1 | Model 1 sdmTMB, spatial field | per-year trend | -0.0226 | 0.00193 | -0.0263 | -0.0188 | -2.23 | -2.6 | -1.86 | 11609 | TRUE | decline |
| Yield | tier 1 | Model 1 sdmTMB, spatial field | change 2010 to 2024 | -0.325 | 0.0309 | -0.386 | -0.265 | -27.7 | -32 | -23.2 | 11609 | TRUE | decline |
| N rate | uncontrolled | Model 1 sdmTMB, spatial field | per-year trend | -0.000962 | 0.00133 | -0.00358 | 0.00165 | -0.0962 | -0.357 | 0.165 | 11609 | TRUE | no significant trend |
| N rate | uncontrolled | Model 1 sdmTMB, spatial field | change 2010 to 2024 | 0.0126 | 0.0205 | -0.0275 | 0.0528 | 1.27 | -2.71 | 5.42 | 11609 | TRUE | no significant trend |
| N rate | tier 1 | Model 1 sdmTMB, spatial field | per-year trend | -0.000754 | 0.00151 | -0.00372 | 0.00221 | -0.0753 | -0.371 | 0.221 | 11609 | TRUE | no significant trend |
| N rate | tier 1 | Model 1 sdmTMB, spatial field | change 2010 to 2024 | 0.0131 | 0.0241 | -0.0342 | 0.0604 | 1.32 | -3.36 | 6.23 | 11609 | TRUE | no significant trend |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.0247 | 0.0026 | -0.0298 | -0.0196 | -2.44 | -2.93 | -1.94 | 5035 | TRUE | decline |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.274 | 0.0285 | -0.33 | -0.218 | -24 | -28.1 | -19.6 | 5035 | TRUE | decline |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.0281 | 0.00295 | -0.0339 | -0.0223 | -2.77 | -3.33 | -2.21 | 5035 | TRUE | decline |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.313 | 0.0322 | -0.376 | -0.25 | -26.9 | -31.4 | -22.1 | 5035 | TRUE | decline |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.029 | 0.00263 | -0.0341 | -0.0238 | -2.85 | -3.35 | -2.35 | 5035 | TRUE | decline |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.319 | 0.0288 | -0.375 | -0.262 | -27.3 | -31.3 | -23.1 | 5035 | TRUE | decline |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.0321 | 0.00296 | -0.0379 | -0.0263 | -3.16 | -3.72 | -2.6 | 5035 | TRUE | decline |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.356 | 0.0324 | -0.419 | -0.292 | -29.9 | -34.2 | -25.3 | 5035 | TRUE | decline |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.00419 | 0.00211 | -0.00834 | -4.9e-05 | -0.419 | -0.83 | -0.0049 | 5035 | TRUE | decline |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.0437 | 0.0232 | -0.0892 | 0.00172 | -4.28 | -8.54 | 0.173 | 5035 | TRUE | no significant trend |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | per-year trend | -0.00371 | 0.00238 | -0.00837 | 0.000951 | -0.37 | -0.833 | 0.0952 | 5035 | TRUE | no significant trend |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB, spatial field | change 2013 to 2024 | -0.039 | 0.026 | -0.0899 | 0.0118 | -3.83 | -8.6 | 1.19 | 5035 | TRUE | no significant trend |
| PFP-N | uncontrolled (2010-2019 rounds, EA located) | Model 1 sdmTMB, spatial field on EA coordinates | per-year trend | -0.0137 | 0.00423 | -0.022 | -0.00544 | -1.36 | -2.18 | -0.543 | 7231 | TRUE | decline |
| PFP-N | uncontrolled (2010-2019 rounds, EA located) | Model 1 sdmTMB, spatial field on EA coordinates | change 2010 to 2019 | -0.0484 | 0.0403 | -0.127 | 0.0306 | -4.72 | -12 | 3.11 | 7231 | TRUE | no significant trend |
| PFP-N | tier 1 (2010-2019 rounds, EA located) | Model 1 sdmTMB, spatial field on EA coordinates | per-year trend | -0.0134 | 0.00496 | -0.0231 | -0.00363 | -1.33 | -2.28 | -0.362 | 7231 | TRUE | decline |
| PFP-N | tier 1 (2010-2019 rounds, EA located) | Model 1 sdmTMB, spatial field on EA coordinates | change 2010 to 2019 | -0.0498 | 0.046 | -0.14 | 0.0404 | -4.86 | -13.1 | 4.12 | 7231 | TRUE | no significant trend |
| PFP-N | uncontrolled | fixest, no district effects | per-year trend | -0.0167 | 0.00303 | -0.0226 | -0.0107 | -1.65 | -2.23 | -1.07 | 11609 | NA | decline |
| PFP-N | uncontrolled | fixest, no district effects | change 2010 to 2024 | -0.263 | 0.0424 | -0.347 | -0.18 | -23.2 | -29.3 | -16.5 | 11609 | NA | decline |
| PFP-N | uncontrolled | fixest, no district effects (continuous year) | per-year trend | -0.0168 | 0.00322 | -0.0232 | -0.0105 | -1.67 | -2.29 | -1.05 | 11609 | NA | decline |
| PFP-N | uncontrolled | fixest panel, household fixed effects (continuous year) | per-year trend | -0.00891 | 0.00661 | -0.0219 | 0.00405 | -0.887 | -2.16 | 0.406 | 2917 | NA | no significant trend |
| PFP-N | uncontrolled | fixest, district fixed effects | per-year trend | -0.0214 | 0.00278 | -0.0269 | -0.016 | -2.12 | -2.65 | -1.59 | 11609 | NA | decline |
| PFP-N | uncontrolled | fixest, district fixed effects | change 2010 to 2024 | -0.323 | 0.0376 | -0.397 | -0.249 | -27.6 | -32.7 | -22.1 | 11609 | NA | decline |
| PFP-N | uncontrolled | fixest, district fixed effects (continuous year) | per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | -2.24 | -2.81 | -1.67 | 11609 | NA | decline |
| PFP-N | tier 1 | fixest, no district effects | per-year trend | -0.015 | 0.00333 | -0.0216 | -0.00851 | -1.49 | -2.13 | -0.847 | 11609 | NA | decline |
| PFP-N | tier 1 | fixest, no district effects | change 2010 to 2024 | -0.221 | 0.0481 | -0.315 | -0.127 | -19.8 | -27 | -11.9 | 11609 | NA | decline |
| PFP-N | tier 1 | fixest, no district effects (continuous year) | per-year trend | -0.0143 | 0.00349 | -0.0211 | -0.00747 | -1.42 | -2.09 | -0.744 | 11609 | NA | decline |
| PFP-N | tier 1 | fixest panel, household fixed effects (continuous year) | per-year trend | 0.000287 | 0.00732 | -0.0141 | 0.0146 | 0.0287 | -1.4 | 1.48 | 2917 | NA | no significant trend |
| PFP-N | tier 1 | fixest, district fixed effects | per-year trend | -0.0219 | 0.00303 | -0.0278 | -0.016 | -2.17 | -2.75 | -1.58 | 11609 | NA | decline |
| PFP-N | tier 1 | fixest, district fixed effects | change 2010 to 2024 | -0.341 | 0.0435 | -0.426 | -0.255 | -28.9 | -34.7 | -22.5 | 11609 | NA | decline |
| PFP-N | tier 1 | fixest, district fixed effects (continuous year) | per-year trend | -0.022 | 0.00326 | -0.0284 | -0.0156 | -2.17 | -2.8 | -1.55 | 11609 | NA | decline |
| Yield | uncontrolled | fixest, no district effects | per-year trend | -0.0169 | 0.00297 | -0.0227 | -0.0111 | -1.67 | -2.25 | -1.1 | 11609 | NA | decline |
| Yield | uncontrolled | fixest, no district effects | change 2010 to 2024 | -0.238 | 0.0401 | -0.316 | -0.159 | -21.2 | -27.1 | -14.7 | 11609 | NA | decline |
| Yield | uncontrolled | fixest, no district effects (continuous year) | per-year trend | -0.0177 | 0.00329 | -0.0242 | -0.0113 | -1.76 | -2.39 | -1.12 | 11609 | NA | decline |
| Yield | uncontrolled | fixest panel, household fixed effects (continuous year) | per-year trend | -0.0214 | 0.00667 | -0.0345 | -0.00838 | -2.12 | -3.39 | -0.834 | 2917 | NA | decline |
| Yield | uncontrolled | fixest, district fixed effects | per-year trend | -0.0225 | 0.00286 | -0.0281 | -0.0169 | -2.23 | -2.77 | -1.68 | 11609 | NA | decline |
| Yield | uncontrolled | fixest, district fixed effects | change 2010 to 2024 | -0.312 | 0.0376 | -0.385 | -0.238 | -26.8 | -32 | -21.2 | 11609 | NA | decline |
| Yield | uncontrolled | fixest, district fixed effects (continuous year) | per-year trend | -0.024 | 0.00313 | -0.0302 | -0.0179 | -2.37 | -2.97 | -1.77 | 11609 | NA | decline |
| Yield | tier 1 | fixest, no district effects | per-year trend | -0.0147 | 0.00317 | -0.0209 | -0.00846 | -1.46 | -2.07 | -0.842 | 11609 | NA | decline |
| Yield | tier 1 | fixest, no district effects | change 2010 to 2024 | -0.188 | 0.0461 | -0.279 | -0.098 | -17.2 | -24.3 | -9.34 | 11609 | NA | decline |
| Yield | tier 1 | fixest, no district effects (continuous year) | per-year trend | -0.0144 | 0.00349 | -0.0212 | -0.00755 | -1.43 | -2.1 | -0.752 | 11609 | NA | decline |
| Yield | tier 1 | fixest panel, household fixed effects (continuous year) | per-year trend | -0.0102 | 0.00668 | -0.0233 | 0.00285 | -1.02 | -2.31 | 0.286 | 2917 | NA | no significant trend |
| Yield | tier 1 | fixest, district fixed effects | per-year trend | -0.0228 | 0.003 | -0.0287 | -0.017 | -2.26 | -2.83 | -1.68 | 11609 | NA | decline |
| Yield | tier 1 | fixest, district fixed effects | change 2010 to 2024 | -0.331 | 0.043 | -0.415 | -0.246 | -28.1 | -34 | -21.8 | 11609 | NA | decline |
| Yield | tier 1 | fixest, district fixed effects (continuous year) | per-year trend | -0.0231 | 0.00331 | -0.0296 | -0.0166 | -2.28 | -2.91 | -1.65 | 11609 | NA | decline |
| N rate | uncontrolled | fixest, no district effects | per-year trend | -0.000218 | 0.00207 | -0.00428 | 0.00384 | -0.0218 | -0.427 | 0.385 | 11609 | NA | no significant trend |
| N rate | uncontrolled | fixest, no district effects | change 2010 to 2024 | 0.0257 | 0.0294 | -0.0319 | 0.0833 | 2.6 | -3.14 | 8.69 | 11609 | NA | no significant trend |
| N rate | uncontrolled | fixest, no district effects (continuous year) | per-year trend | -0.000896 | 0.0022 | -0.0052 | 0.00341 | -0.0896 | -0.519 | 0.341 | 11609 | NA | no significant trend |
| N rate | uncontrolled | fixest panel, household fixed effects (continuous year) | per-year trend | -0.0125 | 0.00481 | -0.022 | -0.00311 | -1.25 | -2.17 | -0.311 | 2917 | NA | decline |
| N rate | uncontrolled | fixest, district fixed effects | per-year trend | -0.00107 | 0.00199 | -0.00497 | 0.00284 | -0.107 | -0.496 | 0.284 | 11609 | NA | no significant trend |
| N rate | uncontrolled | fixest, district fixed effects | change 2010 to 2024 | 0.0112 | 0.0288 | -0.0452 | 0.0677 | 1.13 | -4.42 | 7.01 | 11609 | NA | no significant trend |
| N rate | uncontrolled | fixest, district fixed effects (continuous year) | per-year trend | -0.00133 | 0.00211 | -0.00547 | 0.00281 | -0.133 | -0.545 | 0.282 | 11609 | NA | no significant trend |
| N rate | tier 1 | fixest, no district effects | per-year trend | 0.000361 | 0.00221 | -0.00396 | 0.00469 | 0.0361 | -0.396 | 0.47 | 11609 | NA | no significant trend |
| N rate | tier 1 | fixest, no district effects | change 2010 to 2024 | 0.0325 | 0.033 | -0.0321 | 0.0972 | 3.31 | -3.16 | 10.2 | 11609 | NA | no significant trend |
| N rate | tier 1 | fixest, no district effects (continuous year) | per-year trend | -8.69e-05 | 0.00229 | -0.00457 | 0.0044 | -0.00869 | -0.456 | 0.441 | 11609 | NA | no significant trend |
| N rate | tier 1 | fixest panel, household fixed effects (continuous year) | per-year trend | -0.0105 | 0.00524 | -0.0208 | -0.000253 | -1.05 | -2.06 | -0.0253 | 2917 | NA | decline |
| N rate | tier 1 | fixest, district fixed effects | per-year trend | -0.000944 | 0.0021 | -0.00507 | 0.00318 | -0.0944 | -0.505 | 0.318 | 11609 | NA | no significant trend |
| N rate | tier 1 | fixest, district fixed effects | change 2010 to 2024 | 0.0101 | 0.0323 | -0.0532 | 0.0734 | 1.01 | -5.18 | 7.62 | 11609 | NA | no significant trend |
| N rate | tier 1 | fixest, district fixed effects (continuous year) | per-year trend | -0.0011 | 0.00217 | -0.00534 | 0.00315 | -0.109 | -0.532 | 0.315 | 11609 | NA | no significant trend |
| PFP-N | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.0248 | 0.0052 | -0.035 | -0.0146 | -2.45 | -3.44 | -1.45 | 5035 | NA | decline |
| PFP-N | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.276 | 0.0566 | -0.387 | -0.165 | -24.1 | -32.1 | -15.2 | 5035 | NA | decline |
| PFP-N | tier 2 (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.0282 | 0.0054 | -0.0388 | -0.0176 | -2.78 | -3.81 | -1.75 | 5035 | NA | decline |
| PFP-N | tier 2 (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.315 | 0.0589 | -0.43 | -0.2 | -27 | -35 | -18.1 | 5035 | NA | decline |
| Yield | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.0292 | 0.00554 | -0.04 | -0.0183 | -2.87 | -3.92 | -1.81 | 5035 | NA | decline |
| Yield | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.321 | 0.0603 | -0.44 | -0.203 | -27.5 | -35.6 | -18.4 | 5035 | NA | decline |
| Yield | tier 2 (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.0324 | 0.0055 | -0.0431 | -0.0216 | -3.18 | -4.22 | -2.13 | 5035 | NA | decline |
| Yield | tier 2 (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.359 | 0.06 | -0.476 | -0.241 | -30.1 | -37.9 | -21.4 | 5035 | NA | decline |
| N rate | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.00433 | 0.00324 | -0.0107 | 0.00201 | -0.432 | -1.06 | 0.202 | 5035 | NA | no significant trend |
| N rate | uncontrolled (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.0452 | 0.0356 | -0.115 | 0.0245 | -4.42 | -10.9 | 2.48 | 5035 | NA | no significant trend |
| N rate | tier 2 (2013-2024 rounds) | fixest, district fixed effects | per-year trend | -0.00412 | 0.00329 | -0.0106 | 0.00232 | -0.411 | -1.05 | 0.233 | 5035 | NA | no significant trend |
| N rate | tier 2 (2013-2024 rounds) | fixest, district fixed effects | change 2013 to 2024 | -0.0435 | 0.0359 | -0.114 | 0.0268 | -4.26 | -10.8 | 2.72 | 5035 | NA | no significant trend |
| PFP-N | tier 1 | Model 2 sdmTMB, spatially varying slope | per-year trend (mean of local slopes) | -0.0181 | 0.0138 | -0.0452 | 0.00897 | -1.79 | -4.42 | 0.901 | 11609 | TRUE | no significant trend |

**Table A-C2_wave_effects.**  File `tables/C2_wave_effects.csv`, 108 rows.

| outcome | controls | model | wave | estimate | se | ci low | ci high | pct | pct low | pct high |
|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | uncontrolled | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | uncontrolled | Model 1 sdmTMB | 2013 | -0.036 | 0.0269 | -0.0888 | 0.0167 | -3.54 | -8.5 | 1.69 |
| PFP-N | uncontrolled | Model 1 sdmTMB | 2016 | -0.313 | 0.0305 | -0.372 | -0.253 | -26.8 | -31.1 | -22.3 |
| PFP-N | uncontrolled | Model 1 sdmTMB | 2019 | -0.118 | 0.0328 | -0.182 | -0.0537 | -11.1 | -16.7 | -5.23 |
| PFP-N | uncontrolled | Model 1 sdmTMB | 2024 | -0.32 | 0.026 | -0.371 | -0.269 | -27.4 | -31 | -23.6 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2013 | -0.0386 | 0.0294 | -0.0963 | 0.0191 | -3.79 | -9.18 | 1.93 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2016 | -0.305 | 0.0359 | -0.375 | -0.234 | -26.3 | -31.3 | -20.9 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2019 | -0.0913 | 0.0373 | -0.164 | -0.0182 | -8.73 | -15.2 | -1.8 |
| PFP-N | tier 1 | Model 1 sdmTMB | 2024 | -0.339 | 0.0309 | -0.399 | -0.278 | -28.7 | -32.9 | -24.3 |
| Yield | uncontrolled | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | uncontrolled | Model 1 sdmTMB | 2013 | 0.0227 | 0.027 | -0.0301 | 0.0756 | 2.3 | -2.96 | 7.85 |
| Yield | uncontrolled | Model 1 sdmTMB | 2016 | -0.308 | 0.0305 | -0.368 | -0.248 | -26.5 | -30.8 | -22 |
| Yield | uncontrolled | Model 1 sdmTMB | 2019 | -0.122 | 0.0329 | -0.186 | -0.0571 | -11.4 | -17 | -5.55 |
| Yield | uncontrolled | Model 1 sdmTMB | 2024 | -0.308 | 0.026 | -0.359 | -0.257 | -26.5 | -30.1 | -22.6 |
| Yield | tier 1 | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | tier 1 | Model 1 sdmTMB | 2013 | 0.0148 | 0.0294 | -0.0428 | 0.0724 | 1.49 | -4.19 | 7.51 |
| Yield | tier 1 | Model 1 sdmTMB | 2016 | -0.313 | 0.0359 | -0.383 | -0.242 | -26.9 | -31.8 | -21.5 |
| Yield | tier 1 | Model 1 sdmTMB | 2019 | -0.0957 | 0.0372 | -0.169 | -0.0228 | -9.13 | -15.5 | -2.25 |
| Yield | tier 1 | Model 1 sdmTMB | 2024 | -0.325 | 0.0309 | -0.386 | -0.265 | -27.7 | -32 | -23.2 |
| N rate | uncontrolled | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | uncontrolled | Model 1 sdmTMB | 2013 | 0.0582 | 0.0213 | 0.0166 | 0.0999 | 6 | 1.67 | 10.5 |
| N rate | uncontrolled | Model 1 sdmTMB | 2016 | 0.00495 | 0.024 | -0.0421 | 0.052 | 0.496 | -4.12 | 5.34 |
| N rate | uncontrolled | Model 1 sdmTMB | 2019 | -0.00342 | 0.0259 | -0.0541 | 0.0473 | -0.341 | -5.27 | 4.84 |
| N rate | uncontrolled | Model 1 sdmTMB | 2024 | 0.0126 | 0.0205 | -0.0275 | 0.0528 | 1.27 | -2.71 | 5.42 |
| N rate | tier 1 | Model 1 sdmTMB | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | tier 1 | Model 1 sdmTMB | 2013 | 0.0521 | 0.023 | 0.0069 | 0.0972 | 5.34 | 0.693 | 10.2 |
| N rate | tier 1 | Model 1 sdmTMB | 2016 | -0.00835 | 0.0281 | -0.0634 | 0.0467 | -0.832 | -6.14 | 4.78 |
| N rate | tier 1 | Model 1 sdmTMB | 2019 | -0.00549 | 0.0292 | -0.0626 | 0.0517 | -0.548 | -6.07 | 5.3 |
| N rate | tier 1 | Model 1 sdmTMB | 2024 | 0.0131 | 0.0241 | -0.0342 | 0.0604 | 1.32 | -3.36 | 6.23 |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.103 | 0.038 | -0.178 | -0.0287 | -9.81 | -16.3 | -2.83 |
| PFP-N | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.274 | 0.0285 | -0.33 | -0.218 | -24 | -28.1 | -19.6 |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.104 | 0.0492 | -0.201 | -0.00768 | -9.89 | -18.2 | -0.765 |
| PFP-N | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.313 | 0.0322 | -0.376 | -0.25 | -26.9 | -31.4 | -22.1 |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.168 | 0.0384 | -0.243 | -0.0926 | -15.5 | -21.6 | -8.84 |
| Yield | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.319 | 0.0288 | -0.375 | -0.262 | -27.3 | -31.3 | -23.1 |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.156 | 0.0494 | -0.253 | -0.0593 | -14.4 | -22.3 | -5.76 |
| Yield | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.356 | 0.0324 | -0.419 | -0.292 | -29.9 | -34.2 | -25.3 |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.0634 | 0.0309 | -0.124 | -0.00277 | -6.14 | -11.7 | -0.276 |
| N rate | uncontrolled (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.0437 | 0.0232 | -0.0892 | 0.00172 | -4.28 | -8.54 | 0.173 |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2013 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2019 | -0.0502 | 0.0396 | -0.128 | 0.0274 | -4.9 | -12 | 2.78 |
| N rate | tier 2 (2013-2024 rounds) | Model 1 sdmTMB | 2024 | -0.039 | 0.026 | -0.0899 | 0.0118 | -3.83 | -8.6 | 1.19 |
| PFP-N | uncontrolled | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | uncontrolled | fixest, no district effects | 2013 | -0.0739 | 0.0602 | -0.192 | 0.044 | -7.12 | -17.4 | 4.5 |
| PFP-N | uncontrolled | fixest, no district effects | 2016 | -0.3 | 0.047 | -0.392 | -0.208 | -25.9 | -32.5 | -18.8 |
| PFP-N | uncontrolled | fixest, no district effects | 2019 | -0.124 | 0.0464 | -0.215 | -0.0333 | -11.7 | -19.4 | -3.27 |
| PFP-N | uncontrolled | fixest, no district effects | 2024 | -0.263 | 0.0424 | -0.347 | -0.18 | -23.2 | -29.3 | -16.5 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2013 | -0.0361 | 0.051 | -0.136 | 0.0638 | -3.55 | -12.7 | 6.58 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2016 | -0.315 | 0.0424 | -0.398 | -0.232 | -27 | -32.8 | -20.7 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2019 | -0.118 | 0.0424 | -0.201 | -0.0351 | -11.2 | -18.2 | -3.45 |
| PFP-N | uncontrolled | fixest, district fixed effects | 2024 | -0.323 | 0.0376 | -0.397 | -0.249 | -27.6 | -32.7 | -22.1 |
| PFP-N | tier 1 | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | tier 1 | fixest, no district effects | 2013 | -0.0297 | 0.0623 | -0.152 | 0.0924 | -2.93 | -14.1 | 9.68 |
| PFP-N | tier 1 | fixest, no district effects | 2016 | -0.222 | 0.0567 | -0.333 | -0.111 | -19.9 | -28.3 | -10.5 |
| PFP-N | tier 1 | fixest, no district effects | 2019 | -0.105 | 0.0531 | -0.209 | -0.000639 | -9.94 | -18.8 | -0.0639 |
| PFP-N | tier 1 | fixest, no district effects | 2024 | -0.221 | 0.0481 | -0.315 | -0.127 | -19.8 | -27 | -11.9 |
| PFP-N | tier 1 | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PFP-N | tier 1 | fixest, district fixed effects | 2013 | -0.0387 | 0.0522 | -0.141 | 0.0637 | -3.79 | -13.2 | 6.58 |
| PFP-N | tier 1 | fixest, district fixed effects | 2016 | -0.306 | 0.0509 | -0.406 | -0.207 | -26.4 | -33.4 | -18.7 |
| PFP-N | tier 1 | fixest, district fixed effects | 2019 | -0.089 | 0.0497 | -0.186 | 0.00838 | -8.51 | -17 | 0.842 |
| PFP-N | tier 1 | fixest, district fixed effects | 2024 | -0.341 | 0.0435 | -0.426 | -0.255 | -28.9 | -34.7 | -22.5 |
| Yield | uncontrolled | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | uncontrolled | fixest, no district effects | 2013 | 0.00916 | 0.0591 | -0.107 | 0.125 | 0.92 | -10.1 | 13.3 |
| Yield | uncontrolled | fixest, no district effects | 2016 | -0.309 | 0.0449 | -0.397 | -0.221 | -26.6 | -32.8 | -19.8 |
| Yield | uncontrolled | fixest, no district effects | 2019 | -0.102 | 0.0417 | -0.184 | -0.0202 | -9.7 | -16.8 | -2 |
| Yield | uncontrolled | fixest, no district effects | 2024 | -0.238 | 0.0401 | -0.316 | -0.159 | -21.2 | -27.1 | -14.7 |
| Yield | uncontrolled | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | uncontrolled | fixest, district fixed effects | 2013 | 0.0212 | 0.0517 | -0.0801 | 0.123 | 2.15 | -7.7 | 13 |
| Yield | uncontrolled | fixest, district fixed effects | 2016 | -0.309 | 0.0409 | -0.389 | -0.229 | -26.6 | -32.2 | -20.5 |
| Yield | uncontrolled | fixest, district fixed effects | 2019 | -0.123 | 0.0405 | -0.203 | -0.0438 | -11.6 | -18.3 | -4.29 |
| Yield | uncontrolled | fixest, district fixed effects | 2024 | -0.312 | 0.0376 | -0.385 | -0.238 | -26.8 | -32 | -21.2 |
| Yield | tier 1 | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | tier 1 | fixest, no district effects | 2013 | 0.0512 | 0.0623 | -0.0709 | 0.173 | 5.25 | -6.85 | 18.9 |
| Yield | tier 1 | fixest, no district effects | 2016 | -0.237 | 0.0555 | -0.346 | -0.128 | -21.1 | -29.2 | -12 |
| Yield | tier 1 | fixest, no district effects | 2019 | -0.08 | 0.0493 | -0.177 | 0.0167 | -7.68 | -16.2 | 1.68 |
| Yield | tier 1 | fixest, no district effects | 2024 | -0.188 | 0.0461 | -0.279 | -0.098 | -17.2 | -24.3 | -9.34 |
| Yield | tier 1 | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Yield | tier 1 | fixest, district fixed effects | 2013 | 0.0116 | 0.0537 | -0.0936 | 0.117 | 1.17 | -8.94 | 12.4 |
| Yield | tier 1 | fixest, district fixed effects | 2016 | -0.315 | 0.0497 | -0.413 | -0.218 | -27 | -33.8 | -19.6 |
| Yield | tier 1 | fixest, district fixed effects | 2019 | -0.0967 | 0.0477 | -0.19 | -0.00319 | -9.22 | -17.3 | -0.318 |
| Yield | tier 1 | fixest, district fixed effects | 2024 | -0.331 | 0.043 | -0.415 | -0.246 | -28.1 | -34 | -21.8 |
| N rate | uncontrolled | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | uncontrolled | fixest, no district effects | 2013 | 0.083 | 0.0356 | 0.0133 | 0.153 | 8.66 | 1.34 | 16.5 |
| N rate | uncontrolled | fixest, no district effects | 2016 | -0.00876 | 0.0319 | -0.0714 | 0.0538 | -0.872 | -6.89 | 5.53 |
| N rate | uncontrolled | fixest, no district effects | 2019 | 0.0223 | 0.0342 | -0.0447 | 0.0892 | 2.25 | -4.37 | 9.33 |
| N rate | uncontrolled | fixest, no district effects | 2024 | 0.0257 | 0.0294 | -0.0319 | 0.0833 | 2.6 | -3.14 | 8.69 |
| N rate | uncontrolled | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | uncontrolled | fixest, district fixed effects | 2013 | 0.0574 | 0.0324 | -0.00622 | 0.121 | 5.9 | -0.62 | 12.9 |
| N rate | uncontrolled | fixest, district fixed effects | 2016 | 0.00593 | 0.0303 | -0.0535 | 0.0654 | 0.595 | -5.21 | 6.75 |
| N rate | uncontrolled | fixest, district fixed effects | 2019 | -0.00498 | 0.0328 | -0.0694 | 0.0594 | -0.496 | -6.7 | 6.12 |
| N rate | uncontrolled | fixest, district fixed effects | 2024 | 0.0112 | 0.0288 | -0.0452 | 0.0677 | 1.13 | -4.42 | 7.01 |
| N rate | tier 1 | fixest, no district effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | tier 1 | fixest, no district effects | 2013 | 0.0809 | 0.038 | 0.00637 | 0.155 | 8.43 | 0.639 | 16.8 |
| N rate | tier 1 | fixest, no district effects | 2016 | -0.0151 | 0.0393 | -0.092 | 0.0618 | -1.5 | -8.79 | 6.38 |
| N rate | tier 1 | fixest, no district effects | 2019 | 0.0247 | 0.0395 | -0.0527 | 0.102 | 2.5 | -5.14 | 10.8 |
| N rate | tier 1 | fixest, no district effects | 2024 | 0.0325 | 0.033 | -0.0321 | 0.0972 | 3.31 | -3.16 | 10.2 |
| N rate | tier 1 | fixest, district fixed effects | 2010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| N rate | tier 1 | fixest, district fixed effects | 2013 | 0.0503 | 0.0348 | -0.018 | 0.119 | 5.15 | -1.79 | 12.6 |
| N rate | tier 1 | fixest, district fixed effects | 2016 | -0.00888 | 0.0374 | -0.0823 | 0.0645 | -0.884 | -7.9 | 6.66 |
| N rate | tier 1 | fixest, district fixed effects | 2019 | -0.00771 | 0.0386 | -0.0834 | 0.068 | -0.768 | -8 | 7.03 |
| N rate | tier 1 | fixest, district fixed effects | 2024 | 0.0101 | 0.0323 | -0.0532 | 0.0734 | 1.01 | -5.18 | 7.62 |

**Table A-C3_covariate_effects.**  File `tables/C3_covariate_effects.csv`, 74 rows.

| term | estimate | std.error | conf.low | conf.high | fit |
|---|---|---|---|---|---|
| clim | 0.00753 | 0.0159 | -0.0236 | 0.0386 | log_pfp tier 1 |
| clim2 | -0.0238 | 0.0129 | -0.049 | 0.00144 | log_pfp tier 1 |
| OM_usedTRUE | 0.151 | 0.0212 | 0.11 | 0.193 | log_pfp tier 1 |
| plant_periodb_Nov | -0.128 | 0.0585 | -0.242 | -0.0129 | log_pfp tier 1 |
| plant_periodc_Dec | -0.157 | 0.0578 | -0.271 | -0.0441 | log_pfp tier 1 |
| plant_periodd_Jan | -0.215 | 0.0653 | -0.343 | -0.0872 | log_pfp tier 1 |
| plant_periode_Feb_or_later | -0.312 | 0.146 | -0.598 | -0.0267 | log_pfp tier 1 |
| improvedTRUE | -1.28e-05 | 0.0171 | -0.0336 | 0.0335 | log_pfp tier 1 |
| clim | -0.0127 | 0.0158 | -0.0438 | 0.0183 | log_yield tier 1 |
| clim2 | -0.0193 | 0.0128 | -0.0444 | 0.00586 | log_yield tier 1 |
| OM_usedTRUE | 0.0348 | 0.0211 | -0.00658 | 0.0762 | log_yield tier 1 |
| plant_periodb_Nov | 0.0502 | 0.0584 | -0.0643 | 0.165 | log_yield tier 1 |
| plant_periodc_Dec | 0.0165 | 0.0578 | -0.0968 | 0.13 | log_yield tier 1 |
| plant_periodd_Jan | -0.0656 | 0.0653 | -0.193 | 0.0623 | log_yield tier 1 |
| plant_periode_Feb_or_later | -0.197 | 0.145 | -0.481 | 0.0882 | log_yield tier 1 |
| improvedTRUE | 0.193 | 0.0171 | 0.16 | 0.227 | log_yield tier 1 |
| clim | -0.0204 | 0.0124 | -0.0447 | 0.00389 | log_nrate tier 1 |
| clim2 | 0.0049 | 0.0101 | -0.0148 | 0.0246 | log_nrate tier 1 |
| OM_usedTRUE | -0.116 | 0.0166 | -0.149 | -0.0841 | log_nrate tier 1 |
| plant_periodb_Nov | 0.186 | 0.0458 | 0.0966 | 0.276 | log_nrate tier 1 |
| plant_periodc_Dec | 0.184 | 0.0453 | 0.0956 | 0.273 | log_nrate tier 1 |
| plant_periodd_Jan | 0.16 | 0.0511 | 0.0598 | 0.26 | log_nrate tier 1 |
| plant_periode_Feb_or_later | 0.122 | 0.114 | -0.101 | 0.346 | log_nrate tier 1 |
| improvedTRUE | 0.194 | 0.0134 | 0.168 | 0.22 | log_nrate tier 1 |
| clim | 0.00664 | 0.0249 | -0.0421 | 0.0554 | log_pfp tier 2 (2013-2024 rounds) |
| clim2 | -0.0187 | 0.0197 | -0.0572 | 0.0198 | log_pfp tier 2 (2013-2024 rounds) |
| OM_usedTRUE | 0.144 | 0.0299 | 0.0853 | 0.202 | log_pfp tier 2 (2013-2024 rounds) |
| plant_periodb_Nov | -0.133 | 0.0812 | -0.292 | 0.0262 | log_pfp tier 2 (2013-2024 rounds) |
| plant_periodc_Dec | -0.16 | 0.08 | -0.317 | -0.00276 | log_pfp tier 2 (2013-2024 rounds) |
| plant_periodd_Jan | -0.207 | 0.0899 | -0.383 | -0.031 | log_pfp tier 2 (2013-2024 rounds) |
| plant_periode_Feb_or_later | -0.279 | 0.203 | -0.677 | 0.119 | log_pfp tier 2 (2013-2024 rounds) |
| improvedTRUE | 0.0357 | 0.0256 | -0.0145 | 0.0859 | log_pfp tier 2 (2013-2024 rounds) |
| cover_leftTRUE | -0.0769 | 0.053 | -0.181 | 0.0269 | log_pfp tier 2 (2013-2024 rounds) |
| cultivated_prevTRUE | 0.73 | 0.625 | -0.495 | 1.95 | log_pfp tier 2 (2013-2024 rounds) |
| burnedTRUE | 0.0737 | 0.0341 | 0.00692 | 0.141 | log_pfp tier 2 (2013-2024 rounds) |
| residue_removedTRUE | 0.0942 | 0.0404 | 0.015 | 0.173 | log_pfp tier 2 (2013-2024 rounds) |
| tillageconservation | 0.143 | 0.112 | -0.0774 | 0.363 | log_pfp tier 2 (2013-2024 rounds) |
| tillageother | -0.0181 | 0.351 | -0.706 | 0.67 | log_pfp tier 2 (2013-2024 rounds) |
| clim | -0.0161 | 0.0251 | -0.0652 | 0.0331 | log_yield tier 2 (2013-2024 rounds) |
| clim2 | -0.0204 | 0.0198 | -0.0592 | 0.0183 | log_yield tier 2 (2013-2024 rounds) |
| OM_usedTRUE | 0.0438 | 0.0299 | -0.0149 | 0.102 | log_yield tier 2 (2013-2024 rounds) |
| plant_periodb_Nov | 0.0802 | 0.0816 | -0.0798 | 0.24 | log_yield tier 2 (2013-2024 rounds) |
| plant_periodc_Dec | 0.0371 | 0.0805 | -0.121 | 0.195 | log_yield tier 2 (2013-2024 rounds) |
| plant_periodd_Jan | -0.0543 | 0.0906 | -0.232 | 0.123 | log_yield tier 2 (2013-2024 rounds) |
| plant_periode_Feb_or_later | -0.229 | 0.204 | -0.629 | 0.17 | log_yield tier 2 (2013-2024 rounds) |
| improvedTRUE | 0.247 | 0.0257 | 0.196 | 0.297 | log_yield tier 2 (2013-2024 rounds) |
| cover_leftTRUE | -0.119 | 0.0531 | -0.223 | -0.0148 | log_yield tier 2 (2013-2024 rounds) |
| cultivated_prevTRUE | 1.16 | 0.626 | -0.0666 | 2.39 | log_yield tier 2 (2013-2024 rounds) |
| burnedTRUE | 0.0907 | 0.0342 | 0.0237 | 0.158 | log_yield tier 2 (2013-2024 rounds) |
| residue_removedTRUE | 0.104 | 0.0405 | 0.0248 | 0.184 | log_yield tier 2 (2013-2024 rounds) |
| tillageconservation | 0.0382 | 0.113 | -0.182 | 0.259 | log_yield tier 2 (2013-2024 rounds) |
| tillageother | -0.0651 | 0.352 | -0.754 | 0.624 | log_yield tier 2 (2013-2024 rounds) |
| clim | -0.0179 | 0.0202 | -0.0575 | 0.0217 | log_nrate tier 2 (2013-2024 rounds) |
| clim2 | -0.00458 | 0.0159 | -0.0358 | 0.0266 | log_nrate tier 2 (2013-2024 rounds) |
| OM_usedTRUE | -0.102 | 0.024 | -0.149 | -0.0545 | log_nrate tier 2 (2013-2024 rounds) |
| plant_periodb_Nov | 0.235 | 0.0656 | 0.107 | 0.364 | log_nrate tier 2 (2013-2024 rounds) |
| plant_periodc_Dec | 0.224 | 0.0648 | 0.0974 | 0.351 | log_nrate tier 2 (2013-2024 rounds) |
| plant_periodd_Jan | 0.181 | 0.0728 | 0.0386 | 0.324 | log_nrate tier 2 (2013-2024 rounds) |
| plant_periode_Feb_or_later | 0.0792 | 0.164 | -0.241 | 0.4 | log_nrate tier 2 (2013-2024 rounds) |
| improvedTRUE | 0.213 | 0.0206 | 0.173 | 0.253 | log_nrate tier 2 (2013-2024 rounds) |
| cover_leftTRUE | -0.0334 | 0.0426 | -0.117 | 0.05 | log_nrate tier 2 (2013-2024 rounds) |
| cultivated_prevTRUE | 0.452 | 0.502 | -0.531 | 1.44 | log_nrate tier 2 (2013-2024 rounds) |
| burnedTRUE | 0.0207 | 0.0275 | -0.0332 | 0.0745 | log_nrate tier 2 (2013-2024 rounds) |
| residue_removedTRUE | 0.0106 | 0.0325 | -0.0531 | 0.0743 | log_nrate tier 2 (2013-2024 rounds) |
| tillageconservation | -0.104 | 0.0902 | -0.281 | 0.0725 | log_nrate tier 2 (2013-2024 rounds) |
| tillageother | -0.0244 | 0.283 | -0.578 | 0.529 | log_nrate tier 2 (2013-2024 rounds) |
| clim | 0.0277 | 0.0221 | -0.0155 | 0.071 | log_pfp tier 1 (EA field, 2010-2019) |
| clim2 | -0.0112 | 0.0166 | -0.0437 | 0.0212 | log_pfp tier 1 (EA field, 2010-2019) |
| OM_usedTRUE | 0.135 | 0.028 | 0.0803 | 0.19 | log_pfp tier 1 (EA field, 2010-2019) |
| plant_periodb_Nov | -0.11 | 0.0789 | -0.265 | 0.0448 | log_pfp tier 1 (EA field, 2010-2019) |
| plant_periodc_Dec | -0.119 | 0.0784 | -0.272 | 0.0348 | log_pfp tier 1 (EA field, 2010-2019) |
| plant_periodd_Jan | -0.186 | 0.092 | -0.367 | -0.00571 | log_pfp tier 1 (EA field, 2010-2019) |
| plant_periode_Feb_or_later | -0.0745 | 0.195 | -0.456 | 0.307 | log_pfp tier 1 (EA field, 2010-2019) |
| improvedTRUE | 0.0165 | 0.021 | -0.0247 | 0.0577 | log_pfp tier 1 (EA field, 2010-2019) |

**Table A-C4_spatial_parameters.**  File `tables/C4_spatial_parameters.csv`, 42 rows.

| term | estimate | std.error | conf.low | conf.high | fit | plots |
|---|---|---|---|---|---|---|
| range | 200 | 68.5 | 102 | 391 | log_pfp uncontrolled | 11609 |
| phi | 0.911 | 0.00599 | 0.899 | 0.923 | log_pfp uncontrolled | 11609 |
| sigma_O | 0.197 | 0.0383 | 0.135 | 0.288 | log_pfp uncontrolled | 11609 |
| range | 199 | 67.9 | 102 | 389 | log_pfp tier 1 | 11609 |
| phi | 0.908 | 0.00597 | 0.897 | 0.92 | log_pfp tier 1 | 11609 |
| sigma_O | 0.193 | 0.0372 | 0.133 | 0.282 | log_pfp tier 1 | 11609 |
| range | 145 | 44.6 | 79.4 | 265 | log_yield uncontrolled | 11609 |
| phi | 0.911 | 0.00599 | 0.9 | 0.923 | log_yield uncontrolled | 11609 |
| sigma_O | 0.207 | 0.0357 | 0.148 | 0.29 | log_yield uncontrolled | 11609 |
| range | 141 | 43.7 | 76.9 | 259 | log_yield tier 1 | 11609 |
| phi | 0.905 | 0.00595 | 0.894 | 0.917 | log_yield tier 1 | 11609 |
| sigma_O | 0.211 | 0.0362 | 0.151 | 0.295 | log_yield tier 1 | 11609 |
| range | 88.2 | 32.2 | 43.2 | 180 | log_nrate uncontrolled | 11609 |
| phi | 0.718 | 0.00472 | 0.708 | 0.727 | log_nrate uncontrolled | 11609 |
| sigma_O | 0.183 | 0.0337 | 0.128 | 0.263 | log_nrate uncontrolled | 11609 |
| range | 64.6 | 25.3 | 30 | 139 | log_nrate tier 1 | 11609 |
| phi | 0.709 | 0.00466 | 0.7 | 0.718 | log_nrate tier 1 | 11609 |
| sigma_O | 0.2 | 0.0447 | 0.129 | 0.31 | log_nrate tier 1 | 11609 |
| range | 145 | 55.8 | 68.4 | 308 | log_pfp uncontrolled (2013-2024 rounds) | 5035 |
| phi | 0.895 | 0.00894 | 0.877 | 0.912 | log_pfp uncontrolled (2013-2024 rounds) | 5035 |
| sigma_O | 0.175 | 0.0326 | 0.121 | 0.252 | log_pfp uncontrolled (2013-2024 rounds) | 5035 |
| range | 132 | 51.7 | 60.9 | 284 | log_pfp tier 2 (2013-2024 rounds) | 5035 |
| phi | 0.89 | 0.0089 | 0.873 | 0.908 | log_pfp tier 2 (2013-2024 rounds) | 5035 |
| sigma_O | 0.178 | 0.0329 | 0.124 | 0.255 | log_pfp tier 2 (2013-2024 rounds) | 5035 |
| range | 122 | 49.5 | 54.8 | 270 | log_yield uncontrolled (2013-2024 rounds) | 5035 |
| phi | 0.903 | 0.00903 | 0.886 | 0.921 | log_yield uncontrolled (2013-2024 rounds) | 5035 |
| sigma_O | 0.193 | 0.0374 | 0.132 | 0.283 | log_yield uncontrolled (2013-2024 rounds) | 5035 |
| range | 106 | 44 | 47.1 | 239 | log_yield tier 2 (2013-2024 rounds) | 5035 |
| phi | 0.892 | 0.00892 | 0.875 | 0.91 | log_yield tier 2 (2013-2024 rounds) | 5035 |
| sigma_O | 0.198 | 0.039 | 0.135 | 0.291 | log_yield tier 2 (2013-2024 rounds) | 5035 |
| range | 43.9 | 26.2 | 13.6 | 142 | log_nrate uncontrolled (2013-2024 rounds) | 5035 |
| phi | 0.726 | 0.00726 | 0.712 | 0.74 | log_nrate uncontrolled (2013-2024 rounds) | 5035 |
| sigma_O | 0.251 | 0.101 | 0.114 | 0.552 | log_nrate uncontrolled (2013-2024 rounds) | 5035 |
| range | 24.7 | 29.5 | 2.37 | 257 | log_nrate tier 2 (2013-2024 rounds) | 5035 |
| phi | 0.716 | 0.00715 | 0.702 | 0.73 | log_nrate tier 2 (2013-2024 rounds) | 5035 |
| sigma_O | 0.362 | 0.359 | 0.0518 | 2.52 | log_nrate tier 2 (2013-2024 rounds) | 5035 |
| range | 12.6 | 1.35 | 10.2 | 15.6 | log_pfp uncontrolled (EA field, 2010-2019) | 7231 |
| phi | 0.81 | 0.00746 | 0.796 | 0.825 | log_pfp uncontrolled (EA field, 2010-2019) | 7231 |
| sigma_O | 0.436 | 0.0189 | 0.4 | 0.475 | log_pfp uncontrolled (EA field, 2010-2019) | 7231 |
| range | 12.3 | 1.34 | 9.97 | 15.3 | log_pfp tier 1 (EA field, 2010-2019) | 7231 |
| phi | 0.809 | 0.00744 | 0.794 | 0.823 | log_pfp tier 1 (EA field, 2010-2019) | 7231 |
| sigma_O | 0.433 | 0.0188 | 0.398 | 0.472 | log_pfp tier 1 (EA field, 2010-2019) | 7231 |

**Table A-C5_robustness_controlled.**  File `tables/C5_robustness_controlled.csv`, 44 rows.

| quantity | estimate | se | ci low | ci high | plots | check | controls | pct | pct low | pct high | verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|
| per-year trend | 0.00308 | 0.0027 | -0.00222 | 0.00837 | 27402 | rung L1  | uncontrolled | 0.308 | -0.222 | 0.841 | no significant trend |
| per-year trend | 0.00379 | 0.00275 | -0.0016 | 0.00918 | 27402 | rung L1  | tier 1 | 0.38 | -0.16 | 0.922 | no significant trend |
| per-year trend | -0.0112 | 0.00258 | -0.0163 | -0.0062 | 32028 | rung L2  | uncontrolled | -1.12 | -1.62 | -0.618 | decline |
| per-year trend | -0.0102 | 0.00265 | -0.0154 | -0.00496 | 32028 | rung L2  | tier 1 | -1.01 | -1.52 | -0.495 | decline |
| per-year trend | -0.0172 | 0.00238 | -0.0219 | -0.0125 | 29985 | rung L3  | uncontrolled | -1.71 | -2.16 | -1.25 | decline |
| per-year trend | -0.0153 | 0.00247 | -0.0202 | -0.0105 | 29985 | rung L3  | tier 1 | -1.52 | -1.99 | -1.04 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | rung L4 (main) | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.022 | 0.00326 | -0.0284 | -0.0156 | 11609 | rung L4 (main) | tier 1 | -2.17 | -2.8 | -1.55 | decline |
| per-year trend | 0.00292 | 0.00284 | -0.00265 | 0.0085 | 9381 | rung L5  | uncontrolled | 0.293 | -0.265 | 0.853 | no significant trend |
| per-year trend | 0.00586 | 0.00296 | 4.73e-05 | 0.0117 | 9381 | rung L5  | tier 1 | 0.587 | 0.00473 | 1.17 | increase |
| per-year trend | 0.00157 | 0.00318 | -0.00466 | 0.00781 | 9506 | S6 unshelled harvests dropped | uncontrolled | 0.157 | -0.465 | 0.784 | no significant trend |
| per-year trend | 0.0045 | 0.00326 | -0.00189 | 0.0109 | 9506 | S6 unshelled harvests dropped | tier 1 | 0.451 | -0.189 | 1.09 | no significant trend |
| per-year trend | 0.000173 | 0.00313 | -0.00596 | 0.0063 | 9900 | S8 unshelled ox-cart harvests dropped | uncontrolled | 0.0173 | -0.594 | 0.632 | no significant trend |
| per-year trend | 0.00315 | 0.00322 | -0.00317 | 0.00947 | 9900 | S8 unshelled ox-cart harvests dropped | tier 1 | 0.315 | -0.316 | 0.951 | no significant trend |
| per-year trend | -0.0218 | 0.00481 | -0.0312 | -0.0123 | 7231 | plots with EA coordinates only (no 2024) | uncontrolled | -2.15 | -3.07 | -1.23 | decline |
| per-year trend | -0.0189 | 0.00573 | -0.0302 | -0.00768 | 7231 | plots with EA coordinates only (no 2024) | tier 1 | -1.87 | -2.97 | -0.765 | decline |
| per-year trend | -0.0218 | 0.00456 | -0.0308 | -0.0129 | 7732 | planting month, 2013-2024 plots with half-month known | uncontrolled | -2.16 | -3.03 | -1.28 | decline |
| per-year trend | -0.0239 | 0.0045 | -0.0327 | -0.0151 | 7732 | planting month, 2013-2024 plots with half-month known | tier 1 | -2.37 | -3.22 | -1.5 | decline |
| per-year trend | -0.0218 | 0.00456 | -0.0308 | -0.0129 | 7732 | planting half-month, 2013-2024 plots with half-month known | uncontrolled | -2.16 | -3.03 | -1.28 | decline |
| per-year trend | -0.024 | 0.00451 | -0.0328 | -0.0151 | 7732 | planting half-month, 2013-2024 plots with half-month known | tier 1 | -2.37 | -3.23 | -1.5 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | planting half-month, half unknown as own level (all rounds) | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.0239 | 0.00393 | -0.0316 | -0.0162 | 11609 | planting half-month, half unknown as own level (all rounds) | tier 1 | -2.36 | -3.11 | -1.61 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | district-mean climate for every plot | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.0216 | 0.00323 | -0.028 | -0.0153 | 11609 | district-mean climate for every plot | tier 1 | -2.14 | -2.76 | -1.52 | decline |
| per-year trend | -0.0168 | 0.00322 | -0.0232 | -0.0105 | 11609 | no district fixed effects | uncontrolled | -1.67 | -2.29 | -1.05 | decline |
| per-year trend | -0.0143 | 0.00349 | -0.0211 | -0.00747 | 11609 | no district fixed effects | tier 1 | -1.42 | -2.09 | -0.744 | decline |
| per-year trend | -0.0181 | 0.00227 | -0.0225 | -0.0136 | 11609 | unweighted | uncontrolled | -1.79 | -2.23 | -1.35 | decline |
| per-year trend | -0.0167 | 0.00241 | -0.0214 | -0.0119 | 11609 | unweighted | tier 1 | -1.65 | -2.12 | -1.19 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | climate index spei_DJFMA | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.0207 | 0.00318 | -0.027 | -0.0145 | 11609 | climate index spei_DJFMA | tier 1 | -2.05 | -2.66 | -1.44 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | climate index spei_JF | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.0221 | 0.00305 | -0.0281 | -0.0161 | 11609 | climate index spei_JF | tier 1 | -2.18 | -2.77 | -1.6 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | climate index spi_JF | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.024 | 0.00312 | -0.0302 | -0.0179 | 11609 | climate index spi_JF | tier 1 | -2.38 | -2.97 | -1.78 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | climate index spi_JFM | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.024 | 0.0033 | -0.0305 | -0.0175 | 11609 | climate index spi_JFM | tier 1 | -2.37 | -3 | -1.74 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | climate index spi_DJFMA | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.0228 | 0.00315 | -0.029 | -0.0166 | 11609 | climate index spi_DJFMA | tier 1 | -2.25 | -2.85 | -1.65 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | climate index anom_JF | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.024 | 0.00315 | -0.0302 | -0.0178 | 11609 | climate index anom_JF | tier 1 | -2.37 | -2.97 | -1.77 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | climate index anom_JFM | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.0235 | 0.00332 | -0.03 | -0.017 | 11609 | climate index anom_JFM | tier 1 | -2.33 | -2.96 | -1.69 | decline |
| per-year trend | -0.0227 | 0.00298 | -0.0285 | -0.0169 | 11609 | climate index anom_DJFMA | uncontrolled | -2.24 | -2.81 | -1.67 | decline |
| per-year trend | -0.0221 | 0.00315 | -0.0282 | -0.0159 | 11609 | climate index anom_DJFMA | tier 1 | -2.18 | -2.78 | -1.58 | decline |

**Table A-C6_svc_slope_summary.**  File `tables/C6_svc_slope_summary.csv`, 1 rows.

| grid cells | median pct year | p10 pct year | p90 pct year | share cells negative | sd zeta per year | sanity ok |
|---|---|---|---|---|---|---|
| 3909 | -1.38 | -5.27 | 0.668 | 0.741 | 0.0294 | TRUE |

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

| term | estimate | std.error | conf.low | conf.high | model | scale |
|---|---|---|---|---|---|---|
| (Intercept) | 5.26 | 0.15 | 4.96 | 5.55 | M3 | log |
| N | 0.0126 | 0.00106 | 0.0105 | 0.0147 | M3 | log |
| N2 | -0.00263 | 0.000158 | -0.00294 | -0.00232 | M3 | log |
| R | 0.236 | 0.0362 | 0.165 | 0.307 | M3 | log |
| R2 | -0.0143 | 0.00254 | -0.0193 | -0.00937 | M3 | log |
| CV | -0.266 | 0.0762 | -0.416 | -0.117 | M3 | log |
| NR | -0.0365 | 0.0104 | -0.0568 | -0.0161 | M3 | log |
| NCV | 0.105 | 0.0989 | -0.089 | 0.299 | M3 | log |
| improved | 0.124 | 0.0143 | 0.0959 | 0.152 | M3 | log |
| OM_used | 0.0915 | 0.0174 | 0.0573 | 0.126 | M3 | log |
| log_area | -0.219 | 0.00902 | -0.237 | -0.202 | M3 | log |
| t | -0.249 | 0.0139 | -0.277 | -0.222 | M3 | log |

**Table A-RC2_coefficients_additive.**  File `tables/RC2_coefficients_additive.csv`, 12 rows.

| term | estimate | std.error | conf.low | conf.high | model | scale |
|---|---|---|---|---|---|---|
| (Intercept) | -243 | 188 | -612 | 126 | M3 | additive |
| N | 10.7 | 1.86 | 7.01 | 14.3 | M3 | additive |
| N2 | -0.54 | 0.212 | -0.955 | -0.125 | M3 | additive |
| R | 248 | 48.3 | 153 | 343 | M3 | additive |
| R2 | -16.5 | 3.38 | -23.2 | -9.91 | M3 | additive |
| CV | -221 | 102 | -420 | -21.6 | M3 | additive |
| NR | -31.7 | 14.1 | -59.2 | -4.1 | M3 | additive |
| NCV | 9.95 | 134 | -253 | 273 | M3 | additive |
| improved | 214 | 19.2 | 177 | 252 | M3 | additive |
| OM_used | 111 | 23.3 | 65.6 | 157 | M3 | additive |
| log_area | -202 | 12 | -226 | -179 | M3 | additive |
| t | -271 | 18.6 | -307 | -234 | M3 | additive |

**Table A-RC3_curves.**  File `tables/RC3_curves.csv`, 372 rows.

| area | scenario | N | yield | low | high | plots | below zero | scale | future basis |
|---|---|---|---|---|---|---|---|---|---|
| North (Mzimba) | 2050, El Nino | 0 | 366 | 326 | 407 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 10 | 408 | 367 | 452 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 100 | 868 | 788 | 956 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 105 | 894 | 811 | 985 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 110 | 920 | 834 | 1.01e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 115 | 945 | 857 | 1.04e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 120 | 970 | 880 | 1.07e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 125 | 995 | 901 | 1.1e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 130 | 1.02e+03 | 921 | 1.13e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 135 | 1.04e+03 | 941 | 1.16e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 140 | 1.06e+03 | 959 | 1.19e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 145 | 1.08e+03 | 976 | 1.22e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 15 | 430 | 387 | 475 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 150 | 1.1e+03 | 992 | 1.24e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 20 | 453 | 409 | 499 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 25 | 476 | 431 | 524 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 30 | 500 | 453 | 549 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 35 | 524 | 476 | 576 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 40 | 549 | 499 | 603 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 45 | 575 | 523 | 632 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 5 | 387 | 346 | 428 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 50 | 600 | 546 | 661 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 55 | 626 | 569 | 690 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 60 | 653 | 593 | 719 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 65 | 679 | 618 | 747 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 70 | 706 | 644 | 776 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 75 | 733 | 670 | 806 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 80 | 760 | 694 | 836 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 85 | 787 | 718 | 866 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 90 | 814 | 742 | 898 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 95 | 841 | 764 | 927 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 0 | 388 | 346 | 431 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 10 | 431 | 385 | 477 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 100 | 884 | 799 | 974 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 105 | 909 | 822 | 1e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 110 | 933 | 844 | 1.03e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 115 | 957 | 865 | 1.06e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 120 | 981 | 885 | 1.09e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 125 | 1e+03 | 905 | 1.12e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 130 | 1.03e+03 | 925 | 1.14e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 135 | 1.05e+03 | 943 | 1.17e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 140 | 1.07e+03 | 960 | 1.19e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 145 | 1.09e+03 | 975 | 1.21e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 15 | 453 | 407 | 501 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 150 | 1.1e+03 | 990 | 1.23e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 20 | 476 | 428 | 526 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 25 | 500 | 451 | 551 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 30 | 523 | 472 | 577 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 35 | 548 | 494 | 603 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 40 | 573 | 517 | 630 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 45 | 598 | 540 | 658 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 5 | 409 | 365 | 453 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 50 | 623 | 563 | 688 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 55 | 649 | 587 | 717 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 60 | 675 | 610 | 746 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 65 | 701 | 633 | 775 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 70 | 728 | 657 | 804 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 75 | 754 | 682 | 834 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 80 | 780 | 707 | 863 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 85 | 806 | 730 | 892 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 90 | 832 | 755 | 919 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 95 | 858 | 777 | 947 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 0 | 832 | 781 | 884 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 10 | 928 | 875 | 980 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 100 | 1.97e+03 | 1.88e+03 | 2.07e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 105 | 2.03e+03 | 1.93e+03 | 2.14e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 110 | 2.09e+03 | 1.98e+03 | 2.2e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 115 | 2.15e+03 | 2.03e+03 | 2.27e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 120 | 2.2e+03 | 2.08e+03 | 2.34e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 125 | 2.26e+03 | 2.13e+03 | 2.4e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 130 | 2.31e+03 | 2.17e+03 | 2.46e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 135 | 2.37e+03 | 2.22e+03 | 2.52e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 140 | 2.42e+03 | 2.26e+03 | 2.59e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 145 | 2.46e+03 | 2.3e+03 | 2.65e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 15 | 978 | 925 | 1.03e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 150 | 2.51e+03 | 2.33e+03 | 2.71e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 20 | 1.03e+03 | 977 | 1.08e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 25 | 1.08e+03 | 1.03e+03 | 1.13e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 30 | 1.14e+03 | 1.08e+03 | 1.19e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 35 | 1.19e+03 | 1.14e+03 | 1.25e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 40 | 1.25e+03 | 1.19e+03 | 1.3e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 45 | 1.31e+03 | 1.25e+03 | 1.36e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 5 | 879 | 828 | 931 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 50 | 1.36e+03 | 1.31e+03 | 1.42e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 55 | 1.42e+03 | 1.36e+03 | 1.48e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 60 | 1.48e+03 | 1.42e+03 | 1.55e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 65 | 1.54e+03 | 1.48e+03 | 1.61e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 70 | 1.6e+03 | 1.54e+03 | 1.67e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 75 | 1.67e+03 | 1.59e+03 | 1.74e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 80 | 1.73e+03 | 1.65e+03 | 1.8e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 85 | 1.79e+03 | 1.71e+03 | 1.87e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 90 | 1.85e+03 | 1.76e+03 | 1.93e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 95 | 1.91e+03 | 1.82e+03 | 2e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 0 | 881 | 823 | 940 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 10 | 979 | 921 | 1.04e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 100 | 2.01e+03 | 1.91e+03 | 2.1e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 105 | 2.06e+03 | 1.96e+03 | 2.17e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 110 | 2.12e+03 | 2.01e+03 | 2.24e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 115 | 2.17e+03 | 2.06e+03 | 2.31e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 120 | 2.23e+03 | 2.1e+03 | 2.37e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 125 | 2.28e+03 | 2.14e+03 | 2.43e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 130 | 2.33e+03 | 2.19e+03 | 2.49e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 135 | 2.38e+03 | 2.22e+03 | 2.55e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 140 | 2.42e+03 | 2.26e+03 | 2.6e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 145 | 2.47e+03 | 2.3e+03 | 2.66e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 15 | 1.03e+03 | 972 | 1.09e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 150 | 2.51e+03 | 2.33e+03 | 2.71e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 20 | 1.08e+03 | 1.02e+03 | 1.14e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 25 | 1.13e+03 | 1.08e+03 | 1.19e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 30 | 1.19e+03 | 1.13e+03 | 1.25e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 35 | 1.24e+03 | 1.19e+03 | 1.3e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 40 | 1.3e+03 | 1.24e+03 | 1.36e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 45 | 1.36e+03 | 1.3e+03 | 1.42e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 5 | 929 | 872 | 988 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 50 | 1.42e+03 | 1.35e+03 | 1.48e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 55 | 1.47e+03 | 1.41e+03 | 1.54e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 60 | 1.53e+03 | 1.47e+03 | 1.6e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 65 | 1.59e+03 | 1.52e+03 | 1.66e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 70 | 1.65e+03 | 1.58e+03 | 1.72e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 75 | 1.71e+03 | 1.64e+03 | 1.79e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 80 | 1.77e+03 | 1.69e+03 | 1.85e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 85 | 1.83e+03 | 1.75e+03 | 1.91e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 90 | 1.89e+03 | 1.8e+03 | 1.97e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 95 | 1.95e+03 | 1.86e+03 | 2.04e+03 | 376 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 0 | 482 | 435 | 533 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 10 | 544 | 492 | 601 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 100 | 1.27e+03 | 1.15e+03 | 1.41e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 105 | 1.31e+03 | 1.19e+03 | 1.46e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 110 | 1.36e+03 | 1.23e+03 | 1.51e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 115 | 1.4e+03 | 1.27e+03 | 1.56e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 120 | 1.45e+03 | 1.3e+03 | 1.61e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 125 | 1.49e+03 | 1.34e+03 | 1.66e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 130 | 1.53e+03 | 1.38e+03 | 1.71e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 135 | 1.57e+03 | 1.42e+03 | 1.75e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 140 | 1.61e+03 | 1.45e+03 | 1.8e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 145 | 1.65e+03 | 1.49e+03 | 1.84e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 15 | 577 | 523 | 636 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 150 | 1.69e+03 | 1.52e+03 | 1.89e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 20 | 610 | 554 | 675 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 25 | 645 | 587 | 714 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 30 | 681 | 620 | 753 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 35 | 718 | 654 | 794 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 40 | 757 | 688 | 836 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 45 | 796 | 724 | 881 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 5 | 513 | 463 | 566 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 50 | 836 | 760 | 926 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 55 | 876 | 797 | 970 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 60 | 918 | 833 | 1.02e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 65 | 961 | 870 | 1.06e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 70 | 1e+03 | 908 | 1.11e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 75 | 1.05e+03 | 948 | 1.16e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 80 | 1.09e+03 | 987 | 1.21e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 85 | 1.14e+03 | 1.03e+03 | 1.26e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 90 | 1.18e+03 | 1.07e+03 | 1.31e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 95 | 1.22e+03 | 1.11e+03 | 1.36e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 0 | 503 | 452 | 557 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 10 | 565 | 508 | 624 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 100 | 1.28e+03 | 1.16e+03 | 1.43e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 105 | 1.33e+03 | 1.2e+03 | 1.48e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 110 | 1.37e+03 | 1.24e+03 | 1.53e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 115 | 1.41e+03 | 1.28e+03 | 1.58e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 120 | 1.46e+03 | 1.31e+03 | 1.63e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 125 | 1.5e+03 | 1.35e+03 | 1.67e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 130 | 1.54e+03 | 1.39e+03 | 1.72e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 135 | 1.58e+03 | 1.42e+03 | 1.77e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 140 | 1.61e+03 | 1.46e+03 | 1.81e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 145 | 1.65e+03 | 1.49e+03 | 1.86e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 15 | 598 | 538 | 660 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 150 | 1.69e+03 | 1.52e+03 | 1.91e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 20 | 632 | 568 | 698 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 25 | 667 | 600 | 737 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 30 | 704 | 633 | 777 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 35 | 741 | 668 | 819 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 40 | 779 | 703 | 862 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 45 | 818 | 740 | 907 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 5 | 533 | 480 | 590 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 50 | 858 | 777 | 953 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 55 | 899 | 815 | 997 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 60 | 940 | 852 | 1.04e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 65 | 982 | 891 | 1.09e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 70 | 1.02e+03 | 929 | 1.14e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 75 | 1.07e+03 | 967 | 1.18e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 80 | 1.11e+03 | 1e+03 | 1.23e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 85 | 1.15e+03 | 1.04e+03 | 1.28e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 90 | 1.2e+03 | 1.08e+03 | 1.33e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 95 | 1.24e+03 | 1.12e+03 | 1.38e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 0 | 1.1e+03 | 1.06e+03 | 1.14e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 10 | 1.24e+03 | 1.19e+03 | 1.28e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 100 | 2.89e+03 | 2.77e+03 | 3.01e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 105 | 2.99e+03 | 2.86e+03 | 3.12e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 110 | 3.09e+03 | 2.96e+03 | 3.23e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 115 | 3.19e+03 | 3.05e+03 | 3.34e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 120 | 3.29e+03 | 3.15e+03 | 3.45e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 125 | 3.39e+03 | 3.24e+03 | 3.56e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 130 | 3.49e+03 | 3.33e+03 | 3.66e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 135 | 3.58e+03 | 3.42e+03 | 3.77e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 140 | 3.67e+03 | 3.5e+03 | 3.87e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 145 | 3.76e+03 | 3.58e+03 | 3.97e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 15 | 1.31e+03 | 1.27e+03 | 1.36e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 150 | 3.85e+03 | 3.66e+03 | 4.07e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 20 | 1.39e+03 | 1.34e+03 | 1.44e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 25 | 1.47e+03 | 1.42e+03 | 1.52e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 30 | 1.55e+03 | 1.5e+03 | 1.6e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 35 | 1.63e+03 | 1.59e+03 | 1.69e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 40 | 1.72e+03 | 1.67e+03 | 1.78e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 45 | 1.81e+03 | 1.75e+03 | 1.87e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 5 | 1.17e+03 | 1.13e+03 | 1.21e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 50 | 1.9e+03 | 1.84e+03 | 1.97e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 55 | 1.99e+03 | 1.93e+03 | 2.06e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 60 | 2.09e+03 | 2.03e+03 | 2.16e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 65 | 2.19e+03 | 2.12e+03 | 2.26e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 70 | 2.28e+03 | 2.21e+03 | 2.37e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 75 | 2.38e+03 | 2.3e+03 | 2.47e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 80 | 2.48e+03 | 2.39e+03 | 2.58e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 85 | 2.58e+03 | 2.49e+03 | 2.68e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 90 | 2.69e+03 | 2.58e+03 | 2.79e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 95 | 2.79e+03 | 2.68e+03 | 2.91e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 0 | 1.14e+03 | 1.1e+03 | 1.19e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 10 | 1.29e+03 | 1.24e+03 | 1.34e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 100 | 2.92e+03 | 2.81e+03 | 3.05e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 105 | 3.02e+03 | 2.9e+03 | 3.15e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 110 | 3.12e+03 | 2.99e+03 | 3.26e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 115 | 3.22e+03 | 3.08e+03 | 3.36e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 120 | 3.31e+03 | 3.16e+03 | 3.47e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 125 | 3.4e+03 | 3.25e+03 | 3.57e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 130 | 3.5e+03 | 3.33e+03 | 3.68e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 135 | 3.59e+03 | 3.41e+03 | 3.79e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 140 | 3.67e+03 | 3.48e+03 | 3.89e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 145 | 3.76e+03 | 3.55e+03 | 3.98e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 15 | 1.36e+03 | 1.32e+03 | 1.41e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 150 | 3.84e+03 | 3.62e+03 | 4.06e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 20 | 1.44e+03 | 1.39e+03 | 1.49e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 25 | 1.52e+03 | 1.47e+03 | 1.57e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 30 | 1.6e+03 | 1.55e+03 | 1.66e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 35 | 1.69e+03 | 1.64e+03 | 1.74e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 40 | 1.77e+03 | 1.72e+03 | 1.83e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 45 | 1.86e+03 | 1.81e+03 | 1.92e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 5 | 1.21e+03 | 1.17e+03 | 1.26e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 50 | 1.95e+03 | 1.89e+03 | 2.02e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 55 | 2.04e+03 | 1.98e+03 | 2.11e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 60 | 2.14e+03 | 2.07e+03 | 2.21e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 65 | 2.23e+03 | 2.16e+03 | 2.31e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 70 | 2.33e+03 | 2.25e+03 | 2.41e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 75 | 2.43e+03 | 2.35e+03 | 2.51e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 80 | 2.53e+03 | 2.44e+03 | 2.62e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 85 | 2.63e+03 | 2.53e+03 | 2.72e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 90 | 2.72e+03 | 2.62e+03 | 2.83e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 95 | 2.82e+03 | 2.71e+03 | 2.94e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 0 | 302 | 271 | 334 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 10 | 337 | 303 | 373 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 100 | 713 | 638 | 792 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 105 | 734 | 657 | 816 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 110 | 755 | 675 | 841 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 115 | 776 | 693 | 865 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 120 | 796 | 711 | 887 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 125 | 815 | 728 | 909 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 130 | 834 | 744 | 932 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 135 | 852 | 760 | 953 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 140 | 869 | 774 | 974 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 145 | 886 | 787 | 995 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 15 | 356 | 320 | 392 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 150 | 902 | 799 | 1.02e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 20 | 374 | 337 | 412 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 25 | 393 | 355 | 433 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 30 | 413 | 373 | 455 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 35 | 433 | 391 | 477 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 40 | 454 | 410 | 499 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 45 | 474 | 429 | 522 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 5 | 320 | 287 | 353 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 50 | 495 | 449 | 545 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 55 | 517 | 468 | 569 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 60 | 538 | 487 | 594 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 65 | 560 | 507 | 618 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 70 | 582 | 526 | 643 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 75 | 604 | 544 | 668 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 80 | 626 | 563 | 694 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 85 | 648 | 583 | 720 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 90 | 670 | 602 | 744 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 95 | 692 | 620 | 768 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 0 | 331 | 296 | 367 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 10 | 367 | 329 | 406 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 100 | 740 | 659 | 831 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 105 | 760 | 676 | 854 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 110 | 780 | 693 | 876 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 115 | 799 | 710 | 899 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 120 | 817 | 725 | 920 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 125 | 835 | 740 | 941 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 130 | 852 | 753 | 961 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 135 | 869 | 767 | 980 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 140 | 884 | 779 | 999 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 145 | 899 | 790 | 1.02e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 15 | 386 | 347 | 426 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 150 | 912 | 800 | 1.03e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 20 | 405 | 364 | 448 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 25 | 425 | 382 | 469 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 30 | 445 | 401 | 492 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 35 | 465 | 419 | 514 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 40 | 486 | 438 | 537 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 45 | 507 | 457 | 561 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 5 | 349 | 313 | 387 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 50 | 528 | 476 | 585 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 55 | 549 | 495 | 611 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 60 | 571 | 515 | 635 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 65 | 592 | 533 | 659 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 70 | 614 | 552 | 684 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 75 | 635 | 570 | 709 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 80 | 657 | 587 | 733 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 85 | 678 | 606 | 758 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 90 | 699 | 624 | 783 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 95 | 720 | 642 | 807 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 0 | 686 | 655 | 716 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 10 | 764 | 733 | 794 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 100 | 1.62e+03 | 1.53e+03 | 1.71e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 105 | 1.66e+03 | 1.57e+03 | 1.76e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 110 | 1.71e+03 | 1.61e+03 | 1.82e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 115 | 1.76e+03 | 1.65e+03 | 1.87e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 120 | 1.8e+03 | 1.69e+03 | 1.92e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 125 | 1.85e+03 | 1.73e+03 | 1.97e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 130 | 1.89e+03 | 1.77e+03 | 2.02e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 135 | 1.93e+03 | 1.8e+03 | 2.07e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 140 | 1.97e+03 | 1.83e+03 | 2.11e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 145 | 2.01e+03 | 1.86e+03 | 2.16e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 15 | 806 | 775 | 836 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 150 | 2.04e+03 | 1.89e+03 | 2.2e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 20 | 848 | 817 | 881 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 25 | 892 | 859 | 926 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 30 | 936 | 902 | 973 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 35 | 982 | 946 | 1.02e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 40 | 1.03e+03 | 991 | 1.07e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 45 | 1.07e+03 | 1.04e+03 | 1.12e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 5 | 724 | 694 | 754 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 50 | 1.12e+03 | 1.08e+03 | 1.17e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 55 | 1.17e+03 | 1.13e+03 | 1.22e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 60 | 1.22e+03 | 1.17e+03 | 1.27e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 65 | 1.27e+03 | 1.22e+03 | 1.32e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 70 | 1.32e+03 | 1.26e+03 | 1.38e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 75 | 1.37e+03 | 1.31e+03 | 1.43e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 80 | 1.42e+03 | 1.36e+03 | 1.49e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 85 | 1.47e+03 | 1.4e+03 | 1.54e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 90 | 1.52e+03 | 1.45e+03 | 1.6e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 95 | 1.57e+03 | 1.49e+03 | 1.65e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 0 | 749 | 717 | 782 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 10 | 831 | 798 | 863 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 100 | 1.68e+03 | 1.58e+03 | 1.77e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 105 | 1.72e+03 | 1.62e+03 | 1.82e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 110 | 1.77e+03 | 1.65e+03 | 1.87e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 115 | 1.81e+03 | 1.69e+03 | 1.92e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 120 | 1.85e+03 | 1.73e+03 | 1.97e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 125 | 1.89e+03 | 1.76e+03 | 2.02e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 130 | 1.93e+03 | 1.8e+03 | 2.07e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 135 | 1.97e+03 | 1.82e+03 | 2.11e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 140 | 2e+03 | 1.85e+03 | 2.15e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 145 | 2.04e+03 | 1.87e+03 | 2.2e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 15 | 874 | 840 | 906 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 150 | 2.07e+03 | 1.9e+03 | 2.24e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 20 | 918 | 883 | 949 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 25 | 962 | 926 | 994 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 30 | 1.01e+03 | 969 | 1.04e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 35 | 1.05e+03 | 1.01e+03 | 1.09e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 40 | 1.1e+03 | 1.06e+03 | 1.14e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 45 | 1.15e+03 | 1.1e+03 | 1.19e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 5 | 790 | 757 | 823 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 50 | 1.2e+03 | 1.15e+03 | 1.24e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 55 | 1.24e+03 | 1.19e+03 | 1.29e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 60 | 1.29e+03 | 1.24e+03 | 1.34e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 65 | 1.34e+03 | 1.28e+03 | 1.4e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 70 | 1.39e+03 | 1.33e+03 | 1.45e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 75 | 1.44e+03 | 1.37e+03 | 1.5e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 80 | 1.49e+03 | 1.41e+03 | 1.56e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 85 | 1.54e+03 | 1.46e+03 | 1.61e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 90 | 1.58e+03 | 1.5e+03 | 1.66e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 95 | 1.63e+03 | 1.54e+03 | 1.72e+03 | 400 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |

**Table A-RC3_curves_additive.**  File `tables/RC3_curves_additive.csv`, 372 rows.

| area | scenario | N | yield | low | high | plots | below zero | scale | future basis |
|---|---|---|---|---|---|---|---|---|---|
| North (Mzimba) | 2050, El Nino | 0 | -103 | -256 | 54.1 | 376 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 10 | -14.6 | -160 | 134 | 376 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 100 | 736 | 579 | 891 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 105 | 775 | 616 | 932 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 110 | 814 | 655 | 973 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 115 | 853 | 692 | 1.01e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 120 | 891 | 730 | 1.05e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 125 | 929 | 767 | 1.09e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 130 | 967 | 804 | 1.13e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 135 | 1e+03 | 841 | 1.17e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 140 | 1.04e+03 | 877 | 1.21e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 145 | 1.08e+03 | 913 | 1.25e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 15 | 29.4 | -115 | 173 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 150 | 1.12e+03 | 949 | 1.29e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 20 | 73.1 | -69.4 | 214 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 25 | 117 | -23.4 | 255 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 30 | 160 | 21.3 | 296 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 35 | 203 | 66.5 | 339 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 40 | 245 | 110 | 381 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 45 | 288 | 152 | 425 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 5 | -58.8 | -207 | 95.3 | 376 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 50 | 330 | 193 | 471 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 55 | 372 | 236 | 516 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 60 | 413 | 277 | 558 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 65 | 454 | 318 | 600 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 70 | 495 | 356 | 642 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 75 | 536 | 392 | 683 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 80 | 577 | 428 | 725 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 85 | 617 | 466 | 767 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 90 | 657 | 504 | 809 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino | 95 | 697 | 542 | 850 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 0 | -60.4 | -216 | 101 | 376 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 10 | 24.7 | -128 | 179 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 100 | 742 | 583 | 912 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 105 | 780 | 618 | 951 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 110 | 817 | 653 | 990 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 115 | 854 | 688 | 1.03e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 120 | 890 | 720 | 1.07e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 125 | 926 | 753 | 1.1e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 130 | 962 | 789 | 1.14e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 135 | 998 | 825 | 1.17e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 140 | 1.03e+03 | 860 | 1.21e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 145 | 1.07e+03 | 893 | 1.25e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 15 | 66.9 | -86.9 | 220 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 150 | 1.1e+03 | 925 | 1.29e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 20 | 109 | -41 | 262 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 25 | 150 | 2.59 | 301 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 30 | 192 | 45.9 | 341 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 35 | 233 | 90 | 380 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 40 | 274 | 131 | 424 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 45 | 314 | 175 | 468 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 5 | -17.7 | -170 | 141 | 376 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 50 | 354 | 217 | 510 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 55 | 395 | 260 | 551 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 60 | 434 | 298 | 592 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 65 | 474 | 334 | 632 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 70 | 513 | 368 | 672 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 75 | 552 | 401 | 713 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 80 | 591 | 438 | 753 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 85 | 629 | 475 | 793 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 90 | 667 | 512 | 833 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino | 95 | 705 | 547 | 873 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 0 | 788 | 691 | 889 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 10 | 877 | 792 | 970 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 100 | 1.63e+03 | 1.56e+03 | 1.7e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 105 | 1.67e+03 | 1.59e+03 | 1.74e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 110 | 1.71e+03 | 1.63e+03 | 1.78e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 115 | 1.74e+03 | 1.67e+03 | 1.82e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 120 | 1.78e+03 | 1.7e+03 | 1.87e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 125 | 1.82e+03 | 1.74e+03 | 1.91e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 130 | 1.86e+03 | 1.77e+03 | 1.95e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 135 | 1.9e+03 | 1.8e+03 | 1.99e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 140 | 1.93e+03 | 1.84e+03 | 2.03e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 145 | 1.97e+03 | 1.87e+03 | 2.07e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 15 | 921 | 843 | 1.01e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 150 | 2.01e+03 | 1.9e+03 | 2.11e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 20 | 965 | 890 | 1.05e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 25 | 1.01e+03 | 936 | 1.09e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 30 | 1.05e+03 | 982 | 1.13e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 35 | 1.09e+03 | 1.03e+03 | 1.17e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 40 | 1.14e+03 | 1.07e+03 | 1.21e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 45 | 1.18e+03 | 1.12e+03 | 1.25e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 5 | 833 | 742 | 930 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 50 | 1.22e+03 | 1.16e+03 | 1.29e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 55 | 1.26e+03 | 1.2e+03 | 1.33e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 60 | 1.3e+03 | 1.24e+03 | 1.37e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 65 | 1.35e+03 | 1.28e+03 | 1.41e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 70 | 1.39e+03 | 1.32e+03 | 1.46e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 75 | 1.43e+03 | 1.36e+03 | 1.5e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 80 | 1.47e+03 | 1.4e+03 | 1.54e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 85 | 1.51e+03 | 1.44e+03 | 1.58e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 90 | 1.55e+03 | 1.48e+03 | 1.62e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino | 95 | 1.59e+03 | 1.52e+03 | 1.66e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 0 | 831 | 743 | 928 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 10 | 917 | 838 | 1.01e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 100 | 1.63e+03 | 1.56e+03 | 1.71e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 105 | 1.67e+03 | 1.59e+03 | 1.75e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 110 | 1.71e+03 | 1.62e+03 | 1.79e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 115 | 1.75e+03 | 1.66e+03 | 1.83e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 120 | 1.78e+03 | 1.69e+03 | 1.87e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 125 | 1.82e+03 | 1.72e+03 | 1.91e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 130 | 1.85e+03 | 1.76e+03 | 1.95e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 135 | 1.89e+03 | 1.79e+03 | 1.99e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 140 | 1.93e+03 | 1.82e+03 | 2.03e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 145 | 1.96e+03 | 1.85e+03 | 2.07e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 15 | 959 | 885 | 1.04e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 150 | 2e+03 | 1.88e+03 | 2.11e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 20 | 1e+03 | 933 | 1.08e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 25 | 1.04e+03 | 977 | 1.12e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 30 | 1.08e+03 | 1.02e+03 | 1.16e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 35 | 1.12e+03 | 1.06e+03 | 1.2e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 40 | 1.17e+03 | 1.1e+03 | 1.24e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 45 | 1.21e+03 | 1.14e+03 | 1.28e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 5 | 874 | 791 | 967 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 50 | 1.25e+03 | 1.18e+03 | 1.31e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 55 | 1.29e+03 | 1.22e+03 | 1.35e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 60 | 1.33e+03 | 1.26e+03 | 1.39e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 65 | 1.37e+03 | 1.3e+03 | 1.43e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 70 | 1.4e+03 | 1.34e+03 | 1.47e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 75 | 1.44e+03 | 1.38e+03 | 1.51e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 80 | 1.48e+03 | 1.41e+03 | 1.55e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 85 | 1.52e+03 | 1.45e+03 | 1.59e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 90 | 1.56e+03 | 1.49e+03 | 1.63e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, no El Nino | 95 | 1.6e+03 | 1.52e+03 | 1.67e+03 | 376 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 0 | 232 | 110 | 375 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 10 | 370 | 245 | 514 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 100 | 1.57e+03 | 1.44e+03 | 1.71e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 105 | 1.63e+03 | 1.5e+03 | 1.78e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 110 | 1.7e+03 | 1.57e+03 | 1.84e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 115 | 1.76e+03 | 1.63e+03 | 1.9e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 120 | 1.82e+03 | 1.69e+03 | 1.97e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 125 | 1.89e+03 | 1.75e+03 | 2.03e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 130 | 1.95e+03 | 1.81e+03 | 2.1e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 135 | 2.01e+03 | 1.87e+03 | 2.16e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 140 | 2.07e+03 | 1.93e+03 | 2.23e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 145 | 2.14e+03 | 1.99e+03 | 2.29e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 15 | 439 | 316 | 583 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 150 | 2.2e+03 | 2.05e+03 | 2.35e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 20 | 508 | 386 | 650 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 25 | 576 | 452 | 718 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 30 | 644 | 521 | 786 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 35 | 712 | 587 | 851 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 40 | 779 | 654 | 916 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 45 | 847 | 722 | 983 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 5 | 301 | 179 | 445 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 50 | 914 | 791 | 1.05e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 55 | 980 | 859 | 1.12e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 60 | 1.05e+03 | 926 | 1.19e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 65 | 1.11e+03 | 993 | 1.25e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 70 | 1.18e+03 | 1.06e+03 | 1.32e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 75 | 1.24e+03 | 1.12e+03 | 1.38e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 80 | 1.31e+03 | 1.19e+03 | 1.45e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 85 | 1.37e+03 | 1.25e+03 | 1.51e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 90 | 1.44e+03 | 1.32e+03 | 1.58e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino | 95 | 1.5e+03 | 1.38e+03 | 1.64e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 0 | 262 | 141 | 409 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 10 | 398 | 275 | 546 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 100 | 1.57e+03 | 1.44e+03 | 1.71e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 105 | 1.63e+03 | 1.5e+03 | 1.77e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 110 | 1.69e+03 | 1.56e+03 | 1.83e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 115 | 1.75e+03 | 1.62e+03 | 1.9e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 120 | 1.81e+03 | 1.68e+03 | 1.96e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 125 | 1.88e+03 | 1.74e+03 | 2.02e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 130 | 1.94e+03 | 1.8e+03 | 2.08e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 135 | 2e+03 | 1.86e+03 | 2.15e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 140 | 2.06e+03 | 1.91e+03 | 2.21e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 145 | 2.12e+03 | 1.97e+03 | 2.27e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 15 | 465 | 341 | 611 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 150 | 2.18e+03 | 2.03e+03 | 2.33e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 20 | 532 | 407 | 677 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 25 | 598 | 475 | 742 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 30 | 665 | 542 | 807 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 35 | 731 | 610 | 872 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 40 | 797 | 677 | 939 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 45 | 862 | 743 | 1.01e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 5 | 330 | 210 | 477 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 50 | 928 | 807 | 1.07e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 55 | 993 | 871 | 1.14e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 60 | 1.06e+03 | 937 | 1.2e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 65 | 1.12e+03 | 1e+03 | 1.26e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 70 | 1.19e+03 | 1.07e+03 | 1.33e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 75 | 1.25e+03 | 1.13e+03 | 1.39e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 80 | 1.31e+03 | 1.2e+03 | 1.45e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 85 | 1.38e+03 | 1.26e+03 | 1.52e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 90 | 1.44e+03 | 1.32e+03 | 1.58e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino | 95 | 1.5e+03 | 1.38e+03 | 1.64e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 0 | 1.12e+03 | 1.06e+03 | 1.18e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 10 | 1.26e+03 | 1.21e+03 | 1.31e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 100 | 2.46e+03 | 2.4e+03 | 2.52e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 105 | 2.52e+03 | 2.46e+03 | 2.59e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 110 | 2.59e+03 | 2.52e+03 | 2.65e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 115 | 2.65e+03 | 2.59e+03 | 2.72e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 120 | 2.71e+03 | 2.65e+03 | 2.78e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 125 | 2.78e+03 | 2.71e+03 | 2.85e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 130 | 2.84e+03 | 2.77e+03 | 2.91e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 135 | 2.9e+03 | 2.83e+03 | 2.98e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 140 | 2.96e+03 | 2.89e+03 | 3.04e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 145 | 3.03e+03 | 2.95e+03 | 3.1e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 15 | 1.33e+03 | 1.28e+03 | 1.38e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 150 | 3.09e+03 | 3.01e+03 | 3.17e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 20 | 1.4e+03 | 1.35e+03 | 1.44e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 25 | 1.47e+03 | 1.42e+03 | 1.51e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 30 | 1.53e+03 | 1.49e+03 | 1.58e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 35 | 1.6e+03 | 1.56e+03 | 1.64e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 40 | 1.67e+03 | 1.63e+03 | 1.71e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 45 | 1.74e+03 | 1.7e+03 | 1.78e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 5 | 1.19e+03 | 1.14e+03 | 1.24e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 50 | 1.8e+03 | 1.76e+03 | 1.85e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 55 | 1.87e+03 | 1.83e+03 | 1.91e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 60 | 1.94e+03 | 1.89e+03 | 1.98e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 65 | 2e+03 | 1.96e+03 | 2.05e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 70 | 2.07e+03 | 2.02e+03 | 2.12e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 75 | 2.13e+03 | 2.09e+03 | 2.19e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 80 | 2.2e+03 | 2.15e+03 | 2.25e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 85 | 2.27e+03 | 2.21e+03 | 2.32e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 90 | 2.33e+03 | 2.28e+03 | 2.39e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino | 95 | 2.39e+03 | 2.34e+03 | 2.45e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 0 | 1.15e+03 | 1.1e+03 | 1.21e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 10 | 1.29e+03 | 1.24e+03 | 1.34e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 100 | 2.46e+03 | 2.4e+03 | 2.51e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 105 | 2.52e+03 | 2.46e+03 | 2.58e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 110 | 2.58e+03 | 2.52e+03 | 2.64e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 115 | 2.64e+03 | 2.58e+03 | 2.71e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 120 | 2.7e+03 | 2.64e+03 | 2.77e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 125 | 2.77e+03 | 2.7e+03 | 2.83e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 130 | 2.83e+03 | 2.76e+03 | 2.9e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 135 | 2.89e+03 | 2.81e+03 | 2.96e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 140 | 2.95e+03 | 2.87e+03 | 3.03e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 145 | 3.01e+03 | 2.93e+03 | 3.09e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 15 | 1.36e+03 | 1.31e+03 | 1.41e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 150 | 3.07e+03 | 2.99e+03 | 3.15e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 20 | 1.42e+03 | 1.38e+03 | 1.47e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 25 | 1.49e+03 | 1.44e+03 | 1.54e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 30 | 1.56e+03 | 1.51e+03 | 1.6e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 35 | 1.62e+03 | 1.58e+03 | 1.66e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 40 | 1.69e+03 | 1.65e+03 | 1.73e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 45 | 1.75e+03 | 1.71e+03 | 1.79e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 5 | 1.22e+03 | 1.17e+03 | 1.28e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 50 | 1.82e+03 | 1.78e+03 | 1.86e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 55 | 1.88e+03 | 1.84e+03 | 1.93e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 60 | 1.95e+03 | 1.91e+03 | 1.99e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 65 | 2.01e+03 | 1.97e+03 | 2.06e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 70 | 2.08e+03 | 2.03e+03 | 2.12e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 75 | 2.14e+03 | 2.09e+03 | 2.19e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 80 | 2.2e+03 | 2.16e+03 | 2.25e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 85 | 2.27e+03 | 2.22e+03 | 2.32e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 90 | 2.33e+03 | 2.28e+03 | 2.39e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, no El Nino | 95 | 2.39e+03 | 2.34e+03 | 2.45e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 0 | -224 | -367 | -99.5 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 10 | -144 | -285 | -20.8 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 100 | 524 | 382 | 655 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 105 | 559 | 413 | 692 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 110 | 593 | 445 | 729 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 115 | 627 | 478 | 766 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 120 | 661 | 510 | 802 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 125 | 694 | 541 | 839 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 130 | 728 | 571 | 875 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 135 | 761 | 601 | 914 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 140 | 793 | 632 | 952 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 145 | 826 | 663 | 990 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 15 | -105 | -245 | 21 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 150 | 858 | 693 | 1.02e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 20 | -65.6 | -205 | 58.8 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 25 | -26.7 | -167 | 96.5 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 30 | 11.9 | -127 | 134 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 35 | 50.2 | -86.8 | 171 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 40 | 88.3 | -46.1 | 208 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 45 | 126 | -6.04 | 245 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 5 | -184 | -325 | -62.4 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 50 | 164 | 32.5 | 283 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 55 | 201 | 70.4 | 321 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 60 | 238 | 107 | 359 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 65 | 275 | 143 | 396 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 70 | 311 | 178 | 433 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 75 | 347 | 213 | 471 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 80 | 383 | 249 | 507 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 85 | 419 | 285 | 544 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 90 | 454 | 318 | 582 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino | 95 | 489 | 350 | 619 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 0 | -153 | -301 | -19.9 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 10 | -78.1 | -224 | 51.8 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 100 | 546 | 393 | 686 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 105 | 578 | 424 | 719 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 110 | 609 | 456 | 753 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 115 | 641 | 488 | 785 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 120 | 672 | 515 | 817 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 125 | 703 | 541 | 850 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 130 | 734 | 569 | 884 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 135 | 765 | 596 | 917 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 140 | 795 | 624 | 949 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 145 | 825 | 655 | 982 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 15 | -41.2 | -186 | 87 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 150 | 854 | 685 | 1.01e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 20 | -4.51 | -150 | 127 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 25 | 31.9 | -114 | 164 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 30 | 68 | -75.9 | 201 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 35 | 104 | -38.5 | 238 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 40 | 139 | -3.81 | 274 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 45 | 175 | 31 | 309 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 5 | -115 | -262 | 16.9 | 400 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 50 | 210 | 65.6 | 344 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 55 | 245 | 102 | 378 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 60 | 279 | 137 | 410 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 65 | 313 | 170 | 442 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 70 | 347 | 203 | 477 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 75 | 381 | 236 | 512 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 80 | 415 | 269 | 547 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 85 | 448 | 301 | 582 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 90 | 481 | 332 | 617 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino | 95 | 513 | 363 | 651 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 0 | 664 | 603 | 726 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 10 | 743 | 689 | 799 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 100 | 1.41e+03 | 1.33e+03 | 1.49e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 105 | 1.45e+03 | 1.36e+03 | 1.53e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 110 | 1.48e+03 | 1.39e+03 | 1.57e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 115 | 1.51e+03 | 1.42e+03 | 1.61e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 120 | 1.55e+03 | 1.45e+03 | 1.65e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 125 | 1.58e+03 | 1.48e+03 | 1.68e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 130 | 1.62e+03 | 1.51e+03 | 1.72e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 135 | 1.65e+03 | 1.54e+03 | 1.76e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 140 | 1.68e+03 | 1.57e+03 | 1.79e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 145 | 1.71e+03 | 1.6e+03 | 1.83e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 15 | 783 | 731 | 836 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 150 | 1.75e+03 | 1.63e+03 | 1.87e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 20 | 822 | 771 | 870 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 25 | 861 | 810 | 910 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 30 | 899 | 850 | 949 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 35 | 938 | 891 | 987 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 40 | 976 | 931 | 1.03e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 45 | 1.01e+03 | 967 | 1.06e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 5 | 704 | 647 | 764 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 50 | 1.05e+03 | 1e+03 | 1.1e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 55 | 1.09e+03 | 1.04e+03 | 1.14e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 60 | 1.13e+03 | 1.07e+03 | 1.18e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 65 | 1.16e+03 | 1.1e+03 | 1.22e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 70 | 1.2e+03 | 1.14e+03 | 1.26e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 75 | 1.23e+03 | 1.17e+03 | 1.3e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 80 | 1.27e+03 | 1.21e+03 | 1.34e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 85 | 1.31e+03 | 1.24e+03 | 1.38e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 90 | 1.34e+03 | 1.27e+03 | 1.41e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino | 95 | 1.38e+03 | 1.3e+03 | 1.45e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 0 | 735 | 676 | 803 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 10 | 809 | 758 | 868 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 100 | 1.43e+03 | 1.35e+03 | 1.51e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 105 | 1.47e+03 | 1.38e+03 | 1.54e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 110 | 1.5e+03 | 1.4e+03 | 1.58e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 115 | 1.53e+03 | 1.43e+03 | 1.61e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 120 | 1.56e+03 | 1.46e+03 | 1.65e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 125 | 1.59e+03 | 1.49e+03 | 1.68e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 130 | 1.62e+03 | 1.51e+03 | 1.72e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 135 | 1.65e+03 | 1.54e+03 | 1.75e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 140 | 1.68e+03 | 1.56e+03 | 1.79e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 145 | 1.71e+03 | 1.59e+03 | 1.82e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 15 | 846 | 796 | 903 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 150 | 1.74e+03 | 1.62e+03 | 1.86e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 20 | 883 | 834 | 938 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 25 | 919 | 872 | 971 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 30 | 956 | 908 | 1.01e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 35 | 991 | 943 | 1.04e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 40 | 1.03e+03 | 977 | 1.08e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 45 | 1.06e+03 | 1.01e+03 | 1.11e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 5 | 772 | 718 | 836 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 50 | 1.1e+03 | 1.05e+03 | 1.15e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 55 | 1.13e+03 | 1.08e+03 | 1.18e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 60 | 1.17e+03 | 1.11e+03 | 1.22e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 65 | 1.2e+03 | 1.14e+03 | 1.25e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 70 | 1.23e+03 | 1.17e+03 | 1.29e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 75 | 1.27e+03 | 1.2e+03 | 1.33e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 80 | 1.3e+03 | 1.23e+03 | 1.37e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 85 | 1.34e+03 | 1.26e+03 | 1.4e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 90 | 1.37e+03 | 1.29e+03 | 1.44e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, no El Nino | 95 | 1.4e+03 | 1.32e+03 | 1.47e+03 | 400 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |

**Table A-RC4_mechanisms.**  File `tables/RC4_mechanisms.csv`, 27 rows.

| area | contrast | metric | difference | low | high | ci excludes 0 | scale | future basis |
|---|---|---|---|---|---|---|---|---|
| North (Mzimba) | now, El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -49.4 | -64 | -36.2 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -0.0213 | -0.294 | 0.232 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 2.29 | -62.6 | 63.2 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -493 | -541 | -451 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -6.09 | -6.74 | -5.46 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -1.4e+03 | -1.55e+03 | -1.26e+03 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino vs now, El Nino | yield at zero N (intercept, kg/ha) | -466 | -508 | -425 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino vs now, El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -6.08 | -6.74 | -5.43 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino vs now, El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -1.41e+03 | -1.56e+03 | -1.26e+03 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -45.9 | -67.3 | -24.2 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -0.058 | -0.482 | 0.39 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 12.2 | -107 | 136 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -641 | -691 | -586 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -9.29 | -10.1 | -8.48 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -2.15e+03 | -2.35e+03 | -1.96e+03 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino vs now, El Nino | yield at zero N (intercept, kg/ha) | -615 | -663 | -567 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino vs now, El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -9.26 | -10.1 | -8.47 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino vs now, El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -2.16e+03 | -2.36e+03 | -1.96e+03 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -63.8 | -85.2 | -42.6 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -0.148 | -0.509 | 0.226 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -23.2 | -110 | 65.7 | FALSE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -419 | -451 | -389 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -5.06 | -5.59 | -4.51 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -1.15e+03 | -1.28e+03 | -1.05e+03 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino vs now, El Nino | yield at zero N (intercept, kg/ha) | -383 | -414 | -355 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino vs now, El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -4.98 | -5.52 | -4.47 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino vs now, El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -1.14e+03 | -1.26e+03 | -1.02e+03 | TRUE | log | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |

**Table A-RC4_mechanisms_additive.**  File `tables/RC4_mechanisms_additive.csv`, 27 rows.

| area | contrast | metric | difference | low | high | ci excludes 0 | scale | future basis |
|---|---|---|---|---|---|---|---|---|
| North (Mzimba) | now, El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -43 | -66.3 | -22.5 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0.364 | 0.0548 | 0.649 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | now, El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 11.7 | -26.7 | 44.9 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -892 | -1.02e+03 | -772 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 9.44e-16 | -2.94e-14 | 2.62e-14 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, no El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -892 | -1.02e+03 | -772 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino vs now, El Nino | yield at zero N (intercept, kg/ha) | -892 | -1.02e+03 | -772 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino vs now, El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 1.67e-15 | -2.31e-14 | 2.84e-14 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| North (Mzimba) | 2050, El Nino vs now, El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -892 | -1.02e+03 | -772 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -30.4 | -59.3 | -4.03 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0.325 | -0.0272 | 0.672 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | now, El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 18.4 | -22.3 | 59.5 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -890 | -994 | -781 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -8.88e-17 | -4.62e-14 | 4.89e-14 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, no El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -890 | -994 | -781 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino vs now, El Nino | yield at zero N (intercept, kg/ha) | -890 | -994 | -781 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino vs now, El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 1.44e-15 | -4.19e-14 | 4.18e-14 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| Central (Lilongwe) | 2050, El Nino vs now, El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -890 | -994 | -781 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -71.1 | -110 | -34.1 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 0.497 | 0.000271 | 0.957 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | now, El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | 3.48 | -65 | 67.9 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino vs now, no El Nino | yield at zero N (intercept, kg/ha) | -887 | -997 | -787 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino vs now, no El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | -2.99e-16 | -2.27e-14 | 2.49e-14 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, no El Nino vs now, no El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -887 | -997 | -787 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino vs now, El Nino | yield at zero N (intercept, kg/ha) | -887 | -997 | -787 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino vs now, El Nino | AE-N at 60 kg N/ha (slope, kg/kg) | 6.04e-16 | -2.13e-14 | 2.44e-14 | FALSE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |
| South (Zomba-Machinga) | 2050, El Nino vs now, El Nino | maximum yield 0-150 kg N (plateau, kg/ha) | -887 | -997 | -787 | TRUE | additive | PLACEHOLDER: 2050 = current rainfall (CHC-CMIP6 not yet read); year trend extrapolated to 2050 |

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

**Table A-RV10_pfp_curve_fits.**  File `tables/RV10_pfp_curve_fits.csv`, 8 rows.

| group | curve | n | term | estimate | ci low | ci high | r2 log | r2 pfp | rmse log | rmse pfp | aic |
|---|---|---|---|---|---|---|---|---|---|---|---|
| National surveys (IHS) | hyperbola PFP = a/N + b (yield = a + bN) | 11622 | a (yield without N, kg/ha) | 562 | 533 | 590 | 0.152 | 0.105 | 0.88 | 29 | 3e+04 |
| National surveys (IHS) | hyperbola PFP = a/N + b (yield = a + bN) | 11622 | b (grain per extra kg N, kg/kg) | 9.38 | 8.89 | 9.87 | 0.152 | 0.105 | 0.88 | 29 | 3e+04 |
| National surveys (IHS) | power PFP = a N^c | 11622 | a (PFP-N at 1 kg N/ha, kg/kg) | 169 | 154 | 185 | 0.155 | 0.0901 | 0.878 | 29.2 | 3e+04 |
| National surveys (IHS) | power PFP = a N^c | 11622 | c (exponent) | -0.522 | -0.544 | -0.5 | 0.155 | 0.0901 | 0.878 | 29.2 | 3e+04 |
| Crop cuts (EiA 2022) | hyperbola PFP = a/N + b (yield = a + bN) | 127 | a (yield without N, kg/ha) | 2.65e+03 | 2.24e+03 | 3.06e+03 | 0.662 | 0.72 | 0.479 | 30.4 | 179 |
| Crop cuts (EiA 2022) | hyperbola PFP = a/N + b (yield = a + bN) | 127 | b (grain per extra kg N, kg/kg) | 1.4 | -3.49 | 6.28 | 0.662 | 0.72 | 0.479 | 30.4 | 179 |
| Crop cuts (EiA 2022) | power PFP = a N^c | 127 | a (PFP-N at 1 kg N/ha, kg/kg) | 2.01e+03 | 1.25e+03 | 3.23e+03 | 0.666 | 0.722 | 0.476 | 30.3 | 178 |
| Crop cuts (EiA 2022) | power PFP = a N^c | 127 | c (exponent) | -0.922 | -1.04 | -0.807 | 0.666 | 0.722 | 0.476 | 30.3 | 178 |

**Table A-RV10_pfp_curve_lines.**  File `tables/RV10_pfp_curve_lines.csv`, 560 rows.

| N rate | curve | pfp | group |
|---|---|---|---|
| 10 | hyperbola | 65.5 | National surveys (IHS) |
| 11 | hyperbola | 60.4 | National surveys (IHS) |
| 12 | hyperbola | 56.2 | National surveys (IHS) |
| 13 | hyperbola | 52.6 | National surveys (IHS) |
| 14 | hyperbola | 49.5 | National surveys (IHS) |
| 15 | hyperbola | 46.8 | National surveys (IHS) |
| 16 | hyperbola | 44.5 | National surveys (IHS) |
| 17 | hyperbola | 42.4 | National surveys (IHS) |
| 18 | hyperbola | 40.6 | National surveys (IHS) |
| 19 | hyperbola | 38.9 | National surveys (IHS) |
| 20 | hyperbola | 37.5 | National surveys (IHS) |
| 21 | hyperbola | 36.1 | National surveys (IHS) |
| 22 | hyperbola | 34.9 | National surveys (IHS) |
| 23 | hyperbola | 33.8 | National surveys (IHS) |
| 24 | hyperbola | 32.8 | National surveys (IHS) |
| 25 | hyperbola | 31.8 | National surveys (IHS) |
| 26 | hyperbola | 31 | National surveys (IHS) |
| 27 | hyperbola | 30.2 | National surveys (IHS) |
| 28 | hyperbola | 29.4 | National surveys (IHS) |
| 29 | hyperbola | 28.7 | National surveys (IHS) |
| 30 | hyperbola | 28.1 | National surveys (IHS) |
| 31 | hyperbola | 27.5 | National surveys (IHS) |
| 32 | hyperbola | 26.9 | National surveys (IHS) |
| 33 | hyperbola | 26.4 | National surveys (IHS) |
| 34 | hyperbola | 25.9 | National surveys (IHS) |
| 35 | hyperbola | 25.4 | National surveys (IHS) |
| 36 | hyperbola | 25 | National surveys (IHS) |
| 37 | hyperbola | 24.6 | National surveys (IHS) |
| 38 | hyperbola | 24.2 | National surveys (IHS) |
| 39 | hyperbola | 23.8 | National surveys (IHS) |
| 40 | hyperbola | 23.4 | National surveys (IHS) |
| 41 | hyperbola | 23.1 | National surveys (IHS) |
| 42 | hyperbola | 22.8 | National surveys (IHS) |
| 43 | hyperbola | 22.4 | National surveys (IHS) |
| 44 | hyperbola | 22.1 | National surveys (IHS) |
| 45 | hyperbola | 21.9 | National surveys (IHS) |
| 46 | hyperbola | 21.6 | National surveys (IHS) |
| 47 | hyperbola | 21.3 | National surveys (IHS) |
| 48 | hyperbola | 21.1 | National surveys (IHS) |
| 49 | hyperbola | 20.8 | National surveys (IHS) |
| 50 | hyperbola | 20.6 | National surveys (IHS) |
| 51 | hyperbola | 20.4 | National surveys (IHS) |
| 52 | hyperbola | 20.2 | National surveys (IHS) |
| 53 | hyperbola | 20 | National surveys (IHS) |
| 54 | hyperbola | 19.8 | National surveys (IHS) |
| 55 | hyperbola | 19.6 | National surveys (IHS) |
| 56 | hyperbola | 19.4 | National surveys (IHS) |
| 57 | hyperbola | 19.2 | National surveys (IHS) |
| 58 | hyperbola | 19.1 | National surveys (IHS) |
| 59 | hyperbola | 18.9 | National surveys (IHS) |
| 60 | hyperbola | 18.7 | National surveys (IHS) |
| 61 | hyperbola | 18.6 | National surveys (IHS) |
| 62 | hyperbola | 18.4 | National surveys (IHS) |
| 63 | hyperbola | 18.3 | National surveys (IHS) |
| 64 | hyperbola | 18.2 | National surveys (IHS) |
| 65 | hyperbola | 18 | National surveys (IHS) |
| 66 | hyperbola | 17.9 | National surveys (IHS) |
| 67 | hyperbola | 17.8 | National surveys (IHS) |
| 68 | hyperbola | 17.6 | National surveys (IHS) |
| 69 | hyperbola | 17.5 | National surveys (IHS) |
| 70 | hyperbola | 17.4 | National surveys (IHS) |
| 71 | hyperbola | 17.3 | National surveys (IHS) |
| 72 | hyperbola | 17.2 | National surveys (IHS) |
| 73 | hyperbola | 17.1 | National surveys (IHS) |
| 74 | hyperbola | 17 | National surveys (IHS) |
| 75 | hyperbola | 16.9 | National surveys (IHS) |
| 76 | hyperbola | 16.8 | National surveys (IHS) |
| 77 | hyperbola | 16.7 | National surveys (IHS) |
| 78 | hyperbola | 16.6 | National surveys (IHS) |
| 79 | hyperbola | 16.5 | National surveys (IHS) |
| 80 | hyperbola | 16.4 | National surveys (IHS) |
| 81 | hyperbola | 16.3 | National surveys (IHS) |
| 82 | hyperbola | 16.2 | National surveys (IHS) |
| 83 | hyperbola | 16.1 | National surveys (IHS) |
| 84 | hyperbola | 16.1 | National surveys (IHS) |
| 85 | hyperbola | 16 | National surveys (IHS) |
| 86 | hyperbola | 15.9 | National surveys (IHS) |
| 87 | hyperbola | 15.8 | National surveys (IHS) |
| 88 | hyperbola | 15.8 | National surveys (IHS) |
| 89 | hyperbola | 15.7 | National surveys (IHS) |
| 90 | hyperbola | 15.6 | National surveys (IHS) |
| 91 | hyperbola | 15.6 | National surveys (IHS) |
| 92 | hyperbola | 15.5 | National surveys (IHS) |
| 93 | hyperbola | 15.4 | National surveys (IHS) |
| 94 | hyperbola | 15.4 | National surveys (IHS) |
| 95 | hyperbola | 15.3 | National surveys (IHS) |
| 96 | hyperbola | 15.2 | National surveys (IHS) |
| 97 | hyperbola | 15.2 | National surveys (IHS) |
| 98 | hyperbola | 15.1 | National surveys (IHS) |
| 99 | hyperbola | 15.1 | National surveys (IHS) |
| 100 | hyperbola | 15 | National surveys (IHS) |
| 101 | hyperbola | 14.9 | National surveys (IHS) |
| 102 | hyperbola | 14.9 | National surveys (IHS) |
| 103 | hyperbola | 14.8 | National surveys (IHS) |
| 104 | hyperbola | 14.8 | National surveys (IHS) |
| 105 | hyperbola | 14.7 | National surveys (IHS) |
| 106 | hyperbola | 14.7 | National surveys (IHS) |
| 107 | hyperbola | 14.6 | National surveys (IHS) |
| 108 | hyperbola | 14.6 | National surveys (IHS) |
| 109 | hyperbola | 14.5 | National surveys (IHS) |
| 110 | hyperbola | 14.5 | National surveys (IHS) |
| 111 | hyperbola | 14.4 | National surveys (IHS) |
| 112 | hyperbola | 14.4 | National surveys (IHS) |
| 113 | hyperbola | 14.4 | National surveys (IHS) |
| 114 | hyperbola | 14.3 | National surveys (IHS) |
| 115 | hyperbola | 14.3 | National surveys (IHS) |
| 116 | hyperbola | 14.2 | National surveys (IHS) |
| 117 | hyperbola | 14.2 | National surveys (IHS) |
| 118 | hyperbola | 14.1 | National surveys (IHS) |
| 119 | hyperbola | 14.1 | National surveys (IHS) |
| 120 | hyperbola | 14.1 | National surveys (IHS) |
| 121 | hyperbola | 14 | National surveys (IHS) |
| 122 | hyperbola | 14 | National surveys (IHS) |
| 123 | hyperbola | 13.9 | National surveys (IHS) |
| 124 | hyperbola | 13.9 | National surveys (IHS) |
| 125 | hyperbola | 13.9 | National surveys (IHS) |
| 126 | hyperbola | 13.8 | National surveys (IHS) |
| 127 | hyperbola | 13.8 | National surveys (IHS) |
| 128 | hyperbola | 13.8 | National surveys (IHS) |
| 129 | hyperbola | 13.7 | National surveys (IHS) |
| 130 | hyperbola | 13.7 | National surveys (IHS) |
| 131 | hyperbola | 13.7 | National surveys (IHS) |
| 132 | hyperbola | 13.6 | National surveys (IHS) |
| 133 | hyperbola | 13.6 | National surveys (IHS) |
| 134 | hyperbola | 13.6 | National surveys (IHS) |
| 135 | hyperbola | 13.5 | National surveys (IHS) |
| 136 | hyperbola | 13.5 | National surveys (IHS) |
| 137 | hyperbola | 13.5 | National surveys (IHS) |
| 138 | hyperbola | 13.5 | National surveys (IHS) |
| 139 | hyperbola | 13.4 | National surveys (IHS) |
| 140 | hyperbola | 13.4 | National surveys (IHS) |
| 141 | hyperbola | 13.4 | National surveys (IHS) |
| 142 | hyperbola | 13.3 | National surveys (IHS) |
| 143 | hyperbola | 13.3 | National surveys (IHS) |
| 144 | hyperbola | 13.3 | National surveys (IHS) |
| 145 | hyperbola | 13.3 | National surveys (IHS) |
| 146 | hyperbola | 13.2 | National surveys (IHS) |
| 147 | hyperbola | 13.2 | National surveys (IHS) |
| 148 | hyperbola | 13.2 | National surveys (IHS) |
| 149 | hyperbola | 13.2 | National surveys (IHS) |
| 10 | power | 50.8 | National surveys (IHS) |
| 11 | power | 48.3 | National surveys (IHS) |
| 12 | power | 46.2 | National surveys (IHS) |
| 13 | power | 44.3 | National surveys (IHS) |
| 14 | power | 42.6 | National surveys (IHS) |
| 15 | power | 41.1 | National surveys (IHS) |
| 16 | power | 39.7 | National surveys (IHS) |
| 17 | power | 38.5 | National surveys (IHS) |
| 18 | power | 37.3 | National surveys (IHS) |
| 19 | power | 36.3 | National surveys (IHS) |
| 20 | power | 35.4 | National surveys (IHS) |
| 21 | power | 34.5 | National surveys (IHS) |
| 22 | power | 33.6 | National surveys (IHS) |
| 23 | power | 32.9 | National surveys (IHS) |
| 24 | power | 32.1 | National surveys (IHS) |
| 25 | power | 31.5 | National surveys (IHS) |
| 26 | power | 30.8 | National surveys (IHS) |
| 27 | power | 30.2 | National surveys (IHS) |
| 28 | power | 29.7 | National surveys (IHS) |
| 29 | power | 29.1 | National surveys (IHS) |
| 30 | power | 28.6 | National surveys (IHS) |
| 31 | power | 28.1 | National surveys (IHS) |
| 32 | power | 27.7 | National surveys (IHS) |
| 33 | power | 27.2 | National surveys (IHS) |
| 34 | power | 26.8 | National surveys (IHS) |
| 35 | power | 26.4 | National surveys (IHS) |
| 36 | power | 26 | National surveys (IHS) |
| 37 | power | 25.6 | National surveys (IHS) |
| 38 | power | 25.3 | National surveys (IHS) |
| 39 | power | 24.9 | National surveys (IHS) |
| 40 | power | 24.6 | National surveys (IHS) |
| 41 | power | 24.3 | National surveys (IHS) |
| 42 | power | 24 | National surveys (IHS) |
| 43 | power | 23.7 | National surveys (IHS) |
| 44 | power | 23.4 | National surveys (IHS) |
| 45 | power | 23.2 | National surveys (IHS) |
| 46 | power | 22.9 | National surveys (IHS) |
| 47 | power | 22.6 | National surveys (IHS) |
| 48 | power | 22.4 | National surveys (IHS) |
| 49 | power | 22.1 | National surveys (IHS) |
| 50 | power | 21.9 | National surveys (IHS) |
| 51 | power | 21.7 | National surveys (IHS) |
| 52 | power | 21.5 | National surveys (IHS) |
| 53 | power | 21.3 | National surveys (IHS) |
| 54 | power | 21.1 | National surveys (IHS) |
| 55 | power | 20.8 | National surveys (IHS) |
| 56 | power | 20.7 | National surveys (IHS) |
| 57 | power | 20.5 | National surveys (IHS) |
| 58 | power | 20.3 | National surveys (IHS) |
| 59 | power | 20.1 | National surveys (IHS) |
| 60 | power | 19.9 | National surveys (IHS) |
| 61 | power | 19.8 | National surveys (IHS) |
| 62 | power | 19.6 | National surveys (IHS) |
| 63 | power | 19.4 | National surveys (IHS) |
| 64 | power | 19.3 | National surveys (IHS) |
| 65 | power | 19.1 | National surveys (IHS) |
| 66 | power | 19 | National surveys (IHS) |
| 67 | power | 18.8 | National surveys (IHS) |
| 68 | power | 18.7 | National surveys (IHS) |
| 69 | power | 18.5 | National surveys (IHS) |
| 70 | power | 18.4 | National surveys (IHS) |
| 71 | power | 18.2 | National surveys (IHS) |
| 72 | power | 18.1 | National surveys (IHS) |
| 73 | power | 18 | National surveys (IHS) |
| 74 | power | 17.9 | National surveys (IHS) |
| 75 | power | 17.7 | National surveys (IHS) |
| 76 | power | 17.6 | National surveys (IHS) |
| 77 | power | 17.5 | National surveys (IHS) |
| 78 | power | 17.4 | National surveys (IHS) |
| 79 | power | 17.3 | National surveys (IHS) |
| 80 | power | 17.1 | National surveys (IHS) |
| 81 | power | 17 | National surveys (IHS) |
| 82 | power | 16.9 | National surveys (IHS) |
| 83 | power | 16.8 | National surveys (IHS) |
| 84 | power | 16.7 | National surveys (IHS) |
| 85 | power | 16.6 | National surveys (IHS) |
| 86 | power | 16.5 | National surveys (IHS) |
| 87 | power | 16.4 | National surveys (IHS) |
| 88 | power | 16.3 | National surveys (IHS) |
| 89 | power | 16.2 | National surveys (IHS) |
| 90 | power | 16.1 | National surveys (IHS) |
| 91 | power | 16 | National surveys (IHS) |
| 92 | power | 15.9 | National surveys (IHS) |
| 93 | power | 15.8 | National surveys (IHS) |
| 94 | power | 15.8 | National surveys (IHS) |
| 95 | power | 15.7 | National surveys (IHS) |
| 96 | power | 15.6 | National surveys (IHS) |
| 97 | power | 15.5 | National surveys (IHS) |
| 98 | power | 15.4 | National surveys (IHS) |
| 99 | power | 15.3 | National surveys (IHS) |
| 100 | power | 15.3 | National surveys (IHS) |
| 101 | power | 15.2 | National surveys (IHS) |
| 102 | power | 15.1 | National surveys (IHS) |
| 103 | power | 15 | National surveys (IHS) |
| 104 | power | 15 | National surveys (IHS) |
| 105 | power | 14.9 | National surveys (IHS) |
| 106 | power | 14.8 | National surveys (IHS) |
| 107 | power | 14.7 | National surveys (IHS) |
| 108 | power | 14.7 | National surveys (IHS) |
| 109 | power | 14.6 | National surveys (IHS) |
| 110 | power | 14.5 | National surveys (IHS) |
| 111 | power | 14.5 | National surveys (IHS) |
| 112 | power | 14.4 | National surveys (IHS) |
| 113 | power | 14.3 | National surveys (IHS) |
| 114 | power | 14.3 | National surveys (IHS) |
| 115 | power | 14.2 | National surveys (IHS) |
| 116 | power | 14.1 | National surveys (IHS) |
| 117 | power | 14.1 | National surveys (IHS) |
| 118 | power | 14 | National surveys (IHS) |
| 119 | power | 13.9 | National surveys (IHS) |
| 120 | power | 13.9 | National surveys (IHS) |
| 121 | power | 13.8 | National surveys (IHS) |
| 122 | power | 13.8 | National surveys (IHS) |
| 123 | power | 13.7 | National surveys (IHS) |
| 124 | power | 13.6 | National surveys (IHS) |
| 125 | power | 13.6 | National surveys (IHS) |
| 126 | power | 13.5 | National surveys (IHS) |
| 127 | power | 13.5 | National surveys (IHS) |
| 128 | power | 13.4 | National surveys (IHS) |
| 129 | power | 13.4 | National surveys (IHS) |
| 130 | power | 13.3 | National surveys (IHS) |
| 131 | power | 13.3 | National surveys (IHS) |
| 132 | power | 13.2 | National surveys (IHS) |
| 133 | power | 13.1 | National surveys (IHS) |
| 134 | power | 13.1 | National surveys (IHS) |
| 135 | power | 13 | National surveys (IHS) |
| 136 | power | 13 | National surveys (IHS) |
| 137 | power | 12.9 | National surveys (IHS) |
| 138 | power | 12.9 | National surveys (IHS) |
| 139 | power | 12.9 | National surveys (IHS) |
| 140 | power | 12.8 | National surveys (IHS) |
| 141 | power | 12.8 | National surveys (IHS) |
| 142 | power | 12.7 | National surveys (IHS) |
| 143 | power | 12.7 | National surveys (IHS) |
| 144 | power | 12.6 | National surveys (IHS) |
| 145 | power | 12.6 | National surveys (IHS) |
| 146 | power | 12.5 | National surveys (IHS) |
| 147 | power | 12.5 | National surveys (IHS) |
| 148 | power | 12.4 | National surveys (IHS) |
| 149 | power | 12.4 | National surveys (IHS) |
| 10 | hyperbola | 266 | Crop cuts (EiA 2022) |
| 11 | hyperbola | 242 | Crop cuts (EiA 2022) |
| 12 | hyperbola | 222 | Crop cuts (EiA 2022) |
| 13 | hyperbola | 205 | Crop cuts (EiA 2022) |
| 14 | hyperbola | 190 | Crop cuts (EiA 2022) |
| 15 | hyperbola | 178 | Crop cuts (EiA 2022) |
| 16 | hyperbola | 167 | Crop cuts (EiA 2022) |
| 17 | hyperbola | 157 | Crop cuts (EiA 2022) |
| 18 | hyperbola | 148 | Crop cuts (EiA 2022) |
| 19 | hyperbola | 141 | Crop cuts (EiA 2022) |
| 20 | hyperbola | 134 | Crop cuts (EiA 2022) |
| 21 | hyperbola | 127 | Crop cuts (EiA 2022) |
| 22 | hyperbola | 122 | Crop cuts (EiA 2022) |
| 23 | hyperbola | 116 | Crop cuts (EiA 2022) |
| 24 | hyperbola | 112 | Crop cuts (EiA 2022) |
| 25 | hyperbola | 107 | Crop cuts (EiA 2022) |
| 26 | hyperbola | 103 | Crop cuts (EiA 2022) |
| 27 | hyperbola | 99.4 | Crop cuts (EiA 2022) |
| 28 | hyperbola | 95.9 | Crop cuts (EiA 2022) |
| 29 | hyperbola | 92.7 | Crop cuts (EiA 2022) |
| 30 | hyperbola | 89.7 | Crop cuts (EiA 2022) |
| 31 | hyperbola | 86.8 | Crop cuts (EiA 2022) |
| 32 | hyperbola | 84.1 | Crop cuts (EiA 2022) |
| 33 | hyperbola | 81.6 | Crop cuts (EiA 2022) |
| 34 | hyperbola | 79.3 | Crop cuts (EiA 2022) |
| 35 | hyperbola | 77.1 | Crop cuts (EiA 2022) |
| 36 | hyperbola | 75 | Crop cuts (EiA 2022) |
| 37 | hyperbola | 73 | Crop cuts (EiA 2022) |
| 38 | hyperbola | 71.1 | Crop cuts (EiA 2022) |
| 39 | hyperbola | 69.3 | Crop cuts (EiA 2022) |
| 40 | hyperbola | 67.6 | Crop cuts (EiA 2022) |
| 41 | hyperbola | 66 | Crop cuts (EiA 2022) |
| 42 | hyperbola | 64.5 | Crop cuts (EiA 2022) |
| 43 | hyperbola | 63 | Crop cuts (EiA 2022) |
| 44 | hyperbola | 61.6 | Crop cuts (EiA 2022) |
| 45 | hyperbola | 60.3 | Crop cuts (EiA 2022) |
| 46 | hyperbola | 59 | Crop cuts (EiA 2022) |
| 47 | hyperbola | 57.8 | Crop cuts (EiA 2022) |
| 48 | hyperbola | 56.6 | Crop cuts (EiA 2022) |
| 49 | hyperbola | 55.5 | Crop cuts (EiA 2022) |
| 50 | hyperbola | 54.4 | Crop cuts (EiA 2022) |
| 51 | hyperbola | 53.3 | Crop cuts (EiA 2022) |
| 52 | hyperbola | 52.3 | Crop cuts (EiA 2022) |
| 53 | hyperbola | 51.4 | Crop cuts (EiA 2022) |
| 54 | hyperbola | 50.5 | Crop cuts (EiA 2022) |
| 55 | hyperbola | 49.6 | Crop cuts (EiA 2022) |
| 56 | hyperbola | 48.7 | Crop cuts (EiA 2022) |
| 57 | hyperbola | 47.9 | Crop cuts (EiA 2022) |
| 58 | hyperbola | 47.1 | Crop cuts (EiA 2022) |
| 59 | hyperbola | 46.3 | Crop cuts (EiA 2022) |
| 60 | hyperbola | 45.6 | Crop cuts (EiA 2022) |
| 61 | hyperbola | 44.8 | Crop cuts (EiA 2022) |
| 62 | hyperbola | 44.1 | Crop cuts (EiA 2022) |
| 63 | hyperbola | 43.5 | Crop cuts (EiA 2022) |
| 64 | hyperbola | 42.8 | Crop cuts (EiA 2022) |
| 65 | hyperbola | 42.2 | Crop cuts (EiA 2022) |
| 66 | hyperbola | 41.5 | Crop cuts (EiA 2022) |
| 67 | hyperbola | 40.9 | Crop cuts (EiA 2022) |
| 68 | hyperbola | 40.4 | Crop cuts (EiA 2022) |
| 69 | hyperbola | 39.8 | Crop cuts (EiA 2022) |
| 70 | hyperbola | 39.2 | Crop cuts (EiA 2022) |
| 71 | hyperbola | 38.7 | Crop cuts (EiA 2022) |
| 72 | hyperbola | 38.2 | Crop cuts (EiA 2022) |
| 73 | hyperbola | 37.7 | Crop cuts (EiA 2022) |
| 74 | hyperbola | 37.2 | Crop cuts (EiA 2022) |
| 75 | hyperbola | 36.7 | Crop cuts (EiA 2022) |
| 76 | hyperbola | 36.3 | Crop cuts (EiA 2022) |
| 77 | hyperbola | 35.8 | Crop cuts (EiA 2022) |
| 78 | hyperbola | 35.4 | Crop cuts (EiA 2022) |
| 79 | hyperbola | 34.9 | Crop cuts (EiA 2022) |
| 80 | hyperbola | 34.5 | Crop cuts (EiA 2022) |
| 81 | hyperbola | 34.1 | Crop cuts (EiA 2022) |
| 82 | hyperbola | 33.7 | Crop cuts (EiA 2022) |
| 83 | hyperbola | 33.3 | Crop cuts (EiA 2022) |
| 84 | hyperbola | 32.9 | Crop cuts (EiA 2022) |
| 85 | hyperbola | 32.6 | Crop cuts (EiA 2022) |
| 86 | hyperbola | 32.2 | Crop cuts (EiA 2022) |
| 87 | hyperbola | 31.9 | Crop cuts (EiA 2022) |
| 88 | hyperbola | 31.5 | Crop cuts (EiA 2022) |
| 89 | hyperbola | 31.2 | Crop cuts (EiA 2022) |
| 90 | hyperbola | 30.8 | Crop cuts (EiA 2022) |
| 91 | hyperbola | 30.5 | Crop cuts (EiA 2022) |
| 92 | hyperbola | 30.2 | Crop cuts (EiA 2022) |
| 93 | hyperbola | 29.9 | Crop cuts (EiA 2022) |
| 94 | hyperbola | 29.6 | Crop cuts (EiA 2022) |
| 95 | hyperbola | 29.3 | Crop cuts (EiA 2022) |
| 96 | hyperbola | 29 | Crop cuts (EiA 2022) |
| 97 | hyperbola | 28.7 | Crop cuts (EiA 2022) |
| 98 | hyperbola | 28.4 | Crop cuts (EiA 2022) |
| 99 | hyperbola | 28.2 | Crop cuts (EiA 2022) |
| 100 | hyperbola | 27.9 | Crop cuts (EiA 2022) |
| 101 | hyperbola | 27.6 | Crop cuts (EiA 2022) |
| 102 | hyperbola | 27.4 | Crop cuts (EiA 2022) |
| 103 | hyperbola | 27.1 | Crop cuts (EiA 2022) |
| 104 | hyperbola | 26.9 | Crop cuts (EiA 2022) |
| 105 | hyperbola | 26.6 | Crop cuts (EiA 2022) |
| 106 | hyperbola | 26.4 | Crop cuts (EiA 2022) |
| 107 | hyperbola | 26.2 | Crop cuts (EiA 2022) |
| 108 | hyperbola | 25.9 | Crop cuts (EiA 2022) |
| 109 | hyperbola | 25.7 | Crop cuts (EiA 2022) |
| 110 | hyperbola | 25.5 | Crop cuts (EiA 2022) |
| 111 | hyperbola | 25.3 | Crop cuts (EiA 2022) |
| 112 | hyperbola | 25.1 | Crop cuts (EiA 2022) |
| 113 | hyperbola | 24.8 | Crop cuts (EiA 2022) |
| 114 | hyperbola | 24.6 | Crop cuts (EiA 2022) |
| 115 | hyperbola | 24.4 | Crop cuts (EiA 2022) |
| 116 | hyperbola | 24.2 | Crop cuts (EiA 2022) |
| 117 | hyperbola | 24 | Crop cuts (EiA 2022) |
| 118 | hyperbola | 23.9 | Crop cuts (EiA 2022) |
| 119 | hyperbola | 23.7 | Crop cuts (EiA 2022) |
| 120 | hyperbola | 23.5 | Crop cuts (EiA 2022) |
| 121 | hyperbola | 23.3 | Crop cuts (EiA 2022) |
| 122 | hyperbola | 23.1 | Crop cuts (EiA 2022) |
| 123 | hyperbola | 22.9 | Crop cuts (EiA 2022) |
| 124 | hyperbola | 22.8 | Crop cuts (EiA 2022) |
| 125 | hyperbola | 22.6 | Crop cuts (EiA 2022) |
| 126 | hyperbola | 22.4 | Crop cuts (EiA 2022) |
| 127 | hyperbola | 22.3 | Crop cuts (EiA 2022) |
| 128 | hyperbola | 22.1 | Crop cuts (EiA 2022) |
| 129 | hyperbola | 21.9 | Crop cuts (EiA 2022) |

(first 400 of 560 rows shown; full table in the csv)

**Table A-RV11_shape_choice.**  File `tables/RV11_shape_choice.csv`, 3 rows.

| shape | k | logLik | df | AIC | converged | dAIC |
|---|---|---|---|---|---|---|
| exponential | 100 | -2.16e+04 | 16 | 4.33e+04 | TRUE | 0 |
| quadratic | NA | -2.16e+04 | 16 | 4.33e+04 | TRUE | 34.6 |
| linear-plateau | 110 | -2.17e+04 | 16 | 4.34e+04 | TRUE | 81.7 |

**Table A-RV11_shape_curves.**  File `tables/RV11_shape_curves.csv`, 558 rows.

| shape | k | area | scenario | N | yield | low | high |
|---|---|---|---|---|---|---|---|
| exponential | 100 | North (Mzimba) | now, El Nino | 0 | 802 | 748 | 867 |
| exponential | 100 | North (Mzimba) | now, El Nino | 10 | 915 | 862 | 975 |
| exponential | 100 | North (Mzimba) | now, El Nino | 100 | 1.96e+03 | 1.85e+03 | 2.08e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 105 | 2.01e+03 | 1.89e+03 | 2.14e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 110 | 2.06e+03 | 1.94e+03 | 2.2e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 115 | 2.11e+03 | 1.98e+03 | 2.25e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 120 | 2.16e+03 | 2.02e+03 | 2.31e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 125 | 2.2e+03 | 2.06e+03 | 2.36e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 130 | 2.25e+03 | 2.1e+03 | 2.41e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 135 | 2.29e+03 | 2.14e+03 | 2.46e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 140 | 2.34e+03 | 2.17e+03 | 2.51e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 145 | 2.38e+03 | 2.21e+03 | 2.56e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 15 | 973 | 919 | 1.03e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 150 | 2.42e+03 | 2.24e+03 | 2.61e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 20 | 1.03e+03 | 976 | 1.09e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 25 | 1.09e+03 | 1.03e+03 | 1.15e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 30 | 1.15e+03 | 1.09e+03 | 1.21e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 35 | 1.21e+03 | 1.15e+03 | 1.27e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 40 | 1.27e+03 | 1.21e+03 | 1.33e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 45 | 1.33e+03 | 1.27e+03 | 1.39e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 5 | 858 | 805 | 921 |
| exponential | 100 | North (Mzimba) | now, El Nino | 50 | 1.39e+03 | 1.33e+03 | 1.46e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 55 | 1.45e+03 | 1.38e+03 | 1.52e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 60 | 1.51e+03 | 1.44e+03 | 1.58e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 65 | 1.57e+03 | 1.49e+03 | 1.65e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 70 | 1.63e+03 | 1.55e+03 | 1.71e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 75 | 1.69e+03 | 1.6e+03 | 1.78e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 80 | 1.74e+03 | 1.65e+03 | 1.84e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 85 | 1.8e+03 | 1.7e+03 | 1.9e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 90 | 1.85e+03 | 1.75e+03 | 1.96e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | 95 | 1.91e+03 | 1.8e+03 | 2.02e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 0 | 858 | 796 | 921 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 10 | 970 | 911 | 1.03e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 100 | 1.98e+03 | 1.86e+03 | 2.1e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 105 | 2.03e+03 | 1.9e+03 | 2.16e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 110 | 2.08e+03 | 1.95e+03 | 2.22e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 115 | 2.12e+03 | 1.99e+03 | 2.27e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 120 | 2.17e+03 | 2.03e+03 | 2.32e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 125 | 2.21e+03 | 2.06e+03 | 2.37e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 130 | 2.25e+03 | 2.1e+03 | 2.42e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 135 | 2.3e+03 | 2.14e+03 | 2.46e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 140 | 2.34e+03 | 2.17e+03 | 2.51e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 145 | 2.37e+03 | 2.2e+03 | 2.56e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 15 | 1.03e+03 | 969 | 1.09e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 150 | 2.41e+03 | 2.24e+03 | 2.6e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 20 | 1.08e+03 | 1.03e+03 | 1.14e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 25 | 1.14e+03 | 1.09e+03 | 1.2e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 30 | 1.2e+03 | 1.14e+03 | 1.26e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 35 | 1.26e+03 | 1.2e+03 | 1.32e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 40 | 1.32e+03 | 1.26e+03 | 1.38e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 45 | 1.38e+03 | 1.31e+03 | 1.44e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 5 | 913 | 854 | 975 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 50 | 1.43e+03 | 1.37e+03 | 1.51e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 55 | 1.49e+03 | 1.42e+03 | 1.57e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 60 | 1.55e+03 | 1.47e+03 | 1.63e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 65 | 1.61e+03 | 1.53e+03 | 1.69e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 70 | 1.66e+03 | 1.58e+03 | 1.75e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 75 | 1.72e+03 | 1.63e+03 | 1.81e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 80 | 1.77e+03 | 1.68e+03 | 1.87e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 85 | 1.82e+03 | 1.73e+03 | 1.93e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 90 | 1.88e+03 | 1.78e+03 | 1.99e+03 |
| exponential | 100 | North (Mzimba) | now, no El Nino | 95 | 1.93e+03 | 1.82e+03 | 2.05e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 0 | 1.08e+03 | 1.02e+03 | 1.12e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 10 | 1.25e+03 | 1.2e+03 | 1.3e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 100 | 2.96e+03 | 2.84e+03 | 3.08e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 105 | 3.04e+03 | 2.92e+03 | 3.17e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 110 | 3.13e+03 | 3e+03 | 3.26e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 115 | 3.21e+03 | 3.07e+03 | 3.35e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 120 | 3.29e+03 | 3.14e+03 | 3.44e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 125 | 3.37e+03 | 3.21e+03 | 3.52e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 130 | 3.45e+03 | 3.28e+03 | 3.61e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 135 | 3.52e+03 | 3.34e+03 | 3.69e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 140 | 3.59e+03 | 3.41e+03 | 3.77e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 145 | 3.66e+03 | 3.47e+03 | 3.85e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 15 | 1.34e+03 | 1.29e+03 | 1.39e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 150 | 3.73e+03 | 3.53e+03 | 3.92e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 20 | 1.44e+03 | 1.38e+03 | 1.48e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 25 | 1.53e+03 | 1.48e+03 | 1.58e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 30 | 1.63e+03 | 1.58e+03 | 1.68e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 35 | 1.72e+03 | 1.67e+03 | 1.78e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 40 | 1.82e+03 | 1.76e+03 | 1.87e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 45 | 1.92e+03 | 1.86e+03 | 1.97e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 5 | 1.16e+03 | 1.11e+03 | 1.21e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 50 | 2.02e+03 | 1.95e+03 | 2.07e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 55 | 2.12e+03 | 2.05e+03 | 2.17e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 60 | 2.21e+03 | 2.14e+03 | 2.28e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 65 | 2.31e+03 | 2.24e+03 | 2.38e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 70 | 2.41e+03 | 2.33e+03 | 2.48e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 75 | 2.5e+03 | 2.41e+03 | 2.58e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 80 | 2.6e+03 | 2.5e+03 | 2.68e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 85 | 2.69e+03 | 2.59e+03 | 2.78e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 90 | 2.78e+03 | 2.68e+03 | 2.88e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | 95 | 2.87e+03 | 2.76e+03 | 2.98e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 0 | 1.13e+03 | 1.07e+03 | 1.18e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 10 | 1.3e+03 | 1.25e+03 | 1.35e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 100 | 2.96e+03 | 2.84e+03 | 3.09e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 105 | 3.05e+03 | 2.92e+03 | 3.19e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 110 | 3.13e+03 | 2.99e+03 | 3.28e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 115 | 3.21e+03 | 3.07e+03 | 3.36e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 120 | 3.28e+03 | 3.14e+03 | 3.45e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 125 | 3.36e+03 | 3.21e+03 | 3.53e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 130 | 3.43e+03 | 3.27e+03 | 3.61e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 135 | 3.5e+03 | 3.34e+03 | 3.69e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 140 | 3.57e+03 | 3.4e+03 | 3.77e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 145 | 3.64e+03 | 3.46e+03 | 3.84e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 15 | 1.39e+03 | 1.34e+03 | 1.44e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 150 | 3.7e+03 | 3.52e+03 | 3.91e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 20 | 1.48e+03 | 1.43e+03 | 1.54e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 25 | 1.58e+03 | 1.53e+03 | 1.63e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 30 | 1.67e+03 | 1.62e+03 | 1.73e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 35 | 1.77e+03 | 1.71e+03 | 1.82e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 40 | 1.86e+03 | 1.81e+03 | 1.92e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 45 | 1.96e+03 | 1.9e+03 | 2.01e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 5 | 1.21e+03 | 1.16e+03 | 1.27e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 50 | 2.05e+03 | 1.99e+03 | 2.11e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 55 | 2.15e+03 | 2.08e+03 | 2.21e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 60 | 2.25e+03 | 2.17e+03 | 2.31e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 65 | 2.34e+03 | 2.26e+03 | 2.41e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 70 | 2.43e+03 | 2.35e+03 | 2.51e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 75 | 2.52e+03 | 2.44e+03 | 2.61e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 80 | 2.62e+03 | 2.53e+03 | 2.71e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 85 | 2.71e+03 | 2.61e+03 | 2.81e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 90 | 2.79e+03 | 2.69e+03 | 2.9e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | 95 | 2.88e+03 | 2.77e+03 | 3e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 0 | 682 | 647 | 724 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 10 | 773 | 738 | 814 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 100 | 1.58e+03 | 1.48e+03 | 1.67e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 105 | 1.61e+03 | 1.51e+03 | 1.72e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 110 | 1.65e+03 | 1.54e+03 | 1.76e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 115 | 1.69e+03 | 1.57e+03 | 1.8e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 120 | 1.72e+03 | 1.6e+03 | 1.84e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 125 | 1.76e+03 | 1.63e+03 | 1.88e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 130 | 1.79e+03 | 1.65e+03 | 1.92e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 135 | 1.82e+03 | 1.68e+03 | 1.96e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 140 | 1.85e+03 | 1.71e+03 | 2e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 145 | 1.88e+03 | 1.73e+03 | 2.03e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 15 | 819 | 786 | 859 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 150 | 1.91e+03 | 1.76e+03 | 2.07e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 20 | 866 | 833 | 905 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 25 | 913 | 880 | 954 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 30 | 960 | 925 | 1e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 35 | 1.01e+03 | 969 | 1.05e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 40 | 1.05e+03 | 1.01e+03 | 1.1e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 45 | 1.1e+03 | 1.05e+03 | 1.15e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 5 | 727 | 692 | 769 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 50 | 1.15e+03 | 1.1e+03 | 1.2e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 55 | 1.19e+03 | 1.14e+03 | 1.25e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 60 | 1.24e+03 | 1.18e+03 | 1.3e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 65 | 1.28e+03 | 1.22e+03 | 1.35e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 70 | 1.33e+03 | 1.26e+03 | 1.39e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 75 | 1.37e+03 | 1.3e+03 | 1.44e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 80 | 1.41e+03 | 1.33e+03 | 1.49e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 85 | 1.46e+03 | 1.37e+03 | 1.54e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 90 | 1.5e+03 | 1.41e+03 | 1.58e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | 95 | 1.54e+03 | 1.44e+03 | 1.63e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 0 | 751 | 711 | 796 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 10 | 841 | 802 | 883 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 100 | 1.61e+03 | 1.51e+03 | 1.71e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 105 | 1.64e+03 | 1.54e+03 | 1.75e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 110 | 1.68e+03 | 1.57e+03 | 1.79e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 115 | 1.71e+03 | 1.6e+03 | 1.83e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 120 | 1.75e+03 | 1.63e+03 | 1.86e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 125 | 1.78e+03 | 1.65e+03 | 1.9e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 130 | 1.81e+03 | 1.68e+03 | 1.93e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 135 | 1.84e+03 | 1.7e+03 | 1.97e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 140 | 1.87e+03 | 1.72e+03 | 2e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 145 | 1.89e+03 | 1.75e+03 | 2.03e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 15 | 887 | 847 | 928 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 150 | 1.92e+03 | 1.77e+03 | 2.06e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 20 | 933 | 893 | 975 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 25 | 979 | 937 | 1.02e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 30 | 1.02e+03 | 981 | 1.07e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 35 | 1.07e+03 | 1.03e+03 | 1.11e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 40 | 1.12e+03 | 1.07e+03 | 1.16e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 45 | 1.16e+03 | 1.11e+03 | 1.21e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 5 | 796 | 756 | 839 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 50 | 1.21e+03 | 1.15e+03 | 1.26e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 55 | 1.25e+03 | 1.19e+03 | 1.3e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 60 | 1.29e+03 | 1.23e+03 | 1.35e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 65 | 1.33e+03 | 1.27e+03 | 1.4e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 70 | 1.38e+03 | 1.31e+03 | 1.44e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 75 | 1.42e+03 | 1.34e+03 | 1.49e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 80 | 1.46e+03 | 1.38e+03 | 1.53e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 85 | 1.5e+03 | 1.41e+03 | 1.58e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 90 | 1.54e+03 | 1.44e+03 | 1.62e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | 95 | 1.57e+03 | 1.48e+03 | 1.67e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 0 | 832 | 781 | 884 |
| quadratic | NA | North (Mzimba) | now, El Nino | 10 | 928 | 875 | 980 |
| quadratic | NA | North (Mzimba) | now, El Nino | 100 | 1.97e+03 | 1.88e+03 | 2.07e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 105 | 2.03e+03 | 1.93e+03 | 2.14e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 110 | 2.09e+03 | 1.98e+03 | 2.2e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 115 | 2.15e+03 | 2.03e+03 | 2.27e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 120 | 2.2e+03 | 2.08e+03 | 2.34e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 125 | 2.26e+03 | 2.13e+03 | 2.4e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 130 | 2.31e+03 | 2.17e+03 | 2.46e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 135 | 2.37e+03 | 2.22e+03 | 2.52e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 140 | 2.42e+03 | 2.26e+03 | 2.59e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 145 | 2.46e+03 | 2.3e+03 | 2.65e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 15 | 978 | 925 | 1.03e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 150 | 2.51e+03 | 2.33e+03 | 2.71e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 20 | 1.03e+03 | 977 | 1.08e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 25 | 1.08e+03 | 1.03e+03 | 1.13e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 30 | 1.14e+03 | 1.08e+03 | 1.19e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 35 | 1.19e+03 | 1.14e+03 | 1.25e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 40 | 1.25e+03 | 1.19e+03 | 1.3e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 45 | 1.31e+03 | 1.25e+03 | 1.36e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 5 | 879 | 828 | 931 |
| quadratic | NA | North (Mzimba) | now, El Nino | 50 | 1.36e+03 | 1.31e+03 | 1.42e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 55 | 1.42e+03 | 1.36e+03 | 1.48e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 60 | 1.48e+03 | 1.42e+03 | 1.55e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 65 | 1.54e+03 | 1.48e+03 | 1.61e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 70 | 1.6e+03 | 1.54e+03 | 1.67e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 75 | 1.67e+03 | 1.59e+03 | 1.74e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 80 | 1.73e+03 | 1.65e+03 | 1.8e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 85 | 1.79e+03 | 1.71e+03 | 1.87e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 90 | 1.85e+03 | 1.76e+03 | 1.93e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | 95 | 1.91e+03 | 1.82e+03 | 2e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 0 | 881 | 823 | 940 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 10 | 979 | 921 | 1.04e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 100 | 2.01e+03 | 1.91e+03 | 2.1e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 105 | 2.06e+03 | 1.96e+03 | 2.17e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 110 | 2.12e+03 | 2.01e+03 | 2.24e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 115 | 2.17e+03 | 2.06e+03 | 2.31e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 120 | 2.23e+03 | 2.1e+03 | 2.37e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 125 | 2.28e+03 | 2.14e+03 | 2.43e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 130 | 2.33e+03 | 2.19e+03 | 2.49e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 135 | 2.38e+03 | 2.22e+03 | 2.55e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 140 | 2.42e+03 | 2.26e+03 | 2.6e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 145 | 2.47e+03 | 2.3e+03 | 2.66e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 15 | 1.03e+03 | 972 | 1.09e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 150 | 2.51e+03 | 2.33e+03 | 2.71e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 20 | 1.08e+03 | 1.02e+03 | 1.14e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 25 | 1.13e+03 | 1.08e+03 | 1.19e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 30 | 1.19e+03 | 1.13e+03 | 1.25e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 35 | 1.24e+03 | 1.19e+03 | 1.3e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 40 | 1.3e+03 | 1.24e+03 | 1.36e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 45 | 1.36e+03 | 1.3e+03 | 1.42e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 5 | 929 | 872 | 988 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 50 | 1.42e+03 | 1.35e+03 | 1.48e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 55 | 1.47e+03 | 1.41e+03 | 1.54e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 60 | 1.53e+03 | 1.47e+03 | 1.6e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 65 | 1.59e+03 | 1.52e+03 | 1.66e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 70 | 1.65e+03 | 1.58e+03 | 1.72e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 75 | 1.71e+03 | 1.64e+03 | 1.79e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 80 | 1.77e+03 | 1.69e+03 | 1.85e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 85 | 1.83e+03 | 1.75e+03 | 1.91e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 90 | 1.89e+03 | 1.8e+03 | 1.97e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | 95 | 1.95e+03 | 1.86e+03 | 2.04e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 0 | 1.12e+03 | 1.09e+03 | 1.17e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 10 | 1.27e+03 | 1.23e+03 | 1.32e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 100 | 2.94e+03 | 2.82e+03 | 3.05e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 105 | 3.05e+03 | 2.91e+03 | 3.16e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 110 | 3.15e+03 | 3e+03 | 3.27e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 115 | 3.25e+03 | 3.09e+03 | 3.39e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 120 | 3.35e+03 | 3.19e+03 | 3.5e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 125 | 3.45e+03 | 3.27e+03 | 3.61e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 130 | 3.55e+03 | 3.36e+03 | 3.72e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 135 | 3.64e+03 | 3.44e+03 | 3.83e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 140 | 3.74e+03 | 3.52e+03 | 3.94e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 145 | 3.83e+03 | 3.6e+03 | 4.05e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 15 | 1.34e+03 | 1.3e+03 | 1.39e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 150 | 3.91e+03 | 3.68e+03 | 4.16e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 20 | 1.42e+03 | 1.38e+03 | 1.47e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 25 | 1.5e+03 | 1.46e+03 | 1.55e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 30 | 1.59e+03 | 1.54e+03 | 1.64e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 35 | 1.67e+03 | 1.62e+03 | 1.72e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 40 | 1.76e+03 | 1.71e+03 | 1.81e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 45 | 1.85e+03 | 1.79e+03 | 1.9e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 5 | 1.19e+03 | 1.15e+03 | 1.24e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 50 | 1.94e+03 | 1.88e+03 | 2e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 55 | 2.04e+03 | 1.97e+03 | 2.1e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 60 | 2.13e+03 | 2.07e+03 | 2.19e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 65 | 2.23e+03 | 2.16e+03 | 2.29e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 70 | 2.33e+03 | 2.25e+03 | 2.4e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 75 | 2.43e+03 | 2.35e+03 | 2.5e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 80 | 2.53e+03 | 2.44e+03 | 2.61e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 85 | 2.63e+03 | 2.53e+03 | 2.72e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 90 | 2.74e+03 | 2.63e+03 | 2.83e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | 95 | 2.84e+03 | 2.72e+03 | 2.94e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 0 | 1.17e+03 | 1.13e+03 | 1.21e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 10 | 1.31e+03 | 1.27e+03 | 1.36e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 100 | 2.97e+03 | 2.85e+03 | 3.09e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 105 | 3.07e+03 | 2.94e+03 | 3.2e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 110 | 3.17e+03 | 3.03e+03 | 3.3e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 115 | 3.27e+03 | 3.11e+03 | 3.41e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 120 | 3.36e+03 | 3.2e+03 | 3.51e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 125 | 3.46e+03 | 3.29e+03 | 3.62e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 130 | 3.55e+03 | 3.38e+03 | 3.72e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 135 | 3.64e+03 | 3.45e+03 | 3.83e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 140 | 3.73e+03 | 3.53e+03 | 3.93e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 145 | 3.81e+03 | 3.6e+03 | 4.02e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 15 | 1.39e+03 | 1.34e+03 | 1.44e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 150 | 3.89e+03 | 3.67e+03 | 4.12e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 20 | 1.47e+03 | 1.42e+03 | 1.52e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 25 | 1.55e+03 | 1.5e+03 | 1.6e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 30 | 1.63e+03 | 1.58e+03 | 1.69e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 35 | 1.72e+03 | 1.67e+03 | 1.78e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 40 | 1.81e+03 | 1.76e+03 | 1.86e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 45 | 1.9e+03 | 1.85e+03 | 1.96e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 5 | 1.24e+03 | 1.2e+03 | 1.28e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 50 | 1.99e+03 | 1.93e+03 | 2.05e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 55 | 2.08e+03 | 2.02e+03 | 2.15e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 60 | 2.18e+03 | 2.11e+03 | 2.25e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 65 | 2.27e+03 | 2.21e+03 | 2.35e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 70 | 2.37e+03 | 2.3e+03 | 2.45e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 75 | 2.47e+03 | 2.39e+03 | 2.56e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 80 | 2.57e+03 | 2.48e+03 | 2.66e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 85 | 2.67e+03 | 2.57e+03 | 2.77e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 90 | 2.77e+03 | 2.67e+03 | 2.87e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | 95 | 2.87e+03 | 2.76e+03 | 2.98e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 0 | 687 | 656 | 722 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 10 | 766 | 734 | 804 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 100 | 1.62e+03 | 1.52e+03 | 1.71e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 105 | 1.66e+03 | 1.57e+03 | 1.77e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 110 | 1.71e+03 | 1.61e+03 | 1.82e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 115 | 1.76e+03 | 1.65e+03 | 1.87e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 120 | 1.8e+03 | 1.69e+03 | 1.92e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 125 | 1.85e+03 | 1.73e+03 | 1.98e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 130 | 1.89e+03 | 1.76e+03 | 2.03e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 135 | 1.93e+03 | 1.8e+03 | 2.08e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 140 | 1.97e+03 | 1.83e+03 | 2.13e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 145 | 2.01e+03 | 1.85e+03 | 2.18e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 15 | 807 | 776 | 845 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 150 | 2.04e+03 | 1.88e+03 | 2.22e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 20 | 849 | 817 | 887 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 25 | 893 | 858 | 931 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 30 | 937 | 901 | 975 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 35 | 983 | 944 | 1.02e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 40 | 1.03e+03 | 988 | 1.07e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 45 | 1.08e+03 | 1.03e+03 | 1.12e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 5 | 725 | 696 | 762 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 50 | 1.12e+03 | 1.08e+03 | 1.17e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 55 | 1.17e+03 | 1.12e+03 | 1.22e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 60 | 1.22e+03 | 1.17e+03 | 1.27e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 65 | 1.27e+03 | 1.21e+03 | 1.32e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 70 | 1.32e+03 | 1.26e+03 | 1.38e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 75 | 1.37e+03 | 1.3e+03 | 1.43e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 80 | 1.42e+03 | 1.35e+03 | 1.49e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 85 | 1.47e+03 | 1.39e+03 | 1.54e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 90 | 1.52e+03 | 1.44e+03 | 1.6e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | 95 | 1.57e+03 | 1.48e+03 | 1.66e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 0 | 746 | 712 | 784 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 10 | 828 | 792 | 864 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 100 | 1.67e+03 | 1.58e+03 | 1.77e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 105 | 1.72e+03 | 1.62e+03 | 1.81e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 110 | 1.76e+03 | 1.66e+03 | 1.87e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 115 | 1.8e+03 | 1.69e+03 | 1.91e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 120 | 1.85e+03 | 1.73e+03 | 1.97e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 125 | 1.89e+03 | 1.76e+03 | 2.01e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 130 | 1.92e+03 | 1.79e+03 | 2.06e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 135 | 1.96e+03 | 1.82e+03 | 2.1e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 140 | 2e+03 | 1.85e+03 | 2.15e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 145 | 2.03e+03 | 1.87e+03 | 2.19e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 15 | 871 | 833 | 909 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 150 | 2.06e+03 | 1.89e+03 | 2.23e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 20 | 914 | 874 | 952 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 25 | 958 | 918 | 997 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 30 | 1e+03 | 963 | 1.04e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 35 | 1.05e+03 | 1.01e+03 | 1.09e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 40 | 1.1e+03 | 1.05e+03 | 1.14e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 45 | 1.14e+03 | 1.1e+03 | 1.19e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 5 | 787 | 752 | 823 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 50 | 1.19e+03 | 1.14e+03 | 1.24e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 55 | 1.24e+03 | 1.19e+03 | 1.29e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 60 | 1.29e+03 | 1.23e+03 | 1.34e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 65 | 1.34e+03 | 1.28e+03 | 1.39e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 70 | 1.39e+03 | 1.32e+03 | 1.44e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 75 | 1.43e+03 | 1.37e+03 | 1.5e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 80 | 1.48e+03 | 1.41e+03 | 1.55e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 85 | 1.53e+03 | 1.46e+03 | 1.61e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 90 | 1.58e+03 | 1.5e+03 | 1.66e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | 95 | 1.63e+03 | 1.54e+03 | 1.71e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 0 | 835 | 782 | 900 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 10 | 917 | 866 | 980 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 100 | 2.17e+03 | 2.04e+03 | 2.3e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 105 | 2.28e+03 | 2.13e+03 | 2.42e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 110 | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 115 | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 120 | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 125 | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 130 | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 135 | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 140 | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 145 | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 15 | 961 | 911 | 1.02e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 150 | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 20 | 1.01e+03 | 957 | 1.07e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 25 | 1.06e+03 | 1.01e+03 | 1.12e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 30 | 1.11e+03 | 1.06e+03 | 1.17e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 35 | 1.16e+03 | 1.11e+03 | 1.22e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 40 | 1.22e+03 | 1.17e+03 | 1.28e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 45 | 1.28e+03 | 1.22e+03 | 1.33e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 5 | 875 | 823 | 939 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 50 | 1.34e+03 | 1.29e+03 | 1.4e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 55 | 1.4e+03 | 1.35e+03 | 1.47e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 60 | 1.47e+03 | 1.41e+03 | 1.54e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 65 | 1.54e+03 | 1.48e+03 | 1.61e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 70 | 1.62e+03 | 1.55e+03 | 1.69e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 75 | 1.7e+03 | 1.62e+03 | 1.78e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | 80 | 1.78e+03 | 1.69e+03 | 1.87e+03 |

(first 400 of 558 rows shown; full table in the csv)

**Table A-RV11_shape_mechanisms.**  File `tables/RV11_shape_mechanisms.csv`, 54 rows.

| shape | k | area | scenario | metric | estimate | low | high |
|---|---|---|---|---|---|---|---|
| exponential | 100 | North (Mzimba) | now, no El Nino | yield at zero N (kg/ha) | 858 | 796 | 921 |
| exponential | 100 | North (Mzimba) | now, no El Nino | AE-N at 60 kg N/ha (kg/kg) | 11.5 | 10.5 | 12.8 |
| exponential | 100 | North (Mzimba) | now, no El Nino | yield at 150 kg N/ha (kg/ha) | 2.41e+03 | 2.24e+03 | 2.6e+03 |
| exponential | 100 | North (Mzimba) | now, El Nino | yield at zero N (kg/ha) | 802 | 748 | 867 |
| exponential | 100 | North (Mzimba) | now, El Nino | AE-N at 60 kg N/ha (kg/kg) | 11.8 | 10.7 | 12.9 |
| exponential | 100 | North (Mzimba) | now, El Nino | yield at 150 kg N/ha (kg/ha) | 2.42e+03 | 2.24e+03 | 2.61e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | yield at zero N (kg/ha) | 1.13e+03 | 1.07e+03 | 1.18e+03 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | AE-N at 60 kg N/ha (kg/kg) | 18.7 | 17.5 | 19.9 |
| exponential | 100 | Central (Lilongwe) | now, no El Nino | yield at 150 kg N/ha (kg/ha) | 3.7e+03 | 3.52e+03 | 3.91e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | yield at zero N (kg/ha) | 1.08e+03 | 1.02e+03 | 1.12e+03 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | AE-N at 60 kg N/ha (kg/kg) | 18.9 | 17.7 | 20.1 |
| exponential | 100 | Central (Lilongwe) | now, El Nino | yield at 150 kg N/ha (kg/ha) | 3.73e+03 | 3.53e+03 | 3.92e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | yield at zero N (kg/ha) | 751 | 711 | 796 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | AE-N at 60 kg N/ha (kg/kg) | 9.03 | 8.02 | 9.98 |
| exponential | 100 | South (Zomba-Machinga) | now, no El Nino | yield at 150 kg N/ha (kg/ha) | 1.92e+03 | 1.77e+03 | 2.06e+03 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | yield at zero N (kg/ha) | 682 | 647 | 724 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | AE-N at 60 kg N/ha (kg/kg) | 9.27 | 8.22 | 10.3 |
| exponential | 100 | South (Zomba-Machinga) | now, El Nino | yield at 150 kg N/ha (kg/ha) | 1.91e+03 | 1.76e+03 | 2.07e+03 |
| quadratic | NA | North (Mzimba) | now, no El Nino | yield at zero N (kg/ha) | 881 | 823 | 940 |
| quadratic | NA | North (Mzimba) | now, no El Nino | AE-N at 60 kg N/ha (kg/kg) | 10.9 | 9.98 | 11.7 |
| quadratic | NA | North (Mzimba) | now, no El Nino | yield at 150 kg N/ha (kg/ha) | 2.51e+03 | 2.33e+03 | 2.71e+03 |
| quadratic | NA | North (Mzimba) | now, El Nino | yield at zero N (kg/ha) | 832 | 781 | 884 |
| quadratic | NA | North (Mzimba) | now, El Nino | AE-N at 60 kg N/ha (kg/kg) | 10.9 | 10 | 11.7 |
| quadratic | NA | North (Mzimba) | now, El Nino | yield at 150 kg N/ha (kg/ha) | 2.51e+03 | 2.33e+03 | 2.71e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | yield at zero N (kg/ha) | 1.17e+03 | 1.13e+03 | 1.21e+03 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | AE-N at 60 kg N/ha (kg/kg) | 16.8 | 15.8 | 17.8 |
| quadratic | NA | Central (Lilongwe) | now, no El Nino | yield at 150 kg N/ha (kg/ha) | 3.89e+03 | 3.67e+03 | 4.12e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | yield at zero N (kg/ha) | 1.12e+03 | 1.09e+03 | 1.17e+03 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | AE-N at 60 kg N/ha (kg/kg) | 16.8 | 15.8 | 17.7 |
| quadratic | NA | Central (Lilongwe) | now, El Nino | yield at 150 kg N/ha (kg/ha) | 3.91e+03 | 3.68e+03 | 4.16e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | yield at zero N (kg/ha) | 746 | 712 | 784 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | AE-N at 60 kg N/ha (kg/kg) | 9.03 | 8.33 | 9.83 |
| quadratic | NA | South (Zomba-Machinga) | now, no El Nino | yield at 150 kg N/ha (kg/ha) | 2.06e+03 | 1.89e+03 | 2.23e+03 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | yield at zero N (kg/ha) | 687 | 656 | 722 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | AE-N at 60 kg N/ha (kg/kg) | 8.91 | 8.24 | 9.68 |
| quadratic | NA | South (Zomba-Machinga) | now, El Nino | yield at 150 kg N/ha (kg/ha) | 2.04e+03 | 1.88e+03 | 2.22e+03 |
| linear-plateau | 110 | North (Mzimba) | now, no El Nino | yield at zero N (kg/ha) | 892 | 834 | 958 |
| linear-plateau | 110 | North (Mzimba) | now, no El Nino | AE-N at 60 kg N/ha (kg/kg) | 10.4 | 9.24 | 11.3 |
| linear-plateau | 110 | North (Mzimba) | now, no El Nino | yield at 150 kg N/ha (kg/ha) | 2.38e+03 | 2.2e+03 | 2.54e+03 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | yield at zero N (kg/ha) | 835 | 782 | 900 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | AE-N at 60 kg N/ha (kg/kg) | 10.6 | 9.6 | 11.6 |
| linear-plateau | 110 | North (Mzimba) | now, El Nino | yield at 150 kg N/ha (kg/ha) | 2.39e+03 | 2.22e+03 | 2.55e+03 |
| linear-plateau | 110 | Central (Lilongwe) | now, no El Nino | yield at zero N (kg/ha) | 1.18e+03 | 1.13e+03 | 1.23e+03 |
| linear-plateau | 110 | Central (Lilongwe) | now, no El Nino | AE-N at 60 kg N/ha (kg/kg) | 16.5 | 15.4 | 17.6 |
| linear-plateau | 110 | Central (Lilongwe) | now, no El Nino | yield at 150 kg N/ha (kg/ha) | 3.61e+03 | 3.43e+03 | 3.8e+03 |
| linear-plateau | 110 | Central (Lilongwe) | now, El Nino | yield at zero N (kg/ha) | 1.13e+03 | 1.08e+03 | 1.18e+03 |
| linear-plateau | 110 | Central (Lilongwe) | now, El Nino | AE-N at 60 kg N/ha (kg/kg) | 16.8 | 15.7 | 17.9 |
| linear-plateau | 110 | Central (Lilongwe) | now, El Nino | yield at 150 kg N/ha (kg/ha) | 3.64e+03 | 3.45e+03 | 3.84e+03 |
| linear-plateau | 110 | South (Zomba-Machinga) | now, no El Nino | yield at zero N (kg/ha) | 772 | 732 | 816 |
| linear-plateau | 110 | South (Zomba-Machinga) | now, no El Nino | AE-N at 60 kg N/ha (kg/kg) | 8.3 | 7.36 | 9.33 |
| linear-plateau | 110 | South (Zomba-Machinga) | now, no El Nino | yield at 150 kg N/ha (kg/ha) | 1.93e+03 | 1.79e+03 | 2.09e+03 |
| linear-plateau | 110 | South (Zomba-Machinga) | now, El Nino | yield at zero N (kg/ha) | 701 | 664 | 741 |
| linear-plateau | 110 | South (Zomba-Machinga) | now, El Nino | AE-N at 60 kg N/ha (kg/kg) | 8.51 | 7.58 | 9.5 |
| linear-plateau | 110 | South (Zomba-Machinga) | now, El Nino | yield at 150 kg N/ha (kg/ha) | 1.92e+03 | 1.78e+03 | 2.09e+03 |

**Table A-RV11_shape_profile.**  File `tables/RV11_shape_profile.csv`, 24 rows.

| shape | k | logLik | df | AIC | converged |
|---|---|---|---|---|---|
| quadratic | NA | -2.16e+04 | 16 | 4.33e+04 | TRUE |
| linear-plateau | 30 | -2.2e+04 | 16 | 4.41e+04 | TRUE |
| linear-plateau | 40 | -2.19e+04 | 16 | 4.38e+04 | TRUE |
| linear-plateau | 50 | -2.18e+04 | 16 | 4.37e+04 | TRUE |
| linear-plateau | 60 | -2.18e+04 | 16 | 4.35e+04 | TRUE |
| linear-plateau | 70 | -2.17e+04 | 16 | 4.35e+04 | TRUE |
| linear-plateau | 80 | -2.17e+04 | 16 | 4.34e+04 | TRUE |
| linear-plateau | 90 | -2.17e+04 | 16 | 4.34e+04 | TRUE |
| linear-plateau | 100 | -2.17e+04 | 16 | 4.34e+04 | TRUE |
| linear-plateau | 110 | -2.17e+04 | 16 | 4.34e+04 | TRUE |
| linear-plateau | 120 | -2.17e+04 | 16 | 4.34e+04 | TRUE |
| linear-plateau | 130 | -2.17e+04 | 16 | 4.34e+04 | TRUE |
| linear-plateau | 140 | -2.17e+04 | 16 | 4.34e+04 | TRUE |
| linear-plateau | 150 | -2.17e+04 | 16 | 4.34e+04 | TRUE |
| exponential | 20 | -2.19e+04 | 16 | 4.38e+04 | TRUE |
| exponential | 30 | -2.18e+04 | 16 | 4.36e+04 | TRUE |
| exponential | 40 | -2.17e+04 | 16 | 4.35e+04 | TRUE |
| exponential | 50 | -2.17e+04 | 16 | 4.34e+04 | TRUE |
| exponential | 60 | -2.16e+04 | 16 | 4.33e+04 | TRUE |
| exponential | 80 | -2.16e+04 | 16 | 4.33e+04 | TRUE |
| exponential | 100 | -2.16e+04 | 16 | 4.33e+04 | TRUE |
| exponential | 125 | -2.16e+04 | 16 | 4.33e+04 | TRUE |
| exponential | 150 | -2.16e+04 | 16 | 4.33e+04 | TRUE |
| exponential | 200 | -2.17e+04 | 16 | 4.33e+04 | TRUE |

**Table A-RV1_median_ci_by_round.**  File `tables/RV1_median_ci_by_round.csv`, 15 rows.

| wave | variable | plots | eas | median | median low | median high | gmean | gmean low | gmean high | pct plots at median |
|---|---|---|---|---|---|---|---|---|---|---|
| 2010 | N rate (kg N/ha) | 2813 | 471 | 58.6 | 56.8 | 62.3 | 58.2 | 56.1 | 60.6 | 0.32 |
| 2010 | yield (kg/ha) | 2813 | 471 | 1.33e+03 | 1.26e+03 | 1.4e+03 | 1.28e+03 | 1.23e+03 | 1.34e+03 | 0.142 |
| 2010 | PFP-N (kg/kg) | 2813 | 471 | 21.7 | 21.7 | 23.2 | 22.1 | 20.8 | 23.3 | 4.8 |
| 2013 | N rate (kg N/ha) | 1155 | 189 | 66.6 | 60.9 | 71 | 63.8 | 60.4 | 67.4 | 0.173 |
| 2013 | yield (kg/ha) | 1155 | 189 | 1.32e+03 | 1.24e+03 | 1.45e+03 | 1.28e+03 | 1.19e+03 | 1.38e+03 | 0.0866 |
| 2013 | PFP-N (kg/kg) | 1155 | 189 | 21.7 | 18.1 | 21.7 | 20 | 18.5 | 21.6 | 5.97 |
| 2016 | N rate (kg N/ha) | 1898 | 547 | 56.8 | 56.3 | 60.9 | 55.4 | 53.2 | 57.5 | 2.48 |
| 2016 | yield (kg/ha) | 1898 | 547 | 1.04e+03 | 979 | 1.11e+03 | 931 | 876 | 986 | 0 |
| 2016 | PFP-N (kg/kg) | 1898 | 547 | 17.6 | 17.4 | 19.6 | 16.8 | 15.8 | 17.8 | 0 |
| 2019 | N rate (kg N/ha) | 1378 | 452 | 61.5 | 56.8 | 65.6 | 58.4 | 55.7 | 61.2 | 0 |
| 2019 | yield (kg/ha) | 1378 | 452 | 1.35e+03 | 1.24e+03 | 1.44e+03 | 1.23e+03 | 1.15e+03 | 1.3e+03 | 0 |
| 2019 | PFP-N (kg/kg) | 1378 | 452 | 21.7 | 21.7 | 21.7 | 21 | 20 | 22.2 | 7.47 |
| 2024 | N rate (kg N/ha) | 2885 | 566 | 60.9 | 56.8 | 64.2 | 56.4 | 54.5 | 58.5 | 0.208 |
| 2024 | yield (kg/ha) | 2885 | 566 | 1.12e+03 | 1.07e+03 | 1.21e+03 | 1.02e+03 | 959 | 1.07e+03 | 0.624 |
| 2024 | PFP-N (kg/kg) | 2885 | 566 | 20.3 | 18.8 | 21.7 | 18 | 17.1 | 18.9 | 0.936 |

**Table A-RV2_controls_missing.**  File `tables/RV2_controls_missing.csv`, 7 rows.

| control | plots missing |
|---|---|
| X | 0 |
| clim | 0 |
| clim2 | 0 |
| OM_used | 0 |
| plant_period | 13 |
| improved | 0 |
| gdd_100 | 241 |

**Table A-RV2_gdd_models.**  File `tables/RV2_gdd_models.csv`, 3 rows.

| model | plots | trend pct year | trend low | trend high | AIC | gdd per 100 pct | gdd low | gdd high | sanity ok | dAIC vs main |
|---|---|---|---|---|---|---|---|---|---|---|
| with GDD (main model until 2026-12-14) | 11381 | -2.16 | -2.53 | -1.78 | 3.02e+04 | 0.316 | -0.262 | 0.898 | TRUE | 0 |
| without GDD, same plots | 11381 | -2.16 | -2.54 | -1.79 | 3.02e+04 | NA | NA | NA | TRUE | -0.856 |
| without GDD, all plots complete without GDD (main model from 2026-12-14) | 11609 | -2.16 | -2.53 | -1.79 | 3.08e+04 | NA | NA | NA | TRUE | NA |

**Table A-RV2_gdd_variation.**  File `tables/RV2_gdd_variation.csv`, 6 rows.

| wave | plots | mean | sd | cv pct | p10 | p90 | pct missing in L4 | r2 round district | r2 round district plantmonth | r2 plantmonth only |
|---|---|---|---|---|---|---|---|---|---|---|
| 2010 | 3262 | 1.99e+03 | 369 | 18.5 | 1.52e+03 | 2.45e+03 | 0.67 | 0.104 | 0.357 | 0.178 |
| 2013 | 1349 | 1.88e+03 | 385 | 20.5 | 1.39e+03 | 2.37e+03 | 1.89 | 0.104 | 0.357 | 0.178 |
| 2016 | 2097 | 1.86e+03 | 365 | 19.6 | 1.42e+03 | 2.33e+03 | 0.851 | 0.104 | 0.357 | 0.178 |
| 2019 | 1495 | 1.9e+03 | 371 | 19.6 | 1.47e+03 | 2.33e+03 | 0.796 | 0.104 | 0.357 | 0.178 |
| 2024 | 3178 | 1.92e+03 | 362 | 18.8 | 1.45e+03 | 2.38e+03 | 4.88 | 0.104 | 0.357 | 0.178 |
| all | 11381 | 1.92e+03 | 372 | 19.3 | 1.46e+03 | 2.39e+03 | 2.07 | 0.104 | 0.357 | 0.178 |

**Table A-RV3_svc_regions.**  File `tables/RV3_svc_regions.csv`, 7 rows.

| quantity | pct year | low | high | p below zero | cells | share cells decline | share cells increase |
|---|---|---|---|---|---|---|---|
| mean local slope, Central | -3.43 | -6.87 | 0.25 | 0.966 | 1336 | 0.367 | NA |
| mean local slope, North | -0.0487 | -3.78 | 3.57 | 0.504 | 1160 | 0 | NA |
| mean local slope, South | -2.21 | -5.87 | 1.36 | 0.872 | 1180 | 0.336 | NA |
| difference, Central minus North | -3.33 | -4.46 | -2.25 | 1 | NA | NA | NA |
| difference, Central minus South | -1.09 | -2.21 | -0.0544 | 0.98 | NA | NA | NA |
| difference, North minus South | 2.35 | 0.791 | 3.76 | 0 | NA | NA | NA |
| all cells | NA | NA | NA | NA | 3909 | 0.238 | 0 |

**Table A-RV4_ladder_orders.**  File `tables/RV4_ladder_orders.csv`, 120 rows.

| order id | order | step | added | decisions | pct year | main order |
|---|---|---|---|---|---|---|
| 1 | H > M > S > F | 0 | none | none | 1.09 | TRUE |
| 1 | H > M > S > F | 1 | H | H | -0.51 | TRUE |
| 1 | H > M > S > F | 2 | M | H+M | -1.14 | TRUE |
| 1 | H > M > S > F | 3 | S | H+M+S | -1.67 | TRUE |
| 1 | H > M > S > F | 4 | F | F+H+M+S | 0.799 | TRUE |
| 2 | H > M > F > S | 0 | none | none | 1.09 | FALSE |
| 2 | H > M > F > S | 1 | H | H | -0.51 | FALSE |
| 2 | H > M > F > S | 2 | M | H+M | -1.14 | FALSE |
| 2 | H > M > F > S | 3 | F | F+H+M | 0.648 | FALSE |
| 2 | H > M > F > S | 4 | S | F+H+M+S | 0.799 | FALSE |
| 3 | H > S > M > F | 0 | none | none | 1.09 | FALSE |
| 3 | H > S > M > F | 1 | H | H | -0.51 | FALSE |
| 3 | H > S > M > F | 2 | S | H+S | -1.23 | FALSE |
| 3 | H > S > M > F | 3 | M | H+M+S | -1.67 | FALSE |
| 3 | H > S > M > F | 4 | F | F+H+M+S | 0.799 | FALSE |
| 4 | H > S > F > M | 0 | none | none | 1.09 | FALSE |
| 4 | H > S > F > M | 1 | H | H | -0.51 | FALSE |
| 4 | H > S > F > M | 2 | S | H+S | -1.23 | FALSE |
| 4 | H > S > F > M | 3 | F | F+H+S | 1.23 | FALSE |
| 4 | H > S > F > M | 4 | M | F+H+M+S | 0.799 | FALSE |
| 5 | H > F > M > S | 0 | none | none | 1.09 | FALSE |
| 5 | H > F > M > S | 1 | H | H | -0.51 | FALSE |
| 5 | H > F > M > S | 2 | F | F+H | 1.29 | FALSE |
| 5 | H > F > M > S | 3 | M | F+H+M | 0.648 | FALSE |
| 5 | H > F > M > S | 4 | S | F+H+M+S | 0.799 | FALSE |
| 6 | H > F > S > M | 0 | none | none | 1.09 | FALSE |
| 6 | H > F > S > M | 1 | H | H | -0.51 | FALSE |
| 6 | H > F > S > M | 2 | F | F+H | 1.29 | FALSE |
| 6 | H > F > S > M | 3 | S | F+H+S | 1.23 | FALSE |
| 6 | H > F > S > M | 4 | M | F+H+M+S | 0.799 | FALSE |
| 7 | M > H > S > F | 0 | none | none | 1.09 | FALSE |
| 7 | M > H > S > F | 1 | M | M | 0.4 | FALSE |
| 7 | M > H > S > F | 2 | H | H+M | -1.14 | FALSE |
| 7 | M > H > S > F | 3 | S | H+M+S | -1.67 | FALSE |
| 7 | M > H > S > F | 4 | F | F+H+M+S | 0.799 | FALSE |
| 8 | M > H > F > S | 0 | none | none | 1.09 | FALSE |
| 8 | M > H > F > S | 1 | M | M | 0.4 | FALSE |
| 8 | M > H > F > S | 2 | H | H+M | -1.14 | FALSE |
| 8 | M > H > F > S | 3 | F | F+H+M | 0.648 | FALSE |
| 8 | M > H > F > S | 4 | S | F+H+M+S | 0.799 | FALSE |
| 9 | M > S > H > F | 0 | none | none | 1.09 | FALSE |
| 9 | M > S > H > F | 1 | M | M | 0.4 | FALSE |
| 9 | M > S > H > F | 2 | S | M+S | 0.387 | FALSE |
| 9 | M > S > H > F | 3 | H | H+M+S | -1.67 | FALSE |
| 9 | M > S > H > F | 4 | F | F+H+M+S | 0.799 | FALSE |
| 10 | M > S > F > H | 0 | none | none | 1.09 | FALSE |
| 10 | M > S > F > H | 1 | M | M | 0.4 | FALSE |
| 10 | M > S > F > H | 2 | S | M+S | 0.387 | FALSE |
| 10 | M > S > F > H | 3 | F | F+M+S | 0.838 | FALSE |
| 10 | M > S > F > H | 4 | H | F+H+M+S | 0.799 | FALSE |
| 11 | M > F > H > S | 0 | none | none | 1.09 | FALSE |
| 11 | M > F > H > S | 1 | M | M | 0.4 | FALSE |
| 11 | M > F > H > S | 2 | F | F+M | 0.723 | FALSE |
| 11 | M > F > H > S | 3 | H | F+H+M | 0.648 | FALSE |
| 11 | M > F > H > S | 4 | S | F+H+M+S | 0.799 | FALSE |
| 12 | M > F > S > H | 0 | none | none | 1.09 | FALSE |
| 12 | M > F > S > H | 1 | M | M | 0.4 | FALSE |
| 12 | M > F > S > H | 2 | F | F+M | 0.723 | FALSE |
| 12 | M > F > S > H | 3 | S | F+M+S | 0.838 | FALSE |
| 12 | M > F > S > H | 4 | H | F+H+M+S | 0.799 | FALSE |
| 13 | S > H > M > F | 0 | none | none | 1.09 | FALSE |
| 13 | S > H > M > F | 1 | S | S | 0.914 | FALSE |
| 13 | S > H > M > F | 2 | H | H+S | -1.23 | FALSE |
| 13 | S > H > M > F | 3 | M | H+M+S | -1.67 | FALSE |
| 13 | S > H > M > F | 4 | F | F+H+M+S | 0.799 | FALSE |
| 14 | S > H > F > M | 0 | none | none | 1.09 | FALSE |
| 14 | S > H > F > M | 1 | S | S | 0.914 | FALSE |
| 14 | S > H > F > M | 2 | H | H+S | -1.23 | FALSE |
| 14 | S > H > F > M | 3 | F | F+H+S | 1.23 | FALSE |
| 14 | S > H > F > M | 4 | M | F+H+M+S | 0.799 | FALSE |
| 15 | S > M > H > F | 0 | none | none | 1.09 | FALSE |
| 15 | S > M > H > F | 1 | S | S | 0.914 | FALSE |
| 15 | S > M > H > F | 2 | M | M+S | 0.387 | FALSE |
| 15 | S > M > H > F | 3 | H | H+M+S | -1.67 | FALSE |
| 15 | S > M > H > F | 4 | F | F+H+M+S | 0.799 | FALSE |
| 16 | S > M > F > H | 0 | none | none | 1.09 | FALSE |
| 16 | S > M > F > H | 1 | S | S | 0.914 | FALSE |
| 16 | S > M > F > H | 2 | M | M+S | 0.387 | FALSE |
| 16 | S > M > F > H | 3 | F | F+M+S | 0.838 | FALSE |
| 16 | S > M > F > H | 4 | H | F+H+M+S | 0.799 | FALSE |
| 17 | S > F > H > M | 0 | none | none | 1.09 | FALSE |
| 17 | S > F > H > M | 1 | S | S | 0.914 | FALSE |
| 17 | S > F > H > M | 2 | F | F+S | 1.29 | FALSE |
| 17 | S > F > H > M | 3 | H | F+H+S | 1.23 | FALSE |
| 17 | S > F > H > M | 4 | M | F+H+M+S | 0.799 | FALSE |
| 18 | S > F > M > H | 0 | none | none | 1.09 | FALSE |
| 18 | S > F > M > H | 1 | S | S | 0.914 | FALSE |
| 18 | S > F > M > H | 2 | F | F+S | 1.29 | FALSE |
| 18 | S > F > M > H | 3 | M | F+M+S | 0.838 | FALSE |
| 18 | S > F > M > H | 4 | H | F+H+M+S | 0.799 | FALSE |
| 19 | F > H > M > S | 0 | none | none | 1.09 | FALSE |
| 19 | F > H > M > S | 1 | F | F | 1.39 | FALSE |
| 19 | F > H > M > S | 2 | H | F+H | 1.29 | FALSE |
| 19 | F > H > M > S | 3 | M | F+H+M | 0.648 | FALSE |
| 19 | F > H > M > S | 4 | S | F+H+M+S | 0.799 | FALSE |
| 20 | F > H > S > M | 0 | none | none | 1.09 | FALSE |
| 20 | F > H > S > M | 1 | F | F | 1.39 | FALSE |
| 20 | F > H > S > M | 2 | H | F+H | 1.29 | FALSE |
| 20 | F > H > S > M | 3 | S | F+H+S | 1.23 | FALSE |
| 20 | F > H > S > M | 4 | M | F+H+M+S | 0.799 | FALSE |
| 21 | F > M > H > S | 0 | none | none | 1.09 | FALSE |
| 21 | F > M > H > S | 1 | F | F | 1.39 | FALSE |
| 21 | F > M > H > S | 2 | M | F+M | 0.723 | FALSE |
| 21 | F > M > H > S | 3 | H | F+H+M | 0.648 | FALSE |
| 21 | F > M > H > S | 4 | S | F+H+M+S | 0.799 | FALSE |
| 22 | F > M > S > H | 0 | none | none | 1.09 | FALSE |
| 22 | F > M > S > H | 1 | F | F | 1.39 | FALSE |
| 22 | F > M > S > H | 2 | M | F+M | 0.723 | FALSE |
| 22 | F > M > S > H | 3 | S | F+M+S | 0.838 | FALSE |
| 22 | F > M > S > H | 4 | H | F+H+M+S | 0.799 | FALSE |
| 23 | F > S > H > M | 0 | none | none | 1.09 | FALSE |
| 23 | F > S > H > M | 1 | F | F | 1.39 | FALSE |
| 23 | F > S > H > M | 2 | S | F+S | 1.29 | FALSE |
| 23 | F > S > H > M | 3 | H | F+H+S | 1.23 | FALSE |
| 23 | F > S > H > M | 4 | M | F+H+M+S | 0.799 | FALSE |
| 24 | F > S > M > H | 0 | none | none | 1.09 | FALSE |
| 24 | F > S > M > H | 1 | F | F | 1.39 | FALSE |
| 24 | F > S > M > H | 2 | S | F+S | 1.29 | FALSE |
| 24 | F > S > M > H | 3 | M | F+M+S | 0.838 | FALSE |
| 24 | F > S > M > H | 4 | H | F+H+M+S | 0.799 | FALSE |

**Table A-RV4_ladder_shapley.**  File `tables/RV4_ladder_shapley.csv`, 4 rows.

| added | shapley pct points | min effect | max effect | effect in main order | decision | start none | end all |
|---|---|---|---|---|---|---|---|
| H | -0.908 | -2.15 | -0.039 | -1.6 | harvest conversion (World Bank factors) | 1.09 | 0.799 |
| M | -0.559 | -0.69 | -0.429 | -0.632 | measurement corrections and N window | 1.09 | 0.799 |
| S | -0.116 | -0.723 | 0.15 | -0.533 | sole maize only | 1.09 | 0.799 |
| F | 1.29 | 0.298 | 2.47 | 2.47 | flagged plots and outliers dropped | 1.09 | 0.799 |

**Table A-RV4_ladder_subsets.**  File `tables/RV4_ladder_subsets.csv`, 16 rows.

| plots | pct year | low | high | decisions | n decisions |
|---|---|---|---|---|---|
| 27423 | 1.09 | 0.534 | 1.65 | none | 0 |
| 32052 | -0.51 | -1.1 | 0.0786 | H | 1 |
| 25612 | 0.4 | -0.118 | 0.92 | M | 1 |
| 9557 | 0.914 | 0.22 | 1.61 | S | 1 |
| 25761 | 1.39 | 0.883 | 1.89 | F | 1 |
| 30008 | -1.14 | -1.69 | -0.593 | H+M | 2 |
| 12371 | -1.23 | -1.91 | -0.552 | H+S | 2 |
| 27474 | 1.29 | 0.799 | 1.78 | F+H | 2 |
| 8930 | 0.387 | -0.253 | 1.03 | M+S | 2 |
| 24150 | 0.723 | 0.242 | 1.21 | F+M | 2 |
| 9000 | 1.29 | 0.66 | 1.92 | F+S | 2 |
| 11622 | -1.67 | -2.29 | -1.05 | H+M+S | 3 |
| 25763 | 0.648 | 0.181 | 1.12 | F+H+M | 3 |
| 9995 | 1.23 | 0.63 | 1.83 | F+H+S | 3 |
| 8446 | 0.838 | 0.25 | 1.43 | F+M+S | 3 |
| 9391 | 0.799 | 0.237 | 1.36 | F+H+M+S | 4 |

**Table A-RV5_shelling_eia_malawi.**  File `tables/RV5_shelling_eia_malawi.csv`, 1 rows.

| source | districts | farms | samples | samples grain in kg | samples ratio above 1 dropped | median | q25 | q75 | median low | median high | note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| EiA 2022/23 crop cuts, Malawi (5 cobs per quadrant, fresh weights at harvest) | KASUNGU, LILONGWE | 182 | 533 | 470 | 11 | 0.767 | 0.574 | 0.833 | 0.732 | 0.785 | air-dry grain weights not recorded (all zero); cob = dehusked ear as weighed in the field |

**Table A-RV6_ae_drought.**  File `tables/RV6_ae_drought.csv`, 3 rows.

| model | ae el nino | ae other | difference | diff low | diff high | ae 2010 | ae 2024 | trend per year | trend low | trend high |
|---|---|---|---|---|---|---|---|---|---|---|
| entropy balancing | 10.2 | 9.27 | 0.932 | -0.157 | 2.02 | 8.22 | 11.1 | 0.215 | 0.151 | 0.279 |
| propensity-score matching | 10.3 | 9.68 | 0.674 | -0.501 | 1.85 | 8.89 | 11.3 | 0.18 | 0.109 | 0.25 |
| unadjusted regression | 9.99 | 8.98 | 1.01 | -0.0781 | 2.1 | 8.11 | 10.8 | 0.189 | 0.152 | 0.226 |

**Table A-RV7_pfp_windows.**  File `tables/RV7_pfp_windows.csv`, 74 rows.

| group | n | median | q25 | q75 | N centre | kind | drawn |
|---|---|---|---|---|---|---|---|
| Crop cuts (EiA 2022) | 5 | 140 | 137 | 176 | 15 | grid (line) | FALSE |
| Crop cuts (EiA 2022) | 7 | 118 | 87.1 | 147 | 20 | grid (line) | FALSE |
| Crop cuts (EiA 2022) | 7 | 127 | 118 | 167 | 25 | grid (line) | FALSE |
| Crop cuts (EiA 2022) | 13 | 96.9 | 91.7 | 109 | 30 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 16 | 92.9 | 65.6 | 97.3 | 35 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 11 | 54 | 43.1 | 85.6 | 40 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 12 | 54 | 47.4 | 74.8 | 45 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 15 | 54 | 43.6 | 70.9 | 50 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 16 | 52.1 | 44.2 | 58.1 | 55 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 16 | 52.1 | 48.4 | 64.3 | 60 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 22 | 47.2 | 39.1 | 52.9 | 65 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 27 | 42.2 | 35.2 | 52.7 | 70 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 28 | 42.9 | 36.2 | 53 | 75 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 30 | 41.2 | 29.5 | 49.4 | 80 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 24 | 41.8 | 29 | 49.4 | 85 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 21 | 29.6 | 25.7 | 46.9 | 90 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 19 | 43.6 | 25.5 | 50.5 | 95 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 19 | 29.1 | 19.9 | 45.8 | 100 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 18 | 29.4 | 25.6 | 44.6 | 105 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 20 | 29.4 | 24.5 | 43.7 | 110 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 21 | 29.1 | 25.3 | 43.3 | 115 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 21 | 27.7 | 22.4 | 40.6 | 120 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 18 | 27.4 | 23.4 | 39.1 | 125 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 15 | 26.9 | 22.3 | 32 | 130 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 14 | 26.8 | 21.3 | 30.2 | 135 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 11 | 26.4 | 19.3 | 27.4 | 140 | grid (line) | TRUE |
| Crop cuts (EiA 2022) | 8 | 27 | 21 | 28.5 | 145 | grid (line) | FALSE |
| Crop cuts (EiA 2022) | 6 | 24.7 | 18.2 | 27.1 | 150 | grid (line) | FALSE |
| Crop cuts (EiA 2022) | 8 | 123 | 109 | 167 | 23 | trial rate (point) | FALSE |
| Crop cuts (EiA 2022) | 17 | 94.2 | 75.3 | 97.4 | 34 | trial rate (point) | TRUE |
| Crop cuts (EiA 2022) | 13 | 54 | 49.1 | 71.4 | 46 | trial rate (point) | TRUE |
| Crop cuts (EiA 2022) | 26 | 42.9 | 37 | 52.9 | 69 | trial rate (point) | TRUE |
| Crop cuts (EiA 2022) | 30 | 41.2 | 29.5 | 49.4 | 80 | trial rate (point) | TRUE |
| Crop cuts (EiA 2022) | 19 | 32.3 | 25.5 | 47.7 | 92 | trial rate (point) | TRUE |
| Crop cuts (EiA 2022) | 19 | 29.1 | 19.9 | 45.8 | 100 | trial rate (point) | TRUE |
| Crop cuts (EiA 2022) | 21 | 27.7 | 22.4 | 40.6 | 120 | trial rate (point) | TRUE |
| Crop cuts (EiA 2022) | 15 | 26.9 | 22.3 | 32 | 130 | trial rate (point) | TRUE |
| National surveys (IHS) | 487 | 44.5 | 25.3 | 85.2 | 15 | grid (line) | TRUE |
| National surveys (IHS) | 772 | 36.2 | 21.7 | 60.9 | 20 | grid (line) | TRUE |
| National surveys (IHS) | 1086 | 32.6 | 18.5 | 54.9 | 25 | grid (line) | TRUE |
| National surveys (IHS) | 1147 | 30.4 | 17.4 | 50.9 | 30 | grid (line) | TRUE |
| National surveys (IHS) | 1220 | 28.9 | 17.4 | 44.5 | 35 | grid (line) | TRUE |
| National surveys (IHS) | 1548 | 26.1 | 14.5 | 43.5 | 40 | grid (line) | TRUE |
| National surveys (IHS) | 1546 | 25 | 14.5 | 43.3 | 45 | grid (line) | TRUE |
| National surveys (IHS) | 1869 | 22.2 | 13.5 | 39.5 | 50 | grid (line) | TRUE |
| National surveys (IHS) | 1741 | 21.7 | 13 | 38 | 55 | grid (line) | TRUE |
| National surveys (IHS) | 1804 | 21.7 | 13 | 34.8 | 60 | grid (line) | TRUE |
| National surveys (IHS) | 1849 | 21.7 | 12.2 | 33.4 | 65 | grid (line) | TRUE |
| National surveys (IHS) | 1691 | 20.2 | 11.6 | 31.8 | 70 | grid (line) | TRUE |
| National surveys (IHS) | 2087 | 18.4 | 10.9 | 29.7 | 75 | grid (line) | TRUE |
| National surveys (IHS) | 2027 | 18.5 | 10.9 | 29.7 | 80 | grid (line) | TRUE |
| National surveys (IHS) | 1883 | 17.4 | 10.9 | 29 | 85 | grid (line) | TRUE |
| National surveys (IHS) | 1892 | 17.4 | 10.9 | 29 | 90 | grid (line) | TRUE |
| National surveys (IHS) | 1821 | 17.4 | 10.4 | 28.3 | 95 | grid (line) | TRUE |
| National surveys (IHS) | 1883 | 17.4 | 10.1 | 27.2 | 100 | grid (line) | TRUE |
| National surveys (IHS) | 1440 | 17.2 | 10.4 | 26.1 | 105 | grid (line) | TRUE |
| National surveys (IHS) | 1439 | 15.5 | 9.88 | 26.1 | 110 | grid (line) | TRUE |
| National surveys (IHS) | 1355 | 15.2 | 9.78 | 25.3 | 115 | grid (line) | TRUE |
| National surveys (IHS) | 1275 | 14.8 | 8.7 | 24.2 | 120 | grid (line) | TRUE |
| National surveys (IHS) | 1325 | 14.6 | 8.7 | 23.2 | 125 | grid (line) | TRUE |
| National surveys (IHS) | 1210 | 14.5 | 8.7 | 24.1 | 130 | grid (line) | TRUE |
| National surveys (IHS) | 1045 | 14.5 | 8.7 | 22.8 | 135 | grid (line) | TRUE |
| National surveys (IHS) | 979 | 14.5 | 8.7 | 22.2 | 140 | grid (line) | TRUE |
| National surveys (IHS) | 888 | 14.5 | 8.7 | 22.2 | 145 | grid (line) | TRUE |
| National surveys (IHS) | 1001 | 14.5 | 8.7 | 21.7 | 150 | grid (line) | TRUE |
| National surveys (IHS) | 867 | 34.8 | 20.1 | 55.6 | 23 | trial rate (point) | TRUE |
| National surveys (IHS) | 1177 | 29 | 17.4 | 44.5 | 34 | trial rate (point) | TRUE |
| National surveys (IHS) | 1545 | 24.4 | 14.5 | 42.6 | 46 | trial rate (point) | TRUE |
| National surveys (IHS) | 1671 | 20.3 | 11.6 | 32.2 | 69 | trial rate (point) | TRUE |
| National surveys (IHS) | 2027 | 18.5 | 10.9 | 29.7 | 80 | trial rate (point) | TRUE |
| National surveys (IHS) | 1849 | 17.4 | 10.9 | 29 | 92 | trial rate (point) | TRUE |
| National surveys (IHS) | 1883 | 17.4 | 10.1 | 27.2 | 100 | trial rate (point) | TRUE |
| National surveys (IHS) | 1275 | 14.8 | 8.7 | 24.2 | 120 | trial rate (point) | TRUE |
| National surveys (IHS) | 1210 | 14.5 | 8.7 | 24.1 | 130 | trial rate (point) | TRUE |

**Table A-RV8_stoten_line_zero.**  File `tables/RV8_stoten_line_zero.csv`, 3 rows.

| points | n | slope per year | slope low | slope high | year zero | year zero low | year zero high | line 2024 | share draws declining |
|---|---|---|---|---|---|---|---|---|---|
| all seven points | 7 | -0.435 | -0.672 | -0.198 | 2.02e+03 | 2.02e+03 | 2.04e+03 | 0.272 | 1 |
| without Wiyo & Feyen | 6 | -0.738 | -1.2 | -0.273 | 2.02e+03 | 2.02e+03 | 2.03e+03 | -4.06 | 1 |
| without Wiyo & Feyen, Chibwana et al. and Holden & Lunduka | 4 | -0.645 | -2 | 0.706 | 2.02e+03 | 2.01e+03 | 2.06e+03 | -3.06 | 0.98 |

**Table A-RV9_plots_repeated.**  File `tables/RV9_plots_repeated.csv`, 2 rows.

| panel | plots | in 2plus waves | design | share pct |
|---|---|---|---|---|
| FALSE | 11614 | 8 | cross-sections | 0.0689 |
| TRUE | 3053 | 256 | IHPS panel | 8.39 |

**Table A-RV9_variance_nested.**  File `tables/RV9_variance_nested.csv`, 10 rows.

| sample | model | level | variance | share pct | plots | singular |
|---|---|---|---|---|---|---|
| cross-sections, main sample (L4) | nested: district / district x wave / EA / household / plot | Household (within wave) | 0.236 | 25.6 | 11622 | FALSE |
| cross-sections, main sample (L4) | nested: district / district x wave / EA / household / plot | Enumeration area (within wave) | 0.0697 | 7.54 | 11622 | FALSE |
| cross-sections, main sample (L4) | nested: district / district x wave / EA / household / plot | District x wave | 0.0583 | 6.31 | 11622 | FALSE |
| cross-sections, main sample (L4) | nested: district / district x wave / EA / household / plot | District | 0.0508 | 5.5 | 11622 | FALSE |
| cross-sections, main sample (L4) | nested: district / district x wave / EA / household / plot | Plot and residual | 0.509 | 55.1 | 11622 | FALSE |
| IHPS panel, main sample (L4) | nested: district / district x wave / EA / household / plot | Household (within wave) | 0.201 | 19.6 | 3563 | FALSE |
| IHPS panel, main sample (L4) | nested: district / district x wave / EA / household / plot | Enumeration area (within wave) | 0.059 | 5.75 | 3563 | FALSE |
| IHPS panel, main sample (L4) | nested: district / district x wave / EA / household / plot | District x wave | 0.0891 | 8.68 | 3563 | FALSE |
| IHPS panel, main sample (L4) | nested: district / district x wave / EA / household / plot | District | 0.0638 | 6.22 | 3563 | FALSE |
| IHPS panel, main sample (L4) | nested: district / district x wave / EA / household / plot | Plot and residual | 0.613 | 59.8 | 3563 | FALSE |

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

**Table A-T_ae_rounds.**  File `tables/T_ae_rounds.csv`, 15 rows.

| method | wave | ae | lo | hi | plots |
|---|---|---|---|---|---|
| unadjusted regression | 2010 | 8.11 | 6.97 | 9.26 | 4535 |
| propensity-score matching | 2010 | 8.89 | 7.63 | 10.2 | 4202 |
| entropy balancing | 2010 | 8.22 | 7.03 | 9.41 | 4535 |
| unadjusted regression | 2013 | 9.03 | 7.7 | 10.4 | 1826 |
| propensity-score matching | 2013 | 9.53 | 8.02 | 11 | 1714 |
| entropy balancing | 2013 | 8.92 | 7.54 | 10.3 | 1826 |
| unadjusted regression | 2016 | 9.11 | 7.92 | 10.3 | 3263 |
| propensity-score matching | 2016 | 9.31 | 8.07 | 10.6 | 2861 |
| entropy balancing | 2016 | 9.24 | 8.07 | 10.4 | 3263 |
| unadjusted regression | 2019 | 10 | 8.75 | 11.3 | 2366 |
| propensity-score matching | 2019 | 10.8 | 9.37 | 12.2 | 2058 |
| entropy balancing | 2019 | 10.7 | 9.46 | 12 | 2366 |
| unadjusted regression | 2024 | 10.8 | 9.67 | 12 | 4623 |
| propensity-score matching | 2024 | 11.3 | 10.1 | 12.5 | 4227 |
| entropy balancing | 2024 | 11.1 | 9.95 | 12.2 | 4623 |

**Table A-T_region_rounds.**  File `tables/T_region_rounds.csv`, 20 rows.

| region | wave | pfp | lo | hi | plots |
|---|---|---|---|---|---|
| Malawi | 2010 | 25 | 23.5 | 26.6 | 11622 |
| Malawi | 2013 | 23.2 | 21 | 25.6 | 11622 |
| Malawi | 2016 | 18.5 | 17.3 | 19.8 | 11622 |
| Malawi | 2019 | 22.1 | 20.6 | 23.6 | 11622 |
| Malawi | 2024 | 19.2 | 18.2 | 20.3 | 11622 |
| Central | 2010 | 31.5 | 29.4 | 33.7 | 6312 |
| Central | 2013 | 29.9 | 25.8 | 34.7 | 6312 |
| Central | 2016 | 21.6 | 19.7 | 23.6 | 6312 |
| Central | 2019 | 23.8 | 21.8 | 26 | 6312 |
| Central | 2024 | 20.9 | 19.6 | 22.3 | 6312 |
| North | 2010 | 16.2 | 15 | 17.6 | 2799 |
| North | 2013 | 15.9 | 14.1 | 17.9 | 2799 |
| North | 2016 | 16.4 | 14.4 | 18.8 | 2799 |
| North | 2019 | 20.6 | 17.6 | 24.2 | 2799 |
| North | 2024 | 17.2 | 15.6 | 18.9 | 2799 |
| South | 2010 | 17.6 | 15.5 | 19.9 | 2511 |
| South | 2013 | 18.8 | 17.1 | 20.6 | 2511 |
| South | 2016 | 13.4 | 12.3 | 14.7 | 2511 |
| South | 2019 | 18.4 | 16.2 | 20.8 | 2511 |
| South | 2024 | 13.1 | 11.3 | 15.3 | 2511 |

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
| 2010 | 0.503 | 0.498 | 0.36 | 0.449 | 0.516 | 0.4 | 0.432 | 0.523 | 0.465 | 510 | 695 | 949 | 0.495 | 0.523 | 0.371 | 0.858 | 2.42 | 1.64 | 3279 |
| 2013 | -0.216 | -0.394 | -0.0146 | -0.145 | -0.312 | 0.0635 | -0.205 | -0.536 | -0.0834 | 436 | 572 | 870 | 0.538 | 0.493 | 0.743 | 0.807 | 2.06 | 1.43 | 1367 |
| 2016 | -0.613 | -0.682 | -0.681 | -0.627 | -0.72 | -0.769 | -0.569 | -0.881 | -1.05 | 411 | 548 | 782 | 0.437 | 0.484 | 0.421 | 0.992 | 1.81 | 1.18 | 2115 |
| 2019 | 0.143 | 0.735 | 1.22 | 0.265 | 0.677 | 1.2 | 0.174 | 1.06 | 2.04 | 487 | 752 | 1.11e+03 | 0.493 | 0.469 | 0.51 | 0.607 | 2.65 | 1.93 | 1507 |
| 2024 | -0.27 | -0.381 | -0.359 | -0.234 | -0.325 | -0.355 | -0.313 | -0.535 | -0.62 | 434 | 587 | 837 | 0.538 | 0.583 | 0.78 | 1.25 | 2.06 | 1.34 | 3341 |

**Table A-W1_loso_all_indices.**  File `tables/W1_loso_all_indices.csv`, 38 rows.

| outcome | index | rmse | bias 2016 | bias 2024 | rmse gain pct |
|---|---|---|---|---|---|
| PFP-N | dekcv_DJFM | 0.945 | -0.15 | -0.165 | 0.837 |
| PFP-N | ai_NDJFMA | 0.948 | -0.0455 | -0.156 | 0.534 |
| PFP-N | ai_JFM | 0.949 | -0.0558 | -0.169 | 0.41 |
| PFP-N | rain_mm_DJFMA | 0.951 | -0.0942 | -0.172 | 0.174 |
| PFP-N | spei_JF | 0.951 | -0.0743 | -0.168 | 0.145 |
| PFP-N | dekcv_JFM | 0.952 | -0.199 | -0.198 | 0.121 |
| PFP-N | rain_mm_JFM | 0.952 | -0.0851 | -0.174 | 0.0735 |
| PFP-N | spei_DJFMA | 0.953 | -0.00402 | -0.149 | 0.0236 |
| PFP-N | spei_JFM | 0.953 | -0.00469 | -0.165 | 0.0145 |
| PFP-N | none | 0.953 | -0.126 | -0.177 | 0 |
| PFP-N | spi_JF | 0.953 | -0.0953 | -0.173 | -0.0562 |
| PFP-N | rain_mm_JF | 0.954 | -0.103 | -0.181 | -0.0767 |
| PFP-N | anom_JF | 0.954 | -0.0981 | -0.172 | -0.0861 |
| PFP-N | anom_JFM | 0.955 | -0.0525 | -0.166 | -0.185 |
| PFP-N | spi_JFM | 0.955 | -0.0447 | -0.171 | -0.27 |
| PFP-N | spi_DJFMA | 0.957 | -0.0484 | -0.165 | -0.442 |
| PFP-N | drydek_DJFM | 0.958 | -0.15 | -0.19 | -0.526 |
| PFP-N | anom_DJFMA | 0.958 | -0.0543 | -0.159 | -0.565 |
| PFP-N | drydek_JFM | 0.961 | -0.164 | -0.199 | -0.9 |
| Yield | ai_NDJFMA | 0.93 | -0.079 | -0.178 | 0.976 |
| Yield | ai_JFM | 0.933 | -0.0949 | -0.2 | 0.672 |
| Yield | spei_DJFMA | 0.935 | -0.0399 | -0.186 | 0.509 |
| Yield | rain_mm_DJFMA | 0.935 | -0.127 | -0.199 | 0.443 |
| Yield | spei_JFM | 0.937 | -0.0524 | -0.209 | 0.266 |
| Yield | rain_mm_JFM | 0.937 | -0.122 | -0.205 | 0.252 |
| Yield | spi_DJFMA | 0.937 | -0.0841 | -0.203 | 0.216 |
| Yield | spei_JF | 0.938 | -0.118 | -0.212 | 0.117 |
| Yield | spi_JFM | 0.939 | -0.0881 | -0.212 | 0.0776 |
| Yield | dekcv_DJFM | 0.939 | -0.197 | -0.223 | 0.0311 |
| Yield | none | 0.939 | -0.167 | -0.216 | 0 |
| Yield | rain_mm_JF | 0.939 | -0.141 | -0.217 | -0.00559 |
| Yield | anom_DJFMA | 0.94 | -0.0959 | -0.202 | -0.0198 |
| Yield | anom_JFM | 0.94 | -0.0997 | -0.209 | -0.107 |
| Yield | spi_JF | 0.941 | -0.139 | -0.219 | -0.12 |
| Yield | anom_JF | 0.941 | -0.142 | -0.218 | -0.136 |
| Yield | dekcv_JFM | 0.945 | -0.232 | -0.239 | -0.572 |
| Yield | drydek_DJFM | 0.945 | -0.182 | -0.237 | -0.59 |
| Yield | drydek_JFM | 0.949 | -0.204 | -0.243 | -1 |

**Table A-W2_index_round_fe.**  File `tables/W2_index_round_fe.csv`, 36 rows.

| outcome | index | design | b lin | p lin | b sq | p sq | p joint | dropped | eff pct | eff low | eff high | n |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | spi_JF | round FE + district FE | -0.0148 | 0.351 | -0.013 | 0.241 | 0.244 |  | -4.41 | -11.9 | 3.75 | 11609 |
| PFP-N | spi_JFM | round FE + district FE | -0.0241 | 0.275 | -0.00341 | 0.747 | 0.24 |  | -5.71 | -14.2 | 3.66 | 11609 |
| PFP-N | spi_DJFMA | round FE + district FE | -0.0263 | 0.222 | 0.00248 | 0.8 | 0.41 |  | -6.13 | -14.8 | 3.48 | 11609 |
| PFP-N | spei_JF | round FE + district FE | 0.0105 | 0.519 | -0.0224 | 0.0569 | 0.16 |  | 1.66 | -6.34 | 10.3 | 11609 |
| PFP-N | spei_JFM | round FE + district FE | 0.00811 | 0.71 | -0.0188 | 0.153 | 0.298 |  | 1.15 | -8.38 | 11.7 | 11609 |
| PFP-N | spei_DJFMA | round FE + district FE | -0.00511 | 0.823 | 0.00109 | 0.931 | 0.974 |  | -1.29 | -11.8 | 10.5 | 11609 |
| PFP-N | anom_JF | round FE + district FE | -0.0179 | 0.27 | -0.0143 | 0.141 | 0.0969 |  | -5.47 | -12.4 | 2.05 | 11609 |
| PFP-N | anom_JFM | round FE + district FE | -0.0153 | 0.504 | -0.00991 | 0.302 | 0.103 |  | -3.88 | -12.5 | 5.52 | 11609 |
| PFP-N | anom_DJFMA | round FE + district FE | -0.015 | 0.501 | -0.00575 | 0.529 | 0.336 |  | -3.6 | -12.7 | 6.49 | 11609 |
| PFP-N | rain_mm_JF | round FE + district FE | -0.0138 | 0.449 | -0.0342 | 0.000742 | 0.000507 |  | -5.41 | -13.7 | 3.73 | 11609 |
| PFP-N | rain_mm_JFM | round FE + district FE | -0.0112 | 0.615 | -0.0199 | 0.0319 | 0.00723 |  | -3.69 | -12.5 | 6 | 11609 |
| PFP-N | rain_mm_DJFMA | round FE + district FE | -0.0142 | 0.5 | -0.0171 | 0.0669 | 0.0353 |  | -4.69 | -13.6 | 5.14 | 11609 |
| PFP-N | dekcv_JFM | round FE + district FE | -0.0259 | 0.192 | -0.0656 | 3.33e-08 | 1.76e-08 |  | -5.47 | -14.6 | 4.59 | 11609 |
| PFP-N | dekcv_DJFM | round FE + district FE | -0.0535 | 0.00252 | -0.0607 | 3.31e-06 | 1.45e-07 |  | -16.3 | -23.8 | -8.12 | 11609 |
| PFP-N | drydek_JFM | round FE + district FE | 0.0149 | 0.586 | -0.0127 | 0.37 | 0.663 |  | 0.211 | -9.52 | 11 | 11609 |
| PFP-N | drydek_DJFM | round FE + district FE | 0.0192 | 0.399 | -0.00162 | 0.903 | 0.562 |  | 4.09 | -4.91 | 14 | 11609 |
| PFP-N | ai_JFM | round FE + district FE | 0.0204 | 0.334 | -0.0281 | 0.00265 | 0.00648 |  | 3.81 | -5.44 | 14 | 11609 |
| PFP-N | ai_NDJFMA | round FE + district FE | 0.00208 | 0.929 | -0.0225 | 0.0326 | 0.0358 |  | -1.72 | -11.9 | 9.67 | 11609 |
| Yield | spi_JF | round FE + district FE | -0.0256 | 0.101 | -0.0194 | 0.0667 | 0.0209 |  | -7.41 | -14.6 | 0.38 | 11609 |
| Yield | spi_JFM | round FE + district FE | -0.0311 | 0.149 | -0.00377 | 0.708 | 0.0791 |  | -7.29 | -15.5 | 1.7 | 11609 |
| Yield | spi_DJFMA | round FE + district FE | -0.0324 | 0.129 | -0.00182 | 0.849 | 0.126 |  | -7.79 | -16.3 | 1.56 | 11609 |
| Yield | spei_JF | round FE + district FE | -0.00858 | 0.602 | -0.0211 | 0.0706 | 0.0548 |  | -3.4 | -11 | 4.88 | 11609 |
| Yield | spei_JFM | round FE + district FE | -0.011 | 0.612 | -0.0148 | 0.244 | 0.142 |  | -3.33 | -12.3 | 6.6 | 11609 |
| Yield | spei_DJFMA | round FE + district FE | -0.0236 | 0.302 | 0.000295 | 0.982 | 0.467 |  | -6.04 | -16 | 5.15 | 11609 |
| Yield | anom_JF | round FE + district FE | -0.029 | 0.0694 | -0.018 | 0.0502 | 0.00739 |  | -8.32 | -15 | -1.14 | 11609 |
| Yield | anom_JFM | round FE + district FE | -0.0362 | 0.104 | -0.00399 | 0.665 | 0.0284 |  | -7.97 | -16 | 0.777 | 11609 |
| Yield | anom_DJFMA | round FE + district FE | -0.0343 | 0.115 | -0.00455 | 0.611 | 0.0512 |  | -7.84 | -16.4 | 1.58 | 11609 |
| Yield | rain_mm_JF | round FE + district FE | -0.000878 | 0.961 | -0.0381 | 9.11e-05 | 0.000197 |  | -2.3 | -10.8 | 6.96 | 11609 |
| Yield | rain_mm_JFM | round FE + district FE | 0.0137 | 0.523 | -0.0269 | 0.00306 | 0.00435 |  | 1.65 | -7.27 | 11.4 | 11609 |
| Yield | rain_mm_DJFMA | round FE + district FE | 0.0132 | 0.52 | -0.0248 | 0.0101 | 0.026 |  | 1.57 | -7.65 | 11.7 | 11609 |
| Yield | dekcv_JFM | round FE + district FE | -0.0229 | 0.25 | -0.0388 | 0.00109 | 0.00122 |  | -5.16 | -14.3 | 4.98 | 11609 |
| Yield | dekcv_DJFM | round FE + district FE | -0.0297 | 0.0926 | -0.0279 | 0.0246 | 0.0142 |  | -9.1 | -17.1 | -0.317 | 11609 |
| Yield | drydek_JFM | round FE + district FE | 0.037 | 0.211 | -0.0223 | 0.071 | 0.19 |  | 3.3 | -7.34 | 15.2 | 11609 |
| Yield | drydek_DJFM | round FE + district FE | 0.0298 | 0.251 | -0.00492 | 0.731 | 0.376 |  | 6.39 | -4.05 | 18 | 11609 |
| Yield | ai_JFM | round FE + district FE | 0.0349 | 0.1 | -0.0292 | 0.00196 | 0.00773 |  | 7.36 | -2.23 | 17.9 | 11609 |
| Yield | ai_NDJFMA | round FE + district FE | 0.0291 | 0.213 | -0.0256 | 0.0152 | 0.0485 |  | 5.16 | -5.59 | 17.1 | 11609 |

**Table A-W3_index_linear_time.**  File `tables/W3_index_linear_time.csv`, 38 rows.

| outcome | index | design | trend pct | trend low | trend high | n | b lin | p lin | b sq | p sq | p joint | dropped | eff pct | eff low | eff high |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | none | linear time + district FE | -2.42 | -3 | -1.84 | 11609 | NA | NA | NA | NA | NA | NA | NA | NA | NA |
| PFP-N | spi_JF | linear time + district FE | -2.38 | -2.97 | -1.78 | 11609 | 0.00853 | 0.569 | 0.00096 | 0.929 | 0.83 |  | 2.36 | -5.26 | 10.6 |
| PFP-N | spi_JFM | linear time + district FE | -2.37 | -3 | -1.74 | 11609 | 0.0121 | 0.544 | -0.000726 | 0.94 | 0.731 |  | 2.84 | -5.47 | 11.9 |
| PFP-N | spi_DJFMA | linear time + district FE | -2.25 | -2.85 | -1.65 | 11609 | 0.0305 | 0.106 | -0.00473 | 0.613 | 0.173 |  | 7.49 | -1.09 | 16.8 |
| PFP-N | spei_JF | linear time + district FE | -2.18 | -2.77 | -1.6 | 11609 | 0.0344 | 0.0273 | -0.0155 | 0.197 | 0.0833 |  | 8.89 | 0.717 | 17.7 |
| PFP-N | spei_JFM | linear time + district FE | -2.17 | -2.8 | -1.55 | 11609 | 0.0449 | 0.0202 | -0.0188 | 0.117 | 0.0673 |  | 10.8 | 1.57 | 20.8 |
| PFP-N | spei_DJFMA | linear time + district FE | -2.05 | -2.66 | -1.44 | 11609 | 0.0547 | 0.00407 | -0.0142 | 0.236 | 0.00825 |  | 14.8 | 4.79 | 25.9 |
| PFP-N | anom_JF | linear time + district FE | -2.37 | -2.97 | -1.77 | 11609 | 0.00666 | 0.666 | -0.00371 | 0.703 | 0.881 |  | 1.37 | -5.69 | 8.96 |
| PFP-N | anom_JFM | linear time + district FE | -2.33 | -2.96 | -1.69 | 11609 | 0.0204 | 0.33 | -0.00661 | 0.459 | 0.621 |  | 4.28 | -4.15 | 13.5 |
| PFP-N | anom_DJFMA | linear time + district FE | -2.18 | -2.78 | -1.58 | 11609 | 0.042 | 0.0326 | -0.0115 | 0.193 | 0.0869 |  | 10 | 0.87 | 20 |
| PFP-N | rain_mm_JF | linear time + district FE | -2.37 | -2.96 | -1.78 | 11609 | 0.0105 | 0.553 | -0.0233 | 0.0238 | 0.076 |  | 1.51 | -7.09 | 10.9 |
| PFP-N | rain_mm_JFM | linear time + district FE | -2.34 | -2.94 | -1.73 | 11609 | 0.0241 | 0.255 | -0.0158 | 0.0835 | 0.222 |  | 4.79 | -4.17 | 14.6 |
| PFP-N | rain_mm_DJFMA | linear time + district FE | -2.28 | -2.87 | -1.7 | 11609 | 0.034 | 0.0729 | -0.0177 | 0.0576 | 0.125 |  | 7.6 | -1.26 | 17.3 |
| PFP-N | dekcv_JFM | linear time + district FE | -2.47 | -3.08 | -1.86 | 11609 | 0.0149 | 0.456 | -0.0762 | 4.04e-12 | 3.47e-11 |  | 5.23 | -4.96 | 16.5 |
| PFP-N | dekcv_DJFM | linear time + district FE | -1.81 | -2.4 | -1.23 | 11609 | -0.0429 | 0.00839 | -0.0762 | 8.09e-09 | 7.83e-10 |  | -14.7 | -21.7 | -7.06 |
| PFP-N | drydek_JFM | linear time + district FE | -2.55 | -3.16 | -1.93 | 11609 | 0.0282 | 0.247 | -0.0102 | 0.451 | 0.509 |  | 4.58 | -4.51 | 14.5 |
| PFP-N | drydek_DJFM | linear time + district FE | -2.5 | -3.07 | -1.93 | 11609 | 0.0189 | 0.356 | -0.00969 | 0.421 | 0.629 |  | 3.88 | -4.29 | 12.7 |
| PFP-N | ai_JFM | linear time + district FE | -2.19 | -2.79 | -1.59 | 11609 | 0.0558 | 0.00499 | -0.0281 | 0.00181 | 0.00487 |  | 12.8 | 3.4 | 23.1 |
| PFP-N | ai_NDJFMA | linear time + district FE | -2.14 | -2.74 | -1.54 | 11609 | 0.0609 | 0.00204 | -0.0338 | 0.00139 | 0.00248 |  | 13.4 | 3.68 | 23.9 |
| Yield | none | linear time + district FE | -2.44 | -3.03 | -1.84 | 11609 | NA | NA | NA | NA | NA | NA | NA | NA | NA |
| Yield | spi_JF | linear time + district FE | -2.44 | -3.04 | -1.84 | 11609 | -0.00469 | 0.749 | -0.0111 | 0.3 | 0.496 |  | -1.71 | -8.87 | 6.01 |
| Yield | spi_JFM | linear time + district FE | -2.44 | -3.09 | -1.8 | 11609 | -0.00299 | 0.879 | -0.00259 | 0.782 | 0.847 |  | -0.857 | -8.82 | 7.8 |
| Yield | spi_DJFMA | linear time + district FE | -2.26 | -2.88 | -1.65 | 11609 | 0.0251 | 0.19 | -0.0128 | 0.182 | 0.365 |  | 5.52 | -2.98 | 14.8 |
| Yield | spei_JF | linear time + district FE | -2.27 | -2.86 | -1.68 | 11609 | 0.0164 | 0.299 | -0.0224 | 0.0664 | 0.184 |  | 3.3 | -4.48 | 11.7 |
| Yield | spei_JFM | linear time + district FE | -2.28 | -2.91 | -1.65 | 11609 | 0.0241 | 0.214 | -0.0201 | 0.0941 | 0.244 |  | 5.16 | -3.6 | 14.7 |
| Yield | spei_DJFMA | linear time + district FE | -2.1 | -2.72 | -1.48 | 11609 | 0.0427 | 0.0286 | -0.0219 | 0.0854 | 0.0885 |  | 10.9 | 0.968 | 21.8 |
| Yield | anom_JF | linear time + district FE | -2.44 | -3.04 | -1.82 | 11609 | -0.00665 | 0.661 | -0.0128 | 0.18 | 0.272 |  | -2.65 | -9.32 | 4.5 |
| Yield | anom_JFM | linear time + district FE | -2.46 | -3.1 | -1.81 | 11609 | -0.00695 | 0.735 | -0.00177 | 0.838 | 0.733 |  | -1.64 | -9.47 | 6.87 |
| Yield | anom_DJFMA | linear time + district FE | -2.26 | -2.87 | -1.65 | 11609 | 0.0254 | 0.193 | -0.0134 | 0.135 | 0.318 |  | 5.77 | -2.97 | 15.3 |
| Yield | rain_mm_JF | linear time + district FE | -2.35 | -2.96 | -1.75 | 11609 | 0.0181 | 0.294 | -0.0332 | 0.00108 | 0.00477 |  | 3.02 | -5.52 | 12.3 |
| Yield | rain_mm_JFM | linear time + district FE | -2.32 | -2.94 | -1.7 | 11609 | 0.0319 | 0.123 | -0.0233 | 0.00922 | 0.0326 |  | 6.26 | -2.66 | 16 |
| Yield | rain_mm_DJFMA | linear time + district FE | -2.23 | -2.83 | -1.63 | 11609 | 0.0484 | 0.0109 | -0.0285 | 0.00374 | 0.0099 |  | 10.7 | 1.6 | 20.6 |
| Yield | dekcv_JFM | linear time + district FE | -2.53 | -3.16 | -1.9 | 11609 | 0.0317 | 0.128 | -0.0557 | 7.2e-08 | 3.08e-07 |  | 9.55 | -1.48 | 21.8 |
| Yield | dekcv_DJFM | linear time + district FE | -2.08 | -2.67 | -1.49 | 11609 | -0.0187 | 0.245 | -0.053 | 3.4e-05 | 5.26e-05 |  | -7.75 | -15.2 | 0.306 |
| Yield | drydek_JFM | linear time + district FE | -2.72 | -3.32 | -2.1 | 11609 | 0.0619 | 0.0159 | -0.023 | 0.0502 | 0.053 |  | 10.1 | 0.168 | 21.1 |
| Yield | drydek_DJFM | linear time + district FE | -2.59 | -3.16 | -2.02 | 11609 | 0.0357 | 0.119 | -0.017 | 0.18 | 0.276 |  | 7.48 | -1.91 | 17.8 |
| Yield | ai_JFM | linear time + district FE | -2.18 | -2.79 | -1.57 | 11609 | 0.0615 | 0.00218 | -0.0326 | 0.000522 | 0.00152 |  | 14.1 | 4.55 | 24.6 |
| Yield | ai_NDJFMA | linear time + district FE | -2.12 | -2.72 | -1.51 | 11609 | 0.0687 | 0.00054 | -0.0388 | 0.000356 | 0.000601 |  | 15.1 | 5.32 | 25.8 |

**Table A-W3_pairs.**  File `tables/W3_pairs.csv`, 306 rows.

| outcome | index 1 | index 2 | p joint 1 | p joint 2 | trend pct | trend low | trend high | resid 2016 | resid 2024 | r2 within |
|---|---|---|---|---|---|---|---|---|---|---|
| PFP-N | spi_DJFMA | spei_DJFMA | 1.68e-10 | 1.9e-11 | -1.93 | -2.53 | -1.33 | -4.29 | 1.38 | 0.0315 |
| PFP-N | spei_DJFMA | anom_DJFMA | 9.87e-06 | 6.74e-05 | -1.96 | -2.56 | -1.35 | -4.79 | 0.944 | 0.0271 |
| PFP-N | spei_JFM | anom_JFM | 1.76e-06 | 3.18e-05 | -2.1 | -2.71 | -1.48 | -6.26 | 0.0364 | 0.027 |
| PFP-N | spi_JFM | spei_JFM | 1.06e-09 | 4.59e-11 | -2.05 | -2.64 | -1.45 | -6.38 | -0.0456 | 0.032 |
| PFP-N | rain_mm_DJFMA | ai_NDJFMA | 0.00138 | 4.43e-05 | -2.01 | -2.62 | -1.4 | -5.52 | 1.98 | 0.0269 |
| PFP-N | spei_DJFMA | drydek_DJFM | 0.00211 | 0.165 | -2.17 | -2.78 | -1.56 | -6.06 | 2.28 | 0.0245 |
| PFP-N | spei_JF | anom_JF | 1.74e-10 | 3.19e-09 | -2.4 | -2.99 | -1.8 | -8.3 | -0.0469 | 0.0299 |
| PFP-N | rain_mm_JFM | ai_JFM | 0.00614 | 0.000369 | -2.11 | -2.69 | -1.53 | -8.05 | 0.801 | 0.0273 |
| PFP-N | spei_DJFMA | rain_mm_DJFMA | 0.000389 | 0.00627 | -2 | -2.6 | -1.39 | -6.99 | 2 | 0.0251 |
| PFP-N | spei_DJFMA | drydek_JFM | 0.00231 | 0.258 | -2.25 | -2.89 | -1.6 | -6.45 | 2.69 | 0.0245 |
| PFP-N | spei_JFM | rain_mm_JFM | 0.00146 | 0.00691 | -2.09 | -2.7 | -1.47 | -7.87 | 1.36 | 0.0246 |
| PFP-N | spei_DJFMA | anom_JFM | 1.88e-05 | 0.000567 | -2.02 | -2.61 | -1.42 | -7.1 | 2.21 | 0.0264 |
| PFP-N | spei_DJFMA | rain_mm_JFM | 3.01e-05 | 0.000678 | -1.99 | -2.58 | -1.39 | -7.15 | 2.18 | 0.026 |
| PFP-N | drydek_DJFM | ai_NDJFMA | 0.206 | 0.00101 | -2.25 | -2.83 | -1.66 | -7.38 | 1.95 | 0.025 |
| PFP-N | spei_JFM | drydek_JFM | 0.0336 | 0.311 | -2.34 | -2.99 | -1.69 | -7.33 | 2.1 | 0.0238 |
| PFP-N | spei_JFM | drydek_DJFM | 0.0527 | 0.444 | -2.28 | -2.89 | -1.66 | -7.69 | 1.81 | 0.0235 |
| PFP-N | drydek_JFM | ai_NDJFMA | 0.358 | 0.00169 | -2.28 | -2.9 | -1.65 | -7.32 | 2.22 | 0.0248 |
| PFP-N | spei_JF | ai_NDJFMA | 0.599 | 0.0128 | -2.06 | -2.65 | -1.47 | -7.72 | 1.83 | 0.0245 |
| PFP-N | spei_JFM | spei_DJFMA | 0.0238 | 0.0034 | -2.11 | -2.72 | -1.5 | -7.25 | 2.35 | 0.0248 |
| PFP-N | spei_DJFMA | rain_mm_JF | 5.12e-06 | 8.76e-05 | -2.1 | -2.71 | -1.49 | -6.82 | 2.8 | 0.0268 |
| PFP-N | spei_JFM | ai_NDJFMA | 0.79 | 0.0162 | -2.1 | -2.72 | -1.47 | -7.8 | 1.85 | 0.0244 |
| PFP-N | spei_JF | spei_DJFMA | 0.124 | 0.00776 | -2.02 | -2.62 | -1.41 | -6.88 | 2.78 | 0.0245 |
| PFP-N | drydek_JFM | ai_JFM | 0.392 | 0.0045 | -2.32 | -2.95 | -1.69 | -7.94 | 1.72 | 0.0246 |
| PFP-N | spei_DJFMA | ai_JFM | 0.0173 | 0.00474 | -2.09 | -2.69 | -1.49 | -7.83 | 2.06 | 0.0253 |
| PFP-N | spei_DJFMA | ai_NDJFMA | 0.132 | 0.0124 | -2.09 | -2.7 | -1.48 | -7.73 | 2.2 | 0.0249 |
| PFP-N | rain_mm_JFM | ai_NDJFMA | 0.0443 | 0.000848 | -2.05 | -2.63 | -1.47 | -7.68 | 2.3 | 0.0258 |
| PFP-N | drydek_DJFM | ai_JFM | 0.41 | 0.00432 | -2.28 | -2.87 | -1.7 | -8.47 | 1.51 | 0.0245 |
| PFP-N | spei_JFM | dekcv_DJFM | 0.642 | 2.73e-08 | -1.74 | -2.35 | -1.12 | -7.94 | 2.05 | 0.0298 |
| PFP-N | spei_JF | rain_mm_JF | 3.49e-05 | 5.02e-05 | -2.2 | -2.78 | -1.62 | -8.94 | 1.11 | 0.0262 |
| PFP-N | dekcv_DJFM | ai_NDJFMA | 1.9e-07 | 0.157 | -1.72 | -2.31 | -1.13 | -8.2 | 1.99 | 0.0303 |
| PFP-N | spei_JFM | rain_mm_JF | 0.000294 | 0.000441 | -2.24 | -2.86 | -1.62 | -8.02 | 2.18 | 0.0255 |
| PFP-N | ai_JFM | ai_NDJFMA | 0.503 | 0.302 | -2.12 | -2.72 | -1.52 | -8.27 | 1.94 | 0.0245 |
| PFP-N | spei_JF | spei_JFM | 0.588 | 0.321 | -2.14 | -2.74 | -1.53 | -8.19 | 2.05 | 0.0234 |
| PFP-N | spei_DJFMA | anom_JF | 1.88e-05 | 0.00247 | -2.13 | -2.74 | -1.52 | -6.84 | 3.4 | 0.0259 |
| PFP-N | rain_mm_DJFMA | ai_JFM | 0.232 | 0.00384 | -2.23 | -2.82 | -1.63 | -8.82 | 1.43 | 0.0245 |
| PFP-N | spi_JF | spei_JF | 7.77e-09 | 1.23e-09 | -2.19 | -2.81 | -1.57 | -8.58 | 1.67 | 0.0321 |
| PFP-N | spei_JFM | anom_DJFMA | 0.321 | 0.761 | -2.18 | -2.79 | -1.56 | -8.17 | 2.09 | 0.0232 |
| PFP-N | spei_JFM | rain_mm_DJFMA | 0.139 | 0.295 | -2.15 | -2.78 | -1.53 | -8.56 | 1.7 | 0.0234 |
| PFP-N | spei_DJFMA | dekcv_DJFM | 0.421 | 6.61e-08 | -1.77 | -2.39 | -1.15 | -7.82 | 2.46 | 0.03 |
| PFP-N | spi_JFM | spei_DJFMA | 0.000661 | 8.35e-06 | -2.05 | -2.65 | -1.45 | -7.48 | 2.81 | 0.0266 |
| PFP-N | spei_JF | ai_JFM | 0.942 | 0.0363 | -2.16 | -2.75 | -1.57 | -8.81 | 1.54 | 0.0241 |
| PFP-N | spi_DJFMA | spei_JFM | 0.0463 | 0.0161 | -2.27 | -2.88 | -1.66 | -8.4 | 1.95 | 0.0238 |
| PFP-N | dekcv_DJFM | ai_JFM | 1.15e-07 | 0.123 | -1.72 | -2.31 | -1.12 | -8.59 | 1.77 | 0.0304 |
| PFP-N | rain_mm_JF | ai_NDJFMA | 0.00116 | 9.57e-05 | -2.19 | -2.78 | -1.59 | -7.74 | 2.74 | 0.0267 |
| PFP-N | spei_JF | dekcv_DJFM | 0.512 | 9.56e-09 | -1.68 | -2.28 | -1.08 | -8.51 | 2.03 | 0.0299 |
| PFP-N | spei_JFM | anom_JF | 0.000209 | 0.00502 | -2.3 | -2.92 | -1.68 | -7.93 | 2.66 | 0.0247 |
| PFP-N | spei_JFM | ai_JFM | 0.666 | 0.0172 | -2.18 | -2.8 | -1.55 | -8.85 | 1.75 | 0.0242 |
| PFP-N | anom_DJFMA | drydek_DJFM | 0.038 | 0.316 | -2.3 | -2.89 | -1.7 | -8.1 | 2.56 | 0.0234 |
| PFP-N | dekcv_DJFM | drydek_JFM | 2.04e-11 | 0.0277 | -1.88 | -2.47 | -1.29 | -8.04 | 2.67 | 0.0313 |
| PFP-N | spi_JF | spei_DJFMA | 0.0139 | 9.87e-05 | -2.13 | -2.75 | -1.52 | -7.15 | 3.6 | 0.0252 |
| PFP-N | spei_JF | rain_mm_JFM | 0.0706 | 0.157 | -2.17 | -2.75 | -1.58 | -9.61 | 1.24 | 0.0234 |
| PFP-N | anom_JFM | ai_NDJFMA | 0.712 | 0.0021 | -2.17 | -2.8 | -1.54 | -8.7 | 2.2 | 0.0245 |
| PFP-N | anom_DJFMA | dekcv_DJFM | 0.84 | 1.44e-08 | -1.76 | -2.36 | -1.15 | -8.58 | 2.33 | 0.0297 |
| PFP-N | anom_DJFMA | ai_NDJFMA | 0.705 | 0.0061 | -2.18 | -2.79 | -1.57 | -8.62 | 2.3 | 0.0244 |
| PFP-N | spei_JF | anom_DJFMA | 0.346 | 0.319 | -2.12 | -2.71 | -1.52 | -8.5 | 2.42 | 0.0233 |
| PFP-N | anom_JF | ai_NDJFMA | 0.21 | 0.000714 | -2.2 | -2.8 | -1.59 | -8.46 | 2.47 | 0.0249 |
| PFP-N | spei_JF | rain_mm_DJFMA | 0.274 | 0.423 | -2.15 | -2.74 | -1.56 | -9.27 | 1.69 | 0.0232 |
| PFP-N | rain_mm_JF | ai_JFM | 1.74e-05 | 2.22e-06 | -2.38 | -2.98 | -1.78 | -8.47 | 2.54 | 0.0279 |
| PFP-N | spi_JF | spei_JFM | 0.025 | 0.000893 | -2.28 | -2.9 | -1.65 | -8.15 | 2.87 | 0.0242 |
| PFP-N | spei_JF | drydek_DJFM | 0.106 | 0.83 | -2.26 | -2.84 | -1.69 | -9.16 | 1.88 | 0.0231 |
| PFP-N | spi_DJFMA | drydek_DJFM | 0.0836 | 0.32 | -2.37 | -2.96 | -1.77 | -8.41 | 2.66 | 0.0232 |
| PFP-N | anom_DJFMA | ai_JFM | 0.19 | 0.0056 | -2.21 | -2.82 | -1.61 | -9.01 | 2.12 | 0.0245 |
| PFP-N | spei_JF | drydek_JFM | 0.0965 | 0.661 | -2.33 | -2.96 | -1.69 | -9.1 | 2.07 | 0.0232 |
| PFP-N | spi_JF | ai_NDJFMA | 0.439 | 0.0013 | -2.19 | -2.79 | -1.59 | -8.63 | 2.54 | 0.0246 |
| PFP-N | anom_DJFMA | drydek_JFM | 0.0389 | 0.341 | -2.35 | -2.99 | -1.71 | -8.34 | 2.89 | 0.0234 |
| PFP-N | spei_JF | anom_JFM | 0.135 | 0.84 | -2.19 | -2.8 | -1.58 | -9.59 | 1.69 | 0.023 |
| PFP-N | spei_DJFMA | dekcv_JFM | 0.0517 | 1.89e-10 | -2.2 | -2.85 | -1.54 | -8.1 | 3.19 | 0.0314 |
| PFP-N | spi_DJFMA | spei_JF | 0.33 | 0.197 | -2.17 | -2.76 | -1.56 | -8.87 | 2.49 | 0.0233 |
| PFP-N | anom_JFM | dekcv_DJFM | 0.871 | 4.35e-09 | -1.78 | -2.41 | -1.16 | -9.19 | 2.25 | 0.0297 |
| PFP-N | rain_mm_JFM | dekcv_DJFM | 0.274 | 3.97e-09 | -1.77 | -2.36 | -1.17 | -9.51 | 1.99 | 0.03 |
| PFP-N | rain_mm_DJFMA | dekcv_DJFM | 0.575 | 8.05e-09 | -1.78 | -2.36 | -1.19 | -9.36 | 2.15 | 0.0298 |
| PFP-N | spi_DJFMA | dekcv_DJFM | 0.711 | 6.26e-09 | -1.84 | -2.44 | -1.23 | -9 | 2.6 | 0.0298 |
| PFP-N | rain_mm_JF | dekcv_DJFM | 0.0491 | 1.01e-09 | -1.79 | -2.39 | -1.2 | -9.64 | 1.97 | 0.0306 |
| PFP-N | anom_JF | ai_JFM | 0.092 | 0.000486 | -2.34 | -2.95 | -1.73 | -9.53 | 2.13 | 0.0249 |
| PFP-N | spi_DJFMA | ai_JFM | 0.19 | 0.00198 | -2.26 | -2.86 | -1.66 | -9.61 | 2.07 | 0.0245 |
| PFP-N | spi_DJFMA | ai_NDJFMA | 0.387 | 0.002 | -2.24 | -2.85 | -1.64 | -9.26 | 2.41 | 0.0246 |
| PFP-N | anom_JFM | ai_JFM | 0.331 | 0.00161 | -2.28 | -2.91 | -1.65 | -9.77 | 1.92 | 0.0245 |
| PFP-N | spi_DJFMA | drydek_JFM | 0.0715 | 0.298 | -2.43 | -3.06 | -1.79 | -8.68 | 3.01 | 0.0233 |
| PFP-N | spi_JFM | ai_NDJFMA | 0.445 | 0.00108 | -2.21 | -2.83 | -1.58 | -9.25 | 2.5 | 0.0247 |
| PFP-N | spi_JF | dekcv_DJFM | 0.975 | 2.31e-09 | -1.82 | -2.42 | -1.22 | -9.38 | 2.45 | 0.0297 |
| PFP-N | anom_DJFMA | rain_mm_DJFMA | 0.0492 | 0.0634 | -2.17 | -2.78 | -1.57 | -9.35 | 2.48 | 0.0235 |
| PFP-N | rain_mm_DJFMA | drydek_DJFM | 0.0854 | 0.415 | -2.39 | -2.96 | -1.81 | -9.56 | 2.28 | 0.0231 |
| PFP-N | spei_JFM | dekcv_JFM | 0.28 | 1.3e-10 | -2.31 | -2.96 | -1.66 | -9.06 | 2.81 | 0.0308 |
| PFP-N | spi_JFM | dekcv_DJFM | 0.96 | 2.76e-09 | -1.83 | -2.45 | -1.21 | -9.36 | 2.54 | 0.0297 |
| PFP-N | dekcv_JFM | ai_NDJFMA | 5.51e-10 | 0.0218 | -2.25 | -2.87 | -1.62 | -9.09 | 2.8 | 0.0318 |
| PFP-N | anom_JF | dekcv_DJFM | 0.75 | 1.7e-09 | -1.81 | -2.42 | -1.2 | -9.54 | 2.38 | 0.0298 |
| PFP-N | rain_mm_DJFMA | drydek_JFM | 0.103 | 0.404 | -2.42 | -3.03 | -1.8 | -9.48 | 2.52 | 0.0232 |
| PFP-N | spi_JFM | spei_JF | 0.727 | 0.109 | -2.22 | -2.83 | -1.61 | -9.96 | 2.05 | 0.0231 |
| PFP-N | anom_DJFMA | rain_mm_JFM | 0.00141 | 0.0045 | -2.18 | -2.77 | -1.58 | -9.4 | 2.62 | 0.0242 |
| PFP-N | anom_DJFMA | rain_mm_JF | 0.000221 | 0.000562 | -2.25 | -2.85 | -1.64 | -8.91 | 3.11 | 0.0251 |
| PFP-N | spi_JF | ai_JFM | 0.152 | 0.000757 | -2.31 | -2.92 | -1.7 | -9.73 | 2.31 | 0.0248 |
| PFP-N | anom_JFM | anom_DJFMA | 0.0201 | 0.00281 | -2.19 | -2.79 | -1.59 | -9.29 | 2.8 | 0.024 |
| PFP-N | rain_mm_JFM | drydek_JFM | 0.232 | 0.444 | -2.47 | -3.09 | -1.84 | -9.84 | 2.32 | 0.0229 |
| PFP-N | spi_DJFMA | rain_mm_JF | 0.00256 | 0.00148 | -2.29 | -2.89 | -1.68 | -9.3 | 2.89 | 0.0246 |
| PFP-N | anom_JFM | drydek_DJFM | 0.531 | 0.546 | -2.43 | -3.05 | -1.8 | -9.73 | 2.5 | 0.0225 |
| PFP-N | anom_JFM | drydek_JFM | 0.405 | 0.375 | -2.47 | -3.13 | -1.81 | -9.52 | 2.74 | 0.0228 |
| PFP-N | spi_DJFMA | rain_mm_JFM | 0.0151 | 0.0137 | -2.22 | -2.81 | -1.63 | -9.75 | 2.51 | 0.0238 |
| PFP-N | rain_mm_JFM | drydek_DJFM | 0.246 | 0.617 | -2.43 | -3.01 | -1.84 | -10.2 | 2.12 | 0.0227 |
| PFP-N | spi_DJFMA | rain_mm_DJFMA | 0.203 | 0.0804 | -2.24 | -2.84 | -1.63 | -9.86 | 2.48 | 0.0232 |
| PFP-N | spi_DJFMA | anom_JFM | 0.0129 | 0.0285 | -2.24 | -2.84 | -1.64 | -9.78 | 2.57 | 0.0236 |
| PFP-N | anom_DJFMA | dekcv_JFM | 0.159 | 5.9e-11 | -2.25 | -2.89 | -1.6 | -9.28 | 3.18 | 0.0309 |
| PFP-N | spi_JF | anom_JF | 0.0198 | 0.0164 | -2.32 | -2.93 | -1.7 | -10.6 | 1.87 | 0.0233 |
| PFP-N | dekcv_JFM | ai_JFM | 1.81e-09 | 0.0916 | -2.32 | -2.94 | -1.7 | -9.99 | 2.59 | 0.0312 |
| PFP-N | anom_JFM | rain_mm_DJFMA | 0.97 | 0.163 | -2.28 | -2.9 | -1.65 | -10.3 | 2.38 | 0.0227 |
| PFP-N | spi_JFM | drydek_DJFM | 0.564 | 0.52 | -2.47 | -3.09 | -1.85 | -10 | 2.7 | 0.0225 |
| PFP-N | spi_JFM | spi_DJFMA | 0.0381 | 0.00722 | -2.29 | -2.89 | -1.68 | -9.82 | 2.91 | 0.0236 |
| PFP-N | anom_JF | anom_DJFMA | 0.0611 | 0.00344 | -2.25 | -2.86 | -1.64 | -9.13 | 3.6 | 0.0238 |
| PFP-N | spi_JFM | ai_JFM | 0.0826 | 0.000306 | -2.32 | -2.94 | -1.68 | -10.5 | 2.19 | 0.0249 |
| PFP-N | spi_JF | anom_DJFMA | 0.289 | 0.0193 | -2.24 | -2.85 | -1.62 | -9.29 | 3.45 | 0.0233 |
| PFP-N | spi_JFM | drydek_JFM | 0.436 | 0.358 | -2.52 | -3.17 | -1.86 | -9.81 | 2.94 | 0.0227 |
| PFP-N | dekcv_DJFM | drydek_DJFM | 1.6e-13 | 0.000758 | -1.84 | -2.4 | -1.26 | -10.3 | 2.54 | 0.0325 |
| PFP-N | rain_mm_JF | drydek_DJFM | 0.136 | 0.903 | -2.42 | -2.99 | -1.84 | -10.8 | 2.04 | 0.0229 |
| PFP-N | spi_DJFMA | anom_JF | 0.0133 | 0.0897 | -2.3 | -2.91 | -1.69 | -9.46 | 3.4 | 0.0234 |
| PFP-N | spi_DJFMA | anom_DJFMA | 0.182 | 0.0544 | -2.22 | -2.82 | -1.61 | -10 | 2.87 | 0.0232 |
| PFP-N | spi_DJFMA | dekcv_JFM | 0.262 | 3.55e-11 | -2.33 | -2.97 | -1.69 | -9.51 | 3.4 | 0.0308 |
| PFP-N | spi_JFM | anom_DJFMA | 0.203 | 0.0198 | -2.19 | -2.79 | -1.58 | -9.72 | 3.21 | 0.0235 |
| PFP-N | rain_mm_JF | drydek_JFM | 0.139 | 0.771 | -2.45 | -3.07 | -1.84 | -10.8 | 2.17 | 0.023 |
| PFP-N | anom_JFM | rain_mm_JFM | 0.173 | 0.0522 | -2.31 | -2.95 | -1.68 | -10.6 | 2.4 | 0.023 |
| PFP-N | rain_mm_JFM | rain_mm_DJFMA | 0.183 | 0.136 | -2.27 | -2.85 | -1.7 | -10.5 | 2.5 | 0.0233 |
| PFP-N | spi_JF | spi_DJFMA | 0.308 | 0.0492 | -2.3 | -2.91 | -1.68 | -9.59 | 3.42 | 0.023 |
| PFP-N | anom_JF | rain_mm_JF | 0.0312 | 0.000917 | -2.39 | -2.99 | -1.79 | -10.9 | 2.08 | 0.0238 |
| PFP-N | spi_JF | rain_mm_JF | 0.0114 | 0.000202 | -2.37 | -2.97 | -1.77 | -11 | 2.04 | 0.0242 |
| PFP-N | anom_JFM | rain_mm_JF | 0.0245 | 0.00353 | -2.38 | -3.01 | -1.75 | -10.3 | 2.78 | 0.0238 |
| PFP-N | spi_JF | rain_mm_JFM | 0.669 | 0.152 | -2.33 | -2.93 | -1.73 | -10.9 | 2.14 | 0.0226 |
| PFP-N | dekcv_JFM | dekcv_DJFM | 0.000521 | 0.0171 | -2.07 | -2.6 | -1.53 | -9.33 | 3.76 | 0.0322 |
| PFP-N | anom_JF | rain_mm_JFM | 0.981 | 0.262 | -2.35 | -2.95 | -1.75 | -10.9 | 2.24 | 0.0225 |
| PFP-N | spi_JF | drydek_DJFM | 0.733 | 0.587 | -2.49 | -3.07 | -1.91 | -10.5 | 2.64 | 0.0224 |
| PFP-N | anom_JF | rain_mm_DJFMA | 0.718 | 0.0991 | -2.32 | -2.92 | -1.71 | -10.6 | 2.6 | 0.0228 |
| PFP-N | spi_JF | rain_mm_DJFMA | 0.92 | 0.12 | -2.31 | -2.91 | -1.71 | -10.6 | 2.56 | 0.0228 |
| PFP-N | spi_JF | anom_JFM | 0.966 | 0.658 | -2.34 | -2.97 | -1.7 | -10.6 | 2.67 | 0.0223 |
| PFP-N | anom_JF | drydek_DJFM | 0.927 | 0.682 | -2.48 | -3.06 | -1.89 | -10.7 | 2.58 | 0.0223 |
| PFP-N | spei_JF | dekcv_JFM | 0.392 | 4.11e-10 | -2.3 | -2.93 | -1.67 | -10.4 | 2.84 | 0.0307 |
| PFP-N | rain_mm_JF | rain_mm_DJFMA | 0.00376 | 0.00583 | -2.38 | -2.98 | -1.78 | -10.2 | 3.09 | 0.0244 |
| PFP-N | rain_mm_JF | rain_mm_JFM | 0.0119 | 0.0498 | -2.45 | -3.04 | -1.85 | -10.6 | 2.79 | 0.0236 |
| PFP-N | spi_JF | drydek_JFM | 0.611 | 0.415 | -2.54 | -3.17 | -1.92 | -10.5 | 2.88 | 0.0226 |
| PFP-N | spi_JFM | rain_mm_DJFMA | 0.764 | 0.091 | -2.32 | -2.94 | -1.69 | -10.9 | 2.61 | 0.0228 |
| PFP-N | spi_JFM | rain_mm_JF | 0.0548 | 0.0049 | -2.4 | -3.02 | -1.77 | -10.7 | 2.76 | 0.0237 |
| PFP-N | anom_JF | anom_JFM | 0.51 | 0.317 | -2.37 | -3 | -1.74 | -10.5 | 2.98 | 0.0224 |
| PFP-N | anom_JF | drydek_JFM | 0.871 | 0.525 | -2.53 | -3.16 | -1.89 | -10.7 | 2.8 | 0.0224 |
| PFP-N | drydek_JFM | drydek_DJFM | 0.691 | 0.944 | -2.54 | -3.13 | -1.94 | -10.8 | 2.82 | 0.0224 |
| PFP-N | rain_mm_DJFMA | dekcv_JFM | 0.222 | 7.12e-11 | -2.36 | -2.97 | -1.75 | -10.6 | 3 | 0.0308 |
| PFP-N | spi_JFM | rain_mm_JFM | 0.264 | 0.0488 | -2.35 | -2.98 | -1.72 | -11.1 | 2.52 | 0.0229 |
| PFP-N | spi_JF | spi_JFM | 0.961 | 0.8 | -2.38 | -3 | -1.75 | -10.8 | 2.89 | 0.0222 |
| PFP-N | anom_JFM | dekcv_JFM | 0.764 | 4.17e-11 | -2.4 | -3.06 | -1.75 | -10.6 | 3.16 | 0.0304 |
| PFP-N | spi_JFM | anom_JF | 0.351 | 0.459 | -2.39 | -3.01 | -1.77 | -10.8 | 3.09 | 0.0224 |
| PFP-N | rain_mm_JFM | dekcv_JFM | 0.252 | 5.48e-11 | -2.41 | -3.03 | -1.79 | -11.1 | 2.87 | 0.0307 |
| PFP-N | spi_JFM | dekcv_JFM | 0.833 | 2.9e-11 | -2.44 | -3.09 | -1.78 | -10.7 | 3.38 | 0.0304 |
| PFP-N | spi_JFM | anom_JFM | 0.206 | 0.119 | -2.33 | -2.96 | -1.69 | -11.3 | 2.86 | 0.0226 |
| PFP-N | rain_mm_JF | dekcv_JFM | 0.0241 | 3.84e-11 | -2.43 | -3.05 | -1.81 | -11.7 | 2.75 | 0.0313 |
| PFP-N | dekcv_JFM | drydek_JFM | 1.11e-11 | 0.135 | -2.56 | -3.16 | -1.96 | -11.1 | 3.48 | 0.0313 |
| PFP-N | spi_JF | dekcv_JFM | 0.989 | 4.08e-11 | -2.46 | -3.09 | -1.83 | -11.2 | 3.38 | 0.0303 |
| PFP-N | anom_JF | dekcv_JFM | 0.821 | 4.87e-11 | -2.45 | -3.09 | -1.8 | -11.5 | 3.29 | 0.0304 |
| PFP-N | dekcv_JFM | drydek_DJFM | 3.47e-11 | 0.505 | -2.57 | -3.13 | -2 | -11.6 | 3.31 | 0.0307 |
| Yield | drydek_JFM | ai_NDJFMA | 0.0299 | 0.000222 | -2.4 | -3.02 | -1.78 | -9.33 | -0.083 | 0.0353 |
| Yield | rain_mm_DJFMA | ai_NDJFMA | 0.0212 | 0.00076 | -1.99 | -2.61 | -1.37 | -9.11 | -0.636 | 0.0349 |
| Yield | drydek_DJFM | ai_NDJFMA | 0.051 | 0.000116 | -2.29 | -2.88 | -1.71 | -9.56 | -0.579 | 0.0348 |
| Yield | spi_DJFMA | spei_DJFMA | 9.23e-06 | 5.66e-06 | -2.02 | -2.63 | -1.4 | -9.17 | -0.978 | 0.0357 |
| Yield | spei_DJFMA | drydek_DJFM | 0.0331 | 0.135 | -2.26 | -2.88 | -1.64 | -9.82 | -0.355 | 0.0324 |
| Yield | spei_DJFMA | drydek_JFM | 0.0352 | 0.0422 | -2.42 | -3.06 | -1.78 | -9.98 | 0.216 | 0.0332 |
| Yield | spei_DJFMA | anom_DJFMA | 1.48e-05 | 2.88e-05 | -2 | -2.61 | -1.39 | -8.52 | -1.7 | 0.0351 |
| Yield | rain_mm_JF | ai_NDJFMA | 6.45e-05 | 7.97e-06 | -2.16 | -2.76 | -1.55 | -10.4 | 0.152 | 0.0365 |
| Yield | dekcv_JFM | ai_NDJFMA | 4.16e-06 | 0.00399 | -2.24 | -2.88 | -1.61 | -10.6 | 0.0772 | 0.0368 |
| Yield | spei_JF | ai_NDJFMA | 0.00712 | 4.52e-05 | -2.07 | -2.66 | -1.47 | -10.6 | 0.0517 | 0.0347 |
| Yield | drydek_JFM | ai_JFM | 0.0419 | 0.00114 | -2.46 | -3.08 | -1.84 | -10.1 | -0.65 | 0.0348 |
| Yield | rain_mm_JFM | ai_NDJFMA | 0.0101 | 0.000285 | -2 | -2.59 | -1.42 | -10.5 | -0.307 | 0.0353 |
| Yield | spei_DJFMA | anom_JFM | 9.65e-05 | 0.000514 | -2.06 | -2.66 | -1.45 | -10.9 | -0.124 | 0.0347 |
| Yield | dekcv_DJFM | ai_NDJFMA | 0.00428 | 0.018 | -1.93 | -2.52 | -1.33 | -10.6 | -0.516 | 0.0353 |
| Yield | spei_JF | spei_DJFMA | 0.0236 | 0.00938 | -2.08 | -2.69 | -1.47 | -10.8 | 0.477 | 0.0326 |
| Yield | spei_DJFMA | rain_mm_JF | 0.0128 | 0.00123 | -2.14 | -2.76 | -1.52 | -11 | -0.292 | 0.0334 |
| Yield | anom_JF | ai_NDJFMA | 0.000126 | 7.59e-07 | -2.2 | -2.8 | -1.59 | -11.1 | 0.272 | 0.0361 |
| Yield | spei_DJFMA | dekcv_JFM | 0.243 | 1.4e-06 | -2.27 | -2.93 | -1.6 | -11 | 0.347 | 0.0352 |
| Yield | spei_JFM | drydek_JFM | 0.239 | 0.0626 | -2.56 | -3.2 | -1.91 | -11.3 | -0.0891 | 0.0326 |
| Yield | spei_JFM | spei_DJFMA | 0.025 | 0.00839 | -2.14 | -2.76 | -1.51 | -11.4 | 0.1 | 0.0325 |
| Yield | rain_mm_DJFMA | drydek_JFM | 0.00624 | 0.0384 | -2.52 | -3.13 | -1.9 | -11.4 | 0.0505 | 0.0338 |
| Yield | rain_mm_JF | ai_JFM | 6.27e-06 | 1.99e-06 | -2.37 | -2.98 | -1.75 | -11.4 | -0.0971 | 0.037 |
| Yield | ai_JFM | ai_NDJFMA | 0.245 | 0.133 | -2.09 | -2.69 | -1.48 | -11.1 | -0.466 | 0.0336 |
| Yield | spei_DJFMA | dekcv_DJFM | 0.598 | 0.000554 | -1.95 | -2.58 | -1.32 | -11.3 | -0.22 | 0.0339 |
| Yield | spei_DJFMA | anom_JF | 0.000116 | 0.000412 | -2.19 | -2.81 | -1.56 | -10.8 | 0.802 | 0.034 |
| Yield | spi_JF | ai_NDJFMA | 0.000664 | 1.78e-06 | -2.19 | -2.79 | -1.59 | -11.2 | 0.423 | 0.0356 |
| Yield | spi_DJFMA | drydek_DJFM | 0.236 | 0.215 | -2.42 | -3.02 | -1.81 | -11.5 | -0.104 | 0.0316 |
| Yield | dekcv_JFM | ai_JFM | 1.14e-05 | 0.0183 | -2.32 | -2.95 | -1.68 | -11.4 | -0.305 | 0.0362 |
| Yield | spi_JFM | spei_DJFMA | 0.002 | 0.000338 | -2.09 | -2.7 | -1.47 | -11.5 | 0.318 | 0.034 |
| Yield | spei_JFM | ai_NDJFMA | 0.0405 | 6.22e-05 | -2.13 | -2.76 | -1.51 | -11.6 | -0.245 | 0.0343 |
| Yield | anom_DJFMA | drydek_DJFM | 0.252 | 0.253 | -2.42 | -3.02 | -1.82 | -11.9 | -0.0692 | 0.0315 |
| Yield | drydek_DJFM | ai_JFM | 0.158 | 0.00137 | -2.34 | -2.93 | -1.76 | -10.9 | -1.07 | 0.0339 |
| Yield | spi_DJFMA | drydek_JFM | 0.227 | 0.0481 | -2.56 | -3.19 | -1.92 | -11.6 | 0.429 | 0.0325 |
| Yield | spi_JF | spei_DJFMA | 0.00185 | 0.00029 | -2.19 | -2.82 | -1.57 | -11 | 1.03 | 0.0334 |
| Yield | rain_mm_JFM | drydek_JFM | 0.0406 | 0.0498 | -2.6 | -3.22 | -1.97 | -11.9 | -0.174 | 0.0331 |
| Yield | spei_DJFMA | rain_mm_JFM | 0.102 | 0.0415 | -2.1 | -2.7 | -1.49 | -11.6 | -0.537 | 0.0322 |
| Yield | spei_DJFMA | ai_NDJFMA | 0.428 | 0.00057 | -2.17 | -2.79 | -1.55 | -11.8 | -0.327 | 0.0335 |
| Yield | rain_mm_DJFMA | drydek_DJFM | 0.00394 | 0.116 | -2.41 | -2.98 | -1.83 | -11.7 | -0.431 | 0.0331 |
| Yield | dekcv_DJFM | ai_JFM | 0.00252 | 0.0212 | -1.94 | -2.53 | -1.34 | -11.4 | -0.871 | 0.0351 |
| Yield | rain_mm_DJFMA | dekcv_JFM | 0.0201 | 6.82e-07 | -2.34 | -2.96 | -1.71 | -12.1 | 0.12 | 0.0359 |
| Yield | spei_JFM | drydek_DJFM | 0.346 | 0.343 | -2.44 | -3.05 | -1.82 | -11.9 | -0.505 | 0.0315 |
| Yield | anom_JFM | ai_NDJFMA | 0.00202 | 1.89e-06 | -2.2 | -2.83 | -1.56 | -12.2 | -0.223 | 0.0354 |
| Yield | anom_DJFMA | drydek_JFM | 0.272 | 0.0574 | -2.56 | -3.19 | -1.92 | -12 | 0.44 | 0.0324 |
| Yield | spi_DJFMA | dekcv_DJFM | 0.821 | 0.000136 | -2.02 | -2.63 | -1.41 | -12.4 | -0.119 | 0.0337 |
| Yield | spei_JF | ai_JFM | 0.0131 | 0.000188 | -2.26 | -2.85 | -1.67 | -12.2 | -0.248 | 0.0341 |
| Yield | dekcv_DJFM | drydek_JFM | 3.68e-06 | 0.0169 | -2.25 | -2.84 | -1.67 | -12 | 0.558 | 0.0362 |
| Yield | spi_JFM | ai_NDJFMA | 0.00475 | 3.44e-06 | -2.21 | -2.84 | -1.58 | -12.5 | 0.0369 | 0.0352 |
| Yield | rain_mm_DJFMA | dekcv_DJFM | 0.0748 | 0.000596 | -1.97 | -2.56 | -1.38 | -12.1 | -0.498 | 0.0345 |
| Yield | spi_DJFMA | dekcv_JFM | 0.471 | 3.95e-07 | -2.38 | -3.03 | -1.72 | -12.1 | 0.477 | 0.0349 |
| Yield | spei_DJFMA | rain_mm_DJFMA | 0.732 | 0.0712 | -2.14 | -2.76 | -1.52 | -12.2 | -0.412 | 0.032 |
| Yield | spei_JFM | dekcv_JFM | 0.512 | 7.71e-07 | -2.42 | -3.08 | -1.76 | -12.4 | 0.21 | 0.0348 |
| Yield | anom_DJFMA | ai_NDJFMA | 0.00649 | 6.26e-06 | -2.22 | -2.84 | -1.6 | -12 | -0.584 | 0.0345 |
| Yield | spei_JFM | anom_JFM | 9.6e-07 | 3.57e-06 | -2.22 | -2.84 | -1.6 | -10.4 | -2.25 | 0.0354 |
| Yield | spei_JF | spei_JFM | 0.221 | 0.463 | -2.24 | -2.85 | -1.63 | -12.6 | -0.0424 | 0.0313 |
| Yield | spi_DJFMA | spei_JFM | 0.182 | 0.115 | -2.28 | -2.9 | -1.66 | -12.5 | -0.176 | 0.0312 |
| Yield | spi_DJFMA | spei_JF | 0.21 | 0.0997 | -2.2 | -2.81 | -1.59 | -12.4 | 0.283 | 0.0315 |
| Yield | spei_JFM | dekcv_DJFM | 0.544 | 0.00019 | -2.01 | -2.63 | -1.39 | -12.4 | -0.355 | 0.0339 |
| Yield | spei_JF | rain_mm_DJFMA | 0.0844 | 0.00632 | -2.19 | -2.78 | -1.6 | -12.7 | 0.0126 | 0.0327 |
| Yield | rain_mm_JFM | dekcv_JFM | 0.047 | 4.75e-07 | -2.42 | -3.07 | -1.78 | -12.7 | -0.0227 | 0.0355 |
| Yield | anom_JF | ai_JFM | 2.65e-05 | 3.24e-07 | -2.43 | -3.04 | -1.82 | -12.7 | -0.126 | 0.0362 |
| Yield | spi_DJFMA | ai_NDJFMA | 0.0138 | 8.51e-06 | -2.25 | -2.87 | -1.63 | -12.4 | -0.346 | 0.0344 |
| Yield | spei_DJFMA | ai_JFM | 0.982 | 0.00538 | -2.18 | -2.79 | -1.57 | -12 | -0.816 | 0.033 |
| Yield | spei_JF | anom_DJFMA | 0.162 | 0.351 | -2.21 | -2.81 | -1.6 | -12.6 | 0.216 | 0.0314 |
| Yield | anom_DJFMA | dekcv_JFM | 0.372 | 4.39e-07 | -2.37 | -3.02 | -1.72 | -12.5 | 0.398 | 0.0349 |
| Yield | spi_JFM | spei_JFM | 1.52e-05 | 6.47e-06 | -2.18 | -2.79 | -1.57 | -11.2 | -1.64 | 0.036 |
| Yield | anom_DJFMA | dekcv_DJFM | 0.573 | 0.000117 | -2.01 | -2.61 | -1.4 | -12.6 | -0.229 | 0.0338 |
| Yield | spei_JFM | anom_JF | 0.00314 | 0.00273 | -2.39 | -3.02 | -1.76 | -12.6 | 0.325 | 0.0324 |
| Yield | spei_JFM | anom_DJFMA | 0.464 | 0.765 | -2.27 | -2.88 | -1.64 | -12.7 | -0.214 | 0.0309 |
| Yield | rain_mm_DJFMA | ai_JFM | 0.873 | 0.0294 | -2.19 | -2.79 | -1.58 | -11.9 | -0.985 | 0.033 |
| Yield | spei_JF | dekcv_DJFM | 0.221 | 8.31e-05 | -1.96 | -2.55 | -1.36 | -12.8 | -0.194 | 0.0342 |
| Yield | rain_mm_JFM | ai_JFM | 0.0109 | 0.0012 | -2.09 | -2.68 | -1.51 | -11.1 | -1.86 | 0.0363 |
| Yield | spei_JF | drydek_JFM | 0.645 | 0.19 | -2.58 | -3.2 | -1.96 | -12.9 | 0.123 | 0.0322 |
| Yield | spi_DJFMA | rain_mm_JF | 0.196 | 0.00249 | -2.28 | -2.89 | -1.66 | -12.8 | -0.275 | 0.0324 |
| Yield | spi_JF | ai_JFM | 0.000153 | 1.17e-06 | -2.4 | -3.01 | -1.79 | -12.9 | 0.198 | 0.0356 |
| Yield | anom_DJFMA | rain_mm_JF | 0.176 | 0.00226 | -2.29 | -2.91 | -1.67 | -13 | -0.157 | 0.0324 |
| Yield | spi_DJFMA | anom_DJFMA | 0.611 | 0.53 | -2.25 | -2.86 | -1.63 | -13 | -0.127 | 0.0309 |
| Yield | rain_mm_JFM | drydek_DJFM | 0.0482 | 0.287 | -2.48 | -3.06 | -1.9 | -12.6 | -0.576 | 0.0321 |
| Yield | rain_mm_JFM | dekcv_DJFM | 0.0621 | 0.000189 | -2 | -2.59 | -1.4 | -12.6 | -0.647 | 0.0344 |
| Yield | spei_JF | drydek_DJFM | 0.544 | 0.632 | -2.42 | -3 | -1.84 | -13 | -0.28 | 0.0314 |
| Yield | spi_JF | spei_JFM | 0.0163 | 0.0098 | -2.39 | -3.02 | -1.75 | -12.7 | 0.561 | 0.0319 |
| Yield | dekcv_DJFM | drydek_DJFM | 2.43e-07 | 0.0238 | -2.14 | -2.71 | -1.57 | -13.2 | 0.107 | 0.0357 |
| Yield | rain_mm_JFM | rain_mm_DJFMA | 0.0418 | 0.0197 | -2.22 | -2.8 | -1.63 | -13.3 | -0.0327 | 0.0329 |
| Yield | dekcv_JFM | dekcv_DJFM | 0.00107 | 0.053 | -2.24 | -2.77 | -1.71 | -12.1 | 1.28 | 0.036 |
| Yield | spi_DJFMA | anom_JFM | 0.00914 | 0.0214 | -2.25 | -2.86 | -1.64 | -13.2 | 0.235 | 0.0321 |
| Yield | rain_mm_JF | rain_mm_DJFMA | 0.000361 | 0.000394 | -2.35 | -2.96 | -1.74 | -12.9 | 0.518 | 0.0343 |
| Yield | spei_JFM | rain_mm_DJFMA | 0.343 | 0.0101 | -2.24 | -2.86 | -1.6 | -13.2 | -0.291 | 0.0322 |
| Yield | spi_JF | dekcv_DJFM | 0.316 | 4.13e-05 | -2.09 | -2.68 | -1.49 | -13.5 | 0.0413 | 0.0341 |
| Yield | rain_mm_JF | drydek_JFM | 0.0405 | 0.17 | -2.58 | -3.18 | -1.97 | -13.2 | -0.338 | 0.0329 |
| Yield | rain_mm_JF | rain_mm_JFM | 0.00344 | 0.0523 | -2.42 | -3.03 | -1.81 | -13.4 | 0.0849 | 0.0327 |
| Yield | spei_JFM | rain_mm_JF | 0.373 | 0.00685 | -2.31 | -2.94 | -1.68 | -13 | -0.542 | 0.0323 |
| Yield | rain_mm_JF | dekcv_DJFM | 0.00498 | 7.41e-05 | -2 | -2.6 | -1.41 | -12.8 | -0.709 | 0.0352 |
| Yield | spei_JF | rain_mm_JFM | 0.356 | 0.185 | -2.26 | -2.85 | -1.67 | -13.2 | -0.428 | 0.0317 |
| Yield | anom_JF | dekcv_DJFM | 0.143 | 3.38e-05 | -2.08 | -2.68 | -1.48 | -13.6 | -0.0156 | 0.0343 |
| Yield | spi_JF | spei_JF | 2.36e-05 | 1.5e-05 | -2.34 | -2.96 | -1.71 | -13.1 | -0.522 | 0.036 |
| Yield | spi_JFM | dekcv_DJFM | 0.735 | 5.77e-05 | -2.11 | -2.73 | -1.48 | -13.6 | 0.0772 | 0.0338 |
| Yield | rain_mm_JF | dekcv_JFM | 0.00297 | 5.37e-07 | -2.44 | -3.08 | -1.81 | -13.6 | -0.134 | 0.0361 |
| Yield | spi_DJFMA | anom_JF | 0.00822 | 0.00797 | -2.32 | -2.94 | -1.7 | -12.9 | 0.842 | 0.0322 |
| Yield | spi_JFM | drydek_JFM | 0.857 | 0.0662 | -2.7 | -3.34 | -2.05 | -13.2 | 0.57 | 0.032 |
| Yield | spi_DJFMA | rain_mm_JFM | 0.756 | 0.0552 | -2.28 | -2.88 | -1.68 | -13.4 | -0.37 | 0.0314 |
| Yield | spi_JFM | drydek_DJFM | 0.997 | 0.331 | -2.59 | -3.2 | -1.97 | -13.6 | 0.184 | 0.0311 |
| Yield | anom_DJFMA | rain_mm_JFM | 0.73 | 0.0543 | -2.29 | -2.89 | -1.68 | -13.5 | -0.332 | 0.0314 |
| Yield | anom_DJFMA | ai_JFM | 0.264 | 0.000378 | -2.29 | -2.9 | -1.68 | -12.8 | -1.02 | 0.0333 |
| Yield | spi_DJFMA | ai_JFM | 0.374 | 0.000456 | -2.29 | -2.9 | -1.67 | -12.9 | -0.907 | 0.0333 |
| Yield | anom_JFM | dekcv_DJFM | 0.465 | 4.82e-05 | -2.11 | -2.73 | -1.49 | -13.9 | 0.017 | 0.0339 |
| Yield | spei_JF | dekcv_JFM | 0.339 | 1.55e-06 | -2.42 | -3.05 | -1.79 | -13.5 | 0.432 | 0.035 |
| Yield | spi_JF | spi_DJFMA | 0.0341 | 0.019 | -2.33 | -2.95 | -1.71 | -13 | 0.949 | 0.0318 |
| Yield | spi_JFM | spi_DJFMA | 0.0521 | 0.0203 | -2.27 | -2.88 | -1.65 | -13.4 | 0.514 | 0.0318 |
| Yield | spei_JFM | rain_mm_JFM | 0.931 | 0.156 | -2.3 | -2.92 | -1.67 | -13.4 | -0.54 | 0.0314 |
| Yield | rain_mm_JF | drydek_DJFM | 0.0293 | 0.626 | -2.46 | -3.03 | -1.89 | -13.4 | -0.66 | 0.0322 |
| Yield | anom_DJFMA | rain_mm_DJFMA | 0.372 | 0.00499 | -2.29 | -2.9 | -1.68 | -13.7 | -0.312 | 0.0321 |
| Yield | spi_JFM | spei_JF | 0.618 | 0.147 | -2.31 | -2.92 | -1.7 | -14 | 0.0849 | 0.0312 |
| Yield | drydek_JFM | drydek_DJFM | 0.0707 | 0.746 | -2.69 | -3.28 | -2.1 | -13.4 | 0.661 | 0.0321 |
| Yield | anom_JFM | drydek_DJFM | 0.985 | 0.351 | -2.6 | -3.22 | -1.98 | -13.9 | 0.2 | 0.0311 |
| Yield | anom_JFM | anom_DJFMA | 0.0385 | 0.0157 | -2.25 | -2.85 | -1.64 | -13.5 | 0.528 | 0.0321 |
| Yield | anom_JFM | drydek_JFM | 0.951 | 0.0752 | -2.71 | -3.36 | -2.06 | -13.5 | 0.599 | 0.032 |
| Yield | dekcv_JFM | drydek_DJFM | 1.09e-06 | 0.492 | -2.65 | -3.21 | -2.08 | -13.5 | 0.609 | 0.0351 |
| Yield | spi_JF | drydek_DJFM | 0.854 | 0.455 | -2.6 | -3.17 | -2.02 | -14 | 0.19 | 0.0311 |
| Yield | spei_JF | anom_JFM | 0.156 | 0.554 | -2.32 | -2.93 | -1.71 | -14 | -0.205 | 0.0313 |
| Yield | anom_JF | rain_mm_DJFMA | 0.00299 | 0.000129 | -2.36 | -2.97 | -1.75 | -13.6 | 0.522 | 0.0337 |
| Yield | spi_JF | anom_DJFMA | 0.0714 | 0.0373 | -2.33 | -2.94 | -1.7 | -13.2 | 0.942 | 0.0315 |
| Yield | spi_DJFMA | rain_mm_DJFMA | 0.453 | 0.00435 | -2.31 | -2.93 | -1.69 | -14 | -0.209 | 0.0321 |
| Yield | anom_JF | anom_DJFMA | 0.0122 | 0.0111 | -2.34 | -2.95 | -1.72 | -13.2 | 1.04 | 0.0321 |
| Yield | anom_JF | drydek_DJFM | 0.638 | 0.494 | -2.59 | -3.17 | -2 | -14.1 | 0.135 | 0.0313 |
| Yield | spei_JFM | ai_JFM | 0.042 | 5.89e-05 | -2.32 | -2.95 | -1.68 | -13.7 | -0.566 | 0.034 |
| Yield | spi_JF | rain_mm_DJFMA | 0.0153 | 0.000325 | -2.35 | -2.95 | -1.74 | -13.7 | 0.57 | 0.0332 |
| Yield | spi_JFM | dekcv_JFM | 0.92 | 3.2e-07 | -2.53 | -3.19 | -1.86 | -13.6 | 0.674 | 0.0346 |
| Yield | anom_JF | rain_mm_JFM | 0.0245 | 0.0117 | -2.45 | -3.06 | -1.84 | -14.2 | 0.203 | 0.0323 |
| Yield | anom_JFM | rain_mm_DJFMA | 0.0335 | 0.00036 | -2.34 | -2.97 | -1.7 | -14.4 | 0.00517 | 0.033 |
| Yield | spi_JF | rain_mm_JFM | 0.108 | 0.0217 | -2.43 | -3.04 | -1.83 | -14.3 | 0.217 | 0.0319 |
| Yield | spei_JF | rain_mm_JF | 0.677 | 0.0161 | -2.35 | -2.93 | -1.76 | -13.7 | -0.729 | 0.0321 |
| Yield | spi_JF | drydek_JFM | 0.981 | 0.11 | -2.73 | -3.35 | -2.11 | -13.9 | 0.606 | 0.032 |
| Yield | spi_JFM | anom_DJFMA | 0.197 | 0.0647 | -2.27 | -2.88 | -1.65 | -13.9 | 0.615 | 0.0314 |
| Yield | spei_JF | anom_JF | 5.03e-07 | 8.65e-07 | -2.46 | -3.06 | -1.85 | -12.7 | -1.87 | 0.0356 |
| Yield | anom_JF | drydek_JFM | 0.861 | 0.132 | -2.73 | -3.36 | -2.1 | -14.1 | 0.554 | 0.032 |
| Yield | anom_JFM | ai_JFM | 0.000537 | 7.46e-07 | -2.38 | -3.02 | -1.74 | -13.7 | -0.902 | 0.0357 |
| Yield | dekcv_JFM | drydek_JFM | 8.84e-06 | 0.157 | -2.73 | -3.32 | -2.12 | -13.7 | 0.963 | 0.0361 |
| Yield | spi_JFM | anom_JFM | 0.395 | 0.331 | -2.44 | -3.08 | -1.79 | -14.6 | 0.0668 | 0.0307 |
| Yield | anom_JFM | rain_mm_JF | 0.357 | 0.00168 | -2.44 | -3.08 | -1.8 | -14.6 | -0.195 | 0.0322 |
| Yield | anom_JFM | dekcv_JFM | 0.713 | 3.26e-07 | -2.55 | -3.21 | -1.88 | -14.1 | 0.667 | 0.0347 |
| Yield | spi_JF | anom_JF | 0.062 | 0.0304 | -2.41 | -3.02 | -1.78 | -14.3 | -0.509 | 0.0316 |
| Yield | spi_JFM | ai_JFM | 0.00129 | 1.63e-06 | -2.38 | -3.02 | -1.74 | -14.3 | -0.534 | 0.0354 |
| Yield | spi_JFM | rain_mm_JF | 0.428 | 0.00196 | -2.42 | -3.05 | -1.78 | -14.7 | -0.182 | 0.0322 |
| Yield | spi_JF | dekcv_JFM | 0.487 | 3.1e-07 | -2.55 | -3.19 | -1.91 | -14.1 | 0.735 | 0.0349 |
| Yield | spi_JFM | rain_mm_DJFMA | 0.0574 | 0.000439 | -2.35 | -2.98 | -1.71 | -14.7 | 0.191 | 0.0329 |
| Yield | anom_JF | dekcv_JFM | 0.213 | 3.09e-07 | -2.55 | -3.2 | -1.89 | -14.3 | 0.672 | 0.0351 |
| Yield | anom_JF | rain_mm_JF | 0.0469 | 0.000131 | -2.51 | -3.12 | -1.9 | -14.8 | -0.4 | 0.0329 |
| Yield | spi_JF | rain_mm_JF | 0.0375 | 2.69e-05 | -2.48 | -3.08 | -1.87 | -15.1 | -0.0886 | 0.0331 |
| Yield | spi_JF | anom_JFM | 0.53 | 0.869 | -2.47 | -3.1 | -1.83 | -14.8 | 0.451 | 0.0307 |
| Yield | anom_JFM | rain_mm_JFM | 0.0564 | 0.00212 | -2.48 | -3.12 | -1.83 | -15.2 | -0.125 | 0.0322 |
| Yield | spi_JF | spi_JFM | 0.291 | 0.548 | -2.47 | -3.1 | -1.84 | -14.7 | 0.692 | 0.0308 |
| Yield | spi_JFM | anom_JF | 0.239 | 0.0646 | -2.47 | -3.1 | -1.84 | -14.7 | 0.762 | 0.0311 |
| Yield | anom_JF | anom_JFM | 0.127 | 0.407 | -2.49 | -3.11 | -1.85 | -14.8 | 0.723 | 0.031 |
| Yield | spi_JFM | rain_mm_JFM | 0.0552 | 0.00127 | -2.49 | -3.13 | -1.84 | -15.7 | 0.0786 | 0.0322 |

**Table A-W3_round_residuals.**  File `tables/W3_round_residuals.csv`, 38 rows.

| outcome | index | resid 2010 | resid 2016 | resid 2019 | resid 2024 | resid 2013 |
|---|---|---|---|---|---|---|
| PFP-N | none | -3.11 | -11.5 | 9.34 | 2.79 | 0.497 |
| PFP-N | spi_JF | -3.4 | -11.1 | 8.8 | 2.66 | 0.792 |
| PFP-N | spi_JFM | -3.62 | -10.8 | 8.07 | 2.79 | 0.985 |
| PFP-N | spi_DJFMA | -3.21 | -9.59 | 5.95 | 2.79 | 0.861 |
| PFP-N | spei_JF | -3.66 | -9.35 | 9.68 | 1.89 | 0.555 |
| PFP-N | spei_JFM | -4.67 | -8.33 | 7.79 | 1.92 | 1.33 |
| PFP-N | spei_DJFMA | -3.25 | -7.34 | 4.18 | 2.46 | 0.66 |
| PFP-N | anom_JF | -3.22 | -11.1 | 9.62 | 2.61 | 0.496 |
| PFP-N | anom_JFM | -3.9 | -10.5 | 8.47 | 2.57 | 1.05 |
| PFP-N | anom_DJFMA | -3.22 | -9.17 | 6.02 | 2.65 | 0.744 |
| PFP-N | rain_mm_JF | -2.94 | -11.1 | 12.1 | 2.07 | 0.054 |
| PFP-N | rain_mm_JFM | -3.78 | -10.8 | 10.2 | 2.21 | 0.781 |
| PFP-N | rain_mm_DJFMA | -3.33 | -10.4 | 8.62 | 2.38 | 0.527 |
| PFP-N | dekcv_JFM | 1.15 | -11.4 | 7.2 | 3.42 | -2.25 |
| PFP-N | dekcv_DJFM | 1.05 | -9.24 | 5.74 | 2.42 | -1.89 |
| PFP-N | drydek_JFM | -2.85 | -11.1 | 10.2 | 2.84 | -0.198 |
| PFP-N | drydek_DJFM | -3.51 | -10.9 | 10.4 | 2.65 | 0.324 |
| PFP-N | ai_JFM | -4.15 | -8.99 | 9.64 | 1.65 | 0.628 |
| PFP-N | ai_NDJFMA | -3.81 | -8.38 | 6.72 | 2.12 | 0.475 |
| Yield | none | -3.43 | -14.6 | 8.78 | 0.43 | 7.44 |
| Yield | spi_JF | -3.15 | -14.7 | 10.9 | 0.222 | 6.72 |
| Yield | spi_JFM | -3.3 | -14.8 | 9.71 | 0.293 | 7.18 |
| Yield | spi_DJFMA | -3.52 | -13 | 8.04 | 0.0546 | 7.23 |
| Yield | spei_JF | -3.49 | -13.4 | 11.1 | -0.255 | 6.67 |
| Yield | spei_JFM | -4.17 | -12.8 | 9.73 | -0.398 | 7.39 |
| Yield | spei_DJFMA | -3.55 | -11.3 | 6.75 | -0.167 | 6.96 |
| Yield | anom_JF | -2.96 | -14.8 | 11.4 | 0.176 | 6.59 |
| Yield | anom_JFM | -3.18 | -15 | 10.2 | 0.283 | 7.07 |
| Yield | anom_DJFMA | -3.52 | -13.3 | 8.54 | 0.033 | 7.25 |
| Yield | rain_mm_JF | -3.28 | -13.9 | 12.5 | -0.597 | 6.84 |
| Yield | rain_mm_JFM | -4.29 | -13.8 | 10.4 | -0.412 | 7.77 |
| Yield | rain_mm_DJFMA | -3.74 | -13.2 | 8.41 | -0.266 | 7.4 |
| Yield | dekcv_JFM | -0.415 | -13.5 | 7.59 | 0.769 | 4.6 |
| Yield | dekcv_DJFM | -0.993 | -12.8 | 6.95 | 0.0593 | 5.61 |
| Yield | drydek_JFM | -2.86 | -13.7 | 10.7 | 0.546 | 5.82 |
| Yield | drydek_DJFM | -4.18 | -13.7 | 10.8 | 0.18 | 7.12 |
| Yield | ai_JFM | -4.56 | -12 | 9.44 | -0.852 | 7.53 |
| Yield | ai_NDJFMA | -4.21 | -11.2 | 5.94 | -0.326 | 7.4 |

**Table A-W4_sdmtmb_weather.**  File `tables/W4_sdmtmb_weather.csv`, 30 rows.

| term | estimate | std.error | conf.low | conf.high | outcome | index | design | pct | pct low | pct high | sanity |
|---|---|---|---|---|---|---|---|---|---|---|---|
| z_spei_JFM | 0.00763 | 0.014 | -0.0197 | 0.035 | PFP-N | spei_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| q_spei_JFM | -0.0177 | 0.00956 | -0.0364 | 0.00107 | PFP-N | spei_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0219 | 0.00182 | -0.0254 | -0.0183 | PFP-N | spei_JFM | linear time + spatial field | -2.16 | -2.51 | -1.82 | TRUE |
| z_spei_JFM | 0.0441 | 0.0124 | 0.0197 | 0.0684 | PFP-N | spei_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| q_spei_JFM | -0.018 | 0.0085 | -0.0347 | -0.00133 | PFP-N | spei_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| z_ai_NDJFMA | 0.000302 | 0.0157 | -0.0305 | 0.0311 | PFP-N | ai_NDJFMA | round FE + spatial field | NA | NA | NA | TRUE |
| q_ai_NDJFMA | -0.022 | 0.00774 | -0.0371 | -0.0068 | PFP-N | ai_NDJFMA | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0216 | 0.00176 | -0.0251 | -0.0182 | PFP-N | ai_NDJFMA | linear time + spatial field | -2.14 | -2.48 | -1.8 | TRUE |
| z_ai_NDJFMA | 0.0576 | 0.0129 | 0.0324 | 0.0828 | PFP-N | ai_NDJFMA | linear time + spatial field | NA | NA | NA | TRUE |
| q_ai_NDJFMA | -0.0329 | 0.00749 | -0.0476 | -0.0182 | PFP-N | ai_NDJFMA | linear time + spatial field | NA | NA | NA | TRUE |
| z_ai_JFM | 0.02 | 0.0137 | -0.0068 | 0.0468 | PFP-N | ai_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| q_ai_JFM | -0.0272 | 0.00674 | -0.0405 | -0.014 | PFP-N | ai_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0221 | 0.00174 | -0.0255 | -0.0187 | PFP-N | ai_JFM | linear time + spatial field | -2.18 | -2.52 | -1.85 | TRUE |
| z_ai_JFM | 0.0544 | 0.0126 | 0.0297 | 0.0792 | PFP-N | ai_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| q_ai_JFM | -0.0272 | 0.00642 | -0.0398 | -0.0147 | PFP-N | ai_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| z_spei_JFM | -0.01 | 0.0139 | -0.0374 | 0.0173 | Yield | spei_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| q_spei_JFM | -0.0143 | 0.00953 | -0.033 | 0.00435 | Yield | spei_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0228 | 0.00181 | -0.0264 | -0.0192 | Yield | spei_JFM | linear time + spatial field | -2.25 | -2.6 | -1.91 | TRUE |
| z_spei_JFM | 0.0248 | 0.0124 | 0.000465 | 0.0491 | Yield | spei_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| q_spei_JFM | -0.0201 | 0.00849 | -0.0368 | -0.00349 | Yield | spei_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| z_ai_NDJFMA | 0.0368 | 0.0158 | 0.00578 | 0.0678 | Yield | ai_NDJFMA | round FE + spatial field | NA | NA | NA | TRUE |
| q_ai_NDJFMA | -0.0279 | 0.00774 | -0.0431 | -0.0127 | Yield | ai_NDJFMA | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0209 | 0.00176 | -0.0244 | -0.0175 | Yield | ai_NDJFMA | linear time + spatial field | -2.07 | -2.41 | -1.73 | TRUE |
| z_ai_NDJFMA | 0.0731 | 0.0129 | 0.0479 | 0.0984 | Yield | ai_NDJFMA | linear time + spatial field | NA | NA | NA | TRUE |
| q_ai_NDJFMA | -0.0408 | 0.00749 | -0.0555 | -0.0261 | Yield | ai_NDJFMA | linear time + spatial field | NA | NA | NA | TRUE |
| z_ai_JFM | 0.0418 | 0.0137 | 0.0149 | 0.0687 | Yield | ai_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| q_ai_JFM | -0.0311 | 0.00673 | -0.0443 | -0.018 | Yield | ai_JFM | round FE + spatial field | NA | NA | NA | TRUE |
| t | -0.0215 | 0.00174 | -0.025 | -0.0181 | Yield | ai_JFM | linear time + spatial field | -2.13 | -2.46 | -1.8 | TRUE |
| z_ai_JFM | 0.0671 | 0.0127 | 0.0423 | 0.092 | Yield | ai_JFM | linear time + spatial field | NA | NA | NA | TRUE |
| q_ai_JFM | -0.0346 | 0.00641 | -0.0472 | -0.022 | Yield | ai_JFM | linear time + spatial field | NA | NA | NA | TRUE |

**Table A-W5_rf_cv.**  File `tables/W5_rf_cv.csv`, 12 rows.

| outcome | features | cv | rmse | r2 |
|---|---|---|---|---|
| PFP-N | all | spatial blocks | 0.931 | 0.0506 |
| PFP-N | all | leave one round out | 0.965 | -0.0194 |
| PFP-N | no_weather | spatial blocks | 0.932 | 0.0477 |
| PFP-N | no_weather | leave one round out | 0.944 | 0.0239 |
| PFP-N | no_year | spatial blocks | 0.933 | 0.0469 |
| PFP-N | no_year | leave one round out | NA | NA |
| Yield | all | spatial blocks | 0.921 | 0.0478 |
| Yield | all | leave one round out | 0.943 | 0.00136 |
| Yield | no_weather | spatial blocks | 0.92 | 0.049 |
| Yield | no_weather | leave one round out | 0.937 | 0.0151 |
| Yield | no_year | spatial blocks | 0.925 | 0.0401 |
| Yield | no_year | leave one round out | NA | NA |

**Table A-W5_rf_shap_importance.**  File `tables/W5_rf_shap_importance.csv`, 48 rows.

| outcome | feature | mean abs shap |
|---|---|---|
| PFP-N | Y | 0.0838 |
| PFP-N | X | 0.0472 |
| PFP-N | wave | 0.034 |
| PFP-N | dekcv_JFM | 0.0326 |
| PFP-N | dekcv_DJFM | 0.0264 |
| PFP-N | OM_used | 0.0252 |
| PFP-N | anom_JF | 0.0228 |
| PFP-N | ai_JFM | 0.0226 |
| PFP-N | spei_DJFMA | 0.0215 |
| PFP-N | spi_JF | 0.021 |
| PFP-N | spei_JFM | 0.0208 |
| PFP-N | spei_JF | 0.0188 |
| PFP-N | rain_mm_DJFMA | 0.0177 |
| PFP-N | rain_mm_JF | 0.0163 |
| PFP-N | ai_NDJFMA | 0.0145 |
| PFP-N | rain_mm_JFM | 0.0135 |
| PFP-N | anom_DJFMA | 0.0133 |
| PFP-N | anom_JFM | 0.0122 |
| PFP-N | spi_JFM | 0.012 |
| PFP-N | spi_DJFMA | 0.0119 |
| PFP-N | plant_period | 0.00991 |
| PFP-N | improved | 0.00894 |
| PFP-N | drydek_DJFM | 0.00672 |
| PFP-N | drydek_JFM | 0.00671 |
| Yield | X | 0.0631 |
| Yield | improved | 0.0589 |
| Yield | Y | 0.058 |
| Yield | wave | 0.0523 |
| Yield | ai_JFM | 0.0403 |
| Yield | ai_NDJFMA | 0.0349 |
| Yield | dekcv_DJFM | 0.0239 |
| Yield | dekcv_JFM | 0.0223 |
| Yield | spei_JFM | 0.0185 |
| Yield | spei_DJFMA | 0.0177 |
| Yield | rain_mm_DJFMA | 0.0154 |
| Yield | spei_JF | 0.0147 |
| Yield | rain_mm_JFM | 0.0132 |
| Yield | spi_JFM | 0.0132 |
| Yield | anom_JFM | 0.0129 |
| Yield | spi_JF | 0.0126 |
| Yield | anom_JF | 0.0126 |
| Yield | anom_DJFMA | 0.0117 |
| Yield | rain_mm_JF | 0.0112 |
| Yield | spi_DJFMA | 0.0107 |
| Yield | drydek_JFM | 0.00943 |
| Yield | plant_period | 0.00923 |
| Yield | drydek_DJFM | 0.00747 |
| Yield | OM_used | 0.0056 |

**Table A-W5_rf_shap_year.**  File `tables/W5_rf_shap_year.csv`, 10 rows.

| outcome | wave | year effect pct | weather effect pct | n |
|---|---|---|---|---|
| PFP-N | 2010 | 5.23 | 9.77 | 442 |
| PFP-N | 2013 | 2.3 | 6.01 | 191 |
| PFP-N | 2016 | -2.72 | -7.49 | 268 |
| PFP-N | 2019 | -1.18 | 4.62 | 180 |
| PFP-N | 2024 | -2.99 | -6.66 | 419 |
| Yield | 2010 | 6.78 | 5.4 | 415 |
| Yield | 2013 | 6.49 | 10.9 | 208 |
| Yield | 2016 | -3.68 | -11.2 | 264 |
| Yield | 2019 | -1.6 | 6.82 | 184 |
| Yield | 2024 | -5.29 | -7.4 | 429 |


\newpage

# Annex B. All figures and maps

[[FIG:figures/cgspace/C1_district_pfpn_map.png|160]]

**Figure A-C1_district_pfpn_map.** File `figures/cgspace/C1_district_pfpn_map.png`.

[[FIG:figures/cgspace/C2_index_by_round.png|160]]

**Figure A-C2_index_by_round.** File `figures/cgspace/C2_index_by_round.png`.

[[FIG:figures/cgspace/C3_published_line.png|160]]

**Figure A-C3_published_line.** File `figures/cgspace/C3_published_line.png`.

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

[[FIG:figures/report/R23_1_fig7b_axes.png|160]]

**Figure A-R23_1_fig7b_axes.** File `figures/report/R23_1_fig7b_axes.png`.

[[FIG:figures/report/R23_2_pfp_cloud_fits.png|160]]

**Figure A-R23_2_pfp_cloud_fits.** File `figures/report/R23_2_pfp_cloud_fits.png`.

[[FIG:figures/report/R23_3_response_shapes.png|160]]

**Figure A-R23_3_response_shapes.** File `figures/report/R23_3_response_shapes.png`.

[[FIG:figures/report/R23_4_yield_unfertilised_linear.png|160]]

**Figure A-R23_4_yield_unfertilised_linear.** File `figures/report/R23_4_yield_unfertilised_linear.png`.

[[FIG:figures/report/R23_5_variance_nested.png|160]]

**Figure A-R23_5_variance_nested.** File `figures/report/R23_5_variance_nested.png`.

[[FIG:figures/report/RC_curves_additive.png|160]]

**Figure A-RC_curves_additive.** File `figures/report/RC_curves_additive.png`.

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

[[FIG:figures/supplement/SR7_local_trend_regions.png|160]]

**Figure A-SR7_local_trend_regions.** File `figures/supplement/SR7_local_trend_regions.png`.

[[FIG:figures/supplement/SR8_ladder_orders.png|160]]

**Figure A-SR8_ladder_orders.** File `figures/supplement/SR8_ladder_orders.png`.


# References

[[REFERENCES]]
