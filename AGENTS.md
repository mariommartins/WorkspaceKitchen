# WorkspaceKitchen

This is the WorkspaceKitchen repository root entry point. WorkspaceKitchen is a
reusable workspace skeleton: users bake their own workspaces from it, and
maintainers improve the template itself.

At the start of every session in this repository, before anything else, ask the
user which mode they want:

- **Bake a workspace:** follow [Bake a workspace](#bake-a-workspace).
- **Maintain WorkspaceKitchen:** follow
  [Maintain WorkspaceKitchen](#maintain-workspacekitchen).

Do not start either flow until the user picks one.

## Maintain WorkspaceKitchen

Follow `workspace_git_conventions` for any Git operation.

The files outside this `AGENTS.md` and the WorkspaceKitchen section of
`README.md` are the template that baked workspaces receive. Keep them generic:
no personal details, user profile, memories, or project checkouts.

- Use the existing workspace skills to change the template:
  `workspace_skill_creation` for skills, `workspace_map_creation` for maps,
  `workspace_project_setup` for project setup guidance, and
  `workspace_documentation_setup` for source guides.
- When a change should reach existing baked workspaces, add a `rel-NNN` entry
  to `.workspace/RELEASELOG.md` in the same change, following
  `workspace_release_sync`. Changes that only matter for new bakes need no
  entry.
- Keep the bake flow below in sync with the template: when a change adds,
  removes, or renames an entry point or skill, update the steps that refer to
  it.
- Do not mention `WorkspaceKitchen` in skills or `.workspace/` guides. Write
  "the workspace" instead, so baking never has to edit them. The only exception
  is the template repository URL in `workspace_release_sync`.

Do not bake this checkout while maintaining it.

## Bake a workspace

This flow turns a checkout of WorkspaceKitchen into a user's own baked
workspace. Follow the steps in order, asking the user for the details each step
requires. It configures this workspace only; it does not install external
skills, create remote repositories, run background sync, or access live
devices.

The flow applies whether the workspace stays WorkspaceKitchen, is a fork of an
existing repository, or is an independent copy with its own repository.

### 1. Confirm the workspace identity

Ask user for the workspace name first. After they answer, ask for the workspace
purpose, or what it is for.

Record only details the user confirms; do not invent a name or purpose. Apply
the confirmed name only in these places:

- In `README.md`, remove the WorkspaceKitchen template section above the
  separator, replace the `<Workspace Name>` placeholders with the confirmed
  name, and replace the blockquote placeholder with a short description of the
  confirmed purpose.
- In `BAKED_AGENTS.md`, replace `WorkspaceKitchen` in the heading and in the
  first sentence with the confirmed name.

Do not edit skills or `.workspace/` guides for the name. They are written
without it, and release sync replaces them with template copies. Do not rename
the workspace root directory yet; step 9 renames it after setup.

### 2. Confirm Git conventions

Explain briefly that the `workspace_git_conventions` skill holds the starting
Git conventions provided with WorkspaceKitchen: branch naming, commit and PR
formatting with a shared three-digit work-item counter, and safe GitHub workflow
rules.

Ask the user whether to keep these conventions or set their own. If they want
their own, ask for their rules and update the
`.workspace/Skills/core/workspace_git_conventions/SKILL.md` skill to match them, or
remove the skill if they do not want one. When the skill is removed or renamed,
update every reference to it, including `.agents/skills/`, `BAKED_AGENTS.md`,
`README.md`, and `.workspace/WorkspaceSync.md`. Then move to the destination
remote.

### 3. Configure the destination Git remote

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

Offer to create `.github/CODEOWNERS` naming the maintainer's GitHub handle
(for example `* @<handle>`), so pull request reviews are requested from day
one. Create it only on confirmation.

### 4. Verify workspace entry points

Confirm these files exist:

- `AGENTS.md`
- `BAKED_AGENTS.md`
- `README.md`
- `CHANGELOG.md`
- `.workspace/RELEASELOG.md`
- `.workspace/SETUP.md`
- `.workspace/WorkspaceSync.md`
- `.workspace/Maps/ProjectMap/MAP.md`
- `.workspace/Maps/PersonaMap/MAP.md`
- `.workspace/Maps/MemoryMap/MAP.md`

If a tracked file is missing, report it rather than reconstructing or replacing
it silently.

### 5. Initialize changelog and release state

Use the `workspace_changelog` skill to initialize the local changelog pointer.
Use the `workspace_release_sync` skill to initialize `.workspace-release-state`
to the newest release entry in the local `.workspace/RELEASELOG.md`, or `none`
when there are no entries.

### 6. Reconcile workspace skills

Follow the skill list and link checks in `.workspace/WorkspaceSync.md`.
Skills are not installed from an upstream catalogue: the canonical files are
already versioned in `.workspace/Skills/core/`, and `.agents/skills/` contains
symlinks for discovery. If a link is missing or points somewhere unexpected,
report it and ask before creating or replacing it.

### 7. Set up local project clones

Create the ignored `Projects/` folder if it does not exist. It holds the local
project clones; it is not itself a Git repository.

Ask user which repositories should be part of this workspace. Collect the
canonical remote URL and intended checkout path under `Projects/` for each one,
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

### 8. Verify and report

Verify the workspace root, workspace identity (name and purpose), destination
remote and fork or independent setup, changelog and release pointers, each
canonical skill and its discoverable symlink, and each project that was cloned
or already present. Confirm `BAKED_AGENTS.md` and `.workspace/SETUP.md` are
present and ready to become the baked workspace's entry points. Confirm
`README.md` no longer contains the WorkspaceKitchen template section or
placeholders. Report what is ready, skipped, or needs a follow-up, including any
missing destination remote or missing repository. Do not run project scripts as
part of workspace setup.

### 9. Finalize the baked workspace

Complete these steps back-to-back without pausing. Perform steps 2 to 4 in one
uninterrupted shell command or tool call so no new agent turn starts between the
file replacement and the push.

1. Tell the user: "Now the workspace root directory will be renamed, please
   change to the renamed directory accordingly and start a new session."
2. Delete `AGENTS.md` and rename `BAKED_AGENTS.md` to `AGENTS.md`.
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
