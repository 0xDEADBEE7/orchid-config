---
tags: [pr-review, evidence]
state: note
type: knowledge
---

# Verify a finding before commenting

Trace the change through its callers, tests and failure paths. Use isolated fixtures. Keep credentials away from PR code.

| Candidate | Evidence worth keeping |
|---|---|
| Defect introduced or exposed by the PR | Exact input, focused test or code path that shows expected versus actual behaviour |
| Simpler design | An alternative that preserves behaviour and names what disappears |
| Already discussed | New evidence that changes the conclusion; otherwise skip it |
| Unrelated defect, style preference or hypothetical future need | Skip it |

Tell the user which checks ran and what remains unverified, outside the public draft. If nothing warrants a comment, say so in chat. Skip the table and publication.

## Related

- [identify-the-diff](identify-the-diff.md)
- [compare-designs](compare-designs.md)
- [write-one-comment](write-one-comment.md)
