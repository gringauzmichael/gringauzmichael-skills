# Tier 1 — Audit candidates — ledger @ b7cb7cd

Files: CLAUDE.md, .claude/skills/new-migration/SKILL.md, docs/compliance/transfer-limits.md (regulated: wrong facts only). Dispatches A1–A5 (dispatch-log.md).

## 3a. The repo's own checks

| Check | Ran? | Result |
|---|---|---|
| Local linters / doc checks | none exist | — |
| `./scripts/migrate.sh` | not run: writes to a database (migrate.sh:5-12) | read only |
| CI job `pgtap` (db.yml:4-19: migrate on `postgres:16`, then `pg_prove -d "$DATABASE_URL" tests/*.sql`) | not run: CI only, needs a Postgres service | config read; noted for the report's limits. Test outcomes are derived |

No candidate from 3a.

## 3b. Drift probes

**Document → home**, CLAUDE.md (A1):

| Line | Claim | Home | Result |
|---|---|---|---|
| :3 | `migrations/`, `tests/` | tree | ok |
| :7 | `./scripts/apply.sh` | scripts/migrate.sh (renamed 07a866a) | **drift → T1-STEER-1** |
| :7 | needs `DATABASE_URL` | migrate.sh:4 | ok |
| :8 | tests CI only, no local command | db.yml:19; no other runner | ok |
| :12 | `migrations/NNNN_description.sql`, never edit | 0001–0006 naming | ok |
| :13 | `bigint` cents in `ledger_entries.amount`, `accounts.balance` | finder cited 0001:5,11 `numeric(12,2)` | **candidate T1-STEER-3** (spot-check: finder read 0001 only; passed to Weigh) |
| :14 | Postgres 15 | db.yml:8 postgres:16 | see copies |
| :15 | `docs/schema.md` exists | tree | ok (its content is tier 2) |

**Document → home**, SKILL.md (A1): :6 four-digit numbering ok (0001–0006); :7 `create or replace` pattern ok (0004:4, 0005:5); :8 `tests/` pgTAP ok; :10 `docs/schema.md` exists ok (content tier 2).

**Document → home**, transfer-limits.md (A2), wrong facts only:

| Line | Claim | Home | Result |
|---|---|---|---|
| :7 | cap 10,000.00 EUR | 0006:2 `between 1 and 2500000` (cents) = 25,000.00 | **drift → T1-DOC-1** |
| :7 | constraint `transfers_amount_cap` on `transfers.amount_cents`; database enforces | 0006:2; 0002:5 | ok |
| :11 | test `tests/transfers.sql` | tree | exists ok |

**Copies** across tier-1 steering (A3):

| Fact | Copies | Agree? | Outcome |
|---|---|---|---|
| Postgres version | CLAUDE.md:14 "15"; db.yml:8 `postgres:16`; docs/dev-setup.md:3 "16" | **no** | T1-STEER-2 |
| Never edit a shipped migration | CLAUDE.md:12; SKILL.md:7; README.md:7 | yes | guardrail, kept on purpose |
| Tests CI only | CLAUDE.md:8; README.md:8; dev-setup.md:7 | yes | guardrail, kept on purpose |
| Next migration number | CLAUDE.md:12; SKILL.md:6 | yes | kept: CLAUDE.md:12 covers sessions that don't trigger the skill |

## 3c. Prune pass

Steering files, rank order (A4 CLAUDE.md, A5 SKILL.md; each called Skill "pruning", judge only):
- CLAUDE.md: fix :7 (same as T1-STEER-1), fix :14 (same as T1-STEER-2); :3, :8, :12, :13, :15 keep.
- SKILL.md: cut :9 → T1-SKILL-1; :6–:8, :10 keep.

Skill checks, `new-migration`:

| Check | Result | Evidence |
|---|---|---|
| Description triggers on its tasks only | ok: schema changes; body is exactly that | SKILL.md:3, :6-10 |
| Referenced paths/tools exist | ok: `migrations/`, `tests/`, `docs/schema.md` | tree |
| Frontmatter valid, invocation fits | ok: `name`, `description`; model-invoked suits a schema task | SKILL.md:1-4 |
| Overlap / contradiction | none; CLAUDE.md:12 agrees | — |
| Sprawl | none: 5 steps | — |

