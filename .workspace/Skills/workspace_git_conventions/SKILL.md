---
name: workspace_git_conventions
description: |
  Git, branch, commit and GitHub pull request conventions for the WorkspaceKitchen repository.
  Use before creating or renaming a branch, committing,
  amending or rebasing, pushing, opening or editing a PR, or reviewing a PR.
  Trigger on requests about branch names, commit messages, PR titles or
  descriptions, GitHub workflow, merge strategy, or review feedback.
---

# WorkspaceKitchen Git Conventions

These are conventions for the WorkspaceKitchen repository. It has no Jira dependency and does
not use a `Minor/` prefix.

## Repository facts

- Primary/base branch: `main`
- Before a GitHub operation, confirm the remote and authenticate to the right
  host (`ssh -T git@github.com`; for `gh`, use
  `gh auth status --hostname github.com`).
- No PR template is defined yet. If one is added later, it takes precedence over
  the body shape below.
- Do not assume a merge strategy from another repository. Check repository
  settings or recent PR history if the merge method matters.

## Work-item counter

Use a simple, monotonically increasing three-digit counter instead of a ticket
key. One meaningful change/work item gets one number; all its branches, commits,
and PR title use that same number. There is no ticket to create or link.

Before creating a branch, find the largest counter already used in reachable
commit subjects and local/remote branch names, then add one. Start at `001` if
none exists. Keep leading zeroes. Do not increment for every commit in the same
work item. If the branch/commit history has no reliable latest number, inspect
GitHub PR history or ask user rather than reusing a number.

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
- Check current branches before choosing a name; never reuse an existing branch
  name for unrelated work.

## Commit messages

- Format: `<counter>: <Sentence case summary>`
- Example: `002: Handle missing wallpaper files gracefully`
- Use the same counter as the branch and PR. Each commit for that work item uses
  that counter.
- Keep the summary concise, specific, in English, and without a trailing period.
  Avoid Conventional Commit prefixes (`feat:`, `fix(scope):`) and unrelated
  ticket references.
- Make separate commits for logical steps. Do not amend or rewrite existing
  commits unless user asks; apply review feedback as a new commit.
- Do not add `Signed-off-by`, `Co-authored-by`, or AI attribution trailers.

## Pull requests

- PR base is `main`; verify the repository's current default branch before
  creating a PR rather than assuming it has not changed.
- PR title matches the main commit subject:
  `<counter>: <Sentence case summary>`.
- Use a concise body with exactly these sections:

  ```markdown
  ## Purpose
  Why the change is needed.

  ## Approach
  What changed and any useful implementation or review context.
  ```

- Describe observable behavior and relevant areas/files; mention tests run or
  known gaps when helpful. Do not add Jira links, ticket sections, or boilerplate
  checklists.
- Read the full diff and verify the branch is based on the intended base before
  opening a PR. If a PR already exists, inspect its title/body and update them to
  match the branch's current scope.
- Report the PR URL and a short summary after creating one.

## Safe GitHub workflow

- Before a push or PR operation, check `git status`, current branch, upstream,
  remote URL, and the diff. Confirm the remote and the authenticated GitHub
  identity.
- Never force-push `main`. For an explicitly requested rewrite of a feature
  branch, use `--force-with-lease`, not bare `--force`, and check for remote
  commits first.
- If `main` moved and the feature branch needs updating, ask user whether to
  merge or rebase when the choice affects branch history. Do not rewrite shared
  work.
- Do not push or create a PR unless user asks. A request to edit files or make
  a commit is not by itself permission to publish it.
- Never claim a push or PR succeeded without checking the command result.

## Reading and responding to PR reviews

- Read the PR diff and relevant source before evaluating a comment.
- Check whether each comment is correct and in scope; do not blindly implement
  reviewer suggestions. Explain disagreement or partial agreement with evidence.
- Make accepted feedback as a new commit, not an amend, unless user asks for a
  history rewrite. Ask before pushing the follow-up.
- When reviewing a PR, prioritize correctness, regressions, privacy/security,
  and missing tests. Report actionable findings first, with file and line
  references; say explicitly when no material issues were found.
