#!/usr/bin/env bash
# Ep3 / demo 2 - refused vs timed out vs no such host: what each failure MEANS.  Run on lab-net as the "app".
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# docker run --rm --network lab-net -v "<lab dir>:/lab" linux-lab:base bash /lab/ep3/02_reachability.sh
echo "### 1) healthy:  curl -Iv   (-I headers only, -v show the steps)"; curl -Iv --max-time 5 http://labapi:8080/ 2>&1 | grep -E "Trying|Connected|HTTP/|Host could not|Connection refused" | head -4
echo; echo "### 2) port closed -> instantly REFUSED  (host is up, nothing listening)"; nc -zv -w 3 labapi 9999 2>&1
echo; echo "### 3) listening, but only on 127.0.0.1 inside the server -> also REFUSED from outside"; nc -zv -w 3 labapi 8081 2>&1
echo; echo "### 4) unroutable address -> TIMED OUT  (packets silently dropped; a firewall DROP looks like this)"
time (nc -zv -w 3 10.255.255.1 80 2>&1)
echo; echo "### 5) telnet does the same check (old habit; nc is usually installed)"; (sleep 1; echo) | timeout 4 telnet labapi 8080 2>&1 | head -3
echo; echo "### 6) bad name -> not even a connection attempt"; curl -sS --max-time 5 http://api-service:8080/ 2>&1 | head -1
echo; cat <<'T'
cheat-sheet
  Connection refused  -> host reachable, nothing listening (or firewall REJECT). Check the service and the BIND address.
  Timed out           -> packets are dropped on the way (firewall DROP, security group, routing). Service may be fine.
  No route to host    -> routing / ARP problem on the local network.
  Could not resolve   -> DNS, before any connection is tried.
T
