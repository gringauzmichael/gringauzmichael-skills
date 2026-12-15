# Phase 4: Weigh

Every candidate proposes changing a repo where a wrong change can cost more than the drift it removes. Weigh each candidate of the tier being audited before it reaches the report; earlier tiers' records stand. Work by **Chesterton's fence**: a line stays until you know why it is there and that the reason is gone.

## The weigher

A `general-purpose` subagent on the session's model that did not find the candidate. Its value is independence, not a share of the work, so dispatch one in every tier, however small the repo. Give it the claim, the location and the evidence pointers, and leave out the finder's reasoning. Its job is to **refute**: reproduce the evidence at the pinned commit, then build the strongest case for leaving the repo as it is. Batch candidates by file. A High candidate, or one that touches regulated docs or a guardrail, gets a weigher of its own.

## The weigh record

- **Reproduced**: yes, partly or no, with what the weigher ran or read.
- **Case against**: the strongest reason to leave the repo as it is, and whether it holds.
- **Dependents**: what relies on the line: inbound references, scripts and checks that parse it, and the people and processes that read it (auditors, on-call, onboarding).
- **Loss**: the knowledge, reason or guardrail that disappears if the change lands.
- **Change risk**: High, Medium or Low, and how the change would be undone.
- **Approver**: who signs off: the CODEOWNERS entry, the plugin's owner, or the role.
- **Recommendation**:
  - **propose**: reproduced, the case against fails, and the loss is nil or has a new home;
  - **owner decision**: the change is sound, but whether its cost is worth paying is the approver's judgement;
  - **unsure**: the evidence or the line's purpose couldn't be settled;
  - **drop**: refuted by evidence that shows the finding wrong: a file, a line, a command's output. A purpose the line might serve is a case against, weighed into the other three.

## Rules

- Choose the least destructive action that clears the finding: fix a wrong fact before cutting the line, point before cut, cut last.
- A cut whose line's purpose no one can establish is unsure.
- When the stakes are high, a change to regulated docs, guardrails, security, access, data handling or incident material is owner decision at most.
- Rank by both sides: the finding's severity against the change's risk. High severity with a Low-risk change leads the report.

Read every weigh record yourself, and re-weigh any whose recommendation its record doesn't support. Done when every candidate has a weigh record from a weigher that did not find it, every propose rests on reproduced evidence, and every drop names what refuted it.
