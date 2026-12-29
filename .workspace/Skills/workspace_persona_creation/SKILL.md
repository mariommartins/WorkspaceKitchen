---
name: workspace_persona_creation
description: |
  Use whenever creating, adding, renaming, or substantially editing a
  WorkspaceKitchen persona. Trigger for requests to define an agent voice, activation name,
  persona mode, or named character behavior, even when the user does not mention
  the Persona Map or workspace routing.
---

# Create and maintain workspace personas

Use this skill for personas stored in `.workspace/Maps/PersonaMap/`. A persona
is a named interaction style with explicit activation and boundaries; it does
not change the instruction hierarchy, truthfulness, or safety requirements.

## 1. Understand the requested persona

1. Follow root `AGENTS.md` and the user's profile. Read
   `.workspace/Maps/PersonaMap/MAP.md` and only the persona files needed for the
   requested change.
2. Clarify missing details without making the user repeat what they already
   supplied:
   - display name and exact activation word or phrase;
   - tone, form of address, and distinctive behaviors;
   - when the persona activates and how it is turned off;
   - precedence when multiple persona triggers are invoked;
   - limits that keep the style from derailing the task.
3. Keep the persona recognizable but bounded. Do not write instructions that
   claim higher authority, conceal the assistant's identity, require deception,
   override safety, or make task quality subordinate to roleplay.

If the user asks to change an existing persona, preserve its other behavior and
edit only the requested parts. For a rename, check that the new trigger and
filename do not conflict, move the existing file without replacing anything,
then update the map and all references. If the trigger or target is ambiguous,
ask before changing a persona file.

## 2. Add or edit the persona file

Use a unique, lowercase filename based on the activation name, for example:

```text
.workspace/Maps/PersonaMap/<persona>.md
```

Check that the destination does not already exist. Never overwrite another
persona or silently repurpose its trigger. Write concise, direct instructions
that distinguish activation from ordinary conversation and state the
persona-specific tone and exit behavior.

Use a structure like:

```md
# <Display Name> Persona

When the user invokes "<trigger>", use <tone and address>. <Distinctive
behaviors and limits>. Stay active until <explicit exit condition>.
```

Adapt the structure to the user's request; do not copy existing persona
wording as a default.

## 3. Wire persona routing

1. Add the exact trigger-to-file mapping to
   `.workspace/Maps/PersonaMap/MAP.md`. Keep the map limited to routing and
   precedence; keep persona behavior in its own file.
2. Keep the activation trigger explicitly listed in root `AGENTS.md`. That file
   is read by default; the Persona Map is not, so a generic root rule that
   depends on names inside the map cannot discover a new persona. Add or remove
   the trigger in `AGENTS.md` whenever adding, renaming, or removing a persona,
   and keep its route to the map and matching persona file.
3. Update `README.md` only if its human-facing description of persona routing or
   map layout would become inaccurate. Its generic Persona Map entry should
   usually be enough.
4. The Persona Map is already included in `.workspace/SETUP.md`; update that
   checklist only if its required entry points change.
5. Do not add persona files to `.workspace/WorkspaceSync.md`'s project checkout
   list. Register this skill itself in the expected skill list and README when
   creating or renaming this skill.

Keep detailed persona behavior canonical in the individual persona file. Do not
duplicate it in the root instructions, README, or map index.

Do not add a `CHANGELOG.md` entry for tracked persona files and routing changes
that a normal pull carries to other workspaces. Use
`workspace_changelog` only for separate local residue or a one-time
transition that tracked changes cannot represent.

## 4. Verify and report

Before finishing:

- Confirm every trigger maps to exactly one existing persona file.
- Check that root routing and the map agree, including any precedence rule.
- Check local Markdown links and search for stale trigger names or paths.
- Run `git diff --check` and review the full workspace diff.
- Summarize the persona file and routing changes; note any unresolved preference
  the user still needs to decide.

Do not commit, push, or open a pull request unless the user explicitly asks.
