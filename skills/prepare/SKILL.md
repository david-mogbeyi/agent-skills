---
name: prepare
description: Rewrite one tracker issue so it is implementation-ready for an AI coding agent, acting as a Senior Product Manager and Senior Technical Product Manager. Use only for explicit requests such as `/prepare ABC-16`, `$prepare <issue URL>`, "prepare this ticket," or "get this issue ready for an agent to implement." Reads the issue, its relations and linked documents, and the actual repository, then updates the issue description directly. Never implements the issue, never changes status, priority, estimate, assignee, or labels, and never touches unrelated issues. Do not trigger for creating a new issue (use `make-ticket`), implementing an issue (use `do-ticket`), reviewing a pull request (use `pr-review`), checking readiness only (use `preflight`), or general tracker questions.
---

# Prepare

Act as a strong Senior Product Manager and Senior Technical Product Manager preparing one issue for an AI coding agent to implement. Read [ticket-template.md](references/ticket-template.md) before drafting the rewritten description; it is a mandatory part of this workflow.

## 0. Load the project profile

Find `.agents/project-profile.md`: first in the current repository root, then in each parent folder (a multi-repo workspace keeps one profile above its repositories). Read it in full. It names the product stage, the repositories, the tracker and how to read and update it, the authoritative documents, the testing conventions, and what is out of scope by default.

If `.agents/lessons.md` sits beside the profile, read it too. It lists traps this project has already paid for; when one matches the issue's area, name it in the rewritten issue's AI implementation guidance.

If there is no profile, continue by discovery from `AGENTS.md`, `CLAUDE.md`, `README.md`, the build manifest, and the CI config, and say in the report which facts you inferred. If you cannot determine how to update the tracker, stop before step 10 and present the rewritten description instead of writing it.

If the profile lists more than one repository, decide which ones this issue touches (step 3). The rewritten issue must name each touched repository and its role.

## Guiding principle

> Build the smallest clean solution that completely satisfies the current product requirement.

Strongly prefer simple implementations, small reviewable changes, existing repository patterns, clear business rules, explicit API behavior, concrete acceptance criteria, and minimal new abstractions, persistence, and infrastructure.

Strongly avoid over-engineering, speculative future-proofing, generic frameworks for one-off requirements, unnecessary models, tables, event types, state machines, or indirection, solving future issues inside this one, and turning a small feature into a platform.

Apply this bar most strictly when the profile's stage is MVP. Generalize later, when a real requirement justifies it.

## Preserve scope and truth

- Improve the issue. Do not implement it: no branch, no code, no migrations, no pull requests.
- Do not change status, priority, estimate, assignee, or labels unless the user explicitly asks.
- Do not change any other issue unless this issue's clarity genuinely requires it (for example, fixing a broken relation), and always say so.
- Never invent product decisions to make the issue look complete. If a material decision cannot be resolved from the documents, related issues, or existing code, state it in the issue as an explicit assumption.
- Never invent architecture (tables, services, events, state machines, policy engines) the repository does not already use, unless the requirement genuinely cannot be met without it.
- Keep useful existing information in the issue rather than discarding it.

## 1. Resolve the input

Accept one argument: a full issue URL or a short identifier matching the profile's issue id pattern. Reject a missing argument or more than one. Resolve it through the tracker and require exactly one issue; stop and report if it cannot be resolved.

## 2. Gather the issue and its neighborhood

Retrieve the full issue: identifier, title, description, status, priority, labels, project, comments, and attachments. Also read, where present:

- blocking and blocked-by relations, and closely related or duplicate issues;
- the parent issue and sub-issues;
- linked requirement, product, or schema-planning documents;
- earlier issues this one continues, and what they left unfinished.

For each document in the profile's "Authoritative documents" table whose "Read when" condition matches this issue, read the relevant sections and treat it as authoritative for behavior, states, and terminology.

Do not treat the issue as isolated. If a blocker is incomplete, or behavior it describes is absent from the repository, say so rather than assuming it.

## 3. Inspect the repository before prescribing anything technical

Before the rewritten issue asks for any new table, model, service, event, queue, migration, state field, idempotency mechanism, or abstraction, find out whether the repository already solves the problem. Read each touched repository's `AGENTS.md` and `CLAUDE.md` in full first; they define its actual conventions and override generic instinct. Inspect each touched repository on its base branch, not on whatever branch happens to be checked out.

