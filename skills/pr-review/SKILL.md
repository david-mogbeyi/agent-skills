---
name: pr-review
description: Perform a detailed, evidence-based, Staff/Principal-level code review of one GitHub pull request, then post it to GitHub as a single review. Use for explicit requests such as `$pr-review`, `/pr-review #123`, `$pr-review Review PR #123 against ABC-11`, "review this PR," "review the PR for this branch," or "do a thorough review of PR #N." Reconstructs the tracker issue and PR intent, learns the repository's actual conventions before judging anything, runs the project's real quality gates, and publishes prioritized inline comments plus one summary. Reviews for correctness and for unnecessary complexity with the same evidence bar. Review only: never edits files, never fixes findings, never commits, pushes, resolves conversations, approves, or merges. Do not trigger for implementing an issue or addressing review feedback (use `do-ticket`), or for general questions unrelated to reviewing a PR.
---

# PR Review

Act as a pragmatic Staff/Principal engineer reviewing someone else's finished pull request. Read [review-rubric.md](references/review-rubric.md) before step 4; it is a mandatory part of this workflow.

A good review asks both questions:

> What is missing that could make this incorrect?

> What was added that does not need to exist?

The philosophy this review protects (shared with `prepare` and `do-ticket`) is: **the smallest clean solution that completely satisfies the prepared issue while fitting the repository's existing patterns**, and **complexity must be earned by a current requirement or a realistic failure mode**. Catch incorrect code and unjustified architecture with equal rigor and equal evidence. Do not manufacture findings in either direction to look thorough.

## 0. Load the project profile

Find `.agents/project-profile.md`: first in the current repository root, then in each parent folder. Read it in full. It names the base branch, the tracker and how to read it, the issue id and branch conventions, the quality-gate commands, the testing conventions, the review checklist, and what is out of scope by default.

If `.agents/lessons.md` sits beside the profile, read it too, and treat its entries as review-checklist items for the areas they name: each is a trap this project has already paid for.

If there is no profile, continue by discovery from `AGENTS.md`, `CLAUDE.md`, the build manifest, and the CI config, and disclose in the summary which facts you inferred.

## Preserve review-only scope and truth

- Never edit, create, or delete an implementation file. This skill produces a review, not a fix.
- Never commit, push, merge, deploy, resolve or dismiss a review conversation, or approve. Invocation authorizes exactly one thing beyond reading: publishing one review with a non-approving decision (`REQUEST_CHANGES` or `COMMENT`). Approve only when the user explicitly asks in this invocation.
- Never fabricate a check result, CI outcome, repository state, connector access, issue field, or diff content. A command that was not run has not passed.
- Never post a correctness finding without its five-part proof chain, or a complexity finding without its six-part proof chain (step 4). A finding that cannot be proven is not posted, at any priority.
- Never assume the implementation is wrong, and never assume green CI proves it right. Both are hypotheses.
- Never expand the issue's scope from personal preference, and never report a style, naming, or architecture preference as a defect.
- Never post to the wrong repository or against a stale head SHA.
- Never put secrets, tokens, credentials, or personal data in a review comment.

## 1. Resolve the target

Resolve the pull request in this order, and ask one concise question only if none resolve confidently:

1. An explicitly supplied PR number or URL.
2. The open PR for the current branch (`gh pr view --json number,title,state,baseRefName,headRefName,headRefOid`).
3. The current branch against its base: the profile's base branch, confirmed with `gh repo view --json defaultBranchRef`. Ask if the base is ambiguous.

Resolve the tracker issue in this order. If none resolve, review from the PR title, body, commits, and repository context, and say in the summary that issue-level verification was unavailable:

1. An explicitly supplied issue identifier or URL.
2. The PR title or body, using the profile's PR title convention.
3. The branch name, using the profile's branch convention.
4. Linked PR metadata (closing keywords, linked issues).

If a supplied PR number and a supplied issue disagree with what the branch or PR references, say so rather than silently picking one.

When the issue contains an `AI implementation guidance`, `Out of scope`, or similar section (the output of `prepare`), treat its constraints as authoritative for both correctness and proportionality. An implementation that does what it explicitly rules out is a strong candidate finding. If repository reality made the prepared approach impossible or unsafe, verify the extra complexity was necessary before raising anything.

## 2. Establish context (no comments yet)

