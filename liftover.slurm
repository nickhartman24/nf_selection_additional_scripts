#!/bin/bash
#SBATCH --job-name=liftover_all
#SBATCH --output=liftover-%A_%a.out
#SBATCH --error=liftover-%A_%a.err
#SBATCH --array=1-22%4
#SBATCH --time=24:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=32G
#SBATCH --partition=acpu
#SBATCH --qos=cpu-normal

set -euo pipefail

module load bcftools

CHR=$SLURM_ARRAY_TASK_ID
ORIG_DIR=/pl/active/villanea_lab/data/modern_data/1000_genomes/20130502
WORK_DIR=/scratch/alpine/niha1797/EDAR/nf-selection/data/hg38_VCFs
OUT_DIR="$WORK_DIR/hg38_all_pops"

mkdir -p "$OUT_DIR"

ORIG_VCF="$ORIG_DIR/ALL.chr${CHR}.phase3_shapeit2_mvncall_integrated_v5a.20130502.genotypes.vcf.gz"
CHRFIX="$OUT_DIR/chr${CHR}_hg19_chrfix.vcf"
LIFTED="$OUT_DIR/chr${CHR}_hg38.vcf.gz"
REJECTED="$OUT_DIR/chr${CHR}_rejected.vcf"

echo "Processing source chromosome $CHR"

bcftools annotate --rename-chrs "$WORK_DIR/chr-map.txt" \
    -Ov -o "$CHRFIX" "$ORIG_VCF"

micromamba run -n picard-java java -Xmx28g \
    -jar "$WORK_DIR/picard.jar" LiftoverVcf \
    I="$CHRFIX" \
    O="$LIFTED" \
    CHAIN="$WORK_DIR/hg19ToHg38.over.chain" \
    REJECT="$REJECTED" \
    R="$WORK_DIR/genome.fa" \
    CREATE_INDEX=false \
    WRITE_ORIGINAL_POSITION=true

bcftools index -f -c "$LIFTED"
rm -- "$CHRFIX"

echo "Completed source chromosome $CHR"
