#!/bin/bash
#SBATCH --job-name=nf_selection
#SBATCH --output=nf_selection-%j.out
#SBATCH --error=nf_selection-%j.err
#SBATCH --partition=acpu
#SBATCH --qos=cpu-normal
#SBATCH --time=24:00:00
#SBATCH --cpus-per-task=7
#SBATCH --mem=128G

set -euo pipefail

cd /scratch/alpine/niha1797/EDAR/nf-selection
export PATH="/projects/niha1797/software/anaconda/envs/nf_selection_env/bin:$PATH"

# Replace this with the full path to your iHS design file.
IHS_DESIGN="/scratch/alpine/niha1797/EDAR/nf-selection/data/ihs_files/design_file.csv"
PBS_DESIGN="/scratch/alpine/niha1797/EDAR/nf-selection/data/pbs_files/pbs_EAS_EUR_YRI/file_prep_output/design_file.csv"

test -f "$IHS_DESIGN"
test -f "$PBS_DESIGN"
mkdir -p results

nextflow run main.nf \
    --input_ihs "$IHS_DESIGN" \
    --input_pbs "$PBS_DESIGN" \
    --notancestral \
    -resume \
    -with-report "results/report_${SLURM_JOB_ID}.html"
