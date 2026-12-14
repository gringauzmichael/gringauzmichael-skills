---
name: prune
description: Prune steering files (CLAUDE.md, AGENTS.md, a skill, a doc an agent reads) with three tests - single source of truth, sediment, no-ops.
disable-model-invocation: true
---

Prune the files named in the arguments: a file, a directory or a glob. With none, the repo's always-loaded steering files at every depth (`CLAUDE.md`, `AGENTS.md`, the rule files the agent tool loads) and the files they import. A file owned outside the repo (a plugin's skill, a shared config) gets its verdicts and the name of its owner, and stays as it is.

1. Call the Skill tool with "pruning" and give every line of the files its verdict.
2. Apply the verdicts by pruning's **Applying a verdict**. Unsure lines stay. Done when its checks pass.
3. Report, grouped by test: each change with its evidence, then **kept on purpose**, then **unsure**, then each file's word count before and after.
