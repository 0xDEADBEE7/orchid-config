#!/usr/bin/env bash
set -euo pipefail

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
stash_bin=${STASH_BIN:-"$root/target/debug/stash"}
next_script="$root/scripts/next-ticket.sh"
store=$(mktemp -d "${TMPDIR:-/tmp}/stash-graph-smoke.XXXXXX")
trap 'rm -rf "$store"' EXIT

export STASH_DIR="$store" STASH_BIN="$stash_bin"

"$root/scripts/mock-stash.sh"

for _ in 1 2 3 4 5; do
  ticket=$("$next_script")
  jq -e '.id == "jira-101" or .id == "jira-102"' >/dev/null <<<"$ticket"
done

echo "smoke test passed: selected ticket has no open dependencies"
