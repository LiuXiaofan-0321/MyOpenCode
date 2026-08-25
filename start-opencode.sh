#!/usr/bin/env sh
set -eu

: "${OPENCODE_SERVER_PASSWORD:?OPENCODE_SERVER_PASSWORD is required. Add it as a Codespaces Secret.}"

if ! command -v opencode >/dev/null 2>&1; then
  echo "OpenCode is not installed. Rebuild the development container." >&2
  exit 1
fi

exec opencode web --hostname 0.0.0.0 --port 4096
