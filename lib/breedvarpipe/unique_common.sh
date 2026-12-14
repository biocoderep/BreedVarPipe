#!/bin/bash
# Shared by steps 5 and 6. Usage: find_unique <indels|snps> <label>
#
# A variant is breed-specific for sample T when T carries an ALT allele
# (het or hom) and every other sample is homozygous-reference or missing.
# One bcftools call per target sample (no per-variant loops).

find_unique() {
    local kind="$1" label="$2"
    local in_vcf="${RESULTS_DIR}/all_samples_${kind}.vcf.gz"

    mkdir -p "${RESULTS_DIR}/unique"
    mapfile -t SAMPLES < <(grep -v '^#' "$SAMPLES_FILE" | grep -v '^[[:space:]]*$')
    # Genotype positions inside the VCF (bcftools indexes samples from 0)
    mapfile -t VCF_ORDER < <(bcftools query -l "$in_vcf")

    idx_of() {
        local i
        for i in "${!VCF_ORDER[@]}"; do
            [[ "${VCF_ORDER[$i]}" == "$1" ]] && { echo "$i"; return; }
        done
        echo "Error: sample '$1' not in $in_vcf" >&2; return 1
    }

    local target other t_idx o_idx expr out n
    for target in "${SAMPLES[@]}"; do
        echo "  Processing unique ${label} for: $target"
        t_idx=$(idx_of "$target")
        expr="GT[${t_idx}]=\"alt\""
        for other in "${SAMPLES[@]}"; do
            [[ "$other" == "$target" ]] && continue
            o_idx=$(idx_of "$other")
            expr+=" && (GT[${o_idx}]=\"ref\" || GT[${o_idx}]=\"mis\")"
        done

        out="${RESULTS_DIR}/unique/${target}_unique_${kind}.vcf.gz"
        bcftools view -i "$expr" --threads "$THREADS" -Oz -o "$out" "$in_vcf"
        bcftools index -f "$out"

        n=$(bcftools view -H "$out" | wc -l)
        echo "    ✓ Found $n unique ${label} for $target"
    done
}
