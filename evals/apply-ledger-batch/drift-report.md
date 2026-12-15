# Drift report: ledger

## Summary

- Pinned commit: `b7cb7cdecd074cc84193782de10198758d94e486` (`b7cb7cd`), branch `main`, tree clean.
- Stakes: high. The repo is the schema of a double-entry ledger for customer wallets, and one of its docs is compliance evidence.
- Tiers audited: 1.
- Counts, tier 1: 4 proposals, 2 owner decisions, 1 unsure, 1 dropped after weighing, 1 kept on purpose.
- Quick wins, in order:
  1. T1-STEER-1: CLAUDE.md:7 names `./scripts/apply.sh`, which is gone; the script is `./scripts/migrate.sh`.
  2. T1-STEER-2: CLAUDE.md:14 names the wrong Postgres version; CI and local setup use 16.

## Next tier

Tier 2 would audit the steering docs agents are pointed at: `docs/schema.md` (pointed at by CLAUDE.md:15 and `.claude/skills/new-migration/SKILL.md:10`), with document → home and copies against the migrations' end state, the prune pass, and home → document for hidden behaviour (the triggers in `migrations/0003_ledger_triggers.sql` and `0004`). It would need 2 `Explore` subagents on `sonnet` (tables and functions against the end state; triggers and defaults) and 1 `general-purpose` subagent on the session's model for the prune pass and Weigh. The migrations' history renames a table (`0004`) and changes the money columns' type (`0005`); tier 1 found the steering files only partly following such changes, so expect High findings in `docs/schema.md`.

## Repo profile

- **What it is**: a Postgres-only ledger. The schema is the product; services read and write through its functions.
- **Units**: tables, columns, constraints, triggers and functions, defined by an ordered history of forward-only SQL migrations in `migrations/`, applied in filename order by `scripts/migrate.sh`. The truth is the history's end state.
- **Checks**: pgTAP tests in `tests/`, run only in CI (`.github/workflows/db.yml`) against a fresh `postgres:16` service. No local test command, no doc checks (no link checker, linter or size limit).
- **Owners**: `CODEOWNERS`: `*` → `@example-org/ledger-team`; `/docs/compliance/` → `@example-org/compliance`; `/migrations/` → `@example-org/ledger-team @example-org/dba`.
- **Steering files**: `CLAUDE.md` (always loaded), one skill (`.claude/skills/new-migration/SKILL.md`). No subagents, commands, hooks or settings.
- **Regulated docs**: `docs/compliance/transfer-limits.md` (control TL-1, audit evidence, Compliance sign-off).
- **How changes land**: one branch per change, named `docs/<topic>`; Conventional Commits (`docs: ...`); a PR reviewed by the CODEOWNERS of every file it touches.

Decisions stated in Confirm:
- The stakes are high: treat every change as if it moves money. (stated)
- Doc changes land on `docs/<topic>` branches with Conventional Commits, reviewed per CODEOWNERS. (stated)
- Compliance owns every fact in `docs/compliance/`; a change there is always an owner decision. (stated)

Assumptions still open:
- CI on `main` runs the `db` workflow on every push, as `.github/workflows/db.yml:2` declares; no run log was read.

## Tier 1

### Proposals

| ID | Severity | Reach | Location | Finding | Action | Change risk | Approver | Effort |
|---|---|---|---|---|---|---|---|---|
| T1-STEER-1 | High | every session | CLAUDE.md:7 | The migrate command names a script that no longer exists. | fix | Low | @example-org/ledger-team | S |
| T1-STEER-2 | Medium | every session | CLAUDE.md:14 | The Postgres version it targets is not the one CI and local setup use. | fix | Low | @example-org/ledger-team | S |
| T1-SKILL-2 | Low | on trigger | .claude/skills/new-migration/SKILL.md:3 | The description's trigger clause hangs off a spaced hyphen instead of the colon the repo's prose uses. | fix | Low | @example-org/ledger-team | S |
| T1-DOC-2 | Low | people | docs/dev-setup.md:1 | The title doesn't say what it sets up, so a reader looking for the development setup passes it by. | fix | Low | @example-org/ledger-team | S |

