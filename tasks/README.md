# Tasks

One file per unit of work, in the format of [`_TEMPLATE.md`](./_TEMPLATE.md).
Files are named `<type>-<slug>.md`, where `<type>` is the branch prefix
(`feat-`, `fix-`, `chore-`, `docs-`, `content-`, `refactor-`); the work's
branch is `<type>/<slug>`.

## Folders

A task file lives in the folder that matches its Status.

| Folder | Status |
| ------ | ------ |
| `draft/` | `Draft — awaiting {{OWNER}}'s approval` |
| `approved/` | `Ready` |
| `blocked/` | `Blocked: <reason>` |
| `in-progress/` | `In progress` |
| `completed/` | `Done` or `Cancelled: <reason>` |

A Status change moves the file to its folder **in the same commit**, and
fixes every link to it. `Deferred: <reason>` tasks stay where they are, with
the Status line saying so. `tasks/` itself holds only this README and the
template.

## Working through a task

Commands and agents: [`../.claude/AGENTS_TOPOLOGY.md`](../.claude/AGENTS_TOPOLOGY.md).

1. **Draft.** `/author-task <item>` writes the file to `draft/`. Nothing is
   built from a Draft.
2. **Review the task file.** `/review-task tasks/draft/<file>.md` from a
   fresh session. Report-only; it ends with a `Reviewed:` line (the Process
   CI check requires that line, dated, in the task file a PR names). The
   session fills in `fixed:` and `left:`, proposes the line and any fixes to
   {{OWNER}}, and adds it to NOTES once approved.
3. **Approve.** {{OWNER}} approves the file or asks for changes. The
   approving session sets `Ready` (or `Blocked`) and moves the file, on a
   topic branch. Approving a task doesn't approve any other change.
4. **Implement.** Once every `Depends on` task is `Done`:
   `/code-task tasks/approved/<file>.md`. Its first commit, on the task's own
   branch, sets `In progress` and moves the file to `in-progress/`.
5. **Review the code.** `/review-code <changed paths>` from a fresh session,
   plus `/review-security <target>` for anything in
   `.claude/rules/security.md` § Needs `/review-security`.
6. **Ship.** `/ship-task tasks/in-progress/<file>.md` commits, pushes and
   (when asked) opens the PR, asking before each step. It never merges.
7. **Merge and close out.** {{OWNER}} merges. Then, on a close-out branch:
   set `Done`, append `Committed: <sha>` to NOTES, move the file to
   `completed/`, and fix links.

## Status conventions

- **Draft — awaiting {{OWNER}}'s approval** — written, not approved; no work starts
- **Ready** — approved and dependencies satisfied; can be picked up
- **Blocked: \<reason>** — waiting on another task or input; the reason names it
- **Deferred: \<reason>** — needs an external input; file stays in place
- **In progress** — actively being worked
- **Done** — merged; SHA recorded in NOTES
- **Cancelled: \<reason>** — decided against; kept in `completed/` for history

Any Status can carry a short note: `Ready — approved by {{OWNER}} 2026-01-15`.

## Index

| Task | Folder | Status |
| ---- | ------ | ------ |
