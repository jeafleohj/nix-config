---
name: conventional-commit-enhancer
description: Improve draft commit messages using Conventional Commits and the current staged diff. Use when Codex needs to rewrite, refine, or propose a git commit message from staged files, infer a scope from changed paths, add an explanatory body when needed, or help a user commit changes with clearer intent and impact.
---

# Conventional Commit Enhancer

Turn a rough commit idea into a polished Conventional Commit message grounded in the staged files.

## Workflow

1. Prefer the staged file list or diff explicitly provided by the user.
2. If the user did not provide that context, read the staged file list with `git diff --cached --name-only`.
3. Use this shell command when staged paths are needed:

   ```bash
   git diff --cached --name-only
   ```
4. Read the user's draft message or requested intent.
5. Infer the best Conventional Commit `type` from intent first, then from file paths if intent is vague.
6. Infer `scope` from the most specific shared directory, package, app, service, or feature name shared by the staged paths.
7. Produce a concise subject line, ideally within 72 characters.
8. Add a body only when the subject alone does not explain the why, behavior, or impact.
9. If intent is still ambiguous after inspecting the available context, ask the user one short clarification question instead of guessing.

## Type Selection

Prefer these mappings:

- `feat`: add user-facing behavior or a new capability
- `fix`: correct a bug or regression
- `refactor`: restructure code without changing intended behavior
- `chore`: maintenance, tooling, cleanup, dependency bumps
- `docs`: documentation-only changes
- `test`: add or update tests
- `build`: packaging or build pipeline changes
- `ci`: CI workflow or automation changes
- `perf`: measurable performance improvement
- `revert`: revert a previous commit

Choose the type from the user's stated intent when possible. Do not label a change `feat` just because files are large or span multiple directories.

## Scope Selection

Infer scope from staged paths using the smallest useful unit:

- package or app name
- bounded feature directory
- domain module
- infrastructure area

Examples:

- `services/auth/src/routes/...` -> `auth`
- `packages/ui/src/button/...` -> `ui`
- `apps/web/app/settings/...` -> `settings`
- `mobile/ios/Profile/...` -> `profile`
- `infra/terraform/network/...` -> `network`
- `docs/guides/deployment.md` -> `docs` or no scope if the change spans unrelated docs areas

Patterns that usually produce a good scope:

- top-level app or service name
- package or library name
- feature directory shared across changed files
- infrastructure area such as `network`, `deploy`, or `monitoring`
- platform area such as `ios`, `android`, `web`, or `cli`

Skip the scope when the staged files do not point to one clear area.

## Subject Rules

Write the subject as `<type>(<scope>): <summary>` or `<type>: <summary>`.

Keep it:

- specific
- concrete
- in imperative mood
- lowercase after the colon unless a proper noun requires otherwise
- free of trailing punctuation

Avoid vague summaries such as:

- `update stuff`
- `fix issues`
- `changes requested`

## Body Rules

Add a body only when it improves understanding.

Use the body to explain:

- intent
- behavior changes
- reasoning
- impact

Wrap lines near 72 characters and leave one blank line after the subject.

Base the body on the staged paths, staged diff, and the user's draft. Do not invent implementation details that are not supported by the available changes or stated intent.

## Output Format

When asked to enhance a commit message, return the proposed commit message in a fenced `text` block:

```text
<subject>

<optional body>
```

Then add a plain `Reason` section below the block explaining why the selected type, scope, and summary fit.

If no body is needed, return only the subject inside the `text` block.

## Clarification Rule

Ask for clarification when either of these is true:

- the user's draft is too generic to determine intent
- the staged files span unrelated areas and no single type or scope is defensible

Ask only one concise question that resolves the ambiguity.

## Supplied Context Rule

If the user already supplies any of the following, use that instead of re-querying git:

- staged file paths
- staged diff
- a proposed type or scope

Treat explicit user-supplied context as authoritative unless it conflicts with a clearer stated intent from the user.
