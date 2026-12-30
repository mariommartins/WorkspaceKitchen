---
name: workspace_opencode_pairing
description: Pair the OpenCode mobile app with a personal or company desktop. For personal desktops, direct the user to OpenCode’s default pairing flow. For company desktops affected by Zscaler, use the documented LAN pairing and troubleshooting workflow. Trigger on pairing requests, reconnect failures, OpenTunnel errors, or questions about switching networks.
---

# OpenCode Mobile Pairing

## Choose the desktop environment first

Ask whether the desktop is personal or company-managed if the context is not
clear. Do not apply company network assumptions to a personal computer.

### Personal desktop

Follow OpenCode's default mobile pairing flow in the official documentation:
[OpenCode pairing docs](https://opencode.ai/docs). Do not apply the company
LAN-binding, Zscaler, DNS, IT-request, or keep-awake procedures below to a
personal desktop. If the default path fails, follow OpenCode's current
troubleshooting guidance rather than guessing at network changes.

### Company desktop

Use the company-specific workflow below. It assumes Zscaler may block the
OpenCode remote tunnel. Confirm the current network and desktop before running
commands; old addresses and observations are not proof of current state. The
company workflow below may contain organization-specific procedures. Use it
only on a company desktop.

## Company desktop procedure

The following operational guidance applies only to company-managed desktops:

- The whole team runs Zscaler Client Connector. Zscaler blocks `opentunnel.xyz` (OpenCode's tunnel relay service), so `opencode pair --remote` always fails on the corporate network until IT allowlists the domain. LAN pairing (section 2) is the working path today.
- Phones are Android or iOS. Desktops are mostly macOS, with Linux and Windows possible. This skill is Mac-first because that is the fleet standard and the validated path; section 6 has the Linux/Windows deltas.

### Resolve the CLI before anything else

The desktop app starts the background service from its own bundled CLI, not from `PATH`. A Homebrew `opencode` is a separate install and can be an older release (observed Dec 2026: bundled `2.4.3` vs Homebrew `2.0.25`). Pairing with the mismatched binary is unvalidated, so resolve the one that is actually serving and use `"$CLI"` for every command in this skill:

```bash
CLI=$(ps -ww -eo command | sed -n 's#^\(.*/opencode-cli\) serve --service.*#\1#p' | head -1)
[ -x "$CLI" ] || CLI=$(ls -d "$HOME/Library/Application Support/ai.opencode.desktop/cli"/*/opencode-cli 2>/dev/null | sort -V | tail -1)
echo "$CLI"   # expect .../ai.opencode.desktop/cli/<version>-<arch>/opencode-cli
```

If the resolved path differs from the running service, prefer the service's own path — that is the binary the app is actually talking to.

## Helping non-technical users

Many people using this workspace are not engineers (QAs, designers, managers). When the user is not technical, adjust how you work, not just what you say:

- Do every step yourself instead of handing over a command list. All of section 2 can be run by the agent, including the hostname change, link extraction, and QR generation. Only fall back to "run this in a terminal" when you have no shell access at all.
- The only steps that genuinely need the user are physical ones: putting the phone on the same Wi-Fi, tapping Allow on the macOS firewall dialog, enabling Local Network on iOS, scanning the QR code shown on the desktop, and typing their password if a sudo prompt appears.
- Explain what is happening in plain words, one short sentence per step, and say upfront that the session will blink once when the service restarts, so they do not think something broke.
- Do not ask the user to validate anything in the phone browser during the normal flow. Verify reachability from the desktop yourself, then show them the QR code. Use the phone browser check only as a troubleshooting step after pairing fails.

## 1. Diagnose which failure you have

`opencode pair --remote` creates a tunnel via `https://opentunnel.xyz/api/tunnel`. There are two distinct failure modes, and the fix differs, so check which one applies before changing anything.

**DNS failure:** `getaddrinfo ENOTFOUND opentunnel.xyz`. The corporate VPN DNS servers (100.64.0.x) are the only entries in `/etc/resolv.conf`, and the OpenCode CLI (Bun runtime) reads that file directly instead of using macOS scoped DNS. When the VPN DNS does not answer, resolution fails even though normal browsing works.

**Zscaler block:** `Decode error (403 POST https://opentunnel.xyz/api/tunnel)`. The 403 comes from Zscaler itself, not from the tunnel service. Confirm with:

```bash
curl -sv -X POST https://opentunnel.xyz/api/tunnel 2>&1 | grep -i "server:"
# Server: Zscaler/6.2  -> policy block, section 4 documents the allowlist and why the team avoids it
```

**Not a `--remote` failure at all.** "The app cannot connect to server N" after a network change is almost always a stale address, not a tunnel problem. Go to section 3 before touching anything.

## 2. The working path: LAN pairing

Use when the phone and the Mac are on the same network — home Wi-Fi, a phone hotspot, or any other non-office network. Section 3 covers the re-pair flow for a changed address, the sleep caveat, hotspots, and the office.

1. Bind the background service to all interfaces:

   ```bash
   "$CLI" service set hostname 0.0.0.0
   ```

   This restarts the service. Running it in the foreground from inside an OpenCode session kills the session mid-command and the setting does not persist. A plain `nohup ... &` is NOT enough either: the restart kills the session's whole shell process tree before the CLI finishes writing the setting, so the tool call aborts and the hostname stays at `127.0.0.1` (observed on macOS, Dec 2026). What works is delaying the restart until after the current tool call has returned — arm a detached time bomb and get out of the blast radius:

   ```bash
   nohup sh -c "sleep 4; '$CLI' service set hostname 0.0.0.0 >/tmp/opencode-service-set.log 2>&1" >/dev/null 2>&1 &!
   ```

   - `sleep 4` lets the current tool call finish before the restart fires.
   - `&!` disowns the job (zsh, the macOS default shell). Do not reach for `setsid` — it does not exist on stock macOS.
   - `$CLI` is interpolated into the detached command on purpose: the background shell does not inherit the variable.
   - Warn the user first that the session will restart for a moment.

   Expect exactly one "server restarted" interruption right after this. That is success, not failure — do not retry the command, just continue and verify afterwards (a needless second run triggers a second restart). Note that `service get hostname` prints the bare value while `service status` prints the full URL:

   ```bash
   "$CLI" service get hostname            # expect: 0.0.0.0
   "$CLI" service status                  # note the port, e.g. http://0.0.0.0:49374
   lsof -nP -iTCP:<port> -sTCP:LISTEN     # expect: *:<port> (LISTEN)
   ```

   If the hostname is already `0.0.0.0`, skip this step entirely — there is nothing to change and no restart to trigger.

2. Verify the service from the desktop, without asking the user to test anything on the phone:

   ```bash
   iface=$(route -n get default | awk '/interface/{print $2; exit}')
   ip=$(ipconfig getifaddr "$iface")
   port=$("$CLI" service status | sed -E 's/.*:([0-9]+)$/\1/')
   curl -sS -o /dev/null --max-time 5 "http://$ip:$port"
   ```

   If `en0` has no address (Ethernet dock, or Wi-Fi on another interface), the default-route lookup above finds the right interface automatically. Any HTTP response from the LAN IP means the desktop listener is reachable locally. A timeout means the Mac itself is not listening correctly yet; fix that before involving the user.

3. Run `"$CLI" pair` (without `--remote`). It prints one-time links that expire in 5 minutes. Capture the output instead of printing it into the chat, extract only the link matching the Mac's LAN IP, and generate a fresh QR code from that link. The QR code printed by `pair` may encode the first link in the list (often `127.0.0.1`), so do not use it. The `100.64.x.x` address is the corporate VPN/Zscaler tunnel interface, which a phone on normal Wi-Fi cannot reach.

   ```bash
   dir=$(mktemp -d "${TMPDIR:-/tmp}/opencode-pair.XXXXXX")   # private 0700 dir with an unpredictable name
   out="$dir/pair-output.txt"
   qr="$dir/pair-qr.png"
   iface=$(route -n get default | awk '/interface/{print $2; exit}')   # recompute: shell state does not persist between steps
   ip=$(ipconfig getifaddr "$iface")
   "$CLI" pair > "$out" 2>&1
   link=$(grep -Eo "http://$ip:[0-9]+/[^[:space:]]+" "$out" | head -1)
   if [ -z "$link" ]; then echo 'No LAN pairing link found'; exit 1; fi
   npx --yes qrcode@1.5.4 -o "$qr" -t png -w 512 "$link"
   open "$qr"
   ```

   The `mktemp -d` directory matters: it is private (0700) and unpredictable, so no other local user can read the token or pre-create a symlink at the path. Pin the QR generator version so the corporate machine does not run whatever npx happens to fetch. The token appears briefly in the qrcode process arguments, visible in a local process listing for about a second; acceptable here because the link is single-use, expires in 5 minutes, and never leaves a single-user machine.

   Tell the user to scan the QR code opened on the desktop with the OpenCode mobile app. Do not paste the link or token into the chat, a ticket, or an external QR-code website. If `npx --yes qrcode@1.5.4` fails, open a local text/HTML file containing the link on the desktop and ask the user to enter it in the app manually.

   The link expires in 5 minutes and is single-use. If the user does not scan in time, do not reuse it — regenerate.

4. The phone must be on the same Wi-Fi. Accept the macOS firewall prompt if it appears. On iOS also check Settings → OpenCode → Local Network: iOS blocks apps from reaching LAN IPs until this permission is granted, and a denied or missed prompt fails silently, which looks exactly like a dead server.

5. After the user reports success, after the link expires, and after any failed attempt, remove only the exact temporary pairing directory created in step 3. Keep its path from that run and remove that path explicitly; do not use a wildcard or delete unrelated pairing directories. If you cannot identify the exact path, leave it in place and tell the user rather than guessing:

    ```bash
    rm -rf "/exact/path/printed-or-retained-from-step-3"
    ```

6. Keep the `0.0.0.0` binding only on networks you trust (home, your own phone hotspot, a trusted private network). The listener is password-protected, but on public Wi-Fi it is still an open door worth closing: run `"$CLI" service unset hostname` before joining one and set the hostname again when you are back on a trusted network. Do not unbind right after pairing, though: the phone app keeps talking to the Mac over the LAN, so the binding must stay up for as long as you use the app. Be aware the binding is set once and then persists across every network the Mac later joins — nothing resets it — so it is live in cafés and airports too unless you unbind.

7. Start the keep-awake, so the Mac does not idle-sleep out from under the pairing:

   ```bash
   SKILLDIR="$PWD/.workspace/Skills/core/workspace_opencode_pairing"   # run from the workspace root
   pgrep -f 'pairing-keepawake\.sh( [0-9]+)?$' >/dev/null || \
     nohup "$SKILLDIR/scripts/pairing-keepawake.sh" >/dev/null 2>&1 &!
   ```

   The guard is anchored to the end of the command line deliberately: a plain `pgrep -f pairing-keepawake.sh` also matches the invoking shell, whose own command line contains that string, so the launch would be skipped. The bracket idiom (`[p]airing-keepawake.sh`) does not help here for the same reason — the launcher line itself contains the literal script path. `&!` is zsh; on bash end the line with `& disown` instead (section 6). State changes are appended to `~/.local/share/opencode/pairing-keepawake.log`, so "is the keep-awake actually holding?" has an answer instead of a guess.

   macOS idle-sleeps a laptop after 10 minutes on **both** AC and battery, and a sleeping Mac is unreachable no matter how correct the pairing is. `scripts/pairing-keepawake.sh` holds sleep off while on AC power, and for 30 minutes on battery. On battery the countdown restarts whenever session activity is written, so working through the app keeps the Mac awake and only a full idle gap of the grace lets it sleep; plugging back in re-holds it, so no re-pair is needed. The activity signal is any session write, not only messages from the phone — the server records no client addresses, so the two cannot be told apart. Pass a different grace in seconds as the first argument. Start it **after** step 1, never before — step 1 can restart the service and kill the shell tree. The `pgrep` guard makes a repeat run a no-op rather than stacking assertions.

   The trigger is the pairing request, not the session: do not install this as a login item and do not run it unprompted. It is scoped to "the user just asked for the app to work".

### Troubleshooting after a failed scan

Only if scanning the generated QR fails, ask the user to open `http://<mac-ip>:<port>` in the phone browser. Any HTTP response — a login page, 401, or the OpenCode web UI — means the phone can reach the Mac. A timeout means wrong Wi-Fi, a firewall prompt that was not accepted, iOS Local Network denial, or office client isolation. Do not use this as a pre-pairing validation step for every user.

## 3. Moving between networks

The app keeps one server entry per address and labels it after that address, so `192.168.68.59` shows up in the app as "server 59". That is the source of most confusion when returning to a network: the stored entry still points at the old address, so the app looks broken when only its target is stale.

### 3.1 Why returning to a network breaks

- Pairing credentials persist in the app. What moves is the Mac's IP.
- **Same address on return → nothing to do.** The stored entry still matches and the app reconnects on its own.
- **New address on return → a fresh pairing link is required.** Expected, not a failure. This is exactly what happens when the router's DHCP lease moves the Mac from `.59` to `.65` while you are away: the app keeps dialling `.59`.
- The port and the service password survive service restarts (verified Dec 2026: the service restarted, kept port `49374`, and kept the same password in `~/.config/opencode/service.json`). The IP is the only part that drifts.
- Each address leaves a dead entry behind in the app. Delete the old ones so the list does not fill with unreachable servers.
- **Sleep is the other cause, and it looks identical from the phone.** A sleeping Mac is unreachable regardless of address. Tell the two apart in three commands: compare the Mac's LAN IP with the entry the app stores, check `pmset -g log | grep -i "Entering Sleep"` for a recent sleep, and confirm the service is still listening. If the address matches and the Mac slept, do **not** re-pair — start the keep-awake (section 2 step 7) instead.

### 3.2 Re-pair on a changed address (the default flow)

Regenerating the QR code is the fix, and it is what to reach for first — no diagnosis, no investigation. Run the section 2 step 3 block unchanged: it re-detects the current LAN IP, so it is already correct on any network.

- **Check the network is trusted before pairing.** The `0.0.0.0` binding persists from whatever network set it, so finding it already bound on a café network may just be left over from home — "already bound" is not "already safe". If the current network is not one you trust (home, your own hotspot, a trusted private network), do not pair: run `"$CLI" service unset hostname` and tell the user why. Section 2 step 6 states the same rule for the binding itself.
- Skip section 2 step 1 when `service get hostname` already reports `0.0.0.0`. There is nothing to change and no restart to trigger.
- The block produces a fresh single-use link that expires in 5 minutes. If the user does not scan in time, generate a new one; never reuse an expired link.
- Afterwards, delete the superseded entry in the app so the server list does not fill with unreachable addresses.

This flow needs nothing from the router and nothing from the user's Wi-Fi settings, which is why it is the default.

### 3.3 Phone hotspot

A phone hotspot is an ordinary LAN and LAN pairing works over it. Expect it to work with no special steps:

- Turn the hotspot on and join it from the Mac over **Wi-Fi**, not USB or Bluetooth — those give no LAN address the phone's app can dial.
- The phone is the DHCP server, so the Mac gets an address on the phone's subnet (iOS `172.20.10.x`, Android typically `192.168.43.x`). The section 2 flow works unchanged, including the default-route lookup.
- Hotspot addresses are usually stable across sessions, so a hotspot pairing often keeps working without a re-pair.
- You cannot reserve an address on a hotspot, and it is not needed.
- If the `0.0.0.0` binding is ever restricted to trusted networks, a hotspot must count as trusted or pairing there will fail.

### 3.4 Office Wi-Fi

- Office Wi-Fi is not a pairing target. You do not administer its DHCP server, and client isolation usually blocks device-to-device traffic outright.
- If a post-failure phone browser check times out in the office, LAN pairing cannot work there. Section 4 describes the only alternative, and why the team has chosen not to use it.

## 4. Remote pairing from anywhere: the Zscaler allowlist

**Team decision (Dec 2026): do not pursue this.** `--remote` publishes the desktop server to the internet through OpenTunnel, so anyone who reaches it lands on an OpenCode instance with access to the workspace. The allowlist below is documented for completeness only. Prefer LAN pairing and section 3.

If it is ever revisited, this is the only way to make `opencode pair --remote` (pairing from any network, including mobile data) work.

- File an **ITOPS Service Request, type "Access Request"**, via the IT help portal or the company IT help channel.
- Process reference: internal IT runbooks for Zscaler URL allowlisting and access-request triage.
- Include in the request:
  - URL: `opentunnel.xyz` (HTTPS 443, API endpoint `/api/tunnel`)
  - Error evidence: HTTP 403 "Website blocked", response header `Server: Zscaler/6.2`
  - Business justification: OpenCode is a company-approved dev tool and `opentunnel.xyz` is its official tunnel relay (docs: https://opencode.ai/docs)
  - Impact: every engineer using OpenCode mobile pairing away from their LAN
- External URLs go through a Networking review before being allowlisted. Expect questions about the tunnel nature of the service.
- After the allowlist lands: disconnect and reconnect the Zscaler client to refresh policy, then retry `opencode pair --remote`.

## 5. DNS workaround (only for the ENOTFOUND failure)

Temporary, sudo required. Guard the append so re-running it does not duplicate the entry, and anchor the match to an actual hosts entry so a commented-out mention of the domain does not fool it:

```bash
grep -qE '^[0-9.]+[[:space:]]+opentunnel\.xyz([[:space:]]|$)' /etc/hosts || echo "104.26.8.177  opentunnel.xyz" | sudo tee -a /etc/hosts
```

Flush DNS afterwards: on macOS run `sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder`; on Linux use your resolver's flush, e.g. `sudo resolvectl flush-caches` with systemd-resolved.

This fixes only DNS resolution. The Zscaler 403 still blocks the tunnel, so on the corporate network this alone does not enable `--remote`.

Remove it once VPN DNS works again, because a stale IP breaks pairing if the service moves. This command is portable (`-i.bak` keeps a backup and works with both BSD and GNU sed):

```bash
sudo sed -i.bak -E '/^[0-9.]+[[:space:]]+opentunnel\.xyz([[:space:]]|$)/d' /etc/hosts
```

Flush DNS again as above. The IP in the entry resolved for `opentunnel.xyz` as of December 2026; if the entry stops working, re-resolve the domain off-VPN and update it.

## 6. Linux and Windows notes

The flow in sections 1 to 3 (CLI resolution, service hostname, LAN link extraction, locally generated QR code, optional post-failure phone checks, network changes) is identical across platforms. Only these commands differ.

- **Resolving the CLI:** the `ps`-based resolver in the header is portable. The fallback glob path is macOS-only; on Linux/Windows find the desktop app's bundled `opencode-cli` under its install directory instead.
- **Linux:** Interface with the default route via `ip route show default | awk '{print $5; exit}'`, then read its address with `ip -4 addr show <iface>`. The step 1 delayed-restart line uses zsh syntax (`&!`); on bash keep the same `nohup sh -c 'sleep 4; ...'` form but end it with `& disown` instead of `&!`. Listening check via `ss -ltnp | grep <port>` instead of `lsof`. Open the generated QR with `xdg-open <file>` instead of `open <file>`. DNS flush depends on the resolver, e.g. `sudo resolvectl flush-caches` with systemd-resolved. No macOS-style app firewall prompt, but check ufw/firewalld if the post-failure phone check times out. The hosts file is also `/etc/hosts`; section 5 applies, using the Linux DNS flush shown there.
- **Windows:** The step 1 delayed-restart recipe is Unix-shell only; run the resolved `"$CLI"` with `service set hostname 0.0.0.0` in a plain terminal instead, resolving it as in the header rather than using the bare `opencode` on `PATH`, which can be an older release. LAN IP via `ipconfig`. Listening check via `netstat -ano | findstr <port>` instead of `lsof`. Open the generated QR with `start <file>` instead of `open <file>`. Allow the Windows Defender firewall prompt for opencode. Flush DNS with `ipconfig /flushdns`. The hosts file lives at `C:\Windows\System32\drivers\etc\hosts`; edit it with an elevated editor (Notepad as administrator) instead of the section 5 shell commands.

## 7. Security notes

- The service on `0.0.0.0:<port>` is password-protected. To lock it back to localhost when mobile pairing is no longer needed: `"$CLI" service unset hostname`.
- Never run `opencode pair --remote`. It exposes the desktop server to the internet; see section 4 for the team's decision.
- Pairing links carry a one-time token. Never share them, and never paste one into a ticket or chat.
- Treat generated QR codes as sensitive too: they encode the same token. Generate them locally, show them only on the user's desktop, never upload them to an external QR service, and delete temporary pairing output/QR files after success or expiry.
- When diagnosing, read only what you need: `service get hostname`, `service status`, and the LAN IP. `~/.config/opencode/service.json` holds the service password and `~/.local/share/opencode/opencode.db` holds credentials — do not print their contents into a chat or transcript.
