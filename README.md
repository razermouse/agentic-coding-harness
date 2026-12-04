# agentic-coding-harness

A Claude Code harness for any coding project — web apps, Python scripts,
CLIs, whatever you're building: rules, model-pinned agents, slash commands,
skills and tested hooks that put every change through a gated workflow
(task file → review → approval → implement → review → ship). Optional
stacks scaffold an Astro + Tailwind + Vercel site or a Python project; use
`--stack none` for anything else.

## Start a new project

```bash
gh repo create <owner>/<new-project> --template snps-steve/agentic-coding-harness --private --clone
cd <new-project>
./scripts/init.sh
```

`init.sh` asks for a name, summary, stack and packs (or takes them as flags,
see `./scripts/init.sh --help`). It then:

- copies the chosen stack and optional packs into place
- merges their hook wiring into `.claude/settings.json`
- fills the `{{PLACEHOLDERS}}`
- rewrites `origin` to use your SSH host alias (`--ssh-host`, default
  `github-personal`)
- points `core.hooksPath` at `.githooks/` (skip with `--no-git-hooks`)
- deletes itself, `optional/` and `stacks/`

Nothing is committed: review it, fill in `CLAUDE.md` § Iron rules, then commit.
In every later clone of the project, run `git config core.hooksPath .githooks`
once.

Requires `git`, `jq` and `python3`. The Astro stack also needs Node 22+ and
pnpm (or npm with `--pm npm`); the Python stack needs
[uv](https://docs.astral.sh/uv/).

## What's inside

```
CLAUDE.md                    the hub: four rules, project summary, Iron rules table
.claude/
  settings.json              permissions (allow / ask / deny) and hook wiring
  AGENTS_TOPOLOGY.md         agents, models, workflow, independence rule
  HOOKS.md                   what each hook guards, how to add one
  agents/                    docs-author, coder, reviewer-fast, reviewer-deep, reviewer-security
  commands/                  /author-task /author-doc /code-task /review-task /review-code /review-docs /review-security
  skills/                    task-creator, implement-it, review-task-file, code-review, doc-reviewer,
                             security-reviewer, ship-task, debug-investigator, refactor-planner,
                             codebase-audit, code-explainer, skill-template
  hooks/                     pre-branch-guard, pre-secret-guard, pre-reviewer-readonly, test-hooks.sh, config.sh
  rules/                     working-rules, devops, verification, code-style, architecture, security
.githooks/                   pre-commit (no commits on main), commit-msg (Conventional Commits)
.github/
  workflows/process.yml      every PR: approved + reviewed task file, Conventional Commits
  workflows/template.yml     this repo's own CI (hook tests + init smoke per stack); removed by init.sh
  scripts/                   the checkers behind process.yml and commit-msg
  pull_request_template.md   Task line, verification, review verdicts
  dependabot.yml             GitHub Actions updates (stacks add npm / uv)
tasks/                       _TEMPLATE.md, README.md, draft/ approved/ blocked/ in-progress/ completed/
docs/README.md               suggested spec set; docs are the source of truth
.mcp.json.example            Vercel, Neon (read-only), Stripe, Resend
optional/                    packs, removed by init.sh
  a11y/                      accessibility rules + post-a11y-check hook
  testing/                   testing rules, test-writer / test-reviewer skills, /review-tests
  i18n/                      locale-parity rules + post-i18n-parity hook
  db/                        data-integrity rules + db-migrator skill
  security/                  Trivy (dependencies, secrets) + Opengrep (SAST) workflow, pinned and
                             digest-checked; security-scanning rules; .trivyignore
stacks/astro/                Astro 7, Tailwind 4, Vercel, ESLint (+ eslint-plugin-security), Prettier, Vitest, Playwright + axe,
                             link-check / secret-scan / security-header tests, format-lint and import-alias hooks,
                             CI (lint/typecheck/format, audit, test, build, e2e + axe), Dependabot (npm)
stacks/python/               uv, ruff, pyright (strict), pytest, src layout with a CLI entry point,
                             link-check / secret-scan tests, ruff hook, CI (ruff, pyright, pytest, uv audit),
                             Dependabot (uv)
scripts/init.sh              the initializer, removed after it runs
```

## Design

- **One place for project law.** Agents and skills are generic and
  language-neutral. Everything project-specific lives in `CLAUDE.md`
  § Iron rules, `.claude/rules/`, and `.claude/hooks/config.sh`. A new
  project edits those, not the agents.
- **One place for commands.** `.claude/rules/verification.md` is the only
  file that names the check commands and the done gate; every agent and
  skill points to it. Each stack fills it from its `stack.json`.
- **Approval gates.** Nothing is created, committed, pushed or merged without
  explicit approval. `/ship-task` never merges and never deletes a branch;
  `settings.json` denies force-push, branch deletion and `--delete-branch`.
- **Model-pinned roles.** Opus 5.5 writes specs and does deep and security
  review; Sonnet 5.5 implements; Haiku 5.5 runs mechanical review. Reviewers
  are report-only, enforced by a hook.
- **Hooks are tested.** `.claude/hooks/test-hooks.sh` asserts every hook both
  blocks and allows, including the git hooks and CI checkers.
- **Three layers of enforcement.** Claude Code hooks stop Claude; git hooks
  stop hand-made commits on `main` and bad commit messages; CI checks every
  PR's code and its process (approved, reviewed task file). CI can only
  *block* a merge where GitHub enforces required checks (Pro plan or a public
  repo, via a ruleset on `main`). Elsewhere it flags.

## Keeping projects current

A project made from this template is a copy: later template improvements
don't flow into it. To bring one across, diff the template's `.claude/`
against the project's and port what applies.

## Changing the template

Work on a branch. After changing a hook, run `.claude/hooks/test-hooks.sh`.
The Template workflow runs the hook tests and the smoke test below for every
stack on each PR. To run the smoke test locally after changing `init.sh`, a
stack or a pack, use a scratch clone (on a branch named `main`, so the branch guard is exercised):

```bash
git clone . /tmp/tpl-astro && cd /tmp/tpl-astro && git checkout -b main
./scripts/init.sh --name "Smoke Test" --stack astro --packs a11y,testing,i18n,db --yes --no-remote --no-git-hooks
pnpm install && pnpm lint && pnpm typecheck && pnpm format:check && pnpm test && pnpm build
.claude/hooks/test-hooks.sh

git clone . /tmp/tpl-python && cd /tmp/tpl-python && git checkout -b main
./scripts/init.sh --name "Smoke Test" --stack python --packs testing,db --yes --no-remote --no-git-hooks
git add -A && git commit -m init   # the secret scan reads tracked files
uv sync && uv run ruff check && uv run ruff format --check && uv run pyright && uv run pytest
.claude/hooks/test-hooks.sh
```
