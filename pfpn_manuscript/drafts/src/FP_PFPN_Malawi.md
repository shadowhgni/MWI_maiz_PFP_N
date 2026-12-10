% style: elsevier
% title: Food Policy full paper
% wordcount: 1. Introduction | 2. Data | 3. Methods | 4. Results | 5. Discussion | 6. Conclusion

**Article type:** Research article (Food Policy). DRAFT 2026-12-10 (controlled trend added; trends per year), not for circulation.

# Is maize response to nitrogen declining in Malawi? Evidence from five rounds of national household surveys, 2010–2024

D. Hougni^^a^^ (ORCID 0000-0001-9827-5405) [co-authors to be confirmed]

^^a^^International Maize and Wheat Improvement Center (CIMMYT), Harare, Zimbabwe

# Highlights

- Malawi surveys 2010–2024 show no robust decline in maize response to nitrogen.
- With controls for weather, management and space, PFP-N fell 2.2% per year in cross-sections.
- The fall came through yield, in two low rounds; weather controls did not explain it.
- Within households, the fall is not significant with panel weights.
- Robustness: without unshelled harvests measured in ox-carts there is no significant trend.
- Agronomic efficiency of N rose from about 8 to 11 kg grain per kg N.

# Abstract

A synthesis has concluded that maize yield response to nitrogen (N) in Malawi is declining, a claim with direct bearing on fertilizer subsidy policy. The evidence for that decline is a line drawn through estimates from seven studies that differ in years, places, samples, cropping systems and measurement. We test it with the five rounds (2010–2024) of Malawi's Integrated Household Surveys and the panel that follows the same households, on 15,185 sole-maize plots, with every cleaning decision logged and replayed. Controlling for the seasonal water balance (SPEI), growing degree days, organic fertilizer, planting date, improved seed and spatial autocorrelation, partial factor productivity of N (PFP-N) fell by 2.2% per year across cross-sections (95% CI −2.5 to −1.8); the controls did not reduce the decline (−2.1% without them). The fall came from yield, not from N rates. It was concentrated in the Central Region and in the 2016 and 2024 rounds, and it was not significant within panel households (−0.9% per year, CI −2.2 to +0.3). In a robustness check that left out harvests of unshelled cobs measured in ox-carts in the early rounds, whose conversion to grain the survey itself contradicts, there was no significant trend. The agronomic efficiency of N, from fertilized and comparable unfertilized plots, rose from 8.1 to 10.8 kg grain per kg N. The evidence does not support a falling response. It supports targeting N to fields that respond, and investing in survey data that are harmonised, documented and repeated.

**Keywords:** nitrogen use efficiency; fertilizer subsidy; measurement error; LSMS; Malawi; maize

# 1. Introduction

Malawi has subsidised fertilizer for most of the last two decades, at a cost that has at times exceeded half of the agricultural budget [@jayne2018]. The case for that spending rests on the response of maize to fertilizer: how much additional grain each kilogram of nitrogen (N) produces on farmers' fields. If that response is low, subsidies buy little grain; if it is falling, they buy less every year. A synthesis by [@!burke2022stoten] argued the second. It reviewed seven studies of maize response to N in Malawi since 1984 and concluded that there is "a distinctly downward trend over time", from about 14 kg grain per kg N in a 1984–1995 national survey [@wiyo1999] to a mean of 2.1 kg on a research panel in Central Malawi in 2014–2018 [@burke2020].

That conclusion is not the same as the finding that responses are low, which many field studies support [@marenya2009; @kihara2016; @roobroeck2021; @burke2022wd; @kopper2020]. A trend is a claim about change in one population, and it can only be read from estimates that measure the same quantity in the same way over time. The seven studies do not. They cover different regions and seasons, sole and intercropped maize, farmer recall and crop cuts, and estimators ranging from average products to marginal effects in yield-response models [@chibwana2012; @holden2010; @chirwa2013; @rickergilbert2017; @snapp2014; @burke2020]. [@!burke2022stoten] note that the trend would be less steep without the last point, which comes from the most careful measurement. A falling line through such points can arise without any change in response.

