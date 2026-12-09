#!/usr/bin/env bash
# Ep1 / demo 5 - HIGH load average but IDLE CPU: processes stuck waiting on DISK (state D). LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# Linux counts processes in uninterruptible sleep (D, usually disk I/O) in the load average.
echo "### before"; uptime
stress-ng --hdd 8 --hdd-bytes 256M --timeout 40s >/dev/null 2>&1 &
sleep 25
echo; echo "### 25s into 8 disk-writing workers"; uptime
echo; echo "### top header - read 'wa' (I/O wait) vs 'id' (idle) vs 'us' (user)"; top -bn1 | sed -n '1,5p'
echo; echo "### vmstat 1 3  ('b' = blocked on I/O, 'wa' = % CPU time waiting for I/O)"; vmstat 1 3
echo; echo "### process states right now (D = uninterruptible sleep = waiting on I/O)"
ps -eo state | sort | uniq -c | sort -rn
echo; echo "### a few D-state processes:"; ps -eo state,pid,comm | awk '$1=="D"' | head -5
wait
