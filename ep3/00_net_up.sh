#!/usr/bin/env bash
# Ep3 setup (run on the DOCKER HOST): a private network with one "API" container.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# Windows PowerShell?  use 00_net_up.ps1 instead.  Servers: see labapi_server.sh
export MSYS_NO_PATHCONV=1
LAB=${LAB:-$(cd "$(dirname "$0")/.." && (pwd -W 2>/dev/null || pwd))}
docker network create lab-net >/dev/null 2>&1
docker rm -f labapi >/dev/null 2>&1
docker run -d --name labapi --network lab-net --hostname labapi -v "$LAB:/lab" linux-lab:base bash /lab/ep3/labapi_server.sh >/dev/null
sleep 2
echo "labapi is up on network lab-net:"; docker exec labapi ss -tlnp | awk 'NR==1 || /808/'
