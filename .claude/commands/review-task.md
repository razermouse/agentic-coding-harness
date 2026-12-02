---
description: REPORT-ONLY review of a task file via reviewer-deep (Opus 5.5)
argument-hint: <tasks/<folder>/<file>.md>
---

Invoke the `reviewer-deep` agent (model: `claude-opus-5-5`) with the Agent
tool. Task-file review goes to the deep reviewer because the most valuable
check, "what is missing?", means re-deriving what the task should contain
([`AGENTS_TOPOLOGY.md`](../AGENTS_TOPOLOGY.md)).

Pass it this prompt:

> Confirm with the orchestrator that this task file was not written in the
> session you're running in. If it was, refuse.
>
> Assume the author optimized to look complete. Your job is to find what's
> missing, contradicted, unsourced or unjustified.
>
> Before reading the task file end to end, write down your own rubric from
> `CLAUDE.md`, `.claude/rules/`, `tasks/_TEMPLATE.md`, `tasks/README.md` and
> the docs the task touches. Only then read the file and compare.
>
> Load `.claude/skills/review-task-file/SKILL.md` and apply it to: $ARGUMENTS
>
> REPORT-ONLY: do not Edit or Write any file. Return findings in the format
> in `.claude/agents/reviewer-deep.md`, including "Missing-things findings",
> and end with the `Reviewed:` line the skill describes.

When the report comes back, fill in the `fixed:` and `left:` parts of its
`Reviewed:` line. Propose the line to the owner together with any fixes, and
add it to the task file's NOTES only once they approve.
