#!/usr/bin/env bash
# The repository's pre-commit hook. Install once per clone:
#   ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit

set -euo pipefail

dir="$(cd "$(dirname "$(readlink -f "$0" 2>/dev/null || echo "$0")")" && pwd)"
[[ -f "$dir/leak-check.sh" ]] || dir="$(git rev-parse --show-toplevel)/scripts"

"$dir/leak-check.sh"
"$dir/changelog-check.sh"
