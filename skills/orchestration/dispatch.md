---
tags: [orchid, orchestration]
state: note
type: knowledge
---

# Start or resume an Orchid worker

| Assignment | Session |
|---|---|
| Revise a deliverable or recheck a requested fix | Resume its owner if the workspace is still valid |
| Independent judgement or unrelated work | Create a fresh child |
| New parent after handoff | Verify parentage; don't assume an old worker will notify you |

```bash
# Check available agents before choosing one
"$ORCHID_BIN" agent
```

Set `agent`, `label`, `dir` (absolute path) and `brief`. One create per new assignment. Orchid registers the current parent by default.

```bash
# Record the returned ID even if sending later fails
created=$("$ORCHID_BIN" create --agent "$agent" --label "$label" --working-dir "$dir") &&
id=$(printf '%s' "$created" | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])') &&
printf '%s\n' "$id"
```

```bash
# Send once to the new ID or a known idle owner
"$ORCHID_BIN" send --id "$id" -- "$brief"
```

`queued` means accepted behind running work, not interrupted. Don't resend. Record the ID, role and expected result. A working directory sets the starting location, not an exclusive lock.

## Related

- [Give a worker a bounded assignment](assignment.md)
- [Act on child notifications](notifications.md)
