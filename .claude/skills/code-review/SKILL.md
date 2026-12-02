---
name: code-review
description: 'Structured code review in two tiers: a mechanical pass (run lint/typecheck, grep for iron-rule breaches, style) and a completeness pass (intent, architecture, missing tests, scope). Report-only.'
---
# Code Review

Review a change against the task that asked for it, `CLAUDE.md` § Iron rules
and `.claude/rules/`. Two tiers: `/review-code` runs the mechanical tier in
`reviewer-fast` and the completeness tier in `reviewer-deep`. Report-only.

## Before you begin

1. Identify the change: `git diff <base>...HEAD --stat`, then the full diff.
2. Read the task file the change implements (its REQUIREMENTS, NON-GOALS and
   DONE WHEN are the contract).
3. Read `CLAUDE.md` § Iron rules and the `.claude/rules/` files for the area.
4. Read the spec in `docs/` for the area.

## Tier 1 — Mechanical

Run the lint and type-check commands from `.claude/rules/verification.md`
and paste the output.

Then check the changed files:

- [ ] **Greppable iron rules.** For each row of § Iron rules that a text
      search can check, grep the changed files and report every hit.
- [ ] **Types.** No type escape hatch (`any`, `@ts-ignore`,
      `# type: ignore`, `cast`) without a why-comment; no unchecked casts
      at trust boundaries.
- [ ] **Style.** Naming, imports, structure per `code-style.md` and the
      stack's rules file.
- [ ] **Dead code.** No commented-out code, unused imports, debug prints,
      or TODO without a link.
- [ ] **Facts.** No value retyped that belongs in the data module.

## Tier 2 — Completeness

Before reading the diff end to end, write down what a correct implementation
of the task must contain. Then compare.

- [ ] **Requirements.** Every REQUIREMENT is implemented; every DONE WHEN
      item is satisfied and evidenced.
- [ ] **Scope.** Nothing outside REQUIREMENTS; NON-GOALS respected.
- [ ] **Iron rules in depth.** Indirect violations a grep can't see (import
      chains, computed values, new routes that bypass a rule).
- [ ] **Architecture.** Boundaries in `architecture.md` hold; new module
      boundaries have an interface with a contract comment.
- [ ] **Error paths.** Failures handled and surfaced with context.
- [ ] **Tests.** Every new pure function has a unit test with boundary
      values; user-visible flows have e2e coverage if the task asks for it;
      tests would fail without the change.
- [ ] **Security.** If the diff touches a surface in `security.md` § Needs
      `/review-security`, say so and recommend that review.
- [ ] **Docs.** If behavior changed, the spec in `docs/` changed first.
- [ ] **Verification honesty.** The done gate was run and its output is
      shown; no "should work".

## Output

Use the findings format of the agent running this skill
(`.claude/agents/reviewer-fast.md` or `reviewer-deep.md`). Each finding:

```
1. <summary>
   - **Where:** path:line
   - **What:** <issue>
   - **Rule:** <CLAUDE.md § Iron rules row / .claude/rules/… § … / task REQUIREMENT n>
   - **Suggested fix:** <description only>
```

Paste the lint and typecheck output verbatim, or write "clean".
