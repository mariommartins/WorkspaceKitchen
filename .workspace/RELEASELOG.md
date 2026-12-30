# Workspace Release Log

This file records template changes for existing baked workspaces. For when and
how to add or process entries, use the `workspace_release_sync` skill.

## Entries

### `rel-007` — 2026-12-30 — note

- **Type:** note
- **Paths:** `.workspace/Skills/`
- **Summary:** If the workspace keeps its own skills directly at
  `.workspace/Skills/<name>/` (outside `core/`), move each one to
  `.workspace/Skills/custom/<name>/` and repoint its `.agents/skills/<name>`
  symlink to `../../.workspace/Skills/custom/<name>`. Template releases only
  ever replace `core/`, so workspace-owned skills belong in `custom/`.

### `rel-006` — 2026-12-30 — edit

- **Type:** edit
- **Paths:** `README.md`
- **Summary:** The README now points at the `core/` and `custom/` skill
  packages.
- **Change:** update every `.workspace/Skills/<name>` link to
  `.workspace/Skills/core/<name>`, and adjust the prose that describes
  `.workspace/Skills/` to say that `core/` holds template-provided skills and
  `custom/` holds workspace-added skills. Keep the workspace's own name and
  other local content unchanged.

### `rel-005` — 2026-12-30 — edit

- **Type:** edit
- **Paths:** `AGENTS.md`
- **Summary:** Skill storage references now name the `core/` and `custom/`
  packages.
- **Change:** where the file says workspace skills are stored in
  `.workspace/Skills/`, say they live in `.workspace/Skills/core/` (provided by
  the template) and `.workspace/Skills/custom/` (added by the workspace).
  Keep all local routing and rules unchanged.

### `rel-004` — 2026-12-30 — edit

- **Type:** edit
- **Paths:** `.workspace/WorkspaceSync.md`
- **Summary:** The skill reconciliation step now checks core skills under
  `core/` and leaves `custom/` to the workspace.
- **Change:** in the skill reconciliation section, change the canonical skill
  source from `.workspace/Skills/` to `.workspace/Skills/core/`, change the
  expected `.agents/skills/<name>` link target to
  `../../.workspace/Skills/core/<name>`, and note that custom skills link to
  `../../.workspace/Skills/custom/<name>` and are reconciled only when the
  workspace asks. Leave the expected checkout list and other local content
  unchanged.

### `rel-003` — 2026-12-30 — replace

- **Type:** replace
- **Paths:**
  - `.workspace/Skills/core/workspace_opencode_pairing/`
  - `.workspace/Skills/core/workspace_skill_creation/`
- **Summary:** These skills now reference the `core/` and `custom/` packages:
  skill creation puts new workspace skills in `custom/` and template skills in
  `core/`.

### `rel-002` — 2026-12-30 — add

- **Type:** add
- **Paths:** `.workspace/Skills/custom/README.md`
- **Summary:** New `custom/` package for skills the workspace adds for itself.
  Template releases never touch it.

### `rel-001` — 2026-12-30 — rename

- **Type:** rename
- **Paths:**
  - `.workspace/Skills/workspace_changelog/`
  - `.workspace/Skills/workspace_documentation_setup/`
  - `.workspace/Skills/workspace_git_conventions/`
  - `.workspace/Skills/workspace_local_llm/`
  - `.workspace/Skills/workspace_map_creation/`
  - `.workspace/Skills/workspace_memory_creation/`
  - `.workspace/Skills/workspace_opencode_pairing/`
  - `.workspace/Skills/workspace_persona_creation/`
  - `.workspace/Skills/workspace_project_setup/`
  - `.workspace/Skills/workspace_release_sync/`
  - `.workspace/Skills/workspace_skill_creation/`
  - `.workspace/Skills/workspace_skill_troubleshooting/`
  - `.workspace/Skills/workspace_terminal_command_guidance/`
- **Summary:** Template skills move into the new `core/` package so
  workspace-owned skills can live separately in `custom/`.
- **Change:** move each listed directory from `.workspace/Skills/<name>/` to
  `.workspace/Skills/core/<name>/`, then repoint the matching
  `.agents/skills/<name>` symlink to `../../.workspace/Skills/core/<name>`.
