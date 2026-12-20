---
tags: [topo, navigation, pipelines]
state: note
type: knowledge
---

# Find the declaration at a location

When a search finds many lines, first ask how many functions contain them.
Keep the filename with `-H` even when searching a single file.

```console
$ rg -nH 'if order\.' tests/fixtures/score
tests/fixtures/score/orders.py:7:        if order.paid:
tests/fixtures/score/orders.py:10:                    if order.priority:
tests/fixtures/score/orders.py:19:        if order.paid:
$ rg -nH 'if order\.' tests/fixtures/score | topo at
tests/fixtures/score/orders.py::dispatch (L4–14)
tests/fixtures/score/orders.py::needs_stock (L17–25)
```

Lines 7 and 10 both belong to `dispatch`. To see how much the priority check
adds to cognitive complexity, take line 10 straight to the score. Drop
`score` to read the function when you need to see what happens after the check.

```console
$ topo score tests/fixtures/score/orders.py:10
red     16 cog   10 lines  tests/fixtures/score/orders.py::dispatch (L4–14)
   6  +1  for order in orders:
   7  +2    if order.paid:
   8  +3      for depot in warehouses:
   9  +4        if depot.has_stock(order):
  10  +5          if order.priority:
  12  +1          else:
```

Plain `file:line:column: message` diagnostics work in the same pipeline.
Run from the directory the paths are relative to. Topo skips hits outside
declarations. At a call site, `topo at` identifies the surrounding declaration.
Use `topo find` to look for declarations of the name being called.

## When a line contains two callbacks

Ask for the candidates, then copy the location of the one you want.

```console
$ topo at tests/fixtures/typescript/semantics.tsx:79
tests/fixtures/typescript/semantics.tsx:79:10  register(…) (L79–79)
tests/fixtures/typescript/semantics.tsx:79:19  register(…) (L79–79)
$ topo tests/fixtures/typescript/semantics.tsx:79:19
tests/fixtures/typescript/semantics.tsx::register(…) (L79–79)
() => 2
```

## When a single match is misleading

A line alone can select a nested callback even when the warning points just
past it. Preserve the column when converting `file(line,column)` diagnostics.

```console
$ topo at tests/fixtures/typescript/semantics.tsx:12
tests/fixtures/typescript/semantics.tsx::select (L12–12)
```

```bash
printf '%s\n' 'tests/fixtures/typescript/semantics.tsx(12,84): example' |
  sed -nE 's/^(.+)\(([0-9]+),([0-9]+)\):.*/\1:\2:\3/p' | topo at
```

```text
tests/fixtures/typescript/semantics.tsx::List (L11–19)
```

Lines and UTF-8 byte columns start at 1. The conversion above changes only
the punctuation. If the tool counts characters or starts at zero, locate
the expression again with `rg -nH --column` to get its byte position.

## Related

- [find-uses-of-a-name](find-uses-of-a-name.md)
- [distinguish-same-name-declarations](distinguish-same-name-declarations.md)
- [investigate-linter-findings](investigate-linter-findings.md)
- [investigate-nested-functions](investigate-nested-functions.md)
- [SKILL](SKILL.md)
