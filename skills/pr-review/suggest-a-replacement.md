---
tags: [github, pr-review, suggestions]
state: note
type: knowledge
---

# Suggest a replacement the author can apply directly

Use GitHub's `suggestion` block only when one readable replacement of roughly 1–5 lines fully fixes the issue.

1. Select exactly the lines to replace on the updated side.
2. Preserve indentation and every selected line that should stay. To insert a guard before a call, repeat the call after the guard.
3. Apply the exact replacement in an isolated copy and verify the behaviour.
4. Put the explanation and fenced `suggestion` in the same comment.

If the fix needs another edit, a design choice or more investigation, use words instead.

## Related

- [write-one-comment](write-one-comment.md)
- [proofread-by-id](proofread-by-id.md)
- [publish](publish.md)
