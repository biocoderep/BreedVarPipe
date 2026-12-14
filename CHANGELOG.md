# Changelog

## [0.1.0] - 2026-12-14
First versioned, installable release.

### Changed
- Pipeline steps are now real files in `lib/breedvarpipe/` instead of scripts generated at run time.
- New command `bin/breedvarpipe` replaces `breedvarpipe_auto.sh`.
- The input VCF is read in place, not copied into the project folder.

### Added
- Working `-i`, `-s`, `-o`, `-t`, `-y` options (previously documented but ignored).
- `--version`, `--help`, `--test`.
- `environment.yml` (conda), toy dataset with expected output, GitHub Actions test, `CITATION.cff`.
- `Dockerfile` and a workflow that publishes the image to `ghcr.io/biocoderep/breedvarpipe` on each release.
- Checks that tools are installed and that requested samples exist in the VCF.

### Fixed
- Steps 5 and 6 (unique variants) now use one `bcftools` call per sample instead of one per variant. Output is identical to the old method on test data (60 sites, 5 samples, phased and missing genotypes). Whole run on that test: 84 s before, 30 s after (most of the remainder is plotting); the saving grows with the number of variants.
- `Total_INDELs` / `Total_SNPs` per sample were over-counted: the `GT="alt"` filter ran before sample subsetting, so each sample was given every site where *any* sample had an ALT allele. Unique-variant counts were not affected. Results from earlier versions should be re-run.
