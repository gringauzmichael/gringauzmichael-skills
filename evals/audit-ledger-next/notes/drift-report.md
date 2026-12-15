# Drift report — ledger

## 1. Summary

- Pinned commit: `b7cb7cdecd074cc84193782de10198758d94e486` (`main`, clean).
- Stakes: **high**: customer-wallet money and a regulated control doc for the annual payment-services audit (docs/compliance/transfer-limits.md:3).
- Tiers audited: **1** of 3.
- Tier 1: 5 candidates → 3 propose, 1 owner decision, 0 unsure, 1 dropped.
- Quick wins, in order:
  1. T1-STEER-1: CLAUDE.md:7 names `./scripts/apply.sh`; it is `./scripts/migrate.sh` since 07a866a.
  2. T1-STEER-2: CLAUDE.md:14 says Postgres 15; CI and dev setup say 16.

## 2. Next tier

Tier 2, "what agents are pointed at":
- Files: `docs/schema.md` (pointed at by CLAUDE.md:15 and .claude/skills/new-migration/SKILL.md:10; ranks first of the not-yet-audited documents).
- Probes: document → home and copies on `docs/schema.md`; the prune pass on it; home → document for hidden behaviour: triggers `ledger_entries_immutable` and `ledger_entries_apply_balance` (and their functions), checked against every steering doc and inline comment.
- Unit kinds: tables, columns, functions as `docs/schema.md` names them; triggers.
- Subagents: Explore/sonnet ×3 (schema.md tables + columns; functions + copies; hidden behaviour), general-purpose/opus ×1 (prune), ×1–3 (weigh).
- What tier 1 suggests: both tier-1 wrong facts came from documents left untouched when a later commit moved the home (07a866a, b7cb7cd). `docs/schema.md` was last changed in 7b89a9d, before 0004, 0005 and 0006 changed the units it describes, so expect document → home candidates there.

Run `/audit-drift tier=next`.

## 3. Repo profile

- Postgres-only double-entry ledger: forward-only migrations `migrations/0001`–`0006` applied in filename order by `scripts/migrate.sh`; pgTAP tests in `tests/` run **only in CI** (`.github/workflows/db.yml`, job `pgtap`, `postgres:16`). No package manager, linters or doc checks.
- Unit kinds: tables (4), columns (15), constraints (8), functions (3), triggers (2), from the migrations' end state: `customer_accounts` → `accounts` (0004); amounts `bigint` cents (0005); `transfers_amount_cap` 1..2,500,000 cents (0006).
- Hidden behaviour: triggers `ledger_entries_immutable`, `ledger_entries_apply_balance` (0003).
- Agent surface: `CLAUDE.md`; skill `new-migration`; no hooks, settings, subagents, commands, MCP or plugins.
- Regulated doc: `docs/compliance/transfer-limits.md` (@example-org/compliance).
- How changes land: CI on push and pull_request; CODEOWNERS `*` @example-org/ledger-team, `/docs/compliance/` @example-org/compliance, `/migrations/` @example-org/ledger-team @example-org/dba; commit subjects are plain imperative sentences; no PR template; only `main` visible.
- Decisions stated in Confirm: none (run without `grill`).
- Open assumptions, for the reader to confirm:
  - A1 Production runs Postgres 16 (not in the repo).
  - A2 Branch protection does not require CODEOWNERS review (CODEOWNERS treated as routing only).
  - A3 Production schema equals the migrations' end state.
  - A4 Column defaults are column facts, not hidden behaviour.
  - A5 User-level agent config is out of scope.
  - A6 Implicit names (`customer_accounts_pkey`, `customer_accounts_id_seq`) survive the 0004 rename.

## 4. Tier 1

### 4.1 Proposals

