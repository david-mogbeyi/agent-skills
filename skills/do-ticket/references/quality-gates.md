# Quality gates

Apply only the gates relevant to the change, but decide relevance explicitly. Prefer integration and end-to-end evidence over mocked units when the repository supports it. The exact commands come from the project profile and CI; this file says what they must prove.

Two kinds of section:

- **Always apply** when the change touches the surface: repository baseline, API correctness, database and migration safety, money, time, security and privacy, testing and verification, frontend boundaries.
- **Conditional** ("if this applies, do it correctly", never "add this"): transactions, concurrency, idempotency, jobs, events and providers, observability.

## Repository baseline

- Read `AGENTS.md`, `CLAUDE.md`, and any closer-scoped instruction file before editing.
- Use the language's strictest practical typing; add no new untyped escape hatches.
- Preserve the framework's module boundaries and the repository's file layout.
- Declare explicit request and response schemas for every endpoint you add or change.
- Regenerate committed generated artifacts (API documents, clients, schema snapshots) after contract changes, using the repository's command.
- Name and place tests by the profile's testing conventions.

## API correctness

- Validate every untrusted boundary with an explicit schema.
- Enforce authentication, role authorization, and resource ownership from trusted server context.
- Preserve response envelopes, pagination, compatibility, and stable error codes.
- Document endpoints, auth, examples, response variants, errors, pagination, and rate limits in the repository's API documentation.
- Keep internal and sensitive fields out of responses.
- Test success, invalid input, unauthenticated access, wrong role, cross-tenant access, missing resources, conflicts, and documented error bodies.

## Database and migration safety

- Use explicit ordered migrations; never automatic schema synchronization in shared environments.
- Keep models, types, defaults, nullability, constraints, and indexes aligned with the database.
- Make migrations safe for existing rows and realistic table sizes; assess lock duration and phase or backfill when needed.
- Add constraints and indexes from invariant and query evidence.
- Verify forward migration from the current schema (and from empty when relevant), and rollback where supported. State plainly when rollback loses data or is impossible.
- Test that valid data is accepted and invalid data is rejected by the database.
- A finite set of values in a column the repository models as a database enum must be validated before it reaches a query; an unvalidated free-text filter against an enum column is a server error, not an empty result.
- A new column also goes into any hand-maintained field allowlist (serializers, query attribute lists, response mappers).

## Transactions (conditional)

Use one when partial completion of a multi-record change would leave invalid state, not merely because several rows are touched. When needed:

- Put the atomic business effect in one explicit transaction and pass it through every participating query.
- Keep boundaries narrow; no network calls inside.
- Back the invariant with a database constraint where practical.
- Use a deterministic lock order when locking several records.
- Test rollback after failure at meaningful intermediate points.

## Concurrency (conditional)

Only where two realistic simultaneous operations could break a concrete invariant. When a real race exists:

- Identify the shared mutable record and the competing transition.
- Use the simplest sufficient mechanism: a conditional update or unique constraint before a row lock, a row lock before distributed or serializable machinery.
- Test with genuinely independent connections and prove only one effect occurs.
- Return stable, actionable conflict errors.

## Idempotency (conditional)

Only where retry or duplicate delivery is part of the boundary. Reuse an existing mechanism if there is one; otherwise define the key's scope, storage, request fingerprint, replay behavior, and expiry; reject reuse of a key with a different payload; test concurrent duplicates, sequential retries, and crash recovery; make sure a replayed result cannot hide a later authoritative state change.

When the same error can arise from failures with different retry semantics (for example "the provider never received it" versus "the provider received it and failed"), say in the error which one it is and whether a retry needs a new idempotency key.

## Money

- Store money as a decimal type or integer minor units; never native floating point.
- Use decimal strings or a decimal library at boundaries and in arithmetic.
- Define rounding explicitly at conversion boundaries.
- Test zero, minimum, maximum, negative rejection, overflow, and rounding.
- Keep financial snapshots immutable and ledgers append-only where applicable.
- Prevent duplicate charges, refunds, earnings, and payouts with durable controls.

## Time

- Persist UTC. Use an injectable clock for authoritative behavior.
- Apply the business timezone only at explicit boundaries (deadlines, day transitions).
- Never trust a client clock for deadlines or state changes.
- Test just before, at, and just after deadlines, and across day, month, and year transitions.

## Jobs, events, and providers (conditional)

Reach for durable jobs, outbox or inbox patterns, or new event contracts only when the issue's delivery-reliability requirement needs them. When they are part of the issue:

- Propagate correlation and idempotency identifiers per repository convention.
- Keep payloads minimal and free of secrets.
- Test success, retryable failure, non-retryable failure, and duplicates for the delivery mechanism in use.
- Never depend on live third parties in automated tests.
- A consumer that rejects unknown message types must be deployed before the producer emits a new type. Say the deploy order in the PR.

Follow the repository's adapter pattern for a provider it already abstracts; don't add a provider abstraction for one it doesn't.

## Security and privacy

- Test unauthenticated, wrong-role, cross-tenant, blocked-account, abuse, and malformed-input cases.
- Enforce least privilege and server-derived tenancy.
- Mask or omit sensitive output.
- Never log secrets, tokens, one-time codes, credentials, bank data, private documents, signed URLs, or unnecessary personal data. Inspect captured logs in tests when redaction matters.
- Check the staged diff for committed credentials.
- Keep rate limits and security middleware; never disable a control to make a test pass. When middleware order decides which error wins (rate limit versus permission), keep the repository's established order.

## Observability (conditional)

Follow the repository's logging conventions for material outcomes and caught errors in touched code, and propagate request or correlation IDs where it already does. Add metrics, tracing, or alerts only when the issue needs them or the touched code's pattern already includes them.

## Performance

- Inspect access patterns before adding indexes.
- Prevent N+1 queries and unbounded reads; paginate, batch, or stream large results.
- Capture query-plan evidence for material query changes when practical; never fabricate it.
- Assess transaction duration, lock contention, and hot rows.

## Frontend boundaries

When a web or mobile client is touched:

- Keep data access inside the repository's established API boundary; never call the network directly from components if the repository has a boundary layer.
- Keep any mock or fixture adapter behaving like the real server, and in lock-step with the contract.
- Never let a production build depend on fixtures or mock data.
- Render server-computed state, permissions, and money; never rebuild the decision client-side.
- Reuse the repository's shared components for tables, empty, loading, and error states, and confirmations.
- Never add a generic edit or force-state control for a consequential field.
- Fixture data is fictional; never a real person's details.
- Build and run apps through the repository's scripts when they inject required configuration; a raw build can ship without it and fail only at runtime.

## Testing and verification

- Map every acceptance criterion to at least one piece of evidence.
- Prefer real dependencies (a real database) for integration behavior; use deterministic clocks, IDs, providers, and fixtures.
- Run focused tests while developing, then every relevant repository check: format check, lint, type check, build, unit, integration and end-to-end tests, migrations, API-document generation and validation, and security or performance checks when relevant.
- Run `git diff --check`.
- Commit intended generated changes.
- A suite that skips tests when configuration is missing can pass while proving nothing. Check the run's skipped count, not only its exit code.
- Reproduce suspected pre-existing failures on an unmodified base checkout.
- Record exact commands, results, scope, and skipped checks. No command has passed until it exits successfully.

## Final diff and delivery

- Review the complete base-to-head diff twice: requirements and scope, then technical risk.
- Confirm no later-issue behavior, unrelated refactor, debug output, dead code, broad suppression, secret, dump, or local artifact.
- Confirm hooks ran, only the issue branch was pushed, nothing was merged, and nothing touched production.
