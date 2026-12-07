# Working in this repository

This repository publishes skills for coding agents. Its users install it as a Claude Code plugin or link it for Codex, so every change ships to them.

## Record every change in the changelog

Any change to a skill, a reference file, the profile template, a manifest, or a script gets an entry in [CHANGELOG.md](CHANGELOG.md), in the same commit.

- Add the entry under `## [Unreleased]`, in `Added`, `Changed`, `Fixed`, or `Removed`. Create the subsection if it is missing.
- Write for someone deciding whether to update: what a skill now does differently, not which lines moved. Name the skill in backticks.
- One entry per change a user would notice. Wording-only edits that change no behavior can share one entry.
- README-only and changelog-only changes need no entry.

## Releasing a version

When the user asks to release, or a change should reach plugin users now:

1. Pick the version. Below 1.0: a minor version adds or changes a skill; a patch version sharpens wording or fixes a mistake without changing what a skill does.
2. Set it in `.claude-plugin/plugin.json`.
3. Rename `## [Unreleased]` to `## [x.y.z] - YYYY-MM-DD`, add a fresh empty `## [Unreleased]` above it, and update the compare links at the bottom of the file.
4. Commit the version bump and the changelog together.

## Checks

Install the pre-commit hook once per clone:

```bash
ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit
```

It runs `scripts/leak-check.sh` (no private terms) and `scripts/changelog-check.sh` (the rules above). Never bypass it with `--no-verify`; fix what it reports.

## Writing skills

- Keep each skill standalone: it installs on its own, so it cannot rely on another skill's files being loaded, only on them being reachable.
- Project facts belong in the project profile template, never in a skill. No project, product, or company names anywhere in this repository.
- Every skill reads `.agents/project-profile.md` and, when present, `.agents/lessons.md` in its step 0.
