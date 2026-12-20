---
tags: [orchestration, git]
state: note
type: knowledge
---

# Integrate only the commits you inspected

Ask each writer for a cohesive commit and full SHA. Check each against its assigned base, not a moving branch tip.

```bash
# Check ancestry, scope and whitespace before accepting a worker's result
git merge-base --is-ancestor "$base" "$sha" &&
git log --oneline "$base..$sha" &&
git diff --name-status "$base" "$sha" &&
git diff --check "$base" "$sha"
```

Unexpected paths, extra commits or missing ancestry need an explanation. A clean diff does not prove compatibility.

When authorised, combine accepted SHAs in dependency order in the designated integration worktree. Confirm the branch, expected HEAD and clean status before each merge. Follow the project's merge policy. Stop on conflict.

```bash
# Capture the integrated candidate for independent review
git rev-parse HEAD
```

Keep worker checkouts until their owners are finished and the candidate is accepted. Check for uncommitted, untracked and ignored files and confirm the candidate contains each tip before proposing retirement. Don't force removal or discard work.

## Related

- [Resolve a conflict without losing either intent](conflicts.md)
- [Review the exact candidate](review.md)
