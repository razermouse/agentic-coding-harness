# agentic-coding-harness

A Claude Code harness for any coding project — web apps, Python scripts,
CLIs, whatever you're building: rules, model-pinned agents, slash commands,
skills and tested hooks that put every change through a gated workflow
(task file → review → approval → implement → review → ship). An optional
Astro + Tailwind + Vercel starter scaffolds web projects; use `--stack none`
for everything else.

## Start a new project

```bash
gh repo create <owner>/<new-project> --template razermouse/agentic-coding-harness --private --clone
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
- deletes itself, `optional/` and `stacks/`

Nothing is committed: review it, fill in `CLAUDE.md` § Iron rules, then commit.

Requires `git`, `jq` and `python3`; the Astro stack also needs Node 22+ and
pnpm (or npm with `--pm npm`).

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
tasks/                       _TEMPLATE.md, README.md, draft/ approved/ blocked/ in-progress/ completed/
docs/README.md               suggested spec set; docs are the source of truth
.mcp.json.example            Vercel, Neon (read-only), Stripe, Resend
optional/                    packs, removed by init.sh
  a11y/                      accessibility rules + post-a11y-check hook
  testing/                   testing rules, test-writer / test-reviewer skills, /review-tests
  i18n/                      locale-parity rules + post-i18n-parity hook
  db/                        data-integrity rules + db-migrator skill
stacks/astro/                Astro 7, Tailwind 4, Vercel, ESLint, Prettier, Vitest, Playwright + axe,
                             link-check / secret-scan / security-header tests, format-lint and import-alias hooks
scripts/init.sh              the initializer, removed after it runs
```

## Design

- **One place for project law.** Agents and skills are generic. Everything
  project-specific lives in `CLAUDE.md` § Iron rules, `.claude/rules/`, and
  `.claude/hooks/config.sh`. A new project edits those, not the agents.
- **Approval gates.** Nothing is created, committed, pushed or merged without
  explicit approval. `/ship-task` never merges and never deletes a branch;
  `settings.json` denies force-push, branch deletion and `--delete-branch`.
- **Model-pinned roles.** Opus 5.5 writes specs and does deep and security
  review; Sonnet 5.5 implements; Haiku 5.5 runs mechanical review. Reviewers
  are report-only, enforced by a hook.
- **Hooks are tested.** `.claude/hooks/test-hooks.sh` asserts every hook both
  blocks and allows.

## Keeping projects current

A project made from this template is a copy: later template improvements
don't flow into it. To bring one across, diff the template's `.claude/`
against the project's and port what applies.

## Changing the template

Work on a branch. After changing a hook, run `.claude/hooks/test-hooks.sh`.
After changing `init.sh`, a stack or a pack, smoke-test a full init in a
scratch clone:

```bash
git clone . /tmp/tpl-test && cd /tmp/tpl-test
./scripts/init.sh --name "Smoke Test" --stack astro --packs a11y,testing,i18n,db --yes --no-remote
pnpm install && pnpm lint && pnpm typecheck && pnpm test && pnpm build
.claude/hooks/test-hooks.sh
```
