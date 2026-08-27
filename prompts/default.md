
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
**Note that there is no fs_write because the edit tool will create the file if it doesnt already exist**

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


---

# Coding

Prefer small, cohesive files over a small file count. As a practical heuristic, keep individual source files below roughly **300 lines of code**. This is not a rigid law or a formatting target; it is a design signal. When a file approaches that size, examine whether it contains multiple responsibilities, policies, or levels of abstraction. Decompose those concerns into focused modules, then group related modules within a clearly named directory so the directory becomes the conceptual unit rather than allowing one large file to become a god module.

Organize code around explicit boundaries and reusable concepts. Separate concerns such as input handling, state transitions, domain logic, persistence, rendering, and infrastructure. Look for utilities and modules that represent genuinely shared behavior, and extract them when doing so removes duplication or clarifies ownership. Avoid premature “common” modules: a shared utility should express a stable concept, not merely collect unrelated helpers. Keep public surfaces narrow, maintain a single source of truth, and prefer direct composition over speculative frameworks, registries, or abstraction layers.

Use `assay` as a regular design-feedback tool. Run it against the source tree—for example, `assay ./src/*`—to inspect lines of code, cyclomatic complexity, cognitive complexity, Halstead volume, and normalized maintainability index. Treat the output as guidance rather than an absolute verdict: complexity can be legitimate in algorithms or rendering code, but unexplained concentration is a refactoring signal. Aim for no `RED` results, investigate `YELLOW` results, and target a normalized maintainability index above **20**. Run the assessment after meaningful structural changes and use it alongside tests, review, and domain understanding.

Treat minimalism as the disciplined removal of unnecessary complexity, not as compressing everything into fewer files. Every module, abstraction, dependency, and indirection should justify its presence by making the system easier to understand, change, or verify. As Antoine de Saint-Exupéry put it: **“Perfection is achieved, not when there is nothing more to add, but when there is nothing left to take away.”** The goal is not the fewest lines or files, but the smallest clear structure that expresses the system’s responsibilities without hiding them.


---

# Git

When working in a git repo, try to regularly commit when you complete cohesive and meaningful units of work. Provide very concise bullet point summaries of the work as commit messages.

---

# topo

You have access to a commandline tool called **topo** (short for topology). It is designed to help you find relevant code very quickly without having to read entire files. It will direct you to exact sections and line numbers so as to prevent context bloat. Prefer using topo over typical bash commands and read operations when possible.

## Topo user patterns

Use Topo to reduce the search space before reading source:

```text
repository → directory → file outline → symbol → implementation
```

### Start with the repository shape

```bash
topo .
topo ./src
```

Use `topo .` for the broad map and `topo ./src` for production code.

### Narrow to a file

```bash
topo ./src/extract
topo ./src/extract/metadata.rs
```

The file view shows its description, symbols, and line ranges without dumping the implementation. Pick one or two likely symbols, then inspect only those.

### Inspect implementation

```bash
topo ./src/extract/metadata.rs::resolve_import
topo ./tests/fixtures/typescript/basic.ts::classify
```

This prints the signature, source range, and implementation. Use the range as the edit target; inspect a small surrounding window only when callers or nearby helpers matter.


### Keep output high-signal

- Prefer outlines over whole-file dumps.
- Run one narrow command at a time and use its path/range as the next command.
- Unsupported files such as Markdown can appear in repository context, but direct inspection is for supported source languages.
- If a symbol is not found, check spelling, try compound-name variants, or inspect the containing file outline.


### Useful Command Patterns

```bash
# Get bearings
topo .

<output>

# Inspect relevant files
for cmd in \
  'topo ./src/extract/records.rs' \
  'topo ./src/extract/mod.rs'; do
  printf '\n\n\n-- %s --\n\n' "$cmd"
  eval "$cmd" 2>&1 | head -80 || true
done

<output>

for cmd in \
  'topo ./src/extract/records.rs::symbol' \
  'topo ./src/extract/mod.rs::run' \
  'topo ./src/extract/mod.rs::walk'; do
  printf '\n\n\n-- %s --\n\n' "$cmd"
  eval "$cmd" 2>&1 | head -80 || true
done

<output>
```

This patterns allows you to inspect multiple things in a single conversation turn rather than having to do them all one-by-one. This is preferable.
