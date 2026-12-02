# Verification

What can be checked, with which command, and what still needs a human. This
is the **only** file that names the project's check commands: agents and
skills point here. Never cite or run a command that isn't listed. If you need
one that doesn't exist, say so and propose adding it.

## Commands that exist

<!-- Keep this table in sync with the project's real tooling. -->

| Command | What it proves |
| ------- | -------------- |
{{VERIFICATION_TABLE}}
| `.claude/hooks/test-hooks.sh` | Every hook blocks what it should and allows the rest |

## The done gate

A change is done only when this passes and its output is pasted:

```bash
{{DONE_GATE}}
```

If the project has a slower suite (e2e, integration against real services),
also run it when the change touches what it covers. Run the tests that assert
what you changed, not only the ones you judge related. When a test fails,
capture its name and output before re-running.

## What CI runs

<!-- Describe what CI enforces, or write "There is no CI; the local done gate
     is the only gate." Don't let this section claim checks that don't run. -->

## What needs a human

- Visual review of anything a user sees, on a preview or real device
- Real-device and screen-reader checks
- Copy and content accuracy
- Anything touching production data, DNS or billing
