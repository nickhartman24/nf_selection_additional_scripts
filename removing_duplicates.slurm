#!/bin/bash
#SBATCH --job-name=pbs_dedup
#SBATCH --output=pbs_dedup-%j.out
#SBATCH --error=pbs_dedup-%j.err
#SBATCH --time=24:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --partition=acpu
#SBATCH --qos=cpu-normal

set -euo pipefail
module load bcftools

OUT="$SLURM_SUBMIT_DIR"
SAMPLES="$(cd "$OUT/.." && pwd -P)"
INPUT="$OUT/EAS_EUR_YRI_biallelic_snps.vcf.gz"
DUP="$OUT/duplicate_positions.txt"
FILTERED="$OUT/EAS_EUR_YRI_pbs.vcf.gz"
FINAL="$OUT/EAS_EUR_YRI_pbs.vcf"
DESIGN="$OUT/design_file.csv"

for file in "$INPUT" "$DUP" "$SAMPLES/EAS.txt" "$SAMPLES/EUR.txt" "$SAMPLES/YRI.txt"; do
    [[ -s "$file" ]] || { echo "Missing or empty: $file" >&2; exit 1; }
done

for file in "$FILTERED" "$FINAL" "$DESIGN"; do
    [[ ! -e "$file" ]] || { echo "Already exists: $file" >&2; exit 1; }
done

bcftools view -T "^$DUP" -Oz -o "$FILTERED" "$INPUT"
bcftools index -c "$FILTERED"

bcftools query -f '%CHROM\t%POS\n' "$FILTERED" |
    uniq -d > "$OUT/remaining_duplicates.txt"

if [[ -s "$OUT/remaining_duplicates.txt" ]]; then
    echo "ERROR: Duplicate positions remain" >&2
    exit 1
fi

bcftools view -Ov -o "$FINAL" "$FILTERED"

printf 'path_vcf,path_pop1,path_pop2,path_popout\n%s,%s,%s,%s\n' \
    "$FINAL" "$SAMPLES/EAS.txt" "$SAMPLES/EUR.txt" "$SAMPLES/YRI.txt" \
    > "$DESIGN"

echo "Input records: $(bcftools index -n "$INPUT")"
echo "Retained records: $(bcftools index -n "$FILTERED")"
echo "Created: $FINAL and $DESIGN"