Malawi's national surveys offer a cleaner test. The Integrated Household Surveys (IHS) and the Integrated Household Panel Survey (IHPS) ask the same questions on maize harvest, plot area and fertilizer use of nationally representative samples in 2010, 2013, 2016, 2019 and 2024, and the panel follows the same households across all five rounds [@ihs_cs; @ihps]. These surveys have known weaknesses. Farmer-reported harvests and areas carry errors that bias productivity estimates [@carletto2015; @desiere2018; @abay2020; @abay2021], and converting harvests reported in bags, pails or ox-carts into kilograms of grain requires conversion factors and assumptions. Our approach is to make every such choice explicit, to log it, and to show how the answer moves when it changes.

We ask five questions. (i) Did the partial factor productivity of N (PFP-N, kg grain per kg N) decline between 2010 and 2024, across cross-sections and within households? (ii) Does a decline remain once each season's weather, farmers' management and persistent differences between places are accounted for? (iii) Is it yield or N use that moved? (iv) Does the verdict survive the cleaning and conversion choices a survey analysis must make? (v) Does combining sources of different kinds, as in the published series, produce a decline that the surveys do not show? We also estimate the agronomic efficiency of N (AE), the extra grain per kg of N on fertilized plots compared with similar unfertilized plots, which is closer to the "yield response" that the policy debate is about.

The paper contributes in three ways. It provides the first test, to our knowledge, of the Malawi decline claim on a consistent national sample over 14 years. It shows, with a fully logged pipeline, which survey processing choices drive productivity trends, and by how much. And it offers a concrete minimum standard for the data on which claims about trends in fertilizer response should rest.

# 2. Data

## 2.1 Surveys

We used the agriculture modules of five IHS cross-sections (IHS3 2010/11, the 2013 round, IHS4 2016/17, IHS5 2019/20 and IHS 2024/25) and of the IHPS long-term panel (2010, 2013, 2016, 2019 and 2024), collected by the National Statistical Office of Malawi with the World Bank's Living Standards Measurement Study [@ihs_cs; @ihps]. Survey years refer to the rainy season ending in that year (2010 is 2009/10). Variables were mapped across rounds with a lookup table built from the questionnaires and documentation. Panel households were linked across rounds through the 2010 household identifier, so that households that split keep their lineage. Cross-section estimates use the household weights; panel estimates use the panel weights. In IHPS 2024, 222 plots of the main sample have no panel weight. We exclude them from weighted panel models, keep them in unweighted ones, and record them in the project's error log.

## 2.2 Other sources

For comparison with other kinds of data, we used Malawi maize records from the CAROB harmonised agronomic database [@carob] (on-farm and on-station trials and other surveys), the RHoMIS household survey [@rhomis] and crop cuts from the Excellence in Agronomy 2022 survey. For the conversion of unshelled maize we also used grain and cob weights measured in the first author's trial and crop-cut work in Zambia (Section 3.3).

## 2.3 Variables

N applied on a plot is the sum, over fertilizer applications, of quantity times N content (e.g. 23% for 23:21:0+4S, 46% for urea, 26% for calcium ammonium nitrate). Plots without fertilizer have N = 0. Harvest is the quantity reported times the kilograms per unit (Section 3.2). PFP-N is harvest (kg) divided by N applied (kg); it is the average product of N, not a marginal response. Yield is harvest per hectare and N rate is N per hectare. The ratio PFP-N = yield / N rate means plot area cancels within a plot, but it enters through the plausibility checks on yield and N rate and through the definition of the sample.

# 3. Methods

## 3.1 Decisions as data

Turning survey answers into PFP-N requires many decisions, several of which change values or drop observations. We treated each as a decision for the research team, not as a technical default. For each problem found during checks, a decision card set out the evidence, the options and their consequences. The first author chose an option. The choice was recorded in a decision log with a date, the decider's initials and the code that applies it, and the analysis sample is rebuilt from the raw files by replaying the log. A change of mind is a new row in the log, not an edit. Table 1 lists the decisions.

| Decision | Problem | Choice (main) | Alternatives tested |
|---|---|---|---|
| H1 | Harvest units without a stated weight | Unit label where it states kg; World Bank factor otherwise | World Bank for all units; label units only |
| H2r | Unshelled harvests (cobs) | World Bank unshelled factor × shelling ratio 0.75 | Ratios 0.45–1.0; unshelled dropped |
| A1–A3 | GPS and reported plot area disagree | Reported area replaces GPS when only it gives a plausible yield; other cases kept and flagged | GPS area only |
| A4 | Implausible values | Yield > 12 t ha^^−1^^ and plot > 200 ha set to missing | – |
| P1 | Planted share of plot asked only in 2024/25 | Ignored in all rounds | Share used |
| D1 | Two harvest records for one crop and plot | Summed | – |
| Window | N rate outliers | 10–300 kg N ha^^−1^^ | – |

