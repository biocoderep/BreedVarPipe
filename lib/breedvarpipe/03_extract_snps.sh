#!/bin/bash
set -euo pipefail

echo "Step 3: Extracting SNPs"

bcftools view \
    -v snps \
    --threads "$THREADS" \
    -Oz \
    -o "${RESULTS_DIR}/all_samples_snps.vcf.gz" \
    "${RESULTS_DIR}/filtered_samples.vcf.gz"

bcftools index "${RESULTS_DIR}/all_samples_snps.vcf.gz"

n_snps=$(bcftools view -H "${RESULTS_DIR}/all_samples_snps.vcf.gz" | wc -l)
echo "✓ Extracted $n_snps SNPs"
