# Ticket template

Use this structure when rewriting an issue. Include only the sections that materially apply; an empty or filler section is worse than an omitted one. Where a section doesn't apply, drop it or write a one-line reason (for example, under "Data changes": "No new table required.").

## Objective

One concise paragraph: exactly what capability exists after this issue ships.

## Repositories

Only when the project has more than one repository. List each touched repository, its role in this issue, and the order its change must merge and deploy in.

## Product flow

The smallest end-to-end flow, in plain English. Use a short state-transition line or tiny example where it helps, for example:

```
DRAFT -> author submits -> IN_REVIEW -> editor requests changes -> author edits flagged section -> author resubmits -> IN_REVIEW
```

## Why this issue exists

Reference the relevant requirement section(s) or preceding issue. State what earlier work left unfinished and what this issue completes.

## Scope

A concrete, product-focused list of behaviors this issue owns. Not an implementation task list.

## Out of scope

Adjacent-looking capabilities that must NOT be built now. This section exists to stop an agent from overbuilding, so be concrete, not generic.

## Existing functionality to reuse

The specific services, validation logic, models, status fields, auth context, data-access patterns, events, and concurrency or idempotency mechanisms that already exist and must be reused. Name the actual files and symbols found during inspection.

## Business rules

Unambiguous rules the current product behavior actually requires, for example:

- The action is only allowed in status X.
- Flagged sections stay editable; everything else stays locked.
- A duplicate request must not create duplicate business effects.
- Successful submission moves X -> Y.
- A reason shown to the user must not expose internal reviewer notes.

Do not add a rule the current behavior doesn't require.

## State changes

Only if the issue involves state transitions. List only the transitions this flow needs:

```
IN_REVIEW -> CHANGES_REQUESTED
CHANGES_REQUESTED -> IN_REVIEW
IN_REVIEW -> APPROVED
IN_REVIEW -> REJECTED
```

Note invalid transitions only where knowing them materially helps. Do not build a general state graph.

## API contract

For each endpoint this issue owns:

- method and route
- authentication and authorization requirement
- request body (fields, types, required or optional)
- relevant headers, if any
- the minimum sufficient response shape; do not add fields the client or existing conventions don't need
- status codes and what triggers each
- business validation performed

When several repositories are touched, say which side owns each contract and which sides consume it.

## Internal commands/events

Only if the current architecture genuinely needs messaging for this feature. Define the smallest concrete contract, never a general event framework.

## Data changes

The minimum data required. For every new model, table, or column, state the current behavior it supports. If existing storage covers it, write:

> No new table required.

## Concurrency and idempotency

Use existing mechanisms. State the minimum retry behavior for this flow. Do not introduce a standalone idempotency mechanism for one endpoint if an existing pattern covers it.

## Authorization and privacy

Who can perform each action, what each kind of user may see, and what must stay internal.

## Observability

Proportionate to the product's stage: useful structured logs, the existing error reporting, existing metrics conventions if established. Don't mandate new observability infrastructure.

## Testing requirements

Focused tests for meaningful behavior: the happy path, the important validation failures, authorization, the relevant state transition, and retry or idempotency where applicable. Not an exhaustive matrix. Follow the testing conventions in the project profile.

## Acceptance criteria

Concrete Given/When/Then criteria. Someone should be able to tell pass or fail without interpreting vague phrases.

## AI implementation guidance

Always include, adapted to the issue. Name the specific things not to do, not just the generic warning:

> Implement only what is required for this issue.
>
> Inspect existing repository patterns before adding new models, tables, abstractions, events, services, or infrastructure.
>
> Prefer the smallest straightforward implementation that satisfies the product flow.
>
> Do not solve future issues.
>
> Do not introduce generic frameworks or future-proofing unless an equivalent abstraction already exists and should naturally be reused.
>
> Keep changes reviewable and localized.
