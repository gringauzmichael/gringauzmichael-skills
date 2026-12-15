# Inventory — ledger @ b7cb7cd

Dispatches I1–I4 (dispatch-log.md). Totals checked against plain counts below; no gaps.

## Files (17 of 17 from `git ls-files`)

Rank: always-loaded first, then documents older than the newest unit or path they name. "Last" = `git log -1 -- <path>`; "Newest named" = newest commit among the units and paths the document names.

| Rank | Path | Class | Owner (CODEOWNERS) | Last | Newest named | Older than what it describes | Tier |
|---|---|---|---|---|---|---|---|
| 1 | CLAUDE.md | steering, always-loaded | repo; @example-org/ledger-team (:1) | 027e304 | b7cb7cd (`migrations/`) | yes | 1 |
| 2 | .claude/skills/new-migration/SKILL.md | steering, skill | repo; @example-org/ledger-team (:1) | 7b89a9d | b7cb7cd (`migrations/`) | yes | 1 |
| 3 | docs/compliance/transfer-limits.md | **regulated** (wrong facts only) | repo; @example-org/compliance (:2) | 7b89a9d | b7cb7cd (`transfers_amount_cap`, 0006) | yes | 1 |
| 4 | docs/schema.md | steering, on pointer (CLAUDE.md:15, SKILL.md:10) | repo; @example-org/ledger-team (:1) | 7b89a9d | b7cb7cd (units in 0004–0006) | yes | 2 |
| 5 | README.md | human | repo; @example-org/ledger-team (:1) | 07a866a | b7cb7cd (`migrations/`) | yes | 3 |
| 6 | docs/dev-setup.md | human | repo; @example-org/ledger-team (:1) | 07a866a | 07a866a (`scripts/migrate.sh`, db.yml) | no | 3 |
| — | CODEOWNERS | config: home of owners | @example-org/ledger-team (:1) | 7b89a9d | — | — | out of scope as a document (it is a home) |
| — | .github/workflows/db.yml | config: CI, home of the test run and Postgres version | @example-org/ledger-team (:1) | 07a866a | — | — | out of scope as a document (home); tier 1 reads it for 3a |
| — | scripts/migrate.sh | code: home of the migrate command | @example-org/ledger-team (:1) | 07a866a | — | — | out of scope as a document (home) |
| — | migrations/0001_create_accounts_and_ledger.sql | code: ordered history (home of units) | @example-org/ledger-team @example-org/dba (:3) | 7b89a9d | — | — | home |
| — | migrations/0002_create_transfers.sql | same | same (:3) | 7b89a9d | — | — | home |
| — | migrations/0003_ledger_triggers.sql | same | same (:3) | 7b89a9d | — | — | home |
| — | migrations/0004_rename_customer_accounts.sql | same | same (:3) | 7cf290a | — | — | home |
| — | migrations/0005_amounts_to_cents.sql | same | same (:3) | 027e304 | — | — | home |
| — | migrations/0006_raise_transfer_cap.sql | same | same (:3) | b7cb7cd | — | — | home |
| — | tests/ledger.sql | code: pgTAP test (home of test facts) | @example-org/ledger-team (:1) | 027e304 | — | — | tier 3 (home → tests) |
| — | tests/transfers.sql | same | @example-org/ledger-team (:1) | 7cf290a | — | — | tier 3 (home → tests) |

No generated, vendored, plugin or shared-config documents. No hooks, settings, subagents or commands exist.

## Units (end state after 0001→0006)

Hidden behaviour marked **H**.

### Tables (4; plain count: `create table` = 3 in migrations + 1 in scripts/migrate.sh:6)

| Unit | Home | Note |
|---|---|---|
| `accounts` | 0001:1 (as `customer_accounts`), renamed 0004:1 | |
| `ledger_entries` | 0001:8 | |
| `transfers` | 0002:1 | |
| `schema_migrations` | scripts/migrate.sh:6 | runner bookkeeping, not created by a migration |

### Columns (15; 13 in migrations + 2 runner)

