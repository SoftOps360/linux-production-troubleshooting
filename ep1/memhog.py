#!/usr/bin/env python3
"""memhog.py - eat memory in steps so you can WATCH it grow (and get killed). LAB USE ONLY.

    python3 memhog.py [step_mb] [pause_s]      e.g.  python3 memhog.py 50 0.5

It really touches every page it allocates, so the memory is genuinely resident (RSS), not just reserved.
"""
import sys
import time

step_mb = int(sys.argv[1]) if len(sys.argv) > 1 else 50
pause = float(sys.argv[2]) if len(sys.argv) > 2 else 0.5
chunks, total = [], 0
print(f"memhog pid={__import__('os').getpid()} step={step_mb}MB pause={pause}s", flush=True)
while True:
    chunks.append(bytearray(b"x" * (step_mb * 1024 * 1024)))   # allocate AND write -> resident
    total += step_mb
    print(f"allocated {total} MB", flush=True)
    time.sleep(pause)
