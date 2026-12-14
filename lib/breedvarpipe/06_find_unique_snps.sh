#!/bin/bash
set -euo pipefail

echo "Step 6: Finding unique (breed-specific) SNPs"

mapfile -t SAMPLES < <(grep -v '^#' "$SAMPLES_FILE" | grep -v '^[[:space:]]*$')

for target in "${SAMPLES[@]}"; do
    echo "  Processing unique SNPs for: $target"
    
    other_samples=()
    for other in "${SAMPLES[@]}"; do
        if [[ "$other" != "$target" ]]; then
            other_samples+=("$other")
        fi
    done
    
    temp_file="${RESULTS_DIR}/unique/${target}_temp_snps.vcf"
    
    bcftools view -h "${RESULTS_DIR}/all_samples_snps.vcf.gz" > "$temp_file"
    
    bcftools view -H "${RESULTS_DIR}/all_samples_snps.vcf.gz" | while read -r line; do
        chrom=$(echo "$line" | cut -f1)
        pos=$(echo "$line" | cut -f2)
        
        target_gt=$(bcftools query -f "[%GT\n]" -s "$target" -r "${chrom}:${pos}" "${RESULTS_DIR}/all_samples_snps.vcf.gz" | head -1)
        
        is_unique=true
        for other in "${other_samples[@]}"; do
            other_gt=$(bcftools query -f "[%GT\n]" -s "$other" -r "${chrom}:${pos}" "${RESULTS_DIR}/all_samples_snps.vcf.gz" | head -1)
            
            if [[ "$other_gt" != "0/0" && "$other_gt" != "0|0" && "$other_gt" != "./." ]]; then
                is_unique=false
                break
            fi
        done
        
        if [[ "$is_unique" == true ]] && [[ "$target_gt" != "0/0" && "$target_gt" != "0|0" && "$target_gt" != "./." ]]; then
            echo "$line" >> "$temp_file"
        fi
    done
    
    bgzip -f "$temp_file"
    mv "${temp_file}.gz" "${RESULTS_DIR}/unique/${target}_unique_snps.vcf.gz"
    bcftools index "${RESULTS_DIR}/unique/${target}_unique_snps.vcf.gz"
    
    n_unique=$(bcftools view -H "${RESULTS_DIR}/unique/${target}_unique_snps.vcf.gz" 2>/dev/null | wc -l)
    echo "    ✓ Found $n_unique unique SNPs for $target"
done

echo "✓ Unique SNP extraction completed"
