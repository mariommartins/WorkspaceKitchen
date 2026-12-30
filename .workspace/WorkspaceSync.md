# Workspace Sync

This file is the source of truth for explicit, manual sync. The workspace has
no session-start sync, time gate, timer, or background job. Run these steps
only when user asks to sync the workspace or a named project.

## 1. Pull the workspace

For an explicit request to sync the workspace, inspect the workspace repository
with `git status --short --branch`.

- If it is dirty, detached, has no upstream, or has diverged, report the state
  and skip the pull. Never stash, reset, or overwrite local changes.
- If it is clean, on a branch with an upstream, run `git pull --ff-only`.
- If the pull changed tracked files, reread `AGENTS.md`,
  `.workspace/WorkspaceSync.md`, and `CHANGELOG.md` before continuing.

If user asked to sync only a specific project, do not pull the workspace
repository itself.

## 2. Process changelog entries

Use the `workspace_changelog` skill for deciding whether and how to add
entries, and for processing `CHANGELOG.md` and `.workspace-state` during sync.

## 3. Process release log entries

Use the `workspace_release_sync` skill to check the release log source for
entries newer than `.workspace-release-state` and offer confirmed template
updates during explicit sync.

## 4. Reconcile project repositories

Expected checkouts:

_No expected project checkouts yet._

For each expected project in the requested scope:

- If its path is missing, announce the clone and ask before creating it unless
  user explicitly requested setup/sync including missing-project clones. Clone
  to the expected path.
- If present and a valid clean checkout on a branch with an upstream, run
  `git pull --ff-only`.
- If dirty, detached, not the expected repository, has no upstream, diverged,
  or a clone/pull fails, report and skip it. Never repair it automatically.
- Never clone into, move over, or delete an existing path.

Before any pull, verify `git rev-parse --show-toplevel`, the `origin` URL, the
current branch, upstream, and clean status. Keep each repository's Git operations
separate.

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
  explicit sync
- `workspace_project_setup` — add and register project checkouts under `projects/`
- `workspace_documentation_setup` — add and route source guides under `documentation/`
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
  unless user explicitly requested skill reconciliation.
- If the path exists as a regular directory or points somewhere unexpected,
  report it and skip it. Do not overwrite or delete it without confirmation.
- Leave extra user-created skills in `.agents/skills/` alone.

After confirming or creating a correct link, touch its path to notify OpenCode
that the linked skill may need re-indexing. Summarize which links were already
correct, created, declined, or skipped.

## 6. Report

Summarize outcomes briefly:

- which repositories were cloned, pulled, or skipped and why
- which skill links were correct, created, declined, or skipped
- changelog and release log processing outcomes
- any follow-up needed, such as a missing remote or local changes

Do not write a sync timestamp. Do not send telemetry or run background work.