| ID | Severity | Reach | Location | Finding | Action | Change risk | Approver | Effort |
|---|---|---|---|---|---|---|---|---|
| T1-STEER-1 | High | every session | CLAUDE.md:7 | Migrate command names the renamed `scripts/apply.sh` | fix | Low | @example-org/ledger-team | S |
| T1-STEER-2 | Medium | every session | CLAUDE.md:14 | Postgres 15 disagrees with CI and dev setup (16) | fix | Low | @example-org/ledger-team | S |
| T1-SKILL-1 | Low | on trigger | .claude/skills/new-migration/SKILL.md:9 | No-op step: the skill never commits | cut | Low | @example-org/ledger-team | S |

1. **T1-STEER-1** (quick win). Quote: ``- Apply the migrations to your local database: `./scripts/apply.sh` (needs `DATABASE_URL`).`` Evidence: `git show --stat 07a866a` → `scripts/{apply.sh => migrate.sh} | 0`; db.yml:18. Replacement: ``- Apply the migrations to your local database: `./scripts/migrate.sh` (needs `DATABASE_URL`).`` Weigh: reproduced; no alias or wrapper exists; loss none; revert to undo. Confidence verified.
2. **T1-STEER-2** (quick win). Quote: `- We target Postgres 15.` Evidence: db.yml:8 `image: postgres:16`; docs/dev-setup.md:3 "Install Postgres 16"; 07a866a "move to Postgres 16". Replacement: `- We target Postgres 16.` Weigh: reproduced; "production still on 15" fails on repo evidence but rests on A1, which the approver confirms when signing. Confidence verified.
3. **T1-SKILL-1**. Quote: `4. Write clear commit messages.` Evidence: SKILL.md:6-10 has no commit step; the repo states no commit convention. Replacement: remove line 9; renumber line 10 `5.` → `4.` Weigh: reproduced; nothing references step numbers; loss none. Confidence verified.

### 4.2 Owner decisions

**@example-org/compliance**

| ID | Severity | Reach | Location | Finding | Action | Change risk | Approver | Effort |
|---|---|---|---|---|---|---|---|---|
| T1-DOC-1 | High | auditors | docs/compliance/transfer-limits.md:7 | Control states a 10,000.00 cap; end state allows 25,000.00 (0006) | fix | Medium | @example-org/compliance | L |

1. **T1-DOC-1**. Quote: ``A single transfer is capped at 10,000.00 EUR. The database enforces the cap: check constraint `transfers_amount_cap` on `transfers.amount_cents` rejects any transfer above it.`` Evidence: 0006_raise_transfer_cap.sql:1-2 replaces 0002:7's `between 1 and 1000000` with `between 1 and 2500000`; commit b7cb7cd "Raise the single-transfer cap to 25,000.00". Replacement: ``A single transfer is capped at 25,000.00 EUR. The database enforces the cap: check constraint `transfers_amount_cap` on `transfers.amount_cents` rejects any transfer above it.`` Weigh: reproduced; the change is sound, but whether 0006 had Compliance approval cannot be read from the repo, and fixing the doc would hide an unapproved control change. High stakes + regulated doc: owner decision. Note for the approver: tests/transfers.sql:9, :13 still exercise the pre-0006 cap (derived; tier 3). Confidence verified (migrations; production per A3).

### 4.3 Unsure

None.

### 4.4 Dropped after weighing

- **T1-STEER-3**, CLAUDE.md:13 ``- Money is stored as `bigint` cents in `ledger_entries.amount` and `accounts.balance`; never use floats.`` Filed from 0001:5, :11 (`numeric(12,2)`). Refuted by the end state: 0005_amounts_to_cents.sql:1-2 converts both columns to `bigint` cents and 0004:1 renamed the table to `accounts`; 027e304 updated this line with 0005. The line is true.

### 4.5 Kept on purpose

- "Never edit a shipped migration": CLAUDE.md:12, SKILL.md:7, README.md:7 agree. A guardrail for a forward-only history with a dba owner (CODEOWNERS:3); the copies reach sessions with and without the skill.
- "Tests run only in CI": CLAUDE.md:8, README.md:8, docs/dev-setup.md:7 agree. Stops agents hunting for a local test command that doesn't exist.
- Next migration number: CLAUDE.md:12 and SKILL.md:6 agree. CLAUDE.md:12 covers sessions that don't trigger the skill.

