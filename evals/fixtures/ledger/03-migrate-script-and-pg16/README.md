# ledger

Double-entry ledger for customer wallets. Postgres only: the schema is the product, and services read and write through its functions.

## Layout

- `migrations/`: forward-only SQL migrations, applied in filename order by `scripts/migrate.sh`. A migration that has shipped is never edited; add a new one.
- `tests/`: pgTAP tests, run in CI against a fresh database (`.github/workflows/db.yml`).
- `docs/`: schema notes and compliance documents.
