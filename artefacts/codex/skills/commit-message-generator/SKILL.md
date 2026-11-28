---
name: commit-message-generator
description: generate high-quality git commit messages from the current repository context and staged changes. use when the user asks for a commit message, conventional commit, git commit title/body, or asks to summarize staged changes. the skill should inspect staged changes with git diff --cached, infer the most accurate conventional commit type and optional scope, include a body only when it adds useful context, and avoid inventing information not present in the repository or diff.
---

# Commit Message Generator

Generate a precise Conventional Commit message from the current repository context and staged changes.

## Default workflow

1. Inspect staged changes from the repository root.
   - Prefer running `scripts/gather_staged_context.py` from this skill, passing the repo path when known.
   - If the repo path is not known, ask for it or use the current working directory when the execution environment clearly has the project mounted.
   - If commands cannot be run, ask the user to paste `git diff --cached --stat` and `git diff --cached`.
2. Read the gathered context:
   - staged file list and stats
   - staged diff
   - current branch name
   - recent commit style
   - detected package/framework files when available
3. Draft one recommended message from the gathered context.
   - Prefer the newest available GPT Luna model. Use the session's model list
     when exposed. Otherwise, if present, use the picker-visible entries
     (`visibility: list`) in `models_cache.json` under the active Codex home
     (`CODEX_HOME`, or the client's default). Compare GPT version components
     numerically and use the exact Luna model ID from the list.
   - If the selected model is already active, draft directly. Otherwise, spawn
     one subagent with the selected Luna model ID and its default reasoning
     effort. Give it the staged context and the message rules below. Ask it to
     return only a draft and any material uncertainty.
   - Wait for the draft and check it against the staged changes. If you cannot
     identify an available Luna model or delegation fails, draft directly in
     the current chat.
4. Include a body only when the title alone would hide meaningful context, rationale, migration notes, behavior changes, or multiple distinct changes.
5. Mention uncertainty briefly when the diff is ambiguous.
6. Before returning or applying a message, validate the physical width of every
   subject and body line. Keep the subject at or below 72 characters and wrap
   body prose to about 72 columns. A long `-m` paragraph is not acceptable even
   when the rendered commit viewer wraps it visually.

## Required git inspection

Use staged changes, not unstaged changes:

```bash
git diff --cached --stat
git diff --cached --name-status
git diff --cached
```

Also inspect lightweight context when available:

```bash
git branch --show-current
git log -10 --pretty=format:%s
```

Do not use `git diff` without `--cached` as the source of truth for the commit message. The user specifically wants staged changes.

## Conventional Commit rules

Format the subject as:

```text
type(scope): concise imperative summary
```

Use no period at the end of the subject. Keep it within the conventional
commit subject width, ideally around 50-72 characters and rarely above 72.
Prefer clarity over unnatural shortening, but avoid long titles that wrap
poorly.

Common types:

- `feat`: user-visible or API capability added
- `fix`: bug fix or incorrect behavior corrected
- `refactor`: internal restructuring without intended behavior change
- `perf`: performance improvement
- `test`: tests added or changed only, or primarily test-related
- `docs`: documentation only
- `style`: formatting/lint-only changes with no logic change
- `build`: build system, dependencies, package manager, bundler, Docker build changes
- `ci`: CI/CD workflows or automation
- `chore`: maintenance that does not fit the above
- `revert`: reverts a previous commit

Scope guidance:

- Use a scope when the changed files reveal a clear area, package, module, feature, route, component, or service.
- Prefer short lowercase scopes such as `auth`, `api`, `ui`, `checkout`, `db`, `deps`, `ci`, `tests`.
- Omit scope when changes cross many unrelated areas or no meaningful scope is visible.
- Do not invent product or ticket names unless they appear in branch names, files, or diff text.

Breaking changes:

- Add `!` after the type/scope only when the diff clearly introduces a breaking API, schema, CLI, config, or behavior change.
- Include a `BREAKING CHANGE:` footer explaining the impact.

## Body rules

Add a body when one or more are true:

- Multiple files or modules changed and the subject cannot capture the full intent.
- The diff shows non-obvious rationale, tradeoffs, migrations, or error-handling behavior.
- The change affects user-visible behavior, data shape, API contract, auth, payments, security, performance, or deployment.
- Tests were added to cover a specific scenario and that matters.
- There is a breaking change, follow-up action, or compatibility note.

Omit the body when the change is simple and self-explanatory, such as a one-file typo fix, small docs edit, or straightforward test rename.

Body style:

- Prefer one concise paragraph that captures the intent, the visible impact, and any relevant tradeoff or follow-up.
- Use 1-3 short bullet points only when they add clarity for multi-part changes, migrations, or notable edge cases.
- Treat line wrapping as a formatting requirement: wrap every body paragraph
  and bullet at the standard commit-message width, roughly 72 columns. Wrap
  footer explanations the same way. Never output a long paragraph, bullet, or
  footer explanation as one unwrapped physical line.
- For a multiline commit or reword, do not pass escaped `\n` sequences through
  `git -m` or another command argument: some shells and CLI wrappers preserve
  them literally. Create a temporary message file with the complete message
  and actual newline characters, then apply it with `git commit -F <file>` or
  `git commit --amend -F <file>`. Use the available file-writing tool to
  populate the file; do not assume shell quoting converted `\n` to line
  breaks. Remove the temporary file after the commit succeeds.
- After commit or amend, inspect `git show -s --format=%B HEAD`. Confirm the
  body appears on separate physical lines (not containing literal `\n`), and
  verify with a line-length check that no subject or body line exceeds 72
  characters; correct the message if any line is too long.
- Keep a blank line between the subject and body, and between separate body
  paragraphs or sections. For wrapped bullets, put continuation text on its
  own indented line so the list remains readable.
- Keep the body rich enough to explain the change without mechanically listing files.
- Do not describe every file mechanically.
- Do not claim tests were run unless the diff or user context proves it.
- If tests are visible in the diff, mention what coverage was added or updated.

## Rewording an existing commit

- If the user asks to reword a commit, inspect the target commit itself with
  `git show --stat --format=fuller <commit>` and its diff; staged changes may
  be empty or unrelated. Do not create an `amend!`/fixup commit unless the
  user specifically asks for one.
- For the latest commit, prepare the replacement message in a temporary file
  with real line breaks and run `git commit --amend -F <file>`. For an older
  commit, use an interactive rebase with `reword` on the exact target, taking
  care to preserve unrelated commits and local work.
- Rewriting a commit already pushed changes remote history. Only force-push
  when the user has authorized updating that pushed commit, and prefer
  `--force-with-lease`.

## Output format

For a single recommended message, output exactly:

```text
<subject>

<body if needed>
```

If the user asks for alternatives, provide up to 3 options and label them by intent.

If the staged diff is empty, say that there are no staged changes and suggest staging files first.

If the diff is too large or truncated, generate the best message from the available stats and visible diff, and explicitly say the result is based on partial context.

## Quality checklist

Before answering, verify:

- The message is based on `git diff --cached`, not unstaged files.
- The type matches the dominant intent of the staged changes.
- The scope is present only when it is genuinely supported.
- The subject uses imperative mood, for example `add`, `fix`, `update`, `remove`, `handle`.
- The body adds context instead of repeating the subject.
- The message does not invent issue numbers, test results, reviewers, deployment details, or business rationale.

## Examples

### Simple fix

Staged changes: update validation so empty email returns an error.

```text
fix(auth): reject empty email during login
```

### Feature with useful body

Staged changes: add endpoints, service logic, tests, and docs for export flow.

```text
feat(exports): add CSV export flow

- Adds the export endpoint and service path for generating CSV files.
- Covers successful exports and invalid filter handling with tests.
```

### Refactor with context

Staged changes: split a large service into smaller modules with no behavior change.

```text
refactor(payments): split payment processing helpers

- Moves validation and provider mapping into focused helper modules.
- Keeps the existing processing flow intact while reducing service complexity.
```

### Breaking change

```text
feat(api)!: require explicit account id for transfers

BREAKING CHANGE: transfer requests must now include `accountId`; requests
without it are rejected during validation.
```
