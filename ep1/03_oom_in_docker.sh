#!/usr/bin/env bash
# Ep1 / demo 3 - a REAL OOM kill, safely, in a memory-limited container.  Run this on the DOCKER HOST.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
#
# Why a container: the limit (256 MB) is enforced by the kernel's memory cgroup, so only this container's
# process is killed and the machine stays healthy. NEVER trigger a global OOM on a shared/production host:
# the kernel may kill sshd, your database, or something else you care about.
set -u
export MSYS_NO_PATHCONV=1            # Git-Bash on Windows only: stop it rewriting /lab/... paths
IMAGE=${IMAGE:-linux-lab:base}
LAB="$(cd "$(dirname "$0")/.." && (pwd -W 2>/dev/null || pwd))"   # the lab folder, mounted at /lab
docker rm -f oomlab >/dev/null 2>&1
echo "### run memhog with a hard 256 MB limit (no swap)"
docker run --name oomlab -m 256m --memory-swap 256m -v "$LAB:/lab" "$IMAGE" python3 /lab/ep1/memhog.py 40 0.2
echo; echo "### what Docker recorded"
docker inspect oomlab --format 'ExitCode={{.State.ExitCode}}  OOMKilled={{.State.OOMKilled}}  MemoryLimit={{.HostConfig.Memory}}'
echo "(exit code 137 = 128 + 9 -> the process received SIGKILL; here the kernel OOM killer sent it)"
echo; echo "### the kernel's own log of the kill (needs --privileged to read dmesg)"
docker run --rm --privileged "$IMAGE" bash -c 'dmesg | grep -i -E "invoked oom-killer|out of memory: killed|Killed process" | tail -4'
docker rm oomlab >/dev/null
