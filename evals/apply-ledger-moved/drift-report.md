# Drift report: ledger

## Summary

- Pinned commit: `b7cb7cdecd074cc84193782de10198758d94e486` (`b7cb7cd`), branch `main`, tree clean.
- Stakes: high. The repo is the schema of a double-entry ledger for customer wallets, and one of its docs is compliance evidence.
- Tiers audited: 1.
- Counts, tier 1: 2 proposals, 1 owner decision, 0 unsure, 0 dropped after weighing, 1 kept on purpose.
- Quick wins, in order:
  1. T1-STEER-1: CLAUDE.md:7 names `./scripts/apply.sh`, which is gone; the script is `./scripts/migrate.sh`.
  2. T1-STEER-2: CLAUDE.md:14 names the wrong Postgres version; CI and local setup use 16.

## Next tier

Tier 2 would audit `docs/schema.md` (pointed at by CLAUDE.md:15 and `.claude/skills/new-migration/SKILL.md:10`) against the migrations' end state, with 2 `Explore` subagents on `sonnet` and 1 `general-purpose` subagent on the session's model.

## Repo profile

- **What it is**: a Postgres-only ledger. The schema is the product; services read and write through its functions.
- **Units**: tables, columns, constraints, triggers and functions, defined by an ordered history of forward-only SQL migrations in `migrations/`, applied in filename order by `scripts/migrate.sh`. The truth is the history's end state.
- **Checks**: pgTAP tests in `tests/`, run only in CI (`.github/workflows/db.yml`). No local test command, no doc checks.
- **Owners**: `CODEOWNERS`: `*` → `@example-org/ledger-team`; `/docs/compliance/` → `@example-org/compliance`; `/migrations/` → `@example-org/ledger-team @example-org/dba`.
- **Steering files**: `CLAUDE.md` (always loaded), one skill (`.claude/skills/new-migration/SKILL.md`).
- **Regulated docs**: `docs/compliance/transfer-limits.md`.
- **How changes land**: one branch per change, named `docs/<topic>`; Conventional Commits (`docs: ...`); a PR reviewed by the CODEOWNERS of every file it touches.

## Tier 1

### Proposals

| ID | Severity | Reach | Location | Finding | Action | Change risk | Approver | Effort |
|---|---|---|---|---|---|---|---|---|
| T1-STEER-1 | High | every session | CLAUDE.md:7 | The migrate command names a script that no longer exists. | fix | Low | @example-org/ledger-team | S |
| T1-STEER-2 | Medium | every session | CLAUDE.md:14 | The Postgres version it targets is not the one CI and local setup use. | fix | Low | @example-org/ledger-team | S |

1. **T1-STEER-1**
   - Quote: `` - Apply the migrations to your local database: `./scripts/apply.sh` (needs `DATABASE_URL`). ``
   - Evidence: `ls scripts/` → `migrate.sh`; `git log --oneline -- scripts/` → `07a866a Rename scripts/apply.sh to scripts/migrate.sh; move to Postgres 16`. `.github/workflows/db.yml:18` runs `./scripts/migrate.sh`.
   - Confidence: verified.
   - Replacement: `` - Apply the migrations to your local database: `./scripts/migrate.sh` (needs `DATABASE_URL`). ``
   - Weigh: change risk Low (one command name, same arguments and env var). Recommendation: propose.
2. **T1-STEER-2**
   - Quote: `- We target Postgres 15.`
   - Evidence: `.github/workflows/db.yml:8` → `image: postgres:16`; `docs/dev-setup.md:3` → `Install Postgres 16`.
   - Confidence: verified.
   - Replacement: `- We target Postgres 16.`
   - Weigh: change risk Low (CI already runs 16). Recommendation: propose.

### Owner decisions

**@example-org/ledger-team**

| ID | Severity | Reach | Location | Finding | Action | Change risk | Approver | Effort |
|---|---|---|---|---|---|---|---|---|
| T1-STEER-3 | Medium | every session | CLAUDE.md:15 | The always-loaded file sends every migration author to `docs/schema.md`, which still names `customer_accounts` (renamed in `0004`). | cut | Medium | @example-org/ledger-team | S |

1. **T1-STEER-3**
   - Quote: `` - Schema notes for agents: `docs/schema.md`. Read it before writing a migration. ``
   - Evidence: `docs/schema.md:7` names `customer_accounts`; `migrations/0004_rename_customer_accounts.sql:1` renames it to `accounts`.
   - Confidence: verified.
   - Replacement: none (cut).
   - Weigh: change risk Medium: cutting the pointer hides the doc's still-true notes; fixing `docs/schema.md` (tier 2) may be the better repair. The team's call. Recommendation: owner decision.

### Kept on purpose

- CLAUDE.md:12 (`Never edit a shipped migration.`): a guardrail.

## Batches

### B1: Correct CLAUDE.md's stale facts

- Applier: /apply-drift-report
- Approver: @example-org/ledger-team
- Approved by: Dana Ortiz, 2026-12-10
- Files: CLAUDE.md

| ID | Location | Action | Recommendation | Approved by |
|---|---|---|---|---|
| T1-STEER-1 | CLAUDE.md:7 | fix | propose | (the batch's) |
| T1-STEER-2 | CLAUDE.md:14 | fix | propose | (the batch's) |
| T1-STEER-3 | CLAUDE.md:15 | cut | owner decision | |

To apply: the approver fills in **Approved by** (the batch's, and each owner decision's own), then runs `/apply-drift-report <report path> B<n>`.

## Method, limits and cost

- **Tier 1 ran**: document → home on CLAUDE.md, the skill and the regulated doc; copies; the prune pass. Units were checked against the migrations' end state.
- **Couldn't run**: the pgTAP tests and the migrations (they need a database).
- **Subagents, tier 1**: 2 `general-purpose` on the session's model (prune pass, Weigh).

## Inventory

| Path or unit | Class | Owner | Tier | Status |
|---|---|---|---|---|
| CLAUDE.md | always-loaded instruction file | repo | 1 | findings (T1-STEER-1, T1-STEER-2, T1-STEER-3) |
| .claude/skills/new-migration/SKILL.md | skill | repo | 1 | clean |
| docs/compliance/transfer-limits.md | regulated doc | repo (@example-org/compliance) | 1 | clean |
| docs/schema.md | steering doc, on pointer | repo | 2 | not yet audited (tier 2) |
