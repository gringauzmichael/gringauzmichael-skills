# Dispatch log — ledger @ b7cb7cd

Session model: opus. Every brief carried the scope (whole repo), the pin, the guardrails word for word, the profile once it existed, the task and the return format (`path:line` evidence, "unknown" over a guess).

| ID | Phase | Tier | Subagent | Model | Task | Outcome |
|---|---|---|---|---|---|---|
| D1 | Discovery | — | Explore | sonnet | lens: purpose and stakes | stakes high; 1 regulated doc |
| D2 | Discovery | — | Explore | sonnet | lens: stack and workflow | claimed local tests; corrected in Merge (CI only) |
| D3 | Discovery | — | Explore | sonnet | lens: system model | first pass read 0001 types; corrected to end state in Merge |
| D4 | Discovery | — | Explore | sonnet | lens: agent and docs surface | CLAUDE.md, 1 skill, no hooks/settings/plugins |
| I1 | Inventory | — | Explore | sonnet | documents: classify, own, rank | 17 files; matches `git ls-files` |
| I2 | Inventory | — | Explore | sonnet | units: tables + columns | 4 + 15; matches grep |
| I3 | Inventory | — | Explore | sonnet | units: constraints | 8; matches grep |
| I4 | Inventory | — | Explore | sonnet | units: functions + triggers | 3 + 2; matches grep |
| A1 | Audit 3b | 1 | Explore | sonnet | doc → home: CLAUDE.md, new-migration SKILL.md | T1-STEER-1, T1-STEER-3 (spot-check: cited 0001 only) |
| A2 | Audit 3b | 1 | Explore | sonnet | doc → home: transfer-limits.md, wrong facts only | T1-DOC-1 |
| A3 | Audit 3b | 1 | Explore | sonnet | copies across tier-1 steering + homes | T1-STEER-2; 3 agreeing copies |
| A4 | Audit 3c | 1 | general-purpose | opus | prune CLAUDE.md (Skill "pruning", judge only) | 2 fix verdicts (dupes of STEER-1/-2) |
| A5 | Audit 3c | 1 | general-purpose | opus | prune new-migration SKILL.md | T1-SKILL-1 |
| W1 | Weigh | 1 | general-purpose | opus | refute T1-STEER-1 (High, alone) | propose |
| W2 | Weigh | 1 | general-purpose | opus | refute T1-DOC-1 (regulated, alone) | owner decision |
| W3 | Weigh | 1 | general-purpose | opus | refute T1-STEER-2, T1-STEER-3 (CLAUDE.md batch) | propose; drop |
| W4 | Weigh | 1 | general-purpose | opus | refute T1-SKILL-1 | propose |

Skill checks and the hooks/settings check (3c) done by me: nothing to dispatch (one 10-line skill, no hooks).

Totals: once per commit 8 (Explore/sonnet ×8). Tier 1: 9 (Explore/sonnet ×3, general-purpose/opus ×6).
