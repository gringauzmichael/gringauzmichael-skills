# Phase 3: Audit

Produce **candidates** for the tier being audited: findings, each in the finding format of [REPORT-FORMAT.md](REPORT-FORMAT.md) (read it now), tagged with the tier. A candidate is a claim; Weigh decides which become proposals. Run only the parts the tier table in [SKILL.md](SKILL.md) gives this tier, on this tier's files.

## 3a. The repo's own checks (tier 1)

Run the read-only checks the profile lists, across the whole repo, and record each command and its output; a failure inside the scope is a candidate, one outside it a line under **Outside the scope**. For the checks that run only in CI or need a service, read their config and note them for the report's limits.

## 3b. Drift probes

Through `Explore` subagents on `sonnet`, one per unit kind or document area, each given the profile and its slice of the inventory:
- **Document → home.** Every unit name, path, command, flag, config key, signature and number a document states, checked against its home. Gone, renamed or changed is drift.
- **Copies.** One fact in two homes. Copies that disagree are drift; copies that agree are a cache, a candidate when the lookup is cheap.
- **Home → document.** Units that no document and no inline doc comment covers. Tier 2 takes hidden behaviour, since an agent that doesn't know it exists writes wrong code; tier 3 takes the rest. Hidden behaviour is covered only when a document names it: a comment at its own home reaches only an agent already reading that file.
- **Home → tests** (tier 3). Units no test references: one candidate per unit kind with the list, hidden behaviour first.

## 3c. Prune pass (tiers 1 and 2)

**Steering files.** Through `general-purpose` subagents on the session's model, one per file, each told to call the Skill tool with "pruning", given the profile's homes, and told to judge only. Go in rank order. Each fix, cut, point or move verdict becomes a candidate, its quoted line and replacement carried over; each unsure verdict becomes an unsure candidate. A keep stays a keep: a change offered on a line that is true is not a candidate.

**Skills, subagents and commands** (tier 1). For each one, check that:
- its description triggers on the tasks its body handles, and on no others;
- every tool, command, path, script and MCP server it references exists;
- its frontmatter is valid for its agent tool, and its invocation fits: user-invoked when only a human fires it;
- no other one, in the repo or a plugin, claims the same tasks or contradicts it (name both sides);
- its body is short enough that its steps stay legible; a body that buries them is sprawl.

**Hooks, settings and permissions** (tier 1). Each hook's script exists and does what the steering files say it does, and every guardrail the prose claims has a hook, a permission rule or a check that enforces it.

Write the candidates to the working notes. Done when every part this tier runs has run on every file and unit kind in the tier, or the notes say why not, and every steering file, skill, subagent, command and hook in the tier has a row, clean ones included.
