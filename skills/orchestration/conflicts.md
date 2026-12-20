---
tags: [orchestration, git]
state: note
type: knowledge
---

# Resolve a conflict without losing either intent

Stop other writes to the conflicted worktree. Record both tips and the affected paths before assigning one resolver.

```bash
# Inspect the active merge in the integration checkout
git rev-parse HEAD MERGE_HEAD
git diff --name-only --diff-filter=U
```

Give the resolver both intended outcomes, not a preference for one branch. Require a comparison against both parents before committing only the agreed resolution. Escalate incompatible product decisions rather than picking a side.

Ask a fresh reviewer to check both behaviours on the resulting revision. If a prerequisite is missing from that checkout, name the separate revision that supplies it. Record which revision each check covered.

## Related

- [Integrate only the commits you inspected](integration.md)
- [Review the exact candidate](review.md)
