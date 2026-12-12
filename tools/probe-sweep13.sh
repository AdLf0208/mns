#!/usr/bin/env bash
# Probe (slice 18 / sweep13, before final harness): place the three sweep-13
# structures at fresh LOW sites east of x=24128 (past the slice-17 tiles),
# learning anchor behaviour, reachable signature counts (large_house_1 is a
# large 47x45x21 piece: placement/scan bounds may clip the count), and exact
# sites. Signatures re-derived here with tools/nbt.py from the carried
# templates (packaged .hmod entries 26216/9896/34751 B, byte-identical to the
# port files; evidence derivation-slice18.txt):
#  - AU large_house_1 (1_21_9/houses/large_house_1, 47x45x21,
#    processors mns:large_house_spawners):
#    EXACTLY 1336 minecraft:polished_blackstone_bricks, first [4,0,12] (also
#    629 nether_bricks, 411 warped_planks); tentative threshold >=668 (half).
#    The probe must confirm the reachable count within the anchor scans
#    before that threshold is fixed for the final harness.
#  - AV medium_house_2 (1_21_5/houses/medium_house_2, 19x14x11,
#    processors mns:piglin_spawners):
#    EXACTLY 113 minecraft:polished_blackstone_bricks, first [4,1,4] (also 89
#    blackstone, 85 crimson_planks); threshold >=56 (floor of half).
#  - AW nether_tower (1_21_4/nether_tower, 23x46x23,
#    processors minecraft:empty):
#    EXACTLY 1030 minecraft:polished_blackstone, first [1,3,1] (also 1016
#    deepslate_bricks, 625 cobbled_deepslate); threshold >=515 (half).
# All three: structure size 1 (pin depth bound 0..=20, start.rs:341-343),
# no max_distance_from_center key (pin defaults 80/4064 in 1..=128 /
# 1..=4064, start.rs:324-336), start_height absolute 0, single-element
# start pools of weight 1, no jigsaw blocks in any template (single piece
# each), horizon:start_checks liquid=top, piece_limited highest_land
# (large_house_1/nether_tower) / lowest_land (medium_house_2), no_liquid.
#
# Terrain: fresh sites past the slice-16 tiles are unmeasured; the centre
# column top AND the chunk +7,+7 start-check column top are measured
# per site BEFORE placing; a site is "low" when BOTH tops are at
# y<=80 and is not water/lava/ice (slice-11/12/13 lesson).
# Not a gate leg: output feeds the exact sites/thresholds in tools/e2e.sh.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep13}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep13-slice18.log}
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
ctl open MnsSweep13 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles PAST slice-17 tiles (which end at x=24128),
# covering candidates x=24128..28288, z=-256..256: each tile 320x128.
for x0 in 24128 24448 24768 25088 25408 25728 26048 26368 26688 27008 27328 27648 27968; do
  for z0 in -256 -128 0 128; do
    area="$x0 $z0 $((x0 + 320)) $((z0 + 128))"
    echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
  done
done
ctl wait 40 >/dev/null

probe_place() {
  local id=$1 sig=$2 thr=$3 label=$4; shift 4
  echo "== PROBE $label $id signature $sig threshold $thr"
  for site in "$@"; do
    read -r sx sz <<< "$site"
    ctl tp "$sx" 80 "$sz" >/dev/null; ctl wait 10 >/dev/null
    top=$(column_top "$sx" "$sz")
    ccx=$(( (sx/16)*16 + 7 )); ccz=$(( (sz/16)*16 + 7 ))
    top7=$(column_top "$ccx" "$ccz")
    echo "candidate $sx $sz centre-top=$top chunk+7-top=$top7 (checked before placing)"
    if ! is_low "$top" || ! is_low "$top7"; then
      echo "candidate $sx $sz skipped before placing: centre-top $top chunk+7-top $top7 not both low (y<=80, non-liquid)"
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
      case "$label" in
        AU) echo "large_house_1 extra counts: nether_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:nether_bricks) warped_planks=$(scan_max3 "$ax" "$ay" "$az" minecraft:warped_planks) blackstone=$(scan_max3 "$ax" "$ay" "$az" minecraft:blackstone)" ;;
        AV) echo "medium_house_2 extra counts: blackstone=$(scan_max3 "$ax" "$ay" "$az" minecraft:blackstone) crimson_planks=$(scan_max3 "$ax" "$ay" "$az" minecraft:crimson_planks)" ;;
        AW) echo "nether_tower extra counts: deepslate_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:deepslate_bricks) cobbled_deepslate=$(scan_max3 "$ax" "$ay" "$az" minecraft:cobbled_deepslate) red_nether_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:red_nether_bricks)" ;;
      esac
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

probe_place mns:large_house_1 minecraft:polished_blackstone_bricks 668 AU "24192 0" "24320 64" "24448 -64" "24576 128" "24704 -128" "24832 0" "24960 64" "25088 -64" "25216 128" "25344 -128" "25472 0" "25600 64" "25728 -64" "25856 128" "25984 -128" "26112 0" "26240 64" "26368 -64" "26496 128" "26624 -128" "26752 0" "26880 64" "27008 -64" "27136 128"
probe_place mns:medium_house_2 minecraft:polished_blackstone_bricks 56 AV "26240 64" "26368 -64" "26496 128" "26624 -128" "26752 0" "26880 64" "27008 -64" "27136 128" "27264 -128" "27392 0" "27520 64" "27648 -64" "27776 128" "27904 -128" "28032 0" "28160 64"
probe_place mns:nether_tower minecraft:polished_blackstone 515 AW "26240 -128" "26368 0" "26496 64" "26624 -64" "26752 128" "26880 -128" "27008 0" "27136 64" "27264 -64" "27392 128" "27520 -128" "27648 0" "27776 64" "27904 -64" "28032 128" "28160 -128" "28288 0"
echo "PROBE DONE"
