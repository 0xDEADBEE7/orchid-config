---
tags: [orchid, orchestration]
state: note
type: knowledge
---

# Act on child notifications

In a parent session with completion notifications, dispatch ready work and end the turn. No routine `await` or polling. Give a short, nonempty update: an empty response can register as `provider returned no text`.

On each wake, consider **all** new results. Don't rely on a separate turn per child.

| Result | Action |
|---|---|
| Already handled ID and revision | Don't dispatch the successor twice |
| Idle with evidence | Check the deliverable against its assignment |
| Newly satisfied prerequisites | Start the next owner now |
| Blocked or unexpected failure | Resolve the missing decision or recover |
| Others still running | Name the remaining dependency in one line |
| All required results accepted | Report outcome, evidence, limits and next decision |

Example: `CLI ready. Storage still running; integration needs both.`

## Related

- [Recover an interrupted assignment](recovery.md)
- [Choose which tasks can start together](dependencies.md)
