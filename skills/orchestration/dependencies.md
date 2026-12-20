---
tags: [orchestration, planning]
state: note
type: knowledge
---

# Choose which tasks can start together

For unfamiliar work, ask a planner to inspect the project and return only this table. Leave detailed briefs in a shared artifact.

| Owner | May start when | Produces |
|---|---|---|
| Planner | Goal agreed | Shared contract at revision C |
| Storage | C available | Storage commit S |
| CLI | C available | CLI commit L |
| Integrator | S and L verified | Candidate H |
| Reviewer | H available | Verdict on H |

A contract names the boundary both workers depend on. `Return a summary` left one worker returning text and the other expecting a dictionary. `Return integer fields total, failed, avg_ms in a dict` removed the guesswork.

- If the boundary is still changing, give it one owner first.
- If a requirement changes, identify affected rows, pause dependent starts and update the shared revision. Recheck completed work against the change.
- If only one row is ready, start it. Don't wait for unrelated work.

## Related

- [Choose a workspace for each writer](workspaces.md)
- [Act on child notifications](notifications.md)