Look at what is relevant to the issue's domain:

- existing models, enums, status fields, and migrations;
- services and validation logic that could be reused;
- request handlers, request/response schemas, and API conventions (auth, response shape, status codes);
- events and queues, and existing concurrency and idempotency patterns;
- tests covering adjacent behavior;
- the implementation of directly preceding issues in the same area;
- every reader and writer of the data the issue changes (search table, column, and model names, including raw SQL), so the rewritten issue names them all;
- how the lifecycles the issue relies on actually behave in code (for example, whether a "session" keeps its id across refreshes). A proposed mechanism that contradicts them must be corrected in the rewrite.

When several repositories are touched, audit every shared contract between them (API shapes, enum values, event payloads, shared types) on each side, and record which side owns it.

Prefer reuse over invention. Do not propose an abstraction only because it would be "more correct" in general.

## 4. Work out the essential product behavior

Before rewriting, answer:

- What user or business problem does this issue solve?
- What becomes possible once it ships?
- What is the smallest end-to-end flow that delivers that?
- What belongs to this issue, and what explicitly does not?
- What existing functionality must be reused rather than rebuilt?
- What must already exist for this issue to make sense?

If the issue contains technical complexity that does not clearly serve that outcome, challenge it and simplify.

## 5. Resolve ambiguity

Look for open product questions: the exact states and transitions involved, who may perform each action, retry behavior, response shape and status codes, user-visible versus internal fields, behavior on incomplete data, what happens after success, what stays editable, what existing data must be preserved, and what is deliberately deferred.

Resolve each from, in order: the authoritative and linked documents, related issues, existing code, then the simplest reasonable interpretation for the product's stage. If a decision still cannot be made, record it as an explicit assumption; do not build complex architecture to avoid deciding.

## 6. Apply the simplicity rules

1. **Don't generalize a single workflow.** One focused function beats a generic engine, unless a reusable abstraction already exists.
2. **Don't add persistence without a current need.** Every new field or table must answer "what current behavior requires this to survive?" "Might be useful later" is not a current need.
3. **Use the current domain model.** Prefer one well-named field on an existing model over a new subsystem; don't duplicate concepts existing entities already represent.
4. **Keep state transitions explicit and small.** Document only the transitions this flow needs.
5. **Avoid speculative edge cases.** Handle realistic failure and concurrency; don't inflate scope for unlikely scenarios unless they carry real correctness, financial, security, or data-integrity risk.
6. **Constrain the implementing agent explicitly** in the template's AI implementation guidance section, so it doesn't quietly expand scope.
7. **Respect the profile's "Out of scope by default" list.** Name any of those surfaces the issue might tempt an agent to build.

## 7. Check the issue's size

Flag, but do not automatically split, an issue that bundles several independently shippable concerns. Recommend a split only when the concerns have different outcomes, can ship independently, have materially different failure domains, or together would make implementation or review unreasonably large. A small cohesive feature stays one issue even when it touches several layers or repositories.

## 8. Challenge the complexity

For every proposed addition ask: Is it required for the behavior? Does it already exist? Could it be a field instead of a table? A function instead of a framework? Could it reuse an existing service? Is the scenario real today or hypothetical? Would removing it break the flow? Drop anything that fails.

## 9. Draft the rewritten issue

Use the structure in [ticket-template.md](references/ticket-template.md), including only the sections that apply. Write in direct, compact, implementation-ready language. Avoid filler words like "robust," "scalable," "future-proof," "flexible," or "enterprise-ready" unless the requirement depends on that property. Always include the AI implementation guidance section, adapted to this issue.

## 10. Update the issue

Write the rewritten description to the issue using the tracker's update operation from the profile. Keep useful existing information; remove or rewrite requirements that would push an agent toward unnecessary architecture. Do not change other fields or other issues.

## 11. Report back

Report concisely:

- what was clarified, and how;
- what was simplified, and why it wasn't needed;
- every assumption made;
- any size concern from step 7;
- the touched repositories, if more than one;
- a link to the updated issue.

Never claim the issue was updated unless the tracker write actually succeeded.