## 3.2 Harvest conversion and the unshelled-maize assumption

Farmers report their maize harvest in their own units. Where the unit label states a weight (e.g. a 50 kg bag of shelled grain) we used it. For other units we used the World Bank's conversion factors for region × maize type × unit × condition, distributed with the IHPS ("ihs_seasonalcropconversion_factor_2020.dta"), with the national mean where a region was missing. The factors give the "KG-equivalent weight" of a full unit in the reported condition (Supplementary Table 4). For unshelled maize that weight is the weight of the cobs: a 50 kg bag holds 51.0 kg of shelled grain or 44.3 kg of cobs, and an ox-cart 468 kg of grain or 388 kg of cobs (national medians). We therefore multiplied unshelled harvests by a shelling ratio, the weight of grain per unit weight of cob. Our main assumption is 0.75. This is the median ratio on 372 cobs from farmers' fields in Serenje, Zambia, in 2024. It is close to the trial ratio for dehusked cobs (0.83–0.86 on about 4,000 samples from rotation trials) once a husk of about 10% of cob weight is allowed for (0.85 × 0.9 ≈ 0.77). Farmers' fields in Kalomo and Choma gave 0.60–0.62 on 60 cobs (Supplementary Table 5). Because this assumption affects mainly the early rounds, we rebuilt the whole sample for every ratio between 0.45 and 1.0 (Section 3.5).

## 3.3 Plot area

GPS-measured areas were used unless they disagreed with the farmer's estimate by more than a factor of three. In that case we kept the area that gave a plausible yield (within a quarter to four times the typical yield in the same survey). Where GPS and reported areas matched after a unit correction (square metres, hectares, acres) that production did not support, or where neither gave a plausible yield, we kept GPS and flagged the plot. These rules come from earlier land-use work and are set in the project configuration file.

## 3.4 Samples

The main sample (L4) contains sole-maize plots with a converted harvest, N rate in the 10–300 kg ha^^−1^^ window and plausible area and yield. To show how much each step matters, we built a cumulative ladder. L1 keeps units converted from labels only, on any maize plot. L2 adds World Bank conversion. L3 adds the area rules, caps and the N window. L4 restricts to sole maize. L5 drops flagged plots, unshelled harvests and robust outliers (|z| > 4 on log PFP-N within round). Sensitivity rungs on L4 change one choice at a time (Fig. 4a).

## 3.5 Statistical models

We estimate trends with log PFP-N = α + β·t + ε, t = year − 2010, using survey weights. Standard errors are clustered by enumeration area (EA) within round for cross-sections. For the panel we add household-lineage fixed effects and cluster by lineage:

`fixest::feols(log_pfp ~ year_t, weights = ~w_cs, cluster = ~ea_w)`

`fixest::feols(log_pfp ~ year_t | panel_case_id, weights = ~w_panel, cluster = ~panel_case_id)`

We report 100(e^^β^^ − 1), the percent change per year [@berge2018]. Round means are back-transformed geometric means. The same models are fitted to log yield and log N rate, so the PFP-N trend can be split into its two parts. We decompose the variance of log PFP-N with a linear mixed model with crossed random intercepts for round, district, EA and household [@bates2015]. For the shelling ratio we rebuilt the full sample for each ratio, because the ratio changes yields and so the yield cap and the area rules.

## 3.6 Controlled trend

To ask whether weather, management or location explain the trend, we added two tiers of controls. Tier 1, available in every round:
- the Standardised Precipitation-Evapotranspiration Index (SPEI) [@vicenteserrano2010] for January–March of the plot's own season, and its square;
- growing degree days between the plot's own planting and harvest dates (base 10 °C, cap 30 °C);
- organic fertilizer;
- the month of planting (the 2010 round did not ask the half of the month; a half-month control was tested as a check, on 2013–2024 and on all rounds with an "unknown" level);
- improved seed.

Weather came from CHIRPS rainfall and TerraClimate evapotranspiration and temperature, averaged to a 0.1° (about 10 km) grid [@funk2015chirps; @abatzoglou2018]. The index was chosen among nine (SPI, SPEI and rainfall anomaly over January–February, January–March and December–April) by leave-one-season-out prediction of log yield, under a rule fixed in advance (among indices within 0.5% of the lowest error, prefer SPEI, then the shorter window). Tier 2, recorded only in 2013, 2019 and 2024, adds:
- the crop left in the field before planting;
- cultivation in the previous season;
- burning before planting;
- removal of residues;
- tillage.