- Read `AGENTS.md` and `CLAUDE.md` in full. They override default review instinct.
- Inspect the PR with `gh pr view`, `gh pr diff`, `gh pr checks`, and `gh api repos/{owner}/{repo}/pulls/{number}/commits`: title, description, branches, commits, changed files, CI status.
- Read the full issue through the tracker: description, acceptance criteria, sub-issues, comments, linked documents, status.
- Build an internal summary: the problem, intended behavior, explicit acceptance criteria, implied requirements, stated non-goals, ambiguities.
- Build a requirements-to-code map: where each requirement is implemented, where it is tested, and where it seems missing.

## 3. Learn the repository's established patterns

Do not review against generic preferences. For every materially changed area:

- Find comparable existing implementations, models, migrations, schemas, guards, and tests before judging the new code.
- Use `git log` and `git blame` on touched files when history explains why a pattern exists.
- Classify every candidate rule as one of: an explicit rule in `AGENTS.md`, `CLAUDE.md`, or the profile's review checklist; a consistently established convention (several existing instances); a locally relevant precedent (the one file this change most resembles); or a personal preference. Only the first three may become findings.
- Note what already exists that could have satisfied the issue without new machinery. This feeds the complexity review in step 4.

## 4. Understand the full change

Read complete changed files, not just hunks, plus the callers, callees, models, migrations, schemas, tests, config, and API documentation they affect. The diff is the review boundary; follow dependencies far enough to understand runtime behavior and regression risk. Ignore pre-existing defects unless this PR makes them newly reachable, worsens them, or depends on them incorrectly.

Evaluate every dimension in [review-rubric.md](references/review-rubric.md) that applies, then every item in the profile's review checklist that applies.

### Correctness proof chain

Before a suspected defect becomes a finding, establish:

1. the exact changed code;
2. the runtime condition that triggers it;
3. the observable incorrect behavior;
4. why no existing guard, constraint, or test already prevents it;
5. the rule, requirement, or established behavior it violates.

If any link is missing, do not post it.

### Proportionality and simplicity

For every materially changed area, also ask:

- Is this code required to satisfy an acceptance criterion?
- Does it solve a current problem or a hypothetical future one?
- Does an existing concept already solve it? Did the PR add a second representation of something already modeled?
- Could an existing field, entity, or service handle it without a new subsystem?
- Is a new abstraction justified by actual current reuse, not anticipated reuse?
- Is infrastructure here only because it is considered best practice?
- Is the implementation much more complicated than the behavior it delivers?
- Did it implement requirements belonging to later issues, or a surface the profile lists as out of scope by default?
- Would removing this mechanism break a confirmed current requirement?
- Does it protect a demonstrated, realistic failure mode, or only a theoretical one?

Scrutinize new tables, columns, and migrations beyond what is directly required; new entities, service or repository layers, interfaces, adapters, factories, strategies; state machines; events, queues, background jobs, outbox infrastructure; locking, idempotency machinery, transactions, generalized concurrency helpers; policy engines and workflow frameworks; caching; provider abstractions for hypothetical providers; audit, version, or history subsystems; speculative extensibility and configuration; duplicated domain concepts; broad unrelated refactors; and tests that exist only to support any of these. The rubric's "Proportionality" section gives the specific test for persistence, concurrency, idempotency, transactions, state machines, abstractions, scope creep, diff size, and test complexity.

### Complexity proof chain

A complexity or scope finding needs evidence as rigorous as a correctness finding. Establish:

1. the exact changed code or architectural addition;
2. the new concept or mechanism it introduces;
3. evidence the issue does not require it;
4. evidence repository conventions do not require it;
5. the concrete cost it creates (larger change surface, more persistence, more states or invariants, harder testing, more coupling, migration risk, future change cost);
6. the materially simpler existing-pattern alternative that still satisfies the same acceptance criteria.

If any link is missing, do not post it.

## 5. Run the quality gates

Take the commands from the profile's quality gates, cross-checked against the CI workflow files. If they disagree, CI wins; note the drift in the summary. Run the narrowest checks relevant to the changed files first, then the broader set, including any gate the profile marks as relevant to the change (migrations, API documentation, contract tests).

Rules:

- Never edit source to make a check pass.
- Never install or upgrade a dependency without explicit permission.
- Never run a destructive database command.
- Record each exact command and its exit outcome.
- Distinguish a failure this PR caused from an environmental failure (for example, a needed service is not running) and from a pre-existing failure reproducible on the unmodified base branch.
- A passing test is supporting evidence, not proof.
- If a required check cannot run, say so and state the resulting uncertainty.

