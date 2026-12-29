# WorkspaceKitchen

> A reusable workspace skeleton for projects, notes, and records that need a
> careful paper trail.
>
> Open the folder with an AI coding tool that reads `AGENTS.md`, then ask for
> what you need. The agent gets the workspace map and safety rules before it
> starts poking around.

Some projects need code. Some need a reliable record of what changed, what
worked, and how to undo it. Some are just notes worth keeping in one place.
WorkspaceKitchen keeps those things together and gives an agent enough context
to help without treating every folder like a generic software repository.

## What you can ask

| You ask | The agent can help with |
|---|---|
| "How should I name a branch or PR here?" | Use the Git and GitHub conventions for this repository. |
| "Can you pair the OpenCode app with this computer?" | Use the workspace pairing helper when its documented setup applies. |
| "What preferences or past decisions have I asked you to remember?" | Use the relevant memory domain when records exist. |

These are examples, not automated commands. The agent should inspect the
relevant notes and current state before acting.

## Start Ollama for offline work

Paste this into Terminal and leave it open:

```sh
OLLAMA_HOST=127.0.0.1:11434 OLLAMA_CONTEXT_LENGTH=8192 OLLAMA_NO_CLOUD=1 "$HOME/Applications/Ollama.app/Contents/Resources/ollama" serve
```

In OpenCode, choose `ollama/gpt-oss:20b`. Press **Control-C** in Terminal to
stop Ollama. Web, cloud, and remote tools still need internet.

## A small map before a deep dive

The root `AGENTS.md` is the entry point. It routes work to a focused map and,
where needed, project-specific instructions.

