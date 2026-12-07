# Changelog

Every notable change to these skills, newest first. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/): the version is the one in [`.claude-plugin/plugin.json`](.claude-plugin/plugin.json), which Claude Code uses to offer plugin updates.

While the version is below 1.0, a minor version adds or changes a skill, and a patch version sharpens wording or fixes a mistake without changing what a skill does.

## [Unreleased]

## [0.5.1] - 2026-12-08

### Added

- Five lessons in `do-ticket`'s `engineering-lessons.md` from the first `retro` run on a real project: paginate until a page comes back empty; match an upload by the id it returned; a gate that fails for its own reasons hides real failures; skipped end-to-end tests mean untested when they are the only tests; generate files in the formatter's format.

## [0.5.0] - 2026-12-08

### Added

- **`setup-repo`**: lays the technical and AI-agent foundation of a repository as an ordered series of small pull requests: pinned toolchain and hooks, `AGENTS.md` and the project profile, validated configuration, API conventions (error envelope, request IDs, redacted logging, health checks, a committed API document with a drift check), ordered migrations, a test foundation with database safety guards, CI with an aggregate required check, containers, and agent wiring. It settles the decisions that are expensive to reverse (money, time, IDs) before the first feature, and records conditional infrastructure (jobs, outbox, brokers, replicas) with the trigger that would justify it instead of building it. On an existing repository it audits against the same baseline and builds only the phases you approve.
- `CHANGELOG.md`, and an `AGENTS.md` that asks every change to record itself here.
- `scripts/changelog-check.sh`, run by the new `scripts/pre-commit.sh` hook alongside the leak check. It fails a commit that changes a skill, the profile template, a manifest, or a script without updating this file, and a version bump with no matching section here.

## [0.4.0] - 2026-12-08

### Added

- **`do-ticket-fast`**: the lean flow for small, low-risk issues. A 5–10 line plan, focused checks, and one self-review; it hands over to `do-ticket` for new tables, data backfills, money, auth, contracts installed clients rely on, and the profile's careful areas.
- **`retro`**: the learning loop. Reads what happened on finished pull requests (agent and human review findings, fix commits, CI failures, reverts, follow-up bugs) and records lessons backed by evidence in the project's `.agents/lessons.md`. It proposes profile fixes and automated checks, and flags lessons general enough for the shared `engineering-lessons.md`.
- Project profile: **Worktrees** and **Careful areas** sections, and a note about the lessons file.

### Changed

- `prepare`, `preflight`, `do-ticket`, `pr-review`, and `make-ticket` read `.agents/lessons.md` when it exists and check their work against the entries that match.
- `do-ticket` points small, low-risk issues to `do-ticket-fast`.
- README: seven skills, a pipeline diagram with the learning loop, and a section explaining it.

## [0.3.0] - 2026-12-08

### Added

- **`make-ticket`**: turns a rough request (an idea, a bug report, a stack trace, a pasted thread) into one new, well-formed issue. It searches for duplicates first, checks names against the repository, splits a request into at most five issues when it bundles independent outcomes, and leaves the design to `prepare`. Ships with an issue template for bugs, features, and tasks.
- Project profile: search, create, and link operations for the tracker, defaults for a new issue (team, project, initial status, labels), and examples for Linear, GitHub Issues, and Jira.

### Changed

- `prepare` sends requests to create a new issue to `make-ticket`.
- README redesigned: a centered header, a pipeline diagram, a quick start, linked skill cards, side-by-side install options, and collapsible secondary sections.

## [0.2.1] - 2026-11-03

### Changed

- Sharpened `preflight`, `prepare`, and `do-ticket` after a side-by-side run against real issues:
  - find every reader and writer of the data an issue changes, including raw SQL;
  - check dependencies that are not tracker relations: internal contracts, and sibling repositories' clients;
  - treat a proposed mechanism that would break the issue's own acceptance criteria as a finding, with a correction;
  - read large authoritative documents by searching for the issue's terms.

## [0.2.0] - 2026-11-03

### Added

- **`do-ticket`**: implements one issue end to end as review-ready pull requests, one per touched repository and cross-linked when there are several, with two adversarial review passes. Ships with quality gates, a pull request description template, multi-repo guidance, and `engineering-lessons.md`.

### Changed

- Renamed the plugin marketplace to `david-mogbeyi-skills`, because `agent-skills` is reserved.

## [0.1.0] - 2026-11-03

### Added

- **`prepare`**: rewrites an issue so an agent can implement it.
- **`preflight`**: a read-only readiness check that reports `READY`, `READY WITH ASSUMPTIONS`, or `BLOCKED`.
- **`pr-review`**: reviews a pull request for correctness and unnecessary complexity, and posts one review.
- The per-project profile template, the Claude Code plugin and marketplace manifests, `scripts/install.sh` for Codex and Claude Code, and `scripts/leak-check.sh`.

[Unreleased]: https://github.com/david-mogbeyi/agent-skills/compare/247d504...HEAD
[0.5.1]: https://github.com/david-mogbeyi/agent-skills/compare/44b0da1...247d504
[0.5.0]: https://github.com/david-mogbeyi/agent-skills/compare/4c2d615...44b0da1
[0.4.0]: https://github.com/david-mogbeyi/agent-skills/compare/9f99e94...4c2d615
[0.3.0]: https://github.com/david-mogbeyi/agent-skills/compare/64c408e...9f99e94
[0.2.1]: https://github.com/david-mogbeyi/agent-skills/compare/78befa1...64c408e
[0.2.0]: https://github.com/david-mogbeyi/agent-skills/compare/cd96dee...78befa1
[0.1.0]: https://github.com/david-mogbeyi/agent-skills/commit/cd96dee
