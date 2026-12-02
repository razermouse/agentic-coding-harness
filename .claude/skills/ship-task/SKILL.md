---
name: ship-task
description: 'Ships finished, reviewed work: confirms the review gate, commits, pushes and (when asked) opens a PR — asking the owner before each step. Never merges and never deletes a branch.'
disable-model-invocation: true
---
# Ship Task

Take finished work from "reviewed" to "pushed and ready for the owner",
asking before each step. Started only by a person typing `/ship-task`.

**This skill never merges and never deletes a branch.** Merging into a
protected branch happens only on the owner's explicit instruction for that
merge; branches are kept for review and for anyone who needs them.

## Before you begin

1. Read `.claude/rules/devops.md`.
2. Confirm you're on the task's branch, not a protected one.
3. **Review gate (hard):** confirm a `/review-code` pass exists for this
   branch's changes with no unresolved Critical or High findings — plus a
   `/review-security` pass if the diff touches anything in
   `.claude/rules/security.md` § Needs `/review-security`. If not, **refuse**
   and say which review to run first.
4. Run the done gate in `.claude/rules/verification.md` and paste the
   output, plus any slower suite that covers the change.

## Steps (ask before each)

### 1. Commit

Show `git status` and a summary of the diff. Propose commits — one logical
change each, Conventional Commits messages that explain why. Commit only what
the owner approves.

### 2. Push

```bash
git push -u origin <branch>
```

Report the preview URL if the host builds one (needed for visual review).

### 3. Pull request (only if the owner asks)

Fill in `.github/pull_request_template.md` and pass it as the body. The
first line must be `Task: tasks/<folder>/<file>.md`, naming the task file:
the Process CI check fails the PR without it, or if that file isn't approved
and reviewed. For ad-hoc work with no task file, ask the owner before adding
the `no-task` label (`--label no-task`).

```bash
gh pr create --base <base> --title "<type>(<scope>): <summary>" --body-file <filled-in template>
```

The title must be Conventional Commits too: a squash merge uses it as the
commit message. After opening, report the CI status (`gh pr checks`).

### 4. Stop

Report the branch, commits, PR URL (if any) and preview URL. Then stop.
Merging and closing out the task file are separate steps the owner starts.

## Close-out (only when the owner says the work has merged)

On a branch of its own (`docs/close-out-<slug>`): set the task's Status to
`Done`, append `Committed: <merge sha>` to NOTES, `git mv` it to
`tasks/completed/`, fix every link to it, and commit. Push it and stop, as
above.

## Anti-patterns

- ❌ Skipping the review gate because the change "is small"
- ❌ `gh pr merge`, `--delete-branch`, `git branch -d/-D`, `git push --delete`
- ❌ `--no-verify` to get past a failing hook
- ❌ Force-pushing; roll forward with a revert instead
- ❌ Editing task content during close-out (Status, location, links only)
