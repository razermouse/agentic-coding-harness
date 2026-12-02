# Data integrity rules

<!-- Fill in this project's real data contract: the tables, which rows users
     may see (e.g. a status filter every query keeps), and which fields the
     client reads by name. -->

- **Inspect the live schema before planning a change** (the provider's MCP
  tools), never what a doc says it is.
- **Migrations use the direct (unpooled) connection**; runtime code uses the
  pooled one. Never swap them, and never import the runtime DB client into a
  migration.
- **Never put a connection string in a command.** `set -a; source .env;
  set +a`, then run the script ([`security.md`](./security.md) § Secrets).
- **Migration scripts are run once, by hand, then committed** as a permanent
  audit record. Never run on startup or imported by app code. Make them
  idempotent: they get run twice.
- **Report actual row counts** — in the output, the commit message and the
  task file. Intended counts are not results.
- **The field contract is by name.** When a query's output shape changes,
  update every consumer (API, client constants, types, tests) in the same
  task. Nothing throws when this breaks.
- **Any change to what a user reads** (an address, a phone, hours, a status)
  is high risk however small the diff: plan, approve, back up, verify.
- **Running a migration needs approval every time**
  ([`working-rules.md`](./working-rules.md)).
