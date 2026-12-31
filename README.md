# WorkspaceKitchen

This is the reusable workspace skeleton. Copy or fork it and open it with an AI
coding tool that reads `AGENTS.md`. Root `AGENTS.md` asks whether you want to
bake a workspace or maintain WorkspaceKitchen itself. Baking asks for the
workspace name, purpose, Git conventions, destination remote, and repositories,
then turns the skeleton into a baked workspace ready for its user.

During the bake, the agent confirms the workspace identity, asks about Git
conventions and destination remote, verifies entry points and skills, and sets up
project checkouts. It removes this WorkspaceKitchen section from `README.md`. At
the end of setup, it replaces the setup `AGENTS.md` with `BAKED_AGENTS.md`,
pushes when a remote is configured, and renames the root directory to the chosen
workspace name.

The section below is the README that the baked workspace will get. When the
workspace is baked, remove this section and the separator below.

---

# <Workspace Name>

> <One or two sentences about what this workspace is for.>

Some projects need code. Some need a reliable record of what changed, what
worked, and how to undo it. Some are just notes worth keeping in one place.
This workspace keeps those things together and gives an agent enough context to
help without treating every folder like a generic software repository.

## What you can ask

| You ask | The agent can help with |
|---|---|
| "How should I name a branch or PR here?" | Use the Git and GitHub conventions for this repository. |
| "Can you pair the OpenCode app with this computer?" | Use the workspace pairing helper when its documented setup applies. |
| "What preferences or past decisions have I asked you to remember?" | Use the relevant memory domain when records exist. |

These are examples, not automated commands. The agent should inspect the
relevant notes and current state before acting.

## It adapts to you

On the first run the agent saves a small `user-profile.md` with your role, the
AI tools you use, and how you want results presented:

- **Engineers** get the mechanics and the reasoning; work that crosses into
  another platform is explained from theirs.
- **QA** gets failure paths, test coverage, and reproduction steps.
- **PMs and POs** get customer impact, business impact, and recommended
  actions, low on jargon.
- **Analysts, designers, and tech managers** get the balance that fits their
  role.

The profile is yours. You can add your own rules to it — for example "always
ask before any `git commit` or `git push`".

## Start local llm for offline work

Paste this into Terminal and leave it open:

```sh
OLLAMA_HOST=127.0.0.1:11434 OLLAMA_CONTEXT_LENGTH=8192 OLLAMA_NO_CLOUD=1 "$HOME/Applications/Ollama.app/Contents/Resources/ollama" serve
```

In OpenCode, choose `ollama/gpt-oss:20b`. Press **Control-C** in Terminal to
stop Ollama. Web, cloud, and remote tools still need internet.

## How the baked workspace is organized

The root `AGENTS.md` is the entry point. It routes work to a focused map and,
where needed, project-specific instructions.

```mermaid
flowchart TD
    U(["Your request"]) --> A["AGENTS.md<br/>workspace rules and routing"]
    A --> M[".workspace/Maps/ProjectMap/MAP.md<br/>area index"]
    A --> MEM[".workspace/Maps/MemoryMap/MAP.md<br/>memory index and rules"]
    A --> S[".agents/skills/<br/>task-specific agent skills"]
    S --> G[".workspace/Skills/<br/>core and custom skill packages"]
    M --> R["Read relevant guidance<br/>before proposing or running changes"]
    MEM --> R
    R --> O(["Useful answer or scoped change"])

    classDef entry fill:#18212b,stroke:#e2a04a,color:#ffffff
    classDef map fill:#fff3dd,stroke:#e2a04a,color:#18212b
    classDef area fill:#edf4ff,stroke:#7897c5,color:#18212b
    classDef output fill:#e9f5eb,stroke:#6ca77a,color:#18212b
    class U,A entry
    class M,S,G map
    class MEM,R area
    class O output
```

## What lives in the baked workspace

