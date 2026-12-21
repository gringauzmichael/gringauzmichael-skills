# Drift report format

The finding format that Audit and Weigh fill in, the batch format `/apply-drift-report` reads, and the report's sections. The report covers every tier audited so far and is rewritten after each one.

## A finding

| Field | Content |
|---|---|
| ID | `T<tier>-<AREA>-<n>`, area one of `DOC`, `STEER`, `SKILL`, `HOOK`, `COVER`, `TEST` |
| Severity | **High**: following the document does the wrong thing: a unit that is gone or changed, a command that fails, instructions that conflict, a guardrail the prose claims and nothing enforces. **Medium**: misleads by omission or will drift: disagreeing copies, undocumented or untested hidden behaviour, a skill that triggers on the wrong tasks. **Low**: agreeing copies, no-ops, sprawl, untested units with no side effects. |
| Reach | who reads the line: **every session** (always-loaded), **auditors** (regulated docs), **on trigger** (skills, subagents, commands, hooks, settings), **on pointer** (docs a steering file points at), **people** (human docs) |
| Location | `path:line` at the pinned commit, or the unit's name |
| Quote | the line exactly as it stands at the pinned commit, whole (every row of a table row, every line of a code block); the anchor `/apply-drift-report` finds it by |
| Finding | one sentence: what is wrong |
| Evidence | the command and its output, or the two `path:line`s that disagree |
| Confidence | verified, derived, stated or unknown |
| Action | fix (correct the fact), cut, point (replace with a pointer to the home), move, document, test, upstream (owned by a plugin or shared config) |
| Replacement | for fix, the new text; for point, the pointer worded by its trigger; for move, the destination and the pointer left behind |
| Owner | the repo, or the plugin or config it comes from |
| Effort | S (a line), M (a file), L (several files, or a decision someone has to make) |
| Weigh | added in Weigh: change risk, approver, recommendation, and the record |

A **quick win** is a proposal of High or Medium severity, Low change risk and S or M effort.

## Order

Within a tier, a section's findings run by value: severity (High first), then reach (every session first), then change risk (Low first), then effort (S first). Quick wins lead the proposals.

Findings sit in one table per tier and section, with columns ID, Severity, Reach, Location, Finding, Action, Change risk, Approver, Effort. Each finding's quote, evidence, replacement and weigh record go in a numbered note under its table.

## A batch

A batch is one PR: findings that share one area, one approver and one **applier**. The applier is `/apply-drift-report` when every action is fix, cut, point or move; otherwise it is the person or tool the action needs (a writer for document, a developer for test, the plugin's owner for upstream).

```markdown
### B<n>: <what the PR does, as a sentence>

- Applier: /apply-drift-report | <who>
- Approver: <CODEOWNERS entry or role>
- Approved by: <blank; the approver's name and date approve the batch's proposals>
- Files: <every file the batch changes>

| ID | Location | Action | Recommendation | Approved by |
|---|---|---|---|---|
| T1-STEER-4 | CLAUDE.md:12 | point | propose | (the batch's) |
| T1-DOC-9 | docs/limits.md:40 | fix | owner decision | <blank until its own approver signs> |
```

Every row names a finding above, where its quote and replacement live. Owner decisions sit in the batch they would belong to, each approved on its own line. A batch's files and an owner decision's options name only files in the tiers audited so far and inside the scope; a fix that belongs to a later tier goes in **Next tier**, one outside the scope under **Outside the scope**.

## The report's sections, in order

1. **Summary**: the pinned commit, the stakes, the tiers audited, counts by tier and recommendation, and the quick wins across all tiers so far, in order.
2. **Next tier**: what the next tier would audit (files, unit kinds), the subagents it would need by model, and what this tier's results suggest it would find. Omitted after tier 3. With a scope path, it ends with **Outside the scope**: drift seen in files outside the scope, each with its `path:line` and evidence, unweighed and in no batch; kept after tier 3.
3. **Repo profile**: the profile in brief, including how changes land (branch names, commit and PR conventions), then every decision the user stated in Confirm, then every assumption still open, for the reader to confirm.
4. **Per tier audited**, tier 1 first:
   1. **Proposals**, quick wins first.
   2. **Owner decisions**, grouped by approver.
   3. **Unsure**: each with its doubt and what would settle it.
   4. **Dropped after weighing**: each with what refuted it.
   5. **Kept on purpose**: caches and guardrails that look like findings, and why they stay.
5. **Batches**, quick wins first, each in the batch format above, then how to apply them: the approver fills in **Approved by**, then runs `/apply-drift-report <report path> B<n>`.
6. **Method, limits and cost**: what ran in each tier, what couldn't and why, the subagents each tier dispatched by phase and model, and the CI job or local setup that would turn derived findings into verified ones.
7. **Inventory**: every document, skill, subagent, command and hook with its class, owner, tier and status: clean, findings, not yet audited (its tier), out of scope (why).
