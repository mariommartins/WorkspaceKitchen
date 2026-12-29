---
name: workspace_changelog
description: |
  Use whenever deciding whether to add a WorkspaceKitchen CHANGELOG.md entry,
  writing one, or processing changelog entries during explicit workspace sync
  or first-run setup. Trigger for local-only renames, removals, migrations,
  one-time transitions, and `.workspace-state` pointer handling.
---

# WorkspaceKitchen changelog

Use `CHANGELOG.md` only for one-time local changes that normal Git pulls and
project reconciliation cannot handle. The changelog is not a second record of
tracked changes.

For template changes that existing baked workspaces should act on, use
`.workspace/RELEASELOG.md` and the `workspace_release_sync` skill instead.

## When to add an entry

Add an entry when local residue or a one-time transition needs an explicit
action on another workspace or cannot be safely inferred from the tracked
changes.

Do not add an entry for a rename, removal, or migration fully represented by
tracked Git changes. A normal pull carries those changes to other workspaces.
Do not use the changelog for expected project checkouts that normal
reconciliation already handles.

## Entry format

Add entries newest first. Choose the next monotonically increasing ID after the
largest existing ID, zero-padded to three digits. Start with `chg-001` when
there are no entries. Use the current date in `YYYY-MM-DD` format.

```md
### `chg-NNN` — YYYY-MM-DD — <type>

- **Type:** rename | remove | migrate | note
- **Target:** repo | workspace (omit for `note`)
- **From:** <old path> (rename / remove only)
- **To:** <new path> (rename only)
- **Why:** <one-sentence reason>
- **Action the agent should offer:** <precise action or "none — informational only">
```

For `rename`, `remove`, and `migrate`, describe the proposed action precisely
enough to verify the expected old state before changing files. Use `note` for
information that needs no action and set its action to `none — informational
only`.

When adding an entry, update the gitignored `.workspace-state` in the same
session:

```text
changelog_pointer=chg-NNN
```

## Processing entries during explicit sync or first-run setup

Only process changelog entries as part of a user-requested workspace sync or
confirmed first-run setup. Do not run this flow automatically or in the
background.

1. Read `CHANGELOG.md` and `.workspace-state`.
2. If `.workspace-state` is missing or empty, initialize its pointer to the
   newest entry ID, or `none` when there are no entries, and stop. This
   establishes a baseline and does not replay historical entries. Initializing
   `none` for an empty changelog ensures a future entry is processed.
3. If the changelog has no entries and the pointer already exists, there is
   nothing to process; leave the pointer unchanged.
4. If the pointer is `none`, consider all entries in ascending numeric order.
   Otherwise, consider only IDs newer than the pointer, also in ascending order.
5. For each `rename`, `remove`, or `migrate` entry, explain the proposed action
   and ask for confirmation before changing local files. Treat `note` entries
   as informational.
6. Before applying an action, check that the paths match the exact expected
   legacy state. Do not infer or reconstruct missing content. If the state does
   not match, report and skip the action.
7. After each entry, advance `changelog_pointer` to its ID whether the action
   was applied, declined, failed, or only shown. Do not write a sync timestamp.
