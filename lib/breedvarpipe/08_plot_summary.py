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
