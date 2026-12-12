#!/usr/bin/env bash
# Probe (slice 7 / sweep2, before final harness): place the three sweep-2
# structures at fresh east sites, learn anchor->world origin/rotation by
# matching find-block signature positions against the template coordinates
# derived from the carried .nbt palettes (tools/nbt.py counts):
#  - giant_skull (1_21_9, 35x32x47): 70 minecraft:nether_wart_block, first [6,0,15]
#  - nether_wart_farm (1_21_0, 18x20x15): 63 minecraft:nether_wart, first [0,1,6]
#    (64 minecraft:soul_sand, first [0,0,6])
#  - train (1_21_9, 37x13x18): 102 minecraft:gilded_blackstone, first [10,0,17]
# All three: structure size 1, start_height absolute 0, piece_limited
# land_search highest_land; single-element start pools (weight 1).
# Not a gate leg: output feeds the exact sites/thresholds in tools/e2e.sh.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep2}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep2-slice7.log}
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
scan_max() { local x=$1 y=$2 z=$3 sig=$4 best=0 c; for yy in "$y" $((y+16)) $((y+32)); do ctl tp "$x" "$yy" "$z" >/dev/null; ctl wait 10 >/dev/null; c=$(count "$sig"); [ "$c" -gt "$best" ] && best=$c; done; echo "$best"; }
find_positions() { local block=$1 cx=$2 cy=$3 cz=$4 radius=$5; ctl tp "$cx" "$cy" "$cz" >/dev/null; ctl wait 10 >/dev/null; ctl find-block "$block" "$radius" | jq -r '.nearest[]? | "\(.pos[0]) \(.pos[1]) \(.pos[2])"'; }
ctl_block_id() { ctl block "$1" "$2" "$3" 2>/dev/null | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true; }
find_grid() { local block=$1 ax=$2 ay=$3 az=$4 gx gy gz; for gx in -64 0 64; do for gz in -64 0 64; do for gy in 0 16 32; do find_positions "$block" $((ax+gx)) $((ay+gy)) $((az+gz)) 48; done; done; done; }

rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MnsSweep2 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles beyond the slice-6 mega site (1792 +/-128):
# each tile 320x128 blocks = 21x9 = 189 chunks, under the 256 cap.
for area in "2048 -128 2368 0" "2048 0 2368 128" "2368 -128 2688 0" "2368 0 2688 128" "2688 -128 3008 0" "2688 0 3008 128"; do
  echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
done
ctl wait 40 >/dev/null

probe_place() {
  local id=$1 sig=$2; shift 2
  echo "== PROBE $id signature $sig candidates: $*"
  for site in "$@"; do
    read -r sx sz <<< "$site"
    before=$(scan_max "$sx" 64 "$sz" "$sig")
    ctl tp "$sx" 64 "$sz" >/dev/null; ctl wait 5 >/dev/null
    echo "candidate $sx $sz before $sig=$before (block at 64: $(ctl_block_id $sx 64 $sz))"
    placed=$(ctl command "place structure $id $sx 64 $sz" | jq -r '.chat | join("\n")')
    echo "place $id at $sx $sz: $placed"
    if echo "$placed" | grep -q "Generated structure \"$id\""; then
      anchor=$(echo "$placed" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
      read -r ax ay az <<< "$anchor"
      ctl wait 60 >/dev/null
      after64=$(scan_max "$ax" 64 "$az" "$sig")
      echo "anchor $anchor after(scan64/80/96) $sig=$after64"
      echo "signature positions near anchor (48r, anchor/+16/+32):"
      { find_positions "$sig" "$ax" "$ay" "$az" 48; find_positions "$sig" "$ax" $((ay+16)) "$az" 48; find_positions "$sig" "$ax" $((ay+32)) "$az" 48; } | sort -u | head -20
      echo "grid counts:"
      for gx in -64 0 64; do for gz in -64 0 64; do
        c=$(scan_max $((ax+gx)) 64 $((az+gz)) "$sig")
        echo " grid $((ax+gx)) $((az+gz)) scanMax(y64/80/96)=$c"
      done; done
      # polled readback of the first signature position
      pos=$({ find_positions "$sig" "$ax" "$ay" "$az" 48; find_positions "$sig" "$ax" $((ay+16)) "$az" 48; find_positions "$sig" "$ax" $((ay+32)) "$az" 48; } | sort -u | head -1)
      if [ -n "$pos" ]; then
        read -r px py pz <<< "$pos"
        ctl tp "$px" "$py" "$pz" >/dev/null; ctl wait 10 >/dev/null
        echo "first signature position $pos ctl block: $(ctl_block_id $px $py $pz)"
      fi
      echo "PROBE_ACCEPTED $id site=$sx,$sz anchor=$ax,$ay,$az after=$after64"
      return 0
    fi
    ctl wait 20 >/dev/null
  done
  echo "PROBE_FAILED $id no candidate accepted"
  return 1
}

probe_place mns:giant_skull minecraft:nether_wart_block "2112 0" "2176 0" "2240 0" "2112 64" "2240 64" "2048 0"
probe_place mns:nether_wart_farm minecraft:nether_wart "2432 0" "2496 0" "2560 0" "2432 64" "2560 64" "2368 0"
probe_place mns:train minecraft:gilded_blackstone "2752 0" "2816 0" "2880 0" "2752 64" "2880 64" "2688 0"
echo "PROBE DONE"
