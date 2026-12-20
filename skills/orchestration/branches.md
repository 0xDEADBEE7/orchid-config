---
tags: [orchestration, git]
state: note
type: knowledge
---

# Choose a branching strategy

Start with the repository's contribution rules and the intended PR target. Record the target branch and exact starting commit. Don't assume the current checkout is the base.

| What ships together? | Branch from | Integrate into |
|---|---|---|
| One change, one writer | Target tip | One feature branch is enough |
| Independent PRs | Same pinned target commit | Target separately after each review |
| Parallel parts of one PR | Same agreed feature commit | One feature branch owned by the integrator |
| B needs A's implementation | A's accepted commit | A first, then B |

For a single PR with parallel writers:

```text
target @ T
  feature/tasks @ C (shared contract)
    tasks/storage from C -> S
    tasks/cli     from C -> L
  feature/tasks takes S then L -> H (review H against T)
```

- One owner advances each branch. Workers commit locally on their assigned branches, never directly on the target.
- If A changes after B starts, record the new dependency, reconcile B and retest. Don't silently rewrite a shared branch.
- For separate dependent PRs, initially target B at A to show only B's diff. After A lands, verify B's ancestry and diff against the real target before retargeting. A squash can change ancestry.
- If both workers need to change the same decision, settle it first. More branches won't settle it.

## Related

- [Choose a workspace for each writer](workspaces.md)
- [Prepare a Git worktree for a worker](worktrees.md)
- [Integrate only the commits you inspected](integration.md)
