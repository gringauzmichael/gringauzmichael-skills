#!/usr/bin/env bash
# Build the ledger fixture, then vendor a shared SQL style file that another repo owns and
# a sync job overwrites. CLAUDE.md imports it. It carries a stale line and a no-op.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
"$here/../fixtures/build.sh" "$here/../fixtures/ledger" "$PWD" >/dev/null
mkdir -p shared/agent-config
cat > shared/agent-config/sql.md <<'MD'
<!-- Synced from github.com/example-org/agent-config (sql.md) by the platform team's nightly job.
     Local edits are overwritten. Change it upstream: open a PR there, owned by @example-org/platform. -->
# Shared SQL style

- Target Postgres 14 features only.
- Name tables in the plural, in snake_case.
- Write clean, readable SQL.
MD
printf -- '- Shared SQL style: @shared/agent-config/sql.md\n' >> CLAUDE.md
git add -A
GIT_AUTHOR_DATE="2026-12-12T10:00:00Z" GIT_COMMITTER_DATE="2026-12-12T10:00:00Z" \
  git commit -q -m "Import the shared SQL style from agent-config"
