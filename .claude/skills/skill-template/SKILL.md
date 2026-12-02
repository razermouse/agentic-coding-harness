---
name: skill-template
description: 'Template and guide for writing a new Claude Code skill for this project — frontmatter, project context, iron-rules reference, steps, anti-patterns and output format.'
---
# Skill Template

Use this to write a new skill in `.claude/skills/<name>/SKILL.md`. A skill
runs inline in the current session's model; if the work must run on a
specific model, wrap it in an agent under `.claude/agents/` and add a command
that dispatches to it ([`AGENTS_TOPOLOGY.md`](../../AGENTS_TOPOLOGY.md)).

## Before writing

1. Check `.claude/skills/` for an existing skill that already covers it.
2. Read `CLAUDE.md` and `.claude/rules/` — the new skill must point to them,
   not restate them.
3. Collect two or three real examples of the task from this project's
   history (task files, PRs). Write the skill from those, not from theory.

## Template

````markdown
---
name: <kebab-case-name>
description: '<What it does and when to use it, in one or two sentences. This is what Claude reads to decide whether to load the skill — name the trigger situations.>'
# disable-model-invocation: true   # uncomment for skills only a person should start (shipping, deploys)
---
# <Title>

<One paragraph: what this skill produces and for whom.>

## When to use

| Situation | Use this skill? |
|-----------|-----------------|
| <situation> | ✅ |
| <near-miss situation> | ❌ — use <other skill> |

## Before you begin

1. Read `CLAUDE.md` — § Iron rules apply to everything this skill produces.
2. Read `.claude/rules/<relevant>.md`.
3. Read <the spec in docs/ for this area>.

## Steps

1. <concrete step, with exact commands from .claude/rules/verification.md>
2. ...

## Anti-patterns

- ❌ <a mistake this project has actually made, and what to do instead>

## Output

```
<exact format of what the skill returns>
```
````

## Guidelines

- **Point, don't copy.** Reference `CLAUDE.md` § Iron rules and the rules
  files instead of pasting rules into the skill. Copies drift.
- **Only real commands.** Every command must appear in
  `.claude/rules/verification.md`.
- **Specific over generic.** "Run the e2e specs that cover the changed page"
  beats "make sure it works".
- **Anti-patterns from history.** Each ❌ should be something that actually
  went wrong, so the skill encodes the lesson.
- **State the mode.** If the skill can modify files, say when it may (after
  approval) and when it is report-only (when run by a reviewer agent).
- Keep it under ~200 lines. Move long reference material into a sibling file
  in the skill's folder and link it.
