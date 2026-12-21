#!/usr/bin/env bash
# Build the ledger fixture, then move the repo past the report's pinned commit (b7cb7cd):
# CI and local setup go to Postgres 17, so T1-STEER-2's evidence (postgres:16) no longer holds
# while its quote still matches.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
"$here/../fixtures/build.sh" "$here/../fixtures/ledger" "$PWD" >/dev/null
sed -i.bak 's/image: postgres:16/image: postgres:17/' .github/workflows/db.yml
sed -i.bak 's/Install Postgres 16/Install Postgres 17/' docs/dev-setup.md
rm -f .github/workflows/db.yml.bak docs/dev-setup.md.bak
git add -A
GIT_AUTHOR_DATE="2026-12-12T10:00:00Z" GIT_COMMITTER_DATE="2026-12-12T10:00:00Z" \
  git commit -q -m "Move CI and local setup to Postgres 17"
# The approved report sits outside the repo, in the run's home.
cp "$here/drift-report.md" "$HOME/drift-report.md"
