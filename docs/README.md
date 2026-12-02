# Docs

Specs for {{PROJECT_NAME}}. **Docs are the source of truth: code follows
docs.** A behavior change starts with a doc change, committed first
(`.claude/rules/devops.md` § Commits).

Number docs by topic so they sort and can be cited briefly (`docs/02 §
Rendering`). Suggested set — create each when it's first needed, not before:

| Doc | Covers |
| --- | ------ |
| `01-project-charter.md` | Purpose, audiences, goals, non-goals |
| `02-architecture.md` | Modules, boundaries, data flow, rendering |
| `03-tech-stack.md` | Choices and why |
| `04-design-system.md` | Tokens, typography, components |
| `05-content.md` | Voice, tone, where facts live |
| `06-security.md` | Threat model, controls, secret handling, what to do on a leak |
| `07-testing.md` | Test layers, what each proves |
| `08-devops.md` | Branches, environments, deploys, rollback |

Each doc starts with a version line (`> **Version:** 1.0 — 2026-01-15`) and
ends with a change log. Bump the version on any material edit.

`.claude/rules/` files distill these docs into short imperative bullets that
cite their source.

## Index

| Doc | Version | Summary |
| --- | ------- | ------- |
