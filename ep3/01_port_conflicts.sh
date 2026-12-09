#!/usr/bin/env bash
# Ep3 / demo 1 - "Address already in use": who owns the port?  LAB USE ONLY (any container, no network needed).
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
mkdir -p /tmp/www && cd /tmp/www
python3 -m http.server 8080 >/dev/null 2>&1 &  FIRST=$!
sleep 1
echo "### a second server tries the same port"
python3 -m http.server 8080 2>&1 | tail -1
echo
echo "### who is listening?   ss -tulpen   (t=tcp u=udp l=listening p=process e=extended n=numeric)"
ss -tulpen 2>/dev/null | awk 'NR==1 || /8080/'
echo
echo "### just TCP listeners, with the owning process:   ss -tlnp"
ss -tlnp | awk 'NR==1 || /8080/'
echo
echo "### the older tool (deprecated, same idea):  netstat -plnt   (package net-tools; ss is preferred)"
echo
echo "### listening ADDRESS matters:  0.0.0.0 = all interfaces,  127.0.0.1 = this machine ONLY"
python3 -m http.server 8082 --bind 127.0.0.1 >/dev/null 2>&1 &  SECOND=$!
sleep 1
ss -tlnp | awk 'NR==1 || /8080|8082/ {print $1, $4, $6}'
echo
echo "### the fix: stop the old owner (or pick another port)"
kill "$FIRST" "$SECOND" 2>/dev/null
sleep 1
echo "listeners on 8080 now: $(ss -tln | grep -c ':8080 ')"
