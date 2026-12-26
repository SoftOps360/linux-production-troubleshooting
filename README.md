# Linux Production Troubleshooting for DevOps — Labs

Hands-on labs for the **SoftOps 360** YouTube series *Linux Production Troubleshooting for DevOps*
(Telugu audio, English technical terms). Every demo in the videos was run and verified in these labs.

| Ep | Topic | Folder |
|---|---|---|
| 1 | High CPU, load average, memory & the OOM Killer (exit 137) | [`ep1/`](ep1) |
| 2 | Disk full: inodes, deleted-but-open files, finding big files | [`ep2/`](ep2) |
| 3 | Network: port conflicts, refused vs timed out, DNS, slow vs blocked | [`ep3/`](ep3) |
| 4 | systemd crash loops, exit codes, broken configs, journalctl | [`ep4/`](ep4) |
| 5 | 5-minute incident triage checklist + post-mortem | [`ep5/`](ep5) |

> ⚠️ **Lab only.** These scripts deliberately create high load, full disks, OOM kills and broken services.
> Run them in a throwaway Docker container or VM — **never on a shared or production server.**

## Requirements

* Docker (Docker Desktop on Windows/macOS, or Docker Engine on Linux)
* ~2 GB free RAM and ~3 GB free disk

## Build the images (once)

```bash
git clone https://github.com/SoftOps360/linux-production-troubleshooting.git
cd linux-production-troubleshooting
docker build --load -t linux-lab:base    -f Dockerfile .
docker build --load -t linux-lab:systemd -f Dockerfile.systemd .     # Episode 4 only
```

The scripts are **mounted** into the container at `/lab` (not copied), so edits on your machine show up instantly.

### Mount syntax per terminal

| Terminal | `-v` flag |
|---|---|
| Linux / macOS | `-v "$(pwd):/lab"` |
| Windows Git Bash | run `export MSYS_NO_PATHCONV=1` once, then `-v "$(pwd -W):/lab"` |
| Windows PowerShell | `-v "${PWD}:/lab"` |
| Windows cmd.exe | `-v "%cd%":/lab` |

The examples below use `$(pwd)`. Open a lab shell with:

```bash
docker run --rm -it --privileged -v "$(pwd):/lab" linux-lab:base bash
```

## Episode 1 — CPU spikes & memory exhaustion

| Script | Run | Shows |
|---|---|---|
| `ep1/01_cpu_vs_load.sh` | lab shell | CPU % vs load average; `top`, `vmstat` |
| `ep1/02_memory_buffers_cache.sh` | lab shell (privileged) | buffers / cache / swap vs *available* memory |
| `ep1/03_oom_in_docker.sh` | **on the host** (needs the `docker` CLI) | a real OOM kill: exit 137, `OOMKilled=true`, the kernel log |
| `ep1/04_find_and_stop.sh` | lab shell | find the culprit, `renice`, `kill -TERM` |
| `ep1/05_high_load_idle_cpu.sh` | lab shell | high load but idle CPU — processes in D state (disk wait) |
| `ep1/06_process_states.sh` | lab shell | process states R, S, T, Z (zombie) |
| `ep1/07_oom_victim_choice.sh` | **its own memory-limited container** (below) | who the OOM Killer picks: `oom_score`, `oom_score_adj` |
| `ep1/08_memory_internals.sh` | lab shell (privileged) | `/proc/meminfo`, RSS vs VSZ, cold vs warm cache |
| `ep1/memhog.py` | helper | eats memory step by step so you can watch it grow |

Inside the lab shell run them with **`bash`** (not `sh`): `bash /lab/ep1/01_cpu_vs_load.sh`.

```bash
bash ep1/03_oom_in_docker.sh                                   # from the host

# 07: one round per fresh container — default scores, then the grower protected with -1000
docker run --rm --privileged -m 300m --memory-swap 300m -v "$(pwd):/lab" linux-lab:base bash /lab/ep1/07_oom_victim_choice.sh 0
docker run --rm --privileged -m 300m --memory-swap 300m -v "$(pwd):/lab" linux-lab:base bash /lab/ep1/07_oom_victim_choice.sh -1000
```

## Episodes 2–5

| Ep | Scripts | How to run |
|---|---|---|
| 2 Disk | `ep2/01..04` | `docker run --rm --privileged -v "$(pwd):/lab" linux-lab:base bash /lab/ep2/01_inodes_vs_space.sh` (`--privileged` is needed for the small tmpfs disks). `04` is read-only. |
| 3 Network | `ep3/00_net_up.sh` **first**, on your PC, not inside a container (creates network `lab-net` + server container `labapi`). Windows PowerShell: `powershell -ExecutionPolicy Bypass -File ep3\00_net_up.ps1`. Then open a lab shell on that network: `docker run -it --rm --cap-add NET_ADMIN --network lab-net -v "$(pwd):/lab" -w /lab/ep3 linux-lab:base bash` (PowerShell: `"${PWD}:/lab"`) and run `01..04` | `04` needs `--cap-add NET_ADMIN` (iptables). Cleanup: `docker rm -f labapi; docker network rm lab-net` |
| 4 systemd | `ep4/01..04` | `docker run -d --name labsystemd --privileged --cgroupns=host -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /run/lock -v "$(pwd):/lab" linux-lab:systemd` then `docker exec labsystemd bash /lab/ep4/01_crash_loop.sh`. Cleanup: `docker rm -f labsystemd` |
| 5 Triage | `ep5/01_triage.sh` (read-only, works on any Linux box), `02_make_incident.sh`, `03_cleanup_incident.sh` | `docker run -d --init --name lab5 --privileged -v "$(pwd):/lab" linux-lab:base sleep 3600`, then `docker exec lab5 bash /lab/ep5/02_make_incident.sh` → `01_triage.sh` → `03_cleanup_incident.sh`. Cleanup: `docker rm -f lab5` |

## Container vs a real VM

* A container shares the **host kernel**: `uptime` shows the whole machine's load, and an OOM kill shows the
  **cgroup** form — `Memory cgroup out of memory: Killed process … (python3)`.
* On a VM, a machine-wide OOM reads `Out of memory: Killed process …`. Read kernel messages with
  `journalctl -k` or `dmesg -T` (`/var/log/messages` is the RHEL/CentOS location, not Ubuntu).
* On a VM, never trigger a machine-wide OOM — use a limit, e.g. `sudo systemd-run --scope -p MemoryMax=256M python3 ep1/memhog.py 40 0.2`.
* Not reproducible in a container — try these on a VM: `tc netem` latency/loss, the previous-boot journal
  (`journalctl -b -1`), real kernel log lines in `journalctl -k`, and a multi-hop `traceroute`.

## Videos

Watch the series on the **SoftOps 360** YouTube channel (playlist: *Linux Production Troubleshooting for DevOps*).
Found a problem with a lab? Open an issue.