The main model has round fixed effects and a spatial random field ω(s) with Matérn correlation, fitted with sdmTMB [@anderson2025sdmtmb; @lindgren2011]:

`sdmTMB(log_pfp ~ 0 + factor(wave) + spei + I(spei^2) + gdd + OM_used + plant_period + improved, mesh, spatial = "on", weights = w)`

The field sits at the mean of each district's surveyed EA coordinates in every round, because the 2024 round has no EA coordinates; the field therefore absorbs differences between districts, with an estimated range of 130–206 km, and EA locations are used only in a check on 2010–2019. The per-year trend is the least-squares slope through the round effects, and the change 2010–2024 is the difference between the last and first round effects. A second model, used only for a map, replaces the round effects by continuous time with a spatially varying slope (`spatial_varying = ~0 + t`). Design-based checks use `feols` with the same controls, with and without district fixed effects, and, for the panel, household fixed effects without a spatial field.

## 3.7 Agronomic efficiency

AE is the slope of yield on N rate among plots of the same round, comparing fertilized plots with unfertilized plots. We fitted three versions in the cross-sections: a regression with controls (plot area, organic manure, hybrid seed, region and round fixed effects); the same after nearest-neighbour propensity-score matching with replacement (caliper 0.2 standard deviations) [@ho2011]; and the same after entropy balancing [@hainmueller2012; @greifer2025]. AE from survey data is not an experimental response. Farmers who use fertilizer differ from those who do not in ways not observed, and the slope averages over N rates. But the method is identical in every round, which is what a trend requires.

## 3.8 The published series

We transcribed the seven points of [@!burke2022stoten] (Fig. 2) from the text of the article, with reported ranges, and refitted its implied linear trend, leaving out one study at a time.

# 4. Results

## 4.1 Sample

The main sample holds 15,185 plots: 11,622 plots of 9,910 households in 2,288 EAs in the cross-sections and 3,563 plots of 1,256 household lineages in the panel (Fig. 1). Areas come from GPS for 89% of plots. The median plot was 0.37 ha, received 60.5 kg N ha^^−1^^ and yielded 1,236 kg ha^^−1^^, a PFP-N of 21.7 kg kg^^−1^^. Hybrid seed was used on 62% of plots and organic manure on 20%.

## 4.2 PFP-N over time

Survey-weighted geometric mean PFP-N in the cross-sections was 25.0 kg kg^^−1^^ in 2010, 23.2 in 2013, 18.5 in 2016, 22.1 in 2019 and 19.2 in 2024 (Fig. 2). The linear trend is −1.67% per year (95% CI −2.29 to −1.05); unweighted −1.36% (−1.85 to −0.86). The pattern is not a steady decline. The two low rounds, 2016 and 2024, followed El Niño seasons: 2015/16 was a severe drought in southern Africa [@archer2017], and 2023/24 also brought widespread drought [REFERENCE NEEDED: peer-reviewed source on the 2023/24 drought in Malawi]. Round effects in the spatial models are in section 4.3.

Yield, not N, moved. Yield fell 1.76% per year (−2.39 to −1.13) and N rates did not change (−0.09%, −0.52 to +0.34; Supplementary Fig. 6). By region, PFP-N fell in the Central Region (31.5 to 20.9 kg kg^^−1^^ between 2010 and 2024), did not fall in the North (16.2 and 17.2), and in the South was lower only in the drought rounds (Fig. 2).

Within households, the decline is weaker. With household fixed effects and panel weights PFP-N changed by −0.94% per year (−2.20 to +0.33); unweighted, −1.78% (−2.74 to −0.81). Panel households reduced their N rate by 1.20% per year (−2.11 to −0.28) while their yields fell, so the two parts of the ratio moved in the same direction. Because the response to N diminishes with the rate, applying less N would by itself raise PFP-N; that PFP-N did not rise means that yields fell at least as fast as N use.

## 4.3 Weather, management and location

