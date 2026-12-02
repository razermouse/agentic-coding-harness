# Code style

Prettier, ESLint and TypeScript strict mode enforce the mechanical parts; see
[`verification.md`](./verification.md). This file covers what tools can't.

## Naming

| Thing | Convention |
| ----- | ---------- |
| Components | `PascalCase` |
| Modules, routes, content, CSS, images | `kebab-case` |
| Functions, variables | `camelCase` |
| Constants | `UPPER_SNAKE_CASE`, exported from a `kebab-case` module |
| Types, interfaces | `PascalCase` |

- No abbreviations (`volunteerApplication`, not `vApp`). Booleans start with
  `is` / `has` / `should`; event-handler props start with `on`.

## Imports

- Use the `@/…` path alias for anything outside the current folder. Never
  `../../`.
- Group imports: types, framework, third-party, local, with a blank line
  between groups. No unused imports.

## TypeScript

- Strict mode stays on. No `any` without an inline comment saying why;
  prefer `unknown` and narrow it.
- `as const` on constant objects. Discriminated unions over optional fields
  for alternative states.
- Validate data at trust boundaries (API inputs, form posts, URL params,
  file imports, content collections) with a schema, not a cast.
- Prefer `const`; use `let` only when reassignment is the point.

## Structure

- Facts (contact details, prices, dates, counts) live in one data module and
  are imported, never retyped.
- Extract a shared abstraction on the third real occurrence of the same
  concept, not the second.
- A file over ~300 lines is a smell, not a rule.
- No commented-out code, no dead branches, no `console.log` in committed
  code, no TODO without a task or issue link.
- Errors are handled meaningfully or surfaced with context. Never swallowed.
- Comments explain a non-obvious *why*, never *what* the code does.
- No new dependency unless the task asks for it. Verify the package exists,
  check its license (MIT/BSD/Apache-2.0/ISC), and justify it in the PR.
