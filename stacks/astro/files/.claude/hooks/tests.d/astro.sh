# Sourced by test-hooks.sh.
echo "== post-import-alias (advisory) =="
advisory "warns on ../../ import"   yes "$HOOKS/post-import-alias.sh" "$(W src/components/a/B.astro "import X from '../../lib/x';")"
advisory "allows @/ alias"          no  "$HOOKS/post-import-alias.sh" "$(W src/components/a/B.astro "import X from '@/lib/x';")"
advisory "allows ./ sibling"        no  "$HOOKS/post-import-alias.sh" "$(W src/components/a/B.astro "import X from './C.astro';")"
advisory "ignores tests/"           no  "$HOOKS/post-import-alias.sh" "$(W tests/unit/a.test.ts "import X from '../../src/x';")"
