#!/usr/bin/env bash
# Run Opengrep (SAST) with a pinned binary and pinned rules. Used by
# .github/workflows/security.yml and runnable locally:
#
#   .github/scripts/opengrep.sh            scan the repo, exit 1 on any finding
#   .github/scripts/opengrep.sh <path...>  scan only these paths
#
# The binary is checked against its release digest before it runs, and the
# rules are fetched at a fixed commit, so a scan means the same thing every
# time. To upgrade, change the pins below (digests: the release's assets on
# GitHub). See .claude/rules/security-scanning.md.
set -euo pipefail

OPENGREP_VERSION="v2.1.0"
# opengrep/opengrep-rules (archived, final commit). LGPL-2.1 + Commons
# Clause: fine to run in your own CI, not to sell. Fetched, never vendored.
RULES_REPO="https://github.com/opengrep/opengrep-rules.git"
RULES_COMMIT="f1d2b562b414783763fd02a6ed2736eaed622efa"
RULE_SETS=(python javascript typescript)

ROOT="$(git rev-parse --show-toplevel)"
CACHE="${OPENGREP_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/opengrep-harness}"
mkdir -p "$CACHE"

# Release asset digests (sha256), per platform. Plain case, not an
# associative array: macOS ships bash 3.2.
case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) platform=linux_x86 digest=d6a68a84c01a3d8ee933f60847decf1b4d0fd7791a26833b32b95922baf28974 ;;
    Linux-aarch64 | Linux-arm64) platform=linux_aarch64 digest=3abfc87d66f208efd143a1b408d489af934cea7d9968ab1f37dca001f9886092 ;;
    Darwin-arm64) platform=osx_arm64 digest=0beb60121c3f1702c0aee34c0a7ca02599902f16676f54e4a95f317838f19bdd ;;
    Darwin-x86_64) platform=osx_x86 digest=4009b6fa5c45e027835b54837eedf7aa5ea7d778c77a9f98f27cfbc463b2a0da ;;
    *) echo "opengrep.sh: no pinned binary for $(uname -s)-$(uname -m)" >&2; exit 2 ;;
esac

sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }

BIN="$CACHE/opengrep-$OPENGREP_VERSION-$platform"
if [ ! -x "$BIN" ] || [ "$(sha256 "$BIN")" != "$digest" ]; then
    curl -fsSL -o "$BIN.tmp" \
        "https://github.com/opengrep/opengrep/releases/download/$OPENGREP_VERSION/opengrep_$platform"
    actual="$(sha256 "$BIN.tmp")"
    if [ "$actual" != "$digest" ]; then
        rm -f "$BIN.tmp"
        echo "opengrep.sh: digest mismatch for opengrep_$platform ($actual); refusing to run it" >&2
        exit 2
    fi
    chmod +x "$BIN.tmp" && mv "$BIN.tmp" "$BIN"
fi

RULES="$CACHE/rules-$RULES_COMMIT"
if [ ! -d "$RULES/.git" ]; then
    rm -rf "$RULES"
    git clone -q --filter=blob:none --no-checkout "$RULES_REPO" "$RULES"
    git -C "$RULES" sparse-checkout set "${RULE_SETS[@]}"
    git -C "$RULES" checkout -q "$RULES_COMMIT"
fi

configs=()
for rule_set in "${RULE_SETS[@]}"; do configs+=(--config "$RULES/$rule_set"); done

cd "$ROOT"
[ $# -gt 0 ] || set -- .
exec "$BIN" scan "${configs[@]}" --error "$@"
