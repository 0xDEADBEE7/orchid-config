---
tags: [github, pr-review, proofreading]
state: note
type: knowledge
---

# Proofread the exact review by stable ID

Show the user the proposed wording in chat. Number from **0**. Include a summary row only for substantive feedback spanning the PR.

| ID | COMMENT |
|---|---|
| 0 | Nice work making Orchid more reliable when things go wrong. Could we cover nested hooks too? One still wrote a file after `stop` returned `cancelled`. |
| 1 | Can we reject unknown flags before `--`? Running `send --id ID --no-run --timeout 5 hello` stores `5` as the message. |
| 2 | Could `model_ids` pass the certificate error back to `pick_model`? Returning an empty list makes a missing certificate look like a missing model. |

Example locations · 0 `src/hooks.rs:113` · 1 `src/cli_send.rs:24` · 2 `src/config/connection.rs:174–176`

- Keep destinations outside the comments. Escape table separators and preserve line breaks. Put complete `suggestion` blocks and other blocks below the table under the same ID with the target range.
- “Shorten 2, drop 1” leaves 0 unchanged. Show 0 and 2 again. The next new ID is 3.
- Draft only: finish with the preview. Otherwise ask the user to confirm the full set or request edits by ID. **Stop until they confirm.** An initial request to post, edits, delegate approval or silence do not count.
- Confirmation covers the exact wording, code, locations and revision. If any change, recheck affected findings and show the revised set for fresh confirmation.

## Related

- [GitHub PR review](SKILL.md)

- [write-one-comment](write-one-comment.md)
- [suggest-a-replacement](suggest-a-replacement.md)
- [publish](publish.md)
