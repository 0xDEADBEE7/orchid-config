#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

"$stash_bin" get type=ticket |
  jq -c '.state = "open"' |
  "$stash_bin" set >/dev/null

echo "reset tickets to open in $STASH_DIR"
