# WorkspaceKitchen

This is the WorkspaceKitchen repository. Follow
`.agents/skills/workspace_git_conventions/SKILL.md` for any Git operation.

Workspace skills live in `.workspace/Skills/core/` (template-provided) and
`.workspace/Skills/custom/` (workspace-added), linked for discovery under
`.agents/skills/`. Reconcile them only through `.workspace/WorkspaceSync.md`.

## Workspace rules

- The workspace root is itself a Git repository; the checkouts under
  `Projects/` and `Documentation/` are independent clones. Treat each of those
  as the source repository you work in for code changes.
- When hands-on setup would help, briefly explain it and offer to do it for
  the user.
- Do not assume an issue has a single-project fix. Mention cross-project
  dependencies when relevant.

## Personas

- If the user calls you `potato` or `honey`, read
  `.workspace/Maps/PersonaMap/MAP.md`, then read and follow only the matching
  persona file.

## First-run setup

Before anything else, check whether `user-profile.md` exists at the workspace
root. If it is missing, tell the user this workspace has not been set up and
ask whether they want setup now. On confirmation, follow `.workspace/SETUP.md`.
Setup and project cloning are never automatic.

If `user-profile.md` is present, skip first-run setup and read it, following
its instructions.

## Workspace sync gate

At session start, run workspace sync once, without asking, if any of these is
true:

- `.workspace-state` is missing or has no `last_synced` line
- more than 12 hours have passed since `last_synced`

Also sync whenever the user asks. To sync, follow
`.workspace/WorkspaceSync.md`, the source of truth for clone URLs,
fast-forward rules, skill links, and the `last_synced` timestamp. Otherwise go
straight to the user's request.

Route each request to the relevant area, then read its map and, where
applicable, project-specific `AGENTS.md` before working.

## Single source and context loading

Keep each piece of detailed information in one canonical file; route to that
source instead of copying its facts. The README is the human-readable
overview: it may summarize but must link to the canonical source, never become
a second source of truth. When updating detailed information, edit the
canonical source and adjust pointers elsewhere only if its location changes.

Load context progressively: follow the root route, open the relevant map or
skill, then open only the project guidance and source material needed for the
request. Do not load unrelated maps or duplicate context into summary files.

## Shared Context Maintenance

- This root `AGENTS.md` is the only `AGENTS.md` in this workspace that may be
  updated automatically for workspace maintenance.
- Never modify project-owned nested `AGENTS.md` files unless the user
  explicitly asks.
- If user-requested work proves a workspace-level fact stale, update the
  affected root or `.workspace/` file before finishing.
- For renames or removals of projects or workspace skills, update both the
  source-of-truth document and `CHANGELOG.md` so other users' agents can
  migrate their local state on their next sync.
- Mention shared-context updates in the final response whenever you change
  them.

## Routing

Use these to route the request, then read `.workspace/Maps/ProjectMap/MAP.md`
for the area index and focused maps.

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

- If a skill procedure, setup, command, tool, version, address, or link fails
  or appears outdated, stop and tell the user what failed. Offer to
  investigate and help fix it with `workspace_skill_troubleshooting` before
  changing the environment or skill.
- On a `401`, `403`, or suspiciously empty result from a service, stop instead
  of working around it. Tell the user which access is missing and point them
  to their organization's usual access-request channel.
  `workspace_skill_troubleshooting` has the details.
- Read project scripts before using them.
- Do not infer permission to repeat a command from a prior change log.
- Preserve existing user files and project-specific `AGENTS.md` guidance.