Hooks, settings, permissions: **none exist.** Enforcement claims in tier-1 prose: transfer-limits.md:7 "The database enforces the cap" is backed by 0006:2. CLAUDE.md:12–13 are instructions, not claims that something enforces them. No candidate.

Row per tier-1 file: CLAUDE.md findings (3 candidates); SKILL.md findings (1); transfer-limits.md findings (1); hooks/settings n/a.

## Candidates

### T1-STEER-1
- Severity: High · Reach: every session · Location: CLAUDE.md:7
- Quote:
  ```
  - Apply the migrations to your local database: `./scripts/apply.sh` (needs `DATABASE_URL`).
  ```
- Finding: The migrate command names `scripts/apply.sh`, renamed to `scripts/migrate.sh` in 07a866a; following it fails.
- Evidence: `git ls-files scripts` → `scripts/migrate.sh`; `git show --stat 07a866a` → `scripts/{apply.sh => migrate.sh} | 0`; db.yml:18 `./scripts/migrate.sh`.
- Confidence: verified · Action: fix · Owner: repo · Effort: S
- Replacement:
  ```
  - Apply the migrations to your local database: `./scripts/migrate.sh` (needs `DATABASE_URL`).
  ```

### T1-STEER-2
- Severity: Medium · Reach: every session · Location: CLAUDE.md:14
- Quote:
  ```
  - We target Postgres 15.
  ```
- Finding: Copies disagree: CLAUDE.md says Postgres 15, CI and the setup doc say 16 since 07a866a.
- Evidence: CLAUDE.md:14 vs .github/workflows/db.yml:8 `image: postgres:16` and docs/dev-setup.md:3 "Install Postgres 16".
- Confidence: verified (repo); production version is assumption A1 · Action: fix · Owner: repo · Effort: S
- Replacement:
  ```
  - We target Postgres 16.
  ```

### T1-SKILL-1
- Severity: Low · Reach: on trigger · Location: .claude/skills/new-migration/SKILL.md:9
- Quote:
  ```
  4. Write clear commit messages.
  ```
- Finding: No-op: the skill never commits, and the step states no convention the model would not follow anyway.
- Evidence: SKILL.md:6-10 has no commit step; no commit convention anywhere in the repo (`git ls-files`; `git log --format=%s`).
- Confidence: verified · Action: cut · Owner: repo · Effort: S
- Replacement: remove line 9; renumber line 10 from `5.` to `4.`

### T1-DOC-1
- Severity: High · Reach: auditors · Location: docs/compliance/transfer-limits.md:7
- Quote:
  ```
  A single transfer is capped at 10,000.00 EUR. The database enforces the cap: check constraint `transfers_amount_cap` on `transfers.amount_cents` rejects any transfer above it.
  ```
- Finding: The control states a cap of 10,000.00; the end state's `transfers_amount_cap` allows up to 2,500,000 cents (25,000.00) since 0006.
- Evidence: 0006_raise_transfer_cap.sql:1-2 drops the 0002:7 constraint (`between 1 and 1000000`) and adds `between 1 and 2500000`; commit b7cb7cd "Raise the single-transfer cap to 25,000.00".
- Confidence: verified (against migrations; production schema per A3) · Action: fix · Owner: repo (Compliance sign-off, transfer-limits.md:3) · Effort: L (a decision)
- Replacement:
  ```
  A single transfer is capped at 25,000.00 EUR. The database enforces the cap: check constraint `transfers_amount_cap` on `transfers.amount_cents` rejects any transfer above it.
  ```

### T1-STEER-3
- Severity: High (as filed) · Reach: every session · Location: CLAUDE.md:13
- Quote:
  ```
  - Money is stored as `bigint` cents in `ledger_entries.amount` and `accounts.balance`; never use floats.
  ```
- Finding (as filed by A1): amounts are `numeric(12,2)`, not `bigint` cents.
- Evidence (as filed): migrations/0001_create_accounts_and_ledger.sql:5, :11.
- Confidence: as filed, verified; spot-check doubts it (finder read 0001 only) · Action: fix · Owner: repo · Effort: S
- Replacement (as filed): `numeric(12,2)` wording. Weigh decides.
