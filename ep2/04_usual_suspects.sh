#!/usr/bin/env bash
# Ep2 / demo 4 - the usual suspects on a real DevOps box (read-only checks). LAB USE ONLY - safe, changes nothing.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
echo "### where do logs, caches and temp files live?"
du -sh /var/log /var/cache /var/lib /tmp 2>/dev/null | sort -rh
echo; echo "### the biggest things under /var (top 8)"; du -xh --max-depth=2 /var 2>/dev/null | sort -rh | head -8
echo; echo "### on a real VM, also run:"
cat <<'T'
  journalctl --disk-usage                 # how much the systemd journal uses
  sudo journalctl --vacuum-size=200M      # shrink it to 200 MB (keeps the newest)
  docker system df                        # images / containers / volumes / build cache
  docker system prune                     # removes STOPPED containers, dangling images, unused networks (read the prompt first!)
  ls -lhS /var/log | head                 # biggest log files first
  sudo apt clean                          # drop downloaded .deb files
T
echo "(none of the commands in that last block were run - they change the system; check before you run them)"
