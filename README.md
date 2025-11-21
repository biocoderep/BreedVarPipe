# BreedVarPipe

**BreedVarPipe** is a comprehensive bioinformatics pipeline for extracting and analyzing breed-specific genetic variants (SNPs and INDELs) from multi-sample VCF files. It identifies unique variants characteristic to individual breeds/samples by comparing genotypes across populations.

---

## Features

- **Multi-sample VCF processing**: Extract and analyze variants from large genomic datasets
- **Variant classification**: Separate SNPs and INDELs for detailed analysis
- **Breed-specific identification**: Find unique variants (homozygous alternate in target, reference in others)
- **Comprehensive statistics**: Per-sample and per-chromosome variant counts
- **Visualization**: Generate publication-ready plots and summary reports
- **Modular architecture**: Individual scripts for each processing step
- **Performance optimized**: Multi-threaded processing with bcftools
- **Reproducible**: Structured workflow with comprehensive logging

---

## Table of Contents

- [Installation](#installation)
- [Quick Start](#quick-start)
- [Pipeline Workflow](#pipeline-workflow)
- [Usage](#usage)
- [Output Files](#output-files)
- [Configuration](#configuration)
- [Citation](#citation)
- [Requirements](#requirements)
- [Contributing](#contributing)
- [License](#license)
- [Support](#support)

---

## Installation

### Prerequisites

**Required software:**
- `bcftools` (>= 1.9)
- `bash` (>= 4.0)
- `Python` (>= 3.7)

**Python packages:**
```bash
pip install pandas matplotlib seaborn
```

### Setup

```bash
# Clone the repository
git clone https://github.com/Bioinfo_code_analytics/BreedVarPipe.git
cd BreedVarPipe

# Make scripts executable
chmod +x run_pipeline.sh scripts/*.sh scripts/*.py

# Verify installation
./run_pipeline.sh -h
```

---

## Quick Start

```bash
# 1. Configure your samples
echo -e "Sample1\nSample2\nSample3\nSample4" > config/samples.txt

# 2. Place your VCF file
cp /path/to/variants.vcf.gz data/input.vcf.gz

# 3. Run the pipeline
./run_pipeline.sh

# 4. View results
cat results/stats/variant_counts.tsv
```

---

## Pipeline Workflow

The pipeline processes VCF files through eight sequential steps:

```
Input VCF
    ↓
Extract Samples → Split into INDELs and SNPs
    ↓
Split by Sample
    ↓
Find Unique INDELs & SNPs
    ↓
Count Variants & Generate Statistics
    ↓
Create Visualizations & Reports
```

### Processing Steps

1. **Sample Extraction** (`01_extract_samples.sh`)  
   Extract specified samples from the input VCF file

2. **Variant Classification** (`02_extract_indels.sh`, `03_extract_snps.sh`)  
   Separate INDELs and SNPs for independent analysis

3. **Sample Splitting** (`04_split_by_sample.sh`)  
   Create individual VCF files for each sample

4. **Unique Variant Identification** (`05_find_unique_indels.sh`, `06_find_unique_snps.sh`)  
   Identify breed-specific variants (homozygous alternate 1/1 in target, homozygous reference 0/0 in all others)

5. **Statistical Analysis** (`07_count_variants.sh`)  
   Generate comprehensive variant count summaries and per-chromosome statistics

6. **Visualization** (`08_plot_summary.py`)  
   Create plots and detailed summary reports

---

## Usage

### Basic Usage

```bash
./run_pipeline.sh
```

### Examples

```bash
# Custom input file and threads
./run_pipeline.sh -i data/my_variants.vcf.gz -t 8

# Custom sample list
./run_pipeline.sh -s config/my_samples.txt

# Complete custom configuration
./run_pipeline.sh -i data/genome.vcf.gz -s config/breeds.txt -o output -t 16
```

---

## Output Files

### Directory Structure

```
results/
├── stats/
│   ├── variant_counts.tsv           # Main summary table
│   ├── summary_report.txt           # Detailed text report
│   └── *_chr_stats.tsv              # Per-chromosome statistics
├── plots/
│   ├── variant_counts_summary.png   # Overall variant counts
│   ├── total_vs_unique.png          # Comparison plot
│   └── unique_proportions.png       # Percentage analysis
├── by_sample/
│   ├── *_indels.vcf.gz              # Sample-specific INDELs
│   └── *_snps.vcf.gz                # Sample-specific SNPs
└── unique/
    ├── *_unique_indels.vcf.gz       # Breed-specific INDELs
    └── *_unique_snps.vcf.gz         # Breed-specific SNPs
```

### Key Output Files

**`variant_counts.tsv`**: Summary statistics for all samples
```
Sample  Total_INDELs  Total_SNPs  Unique_INDELs  Unique_SNPs
Sample1   15234         89567       1023           4567
Sample2   14890         88234        989           4321
Sample3   16123         91245       1156           4892
```

**`summary_report.txt`**: Comprehensive text report with overall and per-sample statistics including percentages of unique variants

**Plots**: Three visualization PNG files showing variant distributions and comparisons across samples

---

## Configuration

### Sample Configuration (`config/samples.txt`)

List sample names one per line. Lines starting with `#` are ignored:

```
# BreedVarPipe Sample Configuration
# List sample names (one per line)

Sample1
Sample2
Sample3
Sample4
```

### Input VCF Requirements

- **Format**: Compressed VCF (`.vcf.gz`)
- **Index**: Should be indexed with `.vcf.gz.tbi`
- **Genotypes**: Must contain GT field with genotype information
- **Multi-sample**: Should contain all samples listed in `config/samples.txt`

---

## Citation

If you use BreedVarPipe in your research, please cite:

```bibtex
@software{breedvarpipe2024,
  author = {Pooja, B.N.},
  title = {BreedVarPipe: A Pipeline for Breed-Specific Variant Analysis},
  year = {2024},
  url = {https://github.com/Bioinfo_code_analytics/BreedVarPipe},
  version = {1.0.0}
}
```

**For published work:**

Pooja B.N. (2024). BreedVarPipe: A Pipeline for Breed-Specific Variant Analysis. GitHub repository: https://github.com/Bioinfo_code_analytics/BreedVarPipe

---

## Requirements

### Software Dependencies

| Software | Minimum Version | Purpose |
|----------|-----------------|---------|
| bcftools | 1.9+ | VCF manipulation and filtering |
| Python | 3.7+ | Data analysis and visualization |
| bash | 4.0+ | Script execution |

### Python Packages

```
pandas >= 1.0.0
matplotlib >= 3.0.0
seaborn >= 0.11.0
```

### Installation via Conda

```bash
conda create -n breedvarpipe -c bioconda bcftools python=3.9
conda activate breedvarpipe
pip install pandas matplotlib seaborn
```

---

## Troubleshooting

### Common Issues

**Issue: `bcftools: command not found`**
```bash
# Install bcftools using conda
conda install -c bioconda bcftools

# Or using apt (Ubuntu/Debian)
sudo apt-get install bcftools
```

**Issue: `Python module not found`**
```bash
# Install required packages
pip install pandas matplotlib seaborn
```

**Issue: `Permission denied` errors**
```bash
# Make scripts executable
chmod +x run_pipeline.sh scripts/*.sh scripts/*.py
```

**Issue: VCF file not found or indexed**
```bash
# Ensure VCF is compressed and indexed
bgzip -c input.vcf > input.vcf.gz
bcftools index input.vcf.gz
```

---

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss proposed changes.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## Authors

**Pooja B.N.**
- Email: poojabadru@gmail.com
- GitHub: [@Bioinfo_code_analytics](https://github.com/Bioinfo_code_analytics)

---

## Acknowledgments

- Built using [bcftools](https://samtools.github.io/bcftools/) for VCF processing
- Visualization with [matplotlib](https://matplotlib.org/) and [seaborn](https://seaborn.pydata.org/)
- Inspired by the need for efficient breed-specific variant identification in genomic research

---

## Support

For questions, issues, or suggestions:
- Open an [issue on GitHub](https://github.com/Bioinfo_code_analytics/BreedVarPipe/issues)
- Email: poojabadru@gmail.com

---

**Last Updated**: November 2024  
**Version**: 1.0.0
