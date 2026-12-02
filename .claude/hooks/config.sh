#!/usr/bin/env bash
# Per-project settings for the hooks in this folder. Sourced by lib/parse_payload.sh.
# This is the only hook file a new project normally needs to edit.

# Branches the pre-branch-guard refuses to write on. Space-separated.
# Add "preview" (or similar) if the project promotes through a staging branch.
PROTECTED_BRANCHES="main"

# Which files pre-branch-guard protects on those branches. Space-separated
# shell globs, relative to the repo root. "*" guards every file in the repo.
# Narrow it (e.g. "src/* tests/*") to allow docs and .claude edits on main.
GUARDED_PATHS="*"

# Env var names whose literal assignment in a shell command pre-secret-guard
# blocks (e.g. DATABASE_URL='postgres://…'). Extended regex alternation.
SECRET_ENV_VARS="DATABASE_URL|DATABASE_URL_UNPOOLED|[A-Z_]*API_KEY|[A-Z_]*SECRET[A-Z_]*|[A-Z_]*TOKEN"

# Package-manager scripts a reviewer-* agent may run via pnpm/npm/yarn/bun
# (read-only checks). Extended regex matched against the script name.
REVIEWER_SCRIPTS="lint|typecheck|format:check|test|test:[a-z:-]+|build|check|audit|audit:prod"

# Other read-only check commands a reviewer-* agent may run, as
# semicolon-separated command prefixes (e.g. "uv run pytest;ruff check").
# Stacks append to this below.
REVIEWER_COMMANDS="make check;make lint;make test"

# Conventional Commits types the commit-msg git hook and the Process CI check
# accept (.claude/rules/devops.md). Extended regex alternation.
COMMIT_TYPES="feat|fix|chore|docs|content|refactor|test|perf|ci|build|revert"

# Longest commit subject line allowed, in characters.
COMMIT_SUBJECT_MAX="100"

# Task folders a PR's task file may be in for the Process CI check to pass
# (tasks/README.md). Space-separated.
SHIPPABLE_TASK_FOLDERS="approved in-progress completed"
