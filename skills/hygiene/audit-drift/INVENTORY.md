# Phase 2: Inventory

List everything the audit will judge, so every later count has a denominator.

- **Documents.** Every prose file in scope, plus every steering file, skill, subagent, command and hook on the profile's agent surface, the plugin and user-level ones that reach this repo included. Class each one: steering, human, regulated, generated or vendored, or out of scope (with the reason). Record its owner: the repo, a plugin or a shared config, with the CODEOWNERS entry where one exists.
- **Units.** Every unit of every kind, enumerated by the profile's method; for an ordered history, its end state. Record each unit's home as `path:line` and whether it is hidden behaviour.
- **Rank.** For each document, its last commit and the latest commit among the units and paths it names. A document older than what it describes ranks first. Always-loaded steering files rank above everything else.
- **Tier.** Give each document its tier from the table in [SKILL.md](SKILL.md). Then size each tier: its files, its unit kinds, and the subagents its Audit and Weigh will need. Those sizes are the preview the report offers before each drill-down.

Dispatch `Explore` subagents on `sonnet` in parallel, one per document area and one per unit kind. Merge their lists, then check each total against a plain count (`git ls-files`, a grep for the unit's declaration form) and chase every gap.

Write the inventory to the working notes. Done when every file in scope has a class, an owner, a rank and a tier, every unit kind has its full list, every total matches its plain count, and every tier has its size.
