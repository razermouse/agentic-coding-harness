#!/usr/bin/env bash
# PostToolUse: flag deep relative imports in src/. Use the @/… alias defined
# in tsconfig.json (.claude/rules/code-style.md § Imports). Advisory — always
# exit 0.
#
# See .claude/HOOKS.md.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/parse_payload.sh"
bypass_check "post-import-alias"

PAYLOAD=$(cat)
FILE_PATH=$(extract_file_path "$PAYLOAD")
[ -z "$FILE_PATH" ] && exit 0

case "$FILE_PATH" in
    */src/*.astro|*/src/*.ts|*/src/*.tsx|*/src/*.js|*/src/*.mjs|src/*.astro|src/*.ts|src/*.tsx) ;;
    *) exit 0 ;;
esac

NEW_CONTENT=$(extract_new_content "$PAYLOAD")
[ -z "$NEW_CONTENT" ] && exit 0

HITS=$(printf '%s\n' "$NEW_CONTENT" | grep -nE "(from|import)[[:space:]]*\(?['\"]\.\./\.\./" || true)

if [ -n "$HITS" ]; then
    advise "post-import-alias: deep relative import in $FILE_PATH:
$(printf '%s\n' "$HITS" | sed 's/^/    /')
  Use the @/… alias (.claude/rules/code-style.md § Imports)."
fi

exit 0
