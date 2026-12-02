---
description: Write or revise a doc in docs/, CLAUDE.md or .claude/rules/ via the docs-author agent (Opus 5.5)
argument-hint: <what to write or change>
---

Invoke the `docs-author` agent (model: `claude-opus-5-5`) with the Agent tool.
Pass it this prompt:

> Author or revise the following documentation: $ARGUMENTS
>
> Read `CLAUDE.md` and the relevant existing docs first. Follow the
> spec-driven law: a durable rule goes into the doc first; note separately
> whether it should be distilled into `.claude/rules/`. Bump the doc's version
> line and add a change note for any material edit. Make nothing up. Write no
> code. End with the hand-off line in `.claude/agents/docs-author.md`.

Don't draft inline. Authoring runs inside the model-pinned agent.
