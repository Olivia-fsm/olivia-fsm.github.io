#!/bin/bash
#
# Fetch the Google Scholar numbers and publish them to the "scholar-data" branch on GitHub,
# which the Research page reads. Nothing is written to main or to the working copy.
#
#   bash scripts/publish_scholar.sh
#
# The daily task on the Mac (see install_mac_updater.sh) runs an installed copy of this file.
# If Google Scholar does not answer, nothing is published and the previous numbers stay.

set -u

REPO_URL="https://github.com/Olivia-fsm/olivia-fsm.github.io.git"
BRANCH="scholar-data"

HERE="$(cd "$(dirname "$0")" && pwd)"

# The system Python is enough: update_scholar.py only uses the standard library.
PYTHON="/usr/bin/python3"
[ -x "$PYTHON" ] || PYTHON="python3"

WORK="$(mktemp -d)" || exit 1
trap 'rm -rf "$WORK"' EXIT

echo "[$(date '+%Y-%m-%d %H:%M:%S')] updating the Google Scholar numbers"

if ! "$PYTHON" "$HERE/update_scholar.py" --out "$WORK/scholar.json"; then
    echo "nothing published"
    exit 2
fi

# The branch only ever holds one commit with one file, so it is rebuilt and force-pushed.
cd "$WORK" || exit 1

if git init -q . \
    && git checkout -q -b "$BRANCH" \
    && git add scholar.json \
    && git -c commit.gpgsign=false commit -q -m "Google Scholar citation numbers" \
    && git push -q -f "$REPO_URL" "$BRANCH"; then
    echo "published to the $BRANCH branch"
else
    echo "the numbers were fetched but could not be pushed to GitHub"
    exit 1
fi
