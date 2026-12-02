#!/usr/bin/env bash
# Initialize a new project from claude-project-template.
#
# Run once, from the root of a fresh clone:
#   ./scripts/init.sh                      # interactive
#   ./scripts/init.sh --name "My Site" --stack astro --packs a11y,testing --yes
#
# It fills the {{PLACEHOLDERS}}, copies the chosen stack and optional packs
# into place, merges their hook wiring into .claude/settings.json, points the
# git remote at your SSH host alias, and then deletes itself along with
# optional/ and stacks/. Nothing is committed: review the result first.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

usage() {
    cat <<'EOF'
Usage: scripts/init.sh [options]

  --name <text>         Project name, e.g. "Crossroads at Park Place"
  --summary <text>      One-sentence description of the project
  --owner <text>        Who approves changes (default: "the project owner")
  --stack <astro|none>  App stack to scaffold (default: astro)
  --packs <list>        Comma-separated optional packs: a11y,testing,i18n,db
                        (default: a11y,testing)
  --pm <pnpm|npm>       Package manager (default: pnpm)
  --site-url <url>      Production URL, for the Astro stack
  --locale <code>       Second locale for the i18n pack (default: es)
  --ssh-host <alias>    SSH host alias for the git remote (default: github-personal)
  --no-remote           Leave the git remote alone
  --yes                 Accept defaults for anything not given; don't prompt
  -h, --help            Show this help
EOF
}

NAME="" SUMMARY="" OWNER="" STACK="" PACKS="" PM="" SITE_URL="" LOCALE=""
SSH_HOST="github-personal" SET_REMOTE=1 YES=0
SUMMARY_GIVEN=0 OWNER_GIVEN=0 PACKS_GIVEN=0

while [ $# -gt 0 ]; do
    case "$1" in
        --name) NAME="$2"; shift 2 ;;
        --summary) SUMMARY="$2"; SUMMARY_GIVEN=1; shift 2 ;;
        --owner) OWNER="$2"; OWNER_GIVEN=1; shift 2 ;;
        --stack) STACK="$2"; shift 2 ;;
        --packs) PACKS="$2"; PACKS_GIVEN=1; shift 2 ;;
        --pm) PM="$2"; shift 2 ;;
        --site-url) SITE_URL="$2"; shift 2 ;;
        --locale) LOCALE="$2"; shift 2 ;;
        --ssh-host) SSH_HOST="$2"; shift 2 ;;
        --no-remote) SET_REMOTE=0; shift ;;
        --yes|-y) YES=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "init: unknown option $1" >&2; usage >&2; exit 1 ;;
    esac
done

die() { echo "init: $*" >&2; exit 1; }

[ -d optional ] && [ -d stacks ] || die "optional/ and stacks/ are missing — this project looks initialized already."
command -v jq >/dev/null || die "jq is required (the hooks need it too). Install jq and re-run."
command -v python3 >/dev/null || die "python3 is required."

# ask <var> <prompt> <default>
ask() {
    local __var="$1" prompt="$2" default="$3" reply
    if [ -n "${!__var}" ]; then return; fi
    if [ "$YES" = "1" ]; then printf -v "$__var" '%s' "$default"; return; fi
    read -r -p "$prompt${default:+ [$default]}: " reply
    printf -v "$__var" '%s' "${reply:-$default}"
}

DEFAULT_NAME="$(basename "$ROOT")"
ask NAME "Project name" "$DEFAULT_NAME"
[ "$SUMMARY_GIVEN" = "1" ] || ask SUMMARY "One-sentence summary" "TODO: describe $NAME in one sentence."
[ "$OWNER_GIVEN" = "1" ] || ask OWNER "Who approves changes" "the project owner"
ask STACK "Stack (astro|none)" "astro"
[ "$PACKS_GIVEN" = "1" ] || ask PACKS "Optional packs (a11y,testing,i18n,db; blank for none)" "a11y,testing"
ask PM "Package manager (pnpm|npm)" "pnpm"

case "$STACK" in astro|none) ;; *) die "--stack must be astro or none" ;; esac
case "$PM" in pnpm) RUN="pnpm" ;; npm) RUN="npm run" ;; *) die "--pm must be pnpm or npm" ;; esac

PACKAGE_NAME="$(printf '%s' "$NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')"
[ -n "$PACKAGE_NAME" ] || PACKAGE_NAME="app"

if [ "$STACK" = "astro" ]; then
    ask SITE_URL "Production URL" "https://$PACKAGE_NAME.vercel.app"
