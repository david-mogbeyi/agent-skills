# Pull request description template

Keep every mandatory section of the repository's own PR template, merged into this structure without duplication. Remove a conditional section only when it is genuinely inapplicable. Replace every prompt with truthful issue-specific content; never leave placeholder text.

## Tracker issue

- **Identifier:** `ABC-123`
- **Title:** Issue title
- **URL:** Direct issue URL
- **Project / milestone:** Names, or `None`
- **Related discussion:** Decision, document, or thread links, or `None`

## Problem / Why

The user or system problem, and why this change exists.

## Solution / Summary

The delivered behavior and its boundaries, briefly.

## Type of change

- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Refactor / tech debt
- [ ] Documentation
- [ ] Other: Explain

Check only what is true.

## Implementation details

Important design choices, affected module boundaries, and alternatives considered but not taken.

## Acceptance-criteria mapping

| Acceptance criterion | Implementation | Evidence |
| --- | --- | --- |
| Exact criterion | Code or behavior | Test, contract, or verification |

Include every criterion exactly once, or split composite criteria clearly.

## API contract

- **Endpoints:** Added or changed routes and methods
- **Authentication / authorization:** Required identity, roles, ownership rules
- **Request/response:** Contract changes
- **Errors:** Stable codes and status behavior
- **Idempotency:** Key and replay semantics, if any
- **Pagination / rate limits:** Behavior
- **API documentation:** Generated artifact and relevant schemas

## Data model and migrations

- **Tables/columns:** Changes
- **Constraints:** Durable invariants
- **Indexes:** Access pattern and reason
- **Migration order:** Deployment sequence
- **Existing data:** Backfill or compatibility handling
- **Rollback:** Supported steps and honest limitations

## Business rules and invariants

State transitions, ownership, money and time rules, idempotency, and database-enforced invariants.

## Security and privacy

Authentication, authorization, tenant isolation, masking, redaction, abuse controls, sensitive-data handling.

## Reliability and concurrency

Transaction boundaries, locks, conditional writes, retries, outbox behavior, deduplication, race protection.

## Observability

New or changed logs, metrics, traces, correlation, health checks, alerts. Write `No observability changes` only with a reason.

## Testing and verification

| Command or check | Result | Coverage/purpose |
| --- | --- | --- |
| Exact executed command | Passed, failed, or unavailable | What it verified |

Only commands actually executed, with truthful results. List manual verification steps where applicable. Don't claim CI passed until the workflow has finished successfully.

## Performance considerations

Query patterns, indexes, query-plan evidence, batching, pagination, memory behavior. Never invent measurements.

## Screenshots / Demo

Screenshots, recordings, or redacted logs when they help; otherwise say why not applicable.

## Deployment and rollout

- **Configuration/environment:** Required changes, or `None`
- **Migration:** Order relative to the application rollout
- **Compatibility:** Backward-compatible sequence, including consumers that can't update at once
- **Workers/schedulers:** Required coordination and deploy order
- **Feature flags:** State and rollout
- **Post-deploy verification:** Concrete checks

Don't invent a deployment process the repository doesn't have.

## Rollback

Safe application and migration rollback steps, including irreversible data limitations.

## Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Material residual risk | Implemented or operational mitigation |

## Assumptions and decisions

- Every material assumption and non-obvious decision.

## Out of scope

- Relevant exclusions and deferred work, especially adjacent or later issues.

## Reviewer focus

- The highest-risk files, invariants, migrations, transaction boundaries, and contract decisions.

## Checklist

- [ ] Follows repository instructions and style
- [ ] Every acceptance criterion is implemented and mapped to evidence
- [ ] Request and response schemas are explicit
- [ ] API documentation is updated and regenerated when applicable
- [ ] Migration and rollback behavior verified when applicable
- [ ] Authorization and tenant isolation tested when applicable
- [ ] Concurrency and idempotency tested when applicable
- [ ] Money and time boundaries tested when applicable
- [ ] Logs contain no secrets or unnecessary personal data
- [ ] Relevant unit, integration, and end-to-end tests pass
- [ ] Build, lint, type-check, and `git diff --check` pass
- [ ] Review passes A and B complete
- [ ] No unrelated or later-issue work included
- [ ] No new warnings, secrets, debug artifacts, or broad suppressions

Check only what was actually verified; explain every applicable unchecked item.