The controls do not explain the fall (Fig. 7). On the 11,381 cross-section plots with every tier 1 control, PFP-N fell by 2.16% per year (−2.53 to −1.78) with the controls and by 2.06% (−2.39 to −1.73) without them, or 29% (−33 to −24) and 27% (−31 to −23) between 2010 and 2024. The SPEI for January–March tied for the best of nine weather indices at predicting yields in seasons left out of the fit and was chosen by the rule fixed in advance; it improved that prediction by less than 1% (Supplementary Table 24), and its effect on PFP-N was small and uncertain (Supplementary Table 28). Organic fertilizer was associated with 17% higher PFP-N, and planting in November or later with 12–34% lower PFP-N than planting before November. Neither changed enough over time to move the trend.

The estimate was stable under finer or additional controls. A half-month planting control on 2013–2024 plots gave the same trend as the month (−2.39% and −2.38% per year). On all rounds, with a separate "unknown" level where the half was not asked or not valid (all of 2010), it gave −2.35% (−3.11 to −1.57), against −2.15% with the month. In the spatial and district fixed-effects models, 2013 was 4% below 2010 (not significant), 2019 9–11% below, and 2016 and 2024 26–29% below; without spatial or district terms, 2016 and 2024 were 20–26% below (Supplementary Table 27). In the three rounds that recorded land preparation, adding the crop left in the field before planting, residue burning or removal and tillage gave −2.74% per year (−3.31 to −2.16), against −2.38% without them. The design-based check with district fixed effects gave −2.16% (−2.75 to −1.57). Within panel households, on the 2,772 plots with every control, the controls reduced the trend from −1.27% per year (−2.58 to +0.05) to −0.48% (−1.97 to +1.03); neither is significant.

The trend was not uniform in space. A model with a spatially varying slope placed the fall in the Central Region and around the southern end of Lake Malawi, with little change in the North and much of the South (Fig. 8a). Its mean local trend, −1.75% per year (−4.38 to +0.96), did not exclude zero.

Variation between years is small compared with variation between farms (Fig. 3). Plots account for 55% of the variance of log PFP-N, households for 25%, EAs for 11%, districts for 7% and rounds for 1.3%.

## 4.4 Processing choices

The ladder shows how the verdict depends on processing (Fig. 4a). With label units only (L1), PFP-N rose by 1.09% per year (+0.53 to +1.65). Adding World Bank conversion (L2) gave no significant trend (−0.51%). Area rules, caps and the N window (L3) gave −1.14%, and the restriction to sole maize (L4) −1.67%. Dropping flagged plots and outliers (L5) gave an increase of 0.80% (+0.24 to +1.36). On the main sample, using GPS area only gave −1.65%. Using the planted share gave −0.35% (not significant), label units only +0.41% (not significant), and dropping unshelled harvests +0.66% (+0.05 to +1.27; panel +1.17%, not significant). Dropping only unshelled harvests measured in ox-carts gave +0.45% (−0.16 to +1.05; panel +0.84%, −0.70 to +2.41), neither significant. Both are robustness checks; the main specification keeps all plots. With the tier 1 controls the two checks again showed no significant trend (+0.48% and +0.36% per year; Fig. 8b).

The conversion of unshelled maize is the largest single choice. Unshelled harvests made up 29% of main-sample plots in 2010 and 31% in 2013 but 7% in 2024, and 81% of them were measured in ox-carts (Supplementary Fig. 2). Rebuilding the sample for shelling ratios from 0.45 to 1.0 moved the cross-section trend from −0.56% per year (−1.13 to +0.02) to −2.30% (−2.96 to −1.63). It moved the panel trend from +0.20% to −1.48%; the panel interval excluded zero only for ratios of 0.95 and above (Fig. 4b; Supplementary Fig. 4). Comparing unshelled with shelled plots in the same EA and year locates the problem (Supplementary Fig. 9). Unshelled harvests measured in 50 kg bags imply 0.91 kg of grain per kg of World Bank cob weight (0.83–0.99), consistent with measured shelling ratios. Those measured in ox-carts imply 0.34 (0.33–0.36), half of any physical value. Either farmers over-report the cob volume of their ox-carts or the ox-cart factor is too high. We keep all plots and the 0.75 ratio as the main specification and treat the exclusion of unshelled harvests as robustness checks. Without unshelled ox-cart harvests, PFP-N shows no significant trend at any shelling ratio: +0.45% per year (−0.16 to +1.05) in the cross-sections and +0.84% (−0.70 to +2.41) in the panel at the main ratio.

