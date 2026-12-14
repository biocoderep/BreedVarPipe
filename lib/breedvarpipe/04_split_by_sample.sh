#!/bin/bash
set -euo pipefail

echo "Step 4: Splitting variants by sample"
mkdir -p "${RESULTS_DIR}/by_sample"

mapfile -t SAMPLES < <(grep -v '^#' "$SAMPLES_FILE" | grep -v '^[[:space:]]*$')

for sample in "${SAMPLES[@]}"; do
    echo "  Processing $sample..."
    
    # Extract INDELs for this sample (include het and hom alt)
    # Subset to the sample first, THEN filter: bcftools applies -i before -s
    # when both are given to one command, which keeps sites where ANY sample
    # carries the ALT allele.
    bcftools view -s "$sample" "${RESULTS_DIR}/all_samples_indels.vcf.gz" -Ou \
        | bcftools view -i 'GT="alt"' --threads "$THREADS" -Oz \
            -o "${RESULTS_DIR}/by_sample/${sample}_indels.vcf.gz"
    
    bcftools index "${RESULTS_DIR}/by_sample/${sample}_indels.vcf.gz"
    
    # Extract SNPs for this sample
    # Subset to the sample first, THEN filter: bcftools applies -i before -s
    # when both are given to one command, which keeps sites where ANY sample
    # carries the ALT allele.
    bcftools view -s "$sample" "${RESULTS_DIR}/all_samples_snps.vcf.gz" -Ou \
        | bcftools view -i 'GT="alt"' --threads "$THREADS" -Oz \
            -o "${RESULTS_DIR}/by_sample/${sample}_snps.vcf.gz"
    
    bcftools index "${RESULTS_DIR}/by_sample/${sample}_snps.vcf.gz"
done

echo "✓ Sample splitting completed"
