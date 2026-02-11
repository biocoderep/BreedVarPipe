#!/bin/bash
################################################################################
# BreedVarPipe: Automated Setup and Execution Script (Enhanced)
# 
# Features:
# - Auto-discovers VCF files in current directory
# - Auto-detects samples from VCF
# - Fixed unique variant detection
# - Comprehensive error handling
################################################################################

set -euo pipefail

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
PROJECT_DIR="BreedVarPipe"
INPUT_VCF=""
SAMPLE_NAMES=""
THREADS=4
AUTO_RUN=true

################################################################################
# Helper Functions
################################################################################

print_header() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }

################################################################################
# Auto-discovery Functions
################################################################################

auto_find_vcf() {
    print_header "Auto-discovering VCF Files"
    
    # Look for VCF files in current directory and subdirectories
    local vcf_files=()
    
    while IFS= read -r -d '' file; do
        vcf_files+=("$file")
    done < <(find . -maxdepth 3 -type f \( -name "*.vcf.gz" -o -name "*.vcf" \) -print0 2>/dev/null)
    
    if [[ ${#vcf_files[@]} -eq 0 ]]; then
        print_error "No VCF files found in current directory"
        echo "Please provide VCF file path with -i option"
        exit 1
    elif [[ ${#vcf_files[@]} -eq 1 ]]; then
        INPUT_VCF="${vcf_files[0]}"
        print_success "Found VCF: $INPUT_VCF"
    else
        print_info "Found ${#vcf_files[@]} VCF files:"
        for i in "${!vcf_files[@]}"; do
            echo "  [$i] ${vcf_files[$i]}"
        done
        read -p "Select VCF file number [0]: " choice
        choice=${choice:-0}
        INPUT_VCF="${vcf_files[$choice]}"
        print_success "Selected: $INPUT_VCF"
    fi
    
    # Get absolute path
    INPUT_VCF=$(readlink -f "$INPUT_VCF")
    echo
}

auto_detect_samples() {
    print_header "Auto-detecting Samples from VCF"
    
    if [[ ! -f "$INPUT_VCF" ]]; then
        print_error "VCF file not found: $INPUT_VCF"
        exit 1
    fi
    
    # Get samples from VCF
    local samples=$(bcftools query -l "$INPUT_VCF" 2>/dev/null)
    
    if [[ -z "$samples" ]]; then
        print_error "No samples found in VCF"
        exit 1
    fi
    
    # Convert to array
    mapfile -t sample_array <<< "$samples"
    
    print_info "Found ${#sample_array[@]} samples in VCF:"
    for sample in "${sample_array[@]}"; do
        echo "  - $sample"
    done
    
    echo
    read -p "Use all samples? (Y/n): " use_all
    
    if [[ "$use_all" =~ ^[Nn]$ ]]; then
        read -p "Enter sample names (comma-separated): " SAMPLE_NAMES
    else
        SAMPLE_NAMES=$(IFS=','; echo "${sample_array[*]}")
    fi
    
    print_success "Samples to process: $SAMPLE_NAMES"
    echo
}

################################################################################
# Directory Setup
################################################################################

create_directory_structure() {
    print_header "Creating Directory Structure"
    
    mkdir -p "$PROJECT_DIR"/{config,data,results/{stats,plots,by_sample,unique},scripts,logs}
    
    print_success "Created project structure"
    echo
}

################################################################################
# Script Generation - FIXED UNIQUE VARIANT DETECTION
################################################################################

generate_extract_samples_script() {
    cat > "$PROJECT_DIR/scripts/01_extract_samples.sh" << 'SCRIPT'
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
SCRIPT
}

generate_extract_indels_script() {
    cat > "$PROJECT_DIR/scripts/02_extract_indels.sh" << 'SCRIPT'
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
SCRIPT
}

generate_extract_snps_script() {
    cat > "$PROJECT_DIR/scripts/03_extract_snps.sh" << 'SCRIPT'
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
SCRIPT
}

generate_split_by_sample_script() {
    cat > "$PROJECT_DIR/scripts/04_split_by_sample.sh" << 'SCRIPT'
#!/bin/bash
set -euo pipefail

echo "Step 4: Splitting variants by sample"
mkdir -p "${RESULTS_DIR}/by_sample"

mapfile -t SAMPLES < <(grep -v '^#' "$SAMPLES_FILE" | grep -v '^[[:space:]]*$')

for sample in "${SAMPLES[@]}"; do
    echo "  Processing $sample..."
    
    # Extract INDELs for this sample (include het and hom alt)
    bcftools view \
        -s "$sample" \
        -i 'GT="alt"' \
        --threads "$THREADS" \
        -Oz \
        -o "${RESULTS_DIR}/by_sample/${sample}_indels.vcf.gz" \
        "${RESULTS_DIR}/all_samples_indels.vcf.gz"
    
    bcftools index "${RESULTS_DIR}/by_sample/${sample}_indels.vcf.gz"
    
    # Extract SNPs for this sample
    bcftools view \
        -s "$sample" \
        -i 'GT="alt"' \
        --threads "$THREADS" \
        -Oz \
        -o "${RESULTS_DIR}/by_sample/${sample}_snps.vcf.gz" \
        "${RESULTS_DIR}/all_samples_snps.vcf.gz"
    
    bcftools index "${RESULTS_DIR}/by_sample/${sample}_snps.vcf.gz"
done

echo "✓ Sample splitting completed"
SCRIPT
}

generate_find_unique_indels_script() {
    cat > "$PROJECT_DIR/scripts/05_find_unique_indels.sh" << 'SCRIPT'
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
SCRIPT
}

generate_find_unique_snps_script() {
    cat > "$PROJECT_DIR/scripts/06_find_unique_snps.sh" << 'SCRIPT'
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
SCRIPT
}

generate_count_variants_script() {
    cat > "$PROJECT_DIR/scripts/07_count_variants.sh" << 'SCRIPT'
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
SCRIPT
}

generate_plot_script() {
    cat > "$PROJECT_DIR/scripts/08_plot_summary.py" << 'SCRIPT'
#!/usr/bin/env python3
import os
import sys
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import seaborn as sns

STATS_DIR = os.environ.get('STATS_DIR', 'results/stats')
PLOTS_DIR = os.environ.get('PLOTS_DIR', 'results/plots')

def load_variant_counts():
    stats_file = os.path.join(STATS_DIR, 'variant_counts.tsv')
    if not os.path.exists(stats_file):
        print(f"Error: Stats file not found: {stats_file}")
        sys.exit(1)
    return pd.read_csv(stats_file, sep='\t')

def plot_variant_counts(df):
    fig, axes = plt.subplots(2, 2, figsize=(16, 12))
    fig.suptitle('Breed-Specific Variant Analysis', fontsize=18, fontweight='bold')
    
    axes[0, 0].bar(df['Sample'], df['Total_INDELs'], color='steelblue', alpha=0.8, edgecolor='black')
    axes[0, 0].set_title('Total INDELs per Sample', fontsize=14, fontweight='bold')
    axes[0, 0].set_ylabel('Count', fontsize=12)
    axes[0, 0].tick_params(axis='x', rotation=45)
    axes[0, 0].grid(axis='y', alpha=0.3)
    
    axes[0, 1].bar(df['Sample'], df['Total_SNPs'], color='coral', alpha=0.8, edgecolor='black')
    axes[0, 1].set_title('Total SNPs per Sample', fontsize=14, fontweight='bold')
    axes[0, 1].set_ylabel('Count', fontsize=12)
    axes[0, 1].tick_params(axis='x', rotation=45)
    axes[0, 1].grid(axis='y', alpha=0.3)
    
    axes[1, 0].bar(df['Sample'], df['Unique_INDELs'], color='darkblue', alpha=0.8, edgecolor='black')
    axes[1, 0].set_title('Unique (Breed-Specific) INDELs', fontsize=14, fontweight='bold')
    axes[1, 0].set_ylabel('Count', fontsize=12)
    axes[1, 0].tick_params(axis='x', rotation=45)
    axes[1, 0].grid(axis='y', alpha=0.3)
    
    axes[1, 1].bar(df['Sample'], df['Unique_SNPs'], color='darkred', alpha=0.8, edgecolor='black')
    axes[1, 1].set_title('Unique (Breed-Specific) SNPs', fontsize=14, fontweight='bold')
    axes[1, 1].set_ylabel('Count', fontsize=12)
    axes[1, 1].tick_params(axis='x', rotation=45)
    axes[1, 1].grid(axis='y', alpha=0.3)
    
    plt.tight_layout()
    output_file = os.path.join(PLOTS_DIR, 'variant_counts_summary.png')
    plt.savefig(output_file, dpi=300, bbox_inches='tight')
    print(f"✓ Saved plot: {output_file}")
    plt.close()

def plot_comparison(df):
    fig, axes = plt.subplots(1, 2, figsize=(16, 6))
    x = range(len(df))
    width = 0.35
    
    axes[0].bar([i - width/2 for i in x], df['Total_INDELs'], 
                width, label='Total', color='steelblue', alpha=0.8, edgecolor='black')
    axes[0].bar([i + width/2 for i in x], df['Unique_INDELs'], 
                width, label='Breed-Specific', color='darkblue', alpha=0.8, edgecolor='black')
    axes[0].set_xlabel('Sample', fontsize=12)
    axes[0].set_ylabel('Count', fontsize=12)
    axes[0].set_title('INDELs: Total vs Breed-Specific', fontsize=14, fontweight='bold')
    axes[0].set_xticks(x)
    axes[0].set_xticklabels(df['Sample'], rotation=45)
    axes[0].legend(fontsize=11)
    axes[0].grid(axis='y', alpha=0.3)
    
    axes[1].bar([i - width/2 for i in x], df['Total_SNPs'], 
                width, label='Total', color='coral', alpha=0.8, edgecolor='black')
    axes[1].bar([i + width/2 for i in x], df['Unique_SNPs'], 
                width, label='Breed-Specific', color='darkred', alpha=0.8, edgecolor='black')
    axes[1].set_xlabel('Sample', fontsize=12)
    axes[1].set_ylabel('Count', fontsize=12)
    axes[1].set_title('SNPs: Total vs Breed-Specific', fontsize=14, fontweight='bold')
    axes[1].set_xticks(x)
    axes[1].set_xticklabels(df['Sample'], rotation=45)
    axes[1].legend(fontsize=11)
    axes[1].grid(axis='y', alpha=0.3)
    
    plt.tight_layout()
    output_file = os.path.join(PLOTS_DIR, 'total_vs_unique.png')
    plt.savefig(output_file, dpi=300, bbox_inches='tight')
    print(f"✓ Saved plot: {output_file}")
    plt.close()

def plot_proportion_unique(df):
    fig, ax = plt.subplots(figsize=(12, 7))
    
    df['INDEL_proportion'] = (df['Unique_INDELs'] / df['Total_INDELs'].replace(0, 1)) * 100
    df['SNP_proportion'] = (df['Unique_SNPs'] / df['Total_SNPs'].replace(0, 1)) * 100
    
    x = range(len(df))
    width = 0.35
    
    bars1 = ax.bar([i - width/2 for i in x], df['INDEL_proportion'], 
                    width, label='INDELs', color='steelblue', alpha=0.8, edgecolor='black')
    bars2 = ax.bar([i + width/2 for i in x], df['SNP_proportion'], 
                    width, label='SNPs', color='coral', alpha=0.8, edgecolor='black')
    
    ax.set_xlabel('Sample', fontsize=12)
    ax.set_ylabel('Percentage (%)', fontsize=12)
    ax.set_title('Proportion of Breed-Specific Variants', fontsize=14, fontweight='bold')
    ax.set_xticks(x)
    ax.set_xticklabels(df['Sample'], rotation=45)
    ax.legend(fontsize=11)
    ax.grid(axis='y', alpha=0.3)
    
    # Add value labels on bars
    for bars in [bars1, bars2]:
        for bar in bars:
            height = bar.get_height()
            ax.text(bar.get_x() + bar.get_width()/2., height,
                   f'{height:.1f}%', ha='center', va='bottom', fontsize=9)
    
    plt.tight_layout()
    output_file = os.path.join(PLOTS_DIR, 'unique_proportions.png')
    plt.savefig(output_file, dpi=300, bbox_inches='tight')
    print(f"✓ Saved plot: {output_file}")
    plt.close()

def generate_summary_report(df):
    report_file = os.path.join(STATS_DIR, 'summary_report.txt')
    
    with open(report_file, 'w') as f:
        f.write("=" * 80 + "\n")
        f.write(" " * 20 + "BREED-SPECIFIC VARIANT ANALYSIS SUMMARY\n")
        f.write("=" * 80 + "\n\n")
        
        f.write("OVERALL STATISTICS:\n")
        f.write("-" * 80 + "\n")
        f.write(f"Total samples analyzed: {len(df)}\n")
        f.write(f"Total INDELs (all samples): {df['Total_INDELs'].sum():,}\n")
        f.write(f"Total SNPs (all samples): {df['Total_SNPs'].sum():,}\n")
        f.write(f"Total breed-specific INDELs: {df['Unique_INDELs'].sum():,}\n")
        f.write(f"Total breed-specific SNPs: {df['Unique_SNPs'].sum():,}\n\n")
        
        f.write("PER-SAMPLE STATISTICS:\n")
        f.write("-" * 80 + "\n")
        
        for _, row in df.iterrows():
            f.write(f"\nSample: {row['Sample']}\n")
            f.write(f"  Total INDELs: {row['Total_INDELs']:,}\n")
            f.write(f"  Total SNPs: {row['Total_SNPs']:,}\n")
            
            if row['Total_INDELs'] > 0:
                indel_pct = (row['Unique_INDELs']/row['Total_INDELs'])*100
                f.write(f"  Breed-specific INDELs: {row['Unique_INDELs']:,} ({indel_pct:.2f}%)\n")
            else:
                f.write(f"  Breed-specific INDELs: 0 (0.00%)\n")
                
            if row['Total_SNPs'] > 0:
                snp_pct = (row['Unique_SNPs']/row['Total_SNPs'])*100
                f.write(f"  Breed-specific SNPs: {row['Unique_SNPs']:,} ({snp_pct:.2f}%)\n")
            else:
                f.write(f"  Breed-specific SNPs: 0 (0.00%)\n")
        
        f.write("\n" + "=" * 80 + "\n")
    
    print(f"✓ Saved report: {report_file}")

def main():
    print("Step 8: Generating summary plots and reports...")
    os.makedirs(PLOTS_DIR, exist_ok=True)
    
    df = load_variant_counts()
    plot_variant_counts(df)
    plot_comparison(df)
    plot_proportion_unique(df)
    generate_summary_report(df)
    
    print("✓ Summary generation completed successfully!")

if __name__ == "__main__":
    main()
SCRIPT
}

generate_all_scripts() {
    print_header "Generating Pipeline Scripts"
    
    generate_extract_samples_script
    print_success "01_extract_samples.sh"
    
    generate_extract_indels_script
    print_success "02_extract_indels.sh"
    
    generate_extract_snps_script
    print_success "03_extract_snps.sh"
    
    generate_split_by_sample_script
    print_success "04_split_by_sample.sh"
    
    generate_find_unique_indels_script
    print_success "05_find_unique_indels.sh (FIXED)"
    
    generate_find_unique_snps_script
    print_success "06_find_unique_snps.sh (FIXED)"
    
    generate_count_variants_script
    print_success "07_count_variants.sh"
    
    generate_plot_script
    print_success "08_plot_summary.py"
    
    chmod +x "$PROJECT_DIR"/scripts/*.sh "$PROJECT_DIR"/scripts/*.py
    
    echo
}

################################################################################
# Main Pipeline Script
################################################################################

generate_main_pipeline() {
    cat > "$PROJECT_DIR/run_pipeline.sh" << 'MAINSCRIPT'
#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/config/samples.txt"
INPUT_VCF="${SCRIPT_DIR}/data/input.vcf.gz"
RESULTS_DIR="${SCRIPT_DIR}/results"
STATS_DIR="${RESULTS_DIR}/stats"
PLOTS_DIR="${RESULTS_DIR}/plots"
THREADS=4

if [[ ! -f "$INPUT_VCF" ]]; then
    echo "Error: Input VCF not found: $INPUT_VCF"
    exit 1
fi

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "Error: Sample config not found: $CONFIG_FILE"
    exit 1
fi

export INPUT_VCF RESULTS_DIR STATS_DIR PLOTS_DIR THREADS
export SAMPLES_FILE="$CONFIG_FILE"

echo "=========================================="
echo "BreedVarPipe - Starting Pipeline"
echo "=========================================="
echo "Input VCF: $INPUT_VCF"
echo "Config: $CONFIG_FILE"
echo "Threads: $THREADS"
echo "Output: $RESULTS_DIR"
echo "=========================================="
echo

for script in "${SCRIPT_DIR}"/scripts/0[1-7]*.sh; do
    echo "Running: $(basename "$script")"
    bash "$script"
    echo
done

echo "Running: 08_plot_summary.py"
python3 "${SCRIPT_DIR}/scripts/08_plot_summary.py"
echo

echo "=========================================="
echo "Pipeline completed successfully!"
echo "=========================================="
echo "Results available in: $RESULTS_DIR"
echo "  - Variant counts: ${STATS_DIR}/variant_counts.tsv"
echo "  - Summary report: ${STATS_DIR}/summary_report.txt"
echo "  - Plots: ${PLOTS_DIR}/"
echo "=========================================="
MAINSCRIPT

    chmod +x "$PROJECT_DIR/run_pipeline.sh"
    print_success "Generated main pipeline script"
}

################################################################################
# Configuration
################################################################################

setup_configuration() {
    print_header "Setting Up Configuration"
    
    # Copy and index VCF
    if [[ -f "$INPUT_VCF" ]]; then
        cp "$INPUT_VCF" "$PROJECT_DIR/data/input.vcf.gz"
        print_success "Copied input VCF"
        
        # Index if needed
        if [[ ! -f "$PROJECT_DIR/data/input.vcf.gz.csi" ]] && [[ ! -f "$PROJECT_DIR/data/input.vcf.gz.tbi" ]]; then
            print_info "Indexing VCF..."
            bcftools index "$PROJECT_DIR/data/input.vcf.gz" 2>/dev/null || true
        fi
    fi
    
    # Create sample config
    cat > "$PROJECT_DIR/config/samples.txt" << EOF
# BreedVarPipe Sample Configuration
# Generated: $(date)

EOF
    
    IFS=',' read -ra SAMPLE_ARRAY <<< "$SAMPLE_NAMES"
    for sample in "${SAMPLE_ARRAY[@]}"; do
        echo "$sample" >> "$PROJECT_DIR/config/samples.txt"
    done
    
    print_success "Created sample configuration (${#SAMPLE_ARRAY[@]} samples)"
    echo
}

################################################################################
# Main
################################################################################

main() {
    print_header "BreedVarPipe - Enhanced Auto-Setup"
    echo
    
    # Auto-discover if not provided
    if [[ -z "$INPUT_VCF" ]]; then
        auto_find_vcf
    fi
    
    if [[ -z "$SAMPLE_NAMES" ]]; then
        auto_detect_samples
    fi
    
    # Setup
    create_directory_structure
    generate_all_scripts
    generate_main_pipeline
    setup_configuration
    
    print_header "Setup Complete!"
    echo
    echo "Project: $PROJECT_DIR"
    echo "Input VCF: $INPUT_VCF"
    echo "Samples: $SAMPLE_NAMES"
    echo
    
    if [[ "$AUTO_RUN" == true ]]; then
        print_info "Starting pipeline..."
        cd "$PROJECT_DIR"
        ./run_pipeline.sh
        cd - > /dev/null
        
        print_header "All Done! 🎉"
        echo
        print_success "Results available in: $PROJECT_DIR/results/"
    else
        echo "To run: cd $PROJECT_DIR && ./run_pipeline.sh"
    fi
}

main "$@"
