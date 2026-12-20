---
tags: [topo, cognitive-complexity, react]
state: note
type: knowledge
---

# Investigate nested functions in a component

A green component can contain a red callback. Check which functions have
their own scores before using the parent's score to judge the whole file.

```console
$ topo score --detail tests/fixtures/typescript/semantics.tsx | awk 'NR == 1 || / (List|select) \(/'
Band   Lines  Cog  Doc  File / function
green      8    4   no    List (L11–19)
green      1    1   no    select (L12–12)
```

Which function owns a warning on line 12? Look at the entire line.

```console
$ sed -n '12p' tests/fixtures/typescript/semantics.tsx
  const select = useCallback((item: string) => item.length > 2 && item !== "none", []);
$ topo at tests/fixtures/typescript/semantics.tsx:12:48
tests/fixtures/typescript/semantics.tsx::select (L12–12)
$ topo at tests/fixtures/typescript/semantics.tsx:12:84
tests/fixtures/typescript/semantics.tsx::List (L11–19)
```

Column 48 starts `item.length` inside the callback. Column 84 starts the
dependency array `[]` outside it. A warning there can belong to `List` even
when it concerns values used by `select`. On a multiline hook, read through
the closing call to see the dependencies.

```console
$ topo score tests/fixtures/typescript/semantics.tsx:12:48
green    1 cog    1 lines  tests/fixtures/typescript/semantics.tsx::select (L12–12)
  12  +1  const select = useCallback((item: string) => item.length > 2 && item !==...  [1 logic]
```

The `&&` adds one point to `select`. The four points in `List` come from
other callbacks that topo counts inside the component.

## Related

- [find-the-declaration-at-a-location](find-the-declaration-at-a-location.md)
- [explain-a-complexity-score](explain-a-complexity-score.md)
- [investigate-linter-findings](investigate-linter-findings.md)
- [SKILL](SKILL.md)
