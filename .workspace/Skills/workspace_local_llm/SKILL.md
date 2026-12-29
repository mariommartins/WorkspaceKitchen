---
name: workspace_local_llm
description: Set up and operate a local Ollama model through OpenCode while keeping existing cloud providers intact. Use whenever the user asks about Ollama, local LLMs, offline model use, adding a local model to OpenCode, starting or stopping Ollama, or checking whether local inference is working.
---

# WorkspaceKitchen Local LLM

Help the user use local inference as an optional OpenCode provider. Prefer
OpenCode's built-in Ollama provider and Ollama's localhost API. Do not replace
cloud providers or make a local model the default unless the user specifically
asks.

## Safety and scope

- Inspect the current install, server, models, OpenCode version, and config
  before changing anything. Reuse an existing installation and model.
- Ask for approval before installing software, downloading model weights,
  changing OpenCode configuration, or making persistent startup changes.
- On a managed device, flag the management policy and ask whether this use is
  approved. Never bypass MDM, endpoint controls, admin restrictions, or network
  policy. A personal-use intent is not permission to bypass those controls.
- Keep inference bound to `127.0.0.1`. Do not expose Ollama to a LAN or public
  interface.
- Never send personal memories, private files, or prompts to a cloud model while
  testing local inference. Verify the selected model/provider before loading
  personal context. Test with synthetic temporary files first.
- Don't claim OpenCode is fully network-silent just because model inference is
  local. Plugins, MCP tools, provider discovery, and other integrations may
  still use the network. For an offline test, ask the user to disconnect
  manually; do not change network settings.
- Preserve the user's OpenCode config and cloud provider entries. Make the
  smallest additive change, create a backup first, and never change the default
  model unless explicitly asked.
- Never remove downloaded models or app files unless the user explicitly asks.

## Inspect before setup or operation

On macOS, check:

```bash
command -v ollama
ollama --version
ollama list
curl --silent --show-error --max-time 2 http://127.0.0.1:11434/api/version
```

If `ollama` is not on `PATH`, check the official app locations and its bundled
CLI:

```text
/Applications/Ollama.app/Contents/Resources/ollama
~/Applications/Ollama.app/Contents/Resources/ollama
```

Use the existing executable directly rather than creating a privileged symlink.
Check the OpenCode version and summarize provider IDs without printing API keys
or other credentials. If the machine may be managed, check enrollment status
without changing it. Check available disk and memory before recommending a
download or context size.

## Choose and install a model

For WorkspaceKitchen's general assistant and reasoning use, start with **`gpt-oss:20b`**
when the current machine has enough memory headroom. It is the initial
recommendation, not a guarantee that it fits every device. Verify the current
tag, download size, and documented capabilities in the official Ollama Library
before pulling it. Do not assume model sizes or tags remain unchanged.

There is currently no approved alternate or uncensored roleplay model. Two
tested Qwen candidates, `qwen3.5:9b` and
`R4C3R/qwen3-8b-heretic:q4_k_m`, did not meet the user's uncensored roleplay
needs and were removed. Don't recommend them as replacements. Before
recommending another roleplay model, verify its current model card, context,
template compatibility, and actual behavior through OpenCode; ask before
downloading.

If Ollama is absent and setup is requested:

1. Confirm the user approves installing the official Ollama macOS app and
   downloading the chosen model. On a managed Mac, stop if authorization is
   unclear.
2. Use the official installer from `ollama.com/download`. A user-level
   `~/Applications/Ollama.app` install is an option when permitted and avoids
   requiring admin access. Verify the app signature/notarization when practical.
   If macOS or MDM blocks it, stop and report the restriction.
3. Start the server on loopback, then pull only the approved model:

   ```bash
   "$OLLAMA" pull gpt-oss:20b
   ```

4. Verify with `"$OLLAMA" list` and
   `GET http://127.0.0.1:11434/api/tags`.

Do not install Homebrew or use `sudo` as a workaround for a blocked install.

## Configure OpenCode without replacing providers

OpenCode has a built-in `ollama` provider and normally discovers local models
from `http://127.0.0.1:11434`. First verify the local API and try selecting the
model with the built-in provider:

```bash
opencode run --model ollama/gpt-oss:20b "Reply with: local model ready"
```

If the user's config has an explicit `enabled_providers` allowlist and Ollama
is missing, explain the minimal additive change, ask approval, back up the
config, and add only `ollama` to the allowlist. Preserve all existing provider
entries and the cloud default. Do not rewrite a legacy `provider` config into a
new schema just to add Ollama.

