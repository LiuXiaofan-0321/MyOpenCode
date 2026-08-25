#!/usr/bin/env sh
set -eu

: "${OPENCODE_SERVER_PASSWORD:?OPENCODE_SERVER_PASSWORD is required. Add it as a Codespaces Secret.}"

if ! command -v opencode >/dev/null 2>&1; then
  echo "OpenCode is not installed. Rebuild the development container." >&2
  exit 1
fi

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
workspace_root=${OPENCODE_WORKSPACE_ROOT:-"$(dirname "$repo_dir")"}

mkdir -p "$workspace_root/projects"
export OPENCODE_CONFIG=${OPENCODE_CONFIG:-"$repo_dir/opencode.json"}

if [ ! -f "$OPENCODE_CONFIG" ]; then
  echo "OpenCode config not found: $OPENCODE_CONFIG" >&2
  exit 1
fi

cd "$workspace_root"

if [ -n "${CODESPACE_NAME:-}" ] && [ -n "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]; then
  echo "OpenCode Web: https://${CODESPACE_NAME}-4096.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
fi

exec opencode web --hostname 0.0.0.0 --port 4096
