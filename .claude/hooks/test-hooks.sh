#!/usr/bin/env bash
# Self-test for the hook layer. Run from anywhere in the repo:
#   .claude/hooks/test-hooks.sh
#
# A hook that cannot fire is not a guard. Every hook is asserted BOTH ways: it
# blocks what it should block, and stays out of the way otherwise. Add cases
# here whenever you add or widen a hook. Optional packs append their own
# cases in hooks/tests.d/*.sh, which this script sources.

set -uo pipefail
ROOT="$(git rev-parse --show-toplevel)" || exit 1
cd "$ROOT" || exit 1
export CLAUDE_PROJECT_DIR="$ROOT"

HOOKS=".claude/hooks"
pass=0
fail=0

# check <name> <expected_exit> <hook> <payload_json>
check() {
    local name="$1" exp="$2" hook="$3" payload="$4" out rc
    case "$hook" in
        *.py) out=$(printf '%s' "$payload" | python3 "$hook" 2>&1) ;;
        *) out=$(printf '%s' "$payload" | bash "$hook" 2>&1) ;;
    esac
    rc=$?
    if [ "$rc" = "$exp" ]; then
        echo "  PASS  $name"
        pass=$((pass + 1))
    else
        echo "  FAIL  $name — expected exit $exp, got $rc"
        printf '%s\n' "$out" | sed 's/^/          /'
        fail=$((fail + 1))
    fi
}

# advisory <name> <should_warn:yes|no> <hook> <payload_json>
# Advisory hooks always exit 0, so the assertion is on the output.
advisory() {
    local name="$1" want="$2" hook="$3" payload="$4" out
    out=$(printf '%s' "$payload" | bash "$hook" 2>&1)
    if { [ "$want" = "yes" ] && [ -n "$out" ]; } || { [ "$want" = "no" ] && [ -z "$out" ]; }; then
        echo "  PASS  $name"
        pass=$((pass + 1))
    else
        echo "  FAIL  $name — wanted warn=$want, got: ${out:-<silence>}"
        fail=$((fail + 1))
    fi
}

# W <file_path> <content> -> a Write-shaped payload
W() {
    jq -cn --arg f "$1" --arg c "$2" '{tool_name:"Write",tool_input:{file_path:$f,content:$c}}'
}
# B <command> [agent_type] -> a Bash-shaped payload
B() {
    jq -cn --arg c "$1" --arg a "${2:-}" '{tool_name:"Bash",tool_input:{command:$c}} + (if $a == "" then {} else {agent_type:$a} end)'
}

echo "== pre-branch-guard (branch: $(git branch --show-current)) =="
BRANCH_EXPECT=0
# shellcheck source=config.sh
source "$HOOKS/config.sh"
for b in $PROTECTED_BRANCHES; do
    [ "$(git branch --show-current)" = "$b" ] && BRANCH_EXPECT=2
done
check "repo file guarded per branch"   "$BRANCH_EXPECT" "$HOOKS/pre-branch-guard.sh" "$(W "$ROOT/src/x.ts" 'x')"
check "new dir in repo guarded too"    "$BRANCH_EXPECT" "$HOOKS/pre-branch-guard.sh" "$(W "$ROOT/brand/new/dir/x.md" 'x')"
# The guard's verdict on main can't be seen from a topic branch, so prove it in
# a throwaway repo that is on a protected branch.
TMP_REPO="$(mktemp -d)"
git -C "$TMP_REPO" init -q -b "${PROTECTED_BRANCHES%% *}"
mkdir -p "$TMP_REPO/src"
CLAUDE_PROJECT_DIR="$TMP_REPO" check "blocks on a protected branch" 2 "$HOOKS/pre-branch-guard.sh" "$(W "$TMP_REPO/src/x.ts" 'x')"
git -C "$TMP_REPO" checkout -q -b feat/x
CLAUDE_PROJECT_DIR="$TMP_REPO" check "allows on a topic branch"     0 "$HOOKS/pre-branch-guard.sh" "$(W "$TMP_REPO/src/x.ts" 'x')"
rm -rf "$TMP_REPO"
check "file outside repo allowed"      0 "$HOOKS/pre-branch-guard.sh" "$(W "/tmp/elsewhere/x.ts" 'x')"
check "no file_path allowed"           0 "$HOOKS/pre-branch-guard.sh" '{"tool_input":{}}'

