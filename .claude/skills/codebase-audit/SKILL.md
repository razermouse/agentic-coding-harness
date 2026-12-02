---
name: codebase-audit
description: 'Audits the codebase directory-by-directory for iron-rule violations, logic bugs, dead code, error-handling gaps, security issues and missing tests. Report-only: findings become task files.'
---
# Codebase Audit

Systematically read the source, one directory at a time, and report what's
wrong. Report-only: every finding becomes a candidate task file, not a fix.

## Before you begin

1. Read `CLAUDE.md` — especially § Iron rules and § Stack and layout.
2. Read every file in `.claude/rules/`.
3. Read the architecture and security specs in `docs/`, if they exist.
4. List the source tree (`git ls-files`) and decide the audit order: pure
   logic and data first, then the layers that depend on it, UI last. Audit
   only what `$ARGUMENTS` names if it names something.

## Checklist (apply per file)

### Iron rules
- [ ] Every row of `CLAUDE.md` § Iron rules holds. Violations are Critical.
- [ ] Module boundaries in `.claude/rules/architecture.md` hold, including
      indirect imports and re-exports.

### Correctness
- [ ] Logic does what its name and its spec say; edge cases (empty, zero,
      max, missing, duplicate) handled
- [ ] Incomplete `switch`/`if` chains; unreachable branches
- [ ] Async errors awaited and handled; no floating promises
- [ ] Off-by-one, timezone and locale assumptions

### Error handling
- [ ] No swallowed errors (`catch {}`, ignored rejections)
- [ ] Errors carry context and reach the user or the log

### Security
- [ ] Inputs validated at the boundary with a schema
- [ ] Output escaped before it reaches HTML
- [ ] No secrets in source; `.env.example` lists every variable
- [ ] No new third-party origins outside the documented list

### Maintainability
- [ ] Dead code, commented-out code, unused exports
- [ ] Duplicated facts (a value retyped instead of imported)
- [ ] Naming and structure per `.claude/rules/code-style.md`

### Tests
- [ ] Every pure function has a unit test, including boundary values
- [ ] Tests assert behavior, not implementation details
- [ ] No test that can pass while reading zero inputs

## Severity

| Severity | Meaning |
| -------- | ------- |
| **Critical** | Violates an iron rule, loses data, or bypasses security |
| **High** | Incorrect behavior or data inconsistency |
| **Medium** | Wrong only under specific conditions |
| **Low** | Maintainability, naming, dead code |

## Output

For each finding:

```
### <n>. <one-line summary>
**Severity**: Critical | High | Medium | Low
**Category**: <checklist category>
**Where**: path/to/file.ts:42
**Evidence**: <the code, quoted>
**Why it matters**: <consequence>
**Suggested fix**: <description only>
```

End with a summary table (counts per severity per directory) and the top
three themes. Offer to turn the Critical and High findings into task files
with `/author-task`.
