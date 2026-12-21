# pfpn_manuscript/hpc - run the slow model steps on the HPC

Prepared 2026-12-21. Nothing here was run on the cluster (Claude cannot reach it): the steps below are for you to run.
Files: `check_hpc.R` (pre-flight), `run_models_hpc.R` (runs the steps, writes the copy-back list),
`jobs/pfpn_models_main.sh`, `jobs/pfpn_models_nooxcart.sh` (sbatch jobs), `COPY_LIST.md` (what to copy).

What runs: step **03f** (spatial cross-validation of 6 yield models, model choice, response curves; 1.5-2 h on the PC),
step **03r** (counterfactual AE-N of every candidate model, causal forest; saves each fit to `interim/fits/<model>.rds`)
and step **03s** (round 4 task 3: yield response to N per survey wave, Malawi and each region, from every model M1-M6;
reuses the fits of `interim/fits/`; about 10 min on the PC), in this order, as one job per analysis:
main, and variant `nooxcart` (no unshelled ox-cart harvests). Their inputs are the interim plot tables of the earlier steps
(copied, not recomputed); their outputs are tables RC*, MA*, CF*, RC7*, plus the fitted-model files in `interim/` and `interim/fits/`.

## Why the two jobs are chained (not run together)

The output routing is separate: a variant writes only into `pfpn_manuscript/variants/nooxcart/...` (`load_cfg()` stops if an
overlay path equals a base path), so the two do not write the same files. They still must NOT run at the same time:
`run_all.R` takes a snapshot (size and time of every file) of the main output folders at the start of a variant run and
stops the run with an error if any main file changes during it. A main job running beside it would change those files and
kill the variant job. Therefore the variant job is submitted with `--dependency=afterok:<main job id>` (starts only when the
main job finished OK). Both also append to `logs/run_log.txt` and `logs/errors.csv`; chaining avoids interleaved lines too.
If the main job fails, the variant job stays pending with `DependencyNeverSatisfied`: cancel it with `scancel`.

## Goal 1: rerun the model steps on the HPC

Needs first: Z: mapped (Explorer shows it connected); R and the packages installed on the cluster (step 3 tells).

