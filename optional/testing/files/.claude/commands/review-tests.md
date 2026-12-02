---
description: REPORT-ONLY triage of failing tests via reviewer-fast (Haiku 5.5)
argument-hint: <failing test paths or names>
---

Invoke the `reviewer-fast` agent (model: `claude-haiku-5-5`) with the Agent
tool. Test triage is mechanical and parallelizes well. Pass it this prompt:

> Load `.claude/skills/test-reviewer/SKILL.md` and triage these failing
> tests: $ARGUMENTS
>
> Re-run them with the commands in `.claude/rules/verification.md` and read
> the surrounding source. Give one verdict per test with evidence. REPORT-ONLY:
> do not Edit or Write. For REAL BUG, locate the bug but don't propose the
> fix. Defer unconfirmed OBSOLETE verdicts to `reviewer-deep`.

A REAL BUG becomes a `fix-` task via `/author-task`; an OBSOLETE test whose
removal leaves a gap goes to `reviewer-deep` for what should replace it.
