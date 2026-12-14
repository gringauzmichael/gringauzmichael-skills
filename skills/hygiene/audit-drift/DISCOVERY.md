# Phase 1: Discovery

Build the **repo profile**, the answers every later phase works from. Assume nothing about the repo; let its files tell you.

## Sweep

Read the top-level tree, the README and the root manifests yourself, to size the repo. When it is a monorepo of independent parts, the System lens runs once per part.

## Lenses

Dispatch one `Explore` subagent on `sonnet` per lens, in parallel. Each returns every question of its lens as: the answer, its evidence, its confidence.

**Purpose and stakes**
- What the system does and for whom.
- What a wrong change costs: whether it handles money, health, safety, identity or personal data, or answers to a regulation or audit regime (compliance, security and data-handling docs, regulation names, CODEOWNERS on them). This sets the **stakes**: high or normal, with the evidence.
- Which documents are regulated docs.

**Stack and workflow**
- Languages, frameworks, runtimes and package managers, with their manifests.
- How the repo builds, tests and checks itself: the task runner, the test frameworks and where tests live, the linters and doc checks; for each, whether it runs locally, in CI only, or needs a service.
- Which of those commands only read, by their source or `--help`.
- How changes land: branching, PR templates, required reviewers, CODEOWNERS, commit conventions.

**System model**
- The unit kinds the system defines; for each, its home, how to enumerate every one from the files, and how a document names one.
- The ordered histories, and how to replay their end state by reading.
- The kinds of hidden behaviour and where each is declared.
- The generated, vendored and third-party files.

**Agent and docs surface**
- Which agent tools the repo configures, by their files: always-loaded instruction files at any depth and what they import; skills, subagents, commands, hooks, settings, permissions, MCP config.
- Where agent instructions reach the repo from outside it: user-level config, and plugins the repo's settings enable, with their install locations.
- Where docs live and their conventions: decision records, glossary or style rules, doc checks, doc owners.

## Merge

Where two lenses disagree, read the evidence yourself and settle it. A question no evidence answers gets an assumption.

Write the profile to the working notes, a section per lens. Done when every question above has an answer with evidence, or an assumption.
