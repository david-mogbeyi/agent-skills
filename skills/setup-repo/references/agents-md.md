# Writing AGENTS.md

`AGENTS.md` is the one file every coding agent reads before touching the repository, whatever tool runs it. It is where a convention becomes binding. This file says what goes in it, how to write each rule, and how it grows.

## Principles

- **One source of truth.** `AGENTS.md` is canonical. `CLAUDE.md`, `.github/copilot-instructions.md`, and similar files hold one line pointing to it, plus at most three or four rules agents break most often. Never maintain two full copies.
- **Rules that change behaviour.** Write down what an agent would not do by default in this repository: the naming scheme, the banned pattern, the required test style. Leave out what any competent agent already does, and what the environment shows on its own (the scripts in the manifest, the directory layout).
- **Every rule carries its reason.** One clause of why lets an agent apply the rule to a case it does not name, and lets a person retire it when the reason is gone.
- **Point to the example.** "See `src/core/database/WithTransaction.ts`" beats a paragraph of description.
- **Enforced rules name their check.** "Enforced by the `no-restricted-syntax` rule in `eslint.config.mjs`." When a rule is enforced, a lint message pointing back to the section completes the loop.
- **Positive form.** State what to do ("assert response bodies whole with `toStrictEqual`"), and name the banned form only beside it.
- **It grows with the code.** Each setup phase adds the rules it established, in the same pull request. Later, `retro` and review findings add rules that cost a round trip. A rule whose code is gone is deleted.

## Sections

Start with the sections that apply now. Leave out a section with nothing in it yet.

1. **Opening line.** Who this file is for (every coding agent) and that it overrides default behaviour.
2. **Product requirements.** Where they live (the requirements index), the authority order, and "cite the section you relied on."
3. **Git workflow.** Branch naming, pull request title format, commit attribution rule, what never to do (push to the base branch, merge your own pull request).
4. **Language rules.** Typing strictness, the escape hatch to use when typing is impossible, naming (files, classes, functions, variables, constants, directories), a size guideline for functions and classes, error naming.
5. **Architecture.** Module layout, where controllers, services, repositories, models, and schemas live; one controller per resource; plural resource paths; what the shared and core modules hold; what is never exported by default.
6. **Data access.** Transactions, row locks, query rules, money and time handling, concurrency ceiling, with the reason for each.
7. **Migrations.** Naming, inline comments, enums, self-contained scripts, the two tracks if they exist.
8. **Testing.** Levels and file naming, the preferred level, assertion rules, how to drive HTTP in tests, test data rules.
9. **Documentation.** The API documentation standard, the generated artifacts and how they are kept in sync.
10. **Logging and errors.** What to log, what never to log, when to catch, the error envelope.
11. **Security.** Secrets handling, input validation, access control default.

## Rule shape

```markdown
- **Explicit column lists on every query.** Every `find*` call sets `attributes`,
  scoped to the columns its callers read, because an implicit `SELECT *` sends
  every column, including ones added later that should not leave the database.
  Enforced by `no-restricted-syntax` in `eslint.config.mjs` (production code only).
```

The bold lead names the rule, the sentence says what to do and why, the last line says how it is checked.

## The profile, if the template is not reachable

`.agents/project-profile.md` holds the facts other skills need, separate from the rules in `AGENTS.md`. Its sections: Product (stage, users and roles), Repositories (name, path, role, base branch, merge order), Tracker (kind, id pattern, and the tool or command for read, update, comment, search, create, link), Defaults for a new issue, Branches commits and pull requests, Quality gates (per repository: gate, command, what it needs), Worktrees, Testing conventions, Authoritative documents, Review checklist, Out of scope by default, Careful areas, Safety constraints.
