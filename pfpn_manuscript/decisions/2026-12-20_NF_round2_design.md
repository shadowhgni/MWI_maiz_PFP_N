# NF revision round 2 (2026-12-20): design

Owner comments of 2026-12-20 on the NF figures and personal report (chat). Output names `2026-12-20_01h.*`; the
personal report is delivered as .docx. Branch `revision-2026-12-13`, never pushed. Global rules of the
2026-12-19 design (`2026-12-19_NF_revision_design.md`) still hold.

## Owner decisions (2026-12-20, chat)

| # | Decision |
|---|---|
| R1 | EiA analytics use the exact coordinates; only the published layer / Fig 1a is aggregated (confirmed, no change). |
| R2 | Fig 4b gets a spatial random forest row: trend = slope of the forest's SHAP value for survey year (option A), 95% CI from a spatial-block bootstrap. The prediction-ratio trend (B) is a check in the personal report. |
| R3 | Fig 8 gets a fifth method: spatial random forest of maize yield (kg/ha; owner unsure between kg/ha and log; Claude's call kg/ha for consistency with the other four methods, log yield + back-transform as a check behind a config switch). Plots with N from 0 to 300 kg/ha. AE-N per plot = (prediction at its N - prediction at N = 0) / N, mean per wave. SHAP of N gives the forest's response curve. |
| R4 | 2050 response curve vs today's: exponential (Mitscherlich, RV11 form) and the forest's SHAP-N curve. 2050 = SR6 SSP2-4.5 rain; 2050 El Nino = 2050 El Nino-group rain plus higher unevenness: each cell's dekadal CV set to the 90th percentile of its observed Jan-Mar CV (default not objected; alternatives CV x 1.25 or 2024 values). |
| R5 | AIDI 2023/24 maize crop cuts (Malawi, 1,049 fields) join EiA 2022/23 as one source "Crop-cut surveys" in all figures; source of data `COPY_OF_CHIDUWA ... - Data/output/2025-09-05.2024_mwi_zmb_maize_new_cols_03.rds` (read only, names dropped on read). Yield = `all_gr_yield_kg_ha` (measured + ratio-estimated, flagged); fields with yield > 12,000 kg/ha or N > 1,000 kg/ha out; measured-only as a check (default not objected). |
| R6 | Personal report: the whole analysis and its figures rerun excluding ox-cart harvests (option B, `main_sample_oxcart: drop`), shown beside the main results; Fig 2 and Fig 4a in both versions. |
| R7 | Figure fixes: Fig 1 more space between the legends of a and b, panel b CIs dodged vertically; Fig 2 years exactly under tag "a"; Fig 3 on-farm trials as points with error bars (Claude's call, irregular years) and a text sentence on their higher N rates; Fig 6 IQR band removed; Fig 7b all bands lighter, the three "IHS within 20 km" lines with distinct line types; Fig 8 survey methods back to dodged points + error bars per wave (no bands), trial references keep their bands. |
| R8 | Personal report: Fig 5 IHPS with a plot random effect (256 of 3,066 panel plots repeated; weakly identified, said so); Fig 7a explanation (control-plot yields fell 687 -> 560 kg/ha, fertilised N rate flat, control plots smaller and more manured). |

## Approaches

- Variant run (R6): A) a config overlay `params/variants/nooxcart.yml` selected by env var `PFPN_VARIANT`, writing
  interim/tables/figures under `pfpn_manuscript/variants/nooxcart/` - one pipeline, no copy (chosen); B) a copy
  of the project (diverges); C) only the existing S8 rows (does not give "the whole analysis").
- RF trend (R2): A) SHAP-year slope (owner); B) prediction ratio (check).
- RF AE (R3): kg/ha (main) vs log yield (check, `rf_ae.scale`).

## Left to the builder

Bootstrap size, tree count and block count go in config (`rf:` block); the 2050 forest curve uses the same
scenario cells as SR6. AIDI moisture basis: as delivered (dry grain); stated in the SI.
