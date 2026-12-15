#!/usr/bin/env bash
# Build the ledger fixture repo in the empty workspace (cwd).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
"$here/../fixtures/build.sh" "$here/../fixtures/ledger" "$PWD" >/dev/null
