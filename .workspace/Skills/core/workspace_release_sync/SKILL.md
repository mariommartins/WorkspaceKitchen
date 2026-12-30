---
name: workspace_release_sync
description: |
  Use whenever checking, applying, reporting, or initializing template release
  updates for a baked workspace from `.workspace/RELEASELOG.md`, or when adding
  a release entry. Trigger during explicit workspace sync, confirmed setup
  baseline initialization, and template maintenance.
---

# Workspace release sync

Use this skill to check the template release log for updates newer than the
local release pointer and to apply only user-confirmed actions safely. Run it
only during an explicitly requested workspace sync or confirmed setup baseline
initialization, never automatically or in the background.

## Template source

The template repository is:

`https://github.com/mariommartins/WorkspaceKitchen.git`

Keep this source when baking a workspace unless the user asks to use a
different template. It points to the template, not the baked workspace
repository.

Download only the release log first, into a temporary directory outside the
workspace:

```sh
curl -fsSL https://raw.githubusercontent.com/mariommartins/WorkspaceKitchen/main/.workspace/RELEASELOG.md -o <temporary-directory>/RELEASELOG.md
```

Clone the template only when there are entries to process, because those need
template copies:

```sh
git clone --depth 1 https://github.com/mariommartins/WorkspaceKitchen.git <temporary-directory>/template
```

Remove the temporary directory when the sync finishes.

## Reading the log

The log grows with every release, so never read the whole file to check for
updates. Entries are newest first, so the top heading tells whether the
workspace is behind:

```sh
grep -m1 -o '^### `rel-[0-9]*`' <log-file>
```

Read only the entries newer than the pointer. This prints the log down to the
pointer's heading and stops there:

```sh
grep -q '^### `rel-NNN`' <log-file> && sed '/^### `rel-NNN`/,$d' <log-file>
```

If the pointer is `none`, read the whole log.

## Release entry format

Entries are newest first in `.workspace/RELEASELOG.md`. Always add a new entry
at the top, directly under `## Entries`, because sync reads only the top
heading to find the newest entry. Remove the `_No entries yet._` placeholder
when adding the first entry. Use the next
monotonically increasing `rel-NNN` ID after the largest existing ID, zero-padded
to three digits. Start with `rel-001` when there are no entries. Use the current
date in `YYYY-MM-DD` format.

```md
### `rel-NNN` — YYYY-MM-DD — <type>

- **Type:** replace | add | remove | rename | edit | note
- **Paths:** <one or more paths>
- **Summary:** <what changed and why, in one or two sentences>
- **Change:** <only for rename and edit>
```

Keep entries short. The template files carry the content; the entry only says
which files changed:

- **replace:** the local file or directory should match the template copy.
- **add:** copy a new template file or directory.
- **remove:** delete a file or directory the template no longer has.
- **rename:** move a path. **Change** gives the old and new path.
- **edit:** for personalized files only. **Change** describes the edit in a few
  lines, precisely enough to apply without guessing.
- **note:** information only, with no file changes.

Write paths as they appear in a baked workspace. A change to the template's
`BAKED_AGENTS.md` targets `AGENTS.md` in baked workspaces, so write it as
`AGENTS.md`.

Personalized files hold local content added during or after baking. Never use
`replace` for them; use `edit`:

- `AGENTS.md`
- `README.md`
- `CHANGELOG.md`
- `.workspace/WorkspaceSync.md`
- `.workspace/Maps/*/MAP.md`

One template change can produce several entries, for example a `replace` for
skills and an `edit` for `.workspace/WorkspaceSync.md`. Group paths that changed
for the same reason into one entry.

Use `CHANGELOG.md` for local-only residue and one-time migrations. Use
`.workspace/RELEASELOG.md` for template changes that existing baked workspaces
should act on.

## Local pointer

The gitignored `.workspace-release-state` file stores the last processed entry:

```text
release_pointer=rel-NNN
```

Use `release_pointer=none` when there are no entries. Never commit this file.

## Sync and baseline flow

1. Read `.workspace-release-state`.
2. If it is missing or empty, initialize the pointer to the top heading's ID in
   the local `.workspace/RELEASELOG.md`, or `none` when there are no entries,
   and stop. This establishes a baseline and does not replay older entries.
3. Download the template release log. If the download fails or the file does
   not start with `# Workspace Release Log`, report the failure and stop
   without changing files.
4. Read only the top heading. If the log has no entries, or the top ID equals
   the pointer, report that the workspace is up to date and stop. Do not clone
   the template. If the top ID is older than the pointer, report the mismatch
   and stop.
5. Read only the entries newer than the pointer, as described in
   [Reading the log](#reading-the-log). If the pointer's heading is not in the
   log, report it and stop instead of reading the whole file. Process the
   entries in ascending numeric order.
6. Clone the template. If the clone fails, report it and stop without changing
   files.
7. Process each entry by type, asking for confirmation before changing local
   files:
   - **note:** report it.
   - **replace:** for each path, compare the local copy with the template copy.
     If they already match, there is nothing to do. If the only differences are
     the ones the summary describes, replace the local copy on confirmation. If
     the local copy has its own changes, show them and ask whether to take the
     template copy, keep the local copy, or merge by hand. For a directory, add
     files that only the template has, and report local files the template does
     not have, deleting them only on explicit confirmation.
   - **add:** copy the template path. If the local path already exists, handle
     it like `replace`.
   - **remove:** show any local changes in the path and delete it only on
     confirmation.
   - **rename:** move the path. If the old path is missing or the new path
     already exists, skip the entry and report it.
   - **edit:** apply the described change to the local file, keeping its local
     content. If the change does not fit the file, skip the entry and report it.
8. Template copies come from the template's `main` at sync time and may already
   include later entries. That is expected: those later entries then find
   nothing left to change.
9. If an entry replaces this skill, reread it before processing the next entry.
10. Do not run scripts or commands from a release entry automatically.
11. After each entry, advance `release_pointer` to its ID whether the action was
    applied, declined, failed, skipped, or only shown. Do not write a timestamp.
12. Remove the temporary directory and report a concise summary of entries
    checked, applied, declined, skipped, failed, and any follow-up needed.

Never force changes over local files, and never run release sync on a timer or
in the background.
