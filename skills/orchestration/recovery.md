---
tags: [orchid, orchestration]
state: note
type: knowledge
---

# Recover an interrupted assignment

After a failed turn, missing notification or handoff, compare the expected assignments with the parent's recorded children once. Supply the old parent ID after a handoff; omit it for the current session.

```bash
# List direct child IDs, statuses, versions and update times
python3 ~/.config/orchid/skills/orchestration/scripts/children.py "$parent_id"
```

```bash
# Inspect one missing report without restarting the worker
"$ORCHID_BIN" get "$id" --last-message
```

| Observation | Next step |
|---|---|
| Running | Keep ownership in place. A queued correction won't interrupt the current task. |
| Idle | Match the report to the latest assignment and actual artifact. |
| Failed or interrupted | Inspect partial changes and completed side effects before retrying. |
| Unknown | Verify the session and workspace. Never start a competing writer on uncertainty. |

Resume with the last verified checkpoint and remaining work. If the same failure repeats, change the approach or escalate. Don't replay a push, post or merge without checking whether it happened.

## Related

- [Start or resume an Orchid worker](dispatch.md)
- [Leave a handoff another session can verify](handoff.md)
