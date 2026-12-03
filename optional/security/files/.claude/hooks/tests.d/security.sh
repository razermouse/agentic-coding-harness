# Sourced by test-hooks.sh.
echo "== security pack =="
check "reviewer may run opengrep.sh"   0 "$HOOKS/pre-reviewer-readonly.py" "$(B ".github/scripts/opengrep.sh src" reviewer-security)"
check "reviewer may run trivy fs"      0 "$HOOKS/pre-reviewer-readonly.py" "$(B "trivy fs --scanners vuln,secret ." reviewer-security)"
check "reviewer blocked: trivy image"  2 "$HOOKS/pre-reviewer-readonly.py" "$(B "trivy image --download-db-only" reviewer-security)"
