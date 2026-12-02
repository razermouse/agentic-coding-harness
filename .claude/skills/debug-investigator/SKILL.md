---
name: debug-investigator
description: 'Investigates a bug: reproduces it in the real output, isolates the cause, and proposes a fix with evidence — without guessing. Use when something is broken and the cause is not obvious.'
---
# Debug Investigator

Find the actual cause. Do not pattern-match to a plausible one.

## First: reproduce it in the real output

The built or running output is the truth; the source is a claim about it.

Run the failing test, script or build (commands in
`.claude/rules/verification.md`) and look at what it actually produced: the
output, the log, the built files (`grep -rn "<the thing>" dist/` for a
static site).

If you can't see the bug in the output, you haven't reproduced it. Say so
rather than reasoning forward from the source.

## Common causes, roughly by frequency

<!-- Replace with this project's real history as it accumulates. Each entry
     that keeps recurring is a candidate for a hook or a test. -->

1. **Two copies of one fact** — a value retyped inline instead of read from
   its data module, so it's right in one place and stale in another.
2. **A twin that wasn't changed** — the other locale, the mobile variant, the
   server half of a client change, the redirect after a move.
3. **Stale build or cache** — the fix is in the source but not in what's
   being served.
4. **A config or env var that differs between environments** — works locally,
   fails on the preview/production build.
5. **A check that silently matched nothing** — a test or script that "passed"
   because it read zero files.

## Method

1. **State the symptom precisely** — which URL, input, environment; what is
   seen versus expected.
2. **Bisect the pipeline**: is it wrong in the source, in the build output, or
   only at runtime? Each answer eliminates whole classes of cause.
3. **Read the actual file.** Don't infer content from a filename.
4. **Confirm the cause before proposing a fix** — reproduce, change one
   thing, re-verify.
5. **Write the regression test** that fails without the fix (propose it; the
   fix itself goes through a task file unless the owner says otherwise).

## Honesty

- If a measurement looks impossible, it's wrong. Fix the measurement first.
- Distinguish "I verified this" from "this should be true."
- If the bug is in another session's in-flight work, say so and stop rather
  than editing across the boundary.

## Output

- **Symptom** — what a user sees, where
- **Cause** — the specific `file:line`, with the evidence that proves it
- **Blast radius** — what else shares this cause
- **Fix** — proposed, with the test that proves it and how to verify it
