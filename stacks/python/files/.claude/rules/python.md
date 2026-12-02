# Python conventions

Stack: Python 3.12+, uv, ruff, pyright (strict), pytest, src layout. See also
[`code-style.md`](./code-style.md).

## Tooling

- **uv for everything.** `uv add` / `uv remove` for dependencies (they need
  approval), `uv run <cmd>` to run anything in the project environment,
  `uv sync` to install. Never `pip install` into the system or an ad hoc venv.
- Commit `uv.lock` with any dependency change.
- Ruff formats and lints; pyright type-checks in strict mode. Don't disable a
  rule to get past it; fix the code, or add a targeted `# noqa: <code>` /
  `# pyright: ignore[<rule>]` with a why-comment.

## Layout

| Thing | Location |
| ----- | -------- |
| Package code | `src/<package>/` |
| CLI entry point | `src/<package>/main.py` (`main(argv) -> int`), exposed in `[project.scripts]` |
| Tests | `tests/test_<module>.py` |
| Facts and settings | one module (e.g. `src/<package>/settings.py`) |

## Code

- `snake_case` functions, variables and modules; `PascalCase` classes;
  `UPPER_SNAKE_CASE` constants.
- Type-annotate every function signature. Prefer `collections.abc` types
  and `X | None` over `Optional[X]`.
- `pathlib.Path`, not string paths. f-strings, not `%` or `.format()`.
- `dataclasses` (frozen where possible) or typed dicts for structured data;
  validate external input at the boundary.
- `logging` in library code; `print` only for a CLI's actual output.
- Catch specific exceptions. No bare `except:`; never swallow an error.
- `subprocess.run([...], check=True)` with a list of arguments. Never
  `shell=True` with interpolated input.
- Read secrets from the environment (`os.environ["NAME"]`), never from
  source. A missing secret is a clear startup error.
- Keep logic in pure functions; do I/O at the edges (CLI, adapters).

## Tests

- pytest, plain `assert`. One behavior per test; the name says which.
- `tmp_path` for files, `monkeypatch` for env vars, `capsys` for output.
- `pytest.mark.parametrize` for boundary cases.
- No network or real services; stub at the boundary.
