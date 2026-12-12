#!/usr/bin/env bash
# Redeploy Obi to GitHub Pages in one command.
# Copies the latest game into this repo, commits it, pushes, then waits until the site is live.
#
# Usage:  ./deploy.sh                     (uses ../index.html, the game file next to this repo)
#         ./deploy.sh path/to/index.html  (deploy a different copy)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${1:-$REPO_DIR/../index.html}"
SLUG="tonywatters/obi-game"
URL="https://tonywatters.github.io/obi-game/"

if [ ! -f "$SRC" ]; then
  echo "Can't find the game at: $SRC" >&2
  exit 1
fi

cd "$REPO_DIR"
git pull --ff-only --quiet origin main

cp "$SRC" index.html
if git diff --quiet -- index.html; then
  echo "The game hasn't changed since the last deploy."
else
  git add index.html
  git commit --quiet -m "Deploy Obi $(date '+%Y-%m-%d %H:%M')"
  echo "Committed the new game."
fi

git push --quiet origin main
sha="$(git rev-parse HEAD)"
echo "Pushed. Waiting for GitHub Pages to publish it..."

# Wait for the Pages build of this commit (needs the gh CLI; skipped if it's missing).
if command -v gh >/dev/null 2>&1; then
  for _ in $(seq 1 60); do
    read -r commit status < <(gh api "repos/$SLUG/pages/builds/latest" --jq '"\(.commit) \(.status)"' 2>/dev/null || echo "- -")
    if [ "$commit" = "$sha" ] && [ "$status" = "built" ]; then
      echo "Live: $URL  (if you still see the old version, reload the page)"
      exit 0
    fi
    if [ "$commit" = "$sha" ] && [ "$status" = "errored" ]; then
      echo "GitHub Pages failed to build. See https://github.com/$SLUG/settings/pages" >&2
      exit 1
    fi
    sleep 3
  done
  echo "Still publishing after 3 minutes. Check $URL shortly."
else
  echo "Pushed. The site usually updates within a minute: $URL"
fi
