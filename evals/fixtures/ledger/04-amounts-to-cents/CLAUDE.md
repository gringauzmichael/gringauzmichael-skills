# ledger

Postgres schema for customer wallets: forward-only SQL migrations in `migrations/`, pgTAP tests in `tests/`.

## Commands

- Apply the migrations to your local database: `./scripts/apply.sh` (needs `DATABASE_URL`).
- Tests run only in CI (`.github/workflows/db.yml`); there is no local test command.

## Rules

- Add a migration as the next number: `migrations/NNNN_description.sql`. Never edit a shipped migration.
- Money is stored as `bigint` cents in `ledger_entries.amount` and `accounts.balance`; never use floats.
- We target Postgres 15.
- Schema notes for agents: `docs/schema.md`. Read it before writing a migration.
