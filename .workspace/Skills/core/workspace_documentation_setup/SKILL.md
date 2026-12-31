---
name: workspace_documentation_setup
description: |
  Use whenever adding or organizing a new topic, source guide, or source-of-truth
  entry under the workspace's `Documentation/` directory. Trigger for requests to keep a
  local index of authoritative remote materials, including Google Drive,
  documents, websites, and external repositories, and integrate it into the
  workspace maps and overview.
---

# Add a documentation entry to the workspace

Use this skill when the user wants a new topic or source guide under
`Documentation/`. Treat it as a complete workspace-routing task: create a concise
local guide to authoritative material, then connect it to the relevant maps and
workspace overview.

Do not treat this as permission to clone a repository, copy an archive, or
retrieve restricted remote content. Read-only reference clones under
`Documentation/` are registered checkouts managed by
`.workspace/WorkspaceSync.md` and set up through `workspace_project_setup`;
this skill only writes guides. If the user wants a working code checkout under
`Projects/`, use `workspace_project_setup` instead. For memory recording,
use the Memory Map and its guidance.

## 1. Establish scope and source of truth

1. Follow root `AGENTS.md` and the user's profile. Read the relevant map and
   nearby documentation before editing; avoid loading unrelated project context.
2. Confirm the topic, the exact authoritative source URL(s), and what this
   local guide should help the agent find or do. Ask for missing links or
   ambiguous authority rather than inventing sources.
3. Keep the remote material in its existing source. Use user-provided links or
   authorized connected access. Do not claim a link was opened or verified
   unless it was. Never work around permissions or authentication.
4. Clarify privacy boundaries if the material may contain personal, recruiting,
   financial, or otherwise sensitive information. Keep only the minimum local
   context needed to route to it. Do not copy remote contents or secrets into
   the workspace unless the user specifically asks and the content is appropriate to
   store here.

## 2. Create the local guide

Use a descriptive, lowercase topic directory:

```text
Documentation/<topic>/source_of_truth.md
```

Keep the guide concise and include only what helps future work:

- a clear title and short purpose;
- the canonical source link, labelled with its identity and role;
- a nested source map when the remote package has useful folders or documents;
- instructions about which material is authoritative and how to interpret
  statuses, dates, or confidence, when relevant;
- privacy or handling limits for this topic;
- a pointer to a separate code repository only when it is relevant, making
  clear that it has its own project boundary.

Prefer stable URLs supplied by the user. Do not invent file IDs, reconstruct
missing links, or imply that local notes are the authoritative remote archive.
Record confirmed details separately from assumptions. When updating existing
documentation, edit its canonical guide instead of creating duplicate entries.

## 3. Integrate the guide into workspace routing

Choose the existing map family that best fits the topic; do not create a new map
family just to index one documentation topic.

1. Add or update a concise focused map, normally under
   `.workspace/Maps/ProjectMap/`, that points to
   `Documentation/<topic>/source_of_truth.md` and states when to read it.
2. Add the focused map to `.workspace/Maps/ProjectMap/MAP.md` when that is the
   appropriate index. If the topic belongs in another existing map family,
   route it there instead and keep the family index consistent.
3. Update root `AGENTS.md` only if a new durable routing rule is needed and the
   existing map route is insufficient. Keep domain details in the focused map.
4. Update `README.md` only where its human-facing inventory, privacy overview,
   or repository-layout example should include this entry. The generic
   `Documentation/` row already explains the folder; avoid duplicating the guide's
   detailed contents.
5. Update `.workspace/SETUP.md`'s tracked entry-point list if the new focused
   map is a required workspace entry point.
6. Do not add a remote source to the expected project-clone list in
   `.workspace/WorkspaceSync.md`; that list is for local Git checkouts —
   working checkouts under `Projects/` and read-only reference checkouts under
   `Documentation/` — and adding one is a `workspace_project_setup` task. The
   skill's own registration in the expected skill list is
   separate.
7. Check `.gitignore` before adding files. Documentation guides are workspace-owned
   content; do not force-add secrets or ignored private files.

Do not add a `CHANGELOG.md` entry for tracked files that a normal pull carries
to other workspaces. Use `workspace_changelog` only for separate local
residue or a one-time transition that tracked changes cannot represent.

## 4. Verify and report

Before finishing:

- Verify local Markdown links and search for stale or duplicate paths.
- Confirm the documentation guide, focused map, map index, and README agree.
- Check that the guide distinguishes authoritative sources from local notes and
  does not imply access or verification that did not happen.
- Run `git diff --check` and review the full workspace diff.
- Summarize the new path, maps and overview updated, remote sources linked, and
  any access or privacy follow-up.

Do not commit, push, or open a pull request unless the user explicitly asks.
