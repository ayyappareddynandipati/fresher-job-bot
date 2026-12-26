#!/usr/bin/env bash
# Keeps the encrypted job database in a GitHub Release instead of in git.
# A release file is replaced on every run, so the repository doesn't grow.
#
#   database.sh restore   release -> data/jobs.db.enc
#   database.sh save      data/jobs.db.enc -> release (the previous one is kept as .bak)
#
# The release is the only copy: git has no database to fall back to. If the release or
# its files are missing, restore stops with an error. Starting with an old or empty
# database would lose data and send old jobs again.
set -euo pipefail

TAG=jobs-data
DB=data/jobs.db.enc
BACKUP=$DB.bak

retry() {
  for attempt in 1 2 3; do
    "$@" && return 0
    sleep "${RETRY_WAIT:-5}"
  done
  return 1
}

# Prints "yes" or "no". Any error other than "not found" stops the run.
release_exists() {
  local error
  if error=$(gh api "repos/$GITHUB_REPOSITORY/releases/tags/$TAG" 2>&1 >/dev/null); then
    echo yes
  elif [[ $error == *"HTTP 404"* ]]; then
    echo no
  else
    echo "::error::Could not check for the saved database: $error" >&2
    return 1
  fi
}

download() {
  gh release download "$TAG" --repo "$GITHUB_REPOSITORY" --pattern "$1" --output "$DB.download" --clobber
}

upload() {
  gh release upload "$TAG" "$1" --repo "$GITHUB_REPOSITORY" --clobber
}

restore() {
  local exists
  exists=$(release_exists)
  if [ "$exists" = no ]; then
    echo "::error::The $TAG release was not found, so there is no saved database to restore."
    exit 1
  fi
  mkdir -p data
  if ! retry download jobs.db.enc; then
    echo "::warning::The newest database is missing. Using the backup from the run before."
    retry download jobs.db.enc.bak || { echo "::error::No saved database could be downloaded."; exit 1; }
  fi
  mv "$DB.download" "$DB"
  cp "$DB" "$BACKUP"
}

save() {
  local exists
  exists=$(release_exists)
  if [ "$exists" = no ]; then
    gh release create "$TAG" --repo "$GITHUB_REPOSITORY" --latest=false \
      --title "Job database" --notes "The bot's encrypted database. Replaced on every run. Do not delete."
  fi
  # Backup first: if the second upload fails, the next run can still continue from it.
  retry upload "$BACKUP"
  retry upload "$DB"
}

case "${1:-}" in
  restore) restore ;;
  save) save ;;
  *) echo "usage: database.sh restore|save" >&2; exit 2 ;;
esac
