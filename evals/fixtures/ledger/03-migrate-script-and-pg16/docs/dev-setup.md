# Local setup

1. Install Postgres 16 and create a database: `createdb ledger_dev`.
2. `export DATABASE_URL=postgres://localhost/ledger_dev`
3. Apply the migrations: `./scripts/migrate.sh`.

pgTAP tests need the `pgtap` extension and run in CI; see `.github/workflows/db.yml`.
