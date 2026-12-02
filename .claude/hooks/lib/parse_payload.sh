#!/usr/bin/env bash
# Shared helpers for PreToolUse / PostToolUse hooks.
#
# Claude Code passes the hook payload as JSON on stdin:
#   Write      → tool_input.file_path, tool_input.content
#   Edit       → tool_input.file_path, tool_input.new_string
#   MultiEdit  → tool_input.file_path, tool_input.edits[].new_string
#   Bash       → tool_input.command
#
# Usage:
#   source "$(dirname "${BASH_SOURCE[0]}")/lib/parse_payload.sh"
#   PAYLOAD=$(cat)
#   FILE_PATH=$(extract_file_path "$PAYLOAD")
#
# Every hook honours CLAUDE_HOOKS_BYPASS=1 (call bypass_check first).

_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../config.sh
[ -f "$_LIB_DIR/../config.sh" ] && source "$_LIB_DIR/../config.sh"

if ! command -v jq >/dev/null 2>&1; then
    echo "hooks: jq is not installed; hooks cannot read their payload. Install jq." >&2
    exit 0
fi

# bypass_check <hook-name>: exit 0 early when CLAUDE_HOOKS_BYPASS=1.
bypass_check() {
    if [ "${CLAUDE_HOOKS_BYPASS:-}" = "1" ]; then
        echo "$1: bypassed (CLAUDE_HOOKS_BYPASS=1)" >&2
        exit 0
    fi
}

extract_file_path() {
    printf '%s' "$1" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' 2>/dev/null
}

extract_command() {
    printf '%s' "$1" | jq -r '.tool_input.command // empty' 2>/dev/null
}

extract_new_content() {
    printf '%s' "$1" | jq -r '
        (
            .tool_input.content,
            .tool_input.new_string,
            (.tool_input.edits // [] | .[].new_string)
        )
        | select(. != null and . != "")
    ' 2>/dev/null
}

# advise <text>
# Advisory output that Claude actually sees. Plain stdout on exit 0 is not
# shown to the model; additionalContext is.
advise() {
    jq -cn --arg ctx "$1" \
        '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $ctx}}'
}