1. **PC (Explorer or PowerShell): copy the files** listed in `COPY_LIST.md` part A to `Z:\<PROJECT>\` (about 12 MB).
   Needs Z: mapped. Leave out `rc_cv.rds` if you want the CV recomputed on the cluster.
2. **PC (Explorer, notepad++ or VS Code): fill in the two job scripts** on Z: (`Z:\<PROJECT>\pfpn_manuscript\hpc\jobs\*.sh`).
   Save with **LF** line endings. In each: line 4 `-w hpc-nXX` -> your node (`hpc-n01` .. `hpc-n04`; look at `sinfo -N -l` first),
   and `PFPN_ROOT="__PFPN_ROOT__"` -> the full cluster path of the project folder (`~/<PROJECT>` expanded:
   `pwd` in PuTTY after `cd`; do not write `~`). If R needs a module, fill `R_MODULE` (see `module avail R` in step 3).
3. **PuTTY (login node): go to the project, check the files and the packages.**
   ```bash
   cd ~/<PROJECT>
   file pfpn_manuscript/hpc/jobs/*.sh                 # must say "ASCII text", not "with CRLF line terminators"
   module avail R 2>&1 | head                         # only if 'which R' prints nothing
   R --vanilla -e "source('pfpn_manuscript/hpc/check_hpc.R')"   # packages, smoke test, inputs, main + variant; ends "ALL CHECKS PASSED"
   ```
   If it prints FAILED with a list: install what it names (`R --vanilla -e 'install.packages(c("..."))'`), or copy the
   missing file, then run it again. Do not submit before it passes. (Running it on the login node takes about 30 s: fine.)
   One-line package version check only: `R --vanilla -e 'for (p in c("sdmTMB","TMB","mgcv","ranger","grf","WeightIt","fmesher","terra")) cat(p, as.character(packageVersion(p)), "\n")'`
4. **PuTTY: pilot.** Before 6 hours of work, test that the job starts and passes the pre-flight (one minute): submit the main job
   with a 10-minute limit; it will be cancelled by the time limit after it has printed the first CV lines, which proves the whole
   chain (module, paths, packages, inputs, logging) works:
   ```bash
   cd ~/<PROJECT> && mkdir -p logs
   sbatch --time=00:10:00 pfpn_manuscript/hpc/jobs/pfpn_models_main.sh
   squeue -u $USER
   tail -f logs/pfpn_models_main_<jobid>.out          # Ctrl-C to stop watching; expect "pre-flight passed" then "CV block 1 of 10"
   ```
   If the pilot started, `scancel <jobid>` (or let the limit end it). A job killed by the limit writes no `hpc_outputs_*.txt` (that is normal).
   The pilot may leave `logs/run_log.txt` lines and, if 03f got far enough, nothing else; the real run overwrites everything it writes.
5. **PuTTY: submit the real jobs** (this asks the cluster for 4 CPUs, 32G, 6 h each; node-hours about 24 for both, if both run to the limit; the
   real time is expected at 1-3 h each). Main first, then the variant chained to it:
   ```bash
   cd ~/<PROJECT> && mkdir -p logs
   JID=$(sbatch --parsable pfpn_manuscript/hpc/jobs/pfpn_models_main.sh); echo "main job $JID"
   sbatch --dependency=afterok:$JID pfpn_manuscript/hpc/jobs/pfpn_models_nooxcart.sh
   ```
6. **PuTTY: watch.**
   ```bash
   squeue -u $USER                                     # R = running, PD = pending (the variant says Dependency until main ends)
   tail -f logs/pfpn_models_main_$JID.out              # "CV block i of 10 ... about X min left"; Ctrl-C to stop watching
   tail -n 5 logs/run_log.txt                          # the same lines, with the analysis tag
   sacct -j $JID --format=JobID,JobName,State,Elapsed,MaxRSS,ReqMem,ExitCode
   ```
   Progress lines: `run_all.R` prints "step i of 2 [03f] ... done in X min; elapsed ...; steps left" and 03f prints one line per
   spatial CV block (10 blocks, with the minutes left). While it runs you can prepare the PC side (Goal 2).
7. **PuTTY: when a job ends,** read the verdict:
   ```bash
   sacct -j $JID --format=JobID,State,Elapsed,MaxRSS,ReqMem,ExitCode     # State COMPLETED, ExitCode 0:0
   tail -n 20 logs/pfpn_models_main_$JID.err
   cat pfpn_manuscript/hpc/hpc_outputs_main.txt | head -8              # "status: COMPLETED" and the files
   tail -n 20 logs/errors.csv                                          # rows here = a failed refit or dropped plots: read them
   ```
   If it FAILED: send me the last 30 lines of the `.out`; the failing step is named, and the resume command is
   `PFPN_ONLY=03r` (or 03f) with the same job script (edit `STEPS` in it). If State is `OUT_OF_MEMORY`, raise `--mem` (see MaxRSS)
   and resubmit; if `TIMEOUT`, raise `--time`.
   The memory and wall time (MaxRSS, Elapsed) go into the methods note; send me that line so that I can size the next jobs.

## Goal 2: bring the results back and render the tables and figures on the PC

Needs first: the jobs of Goal 1 finished OK; Z: mapped.

1. **PC (Explorer): copy back** the files listed in `Z:\<PROJECT>\pfpn_manuscript\hpc\hpc_outputs_main.txt` and
   `hpc_outputs_nooxcart.txt` to the same relative paths in the PC project (`COPY_LIST.md` part C: tables, model `.rds`;
   merge, do not overwrite, the decision log and the logs). Check the md5 column.
2. **PC R: render the tables and figures from the copied results.** Open R in the PC project root (not as Administrator), main analysis, then the variant:
   ```r
   here::i_am("pfpn_manuscript/scripts/run_all.R")
   Sys.unsetenv("PFPN_VARIANT"); Sys.setenv(PFPN_ONLY = "04,04j,05,06"); source("pfpn_manuscript/scripts/run_all.R")
   Sys.setenv(PFPN_VARIANT = "nooxcart", PFPN_ONLY = "04,04j,05,06"); source("pfpn_manuscript/scripts/run_all.R")
   Sys.unsetenv(c("PFPN_VARIANT", "PFPN_ONLY"))
   ```
   Note: 04j draws Fig 2 / Fig 4a of the main analysis beside the variant (config `report_compare_variant`), so run it for the main analysis
   again AFTER the variant (run_all.R header, "Full rerun" step 3): `Sys.setenv(PFPN_ONLY = "04j"); source(...)`. The other figure steps of
   the report (04e: response curves SR6; 04h; 04k: per-wave curves RC7 of 03s) can be added to PFPN_ONLY in the same way; steps 04 to 06
   read the tables you copied back, so 03f, 03r and 03s are not recomputed.
3. **PC: check** that `tables\RC1_model_choice.csv` has exactly one `chosen` row, that `logs\errors.csv` has no new row from the job
   (or that you read it), and that the figures open.

## Notes

- Files written on Windows must have LF endings in `jobs/*.sh` (they were written with LF; `dos2unix` fixes a CRLF).
- `R --vanilla` ignores `~/.Renviron` and `~/.Rprofile`: if your R library path is set there (`R_LIBS_USER`), packages will look missing in
  the job although they are installed. check_hpc.R in step 3 uses the same command as the job, so it shows this at once.
- Threads: BLAS/OMP = 1; sdmTMB runs on one core; ranger takes the 4 cores of the job (`R_RANGER_NUM_THREADS`); grf (causal forest) picks its own
  thread count: if it ignores the job's CPU limit it only competes with the 4 CPUs, never changes the result. `sacct` CPU efficiency tells.
- The variant `nooxcart` also needs the main interim of the earlier steps copied to its own folder (done in COPY_LIST.md, rows 9-12).
- Pilot unit for 03f/03r: the one-unit test is the short pilot of step 4 (the first CV block); a smaller sample is not meaningful for a spatial CV.

## Done in round 4 task 3 (2026-12-21)

- 03r and 03s save every full-sample model fit to `interim/fits/<model>.rds` (M1-M6; reused when the training set and settings are
  unchanged); `hpc_outputs_*.txt` lists them automatically and `COPY_LIST.md` part C names the folder.
- Step 03s is registered in `run_all.R`, in the default `PFPN_ONLY` of `run_models_hpc.R` and `check_hpc.R` (`03f,03r,03s`) and in
  `STEPS` of both job scripts; `check_hpc.R` checks its inputs (with `03s` alone: `rc_model_choice.rds`, `RC1_model_choice.csv`).
- `hpc_outputs_*.txt` (the copy-back lists written on the cluster) are ignored by git (`.gitignore`).
