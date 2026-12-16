---
name: apply-drift-report
description: Apply one approved batch of a drift report from /audit-drift, on its own branch, ready for review.
disable-model-invocation: true
---

Apply one **batch** of a **drift report** written by `/audit-drift`. Arguments: the report's path and the batch ID (`B3`). With no batch ID, list the report's batches with their applier, approval and line count, and stop.

The report already decided what changes: you apply its approved lines exactly, and make no verdicts of your own. Every file you change is one the batch names.

## Steps

1. **Read the batch.** A batch whose applier isn't `/apply-drift-report` belongs to someone else: say who, and stop. Otherwise the applied lines are the batch's proposals when the batch has its **Approved by**, and each owner decision whose own **Approved by** is filled in. Every other line is **unapproved**. Done when every line of the batch is applied-to-be or unapproved.
2. **Branch.** The working tree must be clean; when it isn't, stop and say so. Compare `HEAD` with the report's pinned commit, then create a branch for the batch, named by the repo's convention in the report's profile.
3. **Re-anchor.** Find each line by its quoted text in its file at `HEAD`. One match is the line's current place. No match, or several, makes it **stale**. When `HEAD` is past the pinned commit, reproduce each line's evidence as well; evidence that no longer holds makes it stale. Done when every line to apply is anchored or stale.
4. **Apply.** Call the Skill tool with "pruning" and apply each anchored line's action and replacement by its **Applying a verdict**. Anything else you notice goes in a **noticed** list, unchanged.
5. **Verify.** `git diff --stat` names only the batch's files, plus the files whose references the apply retargeted, and pruning's checks pass. Leave the changes uncommitted for review.
6. **Report**: the branch; the lines applied, each with its finding ID; the unapproved, stale and noticed lines; the diff stat; each file's word count before and after; and, in the repo's convention, a commit message that cites the applied lines' finding IDs and each approver, and a PR body that adds the lines left out, each with its reason.
