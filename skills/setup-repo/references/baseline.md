# Foundation baseline

Every item a repository's foundation may need, grouped into phases in the order to build them. Each phase ends with its **proof**: the commands or observations that show it works. Items marked *(conditional)* are built only when a named need exists; otherwise the plan records them as **Not yet** with their trigger.

Examples use a TypeScript service on Node because that is where these items were proven. Translate each one to the stack in use: the purpose and the proof matter, not the tool. Items marked *(API)* apply to a repository that serves HTTP; *(client)* to a web or mobile client.

**Trap** lines record what went wrong when an item was skipped or built carelessly. They are the reason the item is here.

---

## Phase 1: Toolchain and repository hygiene

- **Pinned runtime.** A version file (`.nvmrc`, `.python-version`, `.tool-versions`) and the manifest's engine range, both naming the same version. CI reads the same file.
- **Lockfile committed**, and installs in CI and containers use the frozen form (`npm ci`, `pip install --require-hashes`, `bundle install --frozen`).
- **Strictest practical typing** turned on from the first commit (`strict: true`, mypy strict, and so on). Turning it on later means fixing every file at once.
- **Formatter** with a check mode, and an `.editorconfig` (UTF-8, LF, final newline, two or four spaces).
- **Linter** with the type-aware rule set where the language has one, warnings treated as errors (`--max-warnings=0`). *Trap:* do not enable a lint cache on a type-aware config; the cache keys on each file's own content, so a type change in one file leaves a dependent file's stale pass cached.
- **Config in dedicated files** (`jest.config.json`, `.lintstagedrc.json`), not buried in the package manifest. Easier for people and agents to find and edit.
- **Pre-commit hook** through the stack's hook manager (husky with lint-staged, pre-commit), running the formatter and linter on staged files. Hooks are installed by the package manager's prepare step, so a fresh clone gets them.
- **`.gitignore`** covering dependencies, build output, coverage, caches, logs, and every `.env*` file except the examples (`!.env.example`).
- **Pull request template** with: problem and linked issue, solution and alternatives considered, type of change, how it was tested, deployment notes (environment variables, migrations, manual steps).
- **Dependency update bot** (Dependabot, Renovate) for the package ecosystem, container base images, and CI actions, with a cap on open pull requests.
- **A single `quality` script** that runs every gate in CI order, so a person or agent proves a change with one command.

**Proof:** fresh clone, install, then format check, lint, typecheck, and build all pass; a deliberately misformatted staged file is fixed or rejected by the hook.

## Phase 2: Agent instructions

- **`AGENTS.md`** at the root: the canonical, tool-neutral instructions for every coding agent. Written per [agents-md.md](agents-md.md). It starts small and grows in every later phase.
- **`CLAUDE.md`** (and any other agent-specific file) that points to `AGENTS.md` and restates at most the handful of rules that are most often broken. One source of truth; the others point at it.
- **Requirements index** (`docs/REQUIREMENTS.md` or similar): where the product requirements live, which document governs which surface, and the authority order (requirements, then issue, then plan, then code). It says what an agent without access should do: ask for the excerpt, never guess.
- **`.agents/project-profile.md`**, written from the template with the step 2 decisions, so `make-ticket`, `prepare`, `preflight`, `do-ticket`, `pr-review`, and `retro` work from the first ticket.
- **Commit and attribution rules**: branch naming, and whether agents may add themselves as co-authors.

**Proof:** an agent asked "how do I run the tests and what must every endpoint declare?" can answer from `AGENTS.md` and the profile alone; every command they name runs.

## Phase 3: Configuration and bootstrap

