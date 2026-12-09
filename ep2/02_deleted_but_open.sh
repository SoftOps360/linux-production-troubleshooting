#!/usr/bin/env bash
# Ep2 / demo 2 - the classic: you delete the huge log, but the space does NOT come back. LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# A process still has the file OPEN, so the kernel keeps the data until the last file descriptor closes.
# Needs --privileged: docker run --rm --privileged -v "<lab dir>:/lab" linux-lab:base bash /lab/ep2/02_deleted_but_open.sh
mkdir -p /mnt/data && mount -t tmpfs -o size=100m tmpfs /mnt/data
# an "application" that writes to its log forever and keeps the file open
python3 -c '
import time
f = open("/mnt/data/app.log", "ab")
while True:                               # like most real loggers: a failed write is swallowed, the file stays OPEN
    try:
        f.write(b"x" * 1024 * 1024); f.flush()
    except OSError:
        pass
    time.sleep(0.1)
' &  APP=$!
sleep 12
echo "### the partition is full"; df -h /mnt/data; ls -lh /mnt/data
echo; echo "### the 'obvious fix': delete the log"; rm /mnt/data/app.log
echo "after rm:"; df -h /mnt/data
echo; echo "### ...still full! du can no longer see the file:"; du -sh /mnt/data; ls -la /mnt/data
echo; echo "### find it: files that are deleted but still open  (lsof +L1 = link count < 1)"
lsof +L1 /mnt/data 2>/dev/null | head -5
echo; echo "### same idea with grep:"; lsof 2>/dev/null | grep deleted | grep /mnt/data | head -3
FD=$(ls -l /proc/$APP/fd | awk '/app.log/ {print $9}' | head -1)
echo; echo "### the file still exists as /proc/$APP/fd/$FD  (size below)"; stat -L -c "%s bytes still held (%n)" /proc/$APP/fd/$FD
echo; echo "### reclaim the space WITHOUT restarting the process: truncate the open file"
kill -STOP $APP                       # pause the writer first so it cannot refill the disk while we work
: > /proc/$APP/fd/$FD
df -h /mnt/data
kill -CONT $APP; sleep 1; kill $APP 2>/dev/null; wait $APP 2>/dev/null
echo; echo "### stopped the app: if it had been the last holder, closing the fd would have freed the space anyway"
umount /mnt/data 2>/dev/null; true
