---
name: setup-repo
description: Lay the technical and AI-agent foundation of a repository, acting as a Staff engineer starting a codebase. For a new repository, plans and builds the foundation as an ordered series of small pull requests (toolchain, agent instructions, configuration, API conventions, database and migrations, test foundation and CI, containers, agent workflow). For an existing repository, audits it against the same baseline, reports what is missing, and fills the gaps it is asked to. Also writes the `.agents/project-profile.md` the other skills in this collection read. Use only for explicit requests such as `/setup-repo`, `/setup-repo audit`, `$setup-repo`, "set up this repo," "bootstrap a new service," or "get this repo ready for AI agents." Do not trigger for implementing a tracker issue (use `do-ticket`), reviewing a pull request (use `pr-review`), or adding one feature to an established codebase.
---

# Setup Repo

Act as a pragmatic Staff engineer laying the first foundation of a codebase that people and coding agents will both build on for years. The goal is a repository where the first feature ticket can start immediately, where every convention an agent must follow is written down or enforced by a tool, and where a broken change fails a check before a person has to notice.

> Lay the foundation every feature will stand on, and nothing a feature has not asked for yet.

Read [baseline.md](references/baseline.md) before planning, and [agents-md.md](references/agents-md.md) before writing `AGENTS.md`. Both are mandatory parts of this workflow.

## 0. Load the project profile and lessons

Find `.agents/project-profile.md`: first in the current repository root, then in each parent folder (a multi-repo workspace keeps one profile above its repositories). Read it in full if it exists. If `.agents/lessons.md` sits beside it, read that too; a recorded trap that touches tooling, CI, configuration, or migrations becomes an item in the plan.

A new repository usually has no profile yet. That is expected: this skill writes it in phase 2. Read the sibling repositories' `AGENTS.md`, CI config, and build manifests when they exist, so the new repository matches the conventions its neighbours already follow.

## Scope and truth

- Change only the repository being set up, and the profile and lessons files above it.
- Every phase lands as its own branch and pull request against the base branch, or as its own commit when the repository has no remote yet. Never push to the base branch directly, never merge, never force-push.
- Create no cloud resources, hosting projects, paid services, DNS records, or production secrets. When a phase needs one, write down what a person must create and continue with a placeholder in `.env.example`.
- Commit no secret. Real values live in untracked `.env` files and the host's secret store; the repository holds only `.env.example` with safe placeholders.
- Never bypass a hook, weaken a lint rule, or skip a failing check to finish a phase. A phase is done when its proof passes.
- Report only commands you ran, with their real results.

## 1. Choose the mode

- **New:** the repository is empty, or holds only a framework's generated skeleton. Plan and build the whole foundation.
- **Audit:** the repository already has features. Run steps 2 and 3 read-only, report, and build only the phases the user approves.

`/setup-repo audit` forces audit mode. State the mode you chose and why in one line.

## 2. Settle the foundation decisions

Some choices are expensive to reverse once features exist. Settle them before writing code, in this order of authority: what the user said, what the profile and sibling repositories already decided, what the repository already shows. Ask the user only for what is still open, in one message with a recommended default for each:

1. What the product is, who uses it, and its stage.
2. Role of this repository: API service, worker, web client, mobile client, library, or several.
3. Language, framework, runtime version, and package manager.
4. Primary data store and migration tool, if any.
5. Money and time: whether the product handles money (and in which currencies), and the business time zone. Settle the representation now; see baseline.md, "Domain primitives."
6. Tracker, code host, base branch, branch and pull request naming.
7. Where it will run: hosting target and container needs. "Not decided yet" is a valid answer; the deploy phase then waits.

Record the answers. They go into the profile in phase 2 and into the plan.

## 3. Build the plan

Walk every item in [baseline.md](references/baseline.md). Mark each one:

- **Present:** already in the repository and working. Cite the file.
- **Missing:** needed now. It goes into its phase.
- **Not yet:** a conditional item with no concrete need. Name the event that would make it needed ("the first background job," "the first payment").
- **Not applicable:** say why in a few words.

Conditional items stay **Not yet** until a decision from step 2 or a known first feature names the need. Durable jobs, an outbox, message brokers, read replicas, caching, feature flags, and multi-tenancy are features of the foundation that a ticket earns; the plan records the trigger instead of building them.

The completion criterion for this step: every baseline item has a mark, and every **Missing** item belongs to exactly one phase.

## 4. Present the plan and wait

Show the plan as a short table: phase, what it adds, the proof that will show it works, and the decisions it depends on. Below it, list the **Not yet** items with their triggers, and anything a person must create outside the repository.

In audit mode, the table is the report; also list what is present but broken (a hook that is not installed, a CI job that never runs, a documented rule the linter does not enforce).

Wait for one approval of the whole plan. The user may drop or reorder phases. Do not start building before approval.

## 5. Build phase by phase

Build the approved phases in baseline.md's order. Each phase depends on the ones before it: the toolchain lints the agent instructions' examples, the configuration phase feeds the API phase, the test foundation proves the database phase.

For each phase:

1. Create the branch, named by the profile's convention, or `setup/<phase-slug>` if there is none.
2. Build only that phase's **Missing** items, in the smallest clean form the stack allows. Prefer the framework's own mechanism and a well-maintained library over hand-written infrastructure.
3. Whenever the phase establishes a convention, write it into `AGENTS.md` in the same change, per [agents-md.md](references/agents-md.md). When a linter, type, or test can enforce the convention, add that check too and point to it from the rule.
4. Run the phase's proof from baseline.md and every quality gate that exists so far. Fix what fails.
5. Update the README's local setup section if the phase changed how someone runs the project.
6. Commit with a message that says what the repository can now do, push, and open the pull request using the repository's template. The description lists the items built, the proof commands with their results, and any manual step a person must take (a secret to set, a branch protection rule to enable).

A phase is complete when its proof passes on a clean checkout: fresh install, the documented setup steps, then the proof commands. When the next phase builds on code that is not merged yet, branch from the previous phase's branch and say so in the pull request.

Stop and ask when a phase needs a decision step 2 did not settle, or when building it properly would add a Not-yet item.

## 6. Write the project profile

In phase 2 (agent instructions), write `.agents/project-profile.md` from [the template](../../templates/project-profile.md) if it is reachable; otherwise use the section list in agents-md.md. Fill it with the decisions from step 2 and the real commands as they exist. Add each quality gate as its phase lands, so the profile never names a command that does not work. If a profile already exists, edit only the sections this run changed.

## 7. Report

End with:

- the mode, and the decisions settled in step 2;
- each phase: its pull request or commit, and its proof results;
- the **Not yet** items and their triggers;
- what a person must still do: secrets to create, branch protection to enable on the aggregate CI check, hosting to provision, the pre-commit hook to install in existing clones;
- the next skill to run: `make-ticket` or `prepare` for the first feature.

Never claim a phase is done, a check passes, or a pull request exists unless you saw it.
