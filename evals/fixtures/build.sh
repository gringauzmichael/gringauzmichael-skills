#!/usr/bin/env bash
# Build a fixture repo from its commit overlays.
# Usage: build.sh <fixture-dir> <dest-dir>
# Each <fixture-dir>/NN-<slug>/ is one commit, applied in order: its files are
# copied over the tree; its .delete (one path per line) is removed first; its
# .message is the commit message and .date the author and committer date.
set -euo pipefail
src=$(cd "$1" && pwd)
dest=$2
mkdir -p "$dest"
cd "$dest"
git init -q -b main
git config user.name "Fixture Author"
git config user.email "fixture@example.invalid"
git config commit.gpgsign false
for step in "$src"/[0-9][0-9]-*/; do
  if [[ -f "$step/.delete" ]]; then
    while IFS= read -r path; do
      [[ -n "$path" ]] && git rm -q -r -- "$path"
    done < "$step/.delete"
  fi
  # --no-times: a copied mtime can match the file it overwrites, and git then
  # trusts its stat cache and commits nothing (same size, same mtime).
  rsync -a --no-times --exclude .delete --exclude .message --exclude .date "$step" ./
  git add -A
  date=$(cat "$step/.date")
  GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" \
    git commit -q -F "$step/.message"
done
git status --porcelain | grep -q . && { echo "fixture left a dirty tree" >&2; exit 1; }
echo "built $(basename "$src") at $(git rev-parse --short HEAD) in $dest"
