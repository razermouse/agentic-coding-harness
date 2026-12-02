---
name: implement-it
description: 'Implements an approved task file step by step on its own branch: moves it to in-progress, plans, implements one step at a time with owner verification, and runs the done gate before claiming done.'
---
# Step-by-Step Implementation

Implement an approved task in small steps, pausing for the owner's
verification after each. Done means the done gate in
`.claude/rules/verification.md` passes and its output is pasted.

## Before you begin

1. Find the task file (`ls tasks/*/` — don't assume its folder). Its Status
   must be `Ready` (in `approved/`) or `In progress` (in `in-progress/`), and
   every task in its `Depends on` line must be `Done`. Otherwise stop.
2. Read its CONTEXT links in order, then `CLAUDE.md` § Iron rules and the
   relevant `.claude/rules/` files.
3. If the task file has no `Reviewed:` line in NOTES, recommend running
   `/review-task` on it first and wait for the owner's answer.

> **Spec-driven law:** if the implementation would diverge from a doc in
> `docs/`, stop. Propose the doc change, get approval, commit it first.

## Plan gate

Before writing any code, list:

- the constraints that apply (iron rules, rules bullets, NON-GOALS)
- the files you expect to create or modify
- the steps, each with how it will be verified

Wait for the owner's go-ahead. Changes to build/deploy config, CI, security
headers or dependencies always need this gate, even inside an approved task.

## Branch

- Never work on a protected branch. Check with `git branch --show-current`.
- Create the task's branch before touching any file:
  `git checkout -b <type>/<slug>` (from the base the owner names).

## Process

1. **Move the task to `in-progress/`.** Set Status to `In progress` and
   `git mv` the file to `tasks/in-progress/`, fixing every link to it, in the
   first commit on the branch (after the owner approves that commit). Skip if
   it's already there.
2. **One step at a time.** Implement exactly one step. Don't jump ahead.
3. **Verify the step.** Run the relevant checks. Report using the format
   below and ask for approval before the next step.
4. **Commit only on approval.** One logical change per commit, Conventional
   Commits message explaining why.
5. **If blocked,** stop and tell the owner. If they agree, set Status to
   `Blocked: <reason>` and `git mv` the file to `tasks/blocked/`, fixing
   links, in one commit.
6. **Done gate.** When all steps are complete:
   ```bash
   {{RUN}} lint && {{RUN}} typecheck && {{RUN}} test && {{RUN}} build
   ```
   plus `{{RUN}} test:e2e` when the change touches a covered surface. Paste
   the output. If a check can't run, say so.
7. **Hand off** to review: `/review-code` from a fresh session, then
   `/ship-task`.

## Rules

- Change only what REQUIREMENTS name. If more is needed, stop and ask.
- Write tests with the code, not after.
- Never invent a package, API or fact. Never add an unrequested dependency.
- Never `--no-verify`, force-push, merge, or delete a branch.

## Step report

```
## Step {N} complete — {short title}

**Files created/modified:**
- `path/to/file` — what changed and why

**How this meets the requirement:** <one paragraph, citing REQUIREMENT n>

**Tests:** <test file and what it covers, or why none is needed>

**Verification:** <commands run, with output>

**Ready for the next step?** <specific question, or anything ambiguous>
```
