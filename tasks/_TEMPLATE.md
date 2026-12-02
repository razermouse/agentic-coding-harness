# Short name of the task

> **Status:** Draft — awaiting {{OWNER}}'s approval
> **Effort:** S | M | L
> **Depends on:** none

---

## TASK

One-sentence outcome. The thing this task produces, stated plainly.

## CONTEXT

Two to four sentences placing this task in the broader build. Why does it
matter? What's non-obvious? What depends on this being right?

**Read these first** (in this order — earlier ones ground the later ones):

- [`CLAUDE.md` § Iron rules](../../CLAUDE.md) — the project's invariants
- `docs/<spec>.md` § Section — one line on what's there and why it matters here
- `src/path/to/file` — the existing pattern to follow

## REQUIREMENTS

- One bullet per requirement, no compound bullets
- Each requirement testable in isolation
- Exact file paths

## NON-GOALS

- Things explicitly NOT in scope — prevents drift
- Refactors, cleanups, "while I'm here" changes
- Anything covered by a different task

## DONE WHEN

- [ ] Reviewed with `/review-task` from a fresh session, and the review recorded in NOTES
- [ ] {{OWNER}} has approved this task file
- [ ] Testable outcome 1
- [ ] Iron rules that the change touches still hold
- [ ] New tests exist for: <what>
- [ ] Done gate in `.claude/rules/verification.md` passes, output pasted

## NOTES

_Optional, except that it stays whenever it holds a `Reviewed:` line. Include
what the implementer would otherwise miss, and every open question for
{{OWNER}} with its options._

Record each `/review-task` review on its own line, above `Committed:`:

```
Reviewed: reviewer-deep <date> — <N> issues (Critical: x, High: y); fixed: <what, where>; left: <what, and why>.
```

When the work has merged, append the merge commit SHA:

```
Committed: <sha>
```
