#!/usr/bin/env bash
# PostToolUse: flag accessibility defects a grep can be right about.
# Advisory only — always exit 0. Contrast, heading order across a page and
# focus behavior need real analysis and belong to /review-code.
#
# See .claude/rules/accessibility.md and .claude/HOOKS.md.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/parse_payload.sh"
bypass_check "post-a11y-check"

PAYLOAD=$(cat)
FILE_PATH=$(extract_file_path "$PAYLOAD")
[ -z "$FILE_PATH" ] && exit 0

case "$FILE_PATH" in
    *.astro|*.html|*.jsx|*.tsx|*.vue|*.svelte) ;;
    *) exit 0 ;;
esac

NEW_CONTENT=$(extract_new_content "$PAYLOAD")
[ -z "$NEW_CONTENT" ] && exit 0

FINDINGS=""

# <img> / <Image> with no alt attribute at all. alt="" (decorative) passes.
NO_ALT=$(printf '%s\n' "$NEW_CONTENT" | grep -nE '<(img|Image)[[:space:]]' | grep -v 'alt=' || true)
[ -n "$NO_ALT" ] && FINDINGS="${FINDINGS}  image without alt (use alt=\"\" if decorative):
$(printf '%s\n' "$NO_ALT" | sed 's/^/    /')
"

BAD_ALT=$(printf '%s\n' "$NEW_CONTENT" | grep -niE 'alt="(image|photo|picture|graphic|logo)( of)?"' || true)
[ -n "$BAD_ALT" ] && FINDINGS="${FINDINGS}  alt text that names the medium, not the content:
$(printf '%s\n' "$BAD_ALT" | sed 's/^/    /')
"

if printf '%s\n' "$NEW_CONTENT" | grep -qE 'outline:[[:space:]]*none|outline-none'; then
    if ! printf '%s\n' "$NEW_CONTENT" | grep -qE 'focus-visible|:focus|outline-offset|ring-'; then
        FINDINGS="${FINDINGS}  focus outline removed with no visible replacement
"
    fi
fi

DIV_CLICK=$(printf '%s\n' "$NEW_CONTENT" | grep -niE '<(div|span)[^>]*on(click|:click|Click)' || true)
[ -n "$DIV_CLICK" ] && FINDINGS="${FINDINGS}  click handler on a non-interactive element (use <button> or <a>):
$(printf '%s\n' "$DIV_CLICK" | sed 's/^/    /')
"

BLANK=$(printf '%s\n' "$NEW_CONTENT" | grep -nE 'target="_blank"' | grep -v 'noopener' || true)
[ -n "$BLANK" ] && FINDINGS="${FINDINGS}  target=\"_blank\" without rel=\"noopener\":
$(printf '%s\n' "$BLANK" | sed 's/^/    /')
"

if [ -n "$FINDINGS" ]; then
    advise "post-a11y-check: $FILE_PATH
${FINDINGS}  See .claude/rules/accessibility.md (WCAG 2.1 AA is a requirement here)."
fi

exit 0
