# Agent topology

The five model-pinned agents in [`agents/`](agents/), the commands that
dispatch to them, and why work is split this way.

## The agents

| Agent | Model | Role | Tools |
| ----- | ----- | ---- | ----- |
| [`docs-author`](agents/docs-author.md) | `claude-opus-5-5` | Task files, `docs/`, `CLAUDE.md`, `.claude/` | Read, Write, Edit, Glob, Grep, Bash, WebFetch |
| [`coder`](agents/coder.md) | `claude-sonnet-5-5` | Implements approved task files: code, tests, fixtures | Read, Write, Edit, Glob, Grep, Bash |
| [`reviewer-fast`](agents/reviewer-fast.md) | `claude-haiku-5-5` | Mechanical REPORT-ONLY review: lint, types, greppable iron rules, dead code, test triage | Read, Glob, Grep, Bash |
| [`reviewer-deep`](agents/reviewer-deep.md) | `claude-opus-5-5` | Completeness REPORT-ONLY review: task files, docs, second pass of code review | Read, Glob, Grep, Bash |
| [`reviewer-security`](agents/reviewer-security.md) | `claude-opus-5-5` | Security REPORT-ONLY review | Read, Glob, Grep, Bash |

Model pins use explicit model IDs, not family shorthand, so the routing is
known and doesn't shift when a family alias moves. When a new model
generation ships, update the IDs here and in each agent's frontmatter
together.

Reviewers have no Write/Edit tool, and
[`hooks/pre-reviewer-readonly.py`](hooks/pre-reviewer-readonly.py) blocks
their Bash calls that would write.

## The workflow

| Step | Command | Runs |
| ---- | ------- | ---- |
| 1. Draft a task | `/author-task <item>` | `docs-author` + `task-creator` skill |
| 2. Review the task | `/review-task <file>` | `reviewer-deep` + `review-task-file` skill |
| 3. Approve | (the owner) | Status → `Ready`, file → `approved/` |
| 4. Implement | `/code-task <file>` | `coder` + `implement-it` skill |
| 5. Review the code | `/review-code <paths>` | `reviewer-fast` → `reviewer-deep` + `code-review` skill |
| 5a. Security review | `/review-security <target>` | `reviewer-security` + `security-reviewer` skill |
| 6. Ship | `/ship-task <file>` | inline `ship-task` skill (person-started only) |
| 7. Merge and close out | (the owner) | merge on explicit approval; close-out via `/ship-task` |

Other commands and skills:

| Command / skill | Runs | Use |
| --------------- | ---- | --- |
| `/author-doc <what>` | `docs-author` | New or revised `docs/`, `CLAUDE.md`, rules |
| `/review-docs <files>` | `reviewer-deep` + `doc-reviewer` skill | Six-axis doc review with a reverse sweep |
| `/debug-investigator` | inline skill | Root-cause a bug with evidence |
| `/refactor-planner` | inline skill | Plan a refactor before touching code |
| `/codebase-audit` | inline skill | Directory-by-directory audit, report-only |
| `/code-explainer` | inline skill | Explain a file, module or flow |
| `/skill-template` | inline skill | Write a new skill for this project |

Inline skills run in the current session's model. To pin work to a model, it
has to run in an agent; a command is what dispatches it.

## Independence rule

AI reviewing AI needs a different model, a different prompt, or both — and
never the same session.

| Pairing | Independence |
| ------- | ------------ |
| `coder` (Sonnet) → `reviewer-fast` (Haiku) / `reviewer-deep` (Opus) | Cross-family: different weights and prompt |
| `docs-author` (Opus) → `reviewer-fast` (Haiku) | Cross-family |
| `docs-author` (Opus) → `reviewer-deep` / `reviewer-security` (Opus), **fresh session** | Same family: prompt diversity and adversarial framing only — weaker |
| Any author → any reviewer, **same session** | ❌ Refuse; run the review from a fresh session |

So: always run `/review-*` from a fresh session. For docs and task files it's
the main independence guarantee left.

## Why this shape

1. **Skills can't be model-pinned.** A skill runs in whatever model the
   session uses; agents can pin one.
2. **Pay for the strong model where mistakes are expensive.** Task files are
   short and decide what gets built, so their review goes straight to Opus.
   High-volume mechanical checks go to Haiku.
3. **Re-derive before reading.** Deep reviewers write down what a correct
   artifact contains before they read it, so they find what's absent instead
   of anchoring on what's there.
4. **REPORT-ONLY keeps the owner in control.** Reviewers surface findings;
   the owner decides what to act on and what to merge.
5. **Docs before code.** `docs-author` lands the spec change, then `coder`
   implements it, so the spec stays the source of truth.
