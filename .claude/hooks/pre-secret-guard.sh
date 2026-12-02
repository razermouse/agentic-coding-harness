#!/usr/bin/env bash
# PreToolUse (Bash): refuse to run a command that carries a live credential in
# its own text. Blocks on exit 2.
#
# Why: a Bash permission rule IS the command's text. When a command is
# approved with "don't ask again", Claude Code persists that text into
# .claude/settings.local.json — verbatim, if it doesn't match a generalisable
# prefix. A command starting VAR='postgresql://user:pass@…' never generalises,
# so the whole connection string is written to disk and read back every
# session. This has leaked a database password in a past project, twice.
#
# The safe pattern leaves nothing behind:
#   set -a; source .env; set +a
#   node scripts/<script>.js
#
# Configure SECRET_ENV_VARS in .claude/hooks/config.sh.
# See .claude/rules/security.md § Secrets and .claude/HOOKS.md.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/parse_payload.sh"
bypass_check "pre-secret-guard"

PAYLOAD=$(cat)
COMMAND=$(extract_command "$PAYLOAD")
[ -z "$COMMAND" ] && exit 0

# Placeholders are fine — .env.example ships user:pass@host on purpose, and a
# redacted string in a doc is not a secret.
if printf '%s' "$COMMAND" | grep -qiE '://(user|username):(pass|password|secret)@|<[A-Za-z_]+>@|\*\*\*|REDACTED|xxxxx|your-[a-z-]*(key|token|secret)'; then
    exit 0
fi

REASON=""
_ON='_'  # prefixes are joined at run time so this file never matches itself

# 1. A URI with embedded credentials: scheme://user:secret@host
if printf '%s' "$COMMAND" | grep -qE '[a-zA-Z][a-zA-Z0-9+.-]*://[^:/@[:space:]]+:[^@[:space:]]+@'; then
    REASON="a connection URI with an embedded password"
fi

# 2. Well-known token shapes.
if printf '%s' "$COMMAND" | grep -qE "\\b((sk|rk)${_ON}(live|test)${_ON}[A-Za-z0-9]{20,}|whsec${_ON}[A-Za-z0-9]{20,}|(ghp|gho|ghu|ghs|ghr)${_ON}[A-Za-z0-9]{30,}|github${_ON}pat${_ON}[A-Za-z0-9_]{30,}|npg${_ON}[A-Za-z0-9]{8,}|vcp${_ON}[A-Za-z0-9]{20,}|xox[abpr]-[A-Za-z0-9-]{20,}|AKIA[0-9A-Z]{16}|sk-ant-[A-Za-z0-9_-]{20,})"; then
    REASON="a credential with a known token prefix"
fi

# 3. A literal value assigned to one of this project's secret env vars.
if [ -n "${SECRET_ENV_VARS:-}" ] && printf '%s' "$COMMAND" | grep -qE "(^|[[:space:];&|])(export[[:space:]]+)?(${SECRET_ENV_VARS})=[\"']?[^[:space:]\"'\$]{8,}"; then
    REASON="a literal value assigned to a secret env var"
fi

[ -z "$REASON" ] && exit 0

{
    echo "pre-secret-guard: blocked — this command contains $REASON."
    echo ""
    echo "A Bash permission rule IS the command's text. Approving this with"
    echo "\"don't ask again\" writes the secret verbatim into"
    echo ".claude/settings.local.json, where it is read back every session."
    echo ""
    echo "Instead:"
    echo "  Run a script that needs it  ->  set -a; source .env; set +a"
    echo "                                  then run the script on its own line"
    echo "  Query a database            ->  the provider's MCP tools (rules record a tool name only)"
    echo "  Refresh .env from the host  ->  e.g. vercel env pull .env"
    echo ""
    echo "If the secret isn't in .env yet, put it there with an editor — not echo/printf."
    echo "See .claude/rules/security.md § Secrets."
} >&2

exit 2
