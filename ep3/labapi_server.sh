#!/usr/bin/env bash
# Ep3: runs INSIDE the labapi container (started by 00_net_up.sh / 00_net_up.ps1).  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
#   :8080  listens on 0.0.0.0   (reachable from other containers)
#   :8081  listens on 127.0.0.1 (the classic 'bound to localhost only' mistake)
#   :8083  a SLOW server: every response takes 2 seconds
mkdir -p /srv/www && echo "hello from labapi" > /srv/www/index.html && cd /srv/www
python3 -m http.server 8080 --bind 0.0.0.0   >/dev/null 2>&1 &
python3 -m http.server 8081 --bind 127.0.0.1 >/dev/null 2>&1 &
python3 /lab/ep3/slow_server.py 8083         >/dev/null 2>&1 &
wait
