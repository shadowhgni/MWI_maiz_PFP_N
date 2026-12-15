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

[[ANNEX_TABLES]]

\newpage

# Annex B. All figures and maps

[[ANNEX_FIGURES]]

# References

[[REFERENCES]]
