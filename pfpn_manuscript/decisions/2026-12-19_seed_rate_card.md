# Seed-rate decision card (2026-12-19)

Status: **WAITING FOR THE OWNER.** Nothing below has been applied: `seed_kg` in `interim/survey_covariates.rds` is the raw converted value, and the flags are only counted. Task 3 must not start before the owner picks A, B, C or D.

## What was measured

Seed rate = `seed_kg / area_ha` per maize plot of the L4 sample (L4 = main analysis sample, 200 kg grain per ox-cart). `seed_kg` is the sum over the plot's maize rows of quantity (`ag_g04a`) x unit (`ag_g04b`: kilogram x1; gram / 1000; "N kg bag" x N; "other (specify)" and blank = NA). A plot with any unconvertible row has no seed rate. Thresholds are in `config.yml` (`covariates: seed_rate_flag_kg_ha: [5, 100]`): below 5 kg/ha or above 100 kg/ha is flagged. From memory (not checked in this session), recommended maize seed rates in Malawi are about 25 kg/ha, so the median of 20-25 kg/ha in every source is plausible.

Plots with a known seed rate, and flagged plots, per source and wave (aggregates only; table: `pfpn_manuscript/tables/S_seed_rate_flags.csv`). Percentiles in kg/ha.

| Source | Wave | Plots with seed rate | Below 5 kg/ha | Above 100 kg/ha | 5th pct | Median | 95th pct |
|---|---|---|---|---|---|---|---|
| IHPS_2010 | 2010 | 633 | 116 (18.3%) | 46 (7.3%) | 0.0145 | 18.6 | 128 |
| LSMS_1003_2010-2011 | 2010 | 3284 | 62 (1.9%) | 30 (0.9%) | 7.98 | 22.9 | 53 |
| IHPS_2013 | 2013 | 633 | 33 (5.2%) | 9 (1.4%) | 4.94 | 24.7 | 63.6 |
| LSMS_2248_2013 | 2013 | 1375 | 49 (3.6%) | 47 (3.4%) | 6.78 | 24.7 | 82.4 |
| IHPS_2016 | 2016 | 846 | 18 (2.1%) | 9 (1.1%) | 7.02 | 21.7 | 58.8 |
| LSMS_2936_2016-2017 | 2016 | 2091 | 38 (1.8%) | 15 (0.7%) | 7.49 | 22.5 | 56.2 |
| IHPS_2019 | 2019 | 584 | 6 (1%) | 16 (2.7%) | 8.24 | 24.7 | 82.4 |
| LSMS_3818_2019-2020 | 2019 | 1486 | 18 (1.2%) | 35 (2.4%) | 7.91 | 23.3 | 74.1 |
| IHPS_2024 | 2024 | 777 | 19 (2.4%) | 23 (3%) | 7.48 | 20.9 | 70.7 |
| LSMS_8507_2024-2025 | 2024 | 3329 | 53 (1.6%) | 81 (2.4%) | 7.41 | 20.6 | 61.8 |

Share of L4 plots with a known `seed_kg` is 98-100% in nine sources and 89.7% in IHPS 2010 (117 maize rows in the raw file have neither quantity nor unit). Those plots stay NA and leave the models that need seed rate (D12): no value is filled in.

## The IHPS 2010 small-value pattern

IHPS 2010 has 18.3% of plots below 5 kg/ha, against 1.0-5.2% in the other sources, and its 5th percentile is 0.0145 kg/ha (about 15 g per hectare). Evidence read from the raw files (maize rows only):

- 68 of the 633 IHPS 2010 plots have `seed_kg` below 0.1 kg (median 0.0225 kg on a median 0.45 ha plot), against 19 of 3,284 in the cross-sectional 2010 survey.
- The "gram" unit is bimodal in every wave. IHPS 2010: of 198 maize rows in grams, 122 have a quantity of 50 or less (median 17.5), 26 are 51-499 and 50 are 500 or more. The cross-section 2010 shows the same shape (338 of 512 at 50 or less) and IHPS 2013 too (41 of 49).
- Reading: a quantity such as 2, 5 or 10 with the unit "gram" is most likely kilograms ticked as grams (unit mis-tag), while 250-500 "grams" is a real quantity. I have not verified this against the questionnaire or the interviewers; it is an inference from the distribution.
- Above 100 kg/ha (1-3%): median seed 25-40 kg on plots of median 0.14-0.2 ha, i.e. small plots (very small GPS area) rather than a unit error; the area rules (01_area_rules.R) already treat the area side.

## Options

| | What it does | Effect on results | Risk |
|---|---|---|---|
| A. Keep and flag | Use seed rate as converted; flag below 5 and above 100 in tables | Keeps the largest sample; IHPS 2010 seed rates are biased low for about 18% of its plots | A seed-rate covariate with false near-zero values can absorb yield differences wrongly |
| B. Set NA outside [5, 100] kg/ha | Flagged plots leave the models that use seed rate (counted per wave) | Loses 1-5% of plots per source, 18% of IHPS 2010; no value is invented | IHPS 2010 loses weight in the panel models; true low seeding is dropped too |
| C. Cap (winsorise) at 5 and 100 | Replace the flagged value by the threshold | Keeps all plots | Fabricates a seed rate; contrary to D12 and the owner's rule of 2026-12-19 (drop, do not fabricate): not recommended |
| D. Fix the unit, then B | Treat a "gram" quantity of 50 or less as kilograms, then apply B to what is still outside [5, 100] | Recovers most of the IHPS 2010 plots (and the same pattern in other waves) | A guess about the interviewers' intent: needs your confirmation, ideally against the questionnaire |

## Recommendation

**B**: set NA outside [5, 100] kg/ha and count the plots lost per source and wave in the run log. It follows your rule of dropping missing seed rates instead of fabricating, and it is reversible with one config line (`seed_rate_flag_kg_ha`). D is the more informative choice, but only if you can confirm that small "gram" quantities are kilograms; if you can, choose D and I will implement it as a documented rule with its count per wave.

Choose A, B, C or D (or other thresholds). Until then, Task 3 is on hold for any model that uses seed rate.
