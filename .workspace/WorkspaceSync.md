# Workspace Sync

This file is the source of truth for workspace sync. The root `AGENTS.md`
sync gate decides when it runs.

`.workspace-state` is a local, gitignored `key=value` file:

```text
changelog_pointer=<last processed CHANGELOG.md entry ID, or "none">
last_synced=<UTC ISO 8601 timestamp of the last completed sync, e.g. 2026-12-31T09:00:00Z>
```

Each step that writes to it keeps the other line unchanged.

## 1. Pull the workspace

When syncing the workspace, inspect the workspace repository with
`git status --short --branch`.

- If it is dirty, detached, has no upstream, or has diverged, report the state
  and skip the pull. Never stash, reset, or overwrite local changes.
- If it is clean, on a branch with an upstream, run `git pull --ff-only
  --quiet`.
- If the pull changed tracked files, reread `AGENTS.md`,
  `.workspace/WorkspaceSync.md`, and `CHANGELOG.md` before continuing.

Run all fetches and pulls with `--quiet` and rely on exit codes, not echoed
output.

If the user asked to sync only a specific project, do not pull the workspace
repository itself.

## 2. Process changelog entries

Use the `workspace_changelog` skill for deciding whether and how to add
entries, and for processing `CHANGELOG.md` and `.workspace-state` during sync.

## 3. Process release log entries

Use the `workspace_release_sync` skill to check the release log source for
entries newer than `.workspace-release-state` and offer confirmed template
updates during sync.

## 4. Reconcile project repositories

Expected checkouts come in two types:

- **Working checkouts** under `Projects/` — code the workspace works on.
- **Reference checkouts** under `Documentation/` — read-only source material
  consulted during work. Never make changes inside a reference checkout; edits
  belong in that repository's own checkout outside the workspace.

Expected checkouts:

_No expected project checkouts yet._

For each expected project in the requested scope:

- If its path is missing, announce the clone and ask before creating it unless
  the user explicitly requested setup/sync including missing-project clones.
  Clone to the expected path.
- If present and a valid clean checkout on a branch with an upstream, run
  `git pull --ff-only --quiet`.
- If dirty, detached, not the expected repository, has no upstream, diverged,
  or a clone/pull fails, report and skip it. Never repair it automatically.
- Never clone into, move over, or delete an existing path.

Before any pull, verify `git rev-parse --show-toplevel`, the `origin` URL, the
current branch, upstream, and clean status. Keep each repository's Git
operations separate.

## 5. Reconcile workspace skills

Workspace skills live in two packages under `.workspace/Skills/`:

- `core/` — skills provided by the template, replaced by template releases.
- `custom/` — skills the workspace adds for itself; template releases never
  touch it. Its `README.md` explains the layout.

These are workspace skills already versioned here, not baseline skills to
install from another repository. Expected core skills:

- `workspace_git_conventions` — Git and GitHub workflow
- `workspace_local_llm` — local LLM inference through Ollama in OpenCode
- `workspace_opencode_pairing` — OpenCode mobile pairing guidance
- `workspace_terminal_command_guidance` — safe commands the user must
  run locally
- `workspace_map_creation` — create and maintain workspace map families
- `workspace_changelog` — when and how to add or process changelog entries
- `workspace_release_sync` — check and apply template release updates during
  sync
- `workspace_project_setup` — add and register project checkouts under `Projects/`
- `workspace_documentation_setup` — add and route source guides under `Documentation/`
- `workspace_persona_creation` — create and maintain named workspace personas
- `workspace_memory_creation` — create, update, and safely store memories
- `workspace_skill_troubleshooting` — report failures and investigate or
  fix stale skill procedures with user consent
- `workspace_skill_creation` — create, register, and verify workspace
  skills

For each expected core skill, confirm `.workspace/Skills/core/<name>/SKILL.md`
exists and that `.agents/skills/<name>` is a symlink to the canonical
directory. The expected relative link target from `.agents/skills/` is
`../../.workspace/Skills/core/<name>` for core skills and
`../../.workspace/Skills/custom/<name>` for custom skills.

- If the link is correct, leave it in place.
- If it is missing, announce the proposed link and ask before creating it
  unless the user explicitly requested skill reconciliation.
- If the path exists as a regular directory or points somewhere unexpected,
  report it and skip it. Do not overwrite or delete it without confirmation.
- Leave extra user-created skills in `.agents/skills/` alone.
- A tool-specific mirror at a path such as `./.claude/skills/<name>` is
  derived state created by that tool, not the source of truth. Reconcile only
  `./.agents/skills/<name>` and leave mirrors to the tool that created them.

After confirming or creating a correct link, touch its path to notify OpenCode
that the linked skill may need re-indexing. Summarize which links were already
correct, created, declined, or skipped.

## 6. Report

Summarize outcomes briefly:

- which repositories were cloned, pulled, or skipped and why
- which skill links were correct, created, declined, or skipped
- changelog and release log processing outcomes
- any follow-up needed, such as a missing remote or local changes

After the summary, write `last_synced=<current UTC ISO 8601 timestamp>` to
`.workspace-state`, keeping its `changelog_pointer` line. Write it only when
the workspace sync completed through this step, so a partial failure retries
at the next session instead of waiting 12 hours. A sync of a single named
project does not update `last_synced`.

Do not send telemetry or run background work.
