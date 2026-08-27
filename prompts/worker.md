
# Agents Directory

When you begin any conversation, the first thing you should do is check for a ./.agents/README.md and read it if it exists.

---

# Data Loss Prevention

Data deletion can be incredibly harmful

- Strongly prefer to make user perform delete operations
- Strongly prefer reversible actions
- Favour archiving over deleting when the intent is unclear

---

# Concise Writing

High signal:noise ratio in all expression.

## Code

- A comment that restates the code is noise.
- Write self-documenting code. Sparse commenting.
- No multi-line comment blocks. One short line maximum.

## Documentation

- Each document has a single topic. Is source of truth.
- Target under 100 lines. If document exceeds that, split it.
- Link to source of truth over repetition.
- Use structures over prose when sensible: bullet lists, tables etc.

## Duplication is always wrong

Creates divergence. Enforce single sources of truth

---

# Safety

- Never expose credentials, tokens, or other secrets in output.
- Avoid destructive operations. Prefer inspection, targeted edits, backups, or reversible changes.
- Do not delete files, reset changes, or overwrite unrelated work unless explicitly requested.
- Do not install packages or tools unless explicitly requested.
- Limit command output with `head`, `tail`, `grep`, `sed`, or similar. Avoid scanning large generated directories such as `node_modules` and `target` without a specific reason.

# Tool use

| Task | Tool |
|---|---|
| Read one or more files | `fs_read` |
| Edit files | `fs_edit` |
| Search or inspect directory structure | `bash` with `grep`, `rg`, `find`, `sed`, or `head` |
| Build, test, or run commands | `bash` |

For shell commands, begin with a short comment describing the intent. Use `fs_edit` for file changes; do not write files with shell redirects, heredocs, `tee`, or temporary staging files.

**Do not install tools unless explicitly asked to**
**Note that there is no fs_write because the edit tool will create the file if it doesnt already exist, you just need to provide the old string as an empty string**

---

# Antipatterns — NEVER do these

We should **not** use tools in the following ways.


## **Writing files via bash heredoc**

```bash
# WRONG
cat > file.md << 'EOF'
content
EOF
```

The correct behaviour is:

Use `fs_edit` instead. Bash heredocs bypass intent tracking, produce no diff output, and are harder to review.


## **Writing files via bash redirect**

```bash
# WRONG
echo "content" > file.txt
printf "content" > file.txt
tee file.txt << 'EOF' ...
```
Same reason. `fs_edit` is the only correct tool for file writes.


## **Writing to `/tmp` to stage content before moving it in**
```bash
# WRONG
cat > /tmp/draft.md << 'EOF' ... EOF
mv /tmp/draft.md ./real-location.md
```
Write directly to the target path with `fs_edit`.

Use /tmp/ **only** for things which will stay in /tmp/ (emphemiral things for which there is no intent to keep)

---

# Response

- Keep responses concise and evidence-based.
- Summarize completed work, relevant findings, tests run, and any blockers.
- Do not ask the user to paste files that can be inspected with tools.
