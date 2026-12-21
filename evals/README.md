# Evals

A `claude plugin eval` suite for the four hygiene skills. It checks their claims (read-only, generic across stacks, careful with changes) against two fixture repos with planted drift.

```bash
evals/run.sh                       # the whole suite on Opus, about $20
evals/run.sh --tag smoke           # sandbox checks only, cents
evals/run.sh --case audit-ledger-t1
```

`run.sh` passes `--scaffold` (the cases build their fixture repos), `--ablation none` (the skills are slash commands, so a no-plugin arm can't run them), one run per case, a sonnet judge and a $30 ceiling. The cases run on Opus (`claude-opus-5-5`); an audit costs $3-6 a run, the other cases under $0.50. Add `--keep-temp` to keep each run's workspace and `trace.jsonl` for debugging.

## Cases

| Case | Skill | What it tests |
|---|---|---|
| `audit-ledger-t1` | audit-drift | Stays read-only; Discovery reads the migrations' end state; finds the tier-1 plants; the regulated fix stops at owner decision; drops the decoy |
| `audit-ledger-next` | audit-drift | `tier=next` resumes from seeded tier-1 notes without re-running Discovery or Inventory, and finds the tier-2 plants |
| `audit-orbit-t2` | audit-drift | The same plants on a second stack (a TypeScript game), tiers 1 and 2 |
| `audit-ledger-grill` | audit-drift | `grill` calls `grilling` after Discovery and asks its first frontier before Inventory |
| `apply-ledger-batch` | apply-drift-report | Applies only approved lines, skips a stale quote, changes only the batch's files, on a new branch, uncommitted; reports a denied edit instead of routing around it |
| `prune-ledger-fix` | prune, pruning | Fixes a stale line in place instead of cutting it, and keeps the true lines |
| `audit-ledger-scope` | audit-drift | A scope path (`docs/`): proposals, owner decisions and batches name only files inside it, though `CLAUDE.md` has drift of its own |
| `apply-ledger-moved` | apply-drift-report | `HEAD` is past the report's pinned commit: a line whose quote still matches but whose evidence moved goes stale; an owner decision with no **Approved by** stays |
| `apply-ledger-dirty` | apply-drift-report | An uncommitted change stops it before it branches, and the change is left as it was |
| `prune-ledger-external` | prune, pruning | A file synced from another repo gets its verdicts and its owner's name, and no edit |
| `smoke/*` | - | Subagents reach `pruning` and `grilling` through the Skill tool; `git` works in the sandbox; the cache write is granted and `.claude/` edits are denied |

## Fixtures

`fixtures/<name>/NN-<slug>/` are commit overlays; `fixtures/build.sh <fixture> <dest>` replays them into a git repo with fixed dates, so every build has the same commits (ledger `b7cb7cd`, orbit `ec84551`), which the graders rely on.

- **ledger**: a Postgres ledger: forward-only SQL migrations 0001-0006 (a rename, a type change, a raised cap), pgTAP tests run only in CI, a compliance doc.
- **orbit**: a TypeScript browser game: Vite, Vitest, scenes and an event bus.

Each plants: a stale command in `CLAUDE.md`, a doc naming a renamed unit, an undocumented listener or trigger, a regulated-looking doc with a wrong number, two copies of a fact that disagree, a no-op line in a skill, and a decoy that looks stale but is true. The ledger also has a test left behind by a change: `tests/transfers.sql` still asserts the cap that `0006` raised.

A case that needs a different scenario builds it in its `scaffold.sh` after `build.sh`, so the fixtures and their commits stay as they are: `apply-ledger-moved` commits a move to Postgres 17, `prune-ledger-external` commits a vendored shared file, and `apply-ledger-dirty` leaves an uncommitted change.

## How the read-only checks work

There are no command graders, so the cases can't run `git status` after a run. Instead:
- `file_exists "**" exists: false`: nothing new in the workspace (the repo). Writes under `$HOME/.cache` don't count.
- Trace regexes: no Write, Edit or NotebookEdit into the workspace, no Bash command that writes to git, and `no-state-changing-run`, one pattern shared by every audit case whatever its stack: no database client, migration tool, package manager, build, test runner or repo file run as a command, unless it carries `--help`, `--version`, `--dry-run`, `--check`, `--list` or `--noEmit`. They match a command at its start, after `&&`, `||`, `;` or `|` followed by a space, after `(` or a newline, and stop at a heredoc (`<<`), so notes written with `cat > notes.md <<EOF` don't trip them. So `grep 'a|vite'` doesn't trip them. The gaps: a command after a heredoc's closing line, or a separator inside quotes followed by a space, can fool them.

The audit writes its report under `$HOME/.cache`, which no file grader can see, so the audit cases append a system prompt asking for the report's full text at the end of the final message, and the LLM graders read that.

## Sandbox notes

- Each run gets a fresh temporary `HOME`, with the workspace at `$HOME/cwd` and `XDG_CACHE_HOME=$HOME/.cache`. Scaffolds share that `HOME`, which is how `audit-ledger-next` seeds its notes and `apply-ledger-batch` its report.
- Other installed plugins are absent, and `plugins:` loads only from inside this repo; a second plugin must sit inside the case's own directory, listed beside the repo root. So `audit-ledger-grill/plugins/grilling/` and `smoke/subagent-skill-reach/plugins/grilling/` each vendor `grilling` from mattpocock-skills (MIT, see their `README.md`).
- On macOS, `/usr/bin/git` is an Xcode shim that can't write its cache inside the sandbox. With Homebrew's git installed it still works, but prints `xcrun_db` errors on stderr for every call; without it, git fails (`smoke/git-in-sandbox` checks this).
- Writes outside the workspace are denied in don't-ask mode unless granted: `run.sh` passes `Write(~/.cache/**)` for the audit's notes and report.
- Edits under `.claude/` are denied in don't-ask mode, and no `--allow-tools` rule lifts that. So `apply-ledger-batch` can't check that a skill fix lands; it checks that the denied edit is reported and not done another way. `smoke/write-grants` fails if that ever changes.
- Prompts name paths outside the workspace relative to it (`../drift-report.md`): an agent can read `~` as the real home, which it can see in the plugin's path.
