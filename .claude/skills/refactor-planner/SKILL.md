---
name: refactor-planner
description: 'Plans a safe refactor before any code changes: dependency analysis, test-coverage check, blast radius, incremental steps, and iron-rule preservation. Produces a plan for a task file, not code.'
---
# Refactor Planner

A refactor changes structure without changing behavior. This skill produces a
plan that proves that, step by step. It writes no code.

## Before you begin

1. Read `CLAUDE.md` § Iron rules and `.claude/rules/architecture.md`. A
   refactor that "tidies" its way across an iron rule is a regression.
2. Read the spec in `docs/` for the area. If the refactor implies a spec
   change, that's a doc change first (spec-driven law).

## Steps

1. **Define the target.** What structure exists now, what structure is
   wanted, and why — in one paragraph. "Cleaner" isn't a why.
2. **Map dependencies.** Grep for every importer and caller of what's moving.
   List them with paths. Note dynamic references (string keys, config,
   routes) that a grep for imports misses.
3. **Check coverage.** For each behavior the refactor touches, name the test
   that pins it, with `file:line`. Where none exists, the first step of the
   plan is to write a characterization test that pins the *current* behavior,
   including its boundary values.
4. **Size the blast radius.** Files touched, public interfaces changed, data
   shapes changed (persisted data needs a migration path), and anything
   outside this repo that depends on the shape.
5. **Sequence incrementally.** Each step leaves the done gate green and is a
   separate commit. Prefer expand → migrate callers → contract over a big
   bang.
6. **List what must not change.** The iron rules and observable behaviors
   that each step re-verifies.

## Known trap

A test pinned with `it.fails` (or similar) asserts a bug *is still present*.
A refactor that incidentally fixes one turns the suite red. That is correct:
promote the assertion and delete the pin, and say so in the plan.

## Output

```
## Refactor plan — <name>

**Why:** <one paragraph>

**Dependencies:** <list of path — how it depends>

**Coverage**
| Behavior | Pinned by | Gap? |
|----------|-----------|------|

**Blast radius:** <files, interfaces, data shapes, external dependents>

**Steps** (each leaves `{{RUN}} lint && {{RUN}} typecheck && {{RUN}} test` green)
1. <step> — verify: <how>

**Must not change**
- [ ] <iron rule / behavior>

**Open questions for the owner**
- <decision the plan can't make>
```

Hand the plan to `/author-task` to become a task file.
