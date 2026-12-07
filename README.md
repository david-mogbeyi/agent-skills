<div align="center">

# agent-skills

**From a rough idea to a reviewed pull request, one tracker issue at a time, and a little better every time.**

Eight skills for coding agents that lay the repository's foundation, then write the ticket, sharpen it, check it, build it, review it, and learn from how it went.<br>
They work with **Claude Code** and **Codex**, and with Linear, GitHub Issues, or Jira.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Claude Code](https://img.shields.io/badge/Claude_Code-plugin-D97757)
![Codex](https://img.shields.io/badge/Codex-skills-111111)

[Quick start](#quick-start) · [The skills](#the-skills) · [Learning loop](#the-learning-loop) · [Project profile](#plug-in-your-project) · [Install](#install) · [Layout](#repository-layout) · [Changelog](CHANGELOG.md)

</div>

---

## The pipeline

```mermaid
flowchart LR
    idea(["💡 Rough idea<br/>or bug report"]) --> make["<b>make-ticket</b><br/>creates the issue"]
    make --> prep["<b>prepare</b><br/>rewrites it as a contract"]
    prep --> pre{"<b>preflight</b><br/>ready?"}
    pre -- "READY" --> do["<b>do-ticket</b><br/>or <b>do-ticket-fast</b><br/>builds it, opens PRs"]
    pre -- "BLOCKED" --> prep
    do --> review["<b>pr-review</b><br/>reviews the PR"]
    review --> merge(["✅ Human merges"])
    merge --> retro["<b>retro</b><br/>learns from it"]
    retro -. "lessons.md" .-> lessons[("📚 Project<br/>lessons")]
    lessons -.-> prep
    lessons -.-> do
    lessons -.-> review
```

Each step is its own skill, so you can enter anywhere: run `prepare` on an issue someone else wrote, or `pr-review` on a pull request a person opened. The dotted lines are the [learning loop](#the-learning-loop): what went wrong on finished work becomes a check on the next ticket.

> [!IMPORTANT]
> **One rule runs through every skill: build the smallest clean solution that completely satisfies the current requirement, and make complexity earn its place.**
> A new table, a blocker, or a review finding needs evidence, not taste.

## Quick start

```text
/plugin marketplace add david-mogbeyi/agent-skills
/plugin install agent-skills@david-mogbeyi-skills
```

Then, in your project:

```text
/agent-skills:make-ticket CSV export drops rows after the first 1,000
/agent-skills:prepare ABC-42
/agent-skills:preflight ABC-42
/agent-skills:do-ticket ABC-42
/agent-skills:pr-review #118
/agent-skills:retro #118
```

> [!TIP]
> Add a [project profile](#plug-in-your-project) first. The skills run without one, but with it they know your tracker, your branches, and the exact commands that prove a change. Starting a new repository? `/agent-skills:setup-repo` builds the foundation and writes the profile for you.

## The skills

| | Skill | What it does | What it changes |
|:-:|---|---|---|
| 📝 | [**make-ticket**](skills/make-ticket/SKILL.md) | Turns a rough request (an idea, a bug report, a stack trace, a pasted thread) into one new, well-formed issue. Searches for duplicates first and checks names against the repository. | Creates issues and their links |
| 🧭 | [**prepare**](skills/prepare/SKILL.md) | Rewrites an issue so an agent can implement it: scope, out of scope, business rules, API contract, acceptance criteria, and guardrails against overbuilding. | The issue description only |
| 🛫 | [**preflight**](skills/preflight/SKILL.md) | Checks whether the repository is ready for the issue right now, and reports `READY`, `READY WITH ASSUMPTIONS`, or `BLOCKED` with evidence. | Nothing, it is read-only |
| 🛠️ | [**do-ticket**](skills/do-ticket/SKILL.md) | Implements the issue end to end: plan, branch, code, tests, two adversarial review passes, and review-ready pull requests, one per touched repository, cross-linked. | Branches, commits, PRs, issue status. Never merges |
| ⚡ | [**do-ticket-fast**](skills/do-ticket-fast/SKILL.md) | The lean version for small, low-risk issues: a 5–10 line plan, focused checks, one self-review. Hands over to `do-ticket` for persistence, money, auth, or the project's careful areas. | Same as `do-ticket`. Never merges |
| 🔍 | [**pr-review**](skills/pr-review/SKILL.md) | Reviews a pull request against its issue, for correctness and for unnecessary complexity, runs the quality gates, and posts one review. | One review. Approves only when asked |
| 🏗️ | [**setup-repo**](skills/setup-repo/SKILL.md) | Lays a repository's foundation as a series of small pull requests: toolchain, `AGENTS.md`, validated configuration, API conventions, migrations, test foundation and CI, containers, and agent wiring. On an existing repository it audits against the same baseline and fills the gaps you approve. Writes the project profile. | Branches, commits, PRs, the profile. Never merges |
| 🔁 | [**retro**](skills/retro/SKILL.md) | Reads what happened on finished PRs (review findings, fix commits, CI failures, reverts) and records the lessons proven by evidence in `.agents/lessons.md`, which every other skill reads. | The lessons file, and the profile when a fact in it was wrong |

<details>
<summary><b>When to use which</b></summary>

<br>

| You have | Run |
|---|---|
| An idea, a complaint, an error log, a Slack thread | `make-ticket` |
| An issue that is vague, or prescribes too much | `prepare` |
| A prepared issue, and you want to know if work can start | `preflight` |
| A ready issue | `do-ticket` |
| A small, low-risk ready issue: copy, config, a field, a bug in one place | `do-ticket-fast` |
| An open pull request | `pr-review` |
| Merged or closed PRs, a week of work, a painful review | `retro` |
| A new repository, or one that agents keep tripping over | `setup-repo` |

`do-ticket` also carries [engineering-lessons.md](skills/do-ticket/references/engineering-lessons.md), a list of failure modes worth checking any plan against, whether or not an agent writes the code.

</details>

## The learning loop

Most agent workflows are as good on the hundredth ticket as on the first. This one is meant to get better.

```text
finished PR ──► retro ──► .agents/lessons.md ──► read by prepare, preflight, do-ticket, do-ticket-fast, pr-review
                  │
                  ├──► profile fixes (a wrong gate command, a missing checklist item, a new careful area)
                  └──► candidates for the shared engineering-lessons.md in this repository
```

`retro` keeps a lesson only when it cost a real round trip (a review fix, a failed CI run, a revert, a follow-up bug), is likely to recur, and comes with a check that takes under a minute. Each lesson links to its evidence. When a lesson could be a lint rule, a test, or a CI step, `retro` says so, because a check that runs by itself beats a note someone has to read. The file stays under 40 entries, and every edit is left uncommitted for you to review.

Run it after each merged ticket, or weekly with `/agent-skills:retro recent`.

## Plug in your project

The skills hold the process. Your project supplies the facts in one file: **`.agents/project-profile.md`**.

```text
your-repo/                          or, for several repositories:
└── .agents/                        workspace/
    ├── project-profile.md          ├── .agents/
    └── lessons.md   (by retro)     │   ├── project-profile.md
                                    │   └── lessons.md
                                    ├── api/
                                    └── web/
```

Copy [templates/project-profile.md](templates/project-profile.md) and fill it in. It records:

| Section | For example |
|---|---|
| **Repositories** | names, paths, roles, base branches, merge order |
| **Tracker** | how to read, search, create, update, link, and comment on an issue |
| **New issue defaults** | team, project, initial status, labels |
| **Naming** | branch and pull request formats |
| **Worktrees** | your own worktree tool, if you have one |
| **Quality gates** | the exact format, lint, type, test, and build commands per repository |
| **Testing conventions** | where tests live, which level is preferred |
| **Authoritative documents** | which spec to read for which kind of issue |
| **Review checklist** | project rules `pr-review` enforces |
| **Out of scope by default** | surfaces no ticket should build unasked |
| **Careful areas** | where `do-ticket-fast` must hand over to `do-ticket` |
| **Safety constraints** | environments tests must never touch, quotas, test accounts |

Each skill looks for the profile in the repository root, then in each parent folder. Without one, it falls back to `AGENTS.md`, `CLAUDE.md`, the build manifest, and CI config, and tells you what it inferred.

## Install

<table>
<tr>
<td width="33%" valign="top">

**Claude Code (plugin)**<br>
*recommended*

```text
/plugin marketplace add david-mogbeyi/agent-skills
/plugin install agent-skills@david-mogbeyi-skills
```

Skills are namespaced, for example `/agent-skills:preflight ABC-17`, so they never clash with a project's own skills.

</td>
<td width="33%" valign="top">

**Codex**

```bash
git clone https://github.com/david-mogbeyi/agent-skills.git
agent-skills/scripts/install.sh --codex
```

Links each skill into `~/.agents/skills`. Invoke one with `$preflight ABC-17`.

</td>
<td width="33%" valign="top">

**Claude Code, no plugin**

```bash
agent-skills/scripts/install.sh --claude
```

Links the skills into `~/.claude/skills` under their plain names, for example `/preflight ABC-17`.

</td>
</tr>
</table>

The install script never overwrites an existing skill folder; it reports the conflict instead. Add `--dry-run` to see what it would do.

## Repository layout

```text
skills/<name>/SKILL.md            the skill (one format for Claude Code and Codex)
skills/<name>/references/         templates and rubrics the skill reads
skills/<name>/agents/openai.yaml  Codex display metadata
templates/project-profile.md      the file each project fills in
.claude-plugin/                   Claude Code plugin and marketplace manifests
scripts/install.sh                links skills for Codex or Claude Code
scripts/pre-commit.sh             the pre-commit hook: runs the two checks below
scripts/leak-check.sh             blocks private terms from being committed
scripts/changelog-check.sh        blocks shipped changes that skip the changelog
CHANGELOG.md                      what changed in each version
AGENTS.md                         rules for agents (and people) changing this repository
```

Every change that ships to users is recorded in [CHANGELOG.md](CHANGELOG.md). The pre-commit hook enforces it: a commit that touches a skill, the profile template, a manifest, or a script without a changelog entry is refused. See [AGENTS.md](AGENTS.md) for how to write an entry and cut a version.

<details>
<summary><b>Keeping private details out</b></summary>

<br>

These skills were extracted from private projects. `scripts/leak-check.sh` fails if any file contains a term from a denylist kept **outside** the repository (`~/.config/agent-skills/denylist.txt`, or the path in `AGENT_SKILLS_DENYLIST`), so the list itself is never published. It runs in the pre-commit hook, which you install once per clone:

```bash
ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit
```

Run `scripts/leak-check.sh --history` before making the repository public, to check every past commit too.

</details>

## License

MIT. See [LICENSE](LICENSE).
