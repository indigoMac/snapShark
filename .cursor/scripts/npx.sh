#!/bin/bash
# Cursor launches MCP servers with a minimal PATH. Pick an nvm Node that
# satisfies Heimdall (Node >= 20.19) and fall back to npx on PATH.
set -euo pipefail

best=""
best_major=-1
best_minor=-1
best_patch=-1

shopt -s nullglob
for dir in "$HOME"/.nvm/versions/node/v*; do
  ver="${dir##*/v}"
  IFS=. read -r major minor patch <<<"$ver"
  major="${major:-0}"
  minor="${minor:-0}"
  patch="${patch%%[^0-9]*}"
  patch="${patch:-0}"
  if (( major < 20 || (major == 20 && minor < 19) )); then
    continue
  fi
  if [[ ! -x "$dir/bin/npx" ]]; then
    continue
  fi
  if (( major > best_major || (major == best_major && minor > best_minor) || (major == best_major && minor == best_minor && patch > best_patch) )); then
    best="$dir/bin/npx"
    best_major=$major
    best_minor=$minor
    best_patch=$patch
  fi
done

if [[ -n "$best" ]]; then
  exec "$best" "$@"
fi

exec npx "$@"
