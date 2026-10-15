#!/usr/bin/env bash
set -euo pipefail

script_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
. "$script_dir/common.sh"

if [ "$#" -ne 1 ]; then
  echo "usage: $0 PLAN" >&2
  exit 2
fi

plan=$1
next_ids_json=$("$script_dir/next-task.sh" "$plan")

"$stash_bin" get plan="$plan" | PLAN="$plan" NEXT_IDS_JSON="$next_ids_json" python3 -c '
import json
import os
import sys

objects = [json.loads(line) for line in sys.stdin if line.strip()]
nodes = {
    item["id"]: item
    for item in objects
    if isinstance(item.get("id"), str)
    and isinstance(item.get("state"), str)
    and isinstance(item.get("label"), str)
}
edges = [
    item
    for item in objects
    if "state" not in item
    and "label" not in item
    and isinstance(item.get("from"), str)
    and isinstance(item.get("to"), str)
]

plan = os.environ["PLAN"]
next_ids = set(json.loads(os.environ["NEXT_IDS_JSON"]))
if not nodes:
    print(f"plan not found: {plan}", file=sys.stderr)
    raise SystemExit(1)
selected = set(nodes)

terminal_states = {"closed", "completed", "done", "resolved", "cancelled"}

def normalized_state(node):
    return str(node.get("state", "open")).lower().replace("_", "-").replace(" ", "-")

def is_terminal(node_id):
    return normalized_state(nodes[node_id]) in terminal_states

def fig(node_id):
    if is_terminal(node_id):
        return {"color": "dim", "show-label": False}
    if node_id in next_ids:
        return {"color": "green", "show-label": True}
    return {"color": "red", "show-label": False}

result = {
    "type": "graph",
    "nodes": [
        {
            key: value
            for key, value in {
                "id": node_id,
                "label": nodes[node_id].get("label", nodes[node_id].get("title", node_id)),
                "fig": fig(node_id),
                "state": nodes[node_id].get("state"),
                "plan": nodes[node_id].get("plan"),
                "description": nodes[node_id].get("description"),
            }.items()
            if value is not None
        }
        for node_id in sorted(selected & nodes.keys())
    ],
    "edges": [
        {
            key: value
            for key, value in {
                "from": edge["from"],
                "to": edge["to"],
                "fig": {"color": "dim"}
                if is_terminal(edge["from"]) or is_terminal(edge["to"])
                else None,
            }.items()
            if value is not None
        }
        for edge in sorted(edges, key=lambda item: (item["from"], item["to"], item.get("id", "")))
    ],
}
json.dump(result, sys.stdout, indent=2)
print()
'