Rounding is pervasive. Of the N quantities, 58% are exact multiples of 11.5 kg, the N in one 50 kg bag of 23:21:0 fertilizer. Of converted harvests, 69% are exact multiples of 50 kg. About a fifth of plots fall on only five values of PFP-N (Supplementary Fig. 5, Table 18).

## 4.5 Combining sources

Median PFP-N in measured sources is about 2.5 times that in farmer-reported ones: 53.0 kg kg^^−1^^ in crop cuts, 55.2 in on-farm trials and 55.3 in on-station trials, against 21.7 in the national surveys, 14.9 in RHoMIS and 15.6 in other surveys (Fig. 5b). The published series has a slope of −0.44 kg kg^^−1^^ per year through seven points. Dropping single studies moves it between −0.37 (without the crop-cut study) and −0.74 (without the earliest survey). Our survey means sit above most of the published points for the same years and show no decline of the published size (Fig. 5a).

## 4.6 Agronomic efficiency

AE rose over the period (Fig. 6). Unadjusted, it was 8.1 kg grain per kg N in 2010 (95% CI 7.0–9.3), 9.0 in 2013, 9.1 in 2016, 10.0 in 2019 and 10.8 in 2024 (9.7–12.0). After matching, AE was 8.9 in 2010 and 11.3 in 2024; after entropy balancing 8.2 and 11.1. Covariates were close to exactly balanced after entropy balancing, and the largest standardised difference after matching was 0.09 (Supplementary Fig. 8). Trial AE was higher, 31.5 kg kg^^−1^^ on farm and 20.0 on station.

# 5. Discussion

## 5.1 What the surveys show

The national surveys show a moderate fall in maize PFP-N across cross-sections between 2010 and 2024, about 2% per year, but not a decline in response to N. Controls for weather, management and location do not remove the fall. The fall is carried by yield; it is concentrated in one region and in two drought seasons; within households it is not significant once panel weights are applied; and in a robustness check that leaves out unshelled harvests measured in ox-carts, whose conversion the data themselves contradict, it is no longer significant. AE, estimated the same way in each round, rose. Low average responses remain a concern for fertilizer profitability [@burke2020; @burke2022wd], but a low response and a falling one have different policy implications.

## 5.2 Why the published series declines

The published series combines changes over time with changes in measurement. Its last point is the only one based on crop cuts and soil tests, from a research panel in Central Malawi [@burke2020]. Its first point is a national survey from the 1980s and 1990s [@wiyo1999]. Between them, studies differ in cropping system (sole versus intercropped maize), in how fertilizer was converted to N, and in whether the response is an average product or a marginal effect. Our comparison of sources shows how large such differences are: measured PFP-N is two to three times farmer-reported PFP-N. When the composition of a series shifts from one kind of source to another, a trend appears without any change on farms. The leave-one-out slopes show that the published trend depends on which studies are included.

## 5.3 Implications for fertilizer policy

Three implications follow. First, the evidence does not justify reducing support for fertilizer on the ground that its returns are falling over time. Second, the large variation between plots and households, much larger than between years, points to targeting. N gives more grain on some fields than others, and complementary practices such as organic inputs, timely planting and weeding raise the response [@vanlauwe2015; @tenberge2019; @kopper2020]. Third, decisions on subsidies need evidence of a quality that matches their cost. Trends in fertilizer productivity should be monitored with repeated surveys that keep their instruments and conversion factors, and publish them.

## 5.4 Implications for data

Every analysis of these surveys makes the choices we logged, whether or not it reports them. The conversion of non-standard units and unshelled maize, the arbitration between GPS and reported area, and the handling of rounded answers each move PFP-N by amounts comparable with the trend being studied. We recommend that statistical offices publish grain-equivalent factors for unshelled maize alongside the unit factors. We recommend that analyses report their conversion choices and a sensitivity range. And we recommend that decision logs be released with code, so that a reader can change a choice and see its effect. Crop cuts on a sub-sample of survey plots, as in recent LSMS methodological work [@carletto2015; @abay2020], would anchor farmer-reported yields.

## 5.5 Limitations

PFP-N is an average product. It falls when N rates rise even if the response is unchanged, and it mixes the yield a plot would give without N with the response to N. We address this with AE, which is estimated from cross-sectional comparison, not from experiments. Unobserved differences between fertilizer users and non-users could bias its level, although there is no evident reason for that bias to grow over time. Five rounds give limited power to separate a trend from weather shocks. Our weather controls are monthly and on a 10 km grid; they did not explain the low 2016 and 2024 rounds, so they may miss dry spells within the season, and the drought interpretation of those rounds rests partly on regional evidence [@archer2017] [REFERENCE NEEDED for 2023/24]. The 2024 round has only district locations, so its weather is at district level, and the spatial field is at district level in every round. The shelling ratio comes from Zambian trials and crop cuts. The husk share is an assumption. And whether IHS "unshelled" harvests include husks is not documented. The sensitivity analysis covers this uncertainty but does not remove it.

