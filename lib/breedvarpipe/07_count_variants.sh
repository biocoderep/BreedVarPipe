#!/bin/bash
set -euo pipefail

echo "Step 7: Counting variants and generating statistics"

mapfile -t SAMPLES < <(grep -v '^#' "$SAMPLES_FILE" | grep -v '^[[:space:]]*$')

stats_file="${STATS_DIR}/variant_counts.tsv"
echo -e "Sample\tTotal_INDELs\tTotal_SNPs\tUnique_INDELs\tUnique_SNPs" > "$stats_file"

for sample in "${SAMPLES[@]}"; do
    total_indels=$(bcftools view -H "${RESULTS_DIR}/by_sample/${sample}_indels.vcf.gz" 2>/dev/null | wc -l || echo 0)
    total_snps=$(bcftools view -H "${RESULTS_DIR}/by_sample/${sample}_snps.vcf.gz" 2>/dev/null | wc -l || echo 0)
    unique_indels=$(bcftools view -H "${RESULTS_DIR}/unique/${sample}_unique_indels.vcf.gz" 2>/dev/null | wc -l || echo 0)
    unique_snps=$(bcftools view -H "${RESULTS_DIR}/unique/${sample}_unique_snps.vcf.gz" 2>/dev/null | wc -l || echo 0)
    
    echo -e "${sample}\t${total_indels}\t${total_snps}\t${unique_indels}\t${unique_snps}" >> "$stats_file"
    
    echo "  $sample: INDELs=$total_indels (unique=$unique_indels), SNPs=$total_snps (unique=$unique_snps)"
done

echo "✓ Statistics saved to: $stats_file"
