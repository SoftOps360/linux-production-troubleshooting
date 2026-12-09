#!/usr/bin/env bash
# Ep2 / demo 3 - find what is eating the disk: df -> du -> find.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
mkdir -p /tmp/lab/{logs,cache,uploads,old}
dd if=/dev/zero of=/tmp/lab/logs/app.log     bs=1M count=120 status=none
dd if=/dev/zero of=/tmp/lab/logs/error.log   bs=1M count=40  status=none
dd if=/dev/zero of=/tmp/lab/uploads/video.mp4 bs=1M count=80 status=none
dd if=/dev/zero of=/tmp/lab/cache/data.bin   bs=1M count=25  status=none
dd if=/dev/zero of=/tmp/lab/old/backup.tar   bs=1M count=60  status=none
echo "### 1) which MOUNT is full?  (df -h; -T shows the filesystem type)"; df -hT / /tmp | awk 'NR==1 || !seen[$1]++'
echo; echo "### 2) which TOP-LEVEL directory?  (-x = stay on this filesystem, --max-depth=1)"; du -xh --max-depth=1 /tmp/lab | sort -rh
echo; echo "### 3) the 10 biggest files/dirs underneath:  du -ahx PATH | sort -rh | head -n 10"; du -ahx /tmp/lab | sort -rh | head -n 10
echo; echo "### 4) only FILES bigger than 50 MB:  find PATH -xdev -type f -size +50M"; find /tmp/lab -xdev -type f -size +50M -exec ls -lh {} \; | awk '{print $5, $9}'
echo; echo "### 5) files not touched for 30+ days (candidates to archive) -  -mtime +30"; touch -d '45 days ago' /tmp/lab/old/backup.tar; find /tmp/lab -type f -mtime +30 -exec ls -l --time-style=long-iso {} \; | awk '{print $6, $8}'
rm -rf /tmp/lab
