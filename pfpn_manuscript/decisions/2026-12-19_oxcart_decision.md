# Decision 2026-12-19: unshelled ox-cart harvests in the main sample (D10, D12)

Decided by the owner (DH) on 2026-12-19. The 2026-12-15 note on option A is kept unchanged; this is a new entry that reverses D1.

**D10.** Main sample L4 = option D. An unshelled ox-cart harvest stays in L4 and is converted at a fixed
**200 kg of grain per cart** in every region (config `harvest$oxcart_grain_kg_per_cart`; not estimated per run).
Other unshelled units keep cob kg x shelling ratio (0.77). The shelling-ratio grid (03b) changes only those; ox-carts stay at 200 kg.
Option B (unshelled ox-carts dropped) is part of L5 and is also rung S8; A (World Bank factor x ratio) and 150 / 250 kg per cart are checks.
Switch: config `harvest$main_sample_oxcart` = `fixed_grain` (D), `wb_factor` (A), `drop` (B).

**D12.** Missing covariates are not filled in: rows without a value leave the model that needs it, with the count per wave logged.

## Numbers after the rebuild (cross-section, survey-weighted, PFP-N, % per year, 95% CI)
| Option | Malawi | North | Central | South |
|---|---|---|---|---|
| D 200 kg (main) | +0.22 (-0.32, +0.76) | +1.42 | +0.18 | -2.12 |
| A World Bank x ratio | -1.75 (-2.38, -1.13) | +0.76 | -3.01 | -2.24 |
| B dropped | +0.47 (-0.13, +1.08) | +1.42 | +0.35 | -2.12 |
| 150 kg | +0.87 (+0.31, +1.42) | +1.89 | +1.15 | -2.04 |
| 250 kg | -0.28 (-0.82, +0.26) | +1.06 | -0.57 | -2.18 |

Evidence for 200 kg (table `RV12_oxcart_implied.csv`, not used to set the value): grain per cart implied by same-EA
neighbours about 206 (Central), 182 (North), 239 (South) kg; CIs wide in North and South (few ox-cart plots).
The 150 and 250 checks span these. L4 has 15,222 plots (was 15,185): the area rules and yield cap use yield, which moves with the ox-cart conversion.
