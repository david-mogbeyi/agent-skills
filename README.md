# agent-skills

Skills that take one tracker issue to a reviewed pull request with a coding agent. They work with Claude Code and with Codex.

| Skill | What it does | Changes anything? |
|---|---|---|
| `prepare` | Rewrites an issue so an agent can implement it: scope, out of scope, business rules, API contract, acceptance criteria, and guardrails against overbuilding. | Updates the issue description only |
| `preflight` | Checks whether the repository is ready for that issue right now, and reports `READY`, `READY WITH ASSUMPTIONS`, or `BLOCKED` with evidence. | Nothing (read-only) |
| `do-ticket` | Implements the issue end to end: plan, branch, code, tests, two adversarial review passes, and review-ready pull requests (one per touched repository, cross-linked when there are several). | Branch, commits, pull requests, issue status; never merges |
| `pr-review` | Reviews a GitHub pull request against its issue, for correctness and for unnecessary complexity, runs the project's quality gates, and posts one review. | Posts one review; never approves unless asked |

The usual order is `prepare` → `preflight` → `do-ticket` → `pr-review`. `do-ticket` also carries [engineering-lessons.md](skills/do-ticket/references/engineering-lessons.md), a list of failure modes worth checking any plan against.

All three share one stance: **build the smallest clean solution that completely satisfies the current requirement, and make complexity earn its place.** A finding, a blocker, or a new table needs evidence, not taste.

## How a project plugs in

The skills hold the process. Each project supplies its own facts in one file, `.agents/project-profile.md`, which records:

- the repositories and their base branches (one repository or several);
- the issue tracker, and the exact tool or command to read, update, and comment on an issue;
- branch and pull request naming;
- the quality-gate commands for each repository;
- testing conventions and a project-specific review checklist;
- the documents to read for certain kinds of issue;
- what is out of scope by default;
- safety constraints every run must respect, and any steps to take after a pull request opens.

Copy [templates/project-profile.md](templates/project-profile.md) into your repository (or into the folder above several sibling repositories) and fill it in. Each skill looks in the repository root first, then in each parent folder. Without a profile the skills fall back to reading `AGENTS.md`, `CLAUDE.md`, the build manifest, and CI config, and tell you what they inferred.

## Install

### Claude Code (plugin)

```
/plugin marketplace add david-mogbeyi/agent-skills
/plugin install agent-skills@david-mogbeyi-skills
```

Plugin skills are namespaced, for example `/agent-skills:preflight ABC-17`, so they never clash with a project's own skills of the same name.

### Codex

```
git clone https://github.com/david-mogbeyi/agent-skills.git
agent-skills/scripts/install.sh --codex
```

This links each skill into `~/.agents/skills`. Invoke one with `$preflight ABC-17`. The script never overwrites an existing skill folder; it reports the conflict instead.

### Claude Code without the plugin

`scripts/install.sh --claude` links the skills into `~/.claude/skills` under their plain names.

## Layout

```
skills/<name>/SKILL.md          the skill (shared format for Claude Code and Codex)
skills/<name>/references/       templates and rubrics the skill reads
skills/<name>/agents/openai.yaml  Codex display metadata
templates/project-profile.md    the file each project fills in
.claude-plugin/                 Claude Code plugin and marketplace manifests
scripts/install.sh              links skills for Codex or Claude Code
scripts/leak-check.sh           blocks private terms from being committed
```

## Keeping private details out

These skills were extracted from private projects. `scripts/leak-check.sh` fails if any file contains a term from a denylist kept **outside** the repository (`~/.config/agent-skills/denylist.txt`, or the path in `AGENT_SKILLS_DENYLIST`), so the list itself is never published. Link it as a pre-commit hook:

```
ln -s ../../scripts/leak-check.sh .git/hooks/pre-commit
```

Run `scripts/leak-check.sh --history` before making the repository public, to check every past commit too.

## License

MIT. See [LICENSE](LICENSE).