```mermaid
flowchart TD
    U(["Your request"]) --> A["AGENTS.md<br/>workspace rules and routing"]
    A --> M[".workspace/Maps/ProjectMap/MAP.md<br/>area index"]
    A --> MEM[".workspace/Maps/MemoryMap/MAP.md<br/>memory index and rules"]
    A --> S[".agents/skills/<br/>task-specific agent skills"]
    S --> G[".workspace/Skills/<br/>canonical workspace skill content"]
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

## What lives here

| Area | Contents | Start with |
|---|---|---|
| `projects/` | Local project checkouts managed by their own repositories and ignored by WorkspaceKitchen. | The relevant focused map in `.workspace/Maps/ProjectMap/MAP.md`. |
| `documentation/` | Local source guides that point to authoritative remote materials; the materials stay in their source repositories. | The relevant topic's `source_of_truth.md`, indexed by `.workspace/Maps/ProjectMap/MAP.md`. |
| `.workspace/Maps/` | Workspace map families for projects, memories, and personas. | The relevant family's `MAP.md`. |
| `.workspace/Maps/MemoryMap/` | Memory index, guidance, and individual memory files. | The relevant file linked from the [Memory Map](./.workspace/Maps/MemoryMap/MAP.md). |
| `.workspace/Maps/PersonaMap/` | Persona index and individual persona instructions. | The persona file selected in `MAP.md`. |
| `.agents/skills/` | Skills discovered by compatible agent tools, including local helper scripts and links to canonical skill content. | The skill relevant to the request. |
| `.workspace/Skills/` | Canonical content for workspace skills that are also linked under `.agents/skills/`. | The relevant `SKILL.md`. |
| `.workspace/Maps/ProjectMap/MAP.md` | Index of the focused project maps. | Use it after root routing points to an area. |

Projects under `projects/` are local checkouts owned by their own repositories
and ignored by WorkspaceKitchen. Sync is manual and only happens when requested.
See `.workspace/SETUP.md` for first-run setup and
`.workspace/WorkspaceSync.md` for the guarded sync procedure.

## How workspace setup and sync work

`AGENTS.md` is the short entry point. If the profile is missing, the agent asks
before following `.workspace/SETUP.md`. At every session start, it asks whether
the user wants a sync; no repository is pulled without the user's agreement.
On yes, the agent follows `.workspace/WorkspaceSync.md`, checks each Git
working tree and upstream, and uses fast-forward-only pulls. It also checks
that each `.agents/skills/` link points to the matching canonical skill under
`.workspace/Skills/`. Dirty or ambiguous checkouts and unexpected skill paths
are reported and left untouched.

`CHANGELOG.md` records one-time local migrations and notes that normal
reconciliation cannot handle. `.workspace-state` stores only the last processed
changelog ID; it is local and ignored. New setups begin at the latest entry and
do not replay old migrations.

## It keeps private material private

Keep materials in their source repositories and do not duplicate them here.

The [Memory Map](./.workspace/Maps/MemoryMap/MAP.md) indexes version-controlled
memories; the
[memory skill](./.workspace/Skills/workspace_memory_creation/SKILL.md)
covers creating, updating, and storing them safely.

## Agent skills

The canonical skill files live under `.workspace/Skills/`; `.agents/skills/`
contains symlinks so compatible tools can discover them. This overview is just
a human-readable summary—follow the linked `SKILL.md` for the actual guidance.

| Skill | Use it for |
|---|---|
| [`workspace_terminal_command_guidance`](./.workspace/Skills/workspace_terminal_command_guidance/SKILL.md) | Ready-to-run local commands when the agent cannot perform the action directly. |
| [`workspace_changelog`](./.workspace/Skills/workspace_changelog/SKILL.md) | Decide when to add changelog entries and process them during workspace sync or setup. |
| [`workspace_git_conventions`](./.workspace/Skills/workspace_git_conventions/SKILL.md) | Git branches, commits, pull requests, and GitHub workflow. |
| [`workspace_local_llm`](./.workspace/Skills/workspace_local_llm/SKILL.md) | Set up and use local Ollama inference through OpenCode while keeping cloud providers intact. |
| [`workspace_opencode_pairing`](./.workspace/Skills/workspace_opencode_pairing/SKILL.md) | OpenCode mobile pairing guidance. |
| [`workspace_map_creation`](./.workspace/Skills/workspace_map_creation/SKILL.md) | Create and maintain workspace map families and their routing. |
| [`workspace_memory_creation`](./.workspace/Skills/workspace_memory_creation/SKILL.md) | Create, update, and safely store memories. |
| [`workspace_persona_creation`](./.workspace/Skills/workspace_persona_creation/SKILL.md) | Create and maintain named personas and their activation routing. |
| [`workspace_project_setup`](./.workspace/Skills/workspace_project_setup/SKILL.md) | Add and register project checkouts under `projects/`, including their workspace maps and sync guidance. |
| [`workspace_documentation_setup`](./.workspace/Skills/workspace_documentation_setup/SKILL.md) | Add local guides that route to authoritative remote sources under `documentation/`. |
| [`workspace_skill_troubleshooting`](./.workspace/Skills/workspace_skill_troubleshooting/SKILL.md) | Report skill failures and troubleshoot or update procedures with user consent. |
| [`workspace_skill_creation`](./.workspace/Skills/workspace_skill_creation/SKILL.md) | Create and maintain skills using WorkspaceKitchen's structure and registration. |

Manual sync checks the discoverable links; it does not install global or
external skill catalogues.

## Git and pull requests

Branch, commit, and PR conventions are documented in
[`workspace_git_conventions`](./.workspace/Skills/workspace_git_conventions/SKILL.md).
In short, each work item gets a three-digit counter, and the same counter is
used by its branch, commits, and PR title. There are no Jira tickets or
`Minor/` prefixes here.

## Repository layout

```text
WorkspaceKitchen/
├── AGENTS.md                  workspace rules and routing
├── CLAUDE.md                  pointer to AGENTS.md
├── README.md                  this overview
├── user-profile.md            user's role and personal-work preferences
├── projects/                  ignored local project checkouts
├── documentation/<topic>/     source guides and remote links
├── .agents/skills/            skills discovered by agent tools
├── CHANGELOG.md               one-time workspace migrations and notes
└── .workspace/
    ├── SETUP.md               confirmed first-run setup
    ├── WorkspaceSync.md       explicit, manual sync source of truth
    ├── Maps/                  workspace map families
    │   ├── ProjectMap/        map index for projects/ areas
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

Local-only state: `.workspace-state` holds the changelog pointer.

## Improving it

Keep the root `AGENTS.md` short. Put detailed project instructions in their
canonical project files, and update pointers when a project moves or an area is
added. Do not copy the same detailed information into maps or the README. For
Git workflow changes, edit the canonical skill in
`.workspace/Skills/workspace_git_conventions/`; its `.agents/skills/` symlink
provides discovery.

The `projects/` directory is ignored by WorkspaceKitchen. Clone or sync a project
there only when explicitly requested; see `.workspace/WorkspaceSync.md`.
