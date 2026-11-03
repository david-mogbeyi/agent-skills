# Engineering lessons

Failure modes that each cost real time on earlier projects. They are not rules to apply everywhere; check a plan or a diff against the ones that match what it touches.

## Before you write

- **Read the base branch, not the checkout.** Local checkouts drift onto old feature branches. A whole-file rewrite based on a stale checkout silently reverts newer work. Read with `git show origin/<base>:<path>` first.
- **A tracker status is a claim.** "Done" upstream means nothing until the code is on the base branch.
- **Check both directions before a release build.** Fixes made on a release branch don't always reach the development branch, and the reverse. Compare them (`git cherry` both ways) before building from either.

## Data and contracts

- **New column, forgotten allowlist.** Hand-maintained field lists (query attribute lists, serializers, response mappers) don't update themselves. A new column that isn't added reads as missing, with no error.
- **Free text against an enum column is a server error.** A filter value outside a database enum fails the query. Validate it at the boundary.
- **Fixed whole-set assertions break on purpose.** Adding a permission, enum value, or action breaks tests that assert the complete set. Update them deliberately; don't loosen them.
- **Registering a model in one place isn't enough** in frameworks that need it in a central model list too. It boots fine and fails on the first write.
- **Old clients keep calling old shapes.** Installed mobile apps can't be updated at once. Add fields; rename, remove, or retype only with a plan for those clients.
- **Names suggest the wrong example.** Generators that guess example values from property names produce nonsense (a timestamp for an amount). Set examples explicitly for money and identifiers.

## Messaging and deploys

- **Deploy the consumer before the producer.** A worker that terminates or drops unknown message types loses every message of a new type sent before it is upgraded.
- **Put a variable only where it is read.** Adding unused environment variables to stop a crash hides the real misconfiguration.
- **A provider's initial state can look like failure.** Read the provider's state model; classifying its starting state as terminal can take money and create nothing.
- **Reading state can change state.** Some provider status reads alter later behavior (for example, a retry after a status read succeeding where it should have been refused). Know which reads are side-effect free before polling.
- **Same error code, opposite retry advice.** "Never reached the provider" is safe to retry with the same key; "reached it and failed" may need a new key. Distinguish them in the error.

## Web specifics

- **Redirects to side-effect routes get prefetched.** Client routers follow redirects for prefetch and data fetches too. A route that acts (signs out, consumes a token) must act only on a real navigation or a POST.
- **Hidden UI still runs.** A header hidden by CSS on one breakpoint still mounts and fetches. Don't rely on visibility to avoid work.
- **Token present is not signed in.** A session token can exist for a role the endpoint rejects. Check the role, not the token's existence.
- **Rotating refresh tokens are single use.** Replaying one can revoke the whole family. Only one place (usually the server) should refresh; keep that service at one replica if the refresh ledger is in memory.

## Testing

- **A green run that skipped everything proved nothing.** Suites that skip on missing secrets or config pass silently. Check the skipped count.
- **Re-run every tier after review fixes.** Fixes add migrations and change schemas; integration inventories break after the fix, not before it.
- **Assert per keystroke in keyboard UI tests.** Chained key presses race against menus opening; assert focus after each step.
- **Concurrent sessions collide.** Parallel agent sessions or worktrees share test database names and dev-server ports. Give each its own.
- **A cached test database can hide a changed migration.** If the template database is cached by migration file names, editing a migration in place doesn't rebuild it. Rename, or clear the cache.

## Working safely

- **Prove it delivered, not enabled.** A flag turned on or a config saved is not a working feature. Check the shipped artifact end to end before saying done.
- **No real messages from tests.** Never send a real email, SMS, or push to a real person from a proof. Use fakes or your own test inbox, with permission.
- **Stop at a captcha.** When automation hits a human check on a third-party page, stop and hand over. Never try to bypass it.
- **Kill only your own processes.** Stop the exact process ID or group you started; broad `pkill` patterns kill other people's work.
- **Shared environments are shared.** Don't run destructive or high-volume tests against an environment others use, and watch third-party quotas (uploads, API calls) that a test run can exhaust for everyone.
- **An independent reviewer catches what the author can't.** Give a fresh reviewer the diff and the issue, not your conclusions.

## Tooling

- **Format only the files you changed.** Running a formatter over a directory in a repository without a formatter config reflows dozens of untouched files.
- **In-place text edits can corrupt encoding.** Some one-liner tools rewrite a UTF-8 file as mojibake (curly quotes, section signs, dashes). Use an encoding-aware tool and check the diff.
- **Symlinked dependencies break some bundlers.** Copy `node_modules` into a worktree (copy-on-write where available) rather than symlinking it.
- **Stacked pull requests and squash merges.** When the base PR squash-merges and force-push is blocked, merge the updated base into the stacked branch instead of rebasing.
