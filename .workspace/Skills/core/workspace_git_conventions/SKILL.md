---
name: workspace_git_conventions
description: |
  Git, branch, commit and GitHub pull request conventions for this workspace
  repository. Use before creating or renaming a branch, committing, amending
  or rebasing, pushing, opening or editing a PR, or reviewing a PR. Trigger
  on requests about branch names, commit messages, PR titles or descriptions,
  GitHub workflow, merge strategy, or review feedback.
---

# Workspace Git Conventions

These are conventions for this workspace repository. It has no Jira
dependency and does not use a `Minor/` prefix.

## Repository facts

- Host: `github.com`
- Primary/base branch: `main`
- Before a GitHub operation, confirm the remote and authenticate to the
  right host (`ssh -T git@github.com`; for `gh`, use
  `gh auth status --hostname github.com`).
- No PR template is defined yet.
- Do not assume a merge strategy from another repository. Check repository
  settings or recent PR history if the merge method matters.

## Precedence

1. **The repository's own files win.** A PR template
   (`.github/PULL_REQUEST_TEMPLATE.md` or `pull_request_template.md`) and
   `CONTRIBUTING.md` take precedence over this skill. Fill the template in
   place; do not replace it with your own structure.
2. **This skill** fills the gaps those files do not cover: branch names,
   subject format, base branch, merge style, PR body shape.
3. **If the repository's history disagrees with this skill, match the
   repository.** Run `git log --no-merges --pretty=%s -30` and follow the
   dominant pattern.

Never invent a convention. If this skill and the repository conflict, follow
the repository, then tell the user about the drift so this skill can be
fixed.

## Work-item counter

Use a simple, monotonically increasing three-digit counter instead of a
ticket key. One meaningful change/work item gets one number; all its
branches, commits, and PR title use that same number. There is no ticket to
create or link.

Before creating a branch, find the largest counter already used in reachable
commit subjects and local/remote branch names, then add one. Start at `001`
if none exists. Keep leading zeroes. Do not increment for every commit in
the same work item. If the branch/commit history has no reliable latest
number, inspect GitHub PR history or ask user rather than reusing a number.

Examples:

- Branch: `001-add-git-conventions`
- Commit subject: `001: Add Git conventions`
- PR title: `001: Add Git conventions`

## Branch naming

- Create feature branches from an up-to-date `main`.
- Format: `<counter>-<short-kebab-case-description>`, e.g.
  `002-fix-loading-state`.
- Keep a branch focused on one work item. Do not put ticket keys, usernames,
  `Minor/`, or other prefixes in the name.
- Check current branches before choosing a name; never reuse an existing
  branch name for unrelated work.

## Commit messages

- Format: `<counter>: <Sentence case summary>`
- Example: `002: Handle missing wallpaper files gracefully`
- Use the same counter as the branch and PR. Each commit for that work item
  uses that counter.
- Keep the summary concise, specific, in English, and without a trailing
  period. Avoid Conventional Commit prefixes (`feat:`, `fix(scope):`) and
  unrelated ticket references.
- Make separate commits for logical steps. Do not amend or rewrite existing
  commits unless user asks; apply review feedback as a new commit.
- Do not add `Signed-off-by`, `Co-authored-by`, or AI attribution trailers.
- If an existing commit message breaks the counter format, point it out and
  suggest a corrected version before any push.

## Pull requests

- PR base is `main`; verify the repository's current default branch before
  creating a PR rather than assuming it has not changed.
- PR title matches the main commit subject:
  `<counter>: <Sentence case summary>`. Squash-merged repositories make the
  title the permanent history entry, so write it well even if the branch
  commits were messy.
- Open PRs as ready for review, not drafts, unless the user asks for a
  draft.
- Use a concise body with exactly these sections:

  ```markdown
  ## Purpose
  Why the change is needed.

  ## Approach
  What changed and any useful implementation or review context.
  ```

- Describe observable behavior and relevant areas/files; mention tests run
  or known gaps when helpful. Do not add Jira links, ticket sections, or
  boilerplate checklists.
- Read the full diff and verify the branch is based on the intended base
  before opening a PR. If a PR already exists, inspect its title/body and
  update them to match the branch's current scope.
- Report the PR URL and a short summary after creating one.

## Safe GitHub workflow

- Before a push or PR operation, check `git status`, current branch,
  upstream, remote URL, and the diff. Confirm the remote and the
  authenticated GitHub identity.
- Never force-push `main`. For an explicitly requested rewrite of a feature
  branch, use `--force-with-lease`, not bare `--force`, and check for remote
  commits first.
- If `main` moved and the feature branch needs updating, ask user whether to
  merge or rebase when the choice affects branch history. Do not rewrite
  shared work.
- Do not push or create a PR unless user asks. A request to edit files or
  make a commit is not by itself permission to publish it.
- Never claim a push or PR succeeded without checking the command result.

## Reading and responding to PR reviews

- Read the PR diff and relevant source before evaluating a comment.
- Evaluate before acting: check whether each comment is correct, whether it
  applies to this change, and what the fix would cost. Do not implement a
  comment just because it was made; disagreement or partial agreement with a
  clear reason is an expected answer — explain it with evidence.
- Reply with the assessment and the proposed change, then wait for the user
  before pushing. Review comments are not authorisation to rewrite the
  branch.
- Make accepted feedback as a new commit, not an amend, unless user asks for
  a history rewrite.
- When reviewing a PR, prioritize correctness, regressions,
  privacy/security, and missing tests. Report actionable findings first,
  with file and line references; say explicitly when no material issues were
  found.

## Deriving and refreshing conventions

To derive or re-check a repository's current pattern, for example when
adjusting this skill for a team during the bake:

```bash
git -C <repo> rev-parse --abbrev-ref origin/HEAD | sed 's|^origin/||'
git -C <repo> log --no-merges --pretty=%s -60
git -C <repo> branch -r | grep -v HEAD | sed 's|origin/||' | awk -F/ '{print $1}' | sort | uniq -c | sort -rn
gh api repos/<owner>/<repo> --jq '.default_branch, .allow_squash_merge, .allow_merge_commit, .allow_rebase_merge'
```

The commands give, in order: the default base branch; the subject format in
dominant use; the branch-name prefixes actually in use (the `grep -v HEAD`
drops the symbolic `origin/HEAD -> origin/main` line, which would otherwise
appear as a bogus prefix); and the merge settings, which decide whether the
PR title or the branch commits land on the default branch.
