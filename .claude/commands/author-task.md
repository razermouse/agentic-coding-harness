---
description: Draft a task file in tasks/draft/ via the docs-author agent (Opus 5.5)
argument-hint: <feature, fix, or work item>
---

Invoke the `docs-author` agent (model: `claude-opus-5-5`) with the Agent tool.
Pass it this prompt:

> Load `.claude/skills/task-creator/SKILL.md` and draft a task file for: $ARGUMENTS
>
> Read `CLAUDE.md`, every file in `.claude/rules/`, `tasks/_TEMPLATE.md` and
> `tasks/README.md` first. Verify every current-state claim against the
> filesystem, not the docs. Do not make anything up: if a fact, path, number
> or date has no source in the repo, mark it unknown and list it as a question
> for the owner.
>
> Leave the Status as `Draft — awaiting {{OWNER}}'s approval`. Put every
> undecided point in NOTES. Write no code. End with the hand-off line in
> `.claude/agents/docs-author.md`.

Don't draft the task inline. It has to run inside the model-pinned agent.
