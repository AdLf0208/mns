#!/usr/bin/env bash
# Probe 2 (slice 5): scan the two candidate sheet footprints at y=35 and read
# columns below sheet cells whose above-cell is a floor block.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}
LEG=probe-pillar2
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=$EVIDENCE/probe-pillar2-slice5.log
exec > >(tee "$LOG") 2>&1
SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mns-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
rm -f "$SOCK"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
bid() { ctl block "$1" "$2" "$3" 2>/dev/null | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true; }
finish() { local s=$?; ctl quit >/dev/null 2>&1 || true; sleep 1; rm -rf "$SCRATCH" || true; echo "E2E EXIT:$s"; }
trap finish EXIT
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "FAIL: no socket"; exit 1; }
ctl open ProbePillar2 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
ctl tp 768 64 0 >/dev/null
ctl wait 40 >/dev/null
ctl command "forceload add 672 -96 832 96" >/dev/null
ctl wait 40 >/dev/null
echo "place reply: $(ctl command 'place structure mns:large_arena 768 64 0' | jq -r '.chat | join("\n")')"
ctl wait 60 >/dev/null
echo "y35 grid step2 (C=chiseled_deepslate sheet, .=other):"
for z in $(seq 48 -2 -42); do
  row=""
  for x in $(seq 720 2 772); do
    id=$(bid $x 35 $z)
    case "$id" in minecraft:chiseled_deepslate) row="${row}C";; *) row="${row}.";; esac
  done
  echo "  z=$z $row  (x 720..772 step2)"
done
echo "columns under y35 chiseled cells with floor above (first 40, step2 grid):"
n=0
for z in $(seq 48 -2 -42); do
  for x in $(seq 720 2 772); do
    [ "$(bid $x 35 $z)" = "minecraft:chiseled_deepslate" ] || continue
    above=$(bid $x 36 $z)
    case "$above" in minecraft:deepslate_bricks|minecraft:deepslate_tiles|minecraft:cracked_deepslate_bricks) ;; *) continue;; esac
    n=$((n+1))
    [ "$n" -le 40 ] || break 2
    echo "  sheet $x 35 $z above=$above below: y34=$(bid $x 34 $z) y33=$(bid $x 33 $z) y32=$(bid $x 32 $z) y31=$(bid $x 31 $z) y30=$(bid $x 30 $z) y29=$(bid $x 29 $z) y28=$(bid $x 28 $z) y27=$(bid $x 27 $z) y26=$(bid $x 26 $z) y25=$(bid $x 25 $z)"
  done
done
echo "sheet-with-floor cells sampled: $n"
exit 0
