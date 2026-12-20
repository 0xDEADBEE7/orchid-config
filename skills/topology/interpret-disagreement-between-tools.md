---
tags: [topo, linting, code-review]
state: note
type: knowledge
---

# Interpret disagreement between topo and a linter

Check that both tools saw the same files, tests and revision. Check the
enabled rules. A function missing from topo's top five may still be red.

```console
$ topo score --guide tests/fixtures/score | tail -n 2
Yellow above 40 lines or 10 cog. Red above 75 lines or 15 cog.
Cog measures cognitive complexity. File lines and docs are unrated.
```

| Function | Linter reports a finding | Linter is silent |
|---|---|---|
| Red or yellow | Check whether the rule measures the same thing. | Check if length, complexity or both triggered the band. |
| Green | Read the flagged expression in context. | Trace any behaviour you suspect could fail. |

Two cognitive complexity checks can flag the same nesting twice. Count that
as one reason to read the function. A cyclomatic complexity rule counts
independent paths. Topo gives extra weight to nesting.

## When a warning depends on a type assumption

A linter called a fallback after `path[path.length - 1]` unnecessary. Try
`path = []`. The lookup gives `undefined`. Can an empty path reach this line?

In one TypeScript review, enabling `noUncheckedIndexedAccess` in a temporary
config reduced unnecessary-condition warnings from 28 to 12 with the same
source. Compare the individual warnings that changed. Check which inputs
the caller allows before removing a fallback.

## Related

- [choose-the-scope-of-a-quality-review](choose-the-scope-of-a-quality-review.md)
- [investigate-linter-findings](investigate-linter-findings.md)
- [identify-behaviour-worth-testing](identify-behaviour-worth-testing.md)
- [SKILL](SKILL.md)