fi

IFS=',' read -r -a PACK_LIST <<<"${PACKS// /}"
for pack in "${PACK_LIST[@]}"; do
    [ -z "$pack" ] && continue
    [ -d "optional/$pack" ] || die "unknown pack '$pack' (have: $(ls optional | tr '\n' ' '))"
    if [ "$pack" = "i18n" ]; then ask LOCALE "Second locale for i18n" "es"; fi
done

echo
echo "Initializing '$NAME' — stack: $STACK, packs: ${PACKS:-none}, package manager: $PM"

# --- apply a stack or pack ----------------------------------------------------
HOOK_ROWS=""
RULE_ROWS=""

apply_overlay() {
    local dir="$1"
    if [ -d "$dir/files" ]; then
        (cd "$dir/files" && find . -type f -print0) | while IFS= read -r -d '' f; do
            mkdir -p "$(dirname "$f")"
            cp "$dir/files/$f" "$f"
        done
    fi
    if [ -f "$dir/settings.json" ]; then
        local tmp
        tmp="$(mktemp)"
        # Concatenate hook-event arrays and permission lists; dedupe permissions.
        jq -s '
            .[0] as $a | .[1] as $b |
            $a
            | .hooks = (reduce (($b.hooks // {}) | to_entries[]) as $e
                (($a.hooks // {}); .[$e.key] = ((.[$e.key] // []) + $e.value)))
            | .permissions = (reduce (($b.permissions // {}) | to_entries[]) as $e
                (($a.permissions // {}); .[$e.key] = (((.[$e.key] // []) + $e.value) | unique)))
        ' .claude/settings.json "$dir/settings.json" >"$tmp"
        mv "$tmp" .claude/settings.json
    fi
    if [ -f "$dir/config.sh" ]; then
        cat "$dir/config.sh" >>.claude/hooks/config.sh
    fi
    if [ -f "$dir/pack.md" ]; then
        while IFS= read -r line; do
            case "$line" in
                rules:*)
                    local spec="${line#rules: }" file desc
                    file="${spec%% — *}"; desc="${spec#* — }"
                    RULE_ROWS="${RULE_ROWS}- [\`.claude/rules/$file\`](.claude/rules/$file): $desc
"
                    ;;
                hook:*)
                    local spec="${line#hook: }" file kind guards
                    IFS='|' read -r file kind guards <<<"$spec"
                    file="$(echo "$file" | xargs)"; kind="$(echo "$kind" | xargs)"; guards="$(echo "$guards" | sed 's/^ *//')"
                    HOOK_ROWS="${HOOK_ROWS}| [\`$file\`](hooks/$file) | $kind | $guards |
"
                    ;;
            esac
        done <"$dir/pack.md"
    fi
}

if [ "$STACK" = "astro" ]; then
    apply_overlay "stacks/astro"
    STACK_SUMMARY="Astro 7 (static output, Vercel adapter) · Tailwind 4 · TypeScript strict · ESLint + Prettier · Vitest · Playwright + axe · $PM. Conventions: [\`.claude/rules/astro.md\`](.claude/rules/astro.md)."
else
    STACK_SUMMARY="<!-- Describe the stack: framework, styling, language, test tools, package manager, hosting. Then update the commands table in .claude/rules/verification.md to match package.json. -->"
fi

for pack in "${PACK_LIST[@]}"; do
    [ -z "$pack" ] && continue
    apply_overlay "optional/$pack"
done

# The CLAUDE.md rules list and HOOKS.md table get one row per added file.
python3 - "$RULE_ROWS" "$HOOK_ROWS" <<'PY'
import sys
rules, hooks = sys.argv[1], sys.argv[2]
for path, marker, rows in (("CLAUDE.md", "<!-- init:rules -->\n", rules),
                           (".claude/HOOKS.md", "<!-- init:hooks -->\n", hooks)):
    text = open(path).read()
    open(path, "w").write(text.replace(marker, rows))
PY

# npm: drop pnpm-only package.json fields.
if [ "$PM" = "npm" ] && [ -f package.json ]; then
    tmp="$(mktemp)"
    jq 'del(.packageManager, .pnpm)' package.json >"$tmp" && mv "$tmp" package.json
    sed -i 's/pnpm-lock.yaml/package-lock.json/' .prettierignore 2>/dev/null || true
fi

# --- fill placeholders ---------------------------------------------------------
SUMMARY_SHORT="$(printf '%s' "$SUMMARY" | head -c 155)"
export NAME SUMMARY SUMMARY_SHORT OWNER RUN PACKAGE_NAME SITE_URL STACK_SUMMARY
export LOCALE="${LOCALE:-es}"

git ls-files -co --exclude-standard -z \
    | grep -zv -e '^optional/' -e '^stacks/' -e '^scripts/init.sh$' \
    | xargs -0 grep -lZ '{{' 2>/dev/null \
    | xargs -0 -r python3 -c '
import os, sys
subs = {
    "{{PROJECT_NAME}}": os.environ["NAME"],
    "{{PROJECT_SUMMARY_SHORT}}": os.environ["SUMMARY_SHORT"],
    "{{PROJECT_SUMMARY}}": os.environ["SUMMARY"],
    "{{OWNER}}": os.environ["OWNER"],
    "{{RUN}}": os.environ["RUN"],
    "{{PACKAGE_NAME}}": os.environ["PACKAGE_NAME"],
    "{{SITE_URL}}": os.environ["SITE_URL"],
    "{{STACK_SUMMARY}}": os.environ["STACK_SUMMARY"],
    "{{I18N_LOCALE}}": os.environ["LOCALE"],
}
def js_string(v):
    # The quote style Prettier (singleQuote) would pick.
    if "\x27" in v and "\x22" not in v:
        return "\x22" + v + "\x22"
    return "\x27" + v.replace("\\", "\\\\").replace("\x27", "\\\x27") + "\x27"
for path in sys.argv[1:]:
    with open(path, encoding="utf-8") as f:
        text = f.read()
    new = text
    if path.endswith((".ts", ".mjs", ".js")):
        for k, v in subs.items():
            new = new.replace("\x27" + k + "\x27", js_string(v))
    for k, v in subs.items():
        new = new.replace(k, v)
    if new != text:
        with open(path, "w", encoding="utf-8") as f:
            f.write(new)
'

# --- project README --------------------------------------------------------------
cat >README.md <<EOF
# $NAME

$SUMMARY

## Getting started

\`\`\`bash
$PM install
$RUN dev
\`\`\`

## Working with Claude Code

This repo is set up for Claude Code. Start with [\`CLAUDE.md\`](CLAUDE.md);
the workflow and agents are in [\`.claude/AGENTS_TOPOLOGY.md\`](.claude/AGENTS_TOPOLOGY.md),
and the task lifecycle in [\`tasks/README.md\`](tasks/README.md).
EOF

# --- clean up the template machinery ----------------------------------------------
rm -rf optional stacks
rm -f scripts/init.sh
rmdir scripts 2>/dev/null || true
chmod +x .claude/hooks/*.sh .claude/hooks/*.py

# --- git remote -------------------------------------------------------------------
if [ "$SET_REMOTE" = "1" ] && git remote get-url origin >/dev/null 2>&1; then
    url="$(git remote get-url origin)"
    slug=""
    case "$url" in
        https://github.com/*) slug="${url#https://github.com/}" ;;
        git@github.com:*) slug="${url#git@github.com:}" ;;
        ssh://git@github.com/*) slug="${url#ssh://git@github.com/}" ;;
    esac
    slug="${slug%.git}"
    if [ -n "$slug" ]; then
        git remote set-url origin "git@$SSH_HOST:$slug.git"
        echo "Remote origin -> git@$SSH_HOST:$slug.git"
    fi
fi

LEFT="$(git ls-files -co --exclude-standard | xargs grep -l '{{[A-Z_]*}}' 2>/dev/null || true)"

cat <<EOF

Done. Next:
  1. Review the changes:   git status && git diff
  2. Fill in CLAUDE.md:    'What this project is' and the Iron rules table
  3. Edit hook settings:   .claude/hooks/config.sh (protected branches, secret env vars)
EOF
if [ "$STACK" = "astro" ]; then
    echo "  4. Install and verify:  $PM install && $RUN lint && $RUN typecheck && $RUN test && $RUN build"
else
    echo "  4. Scaffold your app, then update .claude/rules/verification.md to match its scripts"
fi
cat <<EOF
  5. Test the hooks:       .claude/hooks/test-hooks.sh
  6. Commit:               git add -A && git commit -m "chore: initialize from claude-project-template"
EOF
if [ -n "$LEFT" ]; then
    echo
    echo "Placeholders still to fill by hand:"
    printf '%s\n' "$LEFT" | sed 's/^/  /'
fi
