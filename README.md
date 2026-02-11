# BreedVarPipe

**Automated Pipeline for Breed-Specific Variant Detection**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Bash](https://img.shields.io/badge/Bash-5.0+-green.svg)](https://www.gnu.org/software/bash/)
[![Python](https://img.shields.io/badge/Python-3.6+-blue.svg)](https://www.python.org/)

An automated bioinformatics pipeline for identifying breed-specific genetic variants (SNPs and INDELs) from multi-sample VCF files. Perfect for population genomics, breed differentiation studies, and comparative genomics.

---

## Features

- **Fully Automated**: Auto-discovers VCF files and detects samples automatically
- **Breed-Specific Variant Detection**: Identifies variants unique to each breed/sample
- **Comprehensive Analysis**: Separates SNPs and INDELs with detailed statistics
- **Visual Reports**: Generates publication-ready plots and summary reports
- **Parallel Processing**: Multi-threaded for faster execution
- **Error Handling**: Robust error checking at every step
- **Easy to Use**: Single command setup and execution

---

## Table of Contents

- [Installation](#-installation)
- [Requirements](#-requirements)
- [Quick Start](#-quick-start)
- [Pipeline Overview](#-pipeline-overview)
- [Output Files](#-output-files)
- [Usage Examples](#-usage-examples)
- [Citation](#-citation)
- [License](#-license)
- [Contributing](#-contributing)
- [Support](#-support)

---

## Installation

### Prerequisites

You need the following tools installed:

```bash
# BCFtools (v1.10 or higher)
sudo apt-get install bcftools

# Python 3 with required packages
pip3 install pandas matplotlib seaborn numpy
```

### Clone the Repository

```bash
git clone https://github.com/Bioinfo_code_analytics/breedvarpipe.git
cd breedvarpipe
chmod +x breedvarpipe_auto.sh
```

---

## Requirements

### System Requirements
- Linux/Unix-based OS (Ubuntu, CentOS, macOS)
- Minimum 4GB RAM (8GB+ recommended for large VCF files)
- 10GB+ free disk space

### Software Dependencies
- **BCFtools** (≥1.10) - VCF file manipulation
- **Python 3** (≥3.6) - Data analysis and visualization
- **bash** (≥4.0) - Script execution

### Python Packages
```bash
pandas>=1.0.0
matplotlib>=3.0.0
seaborn>=0.11.0
numpy>=1.18.0
```

---

## Quick Start

### Option 1: Fully Automated (Recommended)

Simply run the script in a directory containing your VCF file:

```bash
./breedvarpipe_auto.sh
```

The pipeline will:
1. Auto-discover VCF files in the current directory
2. Auto-detect all samples in the VCF
3. Let you select which samples to analyze
4. Automatically create the project structure
5. Run the complete analysis
6. Generate plots and reports

### Option 2: With Manual VCF Input

```bash
./breedvarpipe_auto.sh -i path/to/your/variants.vcf.gz
```

### Option 3: Specify VCF and Samples

```bash
./breedvarpipe_auto.sh -i variants.vcf.gz -s "Sample1,Sample2,Sample3"
```

---

## Pipeline Overview

BreedVarPipe executes 8 automated steps:

```
Input VCF
    ↓
┌─────────────────────────────────────────┐
│ 1. Extract Samples                      │
│    → Filter specified samples from VCF  │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 2. Extract INDELs                       │
│    → Separate insertion/deletion events │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 3. Extract SNPs                         │
│    → Separate single nucleotide changes │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 4. Split by Sample                      │
│    → Create sample-specific VCF files   │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 5. Find Unique INDELs                   │
│    → Identify breed-specific INDELs     │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 6. Find Unique SNPs                     │
│    → Identify breed-specific SNPs       │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 7. Count Variants                       │
│    → Generate statistics table          │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 8. Generate Plots & Reports             │
│    → Create visualizations & summaries  │
└─────────────────────────────────────────┘
    ↓
Final Results
```

### What Makes a Variant "Breed-Specific"?

A variant is considered breed-specific for a sample if:
- The target sample has the alternate allele (heterozygous or homozygous)
- ALL other samples have the reference allele (homozygous reference)

This ensures truly unique genetic markers for each breed/sample.

---

## Output Files

After completion, you'll find results in `BreedVarPipe/results/`:

```
BreedVarPipe/
├── results/
│   ├── stats/
│   │   ├── variant_counts.tsv        # Detailed variant counts per sample
│   │   └── summary_report.txt        # Human-readable summary
│   ├── plots/
│   │   ├── variant_counts.png        # Total variants per sample
│   │   ├── unique_variants.png       # Breed-specific variants
│   │   └── unique_proportions.png    # Percentage of unique variants
│   ├── by_sample/
│   │   ├── Sample1_indels.vcf.gz     # Per-sample INDELs
│   │   ├── Sample1_snps.vcf.gz       # Per-sample SNPs
│   │   └── ...
│   └── unique/
│       ├── Sample1_unique_indels.vcf.gz  # Breed-specific INDELs
│       ├── Sample1_unique_snps.vcf.gz    # Breed-specific SNPs
│       └── ...
```

### Key Output Files

| File | Description |
|------|-------------|
| `variant_counts.tsv` | Tab-separated table with all variant counts |
| `summary_report.txt` | Detailed statistical summary |
| `variant_counts.png` | Bar chart of total variants per sample |
| `unique_variants.png` | Bar chart of breed-specific variants |
| `unique_proportions.png` | Percentage of unique variants |
| `*_unique_*.vcf.gz` | VCF files containing only breed-specific variants |

---

## Usage Examples

### Example 1: Analyze Dog Breeds

```bash
# Your VCF contains: Labrador, Poodle, Beagle
./breedvarpipe_auto.sh -i dog_breeds.vcf.gz -s "Labrador,Poodle,Beagle"
```

### Example 2: Compare Cattle Lines

```bash
# Auto-detect all samples in cattle VCF
./breedvarpipe_auto.sh -i cattle_variants.vcf.gz
# Then select which lines to compare interactively
```

### Example 3: Large Dataset with More Threads

```bash
# Edit the script to use more threads (line 25)
# Change: THREADS=4  →  THREADS=8
./breedvarpipe_auto.sh -i large_dataset.vcf.gz
```

### Example 4: Re-run Analysis Only

```bash
# If project already exists, just run the pipeline
cd BreedVarPipe
./run_pipeline.sh
```

---

## Interpreting Results

### Variant Counts Table (variant_counts.tsv)

```
Sample          Total_INDELs  Unique_INDELs  Total_SNPs  Unique_SNPs
Sample1         15234         892            45123       2341
Sample2         14987         756            44876       2103
Sample3         15456         1023           45987       2567
```

- **Total_INDELs/SNPs**: All variants present in this sample
- **Unique_INDELs/SNPs**: Variants unique to this sample (not in any other sample)

### What Do the Numbers Mean?

- **High unique variant count**: Sample is genetically distinct from others
- **Low unique variant count**: Sample shares more variants with others
- **Percentage matters**: Look at unique variants as a percentage of total variants

---

## Citation

If you use BreedVarPipe in your research, please cite:

```bibtex
@software{breedvarpipe2024,
  author = {Pooja, B.N.},
  title = {BreedVarPipe: Automated Pipeline for Breed-Specific Variant Detection},
  year = {2024},
  url = {https://github.com/Bioinfo_code_analytics/breedvarpipe},
  version = {1.0}
}
```

**Please cite this pipeline in any publications, presentations, or derivative works.**

---

## License

This project is licensed under the **MIT License** - see below for details.

### MIT License

```
MIT License

Copyright (c) 2024 Pooja.B.N

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

**What this means:**
- Anyone can use, modify, and distribute this software
- Both commercial and non-commercial use is allowed
- You must include the original copyright notice
- You must provide attribution to the original author
- No warranty is provided

---

## Contributing

Contributions are welcome! Here's how you can help:

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/AmazingFeature`)
3. **Commit** your changes (`git commit -m 'Add some AmazingFeature'`)
4. **Push** to the branch (`git push origin feature/AmazingFeature`)
5. **Open** a Pull Request

### Areas for Contribution
- Additional visualization options
- Support for more variant types
- Performance optimizations
- Documentation improvements
- Bug fixes

---

## Troubleshooting

### Common Issues

**Issue**: "No VCF files found"
- **Solution**: Ensure your VCF file is in the current directory or use `-i` flag

**Issue**: "BCFtools not found"
- **Solution**: Install BCFtools: `sudo apt-get install bcftools`

**Issue**: "Python module not found"
- **Solution**: Install required packages: `pip3 install pandas matplotlib seaborn numpy`

**Issue**: "Permission denied"
- **Solution**: Make script executable: `chmod +x breedvarpipe_auto.sh`

**Issue**: "Index file not found"
- **Solution**: The pipeline auto-generates indices, but you can manually index: `bcftools index your_file.vcf.gz`

---

## Support

- **Issues**: [GitHub Issues](https://github.com/Bioinfo_code_analytics/breedvarpipe/issues)
- **Questions**: Open a discussion on GitHub
- **Email**: your.email@example.com

---

## Acknowledgments

- Built with [BCFtools](http://samtools.github.io/bcftools/)
- Visualization powered by [Matplotlib](https://matplotlib.org/) and [Seaborn](https://seaborn.pydata.org/)
- Inspired by the need for automated variant analysis in population genomics

---

## Related Resources

- [BCFtools Documentation](http://samtools.github.io/bcftools/bcftools.html)
- [VCF Format Specification](https://samtools.github.io/hts-specs/VCFv4.2.pdf)
- [Population Genetics Analysis Guide](https://www.nature.com/articles/nrg.2017.8)

---

## Version History

### v1.0 (2024)
- Initial release
- Auto-discovery of VCF files
- Auto-detection of samples
- Fixed unique variant detection algorithm
- Comprehensive visualization and reporting
- Multi-threaded processing support

---

**Made with care for the genomics community**

*If this pipeline helped your research, please star the repository and cite it in your work!*
