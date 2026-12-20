---
tags: [orchestration, delegation]
state: note
type: assertion
---

# The orchestrator owns the outcome, not the implementation

Before dispatch, state the observable result, what would prove it, and what the user has authorised. A request for a draft ends at a draft.

| Keep with the orchestrator | Delegate |
|---|---|
| Scope, priorities, unresolved user choices | Research and options with tradeoffs |
| Who can start, where they work | Detailed plan and interface definitions |
| Which results can be combined | Implementation and conflict resolution |
| Whether evidence meets the request | Tests, independent review and PR drafts |

Start with one owner. Add a worker for independent work, a separate judgement, or context too large to carry here. Don't turn each row into a required agent.

Ask for a decision, evidence and a pointer to detail. If a report is unclear, request the missing fact before reading the implementation yourself.

## Related

- [Choose which tasks can start together](dependencies.md)
- [Give a worker a bounded assignment](assignment.md)
