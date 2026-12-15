# Git

One feature, one commit on `main`. The history of `main` is a list of features and fixes, one line each.

## What one commit holds

- One feature or one fix, with its tests, docs and `CHANGELOG.md` line.
- An unrelated change (a rule, a script, another fix) gets its own branch and its own commit.
- A fix for a feature that is already on `main` is a new commit. Never amend or rewrite a pushed commit, never force-push `main`.

## Flow

1. Work on a branch: `feature/<short-name>` or `fix/<short-name>`. Never commit to `main` directly.
2. On the branch, commit as often as needed. These commits do not reach `main`.
3. Before the merge, all checks in `testing.md` pass.
4. Commit only when the user asks. Then merge with squash:

```bash
git switch main
git merge --squash feature/<short-name>
git commit
Scripts/check-anonymous.sh
git push origin main
git branch -D feature/<short-name>
```

- `Scripts/check-anonymous.sh` reads the last commit message, so run it after `git commit` and before the push.
- Push only `main`. Never `git push --all`, never push a work branch.

## Commit message

- Subject: what the feature does, imperative mood, no prefix, under about 72 characters. Example: `Add an Updates section to Settings with Check Now and Update Now`.
- Body: what changed for the user and the main technical points, plain English, lines wrapped at 72.
- The message describes the whole feature, not the steps on the branch.
