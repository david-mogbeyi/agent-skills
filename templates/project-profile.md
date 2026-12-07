# Project profile

<!--
Copy this file to `.agents/project-profile.md` in your repository, or in the
parent folder that holds several sibling repositories, and fill it in.

Every skill in this collection reads this file before doing anything else. The
skills hold the process; this file holds the facts about your project. Keep it
short and factual: the skills already know how to prepare, check, build and
review a ticket, they only need to know where things are and which commands
prove the work.

Delete the guidance comments once a section is filled in. Delete a section
that does not apply rather than leaving it empty.

Lessons learned on finished work live next to this file, in
`.agents/lessons.md`. The retro skill writes it and every other skill reads
it. You do not need to create it by hand.
-->

## Product

<!-- One paragraph: what the product is, who uses it, and its stage. -->

- **Stage:** MVP <!-- MVP | growth | mature. Skills apply the "smallest clean solution" bar most strictly at MVP. -->
- **Users and roles:** <!-- e.g. buyer, seller, admin. Name the roles the authorization checks should know about. -->

## Repositories

<!--
One row per repository. A single-repo project has one row. Paths are relative
to this file. The base branch is the branch pull requests target.
-->

| Name | Path | Role | Base branch |
|---|---|---|---|
| api | `.` | HTTP API and background workers | `main` |

<!--
For several repositories, also state the order changes must merge and deploy
in when a contract changes, for example: "api first, then web, then mobile".
-->

## Tracker

<!--
Say which issue tracker you use and how the agent reaches it. Write the
concrete tool or command for each operation, so the skills never guess.
Examples for common trackers are at the bottom of this file.
-->

- **Kind:** <!-- linear | github-issues | jira | none -->
- **Issue id pattern:** `ABC-123`
- **Read an issue (with comments, relations, attachments):** <!-- tool or command -->
- **Update an issue description:** <!-- tool or command -->
- **Comment on an issue:** <!-- tool or command -->
- **Search issues:** <!-- tool or command; make-ticket uses it to find duplicates -->
- **Create an issue:** <!-- tool or command -->
- **Link two issues (related, blocks, duplicate):** <!-- tool or command -->

### Defaults for a new issue

<!--
What make-ticket sets on every issue it creates. Leave a line out to leave
the field unset. Priority, estimate and assignee are never set by default.
-->

- **Team:** <!-- e.g. ENG -->
- **Project:** <!-- optional -->
- **Initial status:** <!-- e.g. Backlog, Triage -->
- **Labels:** <!-- e.g. bug for bugs, feature for features -->

## Branches, commits and pull requests

- **Branch name:** `<issue-id>-<short-kebab-description>`
- **Pull request title:** `[<issue-id>] <Concise title>`
- **Code host:** GitHub <!-- the pr-review skill posts reviews through the `gh` CLI -->
- **Never:** <!-- e.g. force-push, push to the base branch, merge your own PR -->

## Quality gates

<!--
The exact commands that prove a change, per repository, in the order to run
them. Mark any that need a running service (database, emulator) and how to
start it. Skills cross-check these against CI config, and CI wins on conflict.
-->

### api

| Gate | Command | Needs |
|---|---|---|
| Format | `npm run format:check` | |
| Types | `npm run typecheck` | |
| Lint | `npm run lint` | |
| Unit tests | `npm test` | |
| Integration tests | `npm run test:integration` | Postgres on `TEST_DATABASE_URL` |
| Build | `npm run build` | |

## Worktrees

<!--
Optional. The command that creates an isolated worktree for an issue, and the
one that removes it, if the project has its own tool (for example one that
also gives the worktree its own database and ports). Without this section the
skills use `git worktree add` and `git worktree remove`.
-->

- **Create:** <!-- e.g. `scripts/wt new <issue-id> <repo> --branch <branch>` -->
- **Remove:** <!-- e.g. `scripts/wt done <issue-id>` -->

## Testing conventions

<!--
How tests are named, where they live, which level is preferred, and any
assertion rules reviewers enforce. For example: "prefer integration tests
against a real database over unit tests with mocks".
-->

## Authoritative documents

<!--
Specs the skills must read when a ticket touches their area. Say when each one
applies. Leave out anything private you would not want an agent to open.
-->

| Document | Location | Read when |
|---|---|---|
| Product requirements | <!-- link or path --> | the ticket changes user-facing behaviour |

## Review checklist

<!--
Project-specific rules the pr-review skill checks on top of its general
rubric: framework conventions, money and time handling, data access rules,
logging rules, migration rules. Write each as a checkable question and point
to where the rule is written down (AGENTS.md section, file, or example).
-->

- Money is stored as a decimal type and never handled as a float. (`docs/money.md`)

## Out of scope by default

<!--
Product surfaces that tickets must not build unless the ticket explicitly
asks for them. This stops an agent from building ahead of the roadmap.
-->

## Careful areas

<!--
Areas where do-ticket-fast must hand over to the full do-ticket flow, on top
of its built-in list (new tables, data backfills, money and payments, auth
and permissions, contracts installed clients rely on). Name the repository,
directory, or domain, and why.
-->

- <!-- e.g. `mobile/`: store builds are live and cannot be rolled back quickly -->

## Issue ordering

<!--
Optional. A rule that orders issues beyond the tracker's blocking relations,
for example "a three-digit title prefix is the implementation order; the
previous number must be merged first". Delete if blocking relations suffice.
-->

## Safety constraints

<!--
Binding rules for every skill run. Typical entries: environments tests must
never target, third-party quotas a run could exhaust, test accounts and codes
to use, "no real email or SMS from tests", processes or services not to touch,
settings that need a human go-ahead.
-->

- Never run tests against a shared environment; use a disposable local one.
- No real email, SMS, or push to a real person from any test or proof.

## After a pull request opens

<!--
Optional. Steps do-ticket runs after its pull requests open, for example
updating a launch checklist document. Delete if there are none.
-->

---

## Tracker examples

**Linear (MCP connector)**
- Read: `get_issue` for the issue, `list_comments` for its discussion.
- Update description: `save_issue` with the issue id and new `description`.
- Comment: `save_comment`.
- Search: `list_issues` with `query` (include closed issues).
- Create: `save_issue` with `team`, `title`, `description` (no `id`).
- Link: `save_issue` with `relatedTo`, `blocks`, `blockedBy`, or `duplicateOf`.

**GitHub Issues (`gh` CLI)**
- Read: `gh issue view <number> --comments --json title,body,labels,comments`
- Update description: `gh issue edit <number> --body-file <file>`
- Comment: `gh issue comment <number> --body-file <file>`
- Search: `gh issue list --state all --search "<terms>" --json number,title,state`
- Create: `gh issue create --title "<title>" --body-file <file> --label <label>`
- Link: mention the other issue in the body (`Related to #12`); GitHub has no typed relations.

**Jira (CLI or MCP connector)**
- Read: the connector's get-issue tool, or `jira issue view <KEY> --comments 50`
- Update description: the connector's edit tool, or `jira issue edit <KEY> --body "$(cat <file>)"`
- Comment: `jira issue comment add <KEY> "$(cat <file>)"`
- Search: the connector's search tool, or `jira issue list -q "text ~ '<terms>'"`
- Create: the connector's create tool, or `jira issue create -t<Type> -s"<title>" -b"$(cat <file>)"`
- Link: the connector's link tool, or `jira issue link <KEY> <OTHER> "Relates"`
