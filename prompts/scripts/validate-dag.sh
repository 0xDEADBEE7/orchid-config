#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

if [ "$#" -ne 1 ]; then
  echo "usage: $0 PLAN" >&2
  exit 2
fi

plan=$1

"$stash_bin" get plan="$plan" | PLAN="$plan" python3 -c '
import json
import os
import sys
from collections import Counter

objects = [json.loads(line) for line in sys.stdin if line.strip()]
nodes = {
    item["id"]: item
    for item in objects
    if isinstance(item.get("id"), str)
    and isinstance(item.get("state"), str)
    and isinstance(item.get("label"), str)
}
edges = [
    (item.get("from"), item.get("to"))
    for item in objects
    if "state" not in item
    and "label" not in item
    and ("from" in item or "to" in item)
]
errors = []

plan = os.environ["PLAN"]
if not nodes:
    print(f"invalid DAG: plan not found: {plan}", file=sys.stderr)
    raise SystemExit(1)
selected = set(nodes)

valid_edges = []
for source, target in edges:
    if not isinstance(source, str) or not isinstance(target, str):
        errors.append("dependency must have string from and to fields")
        continue
    if source not in nodes:
        errors.append(f"missing dependency source: {source}")
    if target not in nodes:
        errors.append(f"missing dependency target: {target}")
    if source == target:
        errors.append(f"self-dependency: {source}")
    if source in nodes and target in nodes and source in selected and target in selected:
        valid_edges.append((source, target))

for edge, count in Counter(valid_edges).items():
    if count > 1:
        errors.append(f"duplicate dependency: {edge[0]} -> {edge[1]}")

children = {node_id: [] for node_id in selected if node_id in nodes}
for source, target in set(valid_edges):
    children[source].append(target)

state = {}
stack = []
cycle = None

def visit(node_id):
    global cycle
    state[node_id] = 1
    stack.append(node_id)
    for child in children[node_id]:
        if state.get(child, 0) == 0 and visit(child):
            return True
        if state.get(child) == 1:
            start = stack.index(child)
            cycle = stack[start:] + [child]
            return True
    stack.pop()
    state[node_id] = 2
    return False

for node_id in sorted(children):
    if state.get(node_id, 0) == 0 and visit(node_id):
        errors.append("dependency cycle: " + " -> ".join(cycle))
        break

if errors:
    for error in dict.fromkeys(errors):
        print(f"invalid DAG: {error}", file=sys.stderr)
    raise SystemExit(1)

print(f"valid DAG: {len(children)} nodes, {len(set(valid_edges))} edges")
'