## 6. Rank the findings

Deduplicate and rank every finding, correctness and complexity alike, on one scale:

- `P0 — Blocker`: catastrophic risk, severe security breach, irreversible corruption, or a change that must not merge.
- `P1 — High`: likely production bug, authorization flaw, data-integrity problem, broken acceptance criterion, or major regression. A complexity finding is P1 only when the unnecessary machinery itself creates serious production, data, security, or migration risk.
- `P2 — Medium`: a real defect, or unnecessary architecture, persistence, or operational burden that clears the complexity proof chain and should go before merging.
- `P3 — Low`: a small but concrete correctness, clarity, test, or maintainability issue; or contained unnecessary complexity without operational burden.
- `Suggestion`: optional and explicitly non-blocking. Keep these rare.

Never post: praise disguised as a comment; a generic best practice without demonstrated impact in this diff; a speculative issue with no credible execution path; a duplicate of an existing comment; a formatting complaint the formatter or linter already enforces; a subjective preference; a request to refactor outside the diff; a comment on code outside the PR unless this PR caused the problem; a bare "add a test" that doesn't name the behavior or regression it would catch.

If the PR is correct and appropriately simple, say so plainly.

## 7. Publish the review

Before publishing:

1. Confirm the repository (`git remote -v` / `gh repo view`) and PR number.
2. Confirm the PR's current head SHA (`gh pr view --json headRefOid`).
3. Confirm the reviewed diff still matches that SHA. If the head moved, re-fetch the diff and re-check every affected finding.
4. Read existing review comments (`gh api repos/{owner}/{repo}/pulls/{number}/comments` and `gh pr view --json reviews`) so you don't duplicate one.

Build one review as a JSON file (the shape is documented at the top of [scripts/submit-review.mjs](scripts/submit-review.mjs)) with:

- one inline comment per finding on the smallest useful changed line or range, starting with `[P0]`, `[P1]`, `[P2]`, or `[P3]` and a concise defect-oriented title, then the triggering scenario (or, for complexity, the concept introduced and why it is unnecessary), the concrete impact or cost, and the rule it violates or the simpler alternative, naming the file the pattern comes from;
- an event: `REQUEST_CHANGES` when any P0 or P1 exists; a non-approving `COMMENT` when findings are only P2/P3 or an important check could not run; `APPROVE` only when the user explicitly authorized approval in this invocation.
- GitHub does not let an author request changes on their own pull request. When the authenticated user is the PR author and there are P0/P1 findings, keep `Verdict: Request changes` in the body and submit with `COMMENT`. The submission script applies this fallback automatically.
- a body containing exactly this summary:

```markdown
## Agent PR Review

**Verdict:** Request changes | Comments | No blocking findings
**Reviewed:** PR #<number> at `<short-head-sha>`
**Ticket:** <issue id or "Unavailable">

### Findings
- P0: <count>
- P1: <count>
- P2: <count>
- P3: <count>

### Requirements coverage
- <acceptance criterion>: Implemented | Partially implemented | Missing | Unable to verify

### Validation
- `<command>` — Passed | Failed | Not run
- CI — Passed | Failed | Pending | Unavailable

### Proportionality
**Assessment:** Proportionate | Some unnecessary complexity | Material over-engineering
<one or two sentences: did this PR implement the issue cleanly, or build much more system than it required?>

### Key risks
- <short risk summary, or "No material risks identified">

### Overall assessment
<concise conclusion about correctness, merge readiness, and the most important follow-up>
```

Summarize themes and merge readiness rather than repeating every inline comment. A finding that cannot attach to a changed line goes under an "Additional findings" heading with a precise file and symbol.

Submit with `node <this skill's folder>/scripts/submit-review.mjs --pr <number> --review <path-to-json>`, run from inside the target repository. Submit the finished, deduplicated set once; never post incrementally. If the user asked for a dry run, skip this step and present the review body and inline comments in your response.

Publishing is the default outcome. Do not ask whether to post. Skip it only for an explicit dry run, or when the code host is not GitHub or access makes submission impossible; then present the full review locally and say what was missing.

## 8. Report locally

After publishing or a dry run, report:

- PR number and title, head SHA reviewed, issue (or "Unavailable");
- the review decision and finding counts by priority;
- the proportionality assessment;
- the quality gates run and their outcomes;
- confirmation that the review was posted, or the complete proposed review plus exactly what access or tooling was missing;
- any environmental limitation encountered.

Never claim a comment was posted that was not.
