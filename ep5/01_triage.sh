#!/usr/bin/env bash
# Ep5 - the 5-MINUTE TRIAGE CHECKLIST. READ-ONLY: it changes nothing, so it is safe on production.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# usage: bash 01_triage.sh [port-to-check]
PORT="${1:-8080}"
hr() { echo; echo "=== $* ==="; }

hr "1. Is the box alive, and how loaded?  (uptime / load vs CPU count)"
uptime; echo "CPUs: $(nproc)"

hr "2. CPU: who is burning it?  (top 5 by %CPU)"
ps -eo pid,stat,pcpu,pmem,etime,comm --sort=-pcpu | head -6

hr "3. Memory: available (not 'free'!) + any OOM kills"
free -m | awk 'NR==1||/Mem|Swap/'
echo "OOM kill lines in kernel log: $( (dmesg 2>/dev/null; journalctl -k --no-pager 2>/dev/null) | grep -ci 'out of memory\|oom-kill' )"

hr "4. Disk: space AND inodes (real filesystems only)"
df -hT / /var /var/log /tmp 2>/dev/null | awk 'NR==1||!s[$7]++'
echo "-- inodes:"; df -i / /var/log /tmp 2>/dev/null | awk 'NR==1||!s[$NF]++'
echo "-- any filesystem >= 90% full:"; df -hP 2>/dev/null | awk 'NR>1 && $5+0>=90 {print "  FULL: "$6" "$5}'|sort -u
echo "-- deleted-but-open files:"; lsof +L1 2>/dev/null | head -4

hr "5. Processes stuck?  (D = waiting on disk, Z = zombie)"
ps -eo pid,stat,comm | awk '$2 ~ /^[DZ]/' | head -5

hr "6. Network: who is listening, is my port up?"
ss -tlnp 2>/dev/null | head -8
if ss -tln | grep -q ":$PORT "; then echo "port $PORT : LISTENING"; else echo "port $PORT : NOT listening  <-- suspect"; fi
curl -s -o /dev/null -m 3 -w "curl localhost:$PORT -> HTTP %{http_code} in %{time_total}s\n" "http://localhost:$PORT/" || true

hr "7. systemd: anything failed?  (skipped if no systemd)"
if [ -d /run/systemd/system ]; then systemctl --failed --no-pager --no-legend | head -5; echo "failed units: $(systemctl --failed --no-legend | wc -l)"; else echo "(no systemd here - on the VM this shows failed units)"; fi

hr "8. What changed recently?  (files touched in the last 30 min under /etc and /opt)"
find /etc /opt -xdev -type f -mmin -30 2>/dev/null | head -5
echo; echo "Done. Note the TIME you ran this - it goes in the incident timeline."
