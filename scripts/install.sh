#!/usr/bin/env bash
# Links every skill in skills/ into the folders coding agents read skills from.
#
#   scripts/install.sh --codex    # ~/.agents/skills (read by Codex)
#   scripts/install.sh --claude   # ~/.claude/skills (Claude Code, without the plugin)
#   add --dry-run to print what would change
#
# For Claude Code the plugin is the preferred install (see README): plugin
# skills are namespaced, so they never collide with skills of the same name.
#
# An existing entry that is not already a link to this repository is left
# alone and reported, never overwritten.

set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
targets=()
dry_run=0

for arg in "$@"; do
  case "$arg" in
    --codex) targets+=("$HOME/.agents/skills") ;;
    --claude) targets+=("$HOME/.claude/skills") ;;
    --dry-run) dry_run=1 ;;
    *) echo "unknown option: $arg" >&2; exit 1 ;;
  esac
done

if [[ ${#targets[@]} -eq 0 ]]; then
  echo "usage: scripts/install.sh [--codex] [--claude] [--dry-run]" >&2
  exit 1
fi

conflicts=0

for target in "${targets[@]}"; do
  [[ "$dry_run" -eq 1 ]] || mkdir -p "$target"
  for skill in "$repo"/skills/*/; do
    skill="${skill%/}"
    name="$(basename "$skill")"
    dest="$target/$name"

    if [[ -L "$dest" && "$(readlink "$dest")" == "$skill" ]]; then
      echo "ok        $dest"
    elif [[ -e "$dest" || -L "$dest" ]]; then
      echo "conflict  $dest already exists and is not this repository's $name; left alone" >&2
      conflicts=1
    elif [[ "$dry_run" -eq 1 ]]; then
      echo "would link $dest -> $skill"
    else
      ln -s "$skill" "$dest"
      echo "linked    $dest -> $skill"
    fi
  done
done

exit "$conflicts"
