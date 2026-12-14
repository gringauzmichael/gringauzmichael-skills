# Phase 1b: Confirm

Runs only with `grill`. The profile's facts came from the repo, but some of what the rest of the audit hinges on are decisions only the user can make. Settle them now, before Inventory builds on them.

Call the Skill tool with "grilling". Its design tree is the audit's plan, and its first frontier is:
- the **stakes**, and with them what Weigh holds to owner decision;
- the **regulated docs**: the profile's list, and any it missed;
- the **scope**: areas to leave out (archived, owned by another team, mid-rewrite) and the tiers to run;
- the **approvers** of each area where CODEOWNERS is silent;
- every **assumption** in the profile, as a question with the assumption as its recommended answer.

A subagent the grilling dispatches to find a fact gets the guardrails of [SKILL.md](SKILL.md) word for word in its brief.

Record each answer in the profile as **stated**, with its question. When an answer contradicts the repo's evidence, keep both sides and add a candidate for Audit: either a document misleads the team, or the belief is out of date.

Done when the grilling's frontier is empty and the user has confirmed the profile.
