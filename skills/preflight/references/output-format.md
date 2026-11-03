# Preflight output format

Print the readiness status as the very first line, always exactly one of:

```
PREFLIGHT: READY
PREFLIGHT: READY WITH ASSUMPTIONS
PREFLIGHT: BLOCKED
```

Then follow this structure. Omit a section only when it is genuinely empty, rather than filling it with filler.

```text
PREFLIGHT: READY | READY WITH ASSUMPTIONS | BLOCKED

Ticket
- ABC-123 — <title>

Readiness summary
- 2–5 sentences: can implementation safely proceed, and why (or why not).

Dependencies
✓ <dependency> — verified in repository, with a concrete pointer (path/symbol)
✓ <required contract> — available, with a concrete pointer
✗ <missing dependency> — blocking, with what's missing
? <uncertain item> — treated as an assumption

Repository reality
- Relevant existing implementation:
  - <path/symbol> — <what it does, relevant to this issue>
- Issue assumptions confirmed:
  - <assumption> — confirmed via <path/symbol>
- Missing or conflicting pieces:
  - <what's missing or contradictory, and where>

Expected implementation surface
- <likely affected area>

Likely out of scope / unexpected changes
- <adjacent area that should not need touching>

Acceptance criteria readiness
✓ AC1 — implementable, with a one-line reason
✗ AC2 — blocked because <specific gap>
? AC3 — implementable under stated assumption

Existing patterns to reuse
- <pattern> — <path/symbol>

Testing readiness
- <which test level/pattern already covers this, with a pointer>

Assumptions
- None

(or, if any exist:)
Assumptions
- <small, explicit, evidence-based assumption>
```

If no project profile was found, add after the Ticket section:

```text
Project profile
- Not found. Inferred: <facts inferred, and from where>
```

For `BLOCKED`, add before the Recommendation:

```text
Blocking issues
1. <issue, concrete and specific>

Required before implementation
- <the minimum action that would unblock this>
```

Always end with a Recommendation matching the status:

```text
Recommendation
Proceed with implementation.
```

```text
Recommendation
Proceed with implementation using the assumptions above.
```

```text
Recommendation
Do not run do-ticket until the blocking issues above are resolved.
```

## Evidence bar

- Every "verified" or "confirmed" claim needs a concrete pointer: a repository path, a class, function, or model name, or an observed behavior.
- Do not dump code blocks or produce a file-by-file walkthrough. One line of evidence per claim is enough.
- Leave out anything that is not material to whether implementation can safely begin.
