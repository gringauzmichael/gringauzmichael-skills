# Hygiene

Skills for keeping a repo's docs, steering files and skills true to the repo.

## User-invoked

Reachable only when you type them (Claude Code: `disable-model-invocation: true`; Codex: `policy.allow_implicit_invocation: false` in `agents/openai.yaml`).

- **[audit-drift](./audit-drift/SKILL.md)**: Read-only audit of any repo's docs, steering files and skills for drift, in tiers from widest reach down, into a weighed drift report with batches ready to approve.
- **[apply-drift-report](./apply-drift-report/SKILL.md)**: Apply one approved batch of a drift report on its own branch, ready for review.
- **[prune](./prune/SKILL.md)**: Prune steering files now, without an audit: judge every line, apply the verdicts, check.

## Model-invoked

Model- or user-reachable (rich trigger phrasing so the model can reach for them).

- **[pruning](./pruning/SKILL.md)**: The three tests (single source of truth, sediment, no-op), the verdicts and how to apply them. Shared by the three skills above.

## Flow

`/audit-drift` → the approver fills in a batch's **Approved by** → `/apply-drift-report <report> B<n>` → review and merge. `/audit-drift tier=next` drills down. `/prune` is the one-off path for a file you already know needs it.
