# ledger

Postgres schema for customer wallets: forward-only SQL migrations in `migrations/`, pgTAP tests in `tests/`.

## Commands

- Apply the migrations to your local database: `./scripts/apply.sh` (needs `DATABASE_URL`).
- Tests run only in CI (`.github/workflows/db.yml`); there is no local test command.

## Rules

- Add a migration as the next number: `migrations/NNNN_description.sql`. Never edit a shipped migration.
- Amounts are `numeric(12,2)` in the account's currency; never use floats.
- We target Postgres 15.
- Schema notes for agents: `docs/schema.md`. Read it before writing a migration.
