# Task: Add Missing Documentation Only

## Objective

Add concise documentation to every file and function marked `d = 0` in the assay report.

This is a documentation-only task. Do not change code behavior, structure, APIs, formatting, or tests.

## Interpreting the Assay Report

For this task, use only the **`d` column**:

- `d = 0`: documentation is missing. Add documentation.
- `d = 1`: documentation is already present. Do not modify it.

Ignore all other columns and statuses:

- `LoC`
- `CC`
- `Cog`
- `HV`
- `NMI`
- `GREEN`, `YELLOW`, or `RED`

A file row with `d = 0` requires file- or module-level documentation. A function row with `d = 0` requires documentation for that function. Process only the items identified by the `d` column.

## Scope

- Process files in the order shown in the report.
- Add one concise documentation comment to each target file or module.
- Add one concise documentation comment to each target function or method.
- Do not modify items marked `d = 1`.
- Do not document additional items unless required by the project’s language conventions.

## Documentation Style

Use the language’s standard documentation-comment syntax.

Examples:

```text
[language-specific file or module documentation]
Describes the module's responsibility.
```

```text
[language-specific function documentation]
Loads a session from persistent storage.
```

For languages without formal documentation comments, use the project’s established documentation convention. Do not invent a new format if the codebase already has one.

Documentation should:

- Describe the purpose or externally observable behavior.
- Be concise, normally one sentence.
- Use clear, direct language.
- Avoid implementation details unless necessary for understanding the API.
- Avoid repeating the function or module name without explaining its purpose.

## Procedure

For each target file:

1. Open that file.
2. Identify the file and functions marked `d = 0`.
3. Add only the missing documentation comments.
4. Leave existing documentation unchanged.
5. Review the file to ensure no code was edited.
6. Continue directly to the next target file.

Do not perform unrelated exploration or cleanup between files.

## Restrictions

Do not:

- Refactor, rename, or reorganize code.
- Change signatures, visibility, control flow, types, literals, or imports.
- Reformat unrelated lines.
- Add tests, dependencies, or configuration.
- Fix warnings or unrelated issues.
- Rewrite existing documentation.
- Add documentation based on `YELLOW` or `RED` status alone.
- Use the other assay metrics to select or prioritize work.
- Delete, reorder, or otherwise alter existing code.

## Verification

After completing the task:

1. Recheck every target identified by `d = 0`.
2. Confirm each now has the appropriate file/module or function documentation.
3. Review the diff.
4. Confirm the diff contains documentation additions only.
5. Do not make any further cleanup changes.

Report the files updated and confirm that no code behavior was changed.

