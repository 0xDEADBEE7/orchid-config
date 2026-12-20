---
tags: [orchestration, handoff]
state: note
type: knowledge
---

# Leave a handoff another session can verify

Use an existing brief, issue or local PR draft before creating another tracker. Git shows which commits landed, not who approved them.

```text
Goal and acceptance criteria:
Base / candidate SHA / workspace:
Active roles: session ID | owned paths | last verified result | next dependency
Review: verdict | reviewed SHA | evidence | outstanding risks
Next authorised action and stop condition:
```

Delegate PR drafting against the exact diff. Keep the draft outside the candidate checkout. Mark checks pending until evidence arrives. On resumption compare the recorded SHA to the actual head and distinguish reported results from checks run now.

Approval of the code is not permission to push, publish, post a review or merge. Confirm the user authorised each action separately.

## Related

- [Recover an interrupted assignment](recovery.md)
- [Prepare a pull request for approval](pull-request.md)
- [Draft a review for the user to approve](review-comments.md)
