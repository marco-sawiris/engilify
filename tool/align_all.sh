#!/bin/bash
# Per-verse timing alignment for every hosted reader, in resumable batches.
#
#   ./tool/align_all.sh                      # nosshy (عادل نصحي) first, then barsoum, then drama
#   VOICES="nosshy" ./tool/align_all.sh      # one reader only
#   MODEL=base THREADS=8 ./tool/align_all.sh # faster / slower trade-off
#
# Safe to stop and re-run: a chapter already in assets/timings.json is skipped,
# and the downloaded audio + transcript stay in $WORKDIR.
set -u
cd "$(dirname "$0")/.."
MODEL=${MODEL:-small}
THREADS=${THREADS:-$(nproc)}
WORKDIR=${WORKDIR:-/tmp/align}
VOICES=${VOICES:-"nosshy barsoum drama"}

for voice in $VOICES; do
  python3 tool/align_timings.py --list | awk -v v="$voice" '
    $1 == "==" { on = ($2 == v); next }
    on == 1 && NF >= 2 { print $1, $2 }' |
  while read -r book chapters; do
    echo "[$(date +%H:%M:%S)] $voice $book $chapters"
    python3 tool/align_timings.py --voice "$voice" --book "$book" \
      --chapters "$chapters" --model "$MODEL" --threads "$THREADS" \
      --workdir "$WORKDIR" --commit
  done
done
echo "ALL DONE $(date -Iseconds)"
