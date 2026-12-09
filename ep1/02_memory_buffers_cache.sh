#!/usr/bin/env bash
# Ep1 / demo 2 - Buffers, cache, swap vs REAL free memory.  LAB USE ONLY. Needs root to drop caches.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
echo "### free -h (start)"; free -h
dd if=/dev/zero of=/tmp/big.bin bs=1M count=1500 status=none; sync
cat /tmp/big.bin > /dev/null
echo; echo "### after writing + reading a 1.5 GB file: buff/cache grew, 'free' shrank - but 'available' barely moved"
free -h
echo; echo "### drop the page cache (root only) -> proves cache is RECLAIMABLE, not 'used'"
sync; echo 3 > /proc/sys/vm/drop_caches && free -h
rm -f /tmp/big.bin
echo; echo "### the column that matters when judging memory pressure:"; free -m | awk 'NR==1 || NR==2'
echo; echo "### vmstat -S M 1 3   (si/so > 0 for long = swapping = trouble)"; vmstat -S M 1 3
