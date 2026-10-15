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

objects = [json.loads(line) for line in sys.stdin if line.strip()]
tasks = {
    item["id"]: item
    for item in objects
    if isinstance(item.get("id"), str)
    and isinstance(item.get("state"), str)
    and isinstance(item.get("label"), str)
}
edges = [
    (item["from"], item["to"])
    for item in objects
    if "state" not in item
    and "label" not in item
    and isinstance(item.get("from"), str)
    and isinstance(item.get("to"), str)
]

plan = os.environ["PLAN"]
if not tasks:
    print(f"plan not found: {plan}", file=sys.stderr)
    raise SystemExit(1)
selected = set(tasks)

terminal_states = {"closed", "completed", "done", "resolved", "cancelled"}

def state(task):
    return str(task.get("state", "open")).lower().replace("_", "-").replace(" ", "-")

def open_dependencies(task_id):
    result = []
    for source, target in edges:
        if target != task_id or source not in selected:
            continue
        dependency = tasks.get(source)
        if dependency is None or state(dependency) not in terminal_states:
            result.append(source)
    return sorted(set(result))

candidates = []
for task_id in selected:
    task = tasks[task_id]
    if state(task) != "open":
        continue
    if not open_dependencies(task_id):
        candidates.append(task_id)

json.dump(sorted(candidates), sys.stdout, separators=(",", ":"))
print()
'
