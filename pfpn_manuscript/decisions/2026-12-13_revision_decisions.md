# Revision after the owner's comments on draft 2026-12-10_12h (2026-12-13)

Owner decisions (DH, in conversation, 2026-12-13):
- **Deliverables:** (A) the owner's personal report = one long dated Word report with every table, figure, map and alternative test; (B) the NF manuscript = the owner's tracked edits accepted into the Markdown source, a clean rebuilt .docx, plus a separate table answering every comment; a CGSpace report in IMRaD with its own structure and wording (no shared sentences with NF).
- **Figures:** all 8 main figures stay in the main text, renumbered in order of first citation (the Analysis limit of 6 display items is noted for later; internal review only). Supplementary items renumbered in citation order and gathered in one visible Supplementary Information file.
- **Sample count:** report 14,552 unique plots. The 633 IHPS-2013 panel plots in the main sample are the same records as IHS-2013 cross-section plots (R2_cs_panel_overlap.csv); they are used once in the cross-section models and once in the panel models, but are not counted twice in totals. Trend models are unchanged.
- **CHIRPS dekadal:** download from CHC rather than start OneDrive (the Spatial_data_repository copies are online-only).
- **Weather re-test:** test every index alone and in pairs, with and without round effects, in fixest and sdmTMB, plus a spatial random forest with SHAP; the owner chooses the main control after seeing the results.

Technical choices made by Claude (reversible; config switches in `params/config.yml`):

| # | Choice | Options | Picked | Why | Switch |
|---|---|---|---|---|---|
| R-T1 | Dekadal source | OneDrive repository; CHC download | CHC v2.0 Africa dekadal, new path /products/CHIRPS/v2.0/ (old /CHIRPS-2.0/ returns 404) | owner choice; same product as the monthly CHIRPS | `climate: chirps_dekadal_dir` |
| R-T2 | Dry dekad threshold | 10, 20, 30 mm | 20 mm | about two-thirds of the ~30 mm a maize crop needs per dekad at peak demand; a common agro-meteorological cut-off | `climate: dry_dekad_mm` |
| R-T3 | Soil for AE matching | SoilGrids global copies (online-only); iSDA (online-only); SoilGrids via /vsicurl/ for Malawi | SoilGrids 2.0 0-5 cm SOC, clay, pH via /vsicurl/ | readable now, ~1 km, open licence | `revision: soil_*` |
| R-T4 | Maize mask | MapSPAM 2014/2017/2020 asked; 2014 not on disk | mean of MapSPAM 2010, 2017, 2020 harvested area; cells with >= 1% of their area in maize | closest available to the owner's request | `revision: spam`, `maize_mask_min_share` |
| R-T5 | Median CI | percentile bootstrap of the median by EA cluster | kept, plus geometric mean with bootstrap CI | heaping puts 5% of plots exactly on the median value (21.74 = 500 kg / 23 kg N), so the median CI collapses to a point | `revision: bootstrap_B` |
| R-T6 | Spatial matching for AE | region; district; 0.1 deg cell; 50 km; 100 km | all five reported; region stays main | the owner asked to restrict spatially; results agree (R6_ae_spatial_soil.csv) | - |
| R-T7 | RF validation | random CV; spatial block CV; leave-one-round-out | spatial blocks (k-means, 10) and leave-one-round-out | random CV overstates skill with spatially clustered plots | `weather_retest: rf_blocks` |

Nothing here changes data values or drops raw rows.
