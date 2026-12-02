---
description: Implement an approved task file via the coder agent (Sonnet 5.5)
argument-hint: <tasks/<folder>/<file>.md>
---

Invoke the `coder` agent (model: `claude-sonnet-5-5`) with the Agent tool.
Pass it this prompt:

> Load `.claude/skills/implement-it/SKILL.md` and implement: $ARGUMENTS
>
> Refuse if the task file is missing or not approved. Read the task, its
> linked docs, `CLAUDE.md` and `.claude/rules/` before writing. List your
> constraints and the files you expect to touch, then wait for the owner's
> go-ahead.
>
> Never edit on a protected branch. Change only what the task's REQUIREMENTS
> name. Stop and ask before anything on the "needs approval every time" list
> in `.claude/rules/working-rules.md`. Make nothing up.
>
> Run the done gate in `.claude/rules/verification.md` and paste the output.
> If a check can't run, say so; never describe intended behavior as observed.
> End with the hand-off line in `.claude/agents/coder.md`.