echo "== pre-secret-guard =="
U='://'
check "blocks URI with password"       2 "$HOOKS/pre-secret-guard.sh" "$(B "psql postgresql${U}admin:hunter2secret@db.example.com/app")"
check "blocks GitHub token"            2 "$HOOKS/pre-secret-guard.sh" "$(B "curl -H 'Authorization: token gh""p_$(printf 'A%.0s' {1..36})' api")"
check "blocks secret env assignment"   2 "$HOOKS/pre-secret-guard.sh" "$(B "STRIPE_SECRET_KEY=abcdef123456789 node x.js")"
check "allows placeholder URI"         0 "$HOOKS/pre-secret-guard.sh" "$(B "echo postgresql${U}user:password@localhost/db")"
check "allows source .env"             0 "$HOOKS/pre-secret-guard.sh" "$(B "set -a; source .env; set +a")"
check "allows env var reference"       0 "$HOOKS/pre-secret-guard.sh" "$(B 'DATABASE_URL=$DATABASE_URL node x.js')"
check "allows ordinary command"        0 "$HOOKS/pre-secret-guard.sh" "$(B "git status")"

echo "== pre-reviewer-readonly =="
check "reviewer may git diff"          0 "$HOOKS/pre-reviewer-readonly.py" "$(B "git diff main...HEAD" reviewer-deep)"
check "reviewer may run lint"          0 "$HOOKS/pre-reviewer-readonly.py" "$(B "pnpm lint" reviewer-fast)"
check "reviewer may npm run test:unit" 0 "$HOOKS/pre-reviewer-readonly.py" "$(B "npm run test:unit" reviewer-fast)"
check "reviewer may pipe grep"         0 "$HOOKS/pre-reviewer-readonly.py" "$(B "git log --oneline | head -5" reviewer-deep)"
check "reviewer blocked: redirect"     2 "$HOOKS/pre-reviewer-readonly.py" "$(B "echo x > src/a.ts" reviewer-fast)"
check "reviewer blocked: sed -i"       2 "$HOOKS/pre-reviewer-readonly.py" "$(B "sed -i s/a/b/ src/a.ts" reviewer-deep)"
check "reviewer blocked: find -delete" 2 "$HOOKS/pre-reviewer-readonly.py" "$(B "find . -name x -delete" reviewer-security)"
check "reviewer may run make check"    0 "$HOOKS/pre-reviewer-readonly.py" "$(B "make check" reviewer-deep)"
check "reviewer blocked: make deploy"  2 "$HOOKS/pre-reviewer-readonly.py" "$(B "make deploy" reviewer-deep)"
check "reviewer may grep -w | sort -u" 0 "$HOOKS/pre-reviewer-readonly.py" "$(B "grep -rw foo src | sort -u" reviewer-fast)"
check "reviewer may git diff -w"       0 "$HOOKS/pre-reviewer-readonly.py" "$(B "git diff -w main" reviewer-deep)"
check "reviewer blocked: lint --fix"   2 "$HOOKS/pre-reviewer-readonly.py" "$(B "pnpm lint --fix" reviewer-fast)"
check "reviewer blocked: pnpm add"     2 "$HOOKS/pre-reviewer-readonly.py" "$(B "pnpm add lodash" reviewer-fast)"
check "reviewer blocked: git commit"   2 "$HOOKS/pre-reviewer-readonly.py" "$(B "git commit -m x" reviewer-deep)"
check "non-reviewer unaffected"        0 "$HOOKS/pre-reviewer-readonly.py" "$(B "sed -i s/a/b/ src/a.ts" coder)"

for extra in "$HOOKS"/tests.d/*.sh; do
    [ -f "$extra" ] || continue
    # shellcheck disable=SC1090
    source "$extra"
done

echo "== bypass =="
CLAUDE_HOOKS_BYPASS=1 check "bypass disarms the secret guard" 0 "$HOOKS/pre-secret-guard.sh" "$(B "psql postgresql${U}admin:hunter2secret@db/app")"

echo
echo "RESULT: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
