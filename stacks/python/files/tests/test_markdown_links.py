"""Guard against Markdown links and `tasks/...md` paths that point nowhere.

Task files move between folders as their Status changes (tasks/README.md), so
every move can break links. Checks relative links in every .md under tasks/,
docs/ and .claude/ plus CLAUDE.md and README.md, and `tasks/...md` paths in
inline code spans. Fenced code blocks are skipped; anchors are stripped.
"""

import re
import sys
from pathlib import Path
from urllib.parse import unquote

import pytest

ROOT = Path(__file__).resolve().parent.parent
SKIPPED = {"node_modules", ".git", ".venv", "dist"}

# _TEMPLATE.md's links are written for its copies in tasks/<folder>/.
ALLOWLIST = {("tasks/_TEMPLATE.md", "../../CLAUDE.md")}

# Minimum files read per root, so a scan that matches nothing fails.
# Raise each to about half the real count as the project grows.
MINIMUM_FILES = {"tasks": 2, "docs": 1, ".claude": 20, "CLAUDE.md": 1, "README.md": 1}

LINK = re.compile(r"!?\[[^\]]*\]\(\s*(<[^>]*>|[^\s)]*)(?:\s+(?:\"[^\"]*\"|'[^']*'))?\s*\)")
TASK_PATH = re.compile(r"(?<![\w./-])tasks/[A-Za-z0-9._/-]+\.md")
FENCE = re.compile(r"^\s*(`{3,}|~{3,})")
CODE_SPAN = re.compile(r"(`+)(.+?)\1")


def markdown_files(root: str) -> list[Path]:
    path = ROOT / root
    if path.is_file():
        return [path]
    if not path.is_dir():
        return []
    return [p for p in path.rglob("*.md") if not SKIPPED & set(p.relative_to(ROOT).parts)]


def mask_fences(text: str) -> tuple[str, int | None]:
    """Blank fenced blocks, keeping line numbers. Return the unclosed fence's line."""
    out: list[str] = []
    fence: str | None = None
    opened = 0
    for number, line in enumerate(text.split("\n"), start=1):
        match = FENCE.match(line)
        if fence is None and match:
            fence, opened = match.group(1), number
            out.append("")
        elif fence is not None:
            if match and match.group(1)[0] == fence[0] and len(match.group(1)) >= len(fence):
                fence = None
            out.append("")
        else:
            out.append(line)
    return "\n".join(out), (opened if fence is not None else None)


def problems_in(path: Path) -> tuple[int, list[str]]:
    rel = path.relative_to(ROOT).as_posix()
    text, unclosed = mask_fences(path.read_text(encoding="utf-8"))
    problems: list[str] = []
    if unclosed is not None:
        problems.append(f"{rel}:{unclosed} -> code fence is never closed")
    checked = 0
    for number, line in enumerate(text.split("\n"), start=1):
        spans = [m.group(2) for m in CODE_SPAN.finditer(line)]
        prose = CODE_SPAN.sub(lambda m: " " * len(m.group(0)), line)
        for match in LINK.finditer(prose):
            target = match.group(1).strip("<>")
            if not target or re.match(r"^([a-z][a-z0-9+.-]*:|#|/)", target, re.I):
                continue
            checked += 1
            resolved = (path.parent / unquote(target.split("#")[0])).resolve()
            if not resolved.is_file() and (rel, target) not in ALLOWLIST:
                problems.append(f"{rel}:{number} -> {target}")
        for span in spans:
            for match in TASK_PATH.finditer(span):
                checked += 1
                if not (ROOT / match.group(0)).exists():
                    problems.append(f"{rel}:{number} -> {match.group(0)}")
    return checked, problems


@pytest.mark.parametrize("root", sorted(MINIMUM_FILES))
def test_reads_enough_files(root: str) -> None:
    files = markdown_files(root)
    assert len(files) >= MINIMUM_FILES[root], f"{root}: read {len(files)} files"


def test_no_link_points_to_a_missing_file() -> None:
    problems = [
        p for root in MINIMUM_FILES for f in markdown_files(root) for p in problems_in(f)[1]
    ]
    assert problems == [], f"{len(problems)} unresolved:\n" + "\n".join(problems)


def test_checker_flags_a_broken_link(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(sys.modules[__name__], "ROOT", tmp_path)
    (tmp_path / "a.md").write_text("[ok](./b.md) [bad](./missing.md) `[skip](./nope.md)`\n")
    (tmp_path / "b.md").write_text("```\nunclosed\n")
    checked, problems = problems_in(tmp_path / "a.md")
    assert checked == 2
    assert problems == ["a.md:1 -> ./missing.md"]
    assert problems_in(tmp_path / "b.md")[1] == ["b.md:1 -> code fence is never closed"]
