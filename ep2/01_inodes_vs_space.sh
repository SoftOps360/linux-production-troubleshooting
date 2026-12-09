#!/usr/bin/env bash
# Ep2 / demo 1 - "No space left on device" while df -h shows FREE space: out of INODES.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# Needs --privileged (to mount a tiny tmpfs).  Run: docker run --rm --privileged -v "<lab dir>:/lab" linux-lab:base bash /lab/ep2/01_inodes_vs_space.sh
mkdir -p /mnt/inodes && mount -t tmpfs -o size=50m,nr_inodes=2000 tmpfs /mnt/inodes
echo "### a 50 MB filesystem that can hold only 2000 files"; df -h /mnt/inodes; df -i /mnt/inodes
echo; echo "### create tiny empty files until it fails..."
i=0; while touch /mnt/inodes/f$i 2>/dev/null; do i=$((i+1)); done
echo "stopped after $i files. Now the error:"; touch /mnt/inodes/one_more 2>&1
echo; echo "### df -h  -> plenty of SPACE left (blocks)"; df -h /mnt/inodes
echo; echo "### df -i  -> but 100% of INODES used (an inode = one file/dir entry; each file needs one)"; df -i /mnt/inodes
echo; echo "### who has all those files?  count per directory"; ls /mnt/inodes | wc -l
echo "(typical real causes: millions of tiny session/cache/mail-queue files; fix = delete them or move to a fs with more inodes)"
umount /mnt/inodes
