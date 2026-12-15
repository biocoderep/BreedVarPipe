# BreedVarPipe

**Automated Pipeline for Breed-Specific Variant Detection**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Conda](https://img.shields.io/badge/install-conda-green.svg)](environment.yml)
[![Tests](https://github.com/biocoderep/BreedVarPipe/actions/workflows/test.yml/badge.svg)](https://github.com/biocoderep/BreedVarPipe/actions/workflows/test.yml)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25222568.svg)](https://doi.org/10.5281/zenodo.25222568)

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

- [Installation](#installation)
- [Quick Start](#quick-start)
- [Pipeline Overview](#pipeline-overview)
- [Output Files](#output-files)
- [Usage Examples](#usage-examples)
- [Citation](#citation)
- [Contributing](#contributing)
- [Support](#support)

---

## Installation

BreedVarPipe needs `bcftools`, `bgzip` and Python (pandas, matplotlib, seaborn). The conda environment installs all of them.

```bash
git clone https://github.com/biocoderep/BreedVarPipe.git
cd BreedVarPipe
conda env create -f environment.yml
conda activate breedvarpipe

./bin/breedvarpipe --test        # should print: TEST PASSED
```

To use a fixed version (recommended for publications), check out a release tag:

```bash
git checkout v0.1.0
```

### Docker (alternative to conda)

```bash
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/data" \
  ghcr.io/biocoderep/breedvarpipe:0.1.0 -i /data/variants.vcf.gz -o /data/results_run -y
```

`--user` makes the output files belong to you. Use paths under `/data` for input and output.

Linux or macOS. 4 GB RAM minimum (8 GB+ for large VCFs).

---

## Quick Start

```bash
# all samples in the VCF, no prompts
./bin/breedvarpipe -i variants.vcf.gz -y

# chosen samples, 8 threads, custom output folder
./bin/breedvarpipe -i variants.vcf.gz -s "Labrador,Poodle,Beagle" -t 8 -o my_run

# interactive: find the VCF in this folder and ask which samples to use
./bin/breedvarpipe
```

| Option | Meaning |
|---|---|
| `-i FILE` | Input multi-sample VCF / VCF.GZ |
| `-s LIST` | Comma-separated samples (default: all) |
| `-o DIR` | Output folder (default `BreedVarPipe`) |
| `-t N` | Threads (default 4) |
| `-y` | Never prompt |
| `--test` | Run the bundled toy dataset and check the result |
| `--version`, `--help` | |

At least two samples are required.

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
./bin/breedvarpipe -i dog_breeds.vcf.gz -s "Labrador,Poodle,Beagle"
```

### Example 2: Compare Cattle Lines

```bash
# Auto-detect all samples in cattle VCF
./bin/breedvarpipe -i cattle_variants.vcf.gz
# Add -y to skip the prompt and use every sample
```

### Example 3: Large Dataset with More Threads

```bash
./bin/breedvarpipe -i large_dataset.vcf.gz -t 16 -y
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

If you use BreedVarPipe, please cite the archived release:

> Naik, P. B. *BreedVarPipe: Automated Pipeline for Breed-Specific Variant Detection* (v0.1.0). Zenodo. https://doi.org/10.5281/zenodo.25222569

- **All versions (always the latest):** [10.5281/zenodo.25222568](https://doi.org/10.5281/zenodo.25222568)
- **This release, v0.1.0:** [10.5281/zenodo.25222569](https://doi.org/10.5281/zenodo.25222569)

GitHub's **"Cite this repository"** button (from [CITATION.cff](CITATION.cff)) gives ready-made BibTeX and APA. For reproducible work, cite the version DOI of the release you used.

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

**"bcftools not found" / "python packages missing"** - activate the environment: `conda activate breedvarpipe`.

**"No VCF files found"** - give the file with `-i`.

**"sample 'X' is not in the VCF"** - list the names with `bcftools query -l your.vcf.gz`.

**Plots take ~15 s even on tiny inputs** - this is fixed start-up cost of matplotlib, not the data size.

---

## Support

- **Issues**: [GitHub Issues](https://github.com/biocoderep/BreedVarPipe/issues)
- **Questions**: Open a discussion on GitHub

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

See [CHANGELOG.md](CHANGELOG.md).

---

**Made with care for the genomics community**

*If this pipeline helped your research, please star the repository and cite it in your work!*
