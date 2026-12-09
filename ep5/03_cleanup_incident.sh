#!/usr/bin/env bash
# Ep5 - the SAFE fix path for the injected incident: confirm, change one thing, verify.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
PID=$(cat /tmp/runaway.pid 2>/dev/null)
echo "### A) runaway process: look first, then stop it gracefully (SIGTERM, not -9)"
ps -o pid,pcpu,etime,args -p "$PID"
kill -TERM "$PID"; sleep 1
ST=$(ps -o stat= -p "$PID" 2>/dev/null); case "$ST" in ""|Z*) echo "pid $PID stopped (state: ${ST:-gone}; a Z here is only because this container's PID 1 does not reap children)";; *) echo "still alive: $ST";; esac
echo; echo "### B) full /var/log: find what is big, TRUNCATE (do not rm a file something may hold open)"
du -ah /var/log 2>/dev/null | sort -rh | head -3
: > /var/log/app-debug.log
df -h /var/log | tail -1
echo; echo "### C) verify with the SAME checklist"
bash /lab/ep5/01_triage.sh 8080 2>&1 | sed -n '1,12p'
