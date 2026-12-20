---
tags: [topo, linting, pipelines]
state: note
type: knowledge
---

# Investigate linter findings one rule at a time

Save the linter's plain output and record its exit status with
`lint_status=$?` immediately after it runs. From the directory the paths
refer to, filter one rule with `rg -F 'deep-nesting' lint.txt | topo at`.
Try it with these sample diagnostics.

```bash
rg -F 'deep-nesting' <<'LINT' | topo at
tests/fixtures/score/orders.py:9:17: deep-nesting
tests/fixtures/score/orders.py:10:21: deep-nesting
tests/fixtures/score/orders.py:28:1: missing-docstring
LINT
```

```text
tests/fixtures/score/orders.py::dispatch (L4–14)
```

Two warnings lead to one function. Use the original location to see why the
second condition costs five points and what it controls.

```console
$ topo score tests/fixtures/score/orders.py:10:21 | head -n 6
red     16 cog   10 lines  tests/fixtures/score/orders.py::dispatch (L4–14)
   6  +1  for order in orders:
   7  +2    if order.paid:
   8  +3      for depot in warehouses:
   9  +4        if depot.has_stock(order):
  10  +5          if order.priority:
$ topo tests/fixtures/score/orders.py:10:21 | tail -n 5
                    if order.priority:
                        depot.expedite(order)
                    else:
                        depot.queue(order)
                    break
```

The condition chooses how to send an order. Both branches must still stop
the search for a depot. That is the constraint to check before flattening
the loop.

If the pipeline produces no rows, inspect the unfiltered diagnostics. A
summary, a path relative to another directory or a warning outside a
declaration can all disappear from this view. Only the linter can report
whether its run passed.

## Related

- [find-the-declaration-at-a-location](find-the-declaration-at-a-location.md)
- [interpret-disagreement-between-tools](interpret-disagreement-between-tools.md)
- [check-what-a-refactor-must-preserve](check-what-a-refactor-must-preserve.md)
- [SKILL](SKILL.md)
