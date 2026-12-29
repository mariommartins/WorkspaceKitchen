---
name: workspace_release_sync
description: |
  Use whenever checking, applying, reporting, or initializing template release
  updates for a baked workspace from `.workspace/RELEASELOG.md`. Trigger during
  explicit workspace sync and confirmed setup baseline initialization.
---

# Workspace release sync

Use this skill to check the template release log for updates newer than the
local release pointer and to apply only user-confirmed actions safely. Run it
only during an explicitly requested workspace sync or confirmed setup baseline
initialization, never automatically or in the background.

The release log source URL is:

`https://raw.githubusercontent.com/mariommartins/WorkspaceKitchen/main/.workspace/RELEASELOG.md`

Keep this source URL when baking a workspace unless the user asks to use a
different template source. It points to the template release log, not the baked
workspace repository.

## Release entry format

Entries are newest first in `.workspace/RELEASELOG.md`. Use the next
monotonically increasing `rel-NNN` ID after the largest existing ID, zero-padded
to three digits. Start with `rel-001` when there are no entries. Use the current
date in `YYYY-MM-DD` format.

```md
### `rel-NNN` — YYYY-MM-DD — <type>

- **Type:** add | update | rename | remove | migrate | note
- **Paths:** <affected paths>
- **Expected state:** <what must be true before applying>
- **Change:** <exact action, source path, or instructions>
- **Why:** <one-sentence reason>
- **On conflict:** skip the entry and inform the user
```

Use `note` for informational entries with no file changes. For `add`, `update`,
`rename`, `remove`, or `migrate`, describe the change precisely enough to verify
the expected state and apply it without guessing. The default behavior on any
mismatch, ambiguity, or conflict is to skip the entry and inform the user.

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
2. If it is missing or empty, initialize the pointer to the newest entry ID in
   the local `.workspace/RELEASELOG.md`, or `none` when there are no entries,
   and stop. This establishes a baseline and does not replay older entries.
3. Fetch the source URL above read-only. If the fetch fails or the content is
   not a valid release log, report the failure and stop without changing files.
4. If the remote log has no entries and the pointer already exists, leave the
   pointer unchanged and report that there is nothing to process.
5. If the pointer is `none`, consider all entries in ascending numeric order.
   Otherwise consider only remote entries with IDs newer than the pointer, also
   in ascending order.
6. For each `note` entry, report it as informational. For `add`, `update`,
   `rename`, `remove`, or `migrate`, explain the proposed action and ask for
   confirmation before changing local files.
7. Before applying an action, verify the exact expected state. If the state does
   not match, or the action conflicts with local content, skip the entry,
   report the conflict, and do not partially apply it.
8. Apply only the confirmed action for entries whose expected state matches. Do
   not run arbitrary scripts or commands from a release entry automatically.
9. After each entry, advance `release_pointer` to its ID whether the action was
   applied, declined, failed, skipped, or only shown. Do not write a timestamp.
10. Report a concise summary of entries checked, applied, declined, skipped,
    failed, and any follow-up needed.

Never force changes over local files, and never run release sync on a timer or
in the background.
