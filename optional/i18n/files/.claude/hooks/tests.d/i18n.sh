# Sourced by test-hooks.sh.
echo "== post-i18n-parity (advisory) =="
advisory "names twin for a page"           yes "$HOOKS/post-i18n-parity.sh" "$(W "$ROOT/src/pages/about.astro" 'x')"
advisory "names twin for a localized page" yes "$HOOKS/post-i18n-parity.sh" "$(W "$ROOT/src/pages/${I18N_LOCALE:-es}/about.astro" 'x')"
advisory "ignores lib code"                no  "$HOOKS/post-i18n-parity.sh" "$(W "$ROOT/src/lib/a.ts" 'x')"
advisory "ignores styles"                  no  "$HOOKS/post-i18n-parity.sh" "$(W "$ROOT/src/styles/a.css" 'x')"
