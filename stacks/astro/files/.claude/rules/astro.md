# Astro conventions

Stack: Astro 7 (static output, Vercel adapter), Tailwind 4 (`@theme` tokens
in `src/styles/global.css`), TypeScript strict. See also
[`code-style.md`](./code-style.md).

## Files

| Thing | Convention |
| ----- | ---------- |
| Components | `src/components/<layer>/PascalCase.astro` |
| Pages | `src/pages/kebab-case.astro`; dynamic routes `[slug].astro` |
| Layouts | `src/layouts/PascalCase.astro` |
| Facts | `src/lib/constants.ts` |

## TypeScript

- Strict mode stays on. No `any` without an inline comment saying why;
  prefer `unknown` and narrow it.
- `as const` on constant objects. Discriminated unions over optional fields
  for alternative states.
- Prefer `const`; `let` only when reassignment is the point.
- Validate trust-boundary data (API routes, form posts, content
  collections) with a schema.

## Naming and imports

- Components and layouts `PascalCase`; modules, pages, CSS and images
  `kebab-case`; functions and variables `camelCase`; event-handler props
  start with `on`.
- Use the `@/…` alias for anything outside the current folder. Never
  `../../`.
- Group imports: types, framework, third-party, local, with a blank line
  between groups. No unused imports.
- No `console.log` in committed code.

## `.astro` file order

1. Type imports
2. Component imports
3. Data / content imports
4. `interface Props`
5. Props destructuring with defaults
6. Derived values / class composition
7. Markup
8. `<style>` only for what Tailwind can't express

## Rules

- **Zero JS by default.** Add a `<script>` or a client island only when the
  task requires interactivity; say why in the PR.
- **Static by default.** A route with `export const prerender = false` is an
  architectural decision for the task file, not a convenience.
- **Component layers:** primitives import nothing from the project;
  composites import primitives; sections import primitives and composites;
  layouts import any of those. A section never imports a section.
- **Tokens, not values.** Colors, fonts and spacing come from the `@theme`
  tokens via Tailwind utilities. No raw hex in components.
- **Every page uses `BaseLayout`** with a unique `title` and `description`.
- Images go through `astro:assets` (`<Image>`) with explicit `alt`, `width`
  and `height`.
- The `post-import-alias` hook flags `../../` imports; `post-format-lint`
  runs Prettier and ESLint on each edited file.
