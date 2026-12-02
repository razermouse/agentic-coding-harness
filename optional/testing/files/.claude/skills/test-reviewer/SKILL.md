---
name: test-reviewer
description: 'Triages failing tests into STALE TEST / REAL BUG / INFRA SKIP / OBSOLETE TEST with evidence for each. Report-only when run by a reviewer agent; proposes fixes otherwise.'
---
# Test Reviewer

Classify every failing test before anyone changes code or tests.

## Steps

1. Run the failing tests and capture the full output **before** re-running
   (artifacts like `test-results/` are wiped by the next run).
2. For each failure, read the test, the code under test and `git log -p` for
   both since the test last passed.
3. Give exactly one verdict:

| Verdict | Meaning | Who acts |
| ------- | ------- | -------- |
| **REAL BUG** | The code is wrong; the test is right | `coder`, via a `fix-` task |
| **STALE TEST** | Behavior changed on purpose (task or spec says so); the test wasn't updated | update the test, citing the task |
| **INFRA SKIP** | Environment, network, browser or timing — not the code | fix the infra; never mask with retries |
| **OBSOLETE TEST** | Tests something that no longer exists | delete — only after confirming the behavior is covered elsewhere |

4. A STALE verdict needs the task or doc that changed the behavior. Without
   one, it's a REAL BUG until the owner says otherwise.

## Output

```
| Test | Verdict | Evidence (file:line, commit) | Next step |
|------|---------|------------------------------|-----------|
```

For REAL BUG, name the file and approximate line of the bug; don't fix it.
Mark an OBSOLETE verdict ⚠️ if you can't confirm coverage elsewhere, and
defer it to `reviewer-deep`.
