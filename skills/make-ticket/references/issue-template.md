# Issue template

A new issue records intent. It is not an implementation plan; `prepare` writes that later. Use the section list for the issue's kind, include only the sections that have real content, and keep each one short. An empty or filler section is worse than an omitted one.

## Title

What changes, for whom, in plain words. Under about 70 characters.

| Weak | Better |
|---|---|
| Export bug | CSV export drops rows after the first 1,000 |
| Improve onboarding | Let new sellers skip bank details until their first payout |
| Refactor auth | Replace the hand-rolled session check with the shared auth middleware |

## Feature

### Problem

Who is affected and what they cannot do today, in one or two sentences. Quote the requester where their words carry the need.

### Outcome

What becomes possible once this ships. One short paragraph, written as observable behavior, not as a solution.

### Scope

The behaviors this issue owns, as a short list.

### Out of scope

Nearby things a reader might assume are included and are not. Be concrete.

### Acceptance criteria

Checkable statements, Given/When/Then where it helps. Someone should be able to tell pass or fail without interpretation. Write only the criteria the request supports; leave the rest as open questions.

## Bug

### What happens

The observed behavior, with the error message or status code if there is one. Quote logs sparingly, with secrets and personal data removed.

### What should happen

The expected behavior, and where that expectation comes from (a spec, earlier behavior, the requester).

### Steps to reproduce

Numbered steps, only if known. If they are not known, say so and give what is known (when it started, how often, for whom).

### Where

Environment, app version, platform, account role, and the code path found in the repository, by file and symbol.

### Impact

Who is affected and how badly: blocked, degraded, or cosmetic. Say if money, data, or security is involved.

### Regression of

The earlier issue or pull request, if this behavior was fixed before.

## Task

### Why

The reason this work is needed now, in one or two sentences.

### Done when

A short checklist that defines completion.

## Every kind

### Context

Links to the source of the request (a thread, a review comment, a support ticket), related issues, and relevant documents. Link rather than paste.

### Open questions

Decisions the request leaves open, each phrased so it can be answered in one line. This section is normal in a new issue.

### Repositories

Only when the project has more than one repository and the likely ones are clear: each repository and its role.
