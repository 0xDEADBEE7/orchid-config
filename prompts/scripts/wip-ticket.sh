#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

id=${1:-}
if [ -z "$id" ] || [ "$#" -ne 1 ]; then
  echo "usage: $0 TICKET_ID" >&2
  exit 2
fi

ticket=$("$stash_bin" get "$id") || {
  echo "ticket not found: $id" >&2
  exit 1
}

if ! jq -e '.type == "ticket"' >/dev/null <<<"$ticket"; then
  echo "not a ticket: $id" >&2
  exit 1
fi

jq -c '.state = "wip"' <<<"$ticket" | "$stash_bin" set >/dev/null

echo "set $id to wip"
