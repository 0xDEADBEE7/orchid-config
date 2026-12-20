---
tags: [pr-review, design, patterns]
state: note
type: assertion
---

# A design pattern should solve a problem in today's code

Compare the pattern with a direct function or existing type. Name what the pattern saves.

| Problem | Candidate |
|---|---|
| Several callers repeat the same choice of provider | Factory |
| Callers repeatedly assemble options that can form invalid combinations | Builder |
| Independent variants start from the same configured object | Prototype |
| Exactly one shared instance is required | Singleton, after checking lifetime, concurrent use and test isolation |

## Related

- [compare-designs](compare-designs.md)
- [verify-a-finding](verify-a-finding.md)
