---
tags: [topo, code-review, testing]
state: note
type: knowledge
---

# Identify behaviour worth testing on a failure path

Choose an input that makes two plausible implementations behave differently.
If one location in a pipe names a missing file, does `topo at` still return a
later valid match? A missing file alone cannot distinguish the two outcomes.

Find a test by its input. Open it at the first line of the returned range
and keep only the assertions for the mixed input.

```console
$ rg -nHF 'absent.rs' tests/projects.rs | topo at
tests/projects.rs::at_pipes_deduplicate_declarations_in_hit_order_and_skip_diagnostic_noise (L373–412)
$ topo tests/projects.rs:373 | rg -F -A6 'let mixed'
    let mixed = project.pipe_at("absent.rs:3\nmore.py:2:5: code\n");
    assert!(mixed.status.success());
    assert!(String::from_utf8_lossy(&mixed.stderr).contains("absent.rs"));
    assert_eq!(
        String::from_utf8(mixed.stdout).unwrap(),
        "more.py::more (L1–2)\n"
    );
```

The test checks three things. The command succeeds, the warning names the
missing file on stderr and stdout contains only the valid match. Run that
test from the Topology checkout to check the current build.

```bash
cargo test --test projects at_pipes_deduplicate_declarations_in_hit_order_and_skip_diagnostic_noise -- --exact
```

Check that the runner reports one test. An exact filter can match zero.
Say whether you proposed a test, found the assertion or ran it successfully.

## Which failure would reveal a partial update?

In one review a delete handler scored just five points. It sent two requests
in sequence. What would the user see if the second failed?

| Operation | Failure to trigger | What to check afterwards |
|---|---|---|
| Two requests | Let the first succeed, reject the second | Compare the UI with the saved state after a reload |
| One transaction | Reject a later item after the first write | Read back the first item and its revision to check rollback |

Check that the intended rejection occurred. A malformed request could give
the same error status before any write was attempted.

## Related

- [check-what-a-refactor-must-preserve](check-what-a-refactor-must-preserve.md)
- [trace-behaviour-across-boundaries](trace-behaviour-across-boundaries.md)
- [find-uses-of-a-name](find-uses-of-a-name.md)
- [SKILL](SKILL.md)
