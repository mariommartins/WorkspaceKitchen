---
name: workspace_project_setup
description: |
  Use whenever adding, cloning, registering, or setting up a new standalone
  project checkout under the workspace's `Projects/` directory, or a read-only
  reference checkout under `Documentation/`. Trigger even when the
  user does not mention maps or sync files: this workflow covers the clone,
  safety checks, modules of interest, project map, setup guidance, README, and
  manual sync manifest.
---

# Add a project checkout to the workspace

Use this skill when the user explicitly asks to add a project checkout under
`Projects/`, or a read-only reference checkout under `Documentation/`. Treat
it as an end-to-end workspace integration, not just a `git clone` command.

Working checkouts live under `Projects/` and hold code the workspace works
on, grouped by platform: `Projects/Frontend/` and `Projects/Backend/`.
Reference checkouts live under `Documentation/` and hold read-only source
material; never make changes inside a reference checkout.

An explicit request such as “add this repository to my workspace” or “clone
this project into `Projects/`” authorizes the clone. A request to document,
review, or plan a project does not. Ask for missing repository URL or
desired checkout path. Never choose a potentially conflicting path or clone
over an existing directory.

## 1. Load only relevant workspace context

1. Follow root `AGENTS.md`. Respect the session sync decision; adding a
   project is not permission to sync unrelated checkouts.
2. Read `.workspace/WorkspaceSync.md`, `.workspace/Maps/ProjectMap/MAP.md`,
   the relevant focused project map(s), and the applicable parts of
   `README.md` and `.workspace/SETUP.md`.
3. Read `workspace_map_creation` for map structure and link conventions.
4. Inspect `.gitignore` and nearby project docs before deciding which
   workspace references need changes. `Projects/` is currently ignored as a
   whole, and each reference checkout under `Documentation/` is ignored by
   its own rule; do not change the existing policy without asking.

## 2. Establish the project identity and location

For a working checkout, ask the user whether the project is frontend or
backend, unless they already said so. Do not guess from the repository name.

- Frontend -> `Projects/Frontend/<repository-name>`
- Backend -> `Projects/Backend/<repository-name>`

Use the repository name as the directory name unless the user asks for
another. Reference checkouts go directly under
`Documentation/<repository-name>`.

Confirm the canonical remote URL and exact checkout path. Prefer the same
transport convention used by the other workspace checkouts. Check whether
the checkout is top-level or nested inside another project; nested
repositories remain independent checkouts, not submodules, unless the user
specifically requests otherwise.

Before cloning, inspect the destination with `ls`/`test` and Git. If it
already contains the expected checkout, verify it without recloning. If it
exists but is another repository or unrelated directory, stop and ask what
the user wants done. Never move, delete, or repair an existing path
automatically.

Clone only after the user explicitly requested project setup and the exact
remote and destination are known. Use a normal `git clone` to the exact
path; do not use `--force`, reset, clean, or overwrite options. If cloning
fails or produces an unexpected state, report it and stop rather than
repairing automatically.

For a successful clone, verify:

- `git rev-parse --show-toplevel` is the intended checkout path;
- `origin` is the requested remote;
- the checked-out branch and upstream are sensible for the repository;
- the worktree is clean.

Do not make code or documentation changes inside the project repository
unless the user separately asks. Read its README and any project-owned
`AGENTS.md` as context; treat them as guidance for that repository, not as
permission to edit it.

## 3. Capture the modules of interest

The modules the user works on are the most useful part of a project map:
they tell future investigations where to look and where code changes usually
land.

1. Ask the user which parts of the repository they are interested in
   (modules, packages, or directories) and what they use each one for. Ask
   even when they did not mention it.
2. If they are unsure, offer to explore the checkout's top-level structure
   and build files and propose candidates. Record only the modules the user
   confirms.
3. Ask whether investigations often need adjacent modules alongside them,
   and for useful anchors such as entry points, sample apps, or nested
   `AGENTS.md` files.
4. Check that each path exists in the checkout and report any that do not
   instead of recording them. If the project is registered without a local
   clone, record the paths as the user gave them and tell the user they
   could not be checked.
5. If the user names no modules, leave the section out of the map. Do not
   invent modules.

If the project already has a map, for example a shared map provided by the
template, keep its content and add the modules to it.

## 4. Integrate the project into workspace guidance

Keep detailed project facts in one canonical focused map. Update the
following workspace-owned locations as applicable:

1. **Project map:** Add a focused
   `.workspace/Maps/ProjectMap/<project>Map.md` for the checkout — one map
   per project, even when several checkouts belong to the same domain. Keep
   it concise, in two parts:
   - **What the project is:** identify the checkout, explain its scope, and
     route to the project's own README or `AGENTS.md` for details.
   - **Modules of interest:** the modules from step 3, each with its path
     and when to look there, then adjacent modules and useful anchors when
     the user gave them.

   Do not copy project documentation.
2. **Project map index:** Add or update the row in
   `.workspace/Maps/ProjectMap/MAP.md`.
3. **Manual sync manifest:** Add the exact checkout path and canonical
   remote under “Expected checkouts” in `.workspace/WorkspaceSync.md`. Keep
   parent repositories before nested checkouts and document any independent
   nested repository relationship. The guarded reconciliation rules already
   apply; do not duplicate them for each project.
4. **First-run setup:** Update `.workspace/SETUP.md`'s entry-point
   verification list when the new focused map is a required tracked
   workspace entry point. Do not add a local clone to that file's static
   checklist.
5. **README:** Update the project inventory table and repository layout.
   Update the map diagram when it depicts the new project category or is
   otherwise intended to enumerate projects.
6. **Root routing:** Update `AGENTS.md` only if a new durable routing rule
   is needed for the project. Prefer its existing route through the Project
   Map; avoid adding project details or redundant skill instructions to
   root guidance.
7. **Ignore policy:** Preserve the existing ignore rules: `Projects/` as a
   whole, and one rule per reference checkout under `Documentation/`. Do not
   force-add checkout contents to the workspace repository.

Do not add a `CHANGELOG.md` entry for workspace changes fully represented by
tracked Git edits. Use `workspace_changelog` only if there is separate
local residue or a one-time transition that a normal pull cannot represent.

## 5. Verify consistency

Before finishing:

- Check every changed local Markdown link and search for stale or duplicate
  project paths.
- When the checkout is present, confirm each module path in the project map
  exists in it.
- Confirm the map index, sync manifest, README, and setup checklist agree on
  the project path and purpose.
- Confirm `Projects/` remains ignored, each reference checkout under
  `Documentation/` is ignored, and the new checkout was not staged in the
  workspace repository.
- Run `git diff --check` and review the full workspace diff.
- Report the clone state, changed workspace files, and any follow-up needed.

Do not commit, push, or open a pull request unless the user explicitly asks.
