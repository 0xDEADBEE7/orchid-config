---
tags: [pr-review, design]
state: note
type: knowledge
---

# Compare the proposed design with a simpler one

Even when tests pass, ask: what does this enable? What could we remove and still deliver it?

| Look at | Ask |
|---|---|
| State and branches | Could an existing operation do the same job? |
| Responsibilities | Can we name the module's job in one sentence? Could two parts change or be tested independently? |
| Repetition | Do the callers share a rule that must change together, or just look alike? |
| Helpers | Does a helper only forward arguments? Does it need an exception for every caller? |

Compare the caller **and** its helpers: nesting, total code and places a reader must visit. Use Topo's review guidance when available. A score alone doesn't justify a split. Prefer fewer steps when clarity, behaviour, diagnostics and tests hold up.

## Related

- [when-a-pattern-helps](when-a-pattern-helps.md)
- [verify-a-finding](verify-a-finding.md)
