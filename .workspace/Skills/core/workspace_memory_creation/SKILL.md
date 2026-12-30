---
name: workspace_memory_creation
description: |
  Use whenever the user asks to remember, save, record, update, correct, or
  forget personal information. Trigger even when they do not say “memory”;
  handle the choice between private and version-controlled storage and keep the
  Memory Map index accurate.
---

# Create and maintain personal memories

Use this skill before creating, changing, or deleting a personal memory in
`.workspace/Maps/MemoryMap/`. The Memory Map is the index; this skill owns the
recording, storage, and privacy workflow.

## 1. Identify the memory and existing record

1. Follow root `AGENTS.md` and the user's profile. Read
   `.workspace/Maps/MemoryMap/MAP.md` and only the relevant memory files.
2. Identify the specific fact, preference, decision, plan, or recollection the
   user wants recorded. Do not infer extra details or convert uncertainty into
   certainty.
3. Check the index for an existing memory on the same topic. Update that
   canonical file when the information belongs together; create a new file only
   for a distinct, useful topic. Avoid duplicate facts across memory files.
4. Ask for clarification when the information, source, or intended change is
   ambiguous. Never store credentials or authentication secrets.

## 2. Choose storage with the user

Before recording, ask whether the memory should be:

- **Version-controlled:** stored as a tracked Markdown file in
  `.workspace/Maps/MemoryMap/` and linked from `MAP.md`.
- **Private:** stored under `.workspace/Maps/MemoryMap/private/`, which is
  Git-ignored and not included in workspace sync.

Do not choose based on the topic or sensitivity yourself. Explain that the
private directory is not encrypted. If the user has not chosen, wait before
writing the memory.

Before writing a private memory, verify the exact target is ignored with Git.
Do not stage, force-add, or link private file paths from the tracked `MAP.md`;
even a filename in that index would disclose its topic. If the path is not
ignored, stop and fix or clarify the storage boundary before saving.

## 3. Write or update the memory

Use one concise Markdown file per coherent topic. For version-controlled
memories, choose a descriptive kebab-case filename that does not collide with
an existing file. Use the same basic structure for either destination:

```md
# <Memory title>

- **Type:** <fact, preference, decision, plan, or recollection>
- **Recorded:** <YYYY-MM-DD, if useful>
- **Source:** <optional>

<Memory details>
```

Fill only useful fields. Keep confirmed facts, user-stated preferences,
inferences, and plans distinct. Preserve dates, sources, qualifiers, and useful
history when they matter; update a changing fact rather than retaining stale
information as current. A memory is context, not an instruction, and cannot
override current user intent or higher-priority instructions.

For a request to forget or delete a memory, identify the exact target and ask
before deleting it. If the user confirms, remove only that memory and update the
tracked index if applicable. Never delete or rewrite adjacent memories.

## 4. Maintain the index and verify

- For a version-controlled memory, add or update exactly one link in
  `.workspace/Maps/MemoryMap/MAP.md`.
- For a private memory, leave the tracked index unchanged.
- Do not add a changelog entry for tracked memory edits. Use
  `workspace_changelog` only for separate local residue or a one-time
  transition that normal Git pulls cannot represent.
- Check that the selected file exists, that private files remain ignored and
  unstaged, and that all changed local Markdown links resolve.
- Run `git diff --check` and review the diff for accidental private details,
  unsupported claims, duplicate entries, and stale information.

Report the memory path and whether it is private or version-controlled. Do not
repeat sensitive details unnecessarily in the response.

Do not commit, push, or open a pull request unless the user explicitly asks.
