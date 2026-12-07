#!/usr/bin/env bash
# Fails when any tracked or untracked (non-ignored) file contains a term from a
# private denylist. The denylist lives outside this repository on purpose: the
# list itself names the private projects these skills were extracted from.
#
# Usage:
#   scripts/leak-check.sh            # check the working tree
#   scripts/leak-check.sh --history  # also check every commit on every branch
#
# Denylist: $AGENT_SKILLS_DENYLIST, else ~/.config/agent-skills/denylist.txt.
# One case-insensitive fixed string per line; blank lines and # comments ignored.
#
# Install as a pre-commit hook:
#   ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit   (runs this and changelog-check.sh)

set -euo pipefail

denylist="${AGENT_SKILLS_DENYLIST:-$HOME/.config/agent-skills/denylist.txt}"

if [[ ! -f "$denylist" ]]; then
  echo "leak-check: no denylist at $denylist" >&2
  echo "leak-check: create it (one private term per line) or set AGENT_SKILLS_DENYLIST." >&2
  exit 1
fi

patterns="$(mktemp)"
trap 'rm -f "$patterns"' EXIT
grep -v -e '^[[:space:]]*#' -e '^[[:space:]]*$' "$denylist" > "$patterns" || true

if [[ ! -s "$patterns" ]]; then
  echo "leak-check: denylist $denylist has no terms." >&2
  exit 1
fi

cd "$(git rev-parse --show-toplevel)"
found=0

# Working tree: tracked files plus untracked files that are not ignored, so a
# new file is caught before it is ever staged.
while IFS= read -r -d '' file; do
  [[ -f "$file" ]] || continue
  # Standard license boilerplate; its warranty wording can contain denylisted substrings.
  [[ "$file" == "LICENSE" ]] && continue
  if grep -n -i -F -f "$patterns" -- "$file" >/dev/null 2>&1; then
    grep -n -i -F -f "$patterns" -- "$file" | sed "s|^|$file:|"
    found=1
  fi
done < <(git ls-files -z --cached --others --exclude-standard)

if [[ "${1:-}" == "--history" ]] && git rev-parse --verify -q HEAD >/dev/null; then
  if git log --all -p --no-color -- . ':(exclude)LICENSE' | grep -n -i -F -f "$patterns"; then
    echo "leak-check: the matches above are in git history." >&2
    found=1
  fi
fi

if [[ "$found" -ne 0 ]]; then
  echo "leak-check: private terms found. Remove them before committing." >&2
  exit 1
fi

echo "leak-check: clean."
