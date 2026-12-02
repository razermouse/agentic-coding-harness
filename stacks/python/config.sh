
# Python stack: read-only checks reviewer agents may run.
REVIEWER_COMMANDS="$REVIEWER_COMMANDS;uv run pytest;uv run ruff check;uv run ruff format --check;uv run pyright"
