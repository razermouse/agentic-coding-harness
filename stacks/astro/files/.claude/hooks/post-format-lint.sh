#!/usr/bin/env bash
# PostToolUse: run Prettier and ESLint on the one file just edited, so a
# formatting or lint failure shows up at edit time instead of at the done
# gate. Advisory — always exit 0.
#
# Calls node_modules/.bin directly: `pnpm exec` can try to reinstall
# node_modules mid-session.
#
# See .claude/rules/verification.md and .claude/HOOKS.md.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/parse_payload.sh"
bypass_check "post-format-lint"

PAYLOAD=$(cat)
FILE_PATH=$(extract_file_path "$PAYLOAD")
{ [ -z "$FILE_PATH" ] || [ ! -f "$FILE_PATH" ]; } && exit 0

ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
case "$FILE_PATH" in
    "$ROOT"/*) ;;
    *) exit 0 ;;
esac

BIN="$ROOT/node_modules/.bin"
[ -x "$BIN/prettier" ] || exit 0

FINDINGS=""

# Prettier skips files matched by .prettierignore when given an explicit path.
PRETTIER_OUT=$(cd "$ROOT" && "$BIN/prettier" --check --ignore-unknown --log-level warn "$FILE_PATH" 2>&1)
if [ $? -ne 0 ] && [ -n "$PRETTIER_OUT" ]; then
    FINDINGS="${FINDINGS}  Prettier: not formatted. Run ./node_modules/.bin/prettier --write \"$FILE_PATH\"
"
fi

case "$FILE_PATH" in
    *.ts|*.tsx|*.js|*.mjs|*.cjs|*.astro)
        if [ -x "$BIN/eslint" ]; then
            ESLINT_OUT=$(cd "$ROOT" && "$BIN/eslint" --max-warnings=0 --no-warn-ignored "$FILE_PATH" 2>&1)
            if [ $? -ne 0 ]; then
                FINDINGS="${FINDINGS}  ESLint:
$(printf '%s\n' "$ESLINT_OUT" | head -20 | sed 's/^/    /')
"
            fi
        fi
        ;;
esac

if [ -n "$FINDINGS" ]; then
    advise "post-format-lint: $FILE_PATH
${FINDINGS}  The done gate runs both (format:check, lint)."
fi

exit 0
