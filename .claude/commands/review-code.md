---
description: Two-pass REPORT-ONLY code review — reviewer-fast (Haiku 5.5, mechanical) then reviewer-deep (Opus 5.5, completeness)
argument-hint: <changed paths, branch, or task file>
---

Run both passes in order. Each emits findings independently.

## Pass 1 — `reviewer-fast` (Haiku 5.5)

Invoke the `reviewer-fast` agent (model: `claude-haiku-5-5`) with the Agent
tool. Pass it this prompt:

> Confirm with the orchestrator what wrote the code under review. If it was
> a Haiku model or your own session, refuse and route to `reviewer-deep`.
>
> Load `.claude/skills/code-review/SKILL.md` and apply only its
> **mechanical** checks to: $ARGUMENTS
>
> Run the lint and type-check commands in `.claude/rules/verification.md`
> and report every finding. Grep
> the changed files for every iron rule in `CLAUDE.md` that a text search can
> check. Skip completeness, architecture and intent; list those questions
> under "Deferred to reviewer-deep".
>
> REPORT-ONLY. Return findings per `.claude/agents/reviewer-fast.md`.

## Pass 2 — `reviewer-deep` (Opus 5.5)

After the fast pass returns, invoke the `reviewer-deep` agent (model:
`claude-opus-5-5`) with the Agent tool. Pass it this prompt, with the fast
pass's "Deferred" list appended:

> Confirm with the orchestrator that this code wasn't written in your
> session. If it was, refuse.
>
> Assume the author optimized to make the diff look complete. Before reading
> the diff, derive from the task file, `CLAUDE.md`, `.claude/rules/` and the
> relevant `docs/` what a correct implementation must contain. Write that
> rubric down, then read the diff and compare.
>
> Load `.claude/skills/code-review/SKILL.md` (and
> `.claude/skills/security-reviewer/SKILL.md` if the change touches anything
> in `.claude/rules/security.md` § Needs `/review-security`). Apply the
> **completeness** checks to: $ARGUMENTS
>
> Resolve every item on the fast pass's Deferred list. REPORT-ONLY. Return
> findings per `.claude/agents/reviewer-deep.md`, including
> "Missing-things findings".

The deep pass gates the "ready for sign-off" hand-off. The owner decides what
to act on.
