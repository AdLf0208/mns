#!/usr/bin/env bash
# Probe (slice 19 / sweep14, before final harness): place the seven
# very_small_* ruins at fresh LOW sites east of x=28288 (past the slice-18
# tiles), learning exact sites. Signatures re-derived with tools/nbt.py from
# the carried templates (evidence derivation-slice19.txt):
#  - AX very_small_blackstone (1_21_0/ruins/very_small_blackstone_1, 3x5x2,
#    processors minecraft:empty): EXACTLY 3 minecraft:polished_blackstone_bricks,
#    first [1,1,0]; threshold >=2 (count >=3). Second block:
#    minecraft:polished_blackstone_brick_slab x2, first [1,4,0].
#  - AY very_small_blackstone_2 (_2, 2x5x4): EXACTLY 4
#    minecraft:polished_blackstone_brick_slab, first [0,1,3]; >=2. Second:
#    minecraft:cracked_polished_blackstone_bricks x3.
#  - AZ very_small_blackstone_3 (_3, 2x5x3): EXACTLY 3
#    minecraft:cracked_polished_blackstone_bricks, first [0,1,1]; >=2. Second:
#    minecraft:polished_blackstone_bricks x2.
#  - BA very_small_blackstone_4 (_4, 2x4x1): 1 each cracked/polished bricks,
#    wall, stairs; signature cracked x1 first [1,1,0]; >=1. Second:
#    minecraft:polished_blackstone_bricks x1.
#  - BB very_small_nether_brick: patch 5 (slice 19) rewires its start_pool to
#    mns:very_small_nether_brick_start_pool -> very_small_nether_brick_1
#    (3x4x3) because the jar wires it to the blackstone pool and leaves its
#    own pool/template dead (upstream copy-paste defect, derivation-slice19.txt).
#    EXACTLY 3 minecraft:cracked_nether_bricks, first [1,1,0]; >=2. Second:
#    minecraft:nether_brick_slab x2.
#  - BC very_small_nether_brick_2 (_2, 2x4x2): EXACTLY 2
#    minecraft:nether_bricks, first [1,1,1]; >=1. Second:
#    minecraft:nether_brick_slab x1.
#  - BD very_small_nether_brick_3 (_3, 2x4x2): EXACTLY 3
#    minecraft:cracked_nether_bricks, first [1,1,0]; >=2. Second:
#    minecraft:nether_brick_wall x1.
# All seven: structure size 1 (pin depth bound 0..=20), no max_distance key
# (pin defaults 80/4064), start_height absolute 0, single-element start pools
# weight 1, no jigsaw blocks, horizon:start_checks liquid=top, piece_limited
# highest_land + no_liquid.
#
# Terrain: fresh sites past the slice-18 tiles are unmeasured; the centre
# column top AND the chunk +7,+7 start-check column top are measured per site
# BEFORE placing; a site is "low" when BOTH tops are y<=80 and not
# water/lava/ice (slice-11..18 lesson). Acceptance needs the threshold AND
# TWO distinct polled ctl block readbacks (signature cell + second-block cell).
# Not a gate leg: output feeds the exact sites in tools/e2e.sh.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep14}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep14-slice19.log}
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
# first_pos <block> <ax> <ay> <az>: nearest position at anchor/+16/+32 scans,
# else the +/-64 grid (probe pattern, slices 7-18).
first_pos() {
  local block=$1 ax=$2 ay=$3 az=$4 pos
  pos=$({ find_positions "$block" "$ax" "$ay" "$az" 48; find_positions "$block" "$ax" $((ay+16)) "$az" 48; find_positions "$block" "$ax" $((ay+32)) "$az" 48; } | sort -u | head -1)
  if [ -z "$pos" ]; then
    pos=$({ find_grid "$block" "$ax" "$ay" "$az"; } | sort -u | head -1)
  fi
  echo "$pos"
}

rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MnsSweep14 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles PAST slice-18 tiles (which end at x=28288),
# covering candidates x=28288..30848, z=-256..256: each tile 320x128 (160 chunks).
for x0 in 28288 28608 28928 29248 29568 29888 30208 30528; do
  for z0 in -256 -128 0 128; do
    area="$x0 $z0 $((x0 + 320)) $((z0 + 128))"
    echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
  done
