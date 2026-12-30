# WorkspaceKitchen

This is the WorkspaceKitchen repository. The Git workflow for this repository is documented in `.agents/skills/workspace_git_conventions/SKILL.md`.

Workspace skills are stored canonically in `.workspace/Skills/core/` (provided
by the template) and `.workspace/Skills/custom/` (added by the workspace), and
exposed to
compatible agent tools by symlinks under `.agents/skills/`. Reconcile them only
through the explicit manual flow in `.workspace/WorkspaceSync.md`.

## Personas

- If the user calls you `potato` or `honey`, read `.workspace/Maps/PersonaMap/MAP.md`, then read and follow only the matching persona file.

## First-run setup

Before anything else, check whether `user-profile.md` exists at the workspace
root. If it is missing, tell user this workspace has not been set up and ask
whether the user wants setup now. On confirmation, follow `.workspace/SETUP.md`.
Setup and project cloning are never automatic.

If `user-profile.md` is present, skip first-run setup and read it, following the instructions in it.

## Manual sync gate

At the start of every session, ask user whether the user wants to sync the workspace
and its project checkouts. Do not start sync before the user agrees. If the user declines,
continue with the request without syncing. If the user agrees, follow
`.workspace/WorkspaceSync.md`; it is the source of truth for clone URLs,
fast-forward rules, and skill links. Never run sync on a timer or in the
background.

Keep this root file small. Route each request to the relevant area, then read
its map and, where applicable, project-specific `AGENTS.md` before working.

## Single source and context loading

Keep each piece of detailed information in one canonical file. Root guidance,
maps, and agent-facing instructions should route to that source rather than
copy its facts. The README is the human-readable overview and may summarize
information, but must link to the canonical source and must not become a second
source of truth. When updating detailed information, edit the canonical source
and only adjust pointers elsewhere if its location changes.

Load context progressively: follow the root route, open the relevant map or
canonical skill link, then open only the project guidance and source material
needed for the request. Do not load unrelated maps or duplicate context into
summary files.

## Shared Context Maintenance

- This root `AGENTS.md` is the only `AGENTS.md` in this workspace that may be updated automatically for workspace maintenance.
- Never modify project-owned nested `AGENTS.md` files from this workspace workflow unless the user explicitly asks.
- If user-requested work proves a workspace-level fact stale, update the affected root or `.workspace/` file before finishing.
- Mention shared-context updates in the final response whenever you change them.

## Routing

Use these to route the request, then read `.workspace/Maps/ProjectMap/MAP.md` for the area index and focused maps.

- Personal memory requests (existing memories are indexed in
  `.workspace/Maps/MemoryMap/MAP.md`, or requests to remember or recall
  information) ->
  `.workspace/Maps/MemoryMap/MAP.md`.
- If a request spans projects or memory domains, read only the guidance needed
  for that request.

## On-Demand Docs

- `.workspace/Skills/` — canonical workspace skill content, split into `core/`
  (template-provided) and `custom/` (workspace-added); `.agents/skills/`
  contains its discoverable links.
- `CHANGELOG.md` — storage for one-time local migration entries.

## Safety and privacy

- If a skill procedure, setup, command, tool, version, address, or link fails or
  appears outdated, stop and tell the user what failed. Offer to investigate and
  help fix it with `workspace_skill_troubleshooting` before changing the
  environment or skill.
- Read project scripts before using them.
- Do not infer permission to repeat a command from a prior change log.
- Preserve existing user files and project-specific `AGENTS.md` guidance.
