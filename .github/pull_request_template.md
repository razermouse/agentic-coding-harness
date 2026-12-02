<!-- The Process check reads the Task line. Use the `no-task` label instead
     for ad-hoc work with no task file (a typo, a one-line fix). -->

Task: tasks/<folder>/<file>.md

## Summary

What this PR does, in one sentence.

## Why

The problem it solves or the value it adds.

## Approach

Key decisions worth calling out for the reviewer, and anything touching CI,
security headers or dependencies with its security reasoning.

## Verification

Done gate from `.claude/rules/verification.md` (paste the output):

```

```

- [ ] Tests added or updated for the change
- [ ] Manual checks from `verification.md` § What needs a human, listed here

## Reviews

- `/review-task`: <Reviewed: line from the task's NOTES>
- `/review-code`: <verdict; Critical/High resolved>
- `/review-security`: <verdict, or "not needed" and why>

## Checklist

- [ ] No new dependency (or justified under Approach)
- [ ] No secrets in the diff
- [ ] Docs updated if behavior changed
