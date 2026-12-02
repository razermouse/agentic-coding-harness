---
name: review-task-file
description: 'Reviews a task file for accuracy, clarity, conciseness, completeness, consistency and logic against the repo, CLAUDE.md, .claude/rules/ and the template. Report-only by default; ends with a Reviewed: line for NOTES.'
---
# Task File Reviewer

Review a task file against the codebase, related tasks and the project's
conventions, before anything is built from it.

## Mode

- **Report-only** (default, and always when run by `reviewer-deep` via
  `/review-task`): produce findings and a `Reviewed:` line. Write nothing.
- **Apply** (only after the owner approves the findings): make exactly the
  approved fixes, and add the `Reviewed:` line to NOTES.

## Before you begin

Read, in this order:

1. `tasks/README.md` and `tasks/_TEMPLATE.md` — format and lifecycle
2. `CLAUDE.md` — four rules and § Iron rules
3. The `.claude/rules/` files relevant to the task's area
4. The `docs/` sections the task links or should link
5. The task file, in full, before forming any opinion
6. Every task in its `Depends on` line
7. Every source file it references

## Checks

1. **Header.** Status is valid and the file sits in the matching folder
   (`draft/` ↔ Draft, `approved/` ↔ Ready, `blocked/` ↔ Blocked,
   `in-progress/` ↔ In progress, `completed/` ↔ Done/Cancelled). Name follows
   `<type>-<slug>.md`. `Depends on` links resolve. Effort is plausible.
2. **TASK.** One sentence, one outcome.
3. **CONTEXT.** Explains *why*. "Read these first" lists `CLAUDE.md`, the
   relevant rules files, the spec sections and the key source files, and
   every link resolves.
4. **REQUIREMENTS.** Each is single, specific and testable. None contradicts
   an iron rule or a spec. None duplicates completed work. File paths exist
   or follow the project layout. A needed spec change comes first.
5. **NON-GOALS.** Present, and actually fence off the likely drift.
6. **DONE WHEN.** Every requirement has at least one observable criterion.
   Includes iron-rule compliance for each rule the change could touch, the
   tests that must exist, and the done gate from
   `.claude/rules/verification.md`.
7. **NOTES.** Open questions are listed for the owner, not silently decided.
8. **Sourcing.** Every fact, number, path and date traces to the repo or the
   owner. Anything else is a finding.

Classify each finding: **Accuracy** (wrong path, stale reference),
**Clarity** (ambiguous requirement, vague criterion), **Conciseness**
(redundant text), **Completeness** (missing criterion, test, link or
iron-rule check), **Consistency** (format or naming drift), **Logic** (wrong
order, contradiction, circular dependency).

## Anti-patterns

- Reviewing without reading the referenced source files
- Flagging style preferences that aren't documented conventions
- Adding speculative requirements ("you might also want…")
- Rewriting from scratch instead of targeted corrections
- Resolving an open decision instead of listing it

## Output

Findings in the format of the agent running the skill (for `reviewer-deep`,
`.claude/agents/reviewer-deep.md`), each with its category. Then:

```
| # | Category | Location | Issue | Proposed fix |
|---|----------|----------|-------|--------------|

Reviewed: reviewer-deep <YYYY-MM-DD> — <N> issues (Critical: x, High: y); fixed: <to fill>; left: <to fill>.
```

If the file is clean, say so and give
`Reviewed: reviewer-deep <date> — 0 issues; fixed: none; left: none.`
