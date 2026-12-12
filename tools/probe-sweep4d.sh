#!/usr/bin/env bash
# Probe 4 (slice 9 / sweep4 diagnosis): probe-sweep4c proved the
# medium_warped_fungus carry good at the low known chunk 3712,0 (exact
# 179 warped_wart_block, 38 warped_hyphae), while east high sites
# (4992/5056, surface ~110) placed with 0 signature found. This probe
# searches only east of x=4608 (z=64 lane first, clear of T at 4672,0
# and V at 5376,0; then z=-64, then z=0 away from T/V) until one site
# gives after >= 89 warped_wart_block, reporting centre-top and counts.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep4d}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep4d-slice9.log}
exec > >(tee "$LOG") 2>&1
SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mns-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
finish() { local s=$?; ctl quit >/dev/null 2>&1 || true; sleep 1; rm -rf "$SCRATCH" || true; echo "EXIT:$s"; }
trap finish EXIT
count() { ctl find-block "$1" 48 | jq -r '.count'; }
ctl_block_id() { ctl block "$1" "$2" "$3" 2>/dev/null | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true; }
column_top() {
  local x=$1 z=$2 y id
  for y in $(seq 140 -1 30); do
    id=$(ctl_block_id "$x" "$y" "$z")
    case "$id" in
      minecraft:air|minecraft:cave_air|"") continue ;;
      *) echo "$id@$y"; return 0 ;;
    esac
  done
  echo "none"
}
scan5() { local x=$1 z=$2 sig=$3 best=0 c yy; for yy in 32 64 96 128; do ctl tp "$x" "$yy" "$z" >/dev/null; ctl wait 5 >/dev/null; c=$(count "$sig"); [ "$c" -gt "$best" ] && best=$c; done; echo "$best"; }

rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MnsSweep4d 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
for area in "4608 -128 4928 0" "4608 0 4928 128" "4928 -128 5248 0" "4928 0 5248 128" "5248 -128 5568 0" "5248 0 5568 128" "5568 -128 5888 0" "5568 0 5888 128"; do
  echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
done
ctl wait 60 >/dev/null

try_u() {
  local sx=$1 sz=$2
  ctl tp "$sx" 80 "$sz" >/dev/null; ctl wait 40 >/dev/null
  local top=$(column_top "$sx" "$sz")
  local before=$(scan5 "$sx" "$sz" minecraft:warped_wart_block)
  echo "== U east candidate $sx $sz centre-top=$top before warped_wart_block=$before"
  if [ "$before" != 0 ]; then echo " skipped (before>0)"; return 1; fi
  local placed=$(ctl command "place structure mns:medium_warped_fungus $sx 64 $sz" | jq -r '.chat | join("\n")')
  echo " place: $placed"
  ctl wait 60 >/dev/null
  local after=$(scan5 "$sx" "$sz" minecraft:warped_wart_block)
  local hyph=$(scan5 "$sx" "$sz" minecraft:warped_hyphae)
  echo " after warped_wart_block=$after warped_hyphae=$hyph"
  if [ "$after" -ge 89 ]; then
    for yy in 64 96 128; do
      ctl tp "$sx" "$yy" "$sz" >/dev/null; ctl wait 5 >/dev/null
      echo "  y=$yy wart=$(count minecraft:warped_wart_block) nearest=$(ctl find-block minecraft:warped_wart_block 48 | jq -c '.nearest[:2]')"
    done
    echo "PROBE_ACCEPTED U site=$sx,$sz after=$after top=$top"
    return 0
  fi
  return 1
}

accepted=""
for sz in 64 -64 0; do
  for sx in $(seq 4672 64 5824); do
    # keep clear of T (4672,0) and V (5376,0) lanes
    if [ "$sz" = 0 ] && { [ "$sx" -le 4864 ] || { [ "$sx" -ge 5184 ] && [ "$sx" -le 5568 ]; }; }; then continue; fi
    if try_u "$sx" "$sz"; then accepted="$sx $sz"; break 2; fi
  done
done
echo "ACCEPTED_U=${accepted:-none}"
echo "PROBE4 DONE"
