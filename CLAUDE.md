# {{PROJECT_NAME}} — Rules for Claude Code

These rules are non-negotiable and override any default behavior.

1. **Never make anything up.** Do not invent content, facts, names, numbers,
   quotes, dates, packages, APIs or technical claims. If information is
   missing or unverified, say so and ask. Never claim something works without
   running it and showing the output.
2. **If anything is unclear, ask.** When a request is ambiguous, incomplete,
   or conflicts with existing docs, stop and ask {{OWNER}} before proceeding.
   Do not guess at intent.
3. **No changes without explicit approval.** Do not create, edit, delete,
   commit, push, merge or deploy anything until {{OWNER}} has approved that
   specific change. Proposing is fine; acting is not. Approval for one change
   does not carry over to another.
4. **Task files govern all work.** Every unit of work is defined by a task
   file in `tasks/` following `tasks/_TEMPLATE.md`. Draft the task file first,
   get approval on it, then work only within its scope (`tasks/README.md`).

## What this project is

{{PROJECT_SUMMARY}}

<!-- Replace with 1–3 paragraphs: who it serves, what success looks like,
     and what the people using it need most. Every design decision is judged
     against this section, so make it concrete. -->

## Iron rules

Project-specific invariants. Every agent, skill and reviewer reads this table;
it is the one place a project's non-negotiables live.

| Rule | What it means |
| ---- | ------------- |
| _Example: Data-driven facts_ | _Phone, address and hours come from `src/lib/constants.ts`, never retyped inline._ |
| _Example: Accessibility_ | _WCAG 2.1 AA. Semantic HTML, alt text, 4.5:1 contrast, keyboard reachable._ |

<!-- Replace the examples. Keep each rule checkable by a reviewer reading a
     diff. If a rule can be checked by grep, add a hook for it (.claude/HOOKS.md). -->

## Stack and layout

{{STACK_SUMMARY}}

```
src/        application code
tests/      unit, integration and e2e tests
docs/       specs — the source of truth; code follows docs
tasks/      task files, one folder per Status (tasks/README.md)
.claude/    agents, commands, skills, hooks and rules for Claude Code
```

## Commands

The commands that exist are listed in
[`.claude/rules/verification.md`](.claude/rules/verification.md). Don't run
or cite a command that isn't there.

## Rules files

Short, imperative rules. Each bullet cites its source.

- [`.claude/rules/working-rules.md`](.claude/rules/working-rules.md): the
  four rules above as stop-points; task-file naming; `LESSONS.md`
- [`.claude/rules/architecture.md`](.claude/rules/architecture.md): module
  boundaries and structural invariants
- [`.claude/rules/code-style.md`](.claude/rules/code-style.md): naming,
  types at boundaries, structure (language specifics: the stack rules file)
- [`.claude/rules/devops.md`](.claude/rules/devops.md): branches, commits,
  PRs, merging, deploys
- [`.claude/rules/verification.md`](.claude/rules/verification.md): commands
  that exist, what each proves, what needs a human
- [`.claude/rules/security.md`](.claude/rules/security.md): secrets, input
  handling, dependencies, headers
<!-- init:rules -->

If a rules file and a doc disagree, report it to {{OWNER}}. Don't pick one.

## Agents and workflow

`/author-task` → `/review-task` → approval → `/code-task` → `/review-code`
[→ `/review-security`] → `/ship-task`. Agents, models and the independence
rule: [`.claude/AGENTS_TOPOLOGY.md`](.claude/AGENTS_TOPOLOGY.md). Hooks:
[`.claude/HOOKS.md`](.claude/HOOKS.md).

## When compacting

Always keep the four rules at the top of this file word for word, and the
Iron rules table.