done
ctl wait 40 >/dev/null

probe_place() {
  local id=$1 sig=$2 thr=$3 second=$4 label=$5; shift 5
  echo "== PROBE $label $id signature $sig threshold $thr second $second"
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
      pos=$(first_pos "$sig" "$ax" "$ay" "$az")
      if [ -n "$pos" ]; then
        read -r px py pz <<< "$pos"
        rb=$(poll_block_eq "$px" "$py" "$pz" "$sig")
        echo "first signature position $pos polled ctl block: $rb (expected $sig)"
      else
        echo "no signature position anywhere in grid"
        rb="NONE"
      fi
      pos2=$(first_pos "$second" "$ax" "$ay" "$az")
      if [ -n "$pos2" ]; then
        read -r qx qy qz <<< "$pos2"
        rb2=$(poll_block_eq "$qx" "$qy" "$qz" "$second")
        echo "second-block position $pos2 polled ctl block: $rb2 (expected $second)"
      else
        echo "no second-block position anywhere in grid"
        rb2="NONE"
      fi
      best=$after_anchor; [ "$after_site" -gt "$best" ] && best=$after_site
      if [ "$best" -ge "$thr" ] && [ "$rb" = "$sig" ] && [ "$rb2" = "$second" ]; then
        echo "PROBE_ACCEPTED $label $id site=$sx,$sz anchor=$ax,$ay,$az after=$best threshold=$thr centre-top=$top chunk+7-top=$top7 pos=$pos readback=$rb pos2=$pos2 readback2=$rb2"
        return 0
      fi
      echo "PROBE_REJECTED $label $id at $sx $sz (after=$best thr=$thr readback=$rb readback2=$rb2); trying next low candidate"
      continue
    fi
    echo "candidate $sx $sz refused; chunk-centre-top=$ccx,$ccz=$top7 centre-top=$top"
    ctl wait 20 >/dev/null
  done
  echo "PROBE_FAILED $label $id no low candidate accepted"
  return 1
}

probe_place mns:very_small_blackstone minecraft:polished_blackstone_bricks 2 minecraft:polished_blackstone_brick_slab AX "28352 0" "28480 64" "28608 -64" "28736 128" "28864 -128" "28992 0" "29120 64" "29248 -64" "29376 128" "29504 -128" "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128" "30272 0" "30400 64" "30528 -64" "30656 128" "30784 -128"
probe_place mns:very_small_blackstone_2 minecraft:polished_blackstone_brick_slab 2 minecraft:cracked_polished_blackstone_bricks AY "28736 128" "28864 -128" "28992 0" "29120 64" "29248 -64" "29376 128" "29504 -128" "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128" "30272 0" "30400 64" "30528 -64" "30656 128" "30784 -128"
probe_place mns:very_small_blackstone_3 minecraft:cracked_polished_blackstone_bricks 2 minecraft:polished_blackstone_bricks AZ "29120 64" "29248 -64" "29376 128" "29504 -128" "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128" "30272 0" "30400 64" "30528 -64" "30656 128" "30784 -128"
probe_place mns:very_small_blackstone_4 minecraft:cracked_polished_blackstone_bricks 1 minecraft:polished_blackstone_bricks BA "29504 -128" "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128" "30272 0" "30400 64" "30528 -64" "30656 128" "30784 -128"
probe_place mns:very_small_nether_brick minecraft:cracked_nether_bricks 2 minecraft:nether_brick_slab BB "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128" "30272 0" "30400 64" "30528 -64" "30656 128" "30784 -128"
probe_place mns:very_small_nether_brick_2 minecraft:nether_bricks 1 minecraft:nether_brick_slab BC "29888 -64" "30016 128" "30144 -128" "30272 0" "30400 64" "30528 -64" "30656 128" "30784 -128"
probe_place mns:very_small_nether_brick_3 minecraft:cracked_nether_bricks 2 minecraft:nether_brick_wall BD "30016 128" "30144 -128" "30272 0" "30400 64" "30528 -64" "30656 128" "30784 -128"
echo "PROBE DONE"
