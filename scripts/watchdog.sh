#!/usr/bin/env bash
# OpenBot watchdog: self-healing loop for the codespace.
# Every 5 minutes it checks http://127.0.0.1:3001/. If the check fails
# twice in a row, it starts the stack with scripts/start.sh
# (setsid-detached) once and logs the action with a timestamp to
# /tmp/openbot-watchdog.log. A lockfile keeps only one watchdog running,
# and a start is skipped while a start.sh is already running.
set -u

LOCKFILE="/tmp/openbot-watchdog.lock"
LOGFILE="/tmp/openbot-watchdog.log"
START_LOG="/tmp/openbot-autostart.log"

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S %Z')] $*" >> "$LOGFILE"
}

# Single-instance guard. With flock, hold an exclusive lock on fd 9 for
# the life of this process; a second watchdog exits immediately.
# Without flock, fall back to a pidfile guard.
if command -v flock >/dev/null 2>&1; then
  exec 9>"$LOCKFILE"
  flock -n 9 || exit 0
else
  PIDFILE="/tmp/openbot-watchdog.pid"
  if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    exit 0
  fi
  echo $$ > "$PIDFILE"
  trap 'rm -f "$PIDFILE"' EXIT
fi

log "watchdog started (pid $$), checking http://127.0.0.1:3001/ every 300s"

failures=0
while true; do
  sleep 300
  if curl -fsS -o /dev/null --max-time 15 http://127.0.0.1:3001/; then
    failures=0
  else
    failures=$((failures + 1))
    log "health check failed ($failures in a row)"
    if [ "$failures" -ge 2 ]; then
      failures=0
      if pgrep -f "scripts/start.s[h]" >/dev/null 2>&1; then
        log "start.sh already running, skipping restart"
      else
        log "starting OpenBot via scripts/start.sh (setsid-detached)"
        setsid nohup bash /workspaces/OpenBot/scripts/start.sh > "$START_LOG" 2>&1 < /dev/null &
        log "start.sh launched"
      fi
    fi
  fi
done
