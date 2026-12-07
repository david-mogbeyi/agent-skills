#!/usr/bin/env bash
# Fails a commit that changes what users install without recording it in
# CHANGELOG.md. Run from the pre-commit hook (scripts/pre-commit.sh), or by
# hand before committing. Checks the staged changes.
#
#   1. A staged change under skills/, templates/, scripts/ or .claude-plugin/
#      needs a staged change to CHANGELOG.md.
#   2. A staged version bump in .claude-plugin/plugin.json needs a
#      "## [<version>]" section in the staged CHANGELOG.md.

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

staged="$(git diff --cached --name-only --diff-filter=ACMRD)"
[[ -n "$staged" ]] || exit 0

shipped="$(grep -E '^(skills/|templates/|scripts/|\.claude-plugin/)' <<<"$staged" || true)"

if [[ -n "$shipped" ]] && ! grep -qx 'CHANGELOG.md' <<<"$staged"; then
  echo "changelog-check: these staged files change what users install:" >&2
  sed 's/^/  /' <<<"$shipped" >&2
  echo "changelog-check: add an entry under ## [Unreleased] in CHANGELOG.md (see AGENTS.md)." >&2
  exit 1
fi

if grep -qx '.claude-plugin/plugin.json' <<<"$staged"; then
  version="$(git show :.claude-plugin/plugin.json | sed -nE 's/^[[:space:]]*"version":[[:space:]]*"([^"]+)".*/\1/p')"
  if [[ -n "$version" ]] && ! git show :CHANGELOG.md 2>/dev/null | grep -qF "## [$version]"; then
    echo "changelog-check: plugin.json is at $version, but CHANGELOG.md has no '## [$version]' section." >&2
    echo "changelog-check: move the Unreleased entries under it (see AGENTS.md, Releasing a version)." >&2
    exit 1
  fi
fi

echo "changelog-check: clean."
