#!/bin/bash
set -euo pipefail

echo "Step 2: Extracting INDELs"

bcftools view \
    -v indels \
    --threads "$THREADS" \
    -Oz \
    -o "${RESULTS_DIR}/all_samples_indels.vcf.gz" \
    "${RESULTS_DIR}/filtered_samples.vcf.gz"

bcftools index "${RESULTS_DIR}/all_samples_indels.vcf.gz"

n_indels=$(bcftools view -H "${RESULTS_DIR}/all_samples_indels.vcf.gz" | wc -l)
echo "✓ Extracted $n_indels INDELs"
