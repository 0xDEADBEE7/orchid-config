---
tags: [orchestration, delegation]
state: note
type: knowledge
---

# Give a worker a bounded assignment

Put details where the worker can read them. Pass a path and revision, not another worker's transcript. Confirm the artifact exists in that worker's checkout.

```text
Outcome: <observable result and acceptance example>
Read: <brief path, section and revision>
Own: <absolute workspace, branch, files or deliverable>
Limits: <shared surfaces and permissions; name concurrent work>
Check: <local evidence; identify what needs integration>
Return: <artifact or SHA, checks, remaining risks, blockers in 60 words>
Stop if: <decision or dependency outside this assignment>
```

For a writer, specify whether to commit and which paths to stage. For a reviewer, request a verdict without edits. Unless assigned, exclude further delegation, publishing and changes outside the workspace.

Ask a blocked worker for the smallest decision that would let it continue. Route technical questions to the boundary owner; take unresolved changes in user intent back to the user.

## Related

- [Start or resume an Orchid worker](dispatch.md)
- [Review the exact candidate](review.md)
