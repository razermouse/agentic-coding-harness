#!/usr/bin/env python3
"""Check that a pull request ships an approved, reviewed task file.

Task files govern all work (CLAUDE.md rule 4, tasks/README.md). A PR passes if:

- it's from Dependabot, or
- it carries the `no-task` label (ad-hoc work, e.g. a typo), or
- it changes only files under tasks/ (drafting, approving, closing out), or
- its body has a `Task: tasks/<folder>/<file>.md` line, where the file exists,
  sits in a folder from SHIPPABLE_TASK_FOLDERS (.claude/hooks/config.sh), and
  holds a `Reviewed: <reviewer> <YYYY-MM-DD> …` line from /review-task.

Reads PR_BODY, PR_LABELS (JSON list of names), PR_AUTHOR, BASE_SHA and
HEAD_SHA from the environment. Run by .github/workflows/process.yml.
"""

import json
import os
import re
import subprocess
import sys
from pathlib import Path

from project_config import ROOT, setting

NO_TASK_LABEL = "no-task"
BOTS = {"dependabot[bot]"}
TASK_LINE = re.compile(r"^[\s>*_-]*Task:?[\s*_]*.*?(tasks/[A-Za-z0-9._/-]+\.md)", re.I | re.M)
REVIEWED = re.compile(r"^Reviewed: \S+ \d{4}-\d{2}-\d{2}\b", re.M)


def changed_files(base: str, head: str) -> list[str]:
    out = subprocess.run(
        ["git", "diff", "--name-only", f"{base}...{head}"],
        cwd=ROOT,
        capture_output=True,
        text=True,
        check=True,
    ).stdout
    return [line for line in out.splitlines() if line]


def verdict(body: str, labels: list[str], author: str, changed: list[str]) -> tuple[bool, str]:
    if author in BOTS:
        return True, f"{author} PR: no task file needed."
    if NO_TASK_LABEL in labels:
        return True, f"`{NO_TASK_LABEL}` label: ad-hoc change, no task file checked."
    if changed and all(path.startswith("tasks/") for path in changed):
        return True, "Only task files changed: no task file needed."

    match = TASK_LINE.search(body)
    if not match:
        return False, (
            "The PR body has no `Task: tasks/<folder>/<file>.md` line. Name the task "
            f"file this PR implements, or add the `{NO_TASK_LABEL}` label for ad-hoc work."
        )
    task = match.group(1)
    path = ROOT / task
    if not path.is_file():
        return False, f"{task} does not exist on this branch."
    folder = Path(task).parts[1] if len(Path(task).parts) > 2 else ""
    shippable = setting("SHIPPABLE_TASK_FOLDERS", "approved in-progress completed").split()
    if folder not in shippable:
        return False, (
            f"{task} is in tasks/{folder}/; it must be approved first "
            f"(one of: {', '.join('tasks/' + f + '/' for f in shippable)})."
        )
    if not REVIEWED.search(path.read_text(encoding="utf-8")):
        return False, (
            f"{task} has no `Reviewed: <reviewer> <YYYY-MM-DD> …` line. Run /review-task "
            "from a fresh session and record the result in NOTES."
        )
    return True, f"{task} is approved and reviewed."


def main() -> int:
    body = os.environ.get("PR_BODY") or ""
    labels = json.loads(os.environ.get("PR_LABELS") or "[]")
    author = os.environ.get("PR_AUTHOR") or ""
    base, head = os.environ.get("BASE_SHA"), os.environ.get("HEAD_SHA")
    changed = changed_files(base, head) if base and head else []
    ok, message = verdict(body, labels, author, changed)
    print(message if ok else f"::error title=Task file::{message}")
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as f:
            f.write(f"### Task file\n\n{'✅' if ok else '❌'} {message}\n")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
