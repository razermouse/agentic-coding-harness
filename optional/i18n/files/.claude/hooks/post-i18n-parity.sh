#!/usr/bin/env bash
# PostToolUse: when a page or component with copy is edited, name its twin in
# the other locale. Advisory only — always exit 0.
#
# Locale parity is invisible when broken: the default-locale change builds,
# looks right, and ships half-done. This makes the other half visible at the
# moment of the edit. Configure I18N_LOCALE in .claude/hooks/config.sh.
#
# See .claude/rules/i18n-parity.md and .claude/HOOKS.md.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/parse_payload.sh"
bypass_check "post-i18n-parity"

LOC="${I18N_LOCALE:-es}"
PAYLOAD=$(cat)
FILE_PATH=$(extract_file_path "$PAYLOAD")
[ -z "$FILE_PATH" ] && exit 0

case "$FILE_PATH" in
    *.astro|*.md|*.mdx|*.tsx|*.jsx|*.vue|*.svelte) ;;
    *) exit 0 ;;
esac

ROOT="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null)}"
REL="${FILE_PATH#"$ROOT"/}"

case "$REL" in
    src/pages/"$LOC"/*) TWIN="src/pages/${REL#src/pages/"$LOC"/}"; SIDE="$LOC"; OTHER="default-locale" ;;
    src/pages/*)        TWIN="src/pages/$LOC/${REL#src/pages/}";    SIDE="default-locale"; OTHER="$LOC" ;;
    src/components/*/"$LOC"/*|src/layouts/*/"$LOC"/*)
                        TWIN="${REL/\/$LOC\//\/}"; SIDE="$LOC"; OTHER="default-locale" ;;
    src/components/*|src/layouts/*)
                        TWIN="$(dirname "$REL")/$LOC/$(basename "$REL")"; SIDE="default-locale"; OTHER="$LOC" ;;
    *) exit 0 ;;
esac

if [ -f "$ROOT/$TWIN" ]; then
    advise "post-i18n-parity: edited the $SIDE file. Its $OTHER twin is:
    $TWIN
  Apply the matching change, or state why this one is $SIDE-only (.claude/rules/i18n-parity.md)."
else
    advise "post-i18n-parity: edited the $SIDE file, but no $OTHER twin exists at:
    $TWIN
  If this file carries user-facing copy, the $OTHER version is missing (.claude/rules/i18n-parity.md)."
fi

exit 0
