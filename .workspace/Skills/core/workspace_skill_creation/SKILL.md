---
name: workspace_skill_creation
description: |
  Use whenever the user asks to create, add, rename, or substantially revise a
  skill in this workspace, or asks how to make a workspace skill.
  Trigger even when they describe a reusable agent workflow without saying
  “skill.” Use the general skill-creator workflow for drafting and evaluation,
  and this skill for workspace-specific structure, registration, and verification.
---

# Create and maintain workspace skills

Use this skill for skills stored in the workspace's `.workspace/Skills/`
packages. The general `skill-creator` skill covers skill design and
evaluation; this skill adds the workspace-specific workflow so new skills
are discoverable, registered, and consistent with the repository.

## 1. Understand the need

1. Follow root `AGENTS.md` and the user's profile. Read this skill, relevant
   workspace guidance, and only the existing skills that are close to the
   requested topic.
2. Check whether an existing skill already owns the workflow. Prefer
   improving or extending one canonical skill over adding overlapping
   instructions.
3. Use the general `skill-creator` skill to clarify the skill's purpose,
   triggers, expected outcomes, edge cases, and evaluation approach. Reuse
   details the user has already given; ask only about consequential gaps.
4. Before drafting tests, show the user two or three realistic prompts that
   exercise the skill's intended boundaries. Incorporate their feedback. Use
   `skill-creator` for formal test-case formats and evaluation; do not
   invent a separate benchmark process here.

## 2. Draft the canonical skill

Create the skill in the right package:

- `.workspace/Skills/custom/<skill_name>/SKILL.md` in a baked workspace —
  `custom/` is workspace-owned and template releases never touch it.
- `.workspace/Skills/core/<skill_name>/SKILL.md` only when maintaining the
  template itself, so the skill ships to baked workspaces.

- Match the directory name and YAML `name` exactly. Use a unique lowercase
  identifier with underscores.
- For workflows specifically about maintaining the workspace, use the
  `workspace_` prefix. Do not rename unrelated skills solely to make their
  names uniform.
- Do not use the template's name in the skill; write "the workspace"
  instead, so baked workspaces never have to edit it.
- Put trigger conditions and use cases in the frontmatter `description`,
  since that is what discovery relies on. Make it clear and broad enough to
  catch natural descriptions of the task.
- Keep the body imperative, reusable, and focused on the canonical workflow.
  Explain why important boundaries exist; avoid copying facts already owned
  by another map or skill.
- Check for name or path collisions before writing. Do not overwrite or
  silently repurpose an existing skill. For a rename, preserve its behavior
  and update every reference; for removal, confirm the exact target and user
  intent first.
- Keep supporting material inside the skill directory only when it
  materially helps. Keep `SKILL.md` concise and link to bundled references
  when needed.

Use a structure suited to the task, usually:

```text
.workspace/Skills/<package>/<skill_name>/
├── SKILL.md
└── <optional references, scripts, or evals>
```

## 3. Register discovery and workspace inventory

For a new skill or a rename:

1. Add `.agents/skills/<skill_name>` as a symlink to
   `../../.workspace/Skills/<package>/<skill_name>`, matching the package
   the skill lives in. Check the destination first; never overwrite a
   regular file, directory, or unexpected symlink.
2. Add a template skill to the expected-skill list in
   `.workspace/WorkspaceSync.md`. Custom skills are workspace-owned: list
   them there only when the workspace wants them reconciled during sync.
3. Add a matching row to the README's `Agent skills` table, linking to the
   canonical `SKILL.md`.
4. For a rename, remove the old registry entry, README row, and discovery
   symlink only after confirming they point to the skill being renamed.
   Search the workspace for stale names and paths.
5. Do not add a generic skill pointer to root `AGENTS.md`. Add routing there
   only when a trigger cannot be discovered from the skill description or
   the workspace's normal routing requires it.
6. Do not modify `.workspace/SETUP.md` merely because a skill was added;
   update it only if the set of setup entry points or setup steps changed.
7. Do not add a `CHANGELOG.md` entry for tracked skill additions or renames.
   Use `workspace_changelog` only for local residue or a one-time transition
   that tracked changes cannot represent.

## 4. Verify the result

Before finishing:

- Confirm the canonical file exists and its frontmatter name matches the
  directory.
- Confirm the discovery symlink resolves to the canonical directory.
- Confirm `.workspace/WorkspaceSync.md` and the README each list the skill
  exactly once and use the correct path.
- Search for stale references after a rename and check local Markdown links.
- Run `git diff --check` and inspect the complete workspace diff for
  accidental changes or duplicated guidance.
- If the user agreed to test cases, follow the `skill-creator` evaluation
  workflow. Otherwise, report the structural checks performed and any
  untested behavior.

Do not commit, push, or open a pull request unless the user explicitly asks.
