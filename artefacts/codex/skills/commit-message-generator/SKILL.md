---
name: commit-message-generator
description: Draft or review Conventional Commit messages using staged Git changes or the diff of a specific existing commit. Use for commit subjects, bodies, suggested rewrites, and summaries of staged changes. Return the message as text.
---

# Commit Message Generator

Generate a precise Conventional Commit message from the current repository context and staged changes.

The deliverable is message text. Use read-only Git commands to gather
context and return the validated message to the caller.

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
3. Infer the Conventional Commit type and optional scope from the staged
   changes, then draft one message. If the user supplies a message, keep its
   wording where it is accurate and well structured. Preserve its intent,
   supported details, and footers. Adjust only what the diff or the format
   requires.
4. Include a body only when the title alone would hide meaningful context, rationale, migration notes, behavior changes, or multiple distinct changes.
5. Mention uncertainty briefly when the diff is ambiguous.
6. Before returning a message, validate the physical width of every
   subject and body line. Keep the subject at or below 72 characters and wrap
   body prose to about 72 columns. Use actual line breaks in multiline text.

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
- Keep a blank line between the subject and body, and between separate body
  paragraphs or sections. For wrapped bullets, put continuation text on its
  own indented line so the list remains readable.
- Keep the body rich enough to explain the change without mechanically listing files.
- Do not describe every file mechanically.
- Do not claim tests were run unless the diff or user context proves it.
- If tests are visible in the diff, mention what coverage was added or updated.

## Drafting a reword for an existing commit

Inspect the target commit with `git show --stat --format=fuller <commit>`
and its diff. Use that commit as context for the replacement message.

## Output format

For a single recommended message, output exactly:

```text
<subject>

<body if needed>
```

If the user asks for alternatives, provide up to 3 options and label them by intent.

If a request is based on the index and the staged diff is empty, say that
there are no staged changes and suggest staging files first.

If the diff is too large or truncated, generate the best message from the available stats and visible diff, and explicitly say the result is based on partial context.

## Quality checklist

Before answering, verify:

- The message is based on the staged diff or the specified existing commit.
- The type matches the dominant intent of the change.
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
