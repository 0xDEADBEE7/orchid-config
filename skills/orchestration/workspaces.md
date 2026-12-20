---
tags: [orchestration, git]
state: note
type: knowledge
---

# Choose a workspace for each writer

| Situation | Workspace |
|---|---|
| One writer, or strictly separate files with isolated checks | Shared checkout with explicit file ownership |
| Concurrent commits, overlapping files or incompatible build states | One branch and worktree per writer |
| One change needs another's unfinished interface | Start from the agreed interface commit, or wait |

Worktrees separate files and staging areas, not ports, databases, caches or remote services. Assign isolated test resources too.

Keep the user's uncommitted work intact. It won't follow a new worktree. If required inputs exist only there, agree how to share them before splitting. Reserve a separate integration checkout when combining branches.

## Related

- [Choose a branching strategy](branches.md)
- [Prepare a Git worktree for a worker](worktrees.md)
- [Integrate only the commits you inspected](integration.md)
