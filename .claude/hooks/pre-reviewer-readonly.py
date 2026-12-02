#!/usr/bin/env python3
"""PreToolUse (Bash): keep reviewer-* agents read-only. Blocks on exit 2.

Reviewer agents have no Write/Edit tool, but Bash can still write files.
A Bash call made inside a subagent carries `agent_type` in its payload, so
calls from reviewer-fast, reviewer-deep and reviewer-security are checked
against a read-only allowlist.

This is a backstop, not a sandbox: it parses the command text, and a
determined command can get past any text check. It exists to stop an
accidental "fix", which is the realistic failure.

Package-manager scripts a reviewer may run come from REVIEWER_SCRIPTS in
.claude/hooks/config.sh. See .claude/AGENTS_TOPOLOGY.md and .claude/HOOKS.md.
"""

import json
import os
import re
import shlex
import sys
from pathlib import Path

if os.environ.get("CLAUDE_HOOKS_BYPASS") == "1":
    print("pre-reviewer-readonly: bypassed (CLAUDE_HOOKS_BYPASS=1)", file=sys.stderr)
    sys.exit(0)

try:
    payload = json.load(sys.stdin)
except ValueError:
    sys.exit(0)

agent = payload.get("agent_type") or ""
if not agent.startswith("reviewer-") or payload.get("tool_name") != "Bash":
    sys.exit(0)

command = (payload.get("tool_input") or {}).get("command") or ""


def read_config() -> "tuple[re.Pattern[str], list[tuple[str, ...]]]":
    scripts = r"lint|typecheck|format:check|test|test:[a-z:-]+|build|check|audit|audit:prod"
    commands: list = []
    config = Path(__file__).resolve().parent / "config.sh"
    try:
        text = config.read_text()
    except OSError:
        text = ""
    m = re.search(r'^REVIEWER_SCRIPTS="([^"]*)"', text, re.M)
    if m:
        scripts = m.group(1)
    # Every REVIEWER_COMMANDS= line counts, including stack appends like
    # REVIEWER_COMMANDS="$REVIEWER_COMMANDS;uv run pytest".
    for m in re.finditer(r'^REVIEWER_COMMANDS="([^"]*)"', text, re.M):
        for prefix in m.group(1).split(";"):
            prefix = prefix.strip()
            if prefix and not prefix.startswith("$"):
                commands.append(tuple(shlex.split(prefix)))
    return re.compile(rf"^(?:{scripts})$"), commands


SCRIPTS, EXTRA_COMMANDS = read_config()
PACKAGE_MANAGERS = {"pnpm", "npm", "yarn", "bun"}

# First word(s) of each command segment that a reviewer may run.
ALLOWED = [
    ("git", "diff"),
    ("git", "log"),
    ("git", "show"),
    ("git", "status"),
    ("git", "rev-parse"),
    ("git", "merge-base"),
    ("git", "ls-files"),
    ("git", "grep"),
    ("git", "blame"),
    ("git", "branch", "--show-current"),
    ("gh", "pr", "view"),
    ("gh", "pr", "diff"),
    ("gh", "pr", "checks"),
    ("grep",),
    ("rg",),
    ("ls",),
    ("cat",),
    ("head",),
    ("tail",),
    ("wc",),
    ("find",),
    ("jq",),
    ("diff",),
    ("file",),
    ("stat",),
    ("pwd",),
    ("echo",),
    ("sort",),
    ("uniq",),
    ("cut",),
    ("tr",),
    ("basename",),
    ("dirname",),
    ("realpath",),
    ("test",),
    ("[",),
    ("true",),
]

# Flags that make an otherwise read-only checker write files.
WRITE_FLAGS = {"--fix", "--fix-only", "--unsafe-fixes", "--write", "--update-snapshots"}

FORBIDDEN_ARGS = {
    "find": {"-delete", "-exec", "-execdir", "-ok", "-okdir", "-fprint", "-fprintf", "-fls"},
}


def block(reason: str) -> None:
    print(
        f"pre-reviewer-readonly: blocked — {agent} is REPORT-ONLY ({reason}).\n"
        "Describe the fix in your findings instead of applying it.",
        file=sys.stderr,
    )
    sys.exit(2)


SEPARATORS = {"|", "||", "&&", ";", "&", "\n", "(", ")"}
SUBST = re.compile(r"\$\(([^()]*)\)")


def is_allowed_script(words: list) -> bool:
    """pnpm lint / npm run test:unit / yarn typecheck …"""
    if words[0] not in PACKAGE_MANAGERS or len(words) < 2:
        return False
    rest = words[1:]
    if rest[0] == "run" and len(rest) > 1:
        rest = rest[1:]
    return bool(SCRIPTS.match(rest[0]))


def check_words(words: list) -> None:
    # Skip leading VAR=value assignments.
    while words and re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", words[0]):
        words = words[1:]
    if not words:
        return
    head = words[0].rsplit("/", 1)[-1]
    words = [head, *words[1:]]
    writes = WRITE_FLAGS & set(words[1:])
    if writes:
        block(f"{' '.join(sorted(writes))} writes files")
    if is_allowed_script(words):
        return
    if not any(tuple(words[: len(a)]) == a for a in ALLOWED + EXTRA_COMMANDS):
        block(f"'{' '.join(words[:3])}' is not on the read-only list")
    bad = FORBIDDEN_ARGS.get(head, set()) & set(words[1:])
    if bad:
        block(f"{head} {' '.join(sorted(bad))}")


def check(cmd: str) -> None:
    if "`" in cmd:
        block("backtick command substitution")
    # Check each $( … ) on its own, innermost first, then blank it out.
    while True:
        m = SUBST.search(cmd)
        if not m:
            break
        check(m.group(1))
        cmd = cmd[: m.start()] + "SUBST" + cmd[m.end() :]

    lexer = shlex.shlex(cmd, posix=True, punctuation_chars=True)
    lexer.whitespace_split = True
    try:
        tokens = list(lexer)
    except ValueError:
        block("command could not be parsed")

    words: list = []
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        if tok in SEPARATORS:
            check_words(words)
            words = []
        elif tok.startswith(">") or tok.startswith("<"):
            # Redirection. Allow only /dev/null and fd duplication (2>&1).
            target = tokens[i + 1] if i + 1 < len(tokens) else ""
            if tok.startswith(">"):
                if tok == ">&" and target.isdigit():
                    pass
                elif target != "/dev/null":
                    block(f"output redirection to {target or '?'}")
            if words and words[-1].isdigit():
                words.pop()  # the fd number in "2>"
            i += 1
        else:
            words.append(tok)
        i += 1
    check_words(words)


check(command)
sys.exit(0)
