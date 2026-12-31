# Workspace Setup

Agent-facing guide for first-run setup. Do not execute until the user confirms
setup. It configures this workspace only; it does not install external skills,
run background sync, or access live devices.

## 1. Confirm the profile

Check for `user-profile.md` at the workspace root.

- If it exists, read and preserve it. If it has no `AI tools` line, ask the
  question below and add only that line.
- If it is missing, ask the user for their profession or role and infer a
  presentation style from it. If they say engineer, follow up with: "Which
  platform? (Android, iOS, Web, Backend, or other?)" and record the platform
  in the role, so explanations can be anchored in it. Then ask which AI coding
  tools they use with this workspace, for example OpenCode, Claude Code,
  Cursor, Kiro, GitHub Copilot, or Codex. Create the profile only after they
  answer, using:

  ```md
  # User Profile

  - **Role:** <role>
  - **Presentation style:** <how results should be presented>
  - **AI tools:** <tools the user named, comma-separated>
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

## 2. Point each AI tool at AGENTS.md

For each AI tool in the profile, check whether it reads `AGENTS.md` at the
workspace root on its own; most current tools do, and `CLAUDE.md` already
covers Claude Code. If a tool does not, ask before creating a minimal pointer
file in that tool's standard instructions location that tells it to read
`AGENTS.md` as the single source of truth. Never copy `AGENTS.md` content into
the pointer. If the pointer's location is not ignored by Git, mention that the
user may want to commit it for the team.

## 3. Verify workspace entry points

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

## 4. Initialize changelog and release state

Use the `workspace_changelog` skill to initialize the local changelog pointer.
If `.workspace-release-state` is missing, use `workspace_release_sync` to
initialize its baseline pointer from the local `.workspace/RELEASELOG.md` and
stop there.

## 5. Reconcile workspace skills

Follow the skill list and link checks in `.workspace/WorkspaceSync.md`. The
canonical files are versioned in the `.workspace/Skills/` packages, and
`.agents/skills/` contains symlinks for discovery. If a link is missing or
points somewhere unexpected, report it and ask before creating or replacing
it. A tool-specific folder such as `./.claude/skills/` may exist as a mirror
created by that tool; treat it as derived state, never the source of truth.

## 6. Set up local project clones

Create the ignored `Projects/` folder if it does not exist. It holds the local
project clones; it is not itself a Git repository. Reference checkouts live
under `Documentation/` and are ignored individually in `.gitignore`. Use the
expected project list and guarded clone procedure in
`.workspace/WorkspaceSync.md`. Announce missing projects and ask before
cloning unless the user explicitly requested setup and project cloning as part
of the same request.

Never clone a project over an existing directory. If the path exists but is not
the expected repository, or has local changes, report it and stop for that
project.

## 7. Verify and report

Verify the workspace root, profile, AI tool pointers, changelog pointer, each
canonical skill and its discoverable symlink, and each project that was cloned
or already present. Report what is ready, skipped, or needs a follow-up. Do
not run project scripts as part of workspace setup.

Setup already covers what a sync does, so after the report write
`last_synced=<current UTC ISO 8601 timestamp>` to `.workspace-state`, keeping
its `changelog_pointer` line. Do not run workspace sync again in the same
session.
