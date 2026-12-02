# Architecture rules

<!-- Fill in once the project's shape is settled. Good entries are
     structural invariants a reviewer can check in a diff, each citing the
     doc that decided it. Examples from past projects:

- Module dependency direction is one-way: `src/data/` → `src/lib/` →
  `src/components/` → `src/pages/`. Nothing imports upward.
  (docs/02-architecture.md § Modules)
- Everything is prerendered. A route that sets `prerender = false` is an
  architectural decision to justify in the PR. (docs/02 § Rendering)
- Browser code (`public/**`, client islands) never imports server modules
  that hold credentials. (docs/02 § Layers)
- All persistence goes through one store interface; feature code never
  imports the storage library directly.
- Interfaces are written and reviewed before implementations. A new module
  boundary starts with a typed interface and a doc comment stating its
  contract.

If a rule can be checked mechanically, back it with a hook or a lint rule
(see .claude/HOOKS.md). -->

- Docs win over code. If an implementation would diverge from a spec in
  `docs/`, stop, propose the doc change, and commit it first.
