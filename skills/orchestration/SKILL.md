---
tags: [orchid, orchestration]
state: note
type: index
name: orchestration
description: Delegate work to Orchid agents, coordinate parallel sessions and Git worktrees, recover interrupted work, and manage independent review through delivery. Use when acting as an orchestrator or resuming a multi-agent task.
---

# Orchestrating work in Orchid

## Start here

- [The orchestrator owns the outcome, not the implementation](ownership.md)
- [Choose which tasks can start together](dependencies.md)
- [Give a worker a bounded assignment](assignment.md)

## Git branches and worktrees

- [Choose a branching strategy](branches.md)
- [Choose a workspace for each writer](workspaces.md)
- [Prepare a Git worktree for a worker](worktrees.md)
- [Integrate only the commits you inspected](integration.md)
- [Resolve a conflict without losing either intent](conflicts.md)

## Run the work

- [Start or resume an Orchid worker](dispatch.md)
- [Act on child notifications](notifications.md)
- [Recover an interrupted assignment](recovery.md)

## Related
- [Review the exact candidate](review.md)
- [Leave a handoff another session can verify](handoff.md)
- [Prepare a pull request for approval](pull-request.md)
- [Draft a review for the user to approve](review-comments.md)
