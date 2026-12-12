#!/usr/bin/env bash
# Probe (slice 10 / sweep5, before final harness): place the three sweep-5
# structures at fresh LOW sites east of x=5888, learning anchor behaviour and
# exact signature counts. Signatures re-derived with tools/nbt.py:
#  - medium_warped_fungus_2 (1_21_0/nature/medium_warped_fungus_2, 13x14x8):
#    116 minecraft:warped_wart_block, first [0,6,2]; threshold >=58.
#    Land search lowest_land.
#  - warped_pool (1_21_0/warped_pool, 15x12x15): the pointer's 42 is
#    minecraft:warped_wart_block (first [4,3,11]; also 39 warped_nylium);
#    threshold >=21 on warped_wart_block. Its jigsaw block [5,0,0]
#    (mns:warped_pool_top, down_west) couples to side_pool
#    (1_21_0/warped_pool_lower, 15x7x15: 26 more warped_wart_block, 38
#    warped_nylium); probe counts both to learn whether the side piece
#    attaches at size 1. Land search highest_land.
#  - soul_fire (1_21_0/soul_fire, 10x15x9):
#    92 minecraft:deepslate_brick_slab, first [1,10,4]; threshold >=46.
#    Land search highest_land.
# All three: structure size 1 (pin depth bound 0..=20, start.rs:341-343),
# no max_distance_from_center key (pin defaults 80/4064 in 1..=128 /
# 1..=4064, start.rs:324-336,341-343), start_height absolute 0,
# single-element start pools of weight 1, processors minecraft:empty.
#
# Terrain (probe-sweep5-slice10.log first survey + probe-sweep5b-slice10.log
# coarse grid): every centre top at x=5952..6528 (z=0/64/-64) was
# water@62 or a packed_ice cap, and the step-128 grid to x=7232 stayed
# water/ice on the z=0/64/-64 lanes -- ocean terrain the liquid-top
# start check refuses. Low land first appears around x=7360 (7360,0:
# snow at y64 over stone at y60; 7616,64: dirt at y64; 8128,-64: stone
# at y64; 8384,-128: grass_block at y70). Centre-column top AND the
# chunk +7,+7 start-check column top are measured per site BEFORE
# placing; a site is "low" when its centre top is at y<=80 and is not
# water/lava/ice.
# Not a gate leg: output feeds the exact sites/thresholds in tools/e2e.sh.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep5}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep5-slice10.log}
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
scan_max3() { local x=$1 y=$2 z=$3 sig=$4 best=0 c; for yy in "$y" $((y+16)) $((y+32)); do ctl tp "$x" "$yy" "$z" >/dev/null; ctl wait 10 >/dev/null; c=$(count "$sig"); [ "$c" -gt "$best" ] && best=$c; done; echo "$best"; }
find_positions() { local block=$1 cx=$2 cy=$3 cz=$4 radius=$5; ctl tp "$cx" "$cy" "$cz" >/dev/null; ctl wait 10 >/dev/null; ctl find-block "$block" "$radius" | jq -r '.nearest[]? | "\(.pos[0]) \(.pos[1]) \(.pos[2])"'; }
ctl_block_id() { ctl block "$1" "$2" "$3" 2>/dev/null | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true; }
find_grid() { local block=$1 ax=$2 ay=$3 az=$4 gx gy gz; for gx in -64 0 64; do for gz in -64 0 64; do for gy in 0 16 32; do find_positions "$block" $((ax+gx)) $((ay+gy)) $((az+gz)) 48; done; done; done; }
poll_block_eq() { local x=$1 y=$2 z=$3 want=$4 id="" try; ctl tp "$x" "$y" "$z" >/dev/null; ctl wait 10 >/dev/null; for try in 1 2 3 4 5 6 7 8 9 10; do id=$(ctl_block_id "$x" "$y" "$z"); [ "$id" = "$want" ] && break; ctl wait 10 >/dev/null; done; echo "$id"; }
column_top() {
  local x=$1 z=$2 y id
  for y in $(seq 140 -1 20); do
    id=$(ctl_block_id "$x" "$y" "$z")
    case "$id" in
      minecraft:air|minecraft:cave_air|"") continue ;;
      *) echo "$id@$y"; return 0 ;;
    esac
  done
  echo "none"
}
is_low() {
  # $1 = "block@y" centre top: low = y<=80 and not a liquid/ice cap.
  local t=$1
  local b=${t%@*}
  local y=${t##*@}
  case "$b" in minecraft:water|minecraft:lava|minecraft:ice|minecraft:packed_ice|minecraft:blue_ice) return 1 ;; esac
  [ "$y" != "$t" ] && [ "$y" -le 80 ]
}

rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MnsSweep5 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles past the slice-9 tiles (which end at x=5888),
# covering the measured low-land candidates (7360..8512, z=-256..256):
# each tile 320x128 blocks = 189 chunks, under the 256 cap (probe-sweep5b list).
for area in "5888 -256 6208 -128" "5888 -128 6208 0" "5888 0 6208 128" "5888 128 6208 256" \
            "6208 -256 6528 -128" "6208 -128 6528 0" "6208 0 6528 128" "6208 128 6528 256" \
            "6528 -256 6848 -128" "6528 -128 6848 0" "6528 0 6848 128" "6528 128 6848 256" \
            "6848 -256 7168 -128" "6848 -128 7168 0" "6848 0 7168 128" "6848 128 7168 256" \
            "7168 -256 7488 -128" "7168 -128 7488 0" "7168 0 7488 128" "7168 128 7488 256" \
            "7488 -256 7808 -128" "7488 -128 7808 0" "7488 0 7808 128" "7488 128 7808 256" \
            "7808 -256 8128 -128" "7808 -128 8128 0" "7808 0 8128 128" "7808 128 8128 256" \
            "8128 -256 8448 -128" "8128 -128 8448 0" "8128 0 8448 128" "8128 128 8448 256" \
            "8448 -256 8768 -128" "8448 -128 8768 0" "8448 0 8768 128" "8448 128 8768 256"; do
  echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
done
ctl wait 40 >/dev/null

probe_place() {
  # $1 id, $2 signature, $3 threshold, $4 label; rest are "x z" candidates.
  local id=$1 sig=$2 thr=$3 label=$4; shift 4
  echo "== PROBE $label $id signature $sig threshold $thr"
  for site in "$@"; do
    read -r sx sz <<< "$site"
    ctl tp "$sx" 80 "$sz" >/dev/null; ctl wait 10 >/dev/null
    top=$(column_top "$sx" "$sz")
    ccx=$(( (sx/16)*16 + 7 )); ccz=$(( (sz/16)*16 + 7 ))
    top7=$(column_top "$ccx" "$ccz")
    echo "candidate $sx $sz centre-top=$top chunk+7-top=$top7 (checked before placing)"
    if ! is_low "$top"; then
      echo "candidate $sx $sz skipped before placing: centre-top $top is not low (y<=80, non-liquid)"
      continue
    fi
    before=$(scan_max3 "$sx" 64 "$sz" "$sig")
    echo "candidate $sx $sz before $sig=$before"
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
      after_anchor=$(scan_max3 "$ax" "$ay" "$az" "$sig")
      after_site=$(scan_max3 "$sx" 64 "$sz" "$sig")
      echo "anchor $anchor after(anchor) $sig=$after_anchor after(site) $sig=$after_site"
      if [ "$label" = "X" ]; then
        echo "warped_pool extra counts: warped_nylium(anchor)=$(scan_max3 "$ax" "$ay" "$az" minecraft:warped_nylium) nether_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:nether_bricks) soul_sand=$(scan_max3 "$ax" "$ay" "$az" minecraft:soul_sand) lava=$(scan_max3 "$ax" "$ay" "$az" minecraft:lava) chest=$(scan_max3 "$ax" "$ay" "$az" minecraft:chest)"
      fi
      pos=$({ find_positions "$sig" "$ax" "$ay" "$az" 48; find_positions "$sig" "$ax" $((ay+16)) "$az" 48; find_positions "$sig" "$ax" $((ay+32)) "$az" 48; } | sort -u | head -1)
      if [ -z "$pos" ]; then
        echo "no signature position at anchor/+16/+32; grid positions:"
        find_grid "$sig" "$ax" "$ay" "$az" | sort -u | head -20
        pos=$({ find_grid "$sig" "$ax" "$ay" "$az"; } | sort -u | head -1)
      fi
      if [ -n "$pos" ]; then
        read -r px py pz <<< "$pos"
        rb=$(poll_block_eq "$px" "$py" "$pz" "$sig")
        echo "first signature position $pos polled ctl block: $rb (expected $sig)"
      else
        echo "no signature position anywhere in grid"
        rb="NONE"
      fi
      best=$after_anchor; [ "$after_site" -gt "$best" ] && best=$after_site
      if [ "$best" -ge "$thr" ] && [ "$rb" = "$sig" ]; then
        echo "PROBE_ACCEPTED $label $id site=$sx,$sz anchor=$ax,$ay,$az after=$best threshold=$thr centre-top=$top chunk+7-top=$top7 pos=$pos readback=$rb"
        return 0
      fi
      echo "PROBE_REJECTED $label $id at $sx $sz (after=$best thr=$thr readback=$rb); trying next low candidate"
      continue
    fi
    echo "candidate $sx $sz refused; chunk-centre-top=$ccx,$ccz=$top7 centre-top=$top"
    ctl wait 20 >/dev/null
  done
  echo "PROBE_FAILED $label $id no low candidate accepted"
  return 1
}

probe_place mns:medium_warped_fungus_2 minecraft:warped_wart_block 58 W "7360 0" "8128 0" "7744 0" "7488 -64" "7360 256"
probe_place mns:warped_pool minecraft:warped_wart_block 21 X "7616 64" "8128 -64" "8384 0" "8512 0"
probe_place mns:soul_fire minecraft:deepslate_brick_slab 46 Y "8384 -128" "8256 -64" "7872 -64" "7360 -256"
echo "PROBE DONE"
