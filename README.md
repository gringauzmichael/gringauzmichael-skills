# Skills

Agent skills for keeping a repository's docs, steering files and skills true to the repository. They work on any stack: the agent discovers the repo itself. Every change they propose is weighed before anyone applies it.

**Status:** drafts. On Opus, with 3 runs per case, they pass their [eval suite](#evals) on two fixture repos with planted drift, but none has been run against a real repo yet.

## Installation

There is no marketplace yet. Clone the repo and load it as a plugin for one Claude Code session:

```bash
git clone https://github.com/gringauzmichael/gringauzmichael-skills.git
claude --plugin-dir ./gringauzmichael-skills
```

To use the skills in a team, copy the `skills/hygiene/` bucket into your org plugin's `skills/`, and add its four paths to that plugin's `.claude-plugin/plugin.json`.

`audit-drift grill` also needs the `grilling` skill from `mattpocock-skills`.

## Reference

These split on one axis: who can invoke them. **User-invoked** skills are reachable only when you type them; their job is to orchestrate. **Model-invoked** skills can be invoked by you _or_ reached for by the agent when the task fits; they hold the shared discipline. A user-invoked skill may call model-invoked skills, never another user-invoked one.

### Hygiene

Keeping docs, steering files and skills true to the repo. How the skills fit together: [the bucket's flow](./skills/hygiene/README.md#flow).

**User-invoked**

- **[audit-drift](./skills/hygiene/audit-drift/SKILL.md)**: Read-only audit of any repo's docs, steering files and skills for drift, in tiers from widest reach down, into a weighed drift report with batches ready to approve.
- **[apply-drift-report](./skills/hygiene/apply-drift-report/SKILL.md)**: Apply one approved batch of a drift report on its own branch, ready for review.
- **[prune](./skills/hygiene/prune/SKILL.md)**: Prune steering files now, without an audit: judge every line, apply the verdicts, check.

**Model-invoked**

- **[pruning](./skills/hygiene/pruning/SKILL.md)**: The three tests (single source of truth, sediment, no-op), the verdicts and how to apply them. Shared by the three skills above.

## Evals

[`evals/`](./evals/README.md) holds a `claude plugin eval` suite that checks the skills' claims: read-only, generic across stacks, careful with changes. It runs them against two fixture repos with planted drift, a Postgres ledger and a TypeScript game. Run it with `evals/run.sh`.

## License

[MIT](./LICENSE). The copy of the `grilling` skill under `evals/` is Matt Pocock's, also MIT, kept with its own license.
