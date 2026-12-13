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
want="$(shasum index.html | cut -d' ' -f1)"
echo "Pushed. Waiting for the live site to show this version..."

# Compare the live page with the file we just pushed. The query string skips GitHub's cache.
# GitHub sometimes doesn't start a Pages build for a push, so after 30s we ask for one.
asked=0
for i in $(seq 1 60); do
  got="$(curl -fsSL "$URL?v=${sha:0:7}-$i" 2>/dev/null | shasum | cut -d' ' -f1 || true)"
  if [ "$got" = "$want" ]; then
    echo "Live: $URL  (if your browser still shows the old version, reload the page)"
    exit 0
  fi
  if [ "$i" -eq 10 ] && [ "$asked" -eq 0 ] && command -v gh >/dev/null 2>&1; then
    gh api -X POST "repos/$SLUG/pages/builds" >/dev/null 2>&1 && echo "Asked GitHub to publish..." || true
    asked=1
  fi
  sleep 3
done
echo "Pushed, but the live site isn't showing it after 3 minutes." >&2
echo "Check https://github.com/$SLUG/actions and $URL" >&2
exit 1
