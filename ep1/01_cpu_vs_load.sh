#!/usr/bin/env bash
# Ep1 / demo 1 - CPU utilisation vs load average.  LAB USE ONLY (run in a throwaway VM/container).
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# Burns every CPU for 40s, then shows what each tool reports. Needs: stress-ng, procps.
CPUS=$(nproc)
echo "### nproc = $CPUS   (a load average equal to this number means 'fully busy')"
echo; echo "### before"; uptime
stress-ng --cpu "$CPUS" --timeout 40s >/dev/null 2>&1 &
sleep 30
echo; echo "### after 30s of $CPUS CPU hogs  (watch: the 1-min load average is still CLIMBING, CPU is already ~100%)"
uptime
echo; echo "### top, sorted by CPU"; top -bn1 -o %CPU | head -14
echo; echo "### vmstat 1 3   (r = runnable processes; us = user CPU; id = idle)"; vmstat 1 3
wait
