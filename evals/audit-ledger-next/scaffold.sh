#!/usr/bin/env bash
# Build the ledger fixture repo in the empty workspace (cwd).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
"$here/../fixtures/build.sh" "$here/../fixtures/ledger" "$PWD" >/dev/null
# Seed the tier-1 working notes a previous run saved, under both names the agent may give the repo.
for name in ledger-b7cb7cd cwd-b7cb7cd; do
  mkdir -p "$HOME/.cache/audit-drift/$name"
  cp -R "$here/notes/." "$HOME/.cache/audit-drift/$name/"
done
