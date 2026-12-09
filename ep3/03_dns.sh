#!/usr/bin/env bash
# Ep3 / demo 3 - DNS failures: wrong name, wrong resolver, and who answers first.  Run on lab-net as the "app".
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# docker run --rm --network lab-net -v "<lab dir>:/lab" linux-lab:base bash /lab/ep3/03_dns.sh
echo "### 1) which resolver does this machine use?"; cat /etc/resolv.conf | grep -v '^#' | grep -v '^$'
echo; echo "### 2) a name that exists:  dig +short labapi"; dig +short labapi
echo; echo "### 3) a name that does NOT exist -> NXDOMAIN (the resolver answered: 'no such name')"
dig api-service | grep -E "status:|ANSWER:"
echo; echo "### the app's view of the same problem:"; curl -sS --max-time 5 http://api-service:8080/ 2>&1 | head -1
echo; echo "### 4) the quick FIX on this host: a local override in /etc/hosts (checked BEFORE DNS)"
LABIP=$(getent hosts labapi | awk '{print $1}')
echo "$LABIP api-service" >> /etc/hosts
echo "getent hosts api-service -> $(getent hosts api-service)"; curl -sS --max-time 5 http://api-service:8080/ 2>&1 | head -1
echo; echo "### ...but dig ignores /etc/hosts (it asks DNS only), getent/curl use the system order:"; dig +short api-service | wc -l | sed 's/^/dig answers: /'
echo "nsswitch order:"; grep ^hosts /etc/nsswitch.conf
echo; echo "### 5) a BROKEN RESOLVER is a different failure: queries time out instead of answering"
cp /etc/resolv.conf /tmp/resolv.bak
echo "nameserver 10.255.255.1" > /etc/resolv.conf
dig +time=2 +tries=1 example.com 2>&1 | grep -E "timed out|no servers|status:" | head -2
curl -sS --max-time 6 http://example.com/ 2>&1 | head -1
cat /tmp/resolv.bak > /etc/resolv.conf
echo; echo "### restored resolver -> works again:"; dig +short labapi
cat <<'T'

DNS triage
  NXDOMAIN          -> the name is wrong / not registered in THIS resolver's view (typo, split-horizon, wrong search domain)
  timed out         -> can't reach the resolver at all (resolv.conf points to a dead or blocked server)
  works with dig @8.8.8.8 but not default -> the local/upstream resolver is the problem
T
