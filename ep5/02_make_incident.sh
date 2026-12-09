#!/usr/bin/env bash
# Ep5 - inject a realistic multi-cause "incident" so the triage checklist has something to find.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# Needs --privileged (tmpfs mount).  Undo with:  bash /lab/ep5/03_cleanup_incident.sh
# Story: "the checkout API is slow and then stops responding after last night's deploy"
#   cause A: a runaway process (a deploy left a busy loop running)      -> CPU / load
#   cause B: /var/log filled by a noisy debug log                       -> disk 100%, app can't write
#   cause C: the API itself is NOT listening any more                   -> port down
mkdir -p /var/log
mount -t tmpfs -o size=8m tmpfs /var/log
python3 - <<'PY' &
while True: pass
PY
echo $! > /tmp/runaway.pid
dd if=/dev/zero of=/var/log/app-debug.log bs=1M count=64 2>/dev/null   # fills the 8 MB tmpfs
mkdir -p /opt/checkout && echo "release=2026-11-30.4  (deployed last night)" > /opt/checkout/VERSION
sleep 2
echo "incident injected: runaway pid $(cat /tmp/runaway.pid), /var/log full, nothing on :8080"
