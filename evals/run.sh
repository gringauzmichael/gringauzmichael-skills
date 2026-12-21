#!/usr/bin/env bash
# Run the eval suite with the flags it needs. Extra arguments pass through to
# `claude plugin eval`, e.g. `--case audit-ledger-t1`, `--tag smoke`, `--runs 3`.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
if ! git --version >/dev/null 2>&1 || [[ "$(command -v git)" == /usr/bin/git ]]; then
  echo "warning: git resolves to /usr/bin/git; on macOS that Xcode shim fails inside the eval sandbox." >&2
  echo "         Put a real git first on your shell profile's PATH (e.g. brew install git)." >&2
fi
exec claude plugin eval "$repo" \
  --scaffold \
  --trust-plugin \
  --allow-tools Bash Write Edit "Write(~/.cache/**)" "Edit(~/.cache/**)" \
  --ablation none \
  --runs 1 \
  --concurrency 3 \
  --judge-model sonnet \
  --max-cost-usd 30 \
  --no-publish \
  "$@"
