# COPY_LIST - what to copy to the cluster (Z:) and what to bring back

Prepared 2026-12-21 for the model steps 03f, 03r and 03s (main and variant nooxcart; 03s added in round 4 task 3). Read `README.md` for the order of the steps.

Terms: **PC project** = the project folder on your PC (the folder that holds `pfpn_manuscript`)
(called `<PC>` below). **Z: project** = the project folder on the cluster, seen from Windows as `Z:\<PROJECT>\`
(placeholder `<PROJECT>`: you choose the name; `Z:` is your cluster home folder, so the same folder is `~/<PROJECT>` in PuTTY).
`<PROJECT>` is what goes into `PFPN_ROOT` in the two job scripts.

**Privacy:** the plot tables (`analysis_plots.rds`, `survey_covariates.rds`, `rain_jfm_now_plots.rds`) hold household
IDs and field coordinates. Copy them to the CIMMYT cluster only (internal), never to a public place; the GitHub repo is
public and ignores `*.rds` and `data/`.

Z: must be mapped (Explorer shows `Z:` connected) before any copy. Copy with Explorer, or with the PowerShell block at the end.

## A. PC to Z: (before the run). Total about 12 MB

The pipeline needs only the interim plot tables of the earlier steps, not the 2 GB `pfpn_compiled/`. `run_all.R` stops
if any of its 43 step scripts is missing, so the whole `scripts/` folder goes, not only 03f, 03r and 03s.

| # | From (`<PC>\...`) | To (`Z:\<PROJECT>\...`) | Size | Why |
|---|---|---|---|---|
| 1 | `pfpn_manuscript\scripts\` (all `*.R`; the `*.py` may go too) | `pfpn_manuscript\scripts\` | 1.2 MB | run_all.R, lib, 03f, 03r (all step scripts must exist) |
| 2 | `pfpn_manuscript\params\config.yml` | `pfpn_manuscript\params\config.yml` | 24 KB | every path and option |
| 3 | `pfpn_manuscript\params\variants\nooxcart.yml` | `pfpn_manuscript\params\variants\nooxcart.yml` | 1 KB | variant overlay |
| 4 | `pfpn_manuscript\hpc\` (check_hpc.R, run_models_hpc.R, jobs\, README.md, COPY_LIST.md) | `pfpn_manuscript\hpc\` | small | this route |
| 5 | `pfpn_manuscript\interim\analysis_plots.rds` | same path | 4.2 MB | 03f, 03r input (step 02) |
| 6 | `pfpn_manuscript\interim\survey_covariates.rds` | same path | 0.8 MB | 03f, 03r input (step 01c) |
| 7 | `pfpn_manuscript\interim\rain_jfm_now_plots.rds` | same path | 0.4 MB | 03f, 03r input (step 01g) |
| 8 | `pfpn_manuscript\interim\rain2050_cells.rds` | same path | 0.3 MB | 03f scenarios (step 01g) |
| 9-12 | the same four files from `pfpn_manuscript\variants\nooxcart\interim\` | same paths | 4.2 + 0.8 + 0.4 + 0.3 MB | variant inputs |
| 13 | `pfpn_manuscript\tables\harvest_units_by_wave.csv` and `area_rules_summary.csv` | same paths | 14 KB | run_all.R checks them in a variant run |
| 14 | `pfpn_manuscript\decisions\2026-12-14_03h_revision_decisions.md` and `pfpn_manuscript\variants\nooxcart\decisions\2026-12-14_03h_revision_decisions.md` | same paths | small | 03f appends one row; copy so the cluster copy continues the PC text (see C) |

Create these empty folders on Z: (check_hpc.R also creates them if missing): `pfpn_manuscript\tables`, `figures`,
`supplement`, `reports\figures`, `decisions`, `interim`, `logs`, and the same under `pfpn_manuscript\variants\nooxcart\`.

**Do not copy the model caches** `interim\rc_cv.rds`, `rc_model.rds`, `rc_model_additive.rds`, `rc_model_choice.rds`,
`MA1_plot_ae.rds`, `CF1_plot_cate.rds`: they are outputs of this run. With `rc_cv.rds` present and an unchanged sample and
config, 03f REUSES the spatial CV (about 8 minutes instead of 30 to 120). Copy `rc_cv.rds` only if you want that
shortcut (and then only the one of the matching analysis).

If you run `03r` alone (`PFPN_ONLY=03r`), also copy `interim\rc_model_choice.rds` and `tables\RC1_model_choice.csv` of that analysis
(check_hpc.R lists them as missing otherwise).

## B. Leave out

`.git`, `.superpowers`, `.claude`, `.Rhistory`, `.Rproj.user`, `Rplots.pdf`, `__pycache__`, `.pytest_cache`, `*_cache`
folders, `pfpn_compiled/` (2 GB; not needed by 03f/03r), `pfpn_manuscript\drafts\` (Word/PDF drafts), `reports\`,
`figures\`, `supplement\`, `tables\` (except the two files in row 13), `archive\`, `tests\`, `docs\`, `logs\` and
`validation\` of the PC, `interim\models.rds`, `controlled_models.rds`, `rf_ae_model.rds`, `w5_shap.rds` and every other
interim file not in the table (hundreds of MB, not read by 03f/03r), `params\templates\` (Word template), `*.docx`, `*.pptx`.

## C. Z: to PC (after the run): read `hpc_outputs_main.txt` and `hpc_outputs_nooxcart.txt`

Each run writes `pfpn_manuscript\hpc\hpc_outputs_<main|nooxcart>.txt` listing every file it wrote, with size and md5.
Copy back **those files**, to the same relative path in the PC project (the paths in the list are relative to the
project root). Typical content:

| Copy back | Path (main; the variant's are under `pfpn_manuscript\variants\nooxcart\`) | Note |
|---|---|---|
| tables | `pfpn_manuscript\tables\RC1_model_choice.csv`, `RC2_*`, `RC3_*`, `RC4_*`, `RC6_oof_bias.csv`, `MA1_model_ae.csv`, `MA1c_model_ae_fit.csv`, `CF1_causal_forest_ae.csv` | small; needed by 04, 04e, 04j, 05, 06 |
| model objects | `pfpn_manuscript\interim\rc_model_choice.rds`, `rc_model.rds`, `rc_model_additive.rds`, `rc_cv.rds`, `MA1_plot_ae.rds`, `CF1_plot_cate.rds`, and the folder `pfpn_manuscript\interim\fits\` (M1.rds ... M6.rds, from 03r and 03s) | about 120 MB each for the three `rc_model*.rds`; copy them so the PC can reuse the fits without rerunning |
| tables of 03s | `pfpn_manuscript\tables\RC7_curves_by_wave.csv`, `RC7b_curves_by_wave_rug.csv`, `RC7c_curves_by_wave_fit.csv` | small; read by 04k, 06 |
| decision log | `pfpn_manuscript\decisions\2026-12-14_03h_revision_decisions.md` | **do not overwrite** the PC file (it may have been edited since the copy); open both and paste the new rows from the Z: copy (the appended block at the end) |
| logs | `logs\run_log.txt`, `logs\errors.csv` | **do not overwrite** the PC logs; read them on Z: or append the new lines. Rows in `errors.csv` are a loud failure record: read them before trusting the tables |

Do not copy back `interim\MANIFEST.csv` (run_all.R rewrites it from the few files on Z:, so it is incomplete) nor the SLURM
logs `logs\pfpn_models_*_<jobid>.out/.err` unless you want to keep them (small).

After copying, check each file against the md5 of the list (PowerShell: `Get-FileHash -Algorithm MD5 <file>`; the list
uses lower-case hex). A mismatch means a broken copy (Z: disconnects): copy again.

## D. PowerShell block for part A (optional; run on the PC, Z: mapped)

```powershell
$pc = "<PC>"           # fill in: the project folder on your PC
$z  = "Z:\<PROJECT>"        # fill in
$files = @(
  "pfpn_manuscript\params\config.yml", "pfpn_manuscript\params\variants\nooxcart.yml",
  "pfpn_manuscript\interim\analysis_plots.rds", "pfpn_manuscript\interim\survey_covariates.rds",
  "pfpn_manuscript\interim\rain_jfm_now_plots.rds", "pfpn_manuscript\interim\rain2050_cells.rds",
  "pfpn_manuscript\variants\nooxcart\interim\analysis_plots.rds", "pfpn_manuscript\variants\nooxcart\interim\survey_covariates.rds",
  "pfpn_manuscript\variants\nooxcart\interim\rain_jfm_now_plots.rds", "pfpn_manuscript\variants\nooxcart\interim\rain2050_cells.rds",
  "pfpn_manuscript\tables\harvest_units_by_wave.csv", "pfpn_manuscript\tables\area_rules_summary.csv",
  "pfpn_manuscript\decisions\2026-12-14_03h_revision_decisions.md",
  "pfpn_manuscript\variants\nooxcart\decisions\2026-12-14_03h_revision_decisions.md")
foreach ($f in $files) { New-Item -ItemType Directory -Force -Path (Split-Path "$z\$f") | Out-Null; Copy-Item "$pc\$f" "$z\$f" -Force }
foreach ($d in "pfpn_manuscript\scripts", "pfpn_manuscript\hpc") {      # folders, without caches and without outputs
  robocopy "$pc\$d" "$z\$d" /E /XD __pycache__ .pytest_cache /XF hpc_outputs_*.txt *.pyc
}
foreach ($d in "tables","figures","supplement","reports\figures","logs","interim") { New-Item -ItemType Directory -Force -Path "$z\pfpn_manuscript\$d","$z\pfpn_manuscript\variants\nooxcart\$d" | Out-Null }
New-Item -ItemType Directory -Force -Path "$z\logs" | Out-Null
```

(`robocopy` exit codes 0-7 are success.) Then, in PuTTY, check the line endings of the job scripts
(`file pfpn_manuscript/hpc/jobs/*.sh` must not say "CRLF"; fix with `dos2unix`).
