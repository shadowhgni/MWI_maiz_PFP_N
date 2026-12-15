# Unshelled ox-cart harvests: why keep A, and the case for B (and C)

Note for the owner, 2026-12-15 19h. Answers comment C69 on draft 09h and the follow-up question "what would be a good reason to keep A? is it that the sample size in 2010 and 2013 become too small?".

All numbers: main-sample (L4) cross-section plots, shelling ratio 0.77, survey weights, standard errors clustered by EA × wave. Trends are % per year with 95% CI. Script `pfpn_manuscript/scripts/03k_oxcart_options.R`; tables `pfpn_manuscript/tables/RV12_oxcart_options.csv` and `RV12_oxcart_counts.csv`.

## The three options

- **A (kept for the main sample).** All plots. Unshelled ox-cart harvests are converted with the World Bank factor for the plot's region, multiplied by 0.77.
- **B.** Unshelled ox-cart harvests are dropped (1,710 of 11,622 plots).
- **C (new).** Same plots as A. Central-region unshelled ox-carts use the North/South factor (388 kg) instead of the Central factor (682 kg).

## What we found

1. **The World Bank factor is implausible in Central.** The factor file gives a shelled ox-cart as 468 kg in every region. An unshelled ox-cart is 388 kg in North and South but 682 kg in Central. A cart of cobs cannot hold more grain than a cart of grain. The Central value is 1.46 times the shelled value; the North/South value is 0.83 times. The data documentation does not say how the factors were derived (we found no method note).
2. **Unshelled ox-carts are concentrated in early Central plots.** In Central they are 44% of plots in 2010 and 47% in 2013. That falls to 22% in 2016, 10% in 2019 and 3% in 2024. In North and South they are below 5% in most waves; the exception is North in 2013 (29%). 85% of all unshelled ox-cart plots are in Central.
3. **These plots look like a conversion problem, not like different farms.** Their median converted harvest is 1,050 kg in every wave, which is exactly two Central carts (2 × 682 kg × 0.77). Their median yield is 2,280–2,540 kg ha^−1, against 990–1,330 kg ha^−1 on other plots. Their median N rate is no higher (48–65 against 57–69 kg N ha^−1).

## Trends (PFP-N, % per year)

| | Malawi | North | Central | South |
|---|---|---|---|---|
| A main | −1.73 (−2.35 to −1.11) | +0.71 (−0.30 to +1.74) | −2.96 (−3.71 to −2.20) | −2.25 (−3.47 to −1.01) |
| B ox-cart dropped | +0.44 (−0.16 to +1.05) | +1.35 (+0.24 to +2.48) | +0.34 (−0.51 to +1.19) | −2.13 (−3.36 to −0.88) |
| C Central at N/S factor | −0.67 (−1.22 to −0.11) | +0.71 (−0.30 to +1.74) | −1.12 (−1.80 to −0.44) | −2.25 (−3.47 to −1.01) |

The N-rate trend is close to zero under all three options (Malawi −0.09 in A and C, −0.44 in B). Under each option, the PFP-N trend therefore follows the yield trend: A −1.82, B 0.00, C −0.76.

**What this means.**
- The national decline in A comes mostly from early Central unshelled ox-cart plots. Remove them (B) and there is no national trend. Convert them with the factor the other regions use (C) and the decline is less than half.
- The South declines by about 2% per year under every option. Unshelled ox-carts are almost absent there, so this decline is not a conversion artefact.

## Why keep A for the main sample (the honest reasons)

**Sample size is not the reason.** After B, 2010 keeps 2,462 plots and 2013 keeps 961. That is enough to estimate a wave mean.

The reasons are:

1. **B selects plots by wave and by region.** It removes 44% of Central plots in 2010 but 3% in 2024. The plots that remain in early Central are a different mix from those in late Central: households that sell or store shelled grain, households with no ox-cart, and so on. The trend in B therefore compares different kinds of farms over time. That is a selection bias of its own, even if it is smaller than the conversion error.
2. **The error lies in the factor, not in the farmer.** The farmer reported a real harvest in a real unit. Dropping the plot throws away a correct observation because our conversion is wrong. A fix for the factor (C) keeps the farm and corrects the step that is in doubt.
3. **A follows the published, documented conversion.** Anyone repeating the analysis with the World Bank files gets A. B and C depart from the official factors and need a justification the reader can check.
4. **A is conservative for the paper's claim.** The paper's claim is that the evidence for a decline is not robust. A gives the largest decline, so showing that the decline vanishes under B and halves under C makes that point. Using B as the main sample would build the conclusion into the sample.

## The case for B

- If a cart of cobs cannot be converted reliably (the harvests are heaped at whole carts, so the yield depends entirely on the factor), these plots carry no information on the harvest. Dropping them is then cleaner than converting them with any factor.
- B needs no assumption about the true Central factor.
- With B, the national trend is +0.44% per year (CI includes zero), and Central and North agree with it.

**Against B:** point 1 above (selection by wave and region). Also, North in 2013 loses 29% of its plots.

## The case for C

- C keeps every plot and changes only the factor that is physically impossible.
- It uses the factor the World Bank itself gives for the same unit and condition in the other two regions.
- **Against C:** we do not know that 388 kg is right for Central either. We only know that 682 kg cannot be right.

## Proposed wording, if you choose to report B and C as checks

"Unshelled harvests in ox-carts are concentrated in the Central Region in 2010 and 2013 (44% and 47% of plots). For them, the World Bank factor (682 kg per cart) exceeds the factor for a cart of shelled grain (468 kg), whereas the factor for the North and South (388 kg) does not. With the North/South factor, the national trend in PFP-N is −0.67% per year (95% CI −1.22 to −0.11). Without these plots it is +0.44% per year (−0.16 to +1.05). The decline in the South (about −2% per year) does not depend on this choice."

## Your decision

- **A1:** keep A as main and add B and C to the ladder and sensitivity checks (Fig. 6 / SI), with the wording above. This is my recommendation.
- **A2:** make C the main sample, with A and B as checks.
- **A3:** make B the main sample, with A and C as checks.
