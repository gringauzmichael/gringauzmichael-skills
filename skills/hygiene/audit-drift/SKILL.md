---
name: audit-drift
description: Read-only audit of any repo's docs, steering files and skills for drift, in tiers from widest reach down, into a weighed drift report that /apply-drift-report applies batch by batch.
disable-model-invocation: true
---

Audit a repository for **drift**: places where its documents, steering files and skills no longer match what the repository is. You learn the repo yourself, whatever it is, and finish with one **drift report** a team lead can triage, approve batch by batch, and hand to `/apply-drift-report`. Weigh every proposed change as if the repo moves money: a wrong cut can cost more than the drift it removes.

Arguments, all optional: `tier=1`, `2`, `3` or `next` (default `1`), `grill` (settle the audit's decisions with the user after Discovery), a scope path (default: the whole repo) and a report path. A scope path bounds what the report may change: every candidate, batch and owner decision option names only files inside it. Files outside it are still read as evidence, and drift seen there goes under **Outside the scope** in the report, unweighed. Without `grill`, the user's input ends there. Answer every other question from the repo; what the repo can't answer becomes a recorded **assumption**, the safest reading for the stakes, and the report lists it for the reader to confirm.

## Tiers

A tier is a slice of the repo, audited in one run. Tier 1 is the cheapest and reaches the most sessions; each tier after it costs more and reaches fewer. A run audits its tier and every lower tier not yet in the working notes, then stops; `next` drills down one tier from the last run.

| Tier | Audits | Probes |
|---|---|---|
| 1. What every session reads, and what auditors read | always-loaded instruction files, skills, subagents, commands, hooks, settings; regulated docs, for wrong facts only; the repo's own checks across the whole repo | document → home on all of these; copies on the steering files; the full prune pass; skill and hook checks |
| 2. What agents are pointed at | every other steering doc, in rank order | document → home and copies; the prune pass; home → document for hidden behaviour |
| 3. Everything else | human docs, for wrong facts only | document → home; home → document for every unit; home → tests |

## Guardrails

The audit is **read-only**, for you and for every subagent:
- The working notes and the report are the only files you write, both outside the repo in `${XDG_CACHE_HOME:-$HOME/.cache}/audit-drift/<repo>-<short-sha>/` (the report at `drift-report.md` there unless the arguments name a path).
- Run a command only when its source, `--help` or docs show it only reads: listings, `git log`, checkers in check mode, dry runs. Builds, tests, migrations, formatters, installs and deploys are read, not run.
- Remote systems stay out of reach: databases, cloud accounts, APIs, environments and secret values. A fact that needs a running system is derived from the files and marked **derived**.

## Vocabulary

- **Home**: the one authoritative place a fact lives. The system's own definitions beat prose: code, schemas, inline doc comments, config, the task runner, CI.
- **Unit**: a thing the system defines that a document can name. The stack decides the kinds: endpoints, tables, functions, scenes, handlers, jobs, commands, env vars, config keys.
- **End state**: when units are defined by an ordered history (migrations, versioned definitions), the truth is the history replayed in order, the last definition winning, later drops and renames counted. One file of the history is not the truth.
- **Hidden behaviour**: what runs without being called: triggers, hooks, listeners, scheduled jobs, middleware, defaults, side effects.
- **Steering file**: anything an agent loads or is pointed at: always-loaded instruction files at any depth and what they import, skills, subagents, commands, hooks, settings, and the docs those point at.
- **Human doc**: written for people (ADRs, runbooks, onboarding). A **regulated doc** is one that is also compliance or audit evidence. Both are audited for wrong facts only; their exposition is their job.
- **Confidence**: **verified** (checked against the home), **derived** (reconstructed from files), **stated** (the user's answer in Confirm), **unknown**.

## Subagents

Split work wherever it divides into independent parts; keep the merging and the judgement yourself.
- Searching, enumerating and classifying (Discovery, Inventory, the probes of the Audit): read-only search subagents (`Explore`) on `sonnet`, in parallel. A repo under 100 tracked files (`git ls-files | wc -l`) you search yourself: a subagent's brief would cost more than the search.
- Judgement (the prune pass of the Audit, all of Weigh): `general-purpose` subagents on the session's model, briefed read-only.
- A subagent starts cold, so every brief is self-contained: the scope, the pinned commit, the guardrails above word for word, the repo profile once it exists, the task, and the return format. Ask for evidence on every claim (`path:line`, or the command and its output) and for "unknown" over a guess.
- Size each share so it finishes with room to spare: one lens, one area, one unit kind, or a few dozen files.
- A subagent's answer is a claim: spot-check its evidence before building on it, and re-dispatch to fill a gap.
- Log every dispatch in the working notes (phase, tier, subagent type, model): the report states what each tier cost.

## Phases

Run them in order, and read each phase's file when you reach it, not before; its completion criterion is in that file. Save each phase's output to the working notes before the next begins: later phases, later tiers and briefs read from there.

0. **Pin.** Record the repo name, `git rev-parse HEAD`, the branch and whether the tree is clean. When the working directory for this commit exists, load its notes and resume: Discovery, Confirm and Inventory are done, and `next` means the tier after the highest one audited. When only an older commit's notes exist, start a new directory and hand the old profile to Discovery's lenses to confirm, not rebuild. Every piece of evidence refers to the pinned commit.
1. **Discovery**, once per commit: build the repo profile. [DISCOVERY.md](DISCOVERY.md)
   - **Confirm**, with `grill`, once per commit: settle the profile's decisions with the user. [CONFIRM.md](CONFIRM.md)
2. **Inventory**, once per commit: list everything, rank it and give it a tier. [INVENTORY.md](INVENTORY.md)
3. **Audit**, per tier: the repo's own checks, the drift probes and the prune pass. [AUDIT.md](AUDIT.md)
4. **Weigh**, per tier: try to refute every candidate change and record what it would cost. [WEIGH.md](WEIGH.md)
5. **Report**, rewritten after every tier: [REPORT-FORMAT.md](REPORT-FORMAT.md). Then print the report's path, its summary, and what the next tier would cover and cost.
