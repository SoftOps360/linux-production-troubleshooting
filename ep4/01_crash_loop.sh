#!/usr/bin/env bash
# Ep4 / demo 1 - a service in a CRASH LOOP under systemd, and what you see.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# Run inside the systemd container:  docker exec labsystemd bash /lab/ep4/01_crash_loop.sh
mkdir -p /opt/myapp
cat > /opt/myapp/app.py <<'PY'
import sys, os
print("myapp starting...", flush=True)
if not os.environ.get("DB_HOST"):
    print("FATAL: DB_HOST is not set", file=sys.stderr, flush=True)   # the real reason - only in the journal
    sys.exit(1)
PY
cat > /etc/systemd/system/myapp.service <<'U'
[Unit]
Description=My demo app (crashes on purpose)
StartLimitIntervalSec=20
StartLimitBurst=4

[Service]
ExecStart=/usr/bin/python3 /opt/myapp/app.py
Restart=on-failure
RestartSec=1
U
systemctl daemon-reload; systemctl reset-failed myapp 2>/dev/null
systemctl start myapp --no-block
sleep 3
echo "### 1) status while it is looping  (look at: Active, Process/Main PID code= status=, the log lines at the bottom)"
systemctl status myapp --no-pager | head -14
sleep 5
echo; echo "### 2) after a few crashes systemd GIVES UP (start limit)"
systemctl status myapp --no-pager | head -6
echo; echo "### 3) the numbers, scriptable:"
systemctl show myapp -p Result -p NRestarts -p ExecMainStatus -p ActiveState -p SubState
echo; echo "### 4) the REAL reason is in the journal, not on the console:"
journalctl -u myapp -n 12 --no-pager -o short
echo; echo "### 5) after fixing the cause (here: a drop-in that sets DB_HOST), clear the failed/start-limit state and start again"
mkdir -p /etc/systemd/system/myapp.service.d
cat > /etc/systemd/system/myapp.service.d/fix.conf <<'D'
[Service]
Environment=DB_HOST=db.internal
ExecStart=
ExecStart=/usr/bin/python3 -c "import time; print('myapp is up', flush=True); time.sleep(3600)"
D
systemctl daemon-reload; systemctl reset-failed myapp; systemctl start myapp; sleep 1
systemctl is-active myapp
systemctl status myapp --no-pager | sed -n '1,4p'
systemctl stop myapp; rm -rf /etc/systemd/system/myapp.service.d; systemctl daemon-reload
