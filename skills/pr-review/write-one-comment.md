---
tags: [pr-review, writing]
state: note
type: knowledge
---

# Write one comment per finding

Anchor the comment to the smallest part of the diff that shows the issue: one expression, or a short range if the relationship matters.

| Keep | Leave out |
|---|---|
| Exact input, identifier or observable result | Raw logs, private paths, secrets |
| A useful suggestion or genuine question | Severity labels, urgency, priority tags |
| Plain words you'd use with a colleague | Filler, review logistics, bylines, signatures |

One or two sentences often suffice. Use steps for a sequence, a table for comparisons or a fenced block for a command.

When there's feedback, acknowledge what the PR achieves overall **once**, naturally within one substantive comment. Vary the wording. Never give praise its own comment, summary or ID.

## Related

- [verify-a-finding](verify-a-finding.md)
- [suggest-a-replacement](suggest-a-replacement.md)
- [proofread-by-id](proofread-by-id.md)
