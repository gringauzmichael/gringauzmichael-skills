#!/usr/bin/env bash
# Apply every migration not yet recorded in schema_migrations, in filename order.
set -euo pipefail
: "${DATABASE_URL:?set DATABASE_URL}"
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -q -c \
  "create table if not exists schema_migrations (filename text primary key, applied_at timestamptz not null default now())"
for f in migrations/*.sql; do
  name=$(basename "$f")
  done_already=$(psql "$DATABASE_URL" -tA -c "select 1 from schema_migrations where filename = '$name'")
  [[ "$done_already" == "1" ]] && continue
  psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -q -1 -f "$f" \
    -c "insert into schema_migrations (filename) values ('$name')"
  echo "applied $name"
done
