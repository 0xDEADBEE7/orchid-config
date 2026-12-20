---
tags: [orchestration, review]
state: note
type: knowledge
---

# Review the exact candidate

Give a fresh reviewer the original requirements, agreed decisions, base and candidate SHA. Ask for read-only checks in isolated storage, without suggesting a verdict.

| Evidence | What it establishes |
|---|---|
| Worker tests with substitutes | Local behaviour, not compatibility |
| Full suite on integrated HEAD | The combined change passes existing checks |
| Independent user scenario | The requested behaviour works outside the author's tests |

Require `ACCEPT` or `REQUEST CHANGES`, tested SHA, checks, untested risks and a reproduction for each blocker. Treat new requirements separately from defects.

Send a revision to the original owner. Integrate the fix, then resume the reviewer with the new SHA. If the candidate or target changed, reassess the diff and repeat affected checks. Never transfer approval to a different commit.

## Related

- [Leave a handoff another session can verify](handoff.md)
- [Draft a review for the user to approve](review-comments.md)
