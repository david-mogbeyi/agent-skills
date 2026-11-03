# Review rubric

General review questions that apply to most codebases. Apply only the sections relevant to the changed area, and raise a finding only when a question here, an explicit repository rule, or an item in the project profile's review checklist supports it.

Project-specific rules (framework conventions, data-access rules, currency and timezone handling, migration tracks, logging rules) belong in the profile's review checklist, not here. Check those after this rubric.

The sections on transactions, concurrency, idempotency, state transitions, async processing, and observability are conditional. Apply them when the PR's requirement or a realistic failure mode calls for that mechanism. Their presence here is not a mandate to expect or reward that machinery on every PR that touches a related domain.

## Issue and acceptance-criteria compliance

- Does every acceptance criterion map to code and to a test? Mark each `Implemented`, `Partially implemented`, `Missing`, or `Unable to verify` in the summary.
- Does the PR build work from a later or unrelated issue, a speculative abstraction, or a surface the profile lists as out of scope by default?
- Does the PR description's account of what it does match the diff?

## Language and type safety

- Are there new escape hatches the toolchain won't catch: untyped values, unchecked casts, non-null assertions that aren't obviously safe, ignored errors or promises? Check the repository's compiler and linter settings to know what is already enforced.
- Is a newly exported symbol actually used elsewhere? An export used only in its own file should stay private.
- Are shared constants and helpers placed where the repository already puts them, rather than floating in an unrelated file?
- Are errors mapped to the repository's established error types at the API boundary?

## Authentication, roles, and ownership

- Is every new endpoint's authentication requirement explicit and enforced, not left to convention?
- Is authorization derived from trusted server-side context (the authenticated session or token), never from a client-supplied field?
- For a user who can hold several roles, does the check use the role relevant to this action, not merely "is signed in"?
- Does every owned-resource lookup filter by the authenticated principal's ownership, not by ID alone? Someone who obtains another user's resource ID must not be able to act on it.
- Are new guards or middleware registered in the same place and order as existing ones?
- Do the tests include at least one denial path per new authorization rule (unauthenticated, wrong role, wrong owner)?
- Does logging around auth flows avoid leaking codes, tokens, session secrets, or personal data?

## Data, schema, and migrations

- Do model types, nullability, defaults, and constraints match the migration that creates or alters them?
- Is each migration reversible where the repository expects reversibility, and safe to retry?
- Does the migration avoid importing application code, so it keeps working after that code changes?
- Is a new index justified by a query in this PR, not speculative?
- Is new raw SQL parameterized?
- Is every new list or read bounded (paginated or limited) and free of N+1 queries?
- When a new column is added, does any hand-maintained field allowlist (serializers, query attribute lists, response mappers) need it too?

## Money, time, and numbers

- Is money stored and computed with a decimal type or integer minor units, never native floating point?
- Are timestamps persisted in UTC, with a business timezone applied only at explicit boundaries (deadlines, day transitions), and never trusting a client clock?
- Do tests cover the boundaries: zero, minimum, maximum, negative rejected, and for time, just before, at, and just after a deadline?

## State transitions, concurrency, and idempotency

- Are illegal transitions rejected deterministically?
- Is a genuine race identified (selling the last unit twice, processing one payment twice, two claims on a one-time resource)? If so, is it protected by the simplest sufficient mechanism (conditional write, row lock, unique constraint)? Without a genuine race, this is not a finding.
- For an operation on a real retry boundary (provider webhook, message consumer, retryable job, payment operation), is the idempotency key and scope defined, and is a reused key with a different payload rejected?
- Are calls to external providers kept out of open database transactions?

## Async processing

- Is an event published in the same transaction as the business change it represents, or through the repository's established outbox or equivalent?
- Can redelivery of a message cause a second external effect?
- Are retryable and non-retryable failures classified the way the repository already does?
- Does every new event type have a consumer that handles it, and will the consumer be deployed before the producer starts emitting it?

## Security and privacy

- Is untrusted input validated at the boundary, not deep inside a service?
- Do new logs avoid secrets, tokens, one-time codes, session identifiers, and unnecessary personal data?
- Do new responses avoid internal-only or sensitive fields?
- Does the diff introduce any credential or secret literal?

## Observability

- Are new error paths logged with structured, redacted context?
- Do new logs and metrics have bounded cardinality (no unbounded user-supplied strings as keys)?
- If a health check depends on a new critical dependency, does it reflect that dependency being down?

## Performance

- Was a new query checked against its real access pattern before an index was added or omitted?
- Is any large result set streamed or paginated rather than loaded into memory?

## Tests

- Is each new test named and placed according to the profile's testing conventions for the level it actually exercises?
- Do integration tests exercise the real dependency rather than mocking the thing under test?
- Do assertions check the full expected result where the repository requires it, rather than spot-checking a field?
- For a new concurrency-sensitive path, is there a test with genuinely concurrent operations proving only one effect occurs?
- Every acceptance criterion should map to at least one test. A missing mapping is a finding only when it names the untested behavior or regression risk.

## Proportionality

**New persistence.** For every new table, column, history record, metadata structure, or relation, find the current behavior that requires it to persist. Flag it when it exists only for possible future auditability or extensibility, an existing entity already owns the concept, the value could be derived, a field on an existing entity would do, or nothing in the issue reads it. Do not flag persistence that protects an actual requirement, financial record, security or legal requirement, or durable business invariant.

**Concurrency.** For every new lock, conditional update, retry loop, or concurrency helper, identify the exact concurrent operations, the invariant they could violate, how realistic that concurrency is, and why existing database behavior doesn't already protect it. Flag machinery justified only by "this could be called twice" or generic defensiveness. Scrutinize pessimistic locking, broad isolation levels, lock-ordering frameworks, and generalized concurrency helpers.

**Idempotency.** Require a real retry, replay, or duplicate-delivery boundary. Ordinary authenticated CRUD endpoints do not need idempotency keys or tables just because a duplicate request is possible.

**Transactions.** For each non-trivial new transaction, ask which persisted invariant breaks if the statements don't commit together. If there is no answer, question it. Do not flag conventional transaction use just to reduce lines; look for long scopes, network calls inside transactions, nested orchestration, and helpers built for one small flow.

**State machines.** Flag transition engines, transition maps, workflow objects, or many new states when a few explicit transitions are needed and the repository uses simple status fields with guards. Do not flag an existing state-machine pattern being followed.

**Abstractions.** For each new interface, adapter, factory, strategy, policy, resolver, manager, or generalized helper, ask whether there are several real implementations or users today, whether the repository already abstracts at this boundary, and whether it removes real duplication. "We may add another provider later" is not enough. Following an established abstraction convention is correct, not a finding.

**Scope creep.** Compare the PR with the prepared issue. Look for later-issue behavior, speculative APIs, unused fields for upcoming work, events with no consumer, and refactors justified by anticipated needs. The test: would the issue still be completely satisfied if this code were removed?

**Diff size.** Never use file or line count alone. When a small behavior brings a large conceptual surface (new domain concepts, persistence, layers, states, async flows, failure modes), find out why, and mention size only when backed by specific unnecessary concepts found above.

**Test complexity.** When tests are complex only because the implementation is, challenge the implementation, not the tests. Never recommend deleting tests while leaving the unnecessary architecture in place.
