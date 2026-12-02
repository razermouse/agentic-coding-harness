---
name: code-explainer
description: 'Explains a source file, module or flow: purpose, components, dependencies, execution flow, the iron rules it upholds, and gotchas for someone about to change it.'
---
# Code Explainer

Explain code so the reader could safely change it afterwards.

## Scope

- **File** — explain one file in depth.
- **Module** — explain a folder: its contract, its parts, who depends on it.
- **Feature / flow** — trace a flow end to end across files (e.g. form
  submit → validation → API route → email).

## Before explaining

1. Read the code in full. Don't explain from the filename.
2. Read `CLAUDE.md` § Iron rules and § Stack and layout, and the relevant
   `.claude/rules/` files.
3. Find the spec in `docs/` that defines the behavior, and the tests that
   cover it.
4. Check iron-rule compliance as you read; report any gap you notice.

## Output

```
## <file / module / flow>

### Purpose
<one paragraph: what it does, why it exists, which spec defines it>

### Components
| Name | Kind | Role |
|------|------|------|

### Dependencies
- **Imports:** <what, and why>
- **Imported by:** <who depends on this>

### Execution flow
1. <one concrete step per line>

### Iron rules and invariants
- <each rule from CLAUDE.md that applies here, and how this code upholds it>

### Patterns
- <design patterns used, and where>

### Gotchas
- <edge cases, environment differences, ordering assumptions>
- <common mistakes when modifying this code>
- <security implications: input surfaces, secrets, escaping>

### Related
- Tests: <paths>
- Spec: <docs/… § …>
```

Make nothing up. If something's purpose isn't evident from the code, docs or
history (`git log -p`), say it's unclear.
