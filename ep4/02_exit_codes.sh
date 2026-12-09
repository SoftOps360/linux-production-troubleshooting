#!/usr/bin/env bash
# Ep4 / demo 2 - reading exit codes and signals in systemctl status.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# docker exec labsystemd bash /lab/ep4/02_exit_codes.sh
mk() {   # $1 = name, $2 = ExecStart line   (NOTE: systemd treats $$ in a unit file as ONE literal $, so we write $$$$ to give bash its own $$ = its PID)
  printf '[Service]\nType=oneshot\nExecStart=%s\n' "$2" > "/etc/systemd/system/t-$1.service"
}
mk exit1    "/bin/bash -c 'exit 1'"
mk notfound "/bin/bash -c 'nosuchcommand'"
mk noexec   "/bin/bash -c '/etc/hostname'"
mk kill9    "/bin/bash -c 'kill -9 \$\$\$\$'"
mk term     "/bin/bash -c 'kill -TERM \$\$\$\$'"
mk badpath  "/opt/nope/app"
systemctl daemon-reload
for t in exit1 notfound noexec kill9 term badpath; do
  systemctl start "t-$t" 2>/dev/null
  echo "--- t-$t:  $(systemctl status "t-$t" --no-pager 2>&1 | grep -E 'Process:|Main PID:' | head -1 | sed 's/^ *//')"
  echo "    show: $(systemctl show "t-$t" -p Result -p ExecMainCode -p ExecMainStatus | tr '\n' ' ')"
done
cat <<'T'

cheat-sheet (status= / exit code)
  1        generic application error      -> read the app's own error in the journal
  126      found but NOT executable       (permission / wrong file type)
  127      command NOT FOUND              (typo / PATH / missing binary)
  137      128+9  = killed by SIGKILL     (OOM killer, kill -9, systemd timeout kill)  <- Episode 1
  143      128+15 = SIGTERM               (a normal stop request)
  203/EXEC systemd itself could not exec the binary  (bad ExecStart path, missing interpreter, no execute bit)
  217/USER, 200/CHDIR, 226/NAMESPACE ... = systemd failed BEFORE your program started (see 'man systemd.exec')
T
rm -f /etc/systemd/system/t-*.service
systemctl daemon-reload
systemctl reset-failed 't-*.service' 2>/dev/null
