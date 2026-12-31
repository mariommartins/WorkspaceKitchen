# Workspace Setup

This is an agent-facing guide for first-run setup. Do not execute it until
user confirms setup. It configures this workspace only; it does not install
external skills, run background sync, or access live devices.

## 1. Confirm the profile

Check for `user-profile.md` at the workspace root.

- If it exists, read it and preserve it.
- If it is missing, ask user for their profession or role and infer an
  appropriate presentation style from it. Create it only after they answer,
  using:

  ```md
  # User Profile

  - **Role:** <role>
  - **Presentation style:** <how results should be presented>
  ```

Examples of the presentation style bullet:

- Product Manager / Product Owner / non-technical -> `Present results in clear, low-jargon language, focusing on customer impact, business impact, conclusions, and recommended actions.`
- Product Analyst / semi-technical stakeholder -> `Present results in clear language with moderate technical detail, explaining system behaviour, impact, and trade-offs without assuming deep engineering knowledge.`
- QA Engineer -> `Present results with technical detail focused on test coverage, failure paths, and reproduction steps, including system behaviour and observable symptoms.`
- Engineer (any platform) -> `Explain the mechanics and reasoning: what the code does, why it behaves that way, and what the implications are. When work touches code outside the user's platform, anchor explanations in their own platform rather than just quoting unfamiliar code.`
- Designer / Tech Manager -> `Present results clearly, balancing technical context with user experience or team-level impact as appropriate.`

If the role does not match an example, infer a concise presentation style from
it.

Do not overwrite a profile that already exists.

## 2. Verify workspace entry points

Confirm these files exist:

- `AGENTS.md`
- `README.md`
- `CHANGELOG.md`
- `.workspace/RELEASELOG.md`
- `.workspace/WorkspaceSync.md`
- `.workspace/Maps/ProjectMap/MAP.md`
- `.workspace/Maps/PersonaMap/MAP.md`
- `.workspace/Maps/MemoryMap/MAP.md`

If a tracked file is missing, report it rather than reconstructing or replacing
it silently.

## 3. Initialize changelog and release state

Use the `workspace_changelog` skill to initialize the local changelog pointer.
If `.workspace-release-state` is missing, use `workspace_release_sync` to
initialize its baseline pointer from the local `.workspace/RELEASELOG.md` and
stop there.

## 4. Reconcile workspace skills

Follow the skill list and link checks in `.workspace/WorkspaceSync.md`.
Skills are not installed from an upstream catalogue: the canonical files are
already versioned in `.workspace/Skills/core/`, and `.agents/skills/` contains
symlinks for discovery. If a link is missing or points somewhere unexpected,
report it and ask before creating or replacing it.

## 5. Set up local project clones

Create the ignored `Projects/` folder if it does not exist. It holds the local
project clones; it is not itself a Git repository. Use the expected project
list and guarded clone procedure in `.workspace/WorkspaceSync.md`. Announce
missing projects and ask before cloning unless user explicitly requested setup
and project cloning as part of the same request.

Never clone a project over an existing directory. If the path exists but is not
the expected repository, or has local changes, report it and stop for that
project.

## 6. Verify and report

Verify the workspace root, profile, changelog pointer, each canonical skill and
its discoverable symlink, and each project that was cloned or already present.
Report what is ready, skipped, or needs a follow-up. Do not run project scripts
as part of workspace setup.
