"""Read settings from .claude/hooks/config.sh, the one project-settings file.

Only simple `NAME="value"` lines are read; shell expansions are not evaluated.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONFIG = ROOT / ".claude" / "hooks" / "config.sh"


def setting(name: str, default: str) -> str:
    try:
        text = CONFIG.read_text(encoding="utf-8")
    except OSError:
        return default
    matches = re.findall(rf'^{re.escape(name)}="([^"$]*)"', text, re.M)
    return matches[-1] if matches else default
