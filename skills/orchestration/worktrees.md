---
tags: [orchestration, git]
state: note
type: knowledge
---

# Prepare a Git worktree for a worker

Use an unused absolute `dir` outside the source checkout, a unique `branch` and an agreed `start` revision. Check existing assignments first.

```bash
# Inspect existing worktrees and resolve the starting commit
git status --short --branch
git worktree list
base=$(git rev-parse --verify "$start^{commit}")
```

```bash
# Create a new branch and verify its checkout before dispatch
git worktree add -b "$branch" "$dir" "${base:?}" &&
test "$(git -C "$dir" branch --show-current)" = "$branch" &&
test "$(git -C "$dir" rev-parse HEAD)" = "$base" &&
git -C "$dir" status --short --branch
```

If a check fails, stop. Don't force checkout or reset an existing branch. To resume, verify the existing path, branch, current tip and outstanding edits with its owner first.

Record `role | session ID | dir | branch | base`. Pass `dir` to Orchid's `--working-dir`. Give the worker its branch, expected start and owned paths. Require a full commit SHA and any outstanding edits in the return report.

## Related

- [Choose a branching strategy](branches.md)
- [Start or resume an Orchid worker](dispatch.md)
- [Integrate only the commits you inspected](integration.md)