- **Environment schema validated at startup** (zod, pydantic settings, envconfig). The process refuses to start on invalid configuration and names the invalid variables, never their values.
- **Defaults by profile.** `development`, `test`, `staging`, `production`, each with sensible defaults (log level, local origins), and an explicit list of variables that have **no** default in production and must be set. *Trap:* a development default silently carried into production (a localhost origin, a sample URL in an email link) looks like a set value once loaded; production gets no fallback for anything that builds links or reaches a third party.
- **Environment file order** for local runs (`.env.test.local`, `.env.test`, `.env` for tests), and no file loading at all in production.
- **`.env.example`** listing every variable with a comment saying what it does, its unit, its default, and the consequence of a wrong value. Updated in the same change as the schema; a test or check compares the two key sets when practical.
- **Process time zone pinned to UTC**; the business time zone is a separate, named setting.
- **Build version** reported by the process (from the host's commit variable when present), used as the error-monitoring release.
- **Startup record:** one structured log line on start with environment, build version, port, and enabled modules. Never secrets.
- **Graceful shutdown**: shutdown hooks enabled, SIGTERM drains in-flight work.
- **Module skeleton** *(API)*: the feature modules the product will need, empty, mounted under a versioned prefix (`/v1`), so the first tickets add code to an existing place.

**Proof:** start with a missing required variable and see it named in the error; start correctly and see the startup record; the configuration validator has unit tests for each profile.

## Phase 4: API conventions *(API)*

- **One error envelope** for every error: a stable top-level `code` from a small fixed set (`validation_failed`, `unauthenticated`, `forbidden`, `not_found`, `conflict`, `business_rule_violation`, `rate_limited`, `upstream_unavailable`, `internal_error`), a human `message`, the `requestId`, per-field errors for validation failures, and optional `details` with a specific reason code. Produced by one global exception handler; unknown errors become `internal_error` with no internals leaked.
- **Error catalogue:** a committed, machine-readable list of every reason code, its status, and what a client should do. Clients and agents read it instead of the source.
- **Validation** of every request through declared schemas, with unknown fields rejected or stripped by a stated rule.
- **Request IDs:** assigned per request (ULID or UUID), returned in a response header, stored in request-scoped context (AsyncLocalStorage, contextvars), and **added to every log line automatically** by the logger. *Trap:* passing the id by hand to each log call gets forgotten; enrich the logger once.
- **Structured logging** with a redaction list (authorization headers, cookies, tokens, passwords, secrets, connection strings, SQL bind parameters, sensitive query-string parameters). *Trap:* a pretty-printing transport that is a dev dependency crashes production when the logger requests it unconditionally; load it only in development, and fall back to plain output if it is missing.
- **Health checks:** liveness (`/health`, no dependencies, never fails while the process can answer) and readiness (`/health/ready`, checks each dependency the process actually uses, and reports per-dependency status). A process that does not use a dependency does not report unready for it.
- **API documentation generated from code** and committed as an artifact (`specs/openapi.json`), regenerated by the pre-commit hook and checked for drift in CI (`generate && git diff --exit-code`). Served at runtime from the committed file. Every endpoint declares request and response schemas.
- **Documentation standard** (`docs/API_STANDARDS.md`): every endpoint states what it does, preconditions, side effects on other resources, idempotency, rate limits with real numbers from code, and the trigger for each response status. When agents write endpoints, this is what keeps the documentation usable without reading the source.
- **Pagination** convention: one query schema and one result shape.
- **HTTP hardening:** security headers (helmet or equivalent), CORS from an environment-driven allow-list, an explicit request body size limit, and a trusted-proxy hop count (0 by default) so per-IP rate limits key on the real client address. *Trap:* trusting every forwarded header lets a client mint a new identity per request; trusting none behind a load balancer puts every caller on one address. A hop count is right for both.
- **Error monitoring** (Sentry or equivalent) behind a configuration switch, reporting unexpected server errors only; a deliberate 503 from a failing readiness check is an operational state, not a defect.
- **Access control default** *(when the first authenticated route lands)*: routes are protected by default and public ones are marked explicitly.

**Proof:** contract tests that boot the application and assert the exact error envelope for a validation failure, an unknown route, and a thrown unexpected error; a test that the request ID header matches the logged ID; the documentation drift check passes.

## Phase 5: Database and migrations *(when there is a database)*

- **Ordered, explicit migrations** run by a CLI; automatic schema synchronization is never enabled outside a throwaway test. File names carry a UTC timestamp prefix (`YYYYMMDDHHMMSS-description`).
- **Migration ledger** in the database, with each migration and its ledger write in one transaction.
- **Forward-only scripts in the manifest.** Keep `migrate:up`, `migrate:status`, and a production variant; leave rollback out of the package scripts. *Trap:* a one-word `migrate:down` script is one mistyped command away from dropping production data. Rollback stays possible through the CLI for a person who means it.
- **Migration verification** in CI: apply every migration to an empty database, roll each back, and apply again.
- **Schema documentation** inline: table and column comments in the migration, beside the definition they describe.
- **Native enums** for closed value sets, decided before the first table. *Trap:* text columns with check constraints, converted to enums later, cost a migration per table.
- **Migrations are self-contained:** they never import application code, so an old migration still runs after the application changes. Enum values are restated in the migration with a note of what they mirror.
- **Transaction helper** and one typed way to pass a transaction through calls.
- **Database telemetry:** slow-query logging with bind parameters redacted.
- **Database conventions as lint rules** where the ORM has known traps (for example: explicit column lists on every query, explicit read-routing on every read, a banned call pattern with a known bug). Each rule's message points to the `AGENTS.md` section that explains it.
- **Second migration track** *(conditional; trigger: the first index that must be built concurrently, or any change that cannot run inside a transaction)*: runs after deploy, without a transaction, guarded by an advisory lock, and every script safe to retry.
- **Read replica routing** *(conditional; trigger: a replica exists)*.

**Proof:** `migrate:verify` passes; a migration test proves a constraint rejects invalid data.

## Phase 6: Domain primitives *(conditional on step 2 decisions)*

Decided at setup because changing them after features exist touches every table and endpoint.

- **Money** *(trigger: the product handles money)*: one representation everywhere. Either exact decimal columns (`NUMERIC(18,2)`) carried as decimal strings in the API and arithmetic through a decimal library, or integer minor units. Never binary floats. One currency setting; a lint rule for the decimal library's import name if the team uses one.
- **Time:** UTC storage and process time, a named business time zone for wall-clock rules, one date library for arithmetic and comparison, and an injectable clock so tests control "now". A lint rule against `new Date(x + ms)` style arithmetic keeps it honest.
- **Identifiers:** one ID scheme (UUID, ULID) and one injectable factory, for deterministic tests.
- **Domain normalizers** for the identifiers the product depends on (phone numbers, addresses), at the boundary, with exhaustive unit tests.
- **Concurrency ceiling:** a rule for fan-out inside a request (a bounded concurrency helper with a small limit instead of unbounded parallel promises), enforced by lint, so one request cannot hold the whole connection pool.
- **Runtime policy settings** *(conditional; trigger: business thresholds that operations must change without a deploy)*.
- **Provider contracts and fakes** *(conditional; trigger: the first third-party integration)*: an interface per provider kind (payments, SMS, email, storage, maps), a fake for each that tests and development use by default, the real adapter only when a real credential is configured and an explicit flag allows it, and one wrapper that classifies provider failures as retryable or not.
- **Durable jobs, outbox, idempotency ledger, message broker** *(conditional; trigger: the first work that must survive a crash or be delivered exactly once)*. Build when the first ticket needs it, not at setup.

**Proof:** unit tests for the money and time helpers covering rounding, precision overflow, and time-zone edges.

## Phase 7: Test foundation and CI

- **Test levels, named by type:** unit (`*.spec.ts`, pure logic, one `__tests__` folder per module), integration and end-to-end (`*.test.ts`, real database, real HTTP). Separate configs and commands per level. Integration and end-to-end tests are the default; unit tests cover pure logic with many edge cases.
- **Full-body assertions:** response bodies asserted whole with a strict matcher, dynamic fields as type matchers inside it. Partial matchers let unintended payload changes through. Enforce with a lint rule on the HTTP client's response idiom.
- **Test database harness:** a disposable database per worker or suite, created from real migrations and dropped after. Cloning a migrated template database is much faster than replaying migrations per worker.
- **Safety guards** that refuse to run tests when `NODE_ENV` is not `test`, when the test database URL is missing, when its name does not contain `test`, or when it equals the application database URL.
- **Deterministic fakes:** a test clock, a sequential ID factory, and provider fakes owned by each test's context so parallel tests share nothing mutable.
- **Fixture factory** producing valid domain objects with synthetic data only (`example.test` emails, reserved phone ranges, fake provider values).
- **Every test config bootstraps the real configuration module.** *Trap:* integration tests that skip it pass against defaults that production never uses.
- **CI workflow** on pull requests:
  - cheap jobs first (lint, format, typecheck, build, generated-artifact drift checks, unit and contract tests), database-backed jobs gated on them;
  - database and broker services pinned by version and image digest, with health checks;
  - superseded runs on the same branch cancelled;
  - dependency and build caches keyed on the lockfile and runtime version;
  - test retries off, so the first failure is the result;
  - end-to-end sharded when it is slow;
  - one aggregate job that fails if any gate failed, was cancelled, or was skipped. Branch protection requires that one job, so adding a gate never needs a settings change.
  - least-privilege workflow permissions (`contents: read`).
- **Failure diagnostics** in the README: each common setup or test failure and its fix.

**Proof:** a pull request with all jobs green; a pull request with a deliberate lint error fails the aggregate check; the test suite refuses to start against a URL without `test` in its name.

## Phase 8: Containers and local infrastructure *(when the service runs in containers, or needs local services)*

- **Compose file for local infrastructure** (database, broker), bound to `127.0.0.1`, with health checks, named volumes, and an init script that creates the application and test databases and roles. A wrapper script checks prerequisites and gives readable errors.
- **Multi-stage Dockerfile:** dependencies, build, production dependencies (`--omit=dev`, scripts ignored), and a slim runtime stage that runs as a non-root user, removes the package manager, sets `NODE_ENV=production` and `TZ=UTC`, labels the image with version and revision, and declares a health check against the readiness endpoint.
- **Base images pinned by version and digest**, updated by the dependency bot.
- **`.dockerignore`** mirroring `.gitignore`, plus `.git`, CI config, and editor files.
- **Separate migration step**: migrations run as their own command before the new version starts, never inside application startup.
- **Production smoke script**: build the production image, start it with the database, wait for readiness, and call one endpoint.
- *Trap:* build-cache mounts and other BuildKit features that the target host's builder does not support break the deploy build while passing locally. Check the host's builder before using them.

**Proof:** `docker compose up` brings the stack to healthy from a fresh clone; the smoke script passes.

## Phase 9: Agent workflow

- **Conventions enforced by tools:** every `AGENTS.md` rule that a linter, type, or test can check is checked, with an error message that names the rule's section. Rules only a reviewer can check are listed in the profile's review checklist.
- **Skills and commands** where the team uses them: the agent-skills collection (installed as a plugin, or linked), plus any repository-specific skills under `.agents/skills/` with thin per-tool wrappers (`.claude/commands/<name>.md` that invoke the canonical skill file), so every agent runs the same instructions.
- **Tool connections** for agents, configured in the repository where the tool supports it (for example `.codex/config.toml` or `.mcp.json`): the tracker, the hosting platform, and a **read-only** database connection to non-production data. Never commit credentials; connections authenticate per user.
- **Isolated worktrees** *(conditional; trigger: agents working on more than one ticket at a time)*: a script that creates a worktree with its own database and ports, and removes it when the work is done.
- **Code map** *(optional)*: a generated knowledge graph or module index agents can query before reading files, kept current by a hook.
- **Module documentation** *(optional)*: a README per module describing its API, data, rules, and gaps, generated from the code and kept beside it.

**Proof:** run `preflight` or `prepare` on a sample issue and confirm it reads the profile and the real gate commands without asking for them.

---

## Web and mobile clients *(client)*

The phases above apply with these changes:

- Phase 3: separate public build-time variables from server-only secrets; the framework's public prefix (`NEXT_PUBLIC_`, `VITE_`, `EXPO_PUBLIC_`) is the boundary, and nothing secret carries it.
- Phase 4: generate the API client and types from the service's committed API document, and fail CI when the generated client is stale. Handle the service's error envelope in one place.
- Phase 7: component tests for logic, a small set of browser or device end-to-end tests for the main paths against a local or disposable backend.
- Phase 8: replaced by the platform's build and preview deployments.
