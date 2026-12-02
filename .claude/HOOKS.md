# Hooks

Hooks are the mechanical backstop for the rules in `.claude/rules/`. They are
wired in [`settings.json`](settings.json) and configured in
[`hooks/config.sh`](hooks/config.sh).

## Two kinds

| Kind | Event | Exit | Effect |
| ---- | ----- | ---- | ------ |
| **Blocking** | PreToolUse | `2` | The tool call is refused; stderr is shown to Claude |
| **Advisory** | PostToolUse | `0` | Findings go to Claude through `additionalContext` (the `advise` helper). Plain stdout on exit 0 is *not* shown to the model |

A blocking hook should be right every time it fires: a guard that cries wolf
trains people to set the bypass permanently. Anything that needs judgment
(contrast, heading order, intent) belongs in `/review-code`, not in a hook.

## The hooks

| Hook | Kind | Guards |
| ---- | ---- | ------ |
| [`pre-branch-guard.sh`](hooks/pre-branch-guard.sh) | Blocking | File writes in this repo while on a protected branch (`PROTECTED_BRANCHES`, `GUARDED_PATHS`) |
| [`pre-secret-guard.sh`](hooks/pre-secret-guard.sh) | Blocking | Bash commands that carry a credential in their text, which "don't ask again" would persist into `settings.local.json` |
| [`pre-reviewer-readonly.py`](hooks/pre-reviewer-readonly.py) | Blocking | Bash calls from `reviewer-*` agents that aren't on a read-only allowlist |

Optional packs and the stack add more (listed below this line by `init.sh`).

## Conventions

- Every hook sources [`hooks/lib/parse_payload.sh`](hooks/lib/parse_payload.sh)
  and calls `bypass_check` first.
- `CLAUDE_HOOKS_BYPASS=1` disarms every hook for one command or session. Use
  it for an emergency, then remove it. Never leave it set.
- Hooks need `jq` (and `python3` for the reviewer guard).
- Every hook has cases in [`hooks/test-hooks.sh`](hooks/test-hooks.sh) that
  assert it both blocks and allows. Packs add cases in `hooks/tests.d/`. Run
  the script after adding or changing a hook.

## Adding a hook

1. Write it in `hooks/`, sourcing `lib/parse_payload.sh`.
2. Wire it in `settings.json` under the right event and matcher.
3. Add both-way cases to `test-hooks.sh` (or `tests.d/<name>.sh`).
4. Add a row to the table above.
5. Cite the rule it enforces in its header comment.
