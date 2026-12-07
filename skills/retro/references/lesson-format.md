# Lesson format

`.agents/lessons.md` lives beside the project profile. Every skill in this collection reads it, so it must stay short, specific, and checkable. Write each lesson for an agent that is in the middle of a plan or a review and needs to know, in one glance, whether this one applies.

## File shape

```markdown
# Lessons

Traps this project has paid for. Check a plan or a diff against the entries that match what it touches.

Last retro: 2026-12-08 (PRs #112, #115, #118)

## Data and contracts

- **New column, forgotten serializer.** `OrderSerializer` lists fields by hand; a new column that isn't added there is silently missing from the API. Check: grep the serializer for every new column. ([#118 review](https://github.com/org/repo/pull/118#discussion_r1), [#121](https://github.com/org/repo/pull/121))

## Testing

- ...
```

Use these sections, in this order, and only the ones that have entries: **Before you write**, **Data and contracts**, **Auth and permissions**, **Money**, **Messaging and deploys**, **Frontend**, **Testing**, **Tooling**, **Working safely**. They match the shared `engineering-lessons.md`, so an entry can move between them unchanged.

## One entry

```
- **<Trap, in five to eight words.>** <What goes wrong and why, in one or two sentences, naming the real file, symbol, or command.> Check: <the question or command that catches it>. (<evidence links>)
```

Rules:

- **The title names the trap, not the fix.** "Enum filter with free text is a 500", not "Validate enum filters".
- **Name the real thing.** A file, a symbol, a command, a provider. "Be careful with serializers" is not a lesson.
- **The check is runnable or answerable** in under a minute: a grep, a command, a yes/no question about the diff.
- **Evidence is links.** One or more PRs, review comments, commits, CI runs, or issues. When the same trap recurs, add the new link to the existing entry.
- **No names of people,** and no secrets, tokens, customer data, or internal hostnames.
- **Under about 60 words** per entry, links excluded.

## Writing a shared lesson candidate

A candidate for the shared `engineering-lessons.md` in the agent-skills repository uses the same entry shape, without the `Check:` label (the shared list folds the check into the text) and without evidence links. Replace every project-specific name with the general one: "a hand-maintained serializer", not `OrderSerializer`; "a payment provider", not its brand. If it no longer makes sense without the project's names, it is not general enough; keep it as a project lesson only.
