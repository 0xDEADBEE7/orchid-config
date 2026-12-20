---
tags: [github, pr-review, publication]
state: note
type: knowledge
---

# Publish a confirmed GitHub review with `gh`

Follow the [publication checks](publish.md) before posting. Use the current file path and absolute line numbers. `RIGHT` covers additions and visible context. `LEFT` covers deletions.

With authenticated `gh` on GitHub.com, set `repo` to the base owner/repo, `pr` to the number and `base` to the reviewed base SHA. Keep each JSON payload in a private temporary file.

| Confirmed text | How to send it |
|---|---|
| Summary with optional inline comments | One [comment review](https://docs.github.com/en/rest/pulls/reviews#create-a-review-for-a-pull-request). Use `event` set to `COMMENT`, the full reviewed head SHA as `commit_id`, the summary as `body` and an optional `comments` array. Each inline item has `path`, `line`, `side` and `body`. |
| Inline comments only | Use [individual inline comments](https://docs.github.com/en/rest/pulls/comments#create-a-review-comment-for-a-pull-request). Each file contains `commit_id`, `path`, `line`, `side` and `body`. Leave the summary out. |

For a range, add `start_line` and `start_side` to the inline item. Use `line` and `side` for the final line. Keep the range on one side within a single diff hunk. Omit both start fields for a single line. A `suggestion` block replaces the entire selection on the updated side, so include any selected lines that need to stay.

For an authorised [edit to an existing comment](https://docs.github.com/en/rest/pulls/comments#update-a-review-comment-for-a-pull-request), verify the author, revision, location and current text. Check the full inline draft below, then send only `body` in the PATCH request. Changing the location requires a new comment. Preserve existing threads unless the user confirms moving them.

Run the read-only check from the skill directory on each file before submission. It checks revisions, anchors, pending reviews and exact repeats. Read existing discussions to catch paraphrases. A passing check cannot grant permission.

```sh
python3 scripts/check_review.py "$repo" "$pr" "$base" "$payload"
```

## With a confirmed summary

Submit the checked file once. Use the returned numeric ID for `review_id`. The PR comments endpoint includes the exact lines and sides for verification.

```sh
gh api --method POST "repos/$repo/pulls/$pr/reviews" --input "$payload" --jq '{id,html_url,state,commit_id}'
gh api --paginate "repos/$repo/pulls/$pr/comments?per_page=100" \
  --jq ".[] | select(.pull_request_review_id == $review_id) | {path,start_line,start_side,line,side,commit_id,body,html_url}"
```

## Inline comments only

Check, send and verify each confirmed inline comment separately. Stop on a failed check or ambiguous result.

```sh
gh api --method POST "repos/$repo/pulls/$pr/comments" --input "$payload" \
  --jq '{id,html_url,commit_id,path,start_line,start_side,line,side,body}'
```

## Related

- [publish](publish.md)
- [identify-the-diff](identify-the-diff.md)
- [suggest-a-replacement](suggest-a-replacement.md)
