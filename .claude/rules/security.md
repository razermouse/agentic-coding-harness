# Security rules

Checks for every change, plus the higher-risk areas that need
`/review-security` before shipping.

## Secrets

- Secrets live in `.env` (gitignored) and the hosting provider's env store.
  `.env.example` lists every variable with a placeholder value and is the
  only env file committed.
- Never print, log, echo or paste a secret value, in code, output, a PR or a
  task file. Report a secret's location and type, never its value.
- **Never put a secret in a shell command.** A Bash permission rule is the
  command's text: approving a command with "don't ask again" writes it,
  secret included, into `.claude/settings.local.json`. Load secrets with
  `set -a; source .env; set +a` and run the script, or use an MCP tool. The
  `pre-secret-guard` hook blocks the common shapes ([`HOOKS.md`](../HOOKS.md)).
- To add a secret to `.env`, use an editor, not `echo`/`printf`.
- A secret that was committed or pushed is compromised: rotate it at the
  source first, then clean up.

## Input and output

- Validate every external input (form posts, API bodies, URL params, file
  imports, webhooks) with a schema at the boundary. Reject, don't coerce.
- Escape every interpolated value before it reaches HTML. Never build markup
  from strings with untrusted data.
- Verify webhook signatures. Never trust a client-side price, role or ID.
- Error messages and logs never include secrets, tokens or personal data.

## Dependencies

- No new dependency without a task asking for it. Verify it exists on the
  registry, check maintenance and license, pin a range, and justify it.
- Commit the lockfile with any dependency change.
- Run the package manager's audit after a dependency change.

## Headers and third parties

- Keep the baseline security headers in the hosting config
  (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`,
  `Permissions-Policy`). Never weaken one without a task.
- No new third-party script, font CDN, tracker or embed without a task. Each
  one is a supply-chain and privacy decision.

## Needs `/review-security` before shipping

- Forms, API routes or server endpoints
- Authentication, sessions or payments
- Env vars, secrets handling or deploy config
- Security headers, CSP, redirects
- Dependencies added or upgraded
- `.github/workflows/`
