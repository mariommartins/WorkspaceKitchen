---
name: workspace_map_creation
description: |
  Use whenever the user asks to create, add, move, or standardize a workspace
  map or map family, or asks how new map files should be structured. Trigger
  even when the user describes the need without saying “map template.”
---

# Create workspace maps

Use the shared map architecture under `.workspace/Maps/`. A map family has
one entry-point `MAP.md` and, when useful, focused Markdown files beside it:

```text
.workspace/Maps/<Domain>Map/
├── MAP.md
└── <topic>.md
```

## Architecture

- Keep each map family in its own `<Domain>Map/` directory under
  `.workspace/Maps/`.
- Name the entry point `MAP.md`. It explains the map's purpose and when to
  use it, then links to the relevant focused files.
- Put detailed, domain-specific material in focused files and link to them
  relative to `MAP.md`.
- In the ProjectMap family, create one focused `<project>Map.md` per project
  or checkout. Do not combine several projects into a single focused map:
  each map must load on demand only when its own project is relevant.
- A ProjectMap `MAP.md` may carry an optional "Cross-project triggers"
  section mapping symptoms or request types to the projects to include (for
  example, "event X missing → include project Y"), so multi-project requests
  load the right maps on the first try.
- A focused project map may end with an optional "Common adjacent projects"
  section naming the checkouts whose work usually joins its own.
- Keep each fact in one canonical file. Other files should route to it
  rather than duplicate its details.
- Preserve useful differences between map families: a family may need
  recording rules or a name-to-file lookup in addition to its index.
- Add focused files only when they have useful content to load on demand.

## Workflow

1. Inspect the existing map families and nearby workspace guidance first.
   Extend an existing family when it already covers the user's need.
2. Define the new family's scope and create its directory and `MAP.md`.
3. Add focused files only as needed and link them from `MAP.md`.
4. Update affected references and the README's map layout. Update
   `.workspace/SETUP.md` when the new map's entry point should be checked
   during setup.
5. Verify every local Markdown link and search for stale paths after moves.
   Update `.gitignore` if a private, ignored subdirectory moves.
6. Do not add a generic pointer to this skill in `AGENTS.md`; its
   description provides discovery. Add persistent routing there only when
   the user requests it or the workspace's normal routing needs it.
7. A tracked move needs no changelog entry. Use `CHANGELOG.md` only for
   local residue or one-time transitions that tracked changes and normal
   reconciliation cannot handle.
