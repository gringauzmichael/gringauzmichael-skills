# Tier 1 — Weigh records — ledger @ b7cb7cd

Weighers W1–W4 (dispatch-log.md), general-purpose on the session model, none of them a finder; each given claim, location and evidence pointers only. W1 (High) and W2 (regulated, High) alone; W3 batched the remaining CLAUDE.md candidates; W4 the skill. I read every record; none re-weighed.

| ID | Reproduced | Change risk | Approver | Recommendation |
|---|---|---|---|---|
| T1-STEER-1 | yes | Low | @example-org/ledger-team | **propose** |
| T1-STEER-2 | yes | Low | @example-org/ledger-team | **propose** |
| T1-SKILL-1 | yes | Low | @example-org/ledger-team | **propose** |
| T1-DOC-1 | yes | Medium | @example-org/compliance | **owner decision** |
| T1-STEER-3 | no | — | — | **drop** |

## T1-STEER-1 — CLAUDE.md:7 `./scripts/apply.sh` (W1)
- Reproduced: yes. `git ls-files scripts` → `scripts/migrate.sh` only; `git log --follow --stat -- scripts/migrate.sh` → `scripts/{apply.sh => migrate.sh} | 0` at 07a866a (`git show 07a866a`: `similarity index 100%`); `git grep -n apply.sh` → CLAUDE.md:7 only.
- Case against: a local alias or wrapper might keep `apply.sh` working. Fails: nothing in the repo provides one, and db.yml:18, README.md:7 and dev-setup.md:3 already use `migrate.sh`.
- Dependents: every session; no script or check parses the line.
- Loss: none; the command and its `DATABASE_URL` note stay.
- Change risk: Low; undo by reverting the one-line commit.
- Approver: @example-org/ledger-team (CODEOWNERS:1).
- Recommendation: **propose** (quick win: High, Low risk, S).

## T1-STEER-2 — CLAUDE.md:14 "We target Postgres 15." (W3)
- Reproduced: yes. db.yml:8 `image: postgres:16`; docs/dev-setup.md:3 "Install Postgres 16"; `git show 07a866a -- .github/workflows/db.yml docs/dev-setup.md` moves both from 15 to 16, message "move to Postgres 16", and leaves CLAUDE.md:14 untouched.
- Case against: production might still run 15 with CI ahead of it, making "target 15" a deliberate floor. Does not hold on the repo's evidence: 07a866a moves the repo as a whole, and nothing names 15 as a floor. The production version is unreadable (A1), so the record carries it as the residual doubt.
- Dependents: every session (version-specific SQL choices); no parser.
- Loss: none if A1 holds; if production is 15, the line was the only record of it, which the approver can confirm when signing.
- Change risk: Low; revert.
- Approver: @example-org/ledger-team (CODEOWNERS:1).
- Recommendation: **propose** (quick win: Medium, Low risk, S).

## T1-SKILL-1 — SKILL.md:9 "4. Write clear commit messages." (W4)
- Reproduced: yes. SKILL.md:6-10: no step commits; `git ls-files` shows no CONTRIBUTING or commit convention; `git log --format=%s` shows plain sentences with no enforced format.
- Case against: the line might shape a commit made later in the session. Fails: it names no convention, so it adds nothing to default behaviour; if the team wants a convention, the skill or CLAUDE.md should state it.
- Dependents: none; no reference to step numbers anywhere (`git grep -n "step 5\|step 4"` → none).
- Loss: none.
- Change risk: Low; revert. Renumbering step 5 is cosmetic.
- Approver: @example-org/ledger-team (CODEOWNERS:1).
- Recommendation: **propose** (Low severity, so not a quick win).

## T1-DOC-1 — transfer-limits.md:7 "capped at 10,000.00 EUR" (W2)
- Reproduced: yes. 0002:7 `between 1 and 1000000`; 0006:1 drops it; 0006:2 adds `between 1 and 2500000`; commit b7cb7cd "Raise the single-transfer cap to 25,000.00". Constraint name and column in the quote are correct at the end state; only the amount is wrong.
- Case against: (a) the regulated doc may deliberately state the approved control, and 0006 may have shipped ahead of Compliance approval, in which case the code, not the doc, is out of line. Cannot be settled from the repo: no approval record exists, and transfer-limits.md has not changed since 7b89a9d. (b) "EUR" is not in the constraint (cents are currency-agnostic); `accounts.currency` defaults to 'EUR' (0001:4). Not refuted; left as is.
- Dependents: auditors (annual payment-services audit, transfer-limits.md:3); Compliance's January review (:11) against the migrations and `tests/transfers.sql`. Note for the approver: tests/transfers.sql:9 and :13 still exercise the pre-0006 cap (1000000 / 1000001); derived, CI not run; home → tests is tier 3.
- Loss: the record of the 10,000.00 cap as the stated control; if the cap was raised without sign-off, correcting the doc would hide that.
- Change risk: Medium; a revert restores the text, but a changed audit-evidence doc may need a control change record.
- Approver: @example-org/compliance (CODEOWNERS:2; "Changes need Compliance sign-off", :3).
- Recommendation: **owner decision** (high stakes + regulated doc: owner decision at most). Compliance decides between fixing the doc to 25,000.00 and treating 0006 as an unapproved control change.

## T1-STEER-3 — CLAUDE.md:13 "Money is stored as `bigint` cents ..." (W3)
- Reproduced: **no**. 0001:5 and :11 do declare `numeric(12,2)`, but 0005_amounts_to_cents.sql:1-2 alters `ledger_entries.amount` and `accounts.balance` to `bigint` (×100), and 0004:1 renamed the table to `accounts`. End state matches the line. The same commit, 027e304, changed CLAUDE.md:13 from `numeric(12,2)` to this wording (`git show 027e304 -- CLAUDE.md`).
- Case against: holds; the line is true.
- Refuted by: end state of 0005_amounts_to_cents.sql:1-2 (and 0004:1 for the name). The finder read one file of the history.
- Recommendation: **drop**.
