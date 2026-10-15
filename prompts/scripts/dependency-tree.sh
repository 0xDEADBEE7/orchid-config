#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

mode=${1:-normal}
if [[ "$mode" != normal && "$mode" != --inverted ]]; then
    printf 'usage: %s [--inverted]\n' "$0" >&2
    exit 2
fi

"$stash_bin" get | TREE_MODE="$mode" python3 -c '
import json
import os
import sys

objects = [json.loads(line) for line in sys.stdin if line.strip()]
tickets = {o["id"]: o for o in objects if o.get("type") == "ticket" and o.get("id")}
children = {ticket_id: [] for ticket_id in tickets}
indegree = {ticket_id: 0 for ticket_id in tickets}

for edge in (o for o in objects if o.get("type") == "dependency"):
    source = edge.get("from")
    target = edge.get("to")
    if source in tickets and target in tickets:
        parent, child = (target, source) if os.environ["TREE_MODE"] == "--inverted" else (source, target)
        if child not in children[parent]:
            children[parent].append(child)
            indegree[child] += 1

for values in children.values():
    values.sort(key=lambda ticket_id: (tickets[ticket_id].get("title", ""), ticket_id))

def label(ticket_id):
    ticket = tickets[ticket_id]
    title = ticket.get("title", "")
    state = ticket.get("state", "open")
    suffix = f" — {title}" if title else ""
    text = f"{ticket_id} [{state}]{suffix}"
    normalized_state = state.lower().replace("_", "-")
    if sys.stdout.isatty() and "NO_COLOR" not in os.environ:
        if normalized_state in {"completed", "closed", "done", "resolved", "cancelled"}:
            return f"\033[38;5;245m{text}\033[0m"
        if normalized_state in {
            "in-progress",
            "in progress",
            "inprogress",
            "wip",
            "working",
            "active",
            "started",
            "underway",
        }:
            return f"\033[32m{text}\033[0m"
    return text

shown = set()
active = set()

def render(ticket_id, prefix, is_last):
    branch = "└── " if is_last else "├── "
    if ticket_id in active:
        print(f"{prefix}{branch}{label(ticket_id)} (cycle)")
        return
    if ticket_id in shown:
        print(f"{prefix}{branch}{label(ticket_id)} (already shown above)")
        return

    print(f"{prefix}{branch}{label(ticket_id)}")
    shown.add(ticket_id)
    active.add(ticket_id)
    descendants = children[ticket_id]
    next_prefix = prefix + ("    " if is_last else "│   ")
    for index, child in enumerate(descendants):
        render(child, next_prefix, index == len(descendants) - 1)
    active.remove(ticket_id)

def subtree_size(ticket_id, seen=None):
    seen = set() if seen is None else seen
    if ticket_id in seen:
        return 0
    seen.add(ticket_id)
    return 1 + sum(subtree_size(child, seen) for child in children[ticket_id])

roots = sorted(
    (ticket_id for ticket_id, degree in indegree.items() if degree == 0),
    key=lambda ticket_id: (-subtree_size(ticket_id), tickets[ticket_id].get("title", ""), ticket_id),
)

print("./tickets/")
for index, root in enumerate(roots):
    render(root, "", index == len(roots) - 1)

# Include cyclic or otherwise unreachable tickets rather than hiding them.
for ticket_id in sorted(tickets, key=lambda value: (tickets[value].get("title", ""), value)):
    if ticket_id not in shown:
        render(ticket_id, "", True)

if not tickets:
    print("└── (no tickets)")
' 
