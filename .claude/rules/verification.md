# Verification

What can be checked, with which command, and what still needs a human. Never
cite or run a command that isn't listed here. If you need one that doesn't
exist, say so and propose adding it.

## Commands that exist

<!-- Keep this table in sync with package.json scripts. init.sh fills it for
     the Astro stack; for any other stack, replace the rows. -->

| Command | What it proves |
| ------- | -------------- |
| `{{RUN}} lint` | ESLint finds no problems (zero warnings) |
| `{{RUN}} typecheck` | TypeScript compiles in strict mode |
| `{{RUN}} format:check` | Prettier formatting is clean |
| `{{RUN}} test` | Unit and integration tests pass |
| `{{RUN}} build` | The production build succeeds |
| `{{RUN}} test:e2e` | Browser tests pass (slow; run when the change touches a covered surface) |
| `.claude/hooks/test-hooks.sh` | Every hook blocks what it should and allows the rest |

## The done gate

A change is done only when all of these pass and their output is pasted:

```bash
{{RUN}} lint && {{RUN}} typecheck && {{RUN}} test && {{RUN}} build
```

Add `{{RUN}} test:e2e` when the change touches a page or flow the e2e suite
covers. Run the specs that assert what you changed, not only the ones you
judge related. When a test fails, capture its name and output before
re-running.

## What CI runs

<!-- Describe what CI enforces, or write "There is no CI; the local done gate
     is the only gate." Don't let this section claim checks that don't run. -->

## What needs a human

- Visual review of layout and design on a preview deploy
- Real-device and screen-reader checks
- Copy and content accuracy
- Anything touching production data, DNS or billing
