# Code style

Formatters, linters and the type checker enforce the mechanical parts; see
[`verification.md`](./verification.md). Language-specific conventions are in
the stack's rules file (listed in `CLAUDE.md` § Rules files). This file covers
what tools can't.

## Naming

- Names say what a thing is, in full words: `volunteer_application` /
  `volunteerApplication`, not `vApp`. Follow the language's case conventions
  (stack rules file).
- Booleans read as questions: `is_` / `has_` / `should_` (or `is` / `has` /
  `should`).
- Constants are `UPPER_SNAKE_CASE`.

## Types and boundaries

- The type checker runs in its strict mode and stays there. A type escape
  hatch (`any`, `@ts-ignore`, `# type: ignore`, `cast`) needs a comment
  saying why.
- Validate data at trust boundaries (API inputs, form posts, CLI args, env
  vars, file imports, webhook bodies) with a schema or explicit checks, not a
  cast.

## Structure

- Facts (contact details, prices, dates, counts, URLs) live in one module
  and are imported, never retyped.
- Extract a shared abstraction on the third real occurrence of the same
  concept, not the second.
- Keep logic pure where you can — no I/O, globals or clock — so it's
  trivially testable; push side effects to the edges.
- A file over ~300 lines is a smell, not a rule.
- No commented-out code, no dead branches, no debug prints in committed
  code, no TODO without a task or issue link.
- Errors are handled meaningfully or surfaced with context. Never swallowed.
- Comments explain a non-obvious *why*, never *what* the code does.
- No new dependency unless the task asks for it. Verify the package exists,
  check its license (MIT/BSD/Apache-2.0/ISC), and justify it in the PR.
