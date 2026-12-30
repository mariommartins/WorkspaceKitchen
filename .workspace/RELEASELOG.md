# Workspace Release Log

This file records template changes for existing baked workspaces. For when and
how to add or process entries, use the `workspace_release_sync` skill.

## Entries

### `rel-004` — 2026-12-30 — replace

- **Type:** replace
- **Paths:** `.workspace/Skills/workspace_release_sync/SKILL.md`
- **Summary:** Sync reads only the top heading to check for updates and only
  the entries newer than the pointer, and clones the template only when behind.

### `rel-003` — 2026-12-29 — edit

- **Type:** edit
- **Paths:** `.workspace/WorkspaceSync.md`
- **Summary:** The sync guide no longer mentions the template name.
- **Change:** in the guide's own text, replace each `WorkspaceKitchen` with
  "the workspace". The heading becomes `## 1. Pull the workspace`, and "do not
  pull WorkspaceKitchen itself" becomes "do not pull the workspace repository
  itself". Leave the expected checkout list and other local content unchanged.

### `rel-002` — 2026-12-29 — replace

- **Type:** replace
- **Paths:**
  - `.workspace/Skills/workspace_changelog/`
  - `.workspace/Skills/workspace_documentation_setup/`
  - `.workspace/Skills/workspace_git_conventions/`
  - `.workspace/Skills/workspace_local_llm/`
  - `.workspace/Skills/workspace_persona_creation/`
  - `.workspace/Skills/workspace_project_setup/`
  - `.workspace/Skills/workspace_skill_creation/`
- **Summary:** Skills no longer mention the template name, so baking never
  edits them.

### `rel-001` — 2026-12-29 — update

- **Type:** update
- **Paths:** `.workspace/Skills/workspace_release_sync/SKILL.md`
- **Expected state:** the local file does not mention the `replace` entry type.
- **Change:** replace the local file with
  `https://raw.githubusercontent.com/mariommartins/WorkspaceKitchen/main/.workspace/Skills/workspace_release_sync/SKILL.md`.
  If the local file has its own changes, show them and ask before overwriting.
  Then reread the skill before processing the next entry, because later
  entries use its new format.
- **Why:** Release entries now point to template files to copy instead of
  describing each edit, which keeps this log short.
- **On conflict:** skip the entry and inform the user