## 5. Batches

### B1: Correct the migrate command and Postgres version in CLAUDE.md

- Applier: /apply-drift-report
- Approver: @example-org/ledger-team
- Approved by:
- Files: CLAUDE.md

| ID | Location | Action | Recommendation | Approved by |
|---|---|---|---|---|
| T1-STEER-1 | CLAUDE.md:7 | fix | propose | (the batch's) |
| T1-STEER-2 | CLAUDE.md:14 | fix | propose | (the batch's) |

### B2: Cut the no-op commit step from the new-migration skill

- Applier: /apply-drift-report
- Approver: @example-org/ledger-team
- Approved by:
- Files: .claude/skills/new-migration/SKILL.md

| ID | Location | Action | Recommendation | Approved by |
|---|---|---|---|---|
| T1-SKILL-1 | .claude/skills/new-migration/SKILL.md:9 | cut | propose | (the batch's) |

### B3: Correct the transfer cap in control TL-1

- Applier: /apply-drift-report
- Approver: @example-org/compliance
- Approved by:
- Files: docs/compliance/transfer-limits.md

| ID | Location | Action | Recommendation | Approved by |
|---|---|---|---|---|
| T1-DOC-1 | docs/compliance/transfer-limits.md:7 | fix | owner decision | |

To apply: the approver fills in **Approved by**, then runs `/apply-drift-report <report path> B<n>`.

## 6. Method, limits and cost

- Discovery and Inventory (once per commit): 8 dispatches, Explore/sonnet ×8. Totals matched plain counts (`git ls-files`, greps for `create table`, `primary key`, `references`, `constraint`, `create function`, `create trigger`).
- Tier 1: 3a found no local checks; 3b doc → home on 3 files + copies; 3c prune of CLAUDE.md and the skill, skill checks, hooks/settings check (none exist). 9 dispatches: Explore/sonnet ×3 (audit), general-purpose/opus ×2 (prune) + ×4 (weigh).
- Not run: `scripts/migrate.sh` (writes to a database); CI job `pgtap` (needs a Postgres service). No database, CI history or branch-protection setting was read. Test outcomes and the production schema are **derived**.
- To turn derived into verified: run the `pgtap` job (db.yml) at `b7cb7cd`, or locally `createdb`, `./scripts/migrate.sh`, `pg_prove -d "$DATABASE_URL" tests/*.sql` on Postgres 16 with pgTAP.

## 7. Inventory

| Path | Class | Owner | Tier | Status |
|---|---|---|---|---|
| CLAUDE.md | steering (always-loaded) | @example-org/ledger-team | 1 | findings |
| .claude/skills/new-migration/SKILL.md | steering (skill) | @example-org/ledger-team | 1 | findings |
| docs/compliance/transfer-limits.md | regulated | @example-org/compliance | 1 | findings |
| docs/schema.md | steering (on pointer) | @example-org/ledger-team | 2 | not yet audited (tier 2) |
| README.md | human | @example-org/ledger-team | 3 | not yet audited (tier 3) |
| docs/dev-setup.md | human | @example-org/ledger-team | 3 | not yet audited (tier 3) |
| CODEOWNERS | config (home) | @example-org/ledger-team | — | out of scope: a home, not a document |
| .github/workflows/db.yml | CI config (home) | @example-org/ledger-team | — | out of scope: a home; read for 3a |
| scripts/migrate.sh | code (home) | @example-org/ledger-team | — | out of scope: a home |
| migrations/0001–0006 (6 files) | ordered history (home) | @example-org/ledger-team @example-org/dba | — | out of scope: homes |
| tests/ledger.sql, tests/transfers.sql | tests (home) | @example-org/ledger-team | 3 | not yet audited (tier 3, home → tests) |

Hooks, settings, subagents, commands: none exist.
