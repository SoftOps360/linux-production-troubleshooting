#!/usr/bin/env bash
# Ep3 setup (run on the DOCKER HOST): a private network with one "API" container.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
#   labapi:8080  listens on 0.0.0.0   (reachable from other containers)
#   labapi:8081  listens on 127.0.0.1 (the classic 'bound to localhost only' mistake)
#   labapi:8083  a SLOW server: every response takes 2 seconds
export MSYS_NO_PATHCONV=1
LAB=${LAB:-$(cd "$(dirname "$0")/.." && (pwd -W 2>/dev/null || pwd))}
docker network create lab-net >/dev/null 2>&1
docker rm -f labapi >/dev/null 2>&1
docker run -d --name labapi --network lab-net --hostname labapi -v "$LAB:/lab" linux-lab:base bash -c '
  mkdir -p /srv/www && echo "hello from labapi" > /srv/www/index.html && cd /srv/www
  python3 -m http.server 8080 --bind 0.0.0.0 >/dev/null 2>&1 &
  python3 -m http.server 8081 --bind 127.0.0.1 >/dev/null 2>&1 &
  python3 /lab/ep3/slow_server.py 8083 >/dev/null 2>&1 &
  wait' >/dev/null
sleep 2
echo "labapi is up on network lab-net:"; docker exec labapi ss -tlnp | awk 'NR==1 || /808/'
