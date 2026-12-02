"""Fail if a file tracked by git contains something shaped like a secret.

This detects a secret after it's committed; it can't prevent a leak. A pushed
secret is compromised: rotate it at the source first (.claude/rules/security.md).

Reads only `git ls-files`, so .env and other untracked files are never read.
Never prints the matched text: failures give file, line and pattern name only.
Prefixes are joined from pieces so this file can't match its own patterns.
"""

import re
import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
_ = "_"

PATTERNS: dict[str, re.Pattern[str]] = {
    "Stripe secret or restricted key": re.compile(
        rf"\b(?:sk|rk){_}(?:live|test){_}[A-Za-z0-9]{{20,}}"
    ),
    "Stripe webhook signing secret": re.compile(rf"\bwhsec{_}[A-Za-z0-9]{{20,}}"),
    "GitHub token": re.compile(rf"\b(?:ghp|gho|ghu|ghs|ghr){_}[A-Za-z0-9]{{30,}}"),
    "GitHub fine-grained token": re.compile(rf"\bgithub{_}pat{_}[A-Za-z0-9_]{{30,}}"),
    "AWS access key ID": re.compile(r"\bAKIA[0-9A-Z]{16}\b"),
    "Anthropic API key": re.compile(r"\bsk-ant-[A-Za-z0-9_-]{20,}"),
    "Slack token": re.compile(r"\bxox[abpr]-[A-Za-z0-9-]{20,}"),
    "Neon password": re.compile(rf"\bnpg{_}[A-Za-z0-9]{{8,}}"),
    "PEM private key header": re.compile(r"-{5}BEGIN (?:[A-Z]+ )*PRIVATE KEY-{5}"),
    "URI with embedded password": re.compile(
        r"[a-z][a-z0-9+.-]*://[^:/@\s]+:(?!password@|pass@|secret@)[^@\s]{6,}@", re.I
    ),
}

# A scan that silently reads nothing must fail. Raise as the project grows.
MINIMUM_FILES_READ = 30


def tracked_text_files() -> list[Path]:
    out = subprocess.run(
        ["git", "ls-files", "-z"], cwd=ROOT, capture_output=True, text=True, check=True
    ).stdout
    files: list[Path] = []
    for name in filter(None, out.split("\0")):
        path = ROOT / name
        if path.is_file() and b"\0" not in path.read_bytes()[:8192]:
            files.append(path)
    return files


def find_secrets(name: str, text: str) -> list[str]:
    return [
        f"{name}:{number} looks like a {label}"
        for number, line in enumerate(text.split("\n"), start=1)
        for label, pattern in PATTERNS.items()
        if pattern.search(line)
    ]


def test_reads_enough_tracked_files() -> None:
    assert len(tracked_text_files()) >= MINIMUM_FILES_READ


def test_tracked_files_contain_no_secrets() -> None:
    findings = [
        finding
        for path in tracked_text_files()
        for finding in find_secrets(
            path.relative_to(ROOT).as_posix(), path.read_text(encoding="utf-8", errors="replace")
        )
    ]
    assert not findings, "\n".join(findings) + "\nRotate any real secret at the source first."


SAMPLES = {
    "Stripe secret or restricted key": f"sk{_}live{_}" + "Ab1" * 8,
    "Stripe webhook signing secret": f"whsec{_}" + "Ab1" * 8,
    "GitHub token": f"ghp{_}" + "Ab1" * 12,
    "GitHub fine-grained token": f"github{_}pat{_}" + "Ab1" * 12,
    "AWS access key ID": "AKIA" + "ABCD1234" * 2,
    "Anthropic API key": "sk-ant-" + "Ab1" * 8,
    "Slack token": "xoxb-" + "1234-" * 5,
    "Neon password": f"npg{_}" + "Ab1" * 4,
    "PEM private key header": "-" * 5 + "BEGIN RSA PRIVATE KEY" + "-" * 5,
    "URI with embedded password": "postgres" + "://admin:" + "hunter2x" + "@db.example.com/app",
}


@pytest.mark.parametrize("label", sorted(PATTERNS))
def test_matcher_catches_each_pattern(label: str) -> None:
    findings = find_secrets("f", f"value = '{SAMPLES[label]}'")
    assert any(label in finding for finding in findings)
    assert all(SAMPLES[label] not in finding for finding in findings)


def test_matcher_ignores_placeholders() -> None:
    assert find_secrets("f", "postgres" + "://user:password@localhost/db") == []
    assert find_secrets("f", f"sk{_}test{_}xxx") == []
