# Sourced by test-hooks.sh.
echo "== post-a11y-check (advisory) =="
advisory "warns on img without alt"        yes "$HOOKS/post-a11y-check.sh" "$(W src/pages/a.astro '<img src="x.png">')"
advisory "warns on alt naming the medium"  yes "$HOOKS/post-a11y-check.sh" "$(W src/pages/a.astro '<img src="x.png" alt="photo">')"
advisory "warns on div onclick"            yes "$HOOKS/post-a11y-check.sh" "$(W src/c/A.tsx '<div onClick={go}>Go</div>')"
advisory "warns on outline-none alone"     yes "$HOOKS/post-a11y-check.sh" "$(W src/c/A.astro '<a class="outline-none" href="/">x</a>')"
advisory "allows decorative alt"           no  "$HOOKS/post-a11y-check.sh" "$(W src/pages/a.astro '<img src="x.png" alt="">')"
advisory "allows outline with focus ring"  no  "$HOOKS/post-a11y-check.sh" "$(W src/c/A.astro '<a class="outline-none focus-visible:ring-2" href="/">x</a>')"
advisory "ignores non-markup files"        no  "$HOOKS/post-a11y-check.sh" "$(W src/lib/a.ts 'const img = "<img src=x>";')"