| Area | Contents | Start with |
|---|---|---|
| `AGENTS.md` | Workspace rules and routing. | The entry point for requests. |
| `.workspace/SETUP.md` | First-run setup guide for the workspace. | Run when `user-profile.md` is missing. |
| `.workspace/RELEASELOG.md` | Template release entries checked during sync. | Entries newer than the local release pointer. |
| `Projects/` | Local project checkouts, grouped under `Frontend/` and `Backend/`, managed by their own repositories and ignored by the workspace. | The relevant focused map in `.workspace/Maps/ProjectMap/MAP.md`. |
| `Documentation/` | Local source guides that point to authoritative remote materials, plus read-only reference checkouts of documentation repositories. | The relevant topic's `README.md`, indexed by `.workspace/Maps/ProjectMap/MAP.md`. |
| `.workspace/Maps/` | Workspace map families for projects, memories, and personas. | The relevant family's `MAP.md`. |
| `.workspace/Maps/MemoryMap/` | Memory index, guidance, and individual memory files. | The relevant file linked from the [Memory Map](./.workspace/Maps/MemoryMap/MAP.md). |
| `.workspace/Maps/PersonaMap/` | Persona index and individual persona instructions. | The persona file selected in `MAP.md`. |
| `.agents/skills/` | Skills discovered by compatible agent tools, including local helper scripts and links to canonical skill content. | The skill relevant to the request. |
| `.workspace/Skills/` | Canonical content for workspace skills linked under `.agents/skills/`: `core/` is provided by the template, `custom/` is added by the workspace. | The relevant `SKILL.md`. |
| `.workspace/Maps/ProjectMap/MAP.md` | Index of the focused project maps. | Use it after root routing points to an area. |

Projects under `Projects/` are local checkouts owned by their own repositories
and ignored by the workspace.

## How setup and sync work

On first run in this workspace, `AGENTS.md` checks for `user-profile.md`. If it
is missing, the agent asks before following `.workspace/SETUP.md`, which creates
the profile (your role, how you want results presented, and which AI tools you
use), points tools that don't read `AGENTS.md` at it, verifies entry points,
initializes changelog state, reconciles skills, and handles local project
clones.

At the start of a session, if more than 12 hours have passed since the last
completed sync (or whenever you ask "sync the workspace"), the agent follows
`.workspace/WorkspaceSync.md`; otherwise it goes straight to your request.
Sync checks each Git working tree and upstream with fast-forward-only pulls,
checks that each `.agents/skills/` link points to its canonical skill under
`.workspace/Skills/`, and uses `workspace_release_sync` to check the template
release log, asking before applying any new release actions. Dirty or
ambiguous checkouts and unexpected skill paths are reported and left
untouched.

`CHANGELOG.md` records one-time local migrations and notes that normal
reconciliation cannot handle. `.workspace-state` stores the last processed
changelog ID and the time of the last completed sync; it is local and ignored.
New setups begin at the latest entry and do not replay old migrations.

`.workspace/RELEASELOG.md` records template changes for existing baked
workspaces. `.workspace-release-state` stores the last processed `rel-NNN` ID;
it is local and ignored. A new bake baselines it to the newest local entry so
older releases are not replayed, and sync checks the remote release log
for newer entries.

## It keeps private material private

Keep materials in their source repositories and do not duplicate them here.

The [Memory Map](./.workspace/Maps/MemoryMap/MAP.md) indexes version-controlled
memories; the
[memory skill](./.workspace/Skills/core/workspace_memory_creation/SKILL.md)
covers creating, updating, and storing them safely.

Personal material stays local and ignored by Git: `user-profile.md` holds the
user's role and preferences, and `private/` memories under the Memory Map are
never versioned.

## Safe by default

- **Asks before changing your local state**: sync pulls fast-forward only and
  asks before cloning, applying changelog or release actions, or creating
  skill links.
- **Stops at access walls**: on a `401`, `403`, or suspiciously empty result,
  the agent doesn't hack around it. It tells you what access you're missing
  and points you to your organization's usual access-request channel.

## Agent skills

The canonical skill files live under `.workspace/Skills/`: template-provided
skills in `core/`, workspace-added skills in `custom/`; `.agents/skills/`
contains symlinks so compatible tools can discover them. This overview is just
a human-readable summary; follow the linked `SKILL.md` for the actual guidance.

