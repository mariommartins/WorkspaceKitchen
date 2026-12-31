---
name: workspace_changelog
description: |
  Use whenever deciding whether to add a workspace CHANGELOG.md entry,
  writing one, or processing changelog entries during workspace sync or
  first-run setup. Trigger for local-only renames, removals, migrations,
  one-time transitions, and `.workspace-state` pointer handling.
---

# Workspace changelog

Use `CHANGELOG.md` only for one-time local changes that normal Git pulls and
project reconciliation cannot handle. It is not a second record of tracked
changes.

## When to add an entry

Add an entry when local residue or a one-time transition needs an explicit
action on another workspace or cannot be safely inferred from the tracked
changes.

Do not add an entry for a rename, removal, or migration fully represented by
tracked Git changes — a normal pull carries them to other workspaces. Do not
use the changelog for expected project checkouts that normal reconciliation
already handles.

## Entry format

Add entries newest first, directly under `## Entries`; sync reads only the
top heading to find the newest entry. Remove the `_No entries yet._`
placeholder when adding the first entry. Use the next monotonically
increasing ID after the largest existing ID, zero-padded to three digits;
start with `chg-001` when there are no entries. Use the current date in
`YYYY-MM-DD` format.

```md
### `chg-NNN` — YYYY-MM-DD — <type>

- **Type:** rename | remove | migrate | note
- **Target:** repo | workspace (omit for `note`)
- **From:** <old path> (rename / remove only)
- **To:** <new path> (rename only)
- **Why:** <one-sentence reason>
- **Action the agent should offer:** <precise action or "none — informational only">
```

For `rename`, `remove`, and `migrate`, describe the proposed action
precisely enough to verify the expected old state before changing files. Use
`note` for information that needs no action, with action
`none — informational only`.

When adding an entry, update the `changelog_pointer` line of the gitignored
`.workspace-state` in the same session, keeping its `last_synced` line:

```text
changelog_pointer=chg-NNN
last_synced=<unchanged>
```

## Reading the changelog

Never read the whole file to check for updates. Entries are newest first, so
the top heading tells whether the workspace is behind (no output: no
entries):

```sh
grep -m1 -o '^### `chg-[0-9]*`' CHANGELOG.md
```

Read only the entries newer than the pointer. This prints the changelog down
to the pointer's heading and stops there:

```sh
grep -q '^### `chg-NNN`' CHANGELOG.md && sed '/^### `chg-NNN`/,$d' CHANGELOG.md
```

If the pointer is `none`, read the whole changelog.

## Processing entries during sync or first-run setup

Only process changelog entries as part of a workspace sync started by the
root `AGENTS.md` sync gate, or confirmed first-run setup.

1. Read `.workspace-state`.
2. If it has no `changelog_pointer` line, initialize it to the top heading's
   ID, or `none` when there are no entries, and stop. This establishes a
   baseline and does not replay historical entries.
3. Read only the top heading. If there are no entries, or the top ID equals
   the pointer, there is nothing to process; leave the pointer unchanged and
   stop. If the top ID is older than the pointer, report the mismatch and
   stop.
4. Read only the entries newer than the pointer, as described in
   [Reading the changelog](#reading-the-changelog). If the pointer's heading
   is not in the changelog, report it and stop instead of reading the whole
   file. Process the entries in ascending numeric order.
5. For each `rename`, `remove`, or `migrate` entry, explain the proposed
   action and ask for confirmation before changing local files. Treat `note`
   entries as informational.
6. Before applying an action, check that the paths match the exact expected
   legacy state. Do not infer or reconstruct missing content. If the state
   does not match, report and skip the action.
7. After each entry, advance `changelog_pointer` to its ID whether the
   action was applied, declined, failed, or only shown. Do not write a sync
   timestamp.
