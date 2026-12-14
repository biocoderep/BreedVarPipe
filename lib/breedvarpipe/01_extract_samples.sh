#!/bin/bash
set -euo pipefail

echo "Step 1: Extracting specified samples from VCF"

# Read samples from config
mapfile -t SAMPLES < <(grep -v '^#' "$SAMPLES_FILE" | grep -v '^[[:space:]]*$')

if [ ${#SAMPLES[@]} -eq 0 ]; then
    echo "Error: No samples found in config file"
    exit 1
fi

echo "Extracting ${#SAMPLES[@]} samples: ${SAMPLES[*]}"

# Join array into comma-separated string
sample_list=$(IFS=,; echo "${SAMPLES[*]}")

# Extract samples
bcftools view \
    -s "$sample_list" \
    --threads "$THREADS" \
    -Oz \
    -o "${RESULTS_DIR}/filtered_samples.vcf.gz" \
    "$INPUT_VCF"

bcftools index "${RESULTS_DIR}/filtered_samples.vcf.gz"

total_variants=$(bcftools view -H "${RESULTS_DIR}/filtered_samples.vcf.gz" | wc -l)
echo "✓ Extracted $total_variants variants from ${#SAMPLES[@]} samples"
