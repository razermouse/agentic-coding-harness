---
description: REPORT-ONLY security review via reviewer-security (Opus 5.5)
argument-hint: <paths, branch, or task file>
---

Invoke the `reviewer-security` agent (model: `claude-opus-5-5`) with the
Agent tool. Pass it this prompt:

> Confirm with the orchestrator that this work wasn't written in your
> session; if it was, refuse.
>
> Before reading the change, write down which controls from
> `.claude/rules/security.md` (and the project's security doc in `docs/`, if
> any) should apply to it. Then load
> `.claude/skills/security-reviewer/SKILL.md` and review: $ARGUMENTS
>
> REPORT-ONLY. Never print a secret value. Return findings per the skill,
> including "Missing-things findings".
