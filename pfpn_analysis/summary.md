# PFP-N of sole maize in Malawi: data robustness and variation in space and time

Generated 2026-10-03 18:08 from ../pfpn_compiled/pfpn_unified.rds.
Tables in `tables/`, figures in `figures/`. Key findings computed in this run:

- No survey weights in the compiled data: results describe the sampled plots, not the population of Malawian maize plots.
- Robust outliers (|median/MAD z| > 4 on log yield, log N or log PFP-N, per source): 560 of 22507 rows (2%).
- Plot area (8960 plots with GPS and reported area): median reported/GPS = 1.07; median-regression slope on log GPS area = -0.46 (small plots are over-reported, large plots under-reported). Yield and N rates inherit this error; PFP-N does not (largest change when swapping areas: 4.4e-14%).
- Trial frontier (5114 trial rows, N 0-130 kg/ha): 4% of survey plots exceed the trials' 95th-percentile yield at the same N (22% exceed the trial median). Shares well above 5% point to over-reported harvests, under-reported N or unit-conversion errors, unless trials in Malawi are not representative of farm conditions.
- National median PFP-N by wave: IHS3 2010/11 18.1 [17.4-20.3]; IHPS 2013 17.4 [15-18.5]; IHS4 2016/17 17.4 [17.4-19.6]; IHS5 2019/20 21.7 [20.8-21.7]; IHS6 2024/25 21.7 [21.7-21.7] kg/kg.
- Spatial pattern: the GAM smooth ranges from x0.61 to x1.39 the national PFP-N level across Malawi.
- Spatial pattern stability: wave-specific smooths change AIC by -39.9 (the geography of PFP-N changes between waves).
- Wave effects vs IHS3 2010/11 (robust GAM): log PFP-N / IHPS 2013: -6%; log PFP-N / IHS4 2016/17: -2%; log PFP-N / IHS5 2019/20: +14%; log PFP-N / IHS6 2024/25: +6%; log yield / IHPS 2013: +1%; log yield / IHS4 2016/17: -12%; log yield / IHS5 2019/20: +8%; log yield / IHS6 2024/25: +79%; log N rate / IHPS 2013: +9%; log N rate / IHS4 2016/17: -9%; log N rate / IHS5 2019/20: -6%; log N rate / IHS6 2024/25: +70%. Because log PFP-N = log yield - log N, these show whether PFP-N changes come from yields or from N rates.
- Variance of log PFP-N: wave (fixed) 0.4%, district 4.8%, EA within district 9.7%, household within EA 32.8%, plot (residual) 52.3%. Most variation between plots within the same place points to farm management and measurement error rather than geography or year.
- Sensitivity: across 7 data-quality scenarios, wave effects vary by IHPS 2013 5 points; IHS4 2016/17 8 points; IHS5 2019/20 3 points; IHS6 2024/25 4 points. Conclusions that hold in every scenario are robust to the known data problems.

## How to read the robustness part

- PFP-N (harvest kg / N kg on the same planted area) is immune to plot-area error, which is the
  best documented weakness of survey yields; it remains exposed to errors in harvest quantity,
  harvest unit conversion, fertilizer quantity and fertilizer N content.
- Trials are a benchmark, not ground truth: they show what yields are attainable at a given N
  rate under researcher management. Survey plots far above the trial frontier are more likely
  measurement errors than exceptional farmers.

## How to read the space-time part

- Wave effects and spatial patterns are from robust GAMs (scaled-t errors) with an EA random
  effect; the yield and N-rate models show which of the two drives PFP-N differences.
- 'PFP-N at common N' removes the mechanical effect of N rate (PFP-N falls as N rises).
- IHS6 plots are placed at district centroids (no EA coordinates released), so they add little
  to the spatial smooth; IHS3 areas are farmer-reported, which affects yield and N rate but not PFP-N.
