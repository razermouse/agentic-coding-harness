#!/usr/bin/env bash
# PostToolUse: ruff lint and format check on the one .py file just edited, so
# a failure shows up at edit time instead of at the done gate. Advisory —
# always exit 0. Uses the project's .venv ruff, or ruff on PATH; silent if
# neither exists (run `uv sync`).
#
# See .claude/rules/python.md and .claude/HOOKS.md.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/parse_payload.sh"
bypass_check "post-ruff-check"

PAYLOAD=$(cat)
FILE_PATH=$(extract_file_path "$PAYLOAD")
case "$FILE_PATH" in *.py|*.pyi) ;; *) exit 0 ;; esac
[ -f "$FILE_PATH" ] || exit 0

ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
if [ -x "$ROOT/.venv/bin/ruff" ]; then
    RUFF="$ROOT/.venv/bin/ruff"
elif command -v ruff >/dev/null 2>&1; then
    RUFF="ruff"
else
    exit 0
fi

FINDINGS=""
LINT=$(cd "$ROOT" && "$RUFF" check --quiet "$FILE_PATH" 2>&1)
[ $? -ne 0 ] && FINDINGS="${FINDINGS}  ruff check:
$(printf '%s\n' "$LINT" | head -20 | sed 's/^/    /')
"
if ! (cd "$ROOT" && "$RUFF" format --check --quiet "$FILE_PATH" >/dev/null 2>&1); then
    FINDINGS="${FINDINGS}  ruff format: not formatted. Run: uv run ruff format \"$FILE_PATH\"
"
fi

if [ -n "$FINDINGS" ]; then
    advise "post-ruff-check: $FILE_PATH
${FINDINGS}  The done gate runs both (.claude/rules/verification.md)."
fi

exit 0
