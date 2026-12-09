#!/usr/bin/env bash
# Ep1 / demo 7 - WHO does the OOM killer pick?  oom_score and oom_score_adj.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
#
# Run ONE ROUND per fresh, memory-limited, privileged container (privileged = allowed to LOWER oom_score_adj):
#   docker run --rm --privileged -m 300m --memory-swap 300m -v "<lab dir>:/lab" linux-lab:base bash /lab/ep1/07_oom_victim_choice.sh 0
#   docker run --rm --privileged -m 300m --memory-swap 300m -v "<lab dir>:/lab" linux-lab:base bash /lab/ep1/07_oom_victim_choice.sh -1000
# Two processes share the 300 MB limit: a 'keeper' holding 100 MB and a 'grower' that keeps allocating.
ADJ=${1:-0}
python3 -c 'import time; x=bytearray(100*1024*1024); time.sleep(120)' &   KEEPER=$!
python3 /lab/ep1/memhog.py 40 0.5 >/dev/null 2>&1 &                         GROWER=$!
sleep 1.0
if [ "$ADJ" != "0" ]; then echo "$ADJ" > /proc/$GROWER/oom_score_adj; fi
echo "keeper  pid=$KEEPER  oom_score=$(cat /proc/$KEEPER/oom_score)  oom_score_adj=$(cat /proc/$KEEPER/oom_score_adj)"
echo "grower  pid=$GROWER  oom_score=$(cat /proc/$GROWER/oom_score)  oom_score_adj=$(cat /proc/$GROWER/oom_score_adj)   (still growing...)"
for i in $(seq 1 40); do                      # wait up to ~20 s for the kernel to kill something
  sleep 0.5
  kill -0 $GROWER 2>/dev/null && kill -0 $KEEPER 2>/dev/null || break
done
if   ! kill -0 $GROWER 2>/dev/null; then echo "RESULT: the GROWER was killed (the biggest memory user)"
elif ! kill -0 $KEEPER 2>/dev/null; then echo "RESULT: the KEEPER was killed - the grower was protected by oom_score_adj=$ADJ"
else echo "RESULT: nobody killed yet"; fi
kill -9 $GROWER $KEEPER 2>/dev/null; true
# -1000 = never kill; +1000 = kill me first. Protect only what you truly must (sshd, the database).
