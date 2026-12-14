#!/bin/bash
set -euo pipefail

echo "Step 5: Finding unique (breed-specific) INDELs"
mkdir -p "${RESULTS_DIR}/unique"

mapfile -t SAMPLES < <(grep -v '^#' "$SAMPLES_FILE" | grep -v '^[[:space:]]*$')

for target in "${SAMPLES[@]}"; do
    echo "  Processing unique INDELs for: $target"
    
    # Build filter: target must have ALT allele (het or hom), all others must be REF/REF
    # Using genotype filter format
    other_samples=()
    for other in "${SAMPLES[@]}"; do
        if [[ "$other" != "$target" ]]; then
            other_samples+=("$other")
        fi
    done
    
    # Create temporary VCF with only target having variants
    temp_file="${RESULTS_DIR}/unique/${target}_temp_indels.vcf"
    
    bcftools view -h "${RESULTS_DIR}/all_samples_indels.vcf.gz" > "$temp_file"
    
    bcftools view -H "${RESULTS_DIR}/all_samples_indels.vcf.gz" | while read -r line; do
        # Get genotypes for all samples
        chrom=$(echo "$line" | cut -f1)
        pos=$(echo "$line" | cut -f2)
        
        # Check if target has ALT and all others have REF
        target_gt=$(bcftools query -f "[%GT\n]" -s "$target" -r "${chrom}:${pos}" "${RESULTS_DIR}/all_samples_indels.vcf.gz" | head -1)
        
        is_unique=true
        for other in "${other_samples[@]}"; do
            other_gt=$(bcftools query -f "[%GT\n]" -s "$other" -r "${chrom}:${pos}" "${RESULTS_DIR}/all_samples_indels.vcf.gz" | head -1)
            
            # If other sample has any ALT allele, not unique
            if [[ "$other_gt" != "0/0" && "$other_gt" != "0|0" && "$other_gt" != "./." ]]; then
                is_unique=false
                break
            fi
        done
        
        # If target has ALT and all others have REF, it's unique
        if [[ "$is_unique" == true ]] && [[ "$target_gt" != "0/0" && "$target_gt" != "0|0" && "$target_gt" != "./." ]]; then
            echo "$line" >> "$temp_file"
        fi
    done
    
    # Compress and index
    bgzip -f "$temp_file"
    mv "${temp_file}.gz" "${RESULTS_DIR}/unique/${target}_unique_indels.vcf.gz"
    bcftools index "${RESULTS_DIR}/unique/${target}_unique_indels.vcf.gz"
    
    n_unique=$(bcftools view -H "${RESULTS_DIR}/unique/${target}_unique_indels.vcf.gz" 2>/dev/null | wc -l)
    echo "    ✓ Found $n_unique unique INDELs for $target"
done

echo "✓ Unique INDEL extraction completed"
