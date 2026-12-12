#!/usr/bin/env bash
# Probe (slice 13 / sweep8, before final harness): place the three sweep-8
# structures at fresh LOW sites past the slice-12 tiles (east of x=13568),
# learning anchor behaviour and exact signature counts. Signatures
# re-derived with tools/nbt.py from the carried templates (shipped-zip
# entries byte-identical, measured before playing):
#  - circle_nether_brick (1_21_5/ruins/circle_nether_brick, 17x10x17,
#    start-pool processors mns:circle_nether_brick_spawners):
#    EXACTLY 39 minecraft:cracked_nether_bricks, first [0,1,7] (also 24
#    nether_bricks, 2 spawners); threshold >=19.
#  - large_nether_brick (1_21_0/ruins/large_nether_brick, 22x9x10,
#    processors minecraft:empty):
#    EXACTLY 33 minecraft:cracked_nether_bricks, first [0,1,3] (also 29
#    nether_bricks); threshold >=16.
#  - lava_pool (1_21_0/lava_pool, 23x5x22, processors minecraft:empty):
#    EXACTLY 80 minecraft:nether_bricks, first [4,1,9] (also 55 soul_sand,
#    43 soul_soil); threshold >=40. Its jigsaw block [2,0,0]
#    (mns:lava_pool_top) couples to the lower side piece
#    (1_21_0/lava_pool_lower, 23x3x22: 18 lava, 4 ancient_debris,
#    1 gold_block, 0 nether_bricks), so nether_bricks is unchanged by it.
# All three: structure size 1 (pin depth bound 0..=20, start.rs:341-343),
# no max_distance_from_center key (pin defaults 80/4064 in 1..=128 /
# 1..=4064, start.rs:324-336), start_height absolute 0, single-element
# start pools of weight 1, horizon:start_checks liquid=top.
#
# Terrain: fresh sites past the slice-12 tiles are unmeasured; the centre
# column top AND the chunk +7,+7 start-check column top are measured
# per site BEFORE placing; a site is "low" when BOTH tops are at
# y<=80 and is not water/lava/ice (slice-11/12 lesson).
# Not a gate leg: output feeds the exact sites/thresholds in tools/e2e.sh.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep8}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep8-slice13.log}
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
ctl open MnsSweep8 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles PAST slice-12 tiles (which end at x=13568),
# covering candidates x=13568..16768, z=-256..256: each tile 320x128.
for area in "13568 -256 13888 -128" "13568 -128 13888 0" "13568 0 13888 128" "13568 128 13888 256" \
            "13888 -256 14208 -128" "13888 -128 14208 0" "13888 0 14208 128" "13888 128 14208 256" \
            "14208 -256 14528 -128" "14208 -128 14528 0" "14208 0 14528 128" "14208 128 14528 256" \
            "14528 -256 14848 -128" "14528 -128 14848 0" "14528 0 14848 128" "14528 128 14848 256" \
            "14848 -256 15168 -128" "14848 -128 15168 0" "14848 0 15168 128" "14848 128 15168 256" \
            "15168 -256 15488 -128" "15168 -128 15488 0" "15168 0 15488 128" "15168 128 15488 256" \
            "15488 -256 15808 -128" "15488 -128 15808 0" "15488 0 15808 128" "15488 128 15808 256" \
            "15808 -256 16128 -128" "15808 -128 16128 0" "15808 0 16128 128" "15808 128 16128 256" \
            "16128 -256 16448 -128" "16128 -128 16448 0" "16128 0 16448 128" "16128 128 16448 256" \
            "16448 -256 16768 -128" "16448 -128 16768 0" "16448 0 16768 128" "16448 128 16768 256"; do
  echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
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
        AF) echo "circle_nether_brick extra counts: nether_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:nether_bricks) spawner=$(scan_max3 "$ax" "$ay" "$az" minecraft:spawner)" ;;
        AG) echo "large_nether_brick extra counts: nether_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:nether_bricks) red_nether_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:red_nether_bricks)" ;;
        AH) echo "lava_pool extra counts: soul_sand=$(scan_max3 "$ax" "$ay" "$az" minecraft:soul_sand) lava=$(scan_max3 "$ax" "$ay" "$az" minecraft:lava) gold_block=$(scan_max3 "$ax" "$ay" "$az" minecraft:gold_block)" ;;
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

probe_place mns:circle_nether_brick minecraft:cracked_nether_bricks 19 AF "13696 0" "13824 64" "13952 -64" "14080 0" "14208 64" "14336 -64" "14464 0" "14592 64" "14720 -64" "14848 0" "14976 64" "15104 -128" "15232 0" "15360 64" "15488 -64" "15616 0" "15744 128" "15872 -128" "16000 0" "16128 64" "16256 -64" "16384 0" "16512 64" "16640 -64"
probe_place mns:large_nether_brick minecraft:cracked_nether_bricks 16 AG "13696 -128" "13952 128" "14208 -64" "14464 64" "14720 0" "14976 -128" "15232 64" "15488 0" "15744 -64" "16000 128" "16256 0" "16512 -128"
probe_place mns:lava_pool minecraft:nether_bricks 40 AH "13696 128" "13952 0" "14208 -128" "14464 -64" "14720 128" "14976 0" "15232 -128" "15488 64" "15744 0" "16000 -64" "16256 128" "16512 0"
echo "PROBE DONE"
