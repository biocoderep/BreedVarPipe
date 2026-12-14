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
- Checks that tools are installed and that requested samples exist in the VCF.

### Fixed
- `Total_INDELs` / `Total_SNPs` per sample were over-counted: the `GT="alt"` filter ran before sample subsetting, so each sample was given every site where *any* sample had an ALT allele. Unique-variant counts were not affected. Results from earlier versions should be re-run.
