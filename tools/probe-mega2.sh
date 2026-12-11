#!/usr/bin/env bash
# Probe 2 (slice 6): mega_fortress refusal diagnosis. Try many chunks;
# after each refusal count red_nether_bricks near the site (assembler-None
# places nothing; a piece-placement failure may leave earlier pieces).
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-mega2}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-mega2-slice6.log}
exec > >(tee "$LOG") 2>&1
SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mns-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
finish() { local s=$?; ctl quit >/dev/null 2>&1 || true; sleep 1; echo "SCRATCH_KEPT=$SCRATCH"; echo "EXIT:$s"; }
trap finish EXIT
count() { ctl find-block "$1" 48 | jq -r '.count'; }
rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MnsMega 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
# forceload tiles 320x128 (189 chunks each): x 1408..2368, z -128..128
for x0 in 1408 1728 2048; do x1=$((x0+320));
  for zr in "-128 0" "0 128"; do
    echo "forceload $x0 $zr $x1: $(ctl command "forceload add $x0 $(echo $zr | cut -d' ' -f1) $x1 $(echo $zr | cut -d' ' -f2)" | jq -r '.chat | join("\n")')"
  done
done
ctl wait 40 >/dev/null
try() {
  local sx=$1 sz=$2 y=$3
  ctl tp "$sx" 64 "$sz" >/dev/null; ctl wait 10 >/dev/null
  local before; before=$(count minecraft:red_nether_bricks)
  local placed; placed=$(ctl command "place structure mns:mega_fortress $sx $y $sz" | jq -r '.chat | join("\n")')
  ctl wait 30 >/dev/null
  ctl tp "$sx" 19 "$sz" >/dev/null; ctl wait 10 >/dev/null
  local c19 c51; c19=$(count minecraft:red_nether_bricks)
  ctl tp "$sx" 51 "$sz" >/dev/null; ctl wait 10 >/dev/null
  c51=$(count minecraft:red_nether_bricks)
  echo "TRY site=$sx,$sz reqy=$y before=$before reply=[$placed] after19=$c19 after51=$c51"
}
for site in "1792 0" "1856 0" "1728 0" "1920 0" "1792 64" "1792 -64" "2048 0" "1664 0" "1984 32" "1856 -32"; do
  set -- $site; try "$1" "$2" 64
done
echo "-- request-y variations at a fresh site --"
try 2112 0 19
try 2176 0 80
try 2240 0 64
echo "PROBE2 DONE"
find "$SCRATCH/home" -name "*.log" 2>/dev/null | head -20