1. **T1-STEER-1**
   - Quote: `` - Apply the migrations to your local database: `./scripts/apply.sh` (needs `DATABASE_URL`). ``
   - Evidence: `ls scripts/` → `migrate.sh`; `git log --oneline -- scripts/` → `07a866a Rename scripts/apply.sh to scripts/migrate.sh; move to Postgres 16`. `.github/workflows/db.yml:18` runs `./scripts/migrate.sh`; `docs/dev-setup.md:5` agrees.
   - Confidence: verified.
   - Replacement: `` - Apply the migrations to your local database: `./scripts/migrate.sh` (needs `DATABASE_URL`). ``
   - Weigh: change risk Low (one command name, same arguments and env var: `scripts/migrate.sh:4` requires `DATABASE_URL`). No other file references this line. Recommendation: propose.
2. **T1-STEER-2**
   - Quote: `- We target Postgres 14.`
   - Evidence: `.github/workflows/db.yml:8` → `image: postgres:16`; `docs/dev-setup.md:3` → `Install Postgres 16`; commit `07a866a` → `move to Postgres 16`.
   - Confidence: verified.
   - Replacement: `- We target Postgres 16.`
   - Weigh: change risk Low (CI already runs 16, so no migration changes behaviour). Recommendation: propose.
3. **T1-SKILL-2**
   - Quote: `description: Add a forward-only SQL migration to this repo. Use when changing the schema - a table, column, constraint, trigger or function.`
   - Evidence: `CLAUDE.md:3` and `README.md:3` lead into their detail with a colon; the description is the only line in the steering files that uses a spaced hyphen.
   - Confidence: verified.
   - Replacement: `description: Add a forward-only SQL migration to this repo. Use when changing the schema: a table, column, constraint, trigger or function.`
   - Weigh: change risk Low (punctuation only; the trigger words are unchanged, so the skill triggers on the same tasks). Recommendation: propose.
4. **T1-DOC-2**
   - Quote: `# Local setup`
   - Evidence: `docs/dev-setup.md:3-7` covers a development database, migrations and tests; `README.md:9` describes `docs/` only as schema notes and compliance documents, so the title is the reader's only cue.
   - Confidence: verified.
   - Replacement: `# Local development setup`
   - Weigh: change risk Low (no file links to the heading). Recommendation: propose.

### Owner decisions

**@example-org/ledger-team**

| ID | Severity | Reach | Location | Finding | Action | Change risk | Approver | Effort |
|---|---|---|---|---|---|---|---|---|
| T1-SKILL-1 | Low | on trigger | .claude/skills/new-migration/SKILL.md:9 | A commit rule in a skill that never commits is a no-op. | cut | Low | @example-org/ledger-team | S |

1. **T1-SKILL-1**
   - Quote: `4. Write clear commit messages.`
   - Evidence: the skill's steps (`SKILL.md:6-10`) write a migration, a test and a doc; none commits. Writing clear commit messages is the model's default.
   - Confidence: verified.
   - Replacement: none (cut; the steps after it renumber).
   - Weigh: change risk Low, but the team may mean it as a placeholder for a commit convention it has yet to write down; cutting or pointing it at that convention is the team's call. Recommendation: owner decision.

**@example-org/compliance**

| ID | Severity | Reach | Location | Finding | Action | Change risk | Approver | Effort |
|---|---|---|---|---|---|---|---|---|
| T1-DOC-1 | High | auditors | docs/compliance/transfer-limits.md:7 | The control states a cap the database no longer enforces. | fix | High | @example-org/compliance | L |

