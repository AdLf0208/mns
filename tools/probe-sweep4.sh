#!/usr/bin/env bash
# Probe (slice 9 / sweep4, before final harness): place the three sweep-4
# structures at fresh east sites (x>4608), learn anchor behaviour and exact
# signature counts by matching find-block results against the carried .nbt
# palettes (tools/nbt.py counts, re-derived before playing):
#  - medium_crimson_fungus_2 (1_21_0/nature/medium_crimson_fungus_2, 12x17x10):
#    120 minecraft:nether_wart_block, first [2,8,5]
#  - medium_warped_fungus (1_21_0/nature/medium_warped_fungus_1, 9x22x9):
#    179 minecraft:warped_wart_block, first [0,11,3]
#  - crimson_forge (1_21_5/crimson_forge, 19x12x16):
#    188 minecraft:polished_granite, first [0,0,1]
# All three: structure size 1 (pin depth bound 0..=20), no
# max_distance_from_center key (pin defaults 80/4064 in range), start_height
# absolute 0, single-element start pools of weight 1, processors minecraft:empty.
# On refusal, print the chunk-centre+7 column top (the pin liquid-top start
# check cell) before suspecting the carry.
# Not a gate leg: output feeds the exact sites/thresholds in tools/e2e.sh.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep4}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep4-slice9.log}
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
column_top() {
  local x=$1 z=$2 y id
  for y in $(seq 120 -1 30); do
    id=$(ctl_block_id "$x" "$y" "$z")
    case "$id" in
      minecraft:air|minecraft:cave_air|"") continue ;;
      *) echo "$id@$y"; return 0 ;;
    esac
  done
  echo "none"
}

rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MnsSweep4 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles past the slice-8 tiles (which end at x=4608):
# each tile 320x128 blocks = 21x9 = 189 chunks, under the 256 cap.
for area in "4608 -128 4928 0" "4608 0 4928 128" "4928 -128 5248 0" "4928 0 5248 128" "5248 -128 5568 0" "5248 0 5568 128" "5568 -128 5888 0" "5568 0 5888 128"; do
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
    if [ "$before" != 0 ]; then
      echo "candidate $sx $sz skipped: signature already present before placement"
      continue
    fi
    placed=$(ctl command "place structure $id $sx 64 $sz" | jq -r '.chat | join("\n")')
    echo "place $id at $sx $sz: $placed"
    if echo "$placed" | grep -q "Generated structure \"$id\""; then
      anchor=$(echo "$placed" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
      read -r ax ay az <<< "$anchor"
      ctl wait 60 >/dev/null
      after_anchor=$(scan_max "$ax" "$ay" "$az" "$sig")
      echo "anchor $anchor after(scan anchor/+16/+32) $sig=$after_anchor"
      echo "signature positions near anchor (48r, anchor/+16/+32):"
      { find_positions "$sig" "$ax" "$ay" "$az" 48; find_positions "$sig" "$ax" $((ay+16)) "$az" 48; find_positions "$sig" "$ax" $((ay+32)) "$az" 48; } | sort -u | head -20
      pos=$({ find_positions "$sig" "$ax" "$ay" "$az" 48; find_positions "$sig" "$ax" $((ay+16)) "$az" 48; find_positions "$sig" "$ax" $((ay+32)) "$az" 48; } | sort -u | head -1)
      if [ -n "$pos" ]; then
        read -r px py pz <<< "$pos"
        ctl tp "$px" "$py" "$pz" >/dev/null; ctl wait 10 >/dev/null
        echo "first signature position $pos ctl block: $(ctl_block_id $px $py $pz)"
      else
        echo "no signature position at anchor/+16/+32; grid positions:"
        find_grid "$sig" "$ax" "$ay" "$az" | sort -u | head -20
      fi
      echo "PROBE_ACCEPTED $id site=$sx,$sz anchor=$ax,$ay,$az after=$after_anchor"
      return 0
    fi
    ccx=$(( (sx/16)*16 + 7 )); ccz=$(( (sz/16)*16 + 7 ))
    echo "candidate $sx $sz refused; chunk-centre-top=$ccx,$ccz=$(column_top "$ccx" "$ccz") centre-top=$(column_top "$sx" "$sz") block@64=$(ctl_block_id $sx 64 $sz)"
    ctl wait 20 >/dev/null
  done
  echo "PROBE_FAILED $id no candidate accepted"
  return 1
}

probe_place mns:medium_crimson_fungus_2 minecraft:nether_wart_block "4672 0" "4736 0" "4800 0" "4672 64" "4736 64" "4864 0" "4672 -64" "4608 0"
probe_place mns:medium_warped_fungus minecraft:warped_wart_block "4992 0" "5056 0" "5120 0" "4992 64" "5056 64" "4992 -64" "5184 0" "4928 0"
probe_place mns:crimson_forge minecraft:polished_granite "5312 0" "5376 0" "5440 0" "5312 64" "5376 64" "5312 -64" "5504 0" "5568 0"
echo "PROBE DONE"
