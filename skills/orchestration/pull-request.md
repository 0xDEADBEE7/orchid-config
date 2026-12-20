---
tags: [orchestration, git]
state: note
type: knowledge
---

# Prepare a pull request for approval

Give the author the repository, target branch, base SHA, candidate SHA and verified results. Request a local draft only. Follow the repository's PR template when present.

```text
Title: user-visible outcome
Why: problem and impact
Change: behaviour before and after
Verification: tested SHA, checks, results and gaps
Risk: compatibility, rollout or rollback limits
```

Compare the draft to the actual diff. Show the exact title, body, target and source to the user. Get confirmation before publishing. If authorised to push, verify the remote head matches the reviewed SHA. Check for an existing PR before creating another. Return the PR URL and outstanding checks. Creation does not authorise merging.

## Related

- [Review the exact candidate](review.md)
- [Leave a handoff another session can verify](handoff.md)
