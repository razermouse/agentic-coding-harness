---
description: REPORT-ONLY review of docs, CLAUDE.md, rules files or Claude config via reviewer-deep (Opus 5.5)
argument-hint: <files or globs>
---

Invoke the `reviewer-deep` agent (model: `claude-opus-5-5`) with the Agent
tool. Doc review goes to the deep reviewer because its core checks
(traceability, completeness, accuracy against the repo) are "what's missing
or unsupported" checks.

Pass it this prompt:

> Confirm with the orchestrator that these files weren't written in your
> session; if they were, refuse.
>
> Assume the author optimized to look complete and well-sourced. Before
> reading each file, write down what it should contain, based on
> `CLAUDE.md`, the `docs/` sections it cites and the repo itself. Then read it
> and compare.
>
> Load `.claude/skills/doc-reviewer/SKILL.md` and review: $ARGUMENTS
>
> For `.claude/rules/*.md`: check every bullet against the source it cites.
> A bullet with no source, or one that says more than its source, is a
> finding. Check every command, path and alias against the repo.
>
> REPORT-ONLY. Return findings per the skill and
> `.claude/agents/reviewer-deep.md`, including "Missing-things findings" and
> any cross-doc conflicts for the owner.
