#!/usr/bin/env bash
# Ep1 / demo 4 - find the misbehaving process, throttle it, then stop it politely.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
python3 "$(dirname "$0")/memhog.py" 60 0.4 >/dev/null 2>&1 &  MP=$!      # capture the PID at launch
stress-ng --cpu 2 --timeout 60s >/dev/null 2>&1 &
sleep 4
echo "### who is eating MEMORY? (top sorted by %MEM)"; top -bn1 -o %MEM | sed -n '7,11p'
echo; echo "### same thing, scriptable (ps)"; ps -eo pid,ppid,comm,%cpu,%mem,rss --sort=-%mem | head -4
echo; echo "### thread level (top -H): each stress-ng worker is its own thread/process"; top -H -bn1 -o %CPU | sed -n '7,10p'
echo; echo "### 1) THROTTLE first - lower its CPU priority"; renice -n 19 -p "$MP"; ps -o pid,ni,comm -p "$MP"
echo; echo "### 2) STOP it politely - SIGTERM lets it clean up (kill -9 is the last resort)"
kill -TERM "$MP"; sleep 1
ps -p "$MP" >/dev/null && echo "still running" || echo "pid $MP is gone"
free -m | sed -n 1,2p
pkill -x stress-ng
# TRAP: do NOT use  pgrep -f <name>  inside scripts - -f matches the full command line of the shell
# running the script too, so you can end up reniceing/killing the wrong PID. Use $! or pgrep -x.
