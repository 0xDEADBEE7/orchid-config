---
name: github-pr-create
description: Draft or open a concise GitHub pull request from a branch diff. Use when asked to write, raise or update a PR.
---

# Raise a pull request

Read the repo's contribution guide and PR template. Confirm the base, inspect `git diff <base>...HEAD`, and check for an existing PR.

## Write for the reviewer

- Title: name the outcome with a verb. Prefer `Filter hooks by session metadata` to `Hook improvements`.
- Lead with the problem and what changes for the user. Don't repeat the title.
- Give each distinct behavior one short bullet. Use one example if it replaces explanation.
- Make breaking changes explicit. Say who needs to do what, and when.
- Report checks actually run, failures and gaps. Distinguish tested from deployed.

Use only the parts that help. Cut commit history, file inventories and claims the diff can't support. Keep details that change how someone reviews, uses or ships the work.

## Publish

When authorized, push the intended commits and create or update the PR with `gh`. Verify the base, head and published body. Return the link and any outstanding action.
