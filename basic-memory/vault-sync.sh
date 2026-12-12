#!/bin/sh
# Syncs the vault with its Git remote: commits local changes, rebases on the remote, pushes.
set -u
cd /vault || exit 1

# The repo's origin uses the host's SSH alias; map it to GitHub inside the container.
git config --global url."git@github.com:".insteadOf "github-mind-palace:"

while true; do
  if [ -n "$(git status --porcelain)" ]; then
    git add -A
    git commit -q -m "Vault sync $(date '+%Y-%m-%d %H:%M')"
  fi

  if git pull -q --rebase origin main; then
    git push -q origin main || echo "$(date '+%F %T') push failed"
  else
    echo "$(date '+%F %T') pull failed; resolve manually in /opt/appdata/mind-palace"
    git rebase --abort 2>/dev/null
  fi

  sleep "${SYNC_INTERVAL:-300}"
done
