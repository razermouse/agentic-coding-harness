# Accessibility rules

WCAG 2.1 AA is a requirement, not polish. Assume older eyes, older devices,
unsteady connections, screen readers, keyboards and limited technical
confidence. Simple and obvious beats clever.

## Every page

- One `<h1>`; headings in order with no skipped levels.
- Landmarks: `<header>`, `<nav>`, `<main>`, `<footer>`. A skip link to
  `<main>` is the first focusable element.
- `<html lang>` matches the page's language.
- Every page has a unique, descriptive `<title>`.
- The page works and reads in order with CSS off and at 200% zoom; no
  horizontal scroll at 320px wide.

## Every component

- Native elements first: `<button>` for actions, `<a href>` for navigation.
  Never a click handler on a `<div>` or `<span>`.
- Every `<img>` has `alt`; decorative images use `alt=""`. Alt describes the
  content, never the medium ("photo of…").
- Text contrast 4.5:1 (3:1 for large text and UI boundaries), in every theme.
- Targets at least 44×44px.
- Visible focus on every interactive element. Never remove an outline without
  a visible replacement.
- Form fields have a programmatic `<label>`; errors are announced and say how
  to fix them; required fields are marked in text, not only color.
- Color never carries meaning alone.
- Motion respects `prefers-reduced-motion`. No autoplay with sound.
- Links that open a new tab say so and carry `rel="noopener"`.

## Checks

- The `post-a11y-check` hook flags what a grep can be right about
  ([`HOOKS.md`](../HOOKS.md)).
- An axe scan runs in the e2e suite if the stack ships one; a new page gets a
  scan.
- Contrast, heading order across a page, focus order and screen-reader
  behavior need real analysis: `/review-code` and a human.
