"""Command-line entry point."""

import argparse
from collections.abc import Sequence

from {{PACKAGE_MODULE}} import __version__


def greet(name: str) -> str:
    """Return a greeting. Pure, so it's trivially testable."""
    cleaned = name.strip()
    if not cleaned:
        raise ValueError("name must not be empty")
    return f"Hello, {cleaned}!"


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="{{PACKAGE_NAME}}", description=__doc__)
    parser.add_argument("--version", action="version", version=__version__)
    parser.add_argument("name", nargs="?", default="world", help="who to greet")
    args = parser.parse_args(argv)
    try:
        print(greet(str(args.name)))
    except ValueError as error:
        parser.error(str(error))
    return 0
