# Multi-repository work

Read this when an issue touches more than one repository. Everything in the main skill still applies inside each repository; this file adds only what changes when the unit of work crosses a repository boundary.

## Rules

- One PR per touched repository. Never fold two repositories into one PR, and never open two PRs in one repository for the same issue.
- Use the same branch name in every touched repository, so reviewers can connect the set at a glance.
- Never invent one repository's conventions from another's. Read each one's own `AGENTS.md`, `CLAUDE.md`, and code, and extend what it actually does.
- Never let a consumer's contract type or mock silently diverge from the contract it mirrors. Fix a mismatch, or document it as intentional drift.
- Never duplicate business logic across repositories. A frontend renders what the backend computed (eligibility, state, permissions, money, timers); it never re-derives the decision from a status value, and it never gets ahead of the backend by inventing a contract the backend doesn't expose yet.
- Respect the implementation order: finish and verify the contract owner (including regenerating its API artifact) before finalizing a consumer's mirror.
- A shared contract may have consumers that cannot update at once (installed mobile apps, external integrations). Add fields; do not rename, remove, or retype one unless the issue handles those consumers.
- Working directory: in agent shells, a `cd` does not reliably carry across calls, and never across parallel calls in one message. Start every shell command that touches a repository with its own explicit `cd <repository path> && ...`.
- A repository can reach its PR before its siblings; don't hold a ready PR back unless the plan made it depend on another's code.

## Extra review passes

Run once, across the whole unit of work, after each repository's own Pass A and Pass B:

- **Contract parity:** for every contract shared between touched repositories, compare the consumer's type with the owner's current definition (or its regenerated API document), field for field and enum value for enum value, by reading both, not from memory.
- **Old-consumer compatibility:** when a shared contract changed, confirm consumers that can't be updated at once still work.
- **Terminology:** confirm product terms stayed consistent with the authoritative documents across every repository. Fix silent renames; document genuine mismatches instead of resolving them yourself.
- **No duplicated state machine:** confirm no consumer reimplements a decision the owner computes.

## PR description additions

Insert these two sections immediately after the "Tracker issue" section of every PR in the set, filled identically apart from which row is "this PR". When a sibling PR's status changes, update this section in every PR.

### Companion pull requests

State near the top: **this PR is part of an N-repository unit of work for `ABC-123`; it does not stand alone.**

| Repository | Role | PR | Status |
| --- | --- | --- | --- |
| `api` | contract owner | this PR | Ready for review |
| `web` | consumer | `#N` | Ready for review / Draft / Not yet opened |

List every touched repository. A PR opened first won't know its siblings' numbers yet; come back and fill them in after the last one opens.

### Contract parity

Only when the PRs share a contract.

- **Contract owner:** exact file and symbol.
- **Mirrored in:** exact file and symbol in each consumer.
- **Verified identical:** how parity was actually checked (for example "regenerated the API document and compared the consumer type against it").
- **Known, documented drift:** any intentional difference, stated explicitly.

## Completion and tracker updates

- Report per repository: role, branch, commits, PR state, verification, skipped checks.
- Post one consolidated tracker comment covering every repository.
- Move the issue to review only when every touched repository's PR is ready. For a partial delivery, leave it in progress and say exactly what is outstanding.
