# Sourced by test-hooks.sh.
echo "== python stack =="
check "reviewer may uv run pytest"     0 "$HOOKS/pre-reviewer-readonly.py" "$(B "uv run pytest -q" reviewer-fast)"
check "reviewer may uv run pyright"    0 "$HOOKS/pre-reviewer-readonly.py" "$(B "uv run pyright" reviewer-deep)"
check "reviewer blocked: uv add"       2 "$HOOKS/pre-reviewer-readonly.py" "$(B "uv add requests" reviewer-fast)"
check "reviewer blocked: ruff format"  2 "$HOOKS/pre-reviewer-readonly.py" "$(B "uv run ruff format src" reviewer-fast)"
check "reviewer blocked: ruff --fix"   2 "$HOOKS/pre-reviewer-readonly.py" "$(B "uv run ruff check --fix" reviewer-fast)"
advisory "ruff hook ignores non-py"    no "$HOOKS/post-ruff-check.sh" "$(W "$ROOT/README.md" 'x')"
if [ -x "$ROOT/.venv/bin/ruff" ]; then
    BAD="$(mktemp -d)/bad.py"; printf 'import os\nx=1\n' >"$BAD"
    advisory "ruff hook flags a bad file"  yes "$HOOKS/post-ruff-check.sh" "$(W "$BAD" 'x')"
    rm -f "$BAD"
fi
