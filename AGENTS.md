# WorkspaceKitchen Setup

This is the WorkspaceKitchen repository entry point and an agent-facing guide
for creating a user's own baked workspace from this skeleton. Do not execute it
until user confirms setup. It configures this workspace only; it does not
install external skills, create remote repositories, run background sync, or
access live devices.

The flow applies whether the workspace stays WorkspaceKitchen, is a fork of an
existing repository, or is an independent copy with its own repository.

The section below is the baked workspace's `AGENTS.md`. When the workspace is
baked, remove this WorkspaceKitchen section and the separator below, leaving the
baked section in place.

## 1. Confirm the workspace identity

Ask user for:

- the workspace name;
- the workspace purpose, or what it is for.

Record only details the user confirms; do not invent a name or purpose. Use the
confirmed name to replace references to `WorkspaceKitchen` in workspace-owned
files, except the WorkspaceKitchen section above the separator in `AGENTS.md`.
In `README.md`, remove the WorkspaceKitchen template section above the
separator, replace the `<Workspace Name>` placeholder with the confirmed name,
and replace the blockquote placeholder with a short description of the
confirmed purpose. Update the baked section of `AGENTS.md` below its separator
with the confirmed name. Do not rename the workspace root directory yet; step 9
renames it after setup.

## 2. Confirm Git conventions

Explain briefly that the `workspace_git_conventions` skill holds the starting
Git conventions provided with WorkspaceKitchen: branch naming, commit and PR
formatting with a shared three-digit work-item counter, and safe GitHub workflow
rules.

Ask the user whether to keep these conventions or set their own. If they want
their own, ask for their rules and update the
`.workspace/Skills/workspace_git_conventions/SKILL.md` skill to match them, or
remove the skill if they do not want one. When the skill is removed or renamed,
update every reference to it, including `.agents/skills/`, the baked section of
`AGENTS.md`, `README.md`, and `.workspace/WorkspaceSync.md`. Then move to the
destination remote.

## 3. Configure the destination Git remote

Ask the user whether they forked WorkspaceKitchen and want to keep its remote
Git URL, or want to provide a new URL for the destination Git remote. If it is a
fork, also confirm whether an `upstream` remote should be configured and which
source URL it should use.

Inspect the current Git state first with `git status --short --branch`,
`git remote -v`, and the current branch. Configure or confirm only what the user
requested: add `origin` when it is missing, verify an existing `origin` matches
the destination instead of overwriting it, and add or keep an `upstream` remote
only when the user asks. Never overwrite an existing remote that points
somewhere else without explicit confirmation.

If the destination repository or URL is not ready yet, leave remotes unchanged
and report it as a follow-up instead of inventing a link. Do not create a remote
repository, commit, push, or rewrite branch history during setup unless the user
explicitly asks, except for the final push in step 9. If
`workspace_git_conventions` remains after step 2, follow it for any Git
operation.

## 4. Verify workspace entry points

Confirm these files exist:

- `AGENTS.md`
- `README.md`
- `CHANGELOG.md`
- `.workspace/SETUP.md`
- `.workspace/WorkspaceSync.md`
- `.workspace/Maps/ProjectMap/MAP.md`
- `.workspace/Maps/PersonaMap/MAP.md`
- `.workspace/Maps/MemoryMap/MAP.md`

Confirm `AGENTS.md` contains the WorkspaceKitchen section and the baked section
below its separator. If a tracked file is missing, report it rather than
reconstructing or replacing it silently.

## 5. Initialize changelog state

Use the `workspace_changelog` skill to initialize the local changelog
pointer.

## 6. Reconcile workspace skills

Follow the skill list and link checks in `.workspace/WorkspaceSync.md`.
Skills are not installed from an upstream catalogue: the canonical files are
already versioned in `.workspace/Skills/`, and `.agents/skills/` contains
symlinks for discovery. If a link is missing or points somewhere unexpected,
report it and ask before creating or replacing it.

## 7. Set up local project clones

Create the ignored `projects/` folder if it does not exist. It holds the local
project clones; it is not itself a Git repository.

Ask user which repositories should be part of this workspace. Collect the
canonical remote URL and intended checkout path under `projects/` for each one,
plus a short topic description when useful. The workspace repository configured
in step 3 is separate from these project checkouts; do not add it to the expected
checkout list. If the user names no repositories, record that there are none yet
and continue.

For each repository, follow `workspace_project_setup` and the expected project
list and guarded clone procedure in `.workspace/WorkspaceSync.md`. Announce
missing projects and ask before cloning unless user explicitly requested setup
and project cloning as part of the same request.

Never clone a project over an existing directory. If the path exists but is not
the expected repository, or has local changes, report it and stop for that
project. Do not make changes inside a project checkout unless the user asks.

## 8. Verify and report

Verify the workspace root, workspace identity (name and purpose), destination
remote and fork or independent setup, changelog pointer, each canonical skill
and its discoverable symlink, and each project that was cloned or already
present. Confirm the baked section of `AGENTS.md` and `.workspace/SETUP.md` are
present and ready to become the baked workspace's entry points. Confirm
`README.md` no longer contains the WorkspaceKitchen template section or
placeholders. Report what is ready, skipped, or needs a follow-up, including any
missing destination remote or missing repository. Do not run project scripts as
part of workspace setup.

## 9. Finalize the baked workspace

Complete these steps back-to-back without pausing:

1. Tell the user: "Now the workspace root directory will be renamed, please
   change to the renamed directory accordingly and start a new session."
2. Delete the WorkspaceKitchen section from `AGENTS.md`, including the
   separator above the baked section.
3. If the destination remote is set, use `workspace_git_conventions` if
   present, then commit and try pushing the changes to the workspace remote's
   `main` branch. If `main` is protected, push a new branch and open a pull
   request instead and tell the user. If the push fails for another reason,
   report it. Never force-push without user consent.
4. Rename the workspace root directory to the confirmed workspace name. If a
   directory already exists at that path, report it and stop instead of
   overwriting it.

Do not delete or rename any other file. Do not continue in this session after
renaming the root directory; the user starts a new session there, where the new
`AGENTS.md` triggers first-run setup because `user-profile.md` is missing.

---

# WorkspaceKitchen

This is the WorkspaceKitchen repository. The Git workflow for this repository is documented in `.agents/skills/workspace_git_conventions/SKILL.md`.

Workspace skills are stored canonically in `.workspace/Skills/` and exposed to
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

- `.workspace/Skills/` — canonical workspace skill content; `.agents/skills/`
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
