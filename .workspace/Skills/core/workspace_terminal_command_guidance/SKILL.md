---
name: workspace_terminal_command_guidance
description: |
  Use whenever the user needs a ready-to-run terminal command or script to
  perform an action they must run locally because the agent cannot do it
  directly. First check whether available tools can complete the action; do
  not use this skill to offload work that the agent can perform. Use it for
  local actions involving files, settings, devices, accounts, or credentials.
---

# Copy-and-run terminal commands

When a user asks for an action the agent cannot complete directly, prefer a
ready-to-run terminal command that lets the user perform the action locally.
The goal is to make the user's part copy, paste, and execute, with any
needed interactive input handled by the command itself.

## Before writing a command

- First check whether the action can be completed directly with available
  tools. Do not shift work to the user just because a command is convenient.
- Identify the exact operation, target, prerequisites, and likely side
  effects.
- Keep the command scoped to the requested target. Preserve unrelated
  settings and data.
- For an ambiguous target, missing prerequisite, or consequential action,
  clarify or explain the choice before producing a command.
- Never ask the user to paste passwords, API keys, OAuth secrets, tokens, or
  other credentials into chat.

## Command design

- Prefer one complete command or script the user can copy and run in one go.
- Prompt for sensitive values at runtime using a hidden-input mechanism:
  Python's `getpass`, `read -rs` in bash or zsh, or
  `Read-Host -AsSecureString` in PowerShell. Do not put secrets in command
  arguments, shell history, environment assignments shown in the command, or
  output. If the target tool only accepts a secret as an argument or
  environment variable, stop and offer a safer route such as a config file
  or stdin.
- Keep credentials out of generated scripts and logs. If a credential must
  be persisted, say exactly where it will be stored, create it with mode 600
  (for example `umask 077` before writing, or `chmod 600` right after), and
  state the path and mode in the explanation.
- Preserve existing configuration. Parse and update only the requested keys;
  do not replace an entire config file with a minimal example. If the file
  format cannot be safely handled, fail without writing and tell the user.
- Avoid destructive commands and broad filesystem changes. For deletion,
  replacement, permission changes, or other irreversible effects, require
  explicit user approval and add a confirmation step where practical.
- Make the command fail clearly before making changes when required input or
  prerequisites are missing.
- Do not include fake values in a way that suggests the user should edit the
  command source unless that is genuinely the safest, simplest option.

## How to present it

1. Briefly explain what the command changes and any important side effect,
   especially where credentials will be stored.
2. Provide the complete command in one code block.
3. Explain any interactive prompts, including whether input is hidden.
4. Give the next step to verify or complete the operation.
5. If the command fails, ask for the error output with secrets and personal
   information removed.

Do not claim the action succeeded just because the user has the command.
Wait for them to run it and report the result, or verify through an
available tool.
