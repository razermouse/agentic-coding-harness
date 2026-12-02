---
name: task-creator
description: 'Drafts a task file in tasks/draft/ following tasks/_TEMPLATE.md — TASK, CONTEXT with read-first links, testable REQUIREMENTS, NON-GOALS, DONE WHEN and NOTES — with every fact sourced and every open question listed for the owner.'
---
# Task Creator

Draft a task file that is specific enough to implement correctly without
further conversation. The file is the prompt: `/code-task` hands it to the
`coder` agent as-is.

## Before you begin

1. **Read `tasks/README.md` and `tasks/_TEMPLATE.md`** — the format and the
   status lifecycle.
2. **Check for duplicates.** Search all five task folders (`draft/`,
   `approved/`, `blocked/`, `in-progress/`, `completed/`) for a task covering
   the same ground, including `Cancelled` ones in `completed/`. If one
   exists, say so before writing.
3. **Read `CLAUDE.md`** — § Iron rules apply to every task.
4. **Read the relevant `.claude/rules/` files** for the area.
5. **Read the relevant `docs/` specs.** If the work needs a spec change
   first, that's either a separate `docs-` task or the first REQUIREMENT
   (spec-driven law).
6. **Read the source files** the task will touch, to learn the existing
   patterns. Verify every current-state claim against the filesystem.

## Naming

`tasks/draft/<type>-<slug>.md`, where `<type>` is the branch prefix from
`.claude/rules/devops.md` (`feat`, `fix`, `chore`, `docs`, `content`,
`refactor`). The branch for the work will be `<type>/<slug>`.

Split a task that spans independent layers or several days into separate
files with a `Depends on:` line between them.

## Writing each section

- **Header.** Status `Draft — awaiting {{OWNER}}'s approval`. Effort S/M/L.
  `Depends on:` links to real task files, or `none`.
- **TASK.** One sentence: the outcome, stated plainly.
- **CONTEXT.** Why it matters and what's non-obvious, in two to four
  sentences. Then **Read these first**: `CLAUDE.md`, the rules files, the
  spec sections and the source files the implementer needs, each with one
  line on why. Links from `tasks/draft/` are two levels up
  (`../../docs/…`).
- **REQUIREMENTS.** One testable requirement per bullet, no compound
  bullets. "Works correctly" is not a requirement. Name exact file paths.
  Order them as the work should go: data/interface → logic → tests → UI.
- **NON-GOALS.** What's explicitly out of scope: refactors, adjacent fixes,
  anything another task covers.
- **DONE WHEN.** Checkbox list, every item observable. Always include:
  - the `/review-task` and approval lines from the template
  - iron-rule compliance for each rule the change could touch
  - tests: which new tests exist and what they cover (unit tests for every
    new pure function, e2e for user-visible flows)
  - the done gate from `.claude/rules/verification.md` passing, output pasted
- **NOTES.** Only what the implementer would otherwise miss, plus every
  **open question for the owner** with its options. Never resolve an open
  decision yourself.

## Guidelines

- Make nothing up. A fact, path, number or date with no source in the repo
  is marked unknown and listed as a question.
- Don't invent utilities, packages or imports. Reference what exists.
- File paths must exist, or follow the project's layout for new files.

## After writing, confirm

- The name is unique across all five task folders.
- Every link in the file resolves (the `markdown-links` test checks this if
  the stack ships it).
- Every DONE WHEN item is specific and testable.

Then end with the hand-off line in `.claude/agents/docs-author.md`.