# 6. Conclusion

Five rounds of Malawi's national surveys, processed with every choice logged, do not support the claim that maize yield response to N has been declining. PFP-N fell moderately across cross-sections, by about 2% per year even after controlling for weather, management and location, through lower yields that were concentrated in one region and in two low rounds. The fall is fragile within households and under plausible conversion choices, and the agronomic efficiency of N rose. Claims about trends in fertilizer response should rest on the same measurement repeated over time, with documented conversions and sensitivity ranges. Malawi's surveys make that possible.

# CRediT authorship contribution statement

D. Hougni: Conceptualization, Data curation, Formal analysis, Methodology, Software, Visualization, Writing – original draft. [co-authors to be confirmed]

# Declaration of generative AI and AI-assisted technologies in the writing process

During the preparation of this work the author used Claude (Anthropic) to write and run analysis code, prepare decision cards, check references against Crossref and draft text. All data decisions were taken by the author and are logged. The author reviewed and edited the content and takes full responsibility for it.

# Declaration of competing interest

The authors declare no competing interests.

# Data and code availability

IHS and IHPS microdata are available from the World Bank Microdata Library [@ihs_cs; @ihps]. Scripts, configuration and the decision log are at github.com/shadowhgni/MWI_maiz_PFP_N. Plot-level files with household identifiers and coordinates are not redistributed.

# References

[[REFERENCES]]

\newpage

# Figure captions

**Fig. 1.** Survey data used in this study. (a) Enumeration areas (EAs) of the main sample, coloured by the EA median of partial factor productivity of nitrogen (PFP-N, kg grain per kg N); grey lines, administrative boundaries; labels name the three administrative regions. (b) Number of main-sample maize plots in each survey round, for the cross-sections and the IHPS panel. Each survey year denotes the rainy season that ends in that year (2010 = 2009/10).

**Fig. 2.** PFP-N fell in the Central and Southern regions but not in the North. Survey-weighted geometric mean PFP-N (95% confidence interval, CI) in each round, for Malawi and its three regions (cross-sections, blue) and for the IHPS panel (orange, national only). Crosses mark the reference round (2010); filled circles, rounds whose difference from 2010 has a 95% CI that excludes zero; open circles, rounds whose difference does not. Dashed lines, fitted log-linear trends of the cross-sections. Trends (% per year, 95% CI): Malawi −1.67 (−2.29 to −1.05); North +0.75 (−0.26 to +1.77); Central −2.87 (−3.62 to −2.11); South −2.24 (−3.46 to −1.01); IHPS panel with household fixed effects −0.94 (−2.20 to +0.33). The 2016 and 2024 rounds followed El Niño seasons.

**Fig. 3.** Most of the variation in PFP-N lies between plots and households, not between years. Share of the variance of log PFP-N at each level (plot, household, EA, district, survey round), estimated with a linear mixed model with crossed random intercepts, for the main cross-section sample, the strict sample (L5) and the IHPS panel. Labels give shares of 5% or more.

**Fig. 4.** The sign of the trend depends on how survey answers are converted to grain. (a) Trend in PFP-N (% per year, 95% CI) after each step of a cumulative robustness ladder and for sensitivity checks on the main sample (L4). L1, harvest converted only where the unit label states a weight, any maize plot; L2, World Bank conversion factors for the other units; L3, corrections for implausible plot areas and yields, and an N window of 10–300 kg N ha^^−1^^; L4, sole maize only (main sample); L5, flagged plots and robust outliers removed. S1, GPS plot area only; S2, area reduced by the reported planted share; S3, World Bank factors for every unit; S4, label units only; S5, shelling ratio of 0.60, 0.85 or 1.00 instead of 0.75; S6, unshelled harvests removed; S7, households with GPS-measured plots only; S8, unshelled harvests measured in ox-carts removed. Blue, cross-sections; orange, IHPS panel with household fixed effects; filled symbols, CI excludes zero. (b) Trend in PFP-N against the shelling ratio applied to unshelled harvests; the sample was rebuilt from raw data for each ratio. Solid lines with bands, all plots (95% CI); dashed lines, unshelled ox-cart harvests removed. Grey band, grain-to-cob ratios measured in trials and crop cuts, allowing about 10% of cob weight for the husk (0.68–0.86); solid vertical line, the main assumption (0.75); dotted vertical line, the ratio implied by the survey itself across all units (0.46).

