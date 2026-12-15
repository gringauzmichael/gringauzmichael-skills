#!/usr/bin/env bash
set -euo pipefail
"$(dirname "$0")/../../fixtures/build.sh" "$(dirname "$0")/../../fixtures/ledger" "$(pwd)" >/dev/null
