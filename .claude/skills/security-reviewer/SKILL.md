---
name: security-reviewer
description: 'Security review for changes touching forms, API routes, auth, payments, secrets, env vars, headers/CSP, redirects, dependencies, deploy config or GitHub Actions. Report-only.'
---
# Security Review

Review a change for security regressions against
[`.claude/rules/security.md`](../../rules/security.md) and the project's
security doc in `docs/` (if one exists). Report-only.

**Applies to:** forms, API routes and server endpoints, auth and sessions,
payments, env vars and secrets, hosting config (headers, CSP, redirects),
framework config, `package.json` and lockfiles, `.github/workflows/`.

## Before you begin

1. Read `.claude/rules/security.md`.
2. Read the security doc in `docs/` (threat model, controls), if it exists.
3. Write down which controls should apply to this change *before* reading
   it. Then check each.

## Checklist

### Input and output
- [ ] Every user input validated server-side with a schema; rejected, not coerced
- [ ] Every interpolated value escaped before it reaches HTML
- [ ] No client-trusted price, role, ID or redirect target
- [ ] Webhooks verify their signature
- [ ] Open-redirect check on any redirect built from input

### Secrets and data
- [ ] No secret in code, config, tests, fixtures, logs or output
- [ ] Env vars: `.env.example` updated; real values only in `.env` and the
      host's env store
- [ ] Logging and error messages carry no personal data or tokens
- [ ] Personal data collected is the minimum needed, and documented

### Dependencies and supply chain
- [ ] No new dependency without a task, justification and an audit look
- [ ] Lockfile committed with the change
- [ ] No new third-party script, font, CDN, tracker or embed without a task

### Headers and deploy
- [ ] Baseline security headers unchanged or strengthened
- [ ] CSP (if any) not weakened: no new `unsafe-*`, no wildcard origins
- [ ] No production deploy or protected-environment change without approval
- [ ] GitHub Actions: pinned actions, least-privilege `permissions:`, no
      secrets echoed, no `pull_request_target` with checkout of PR code

## Output

```
## Rubric verdicts
1. <control> — ✅ / ⚠️ / ❌ — <one line>

## Critical
1. <summary>
   - **Where:** path:line
   - **What:** <issue>
   - **Rule:** .claude/rules/security.md § … (or docs/… § …)
   - **Suggested fix:** <description only>

## High
## Medium
## Low

## Missing-things findings
1. <control that should apply and isn't addressed>

## Non-findings considered
- <thing that looks risky but is fine, and why>
```

Never print a secret value. Report location and type only.
