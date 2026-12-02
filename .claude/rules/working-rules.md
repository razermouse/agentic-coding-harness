# Working rules

The four rules in [`CLAUDE.md`](../../CLAUDE.md), restated as stop-points. They
override every other rule file and any default behavior.

## 1. Never make anything up

- Every fact, name, number, date or technical claim needs a source: a file in
  this repo, a doc in `docs/`, or {{OWNER}}. If there's no source, say so and
  ask.
- Never claim something works without running it. Paste the output. If a
  check can't run, say so; never describe intended behavior as observed.
- Never invent a package, API or CLI flag. Verify it exists before using it.

## 2. If anything is unclear, ask

- Ambiguous, incomplete or conflicting instructions: stop and ask {{OWNER}}
  before acting. Don't guess at intent.
- When two docs disagree, or a doc disagrees with the code, report the
  conflict. Don't quietly pick one.

## 3. No changes without explicit approval

- Before any Write, Edit, delete, commit, push, merge or deploy: confirm
  {{OWNER}} approved **this specific change**. Proposing is fine; acting is
  not.
- Present a plan before implementing and wait for an explicit go-ahead.
- Approval doesn't carry over. Approval for one change, file or step is not
  approval for the next.
- These need approval every time, however routine they seem:
  - force-push, history rewrite (`rebase -i`, `commit --amend` after push)
  - merging into a protected branch (`devops.md`)
  - deleting any branch, local or remote
  - deleting files you don't recognize
  - editing build/deploy config (`package.json`, `pyproject.toml`, lockfiles,
    framework config, `vercel.json`) "to fix the build" without explaining
    the change
  - adding a dependency, third-party service or hosted script
  - touching `.env*` or any secrets store
  - running database migrations
  - changing anything in `.github/workflows/`

## 4. Task files govern all work

- Every unit of work has a task file in the `tasks/` folder that matches its
  Status, following [`tasks/_TEMPLATE.md`](../../tasks/_TEMPLATE.md). Draft
  it first, get approval, then work only inside its REQUIREMENTS and
  NON-GOALS.
- If the work grows past the task's scope, stop and ask. Don't widen it
  yourself.
- New task files start as `Status: Draft — awaiting {{OWNER}}'s approval`.
- Naming: `<type>-<slug>.md`, where `<type>` matches the branch prefix in
  [`devops.md`](./devops.md) (`feat-`, `fix-`, `chore-`, `docs-`, `content-`,
  `refactor-`).
- When a Status changes, move the file to its folder and fix links to it, in
  the same commit ([`tasks/README.md`](../../tasks/README.md)).
- Ad hoc work with no task file (a typo, a one-line fix) still needs approval;
  it just skips the task-file steps.

## Lessons

- When {{OWNER}} corrects a mistake, propose a short entry for `LESSONS.md`
  at the repo root: what went wrong and what to do instead. The entry is a
  change like any other and needs approval; the file is created on first use.
