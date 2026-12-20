---
tags: [orchestration, review]
state: note
type: knowledge
---

# Draft a review for the user to approve

Ask a fresh reviewer for proposed comments only. Supply the PR's base and head SHAs. Require evidence for each finding, including how the behaviour differs from what was requested.

Combine duplicates. Present the complete draft with stable IDs:

| ID | File and line | Proposed comment |
|---|---|---|
| R1 | task.py:42 | With A depending on B, this lets A finish while B is open. Could we check B before saving? |

Distinguish blockers from suggestions. Keep IDs when revising. Show the proposed review verdict too. Post only the exact comments and verdict the user confirms. If the head changes, verify the findings and anchors again before requesting fresh approval.

## Related

- [Review the exact candidate](review.md)
- [Prepare a pull request for approval](pull-request.md)
