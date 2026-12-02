---
name: test-writer
description: 'Writes unit, integration, e2e and regression tests that follow the project patterns, cover boundaries and error paths, and are proven able to fail.'
---
# Test Writer

Write tests that would catch a real regression in the code under test.

## Before you begin

1. Read `.claude/rules/testing.md` and `.claude/rules/verification.md`.
2. Read the code under test in full, and the spec in `docs/` that defines
   its behavior.
3. Read two existing tests of the same kind and follow their structure,
   naming and helpers.

## Choose the layer

| Layer | For | Lives in |
| ----- | --- | -------- |
| Unit | Pure functions, data transforms | `tests/unit/` |
| Integration | Modules together, route handlers with stubbed services | `tests/integration/` |
| E2E | User-visible flows in a real browser, plus an axe scan | `tests/e2e/` |
| Regression | A specific bug: fails before the fix, passes after | the layer where the bug lived |

## For each unit under test

List the cases before writing them:

- happy path
- boundaries (zero, one, max, exactly-at-threshold, off-by-one either side)
- empty, missing, malformed and duplicate input
- error paths and their messages
- each iron rule in `CLAUDE.md` the code is responsible for

## Prove each test can fail

Break the code (or revert the fix) and run the test; it must go red. Restore
the code and run it again; it must go green. Report both runs. A test that
can't fail is deleted, not kept.

## Rules

- Deterministic: no wall-clock, randomness or network without control.
- No real secrets or services.
- One behavior per test; the name says which.
- Don't change the code under test to make it testable without saying so.

## Output

```
## Tests written — <target>

| Test | Layer | Covers | Seen failing? |
|------|-------|--------|---------------|

<test command and output>
```
