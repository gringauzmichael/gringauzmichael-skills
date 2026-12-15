#!/usr/bin/env bash
set -euo pipefail
mkdir -p .claude/skills/probe
printf '# Probe\n\nold line\n' > .claude/skills/probe/SKILL.md