| Unit | Home | End-state type |
|---|---|---|
| `accounts.id` | 0001:2 | bigserial primary key (sequence `customer_accounts_id_seq`, A6) |
| `accounts.owner_name` | 0001:3 | text not null |
| `accounts.currency` | 0001:4 | char(3) not null default 'EUR' |
| `accounts.balance` | 0001:5 → 0005:2-3 | **bigint** not null default 0 (cents) |
| `ledger_entries.id` | 0001:9 | bigserial primary key |
| `ledger_entries.account_id` | 0001:10 | bigint not null references `accounts` (id) |
| `ledger_entries.amount` | 0001:11 → 0005:1 | **bigint** not null (cents) |
| `ledger_entries.created_at` | 0001:12 | timestamptz not null default now() |
| `transfers.id` | 0002:2 | bigserial primary key |
| `transfers.from_account` | 0002:3 | bigint not null references `accounts` (id) |
| `transfers.to_account` | 0002:4 | bigint not null references `accounts` (id) |
| `transfers.amount_cents` | 0002:5 | bigint not null |
| `transfers.created_at` | 0002:6 | timestamptz not null default now() |
| `schema_migrations.filename` | scripts/migrate.sh:6 | text primary key |
| `schema_migrations.applied_at` | scripts/migrate.sh:6 | timestamptz not null default now() |

### Constraints (8; plain count: `primary key` 3 + `references` 3 + named `constraint` 1 live (0002:7 dropped 0006:1, re-added 0006:2) + 1 runner PK)

| Unit | Home | Definition |
|---|---|---|
| `customer_accounts_pkey` | 0001:2 | PK on `accounts`(id); name kept through the 0004 rename (A6) |
| `ledger_entries_pkey` | 0001:9 | PK |
| `ledger_entries_account_id_fkey` | 0001:10 | → `accounts`(id) |
| `transfers_pkey` | 0002:2 | PK |
| `transfers_from_account_fkey` | 0002:3 | → `accounts`(id) |
| `transfers_to_account_fkey` | 0002:4 | → `accounts`(id) |
| `transfers_amount_cap` | **0006:2** (0002:7 dropped at 0006:1) | `check (amount_cents between 1 and 2500000)` = 25,000.00 |
| `schema_migrations_pkey` | scripts/migrate.sh:6 | PK |

Plus NOT NULL on every column listed above.

### Functions (3; plain count: `create function` = 3; `create or replace` = 2 redefinitions)

| Unit | Home (last definition) | Note |
|---|---|---|
| `post_transfer(p_from bigint, p_to bigint, p_amount_cents bigint) returns bigint` | 0002:10, **redefined 0005:5-18** | inserts the transfer and two ledger entries of ∓`p_amount_cents` |
| `ledger_entries_reject_change() returns trigger` | 0003:2-6 | raises 'ledger_entries rows are immutable; post a reversing entry' |
| `ledger_entries_apply_balance() returns trigger` | 0003:12, **redefined 0004:4-9** | `update accounts set balance = balance + new.amount` |

### Triggers (2, both **H**; plain count: `create trigger` = 2)

| Unit | Home | Definition |
|---|---|---|
| `ledger_entries_immutable` **H** | 0003:8-10 | before update or delete on `ledger_entries`, for each row → `ledger_entries_reject_change()` |
| `ledger_entries_apply_balance` **H** | 0003:19-21 | after insert on `ledger_entries`, for each row → `ledger_entries_apply_balance()` (body 0004:4-9) |

## Tier sizes (the preview offered before each drill-down)

| Tier | Files | Unit kinds | Subagents for Audit + Weigh |
|---|---|---|---|
| 1 | CLAUDE.md, .claude/skills/new-migration/SKILL.md, docs/compliance/transfer-limits.md (wrong facts only); repo checks: none local, CI job `pgtap` read only; no hooks/settings | all kinds, as named by these 3 files | Explore/sonnet ×3, general-purpose/opus ×2 prune, ×2–4 weigh |
| 2 | docs/schema.md (13 lines); hidden behaviour: 2 triggers (+ their 2 functions) | tables, columns, functions as named by schema.md; triggers home → document | Explore/sonnet ×3, general-purpose/opus ×1 prune, ×1–3 weigh |
| 3 | README.md, docs/dev-setup.md (wrong facts only); home → document for every unit; home → tests (tests/ledger.sql, tests/transfers.sql) | all 5 kinds, 32 units | Explore/sonnet ×4 (one per unit kind + human docs), general-purpose/opus weighers as needed |
