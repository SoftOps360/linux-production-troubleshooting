#!/usr/bin/env bash
# Ep1 / demo 8 - where 'available' comes from, RSS vs virtual memory, cold vs warm cache.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# Run privileged (needs to drop the page cache):  docker run --rm --privileged -v "<lab dir>:/lab" linux-lab:base bash /lab/ep1/08_memory_internals.sh
echo "### /proc/meminfo - the source free(1) reads from"
grep -E '^(MemTotal|MemFree|MemAvailable|Buffers|Cached|SwapTotal|SwapFree):' /proc/meminfo
echo "(MemAvailable = MemFree + the part of Buffers/Cached the kernel can reclaim quickly)"

echo; echo "### RSS vs VSZ - 'resident' memory is what the process really holds in RAM"
python3 -c 'import time; x=bytearray(200*1024*1024); time.sleep(5)' &  P=$!
sleep 1; ps -o pid,vsz,rss,comm -p "$P"; echo "(VSZ = address space reserved, RSS = actually in RAM; judge pressure by RSS)"; wait "$P"

echo; echo "### cold vs warm cache: read the SAME 600 MB file twice"
dd if=/dev/zero of=/tmp/cache.bin bs=1M count=600 status=none; sync
sync; echo 3 > /proc/sys/vm/drop_caches
s=$(date +%s.%N); cat /tmp/cache.bin >/dev/null; e=$(date +%s.%N); printf "cold read (from disk): %.2f s\n" "$(echo "$e - $s" | bc 2>/dev/null || python3 -c "print($e-$s)")"
s=$(date +%s.%N); cat /tmp/cache.bin >/dev/null; e=$(date +%s.%N); printf "warm read (from cache): %.2f s\n" "$(echo "$e - $s" | bc 2>/dev/null || python3 -c "print($e-$s)")"
rm -f /tmp/cache.bin

echo; echo "### the knobs"
echo "vm.swappiness        = $(cat /proc/sys/vm/swappiness)   (higher = swap sooner)"
oc=$(cat /proc/sys/vm/overcommit_memory)
case "$oc" in 0) m="heuristic - refuses only obviously absurd requests (the usual Ubuntu default)";; 1) m="always allow - never refuses an allocation (this lab's WSL kernel; OOM killer is the only limit)";; 2) m="strict - never promise more than swap + a fixed share of RAM";; esac
echo "vm.overcommit_memory = $oc   ($m)"
echo "(overcommit = the kernel can PROMISE more memory than it has; the OOM killer is what happens when everyone collects at once)"