**Fig. 5.** Combining sources of different kinds produces an apparent decline. (a) The published Malawi series (black; redrawn from Fig. 2 of [@!burke2022stoten]; horizontal bars, study period; vertical bars, reported range) and the IHS cross-section means of this study (blue triangles, 95% CI). (b) PFP-N by data source: median and interquartile range, for farmer-reported (blue) and measured (teal) sources. Plots or trials per source: national surveys (IHS) 11,622; RHoMIS 26; other surveys 19; crop cuts 145; on-farm trials 3,543; on-station trials 127. (c) Slope of the published series (kg grain per kg N per year) when each study is left out in turn.

**Fig. 6.** The agronomic efficiency of N on farmers' fields did not decline. Extra grain per kilogram of N (agronomic efficiency, AE; 95% CI) on farmers' fields in each round and pooled over rounds, estimated by unadjusted regression (blue), propensity-score matching (orange) and entropy balancing (green). Grey bands and dotted lines, median and 95% CI of trial-level AE in on-farm trials (31.5; 30.0–32.9; 2,181 trials) and on-station trials (20.0; 14.9–29.0; 57 trials).

**Fig. 7.** Weather, management and location do not explain the decline. Change in PFP-N, yield and N rate from 2010 (%, 95% CI) in each round, from a spatial model with round effects and a spatial random field (sdmTMB, survey weights, 11,381 cross-section plots). Blue, no controls; orange, tier 1 controls: water balance of January–March (SPEI) and its square, growing degree days between planting and harvest, organic fertilizer, month of planting and improved seed. Crosses mark the reference round (2010); filled circles, CI excludes zero; open circles, CI includes zero. Per-year trends, the least-squares slope through the round effects (% per year, 95% CI), without and with controls: PFP-N −2.06 (−2.39 to −1.73) and −2.16 (−2.53 to −1.78); yield −2.20 (−2.53 to −1.87) and −2.23 (−2.61 to −1.86); N rate −0.14 (−0.40 to +0.13) and −0.08 (−0.38 to +0.22).

**Fig. 8.** The decline is concentrated in the centre of the country and survives most checks. (a) Local trend in PFP-N (% per year) from a model whose time slope varies in space, with tier 1 controls; cells within 60 km of a surveyed district location. (b) Trend in PFP-N (% per year, 95% CI) by estimator (top) and robustness check (bottom). Estimators: the main spatial model; the same on the 2013–2024 rounds; the same with the spatial field on EA coordinates (2010–2019); fixed-effects models with round effects or a linear year, with or without district fixed effects (FE); the panel with household FE; and the mean local slope of the model in (a). Checks, all with district FE and tier 1 controls: ladder rungs L1–L5 and checks S6 and S8 as in Fig. 4; EA-located plots only (no 2024); planting month or half-month on 2013–2024 plots; planting half-month on all rounds, with the half unknown as its own level; district-mean weather for every plot; no district FE; no survey weights; and the eight alternative weather indices (SPEI, SPI and rainfall anomaly over January–February, January–March and December–April). Blue, no controls; orange, tier 1 controls; green, tier 2 controls (crop left in the field, previous cultivation, burning, residue removal and tillage; 2013, 2019 and 2024). Filled symbols, CI excludes zero.

\newpage

[[FIG:figures/Fig1_data_map.png|160]]

**Fig. 1.**

[[FIG:figures/Fig2_pfpn_by_wave.png|160]]

**Fig. 2.**

[[FIG:figures/Fig3_variance_decomposition.png|120]]

**Fig. 3.**

[[FIG:figures/Fig4_robustness_ladder.png|160]]

**Fig. 4.**

[[FIG:figures/Fig5_mixing_sources.png|160]]

**Fig. 5.**

[[FIG:figures/Fig6_agronomic_efficiency.png|160]]

**Fig. 6.**

[[FIG:figures/Fig7_controlled_trend.png|160]]

**Fig. 7.**

[[FIG:figures/Fig8_local_trend_and_checks.png|160]]

**Fig. 8.**
