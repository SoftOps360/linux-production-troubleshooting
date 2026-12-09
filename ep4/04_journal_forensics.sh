#!/usr/bin/env bash
# Ep4 / demo 4 - journalctl for forensics + boot analysis.  LAB USE ONLY (read-only).
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# docker exec labsystemd bash /lab/ep4/04_journal_forensics.sh
echo "### journal size:  journalctl --disk-usage"; journalctl --disk-usage
echo; echo "### which boots does the journal remember?  (an UNPLANNED reboot is invisible unless the journal is PERSISTENT)"
journalctl --list-boots --no-pager
if [ -d /var/log/journal ]; then echo "persistent journal: yes"; else echo "/var/log/journal is missing -> the journal lives in memory only (lost on reboot). Fix: mkdir -p /var/log/journal  (or Storage=persistent in /etc/systemd/journald.conf)"; fi
echo; echo "### errors and worse from THIS boot:  journalctl -p err -b"
journalctl -p err -b --no-pager | tail -5
echo; echo "### a specific unit, with timestamps:  journalctl -u nginx -n 5 --no-pager -o short-iso"
journalctl -u nginx -n 5 --no-pager -o short-iso
echo; echo "### a time window:  --since / --until"
echo "entries in the last 10 minutes: $(journalctl --since '10 minutes ago' --no-pager -q | wc -l)"
echo; echo "### search text:  -g 'regex'   (grep inside the journal)"
journalctl -g "Started|Failed" -n 3 --no-pager -o cat
echo; echo "### kernel messages only:  journalctl -k   (the OOM killer lines from Ep1 live here)"
journalctl -k -n 3 --no-pager 2>&1 | tail -3
echo; echo "### what is failing right now?  systemctl --failed"
systemctl --failed --no-pager --no-legend | sed 's/^/  /'
echo "failed units: $(systemctl --failed --no-pager --no-legend | wc -l)"
echo; echo "### boot analysis:  systemd-analyze blame (slowest units)"
systemd-analyze blame --no-pager 2>&1 | head -4
echo; echo "### the dependency chain that decided boot time:  systemd-analyze critical-chain"
systemd-analyze critical-chain --no-pager 2>&1 | head -6
echo; echo "### see the unit exactly as systemd runs it (includes drop-ins):  systemctl cat nginx"
systemctl cat nginx --no-pager | head -8
echo; echo "### live follow while you reproduce a problem:  journalctl -u myapp -f   (Ctrl-C to stop; not run here)"
