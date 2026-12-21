#!/bin/bash
#SBATCH --job-name=pfpn_models_nooxcart
#SBATCH --partition=cimmythpc
#SBATCH -w hpc-nXX
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=32G
#SBATCH --time=06:00:00
#SBATCH --output=logs/%x_%j.out
#SBATCH --error=logs/%x_%j.err
# =============================================================================
# pfpn_models_nooxcart.sh - PFP-N manuscript, VARIANT nooxcart (no unshelled ox-cart harvests): model steps 03f + 03r on the HPC
#   03f = spatial CV of 6 models + response curves; 03r = model counterfactual AE-N + causal forest.
# Fill in before submitting (the owner; two places):
#   1. line 4:  "-w hpc-nXX"  ->  the node you want (hpc-n01 .. hpc-n04); sbatch refuses the placeholder
#   2. PFPN_ROOT below -> the project folder on the cluster (where pfpn_manuscript/ lives)
# Submit (PuTTY, from PFPN_ROOT):  mkdir -p logs && sbatch --dependency=afterok:<main job id> pfpn_manuscript/hpc/jobs/pfpn_models_nooxcart.sh
#   (the log lines go to logs/ of the folder you submit from; run sbatch from PFPN_ROOT)
# Resources (not measured on the cluster): 1 process, 4 CPUs (ranger and grf threads; sdmTMB is single-core),
#   32G = estimate_memory.R --per-worker 10G --workers 1 --base 10G -> 25G (+20%), rounded up; time 6 h = 3x the
#   1.5-2 h measured on the PC for 03f, plus 03r (3 min on the PC). Check afterwards with sacct (MaxRSS, Elapsed).
# MUST run AFTER the main job has finished: submit with --dependency=afterok:<main job id> (README.md: "why chained").
#   run_all.R stops a variant run if any main output file changes while it runs, so never run it beside the main job.
# Needs  R and the packages of check_hpc.R installed; the files of COPY_LIST.md under PFPN_ROOT.
# =============================================================================
set -eo pipefail

PFPN_ROOT="__PFPN_ROOT__"       # project folder on the cluster (owner fills in)
R_MODULE=""                     # module providing R, e.g. "R/4.4"; empty if R is on PATH  [check: module avail R]
STEPS="03f,03r,03s"             # PFPN_ONLY: 03s = per-wave response curves of every model (round 4 task 3; ~10 min on the PC)

if [[ "$PFPN_ROOT" == __* ]]; then echo "ERROR: fill in PFPN_ROOT in $0" >&2; exit 1; fi
if [[ -n "$R_MODULE" ]]; then
  command -v module >/dev/null 2>&1 || source /etc/profile.d/modules.sh   # [check path on cimmythpc]
  module load "$R_MODULE"
fi
set -u

# one process: BLAS single-threaded; ranger gets the cores SLURM gave (also set inside run_models_hpc.R)
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
export R_RANGER_NUM_THREADS="${SLURM_CPUS_PER_TASK:-1}"
export PFPN_ONLY="$STEPS" PFPN_VARIANT="nooxcart"

trap 'rc=$?; echo "[$(date -Is)] end rc=$rc"' EXIT
cd "$PFPN_ROOT"
mkdir -p logs
echo "[$(date -Is)] job=${SLURM_JOB_ID:-local} node=$(hostname -s) cpus=${SLURM_CPUS_PER_TASK:-1} mem=${SLURM_MEM_PER_NODE:-?}MB steps=$PFPN_ONLY variant=nooxcart pwd=$(pwd)"
echo "R: $(command -v R)  $(R --version | head -n 1)"
[[ -f pfpn_manuscript/hpc/run_models_hpc.R ]] || { echo "ERROR: pfpn_manuscript/hpc/run_models_hpc.R not found under $PFPN_ROOT" >&2; exit 1; }

R --vanilla -e "source('pfpn_manuscript/hpc/run_models_hpc.R')"
