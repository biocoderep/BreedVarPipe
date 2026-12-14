#!/bin/bash
set -euo pipefail
echo "Step 6: Finding unique (breed-specific) SNPs"
source "$(dirname "${BASH_SOURCE[0]}")/unique_common.sh"
find_unique snps SNPs
echo "✓ Unique SNP extraction completed"
