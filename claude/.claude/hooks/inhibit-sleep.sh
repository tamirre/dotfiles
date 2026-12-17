#!/usr/bin/env bash
# Keep the machine awake while a Claude Code session is open.
# Started from a SessionStart hook. Holds a systemd-inhibit lock that is
# released automatically when the owning claude process exits (also on crash).

# Walk up the process tree to find the claude process that ran this hook.
pid=$$
while [ "$pid" -gt 1 ]; do
  [ "$(ps -o comm= -p "$pid")" = "claude" ] && break
  pid=$(ps -o ppid= -p "$pid" | tr -d ' ')
done
[ "$pid" -gt 1 ] || exit 0

# SessionStart also fires on /resume, /clear and compaction: one lock per process.
lock="${XDG_RUNTIME_DIR:-/tmp}/claude-inhibit-$pid"
[ -e "$lock" ] && kill -0 "$(cat "$lock")" 2>/dev/null && exit 0

setsid systemd-inhibit \
  --what=idle:sleep \
  --who="Claude Code" \
  --why="Claude Code session open (pid $pid)" \
  --mode=block \
  sh -c "while kill -0 $pid 2>/dev/null; do sleep 15; done; rm -f '$lock'" \
  </dev/null >/dev/null 2>&1 &
echo $! > "$lock"
exit 0
