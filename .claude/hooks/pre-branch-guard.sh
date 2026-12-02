#!/usr/bin/env bash
# PreToolUse (Write|Edit|MultiEdit|NotebookEdit): block file writes in this
# repo while on a protected branch. All work goes on a topic branch
# (.claude/rules/devops.md). Blocks on exit 2.
#
# Configure PROTECTED_BRANCHES and GUARDED_PATHS in .claude/hooks/config.sh.
# See .claude/HOOKS.md.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/parse_payload.sh"
bypass_check "pre-branch-guard"

PAYLOAD=$(cat)
FILE_PATH=$(extract_file_path "$PAYLOAD")
[ -z "$FILE_PATH" ] && exit 0

# Walk up to the nearest existing directory: Write can target a new
# directory, and `git -C` on a missing path fails silently into "allow".
RESOLVE_DIR="$(dirname "$FILE_PATH")"
while [ ! -d "$RESOLVE_DIR" ] && [ "$RESOLVE_DIR" != "/" ] && [ "$RESOLVE_DIR" != "." ]; do
    RESOLVE_DIR="$(dirname "$RESOLVE_DIR")"
done

# Only files in this repo (or one of its worktrees) are guarded. Scratch
# files, Claude's memory directory and other repos are not.
FILE_COMMON=$(git -C "$RESOLVE_DIR" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)
PROJECT_COMMON=$(git -C "${CLAUDE_PROJECT_DIR:-.}" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)
if [ -z "$FILE_COMMON" ] || [ "$FILE_COMMON" != "$PROJECT_COMMON" ]; then
    exit 0
fi

# Path relative to the worktree the file lives in, for GUARDED_PATHS.
TOPLEVEL=$(git -C "$RESOLVE_DIR" rev-parse --show-toplevel 2>/dev/null || true)
REL_PATH="${FILE_PATH#"$TOPLEVEL"/}"

GUARDED=0
set -f  # GUARDED_PATHS holds patterns: don't let the shell expand them to filenames
for pattern in ${GUARDED_PATHS:-*}; do
    # shellcheck disable=SC2254
    case "$REL_PATH" in $pattern) GUARDED=1; break ;; esac
done
set +f
[ "$GUARDED" = "1" ] || exit 0

# -C on the file's own directory reports that worktree's branch.
BRANCH=$(git -C "$RESOLVE_DIR" branch --show-current 2>/dev/null || true)

for protected in ${PROTECTED_BRANCHES:-main}; do
    if [ "$BRANCH" = "$protected" ]; then
        {
            echo "pre-branch-guard: blocked — cannot write $REL_PATH on '$BRANCH'."
            echo "Per .claude/rules/devops.md, all work goes on a topic branch (feat/, fix/, chore/, docs/, content/, refactor/)."
            echo "Ask the owner which base to branch from, then: git checkout -b <type>/<slug>"
        } >&2
        exit 2
    fi
done

exit 0
