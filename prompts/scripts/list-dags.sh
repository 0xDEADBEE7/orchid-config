#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

if [ "$#" -ne 0 ]; then
  echo "usage: $0" >&2
  exit 2
fi

"$stash_bin" get | jq -s '
  [
    .[]
    | select(
        (.plan | type == "string")
        and (.id | type == "string")
        and (.state | type == "string")
        and (.label | type == "string")
      )
    | .plan
  ]
  | unique
  | .[]
'
