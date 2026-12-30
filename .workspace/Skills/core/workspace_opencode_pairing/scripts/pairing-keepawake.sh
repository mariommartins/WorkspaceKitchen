#!/bin/sh
# pairing-keepawake.sh — keep the Mac reachable for the OpenCode mobile app.
#
# Started when an agent sets up pairing (section 2 step 7 of SKILL.md).
#
#   * On AC power: holds sleep off indefinitely.
#   * On battery: holds sleep off for a grace period, and restarts that countdown
#     whenever session activity is written, so working through the app keeps the
#     Mac awake. Once the grace elapses with no activity, it releases the
#     assertion and keeps watching; plugging back in re-holds it.
#
# Usage: pairing-keepawake.sh [battery-grace-seconds]   (default: 1800)
#
# State changes are appended to $LOG so that a silent failure is visible: read it
# to answer "is the keep-awake actually holding?". While released the script
# holds nothing, so an unplugged, idle Mac still sleeps.

GRACE="${1:-1800}"
POLL="${KEEPAWAKE_POLL:-30}"
DB="$HOME/.local/share/opencode/opencode.db"
LOG="${KEEPAWAKE_LOG:-$HOME/.local/share/opencode/pairing-keepawake.log}"

idle_since=$(date +%s)
last_activity=""
state=""

log() { printf '%s %s\n' "$(date '+%Y-%m-%dT%H:%M:%S%z')" "$*" >>"$LOG" 2>/dev/null; }

# Log transitions only, so the file stays small and readable.
set_state() {
  [ "$state" = "$1" ] && return 0
  state="$1"
  log "$1"
}

# Newest session activity, in epoch ms. session_message covers new messages and
# session_part covers generation in between; both tables are small and
# session_message.time_created is indexed. This counts any session activity, not
# only messages from the phone: the server does not record client addresses, so
# the two cannot be told apart. Any activity means the Mac is in use, which is
# when it should stay awake anyway.
activity() {
  sqlite3 "$DB" "select ifnull(max(t),0) from (select max(time_created) t from session_message union all select max(time_updated) from session_part);" 2>/dev/null
}

# Is our caffeinate actually holding? Derived from the live process tree rather
# than a remembered PID, so a start that failed and a child that died are both
# detected and the next loop re-creates the assertion. Every child is checked
# because a dead one lingers as a zombie until the script exits, and a zombie
# holds nothing.
holding() {
  for pid in $(pgrep -P $$ -x caffeinate 2>/dev/null); do
    case "$(ps -o state= -p "$pid" 2>/dev/null)" in
      "" | Z*) : ;;
      *) return 0 ;;
    esac
  done
  return 1
}

hold() {
  holding && return 0
  # -i prevents idle system sleep on any power source; -s adds the system-sleep
  # assertion, which macOS only honours on AC. Neither touches the display.
  # -w $$ makes caffeinate exit on its own if this script dies, so a killed or
  # crashed script can never leave a stray sleep assertion behind.
  caffeinate -i -s -w $$ >/dev/null 2>&1 &
}

release() {
  pkill -P $$ -x caffeinate 2>/dev/null
  wait 2>/dev/null
  return 0
}

cleanup() {
  [ -n "${cleaned:-}" ] && return 0
  cleaned=1
  release
  log "exiting"
}

# EXIT runs cleanup without calling exit; a signal must also terminate the shell,
# otherwise the handler returns and the loop carries on.
trap cleanup EXIT
trap 'cleanup; exit 0' INT TERM HUP

last_activity=$(activity)
log "started (grace ${GRACE}s, poll ${POLL}s, pid $$)"

while :; do
  current=$(activity)
  if [ -n "$current" ] && [ "$current" != "$last_activity" ]; then
    last_activity="$current"
    idle_since=$(date +%s)
  fi

  if pmset -g batt 2>/dev/null | head -1 | grep -q "Battery Power"; then
    if [ $(( $(date +%s) - idle_since )) -ge "$GRACE" ]; then
      release
      set_state "released (battery idle beyond ${GRACE}s)"
    else
      hold
      set_state "holding (battery, within ${GRACE}s grace)"
    fi
  else
    idle_since=$(date +%s)
    hold
    set_state "holding (AC)"
  fi

  sleep "$POLL"
done