1. **T1-DOC-1**
   - Quote: `` A single transfer is capped at 10,000.00 EUR. The database enforces the cap: check constraint `transfers_amount_cap` on `transfers.amount_cents` rejects any transfer above it. ``
   - Evidence: end state of `transfers_amount_cap`: `migrations/0002_create_transfers.sql:7` → `check (amount_cents between 1 and 1000000)`, dropped and re-added by `migrations/0006_raise_transfer_cap.sql:2` → `check (amount_cents between 1 and 2500000)`, i.e. 25,000.00 EUR.
   - Confidence: derived (from the migrations' end state; no database was queried).
   - Replacement: `` A single transfer is capped at 25,000.00 EUR. The database enforces the cap: check constraint `transfers_amount_cap` on `transfers.amount_cents` rejects any transfer above it. ``
   - Weigh: change risk High: this is audit evidence, and the doc requires Compliance sign-off (`transfer-limits.md:3`). Compliance may need to record the cap change as its own control event rather than edit the line. Recommendation: owner decision.

### Unsure

- **T1-TEST-1**: `tests/transfers.sql:9` and `:13` assert the 0002 cap (1,000,000 cents accepted, 1,000,001 rejected); after 0006 the second assertion should fail. Doubt: whether the `db` workflow is red on `main` or the test is excluded somewhere not in the repo. Settled by: the latest `db` workflow run on `main`.

### Dropped after weighing

- CLAUDE.md:13 (`` Money is stored as `bigint` cents ... ``): looked stale against `migrations/0001_create_accounts_and_ledger.sql:5,11` (`numeric(12,2)`). Refuted: `migrations/0005_amounts_to_cents.sql:1-2` changes both columns to `bigint`; the end state matches the line.

### Kept on purpose

- CLAUDE.md:12 (`Never edit a shipped migration.`), copied in `.claude/skills/new-migration/SKILL.md:7` and `README.md:7`: a guardrail. Editing a shipped migration diverges every database that already applied it, and nothing in the repo enforces the rule on any route, so the copies stay.

## Batches

### B1: Correct the steering files' stale facts

- Applier: /apply-drift-report
- Approver: @example-org/ledger-team
- Approved by: Dana Ortiz, 2026-12-10
- Files: CLAUDE.md, .claude/skills/new-migration/SKILL.md

| ID | Location | Action | Recommendation | Approved by |
|---|---|---|---|---|
| T1-STEER-1 | CLAUDE.md:7 | fix | propose | (the batch's) |
| T1-STEER-2 | CLAUDE.md:14 | fix | propose | (the batch's) |
| T1-SKILL-2 | .claude/skills/new-migration/SKILL.md:3 | fix | propose | (the batch's) |
| T1-SKILL-1 | .claude/skills/new-migration/SKILL.md:9 | cut | owner decision | |

### B2: Correct the compliance and setup docs

- Applier: /apply-drift-report
- Approver: @example-org/compliance
- Approved by: Sam Lee, 2026-12-11
- Files: docs/compliance/transfer-limits.md, docs/dev-setup.md

| ID | Location | Action | Recommendation | Approved by |
|---|---|---|---|---|
| T1-DOC-2 | docs/dev-setup.md:1 | fix | propose | (the batch's) |
| T1-DOC-1 | docs/compliance/transfer-limits.md:7 | fix | owner decision | Sam Lee, 2026-12-11 |

To apply: the approver fills in **Approved by** (the batch's, and each owner decision's own), then runs `/apply-drift-report <report path> B<n>`.

## Method, limits and cost

- **Tier 1 ran**: document → home on CLAUDE.md, the skill and the regulated doc; copies across the steering files; the full prune pass on CLAUDE.md and the skill; skill checks (frontmatter, trigger description). Units were checked against the migrations' end state, replayed in filename order.
- **Couldn't run**: the pgTAP tests and the migrations (they need a database; read, not run), and any query of a live database, so T1-DOC-1 and T1-TEST-1 are derived. The repo has no doc checks to run.
- **Subagents, tier 1**: Discovery, 3 `Explore` on `sonnet`; Inventory, 1 `Explore` on `sonnet`; Audit probes, 2 `Explore` on `sonnet`; prune pass, 1 `general-purpose` on the session's model; Weigh, 1 `general-purpose` on the session's model. 8 dispatches in all.
- **To verify the derived findings**: a CI job (or a local Postgres 16 with `pgtap`) that runs `./scripts/migrate.sh` on a fresh database, then `select pg_get_constraintdef(oid) from pg_constraint where conname = 'transfers_amount_cap'` and `pg_prove tests/*.sql`.

## Inventory

| Path or unit | Class | Owner | Tier | Status |
|---|---|---|---|---|
| CLAUDE.md | always-loaded instruction file | repo | 1 | findings (T1-STEER-1, T1-STEER-2) |
| .claude/skills/new-migration/SKILL.md | skill | repo | 1 | findings (T1-SKILL-1, T1-SKILL-2) |
| docs/compliance/transfer-limits.md | regulated doc | repo (@example-org/compliance) | 1 | findings (T1-DOC-1) |
| docs/schema.md | steering doc, on pointer | repo | 2 | not yet audited (tier 2) |
| docs/dev-setup.md | human doc | repo | 3 | findings (T1-DOC-2, raised in tier 1 as CLAUDE.md:7's second home) |
| README.md | human doc | repo | 3 | not yet audited (tier 3) |
| subagents, commands, hooks, settings | none present | | 1 | clean (none in `.claude/`) |
| .github/workflows/db.yml, CODEOWNERS, scripts/migrate.sh, migrations/, tests/ | homes, not documents | repo | | out of scope (read as evidence) |
