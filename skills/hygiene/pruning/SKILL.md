---
name: pruning
description: Judge every line of a steering file (CLAUDE.md, AGENTS.md, a skill, a doc an agent reads) with three tests - single source of truth, sediment, no-op - and give each a verdict with evidence. Use when pruning or auditing a steering file, or when another skill needs those verdicts.
---

Judge the lines of the files you were given. The unit is the **line**: a sentence of prose, a bullet, a table row, a code block, a frontmatter field. Judging changes no file: whoever called you decides whether to apply the verdicts, by **Applying a verdict** below.

**Human docs** (ADRs, runbooks, onboarding, regulatory, audit and compliance docs) take tests 1 and 2 only: their exposition is their job.

Check read-only: run a command only when it only reads; otherwise read its `--help`, a dry run or its definition.

## The tests

**1. Single source of truth.** Does this meaning live in another home (step 1's map) or elsewhere in the same file? A copy of an environment lookup is a **cache**. The environment beats prose, and the narrowest doc beats an always-loaded file: keep the meaning in the winning home and **point** at it from the others. Keep a cache only when the lookup is costly and frequent (the agent would read it every session).

**2. Sediment.** Is this line still true? Check it against the repo as it is now: run the command, read the config, `ls` the path, look for the code a "port from X" or "work around Y" line describes. A unit defined by an ordered history is checked against the history's **end state**, never one file of it. A line that was true and isn't is sediment: **fix** it when its purpose still holds and the true fact belongs in this file, **cut** it otherwise. A line true only for some tasks is a branch: **move**.

**3. No-op.** Does this line change what the agent does compared with no line at all? Lines that fail: what the model does by default, its harness's instructions included ("write clear commit messages", "commit only when asked"); what tooling enforces and reports by itself (formatters, hooks that print their own failure); a rule with nothing to act on in this file's task (a commit rule in a skill that never commits); exposition with no action in it; notes aimed at humans. A line can be true, on topic and unique and still be a no-op: **cut** it whole rather than trimming words. Keep a hard guardrail (secrets, destructive commands, deploys, production data) when its rare miss is costly and nothing else enforces it on every route.

## Verdicts

- **keep**.
- **fix**: correct the fact in place; the line's purpose stands.
- **cut**.
- **point**: replace the line with a pointer to its home.
- **move**: put the line in the doc that branch reads, behind a pointer.
- **unsure**: the verdict hangs on a default or a purpose you can't settle; the line stays.

## Steps

1. **Map the homes and the inbound references.** List every place a fact in the file could also live: the files it points at, its ADRs or decision records, other skills, and the **environment**. The environment is the system's own definitions (code, schemas, inline doc comments, and for units defined by an ordered history such as migrations, its **end state**: the history replayed in order, the last definition winning, later drops and renames counted), plus task runner recipes and their comments, configs, CI, hooks, settings, scripts that check it, and `--help`. Then grep for the file's name wherever its readers live (the repo; `~/.claude` and the installed plugins for a user-level or plugin file): every reference into it (a link, a prose "as X's Y section says", a "keep in sync with X" comment, a script's error message) depends on the lines it names, and link checkers miss the prose ones. Done when you could name the home of every fact the file states and every line another file references.
2. **Give every line a verdict.** Each fix, cut, point or move names the test it fails and the evidence: `path:line` or the command output that shows the duplicate, the staleness or the default. Done when every line has a verdict, not just the suspicious ones.

Return, per file, a table of every line that isn't a keep: `path:line`, the line quoted exactly, verdict, test, evidence, and the replacement (the new text for a fix, the pointer for a point, the destination for a move), with the keeps as a count. Then **kept on purpose** (caches and guardrails that look like failures, and why), then **unsure**.

## Applying a verdict

- A fix replaces the fact and leaves the rest of the line as it was.
- Word each new pointer by its trigger, the task that should reach the target ("Changing the API contract: `docs/api.md`"), not by the target's title. A pointer resolves when its target states what the pointer promises; read the target to check.
- For each changed line another file references, retarget that reference to the line's new home, or drop a "keep in sync" comment whose copy is gone.
- Then run the repo's doc checks (link and path checkers, lint, file size), or say it has none, and count each file's words before and after. Done when the checks pass.
