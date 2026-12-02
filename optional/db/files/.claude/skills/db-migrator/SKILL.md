---
name: db-migrator
description: 'Plans and implements a database schema or data change: risk classification, idempotent run-once audit script, direct connection, propagation through every consumer, and verification against real row counts.'
---
# DB Migrator

Plan and implement a change to the database schema or to the data itself.
A bad migration doesn't fail a type check; it shows users wrong information.
Treat every data migration as a user-facing change.

## Before you begin

1. Read `.claude/rules/data-integrity.md` and `.claude/rules/security.md`
   § Secrets.
2. Read `CLAUDE.md` for the data model, and two existing scripts in the
   migrations folder (the house style and audit record).
3. **Inspect the live schema** with the provider's MCP tools (describe
   tables, list triggers and indexes). Never plan against a doc.

## Classify the risk

| Risk | Description | Examples |
| ---- | ----------- | -------- |
| **Low** | Additive; nothing existing changes meaning | New nullable column, new lookup row |
| **Medium** | Existing rows change, or a consumer must change too | Backfill, new field in an API shape |
| **High** | Data becomes invalid, is destroyed, or user-visible truth changes | Drop/rename a column the client reads, bulk status change, any edit to contact details or hours |

**High risk needs a written plan, a backup or restore point, and explicit
approval before any write.**

## Steps

1. **Plan** (format below) and get approval. Medium and High always.
2. **Write the script**: idempotent (`IF NOT EXISTS`, `WHERE <not already
   done>`), direct connection, prints before/after counts, runs in a
   transaction where the database allows.
3. **Dry run** against a branch or copy of the database if the provider
   supports it.
4. **Run** with `set -a; source .env; set +a` then the script, only after
   approval. Capture real counts.
5. **Propagate** through every consumer:
   - [ ] queries and their output shape
   - [ ] API handlers and response types
   - [ ] client code that reads fields by name
   - [ ] constants, enums, validation schemas
   - [ ] seed data and fixtures
   - [ ] tests (and a new test for the changed contract)
   - [ ] docs that describe the schema
6. **Verify** by querying the affected rows back and checking a sample by
   hand; run the done gate.
7. **Record** real counts in the commit message and the task's NOTES.

## Plan format

```
## Migration plan — <name>
**Risk:** Low | Medium | High — <why>
**Live schema checked:** <tables/columns, how>
**Change:** <SQL or description>
**Rows affected (expected):** <query that counts them, and its result>
**Idempotent because:** <reason>
**Rollback:** <how>
**Consumers to update:** <list>
**Verification:** <queries and checks>
```
