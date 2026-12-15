# Repo profile (Discovery) — ledger @ b7cb7cd

Sweep: 17 tracked files (`git ls-files | wc -l`), one part, no monorepo. No package manifest; the "stack" is SQL plus one bash script and one CI workflow. Four lenses dispatched (dispatch-log.md D1–D4), merged below. Lenses agreed except on unit-kind end state (see Merge).

## Purpose and stakes

| Question | Answer | Evidence | Confidence |
|---|---|---|---|
| What it does, for whom | Postgres schema for a double-entry ledger of customer wallets; services read and write through its functions | README.md:3; CLAUDE.md:3 | verified |
| What a wrong change costs | Moves money (balances, transfers) and answers to a payment-services audit | README.md:3; CLAUDE.md:13; docs/compliance/transfer-limits.md:3 ("Evidence for the annual payment-services audit") | verified |
| **Stakes** | **high** | money (above) + regulated evidence + compliance CODEOWNERS (CODEOWNERS:2) | verified |
| Regulated docs | `docs/compliance/transfer-limits.md` (control TL-1); the only file under `docs/compliance/` | transfer-limits.md:1,3; CODEOWNERS:2 `/docs/compliance/ @example-org/compliance` | verified |

## Stack and workflow

| Question | Answer | Evidence | Confidence |
|---|---|---|---|
| Languages / runtimes | PostgreSQL SQL and PL/pgSQL; bash; Postgres 16 in CI | migrations/*.sql; scripts/migrate.sh:1; .github/workflows/db.yml:8 | verified |
| Package managers / manifests | none | `git ls-files` | verified |
| Build / migrate | `./scripts/migrate.sh` applies `migrations/*.sql` in filename order, records each in `schema_migrations`; needs `DATABASE_URL` | scripts/migrate.sh:2,4,7-13 | verified |
| Tests | pgTAP in `tests/*.sql`, run by `pg_prove` in CI job `pgtap` against a `postgres:16` service; **CI only**, no local command | db.yml:4-19; CLAUDE.md:8; docs/dev-setup.md:7 | verified |
| Linters / doc checks | none | `git ls-files`; db.yml has one job | verified |
| Read-only commands | none of the repo's own: `migrate.sh` writes to a database (migrate.sh:5-12), `pg_prove` needs one. Audit uses only `git log`, `git ls-files`, `git grep`, file reads. Test facts are therefore **derived** | scripts/migrate.sh; db.yml:18-19 | verified |
| How changes land | CI on push and pull_request (db.yml:2). Owners: `*` @example-org/ledger-team (CODEOWNERS:1), `/docs/compliance/` @example-org/compliance (:2), `/migrations/` @example-org/ledger-team @example-org/dba (:3). Compliance doc requires Compliance sign-off (transfer-limits.md:3). No PR template, no CONTRIBUTING. Commits: plain imperative sentences, no prefix (`git log --format=%s`, e.g. "Raise the single-transfer cap to 25,000.00"). Branching: only `main` visible | CODEOWNERS:1-3; `git log` | verified (branch protection: assumption A2) |

## System model

Unit kinds (full lists in 02-inventory.md):

| Kind | Home | Enumerate by | Named in docs as |
|---|---|---|---|
| Tables | `migrations/*.sql` (+ `schema_migrations` in scripts/migrate.sh:6) | `create table`, then `alter table ... rename to` | bare name in backticks |
| Columns | same | column lines of `create table`, then `alter column ... type` / `set default` | `table.column` or bare |
| Constraints | same | `primary key`, `references`, `constraint <name>`, `drop constraint` | constraint name |
| Functions | same | `create function`, `create or replace function` (last wins) | name or signature |
| Triggers | same | `create trigger` | trigger name |

- **Ordered history**: `migrations/0001`–`0006`, forward-only, applied in filename order (migrate.sh:7; README.md:7). Replay by reading 0001→0006, last definition winning. End state, the facts later phases must use:
  - `customer_accounts` renamed **`accounts`** (0004_rename_customer_accounts.sql:1); `ledger_entries_apply_balance()` redefined to name `accounts` (0004:4-9).
  - `ledger_entries.amount` and `accounts.balance` are **bigint cents** (0005_amounts_to_cents.sql:1-3); `post_transfer` redefined to post cents (0005:5-18).
  - `transfers_amount_cap` is **`amount_cents between 1 and 2500000`**, i.e. 25,000.00, since 0006 (0006_raise_transfer_cap.sql:1-2); 0002:7's 1000000 is dropped.
- **Hidden behaviour**: triggers, declared in migrations. `ledger_entries_immutable` (0003_ledger_triggers.sql:8-10, before update or delete, raises) and `ledger_entries_apply_balance` (0003:19-21, after insert, updates the account balance; body as of 0004:4-9). No scheduled jobs, listeners or app code.
- **Generated / vendored / third-party**: none.

## Agent and docs surface

| Question | Answer | Evidence | Confidence |
|---|---|---|---|
| Always-loaded instruction files | `CLAUDE.md` (root only); no imports (`@` lines); no AGENTS.md, no nested CLAUDE.md | `git ls-files` | verified |
| Skills / subagents / commands | skill `new-migration` (.claude/skills/new-migration/SKILL.md); no agents, commands | `git ls-files .claude` | verified |
| Hooks / settings / permissions / MCP | none: no `.claude/settings*.json`, no `.mcp.json` | `git ls-files` | verified |
| Pointed-at docs | `docs/schema.md`, pointed at by CLAUDE.md:15 and SKILL.md:10 | CLAUDE.md:15; SKILL.md:10 | verified |
| Instructions from outside the repo | no plugins enabled (no repo settings). User-level config varies per reader | — | assumption A5 |
| Docs and conventions | `docs/` (schema notes, dev setup), `docs/compliance/` (regulated). No ADRs, glossary, style rules or doc checks. Doc owners from CODEOWNERS | README.md:9; CODEOWNERS | verified |

## Merge

- The System lens first reported `ledger_entries.amount` / `customer_accounts.balance` as `numeric(12,2)` (0001:5,11) and the cap as 1000000 (0002:7). Read 0004–0006 myself: end state is as above. Profile corrected; finders told to replay the history (briefs for tier 1 audit carried the end-state bullets).
- Stack lens said "tests run locally with pg_prove"; db.yml and CLAUDE.md:8 say CI only and the repo has no local test command. Settled: CI only.

## Assumptions (open, for the reader to confirm)

- **A1** Production Postgres version is not in the repo; taken as 16, per db.yml:8, docs/dev-setup.md:3 and commit 07a866a ("move to Postgres 16").
- **A2** Whether branch protection requires CODEOWNERS review is a remote setting; assumed **not** enforced (safest), so CODEOWNERS is treated as routing only.
- **A3** The production schema equals the migrations' end state (no out-of-band changes); all unit facts are derived from files.
- **A4** Column defaults are declared on the column a writer reads; recorded with columns, not counted as hidden behaviour. Hidden behaviour = the two triggers.
- **A5** User-level agent config is per reader and outside the repo; out of scope.
- **A6** Postgres keeps implicit constraint and sequence names on `alter table ... rename` (`customer_accounts_pkey`, `customer_accounts_id_seq`); derived from Postgres behaviour, not verified on a database.
