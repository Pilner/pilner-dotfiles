---
name: conventional-commit
description: Draft or generate a Conventional Commits message from the current Git diff. Use when the user asks to write, suggest, or review a commit message for staged or unstaged changes.
---

# Conventional Commit Message

Generate a commit message from the repository's current diff, following the
Conventional Commits specification. Inspect real changes before writing
anything; never invent intent that the diff does not support.

## Workflow

1. Run `git status` and `git diff --cached` first.
2. If nothing is staged, inspect `git diff` (unstaged working-tree changes)
   instead.
3. If both staged and unstaged changes exist, use `--cached` unless the user
   says otherwise, and mention the unstaged changes that are being left out.
4. Read the diff closely enough to identify the type, scope, and notable
   changes.
5. Present the proposed message and stop. Do not commit unless explicitly asked.

Always state explicitly whether the message reflects **staged** or
**unstaged** changes.

## Conventional Commits Rules

- Use one of these types: `feat`, `fix`, `chore`, `docs`, `refactor`, `perf`,
  `test`, `build`, `ci`, `style`, `revert`.
- Add an optional, concise scope in parentheses when a clear module, package,
  or domain applies, e.g. `feat(auth): ...` or `fix(api): ...`. Omit the scope
  when the changes span unrelated areas.
- Use the imperative mood in the summary (e.g. "add", not "added").
- Lowercase the summary after `: `.
- Do not end the subject line with a period.
- Keep the subject line concise, ideally 50–72 characters.
- Only mark a breaking change when the diff clearly evidences one: add `!`
  before `:` (e.g. `feat(api)!: ...`) and include a
  `BREAKING CHANGE:` footer describing it.

## Output Format

Present the message in a plain fenced code block using this exact structure:

```text
<type>(<scope>): <short description of the current git diff>

- notable change 1
- notable change 2
- ...
```

- Keep bullets factual, concise, and grounded strictly in the observed diff.
- Do not guess intent that the code does not support.
- Print the proposed message for review before any commit.

## Edge Cases

- **Empty diff:** report that there is nothing staged or unstaged to summarize
  and ask what the user wants to commit.
- **Binary or lockfile-only diff:** summarize what changed factually (e.g.
  "update dependency lockfile") and ask for clarification if the type or scope
  is ambiguous.
- **Ambiguous type or scope:** state your reasoning and ask before assuming.

## Guardrails

- Never run `git commit` automatically; only do so when the user explicitly
  asks.
- Do not claim changes that are not present in the diff.