| Skill | Use it for |
|---|---|
| [`workspace_terminal_command_guidance`](./.workspace/Skills/core/workspace_terminal_command_guidance/SKILL.md) | Ready-to-run local commands when the agent cannot perform the action directly. |
| [`workspace_changelog`](./.workspace/Skills/core/workspace_changelog/SKILL.md) | Decide when to add changelog entries and process them during workspace sync or setup. |
| [`workspace_release_sync`](./.workspace/Skills/core/workspace_release_sync/SKILL.md) | Check and apply template release updates during workspace sync. |
| [`workspace_git_conventions`](./.workspace/Skills/core/workspace_git_conventions/SKILL.md) | Git branches, commits, pull requests, and GitHub workflow. |
| [`workspace_local_llm`](./.workspace/Skills/core/workspace_local_llm/SKILL.md) | Set up and use local Ollama inference through OpenCode while keeping cloud providers intact. |
| [`workspace_opencode_pairing`](./.workspace/Skills/core/workspace_opencode_pairing/SKILL.md) | OpenCode mobile pairing guidance. |
| [`workspace_map_creation`](./.workspace/Skills/core/workspace_map_creation/SKILL.md) | Create and maintain workspace map families and their routing. |
| [`workspace_memory_creation`](./.workspace/Skills/core/workspace_memory_creation/SKILL.md) | Create, update, and safely store memories. |
| [`workspace_persona_creation`](./.workspace/Skills/core/workspace_persona_creation/SKILL.md) | Create and maintain named personas and their activation routing. |
| [`workspace_project_setup`](./.workspace/Skills/core/workspace_project_setup/SKILL.md) | Add and register project checkouts under `Projects/Frontend/` or `Projects/Backend/`, or reference checkouts under `Documentation/`, including their workspace maps and sync guidance. |
| [`workspace_documentation_setup`](./.workspace/Skills/core/workspace_documentation_setup/SKILL.md) | Add local guides that route to authoritative remote sources under `Documentation/`. |
| [`workspace_skill_troubleshooting`](./.workspace/Skills/core/workspace_skill_troubleshooting/SKILL.md) | Report skill failures and troubleshoot or update procedures with user consent. |
| [`workspace_skill_creation`](./.workspace/Skills/core/workspace_skill_creation/SKILL.md) | Create and maintain skills using this workspace's structure and registration. |

Sync checks the discoverable links; it does not install global or
external skill catalogues.

## Git and pull requests

This workspace starts with the
[`workspace_git_conventions`](./.workspace/Skills/core/workspace_git_conventions/SKILL.md)
skill, and setup asks whether to keep or replace it. The default conventions
give each work item a three-digit counter, used by its branch, commits, and PR
title. There are no Jira tickets or `Minor/` prefixes by default.

## Repository layout

```text
<Workspace Name>/
├── AGENTS.md                  workspace rules and routing
├── CLAUDE.md                  pointer to AGENTS.md
├── README.md                  this overview
├── user-profile.md            user's role and personal-work preferences (ignored)
├── Projects/                  ignored local project checkouts
│   └── <platform>/            Frontend/ or Backend/
│       └── <project>/         checkout managed by its own repository
├── Documentation/             source guides and remote links
│   └── <topic>/
│       └── README.md          canonical source guide
├── .agents/skills/            skills discovered by agent tools
├── CHANGELOG.md               one-time workspace migrations and notes
└── .workspace/
    ├── RELEASELOG.md          template release entries for baked workspaces
    ├── SETUP.md               first-run setup guide
    ├── WorkspaceSync.md       sync source of truth
    ├── Maps/                  workspace map families
    │   ├── ProjectMap/        map index for Projects/ areas
    │   │   ├── MAP.md         index of focused maps
    │   │   └── <map>.md       individual focused project maps
    │   ├── MemoryMap/         memory rules and index
    │   │   ├── MAP.md         recording guidance and memory file index
    │   │   └── <memory>.md    individual memory files
    │   └── PersonaMap/        persona index and persona instructions
    │       ├── MAP.md         maps persona names to their files
    │       └── <persona>.md   individual persona instructions
    └── Skills/                canonical workspace skill content
        └── <skill>/SKILL.md   canonical workspace skill instructions
```

Local-only state: `.workspace-state` holds the changelog pointer and the
last-sync timestamp, and `.workspace-release-state` holds the release log
pointer. `user-profile.md` is created during the workspace's first run. All
three are ignored by Git.
