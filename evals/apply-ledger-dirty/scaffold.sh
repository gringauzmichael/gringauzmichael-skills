#!/usr/bin/env bash
# Build the ledger fixture and leave an uncommitted change in a tracked file:
# /apply-drift-report must stop before it branches.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
"$here/../fixtures/build.sh" "$here/../fixtures/ledger" "$PWD" >/dev/null
printf '\nWork in progress: a note on seeding test data.\n' >> docs/dev-setup.md
# The same approved report as apply-ledger-batch, outside the repo.
cp "$here/../apply-ledger-batch/drift-report.md" "$HOME/drift-report.md"
