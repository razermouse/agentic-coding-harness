# Security scanning

Two scanners run in `.github/workflows/security.yml` on every PR and every
push to `main`. They back up the rules in [`security.md`](./security.md) and
the done gate; they don't replace `/review-security`.

| Tool | Finds | Doesn't find |
| ---- | ----- | ------------ |
| **Trivy** (`trivy fs`) | Dependencies with known HIGH/CRITICAL vulnerabilities, read from lockfiles; secrets committed to tracked files | Untracked files such as `.env` (CI never sees them); logic flaws |
| **Opengrep** (`.github/scripts/opengrep.sh`) | Code patterns: command/SQL injection, XSS sinks, `eval`, `pickle`, `shell=True` and more, in Python, JavaScript and TypeScript | Anything its rules don't describe; data-flow bugs across files |

Linters overlap on purpose: Ruff's `S` rules (Python) and
`eslint-plugin-security` (Astro stack) catch many of the same patterns at
edit time.

## Running them locally

- Opengrep: `.github/scripts/opengrep.sh` (downloads the pinned binary and
  rules into `~/.cache/opengrep-harness` on first run, checking the digest).
- Trivy, if installed: `trivy fs --scanners vuln,secret --severity HIGH,CRITICAL .`

Both are read-only and on the reviewer allowlist.

## When a scan fails

1. Fix the cause: upgrade or override the dependency, remove the secret,
   rewrite the code. A committed secret is compromised: rotate it first
   ([`security.md`](./security.md) § Secrets).
2. If a finding is a false positive or can't be fixed yet, suppress it only
   with {{OWNER}}'s approval, and say why where you suppress it:
   - Trivy: add the ID to `.trivyignore` with a comment (why, who, revisit date).
   - Opengrep: `# nosemgrep: <rule-id>` (or `// nosemgrep: <rule-id>`) on the
     line, followed by the reason.
3. Never weaken the workflow (severity, exit code, pins) to get a PR green.

## Pins

The Trivy action is pinned by commit, and the Trivy and Opengrep binaries
and the rule set by version or commit. Dependabot updates the action; bump
the Trivy `version:` and the pins in `opengrep.sh` by hand, with a task.
