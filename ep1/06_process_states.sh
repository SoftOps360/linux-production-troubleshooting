#!/usr/bin/env bash
# Ep1 / demo 6 - process states: R running, S sleeping, T stopped, Z zombie.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
sleep 300 &            SLEEPER=$!                                   # S: sleeping, waiting for something
stress-ng --cpu 1 --timeout 60s >/dev/null 2>&1 &                   # R: running on a CPU
python3 - <<'PY' &
import os, time
if os.fork() == 0:     # child exits immediately; parent never calls wait() -> the child becomes a ZOMBIE
    os._exit(0)
time.sleep(300)
PY
sleep 2
echo "### ps with states (STAT column)"; ps -eo pid,ppid,stat,comm | awk 'NR==1 || /sleep|stress|python3|defunct/' | head -12
echo; echo "### the zombie: state Z, shown as <defunct> - it is already dead, only its exit status entry is left"
ps -eo pid,ppid,stat,comm | awk '$3 ~ /Z/'
echo "(a zombie uses no CPU or memory - but thousands of them can exhaust the PID table; fix = restart/fix the PARENT)"
echo; echo "### pause / resume a process without killing it: SIGSTOP / SIGCONT"
kill -STOP "$SLEEPER"; sleep 0.5; echo "after SIGSTOP:"; ps -o pid,stat,comm -p "$SLEEPER"
kill -CONT "$SLEEPER"; sleep 0.5; echo "after SIGCONT:"; ps -o pid,stat,comm -p "$SLEEPER"
kill "$SLEEPER" 2>/dev/null; pkill -x stress-ng; pkill -f "time.sleep" 2>/dev/null; true
