#!/usr/bin/env python3
"""Check commit messages against Conventional Commits (.claude/rules/devops.md).

  check_commits.py --file .git/COMMIT_EDITMSG   one message (commit-msg git hook)
  check_commits.py --range BASE..HEAD           every non-merge commit in a range (CI)

Accepted types and the subject length limit come from .claude/hooks/config.sh
(COMMIT_TYPES, COMMIT_SUBJECT_MAX). Git's own merge, revert and fixup/squash
subjects are allowed as-is.
"""

import argparse
import re
import subprocess
import sys

from project_config import ROOT, setting

TYPES = setting("COMMIT_TYPES", "feat|fix|chore|docs|content|refactor|test|perf|ci|build|revert")
SUBJECT_MAX = int(setting("COMMIT_SUBJECT_MAX", "100"))
SUBJECT = re.compile(rf"^(?:{TYPES})(?:\([a-z0-9][a-z0-9._/-]*\))?!?: \S")
GIT_GENERATED = re.compile(r'^(?:Merge |Revert "|fixup! |squash! |amend! )')


def subject_of(message: str) -> str:
    for line in message.splitlines():
        if line.strip() and not line.startswith("#"):
            return line.rstrip()
    return ""


def problems(message: str) -> list[str]:
    subject = subject_of(message)
    if not subject:
        return ["empty commit message"]
    if GIT_GENERATED.match(subject):
        return []
    found: list[str] = []
    if not SUBJECT.match(subject):
        found.append(
            f'subject "{subject}" is not "<type>(<scope>): <description>" '
            f"with a type from: {TYPES.replace('|', ', ')}"
        )
    if len(subject) > SUBJECT_MAX:
        found.append(f"subject is {len(subject)} characters (limit {SUBJECT_MAX})")
    return found


def commits_in(revision_range: str) -> list[tuple[str, str]]:
    out = subprocess.run(
        ["git", "log", "--no-merges", "--format=%H%x00%B%x1e", revision_range],
        cwd=ROOT,
        capture_output=True,
        text=True,
        check=True,
    ).stdout
    commits: list[tuple[str, str]] = []
    for record in out.split("\x1e"):
        if record.strip():
            sha, _, body = record.strip("\n").partition("\x00")
            commits.append((sha, body))
    return commits


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--file", help="file holding one commit message")
    group.add_argument("--range", help="git revision range, e.g. origin/main..HEAD")
    args = parser.parse_args()

    if args.file:
        with open(args.file, encoding="utf-8") as f:
            found = problems(f.read())
        for problem in found:
            print(f"commit-msg: {problem}", file=sys.stderr)
        if found:
            print("See .claude/rules/devops.md § Commits.", file=sys.stderr)
        return 1 if found else 0

    failures = 0
    commits = commits_in(args.range)
    for sha, body in commits:
        for problem in problems(body):
            failures += 1
            print(f"::error title=Commit {sha[:7]}::{problem}")
    print(f"Checked {len(commits)} commit(s): {failures} problem(s).")
    if failures:
        print("Reword with an interactive rebase, or squash-merge with a conforming title.")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