If the installed OpenCode version still cannot select or discover the model,
check that version's current official docs and logs. Only propose an explicit
OpenAI-compatible Ollama model entry as a fallback if built-in discovery is
unavailable; ask before editing. Do not introduce a separate provider
abstraction or guess configuration fields.

When the local model appears in OpenCode's model selector, choose the requested
installed Ollama model. Use `ollama/gpt-oss:20b` for general assistant work. For
a one-off CLI run:

```bash
opencode run --model 'ollama/gpt-oss:20b' "Your prompt"
```

If the CLI accepts the model but the selector doesn't list it, report that
distinction and follow the discovery fallback above. Cloud providers remain
available and unchanged.

Check that the model's available context can hold the full OpenCode prompt
before using it. One local Build request needed 11,773 tokens while Ollama had
8,192 available, so it failed before generation. Don't infer roleplay
suitability from a smoke-test pass. Increase context only after inspecting
memory pressure and swap.

## Context and memory use

Start conservatively, normally at 4K context, then test actual use before
increasing it. On Ollama, set the context for the server process with
`OLLAMA_CONTEXT_LENGTH`; don't persist a machine-wide value unless asked.
Measure using:

```bash
ollama ps
memory_pressure
sysctl vm.swapusage
```

`ollama ps` reports allocated model size, processor placement, and active
context. Increase in small steps only if the model remains responsive and the
system has adequate memory headroom without significant new swap pressure. If
OpenCode's skills or tool descriptions exceed the usable context, report the
limitation instead of silently truncating data or increasing context until the
machine is under pressure.

## Start Ollama when asked

First check whether port 11434 is already serving Ollama. Don't start a second
server. Resolve the executable from `PATH` or the installed app path above.
Choose a context value based on the inspection and prior measurements, then
start a foreground process with cloud features disabled. Resolve the executable
without changing `PATH` or creating a symlink:

```bash
OLLAMA="$(command -v ollama 2>/dev/null || true)"
if [ -z "$OLLAMA" ]; then
  for candidate in \
    "/Applications/Ollama.app/Contents/Resources/ollama" \
    "$HOME/Applications/Ollama.app/Contents/Resources/ollama"; do
    if [ -x "$candidate" ]; then OLLAMA="$candidate"; break; fi
  done
fi
```

If `OLLAMA` is still empty, stop and report that the executable was not found.
Then run:

```bash
OLLAMA_HOST=127.0.0.1:11434 \
OLLAMA_CONTEXT_LENGTH=<measured-context> \
OLLAMA_NO_CLOUD=1 \
"$OLLAMA" serve
```

Tell the user to leave that Terminal open while using OpenCode. Starting this
command does not configure automatic startup. Do not add a login item or
persistent `launchctl` setting unless asked.

## Stop Ollama when asked

Clarify whether the user wants to unload the model or stop the server:

- To unload the model and free its memory while leaving the API server running:

  ```bash
  "$OLLAMA" stop '<installed-model-tag>'
  ```

- If the server was started in a foreground Terminal, stop it with **Ctrl+C**.
- If this agent started it as a background process, identify the exact PID and
  command first, then send `TERM` only to that verified Ollama server process.
  Never use a broad `pkill`, and don't stop a server that may belong to another
  user or service without confirmation.

Stopping the server does not delete the app, model weights, or OpenCode
configuration.

## Verify workflows

Use the selected `ollama/...` model explicitly in every test. Start with a
simple English prompt, a Brazilian Portuguese prompt, and a multi-step
instruction. Then test a synthetic temporary file with a safe read and edit,
and verify the result independently.

Test skill discovery using a relevant local WorkspaceKitchen skill. Only test memory
retrieval after confirming the request is going to the local model; do not send
memory contents to a cloud provider. Check OpenCode logs for invalid tool names
or failed calls. If the model invents unavailable tools or cannot safely
complete local edits, report that honestly and do not claim tool workflows are
verified. Keep cloud as an explicit fallback, not an automatic silent switch.

For offline verification, ask the user to disconnect manually and then test a
fresh local chat and local-file workflow. Explain that web search, remote MCP,
cloud providers, and downloads need network access. Don't infer that every
OpenCode plugin or background component is offline just because the local
completion succeeds.

## Official references

- Ollama macOS install: <https://docs.ollama.com/macos>
- Ollama context length: <https://docs.ollama.com/context-length>
- Ollama local FAQ and loopback/cloud settings:
  <https://docs.ollama.com/faq>
- OpenCode models and local Ollama: <https://opencode.ai/docs/models/>
- OpenCode providers: <https://opencode.ai/docs/providers/>
