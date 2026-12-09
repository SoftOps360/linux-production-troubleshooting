#!/usr/bin/env bash
# Ep3 / demo 4 - slow vs blocked vs lossy: the same open port behaves differently. Needs --cap-add NET_ADMIN.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# docker run --rm --cap-add NET_ADMIN --network lab-net -v "<lab dir>:/lab" linux-lab:base bash /lab/ep3/04_firewall_and_slowness.sh
FMT='dns=%{time_namelookup}s  connect=%{time_connect}s  first-byte=%{time_starttransfer}s  total=%{time_total}s\n'
echo "### 1) baseline network latency:  ping -c 4"; ping -c 4 -q labapi | tail -2
echo; echo "### 2) is it the NETWORK or the APPLICATION?  curl timing breakdown"
echo -n "fast server (8080): "; curl -s -o /dev/null -w "$FMT" http://labapi:8080/
echo -n "slow server (8083): "; curl -s -o /dev/null -w "$FMT" http://labapi:8083/
echo "(connect is instant on both -> the network is fine. A big first-byte = the APPLICATION is slow.)"
echo; echo "### 3) the SAME open port, behind a firewall rule"
iptables -A OUTPUT -p tcp -d labapi --dport 8080 -j DROP
echo -n "firewall DROP   -> "; nc -zv -w 3 labapi 8080 2>&1 | tail -1
iptables -F OUTPUT
iptables -A OUTPUT -p tcp -d labapi --dport 8080 -j REJECT --reject-with tcp-reset
echo -n "firewall REJECT -> "; nc -zv -w 3 labapi 8080 2>&1 | tail -1
iptables -F OUTPUT
echo -n "no rule         -> "; nc -zv -w 3 labapi 8080 2>&1 | tail -1
echo "(DROP = silence = TIMEOUT; REJECT = an answer = REFUSED. The service was healthy the whole time.)"
echo; echo "### 4) PACKET LOSS looks like intermittent slowness: drop 50% of outgoing SYN packets to :8080"
iptables -A OUTPUT -p tcp -d labapi --dport 8080 --syn -m statistic --mode random --probability 0.5 -j DROP
for i in 1 2 3 4 5 6 7 8; do curl -s -o /dev/null -w "request $i: connect=%{time_connect}s\n" --max-time 10 http://labapi:8080/; done
iptables -F OUTPUT
echo "(a lost SYN is retried after ~1 s, then 2 s, 4 s... - so loss shows up as connect times of 1.0 / 3.0 / 7.0 s)"
echo; echo "### 5) the path:  traceroute -n  (each line = a hop; on a real network look for where latency jumps or '* * *' starts)"
traceroute -n -w 1 -q 1 -m 4 labapi 2>&1 | head -3
iptables -L OUTPUT -n | head -2
