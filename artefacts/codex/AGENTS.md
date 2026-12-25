## Git branch naming

Every new branch must start with exactly one of these five prefixes
from [Conventional Branch](https://conventionalbranch.org/).

`feat/`, `fix/`, `chore/`, `hotfix/`, `release/`

No other prefixes are allowed, including aliases and all AI agent prefixes.
Follow repository naming rules only within this allowlist. Rename an existing
branch only when the user explicitly requests it.

Choose the type by the overall purpose of the branch.

- `feat/host-management` adds functionality.
- `fix/compass-compatibility` corrects existing behavior.
- `chore/update-dependencies` covers maintenance, standalone refactoring,
  documentation, and tooling.
- `hotfix/authentication-failure` fixes an urgent production issue.
- `release/v1.2.0` prepares a release.

Use `<type>/<description>` with a short lowercase kebab-case description.
Use dots for version numbers. When an issue ID is available, put it first
in the description, as in `feat/1234-host-discovery`. Preserve ticket
capitalization when the repository requires it.

## Git commits

Follow [Conventional Commits](https://www.conventionalcommits.org/).
Choose each commit type independently of the branch type. For example,
a `feat/` branch can include `refactor`, `test`, `ci`, and `docs` commits.
