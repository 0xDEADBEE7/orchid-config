#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

candidates=$(
  "$stash_bin" get | jq -s -c '
    . as $all |
    def state: (.state // "open" | ascii_downcase | gsub("_"; "-") | gsub(" "; "-"));
    def terminal: state | IN("completed", "closed", "done", "resolved", "cancelled");
    def in_progress: state | IN("in-progress", "inprogress", "wip", "working", "active", "started", "underway");
    [ $all[]
      | select(.type == "ticket" and state == "open" and (in_progress | not)) as $ticket
      | select(
          [ $all[]
            | select(.type == "dependency" and .to == $ticket.id)
            | .from as $dependency_id
            | $all[]
            | select(.type == "ticket" and .id == $dependency_id)
            | terminal
          ] | all
        )
      | {
          ticket: $ticket,
          unlock_count: [
            $all[]
            | select(.type == "dependency" and .from == $ticket.id)
            | .to as $dependent_id
            | $all[]
            | select(.type == "ticket" and .id == $dependent_id)
            | select(terminal | not)
            | .id
          ] | unique | length
        }
    ]
    | if length == 0 then [] else
        (max_by(.unlock_count).unlock_count) as $max
        | map(select(.unlock_count == $max))
        | sort_by(.ticket.id)
        | [.[0].ticket]
      end
  '
)

count=$(jq 'length' <<<"$candidates")
if [ "$count" -eq 0 ]; then
  echo "no ready tickets" >&2
  exit 1
fi

jq -c '.[0]' <<<"$candidates"
