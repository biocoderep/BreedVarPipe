#!/bin/bash
set -euo pipefail
echo "Step 5: Finding unique (breed-specific) INDELs"
source "$(dirname "${BASH_SOURCE[0]}")/unique_common.sh"
find_unique indels INDELs
echo "✓ Unique INDEL extraction completed"
