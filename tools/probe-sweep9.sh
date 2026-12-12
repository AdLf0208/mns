#!/usr/bin/env bash
# Probe (slice 14 / sweep9, before final harness): place the three sweep-9
# structures at fresh LOW sites past the slice-13 tiles (east of x=16768),
# learning anchor behaviour and exact signature counts. Signatures
# re-derived with tools/nbt.py from the carried templates (shipped-zip
# entries byte-identical, measured before playing):
#  - circle_blackstone (1_21_0/ruins/circle_blackstone, 15x6x18,
#    start-pool processors mns:wither_skeleton_spawners):
#    EXACTLY 22 minecraft:polished_blackstone_bricks, first [0,0,5] (also 17
#    cracked_polished_blackstone_bricks, 1 spawner); threshold >=11.
#  - small_nether_brick (1_21_0/ruins/small_nether_brick, 10x8x11,
#    processors minecraft:empty):
#    EXACTLY 17 minecraft:cracked_nether_bricks, first [1,1,2] (also 14
#    nether_bricks); threshold >=8.
#  - ruined_portal (1_21_0/ruins/ruined_portal, 13x13x18, processors
#    minecraft:empty):
#    EXACTLY 19 minecraft:deepslate_tile_slab, first [7,0,11] (also 38 lava,
#    16 soul_sand); threshold >=9.
# All three: structure size 1 (pin depth bound 0..=20, start.rs:341-343),
# no max_distance_from_center key (pin defaults 80/4064 in 1..=128 /
# 1..=4064, start.rs:324-336), start_height absolute 0, single-element
# start pools of weight 1, horizon:start_checks liquid=top, no jigsaw
# blocks in any template (single piece each).
#
# Terrain: fresh sites past the slice-13 tiles are unmeasured; the centre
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
LEG=${LEG:-probe-sweep9}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep9-slice14.log}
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
ctl open MnsSweep9 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles PAST slice-13 tiles (which end at x=16768),
# covering candidates x=16768..19968, z=-256..256: each tile 320x128.
for area in "16768 -256 17088 -128" "16768 -128 17088 0" "16768 0 17088 128" "16768 128 17088 256" \
            "17088 -256 17408 -128" "17088 -128 17408 0" "17088 0 17408 128" "17088 128 17408 256" \
            "17408 -256 17728 -128" "17408 -128 17728 0" "17408 0 17728 128" "17408 128 17728 256" \
            "17728 -256 18048 -128" "17728 -128 18048 0" "17728 0 18048 128" "17728 128 18048 256" \
            "18048 -256 18368 -128" "18048 -128 18368 0" "18048 0 18368 128" "18048 128 18368 256" \
            "18368 -256 18688 -128" "18368 -128 18688 0" "18368 0 18688 128" "18368 128 18688 256" \
            "18688 -256 19008 -128" "18688 -128 19008 0" "18688 0 19008 128" "18688 128 19008 256" \
            "19008 -256 19328 -128" "19008 -128 19328 0" "19008 0 19328 128" "19008 128 19328 256" \
            "19328 -256 19648 -128" "19328 -128 19648 0" "19328 0 19648 128" "19328 128 19648 256" \
            "19648 -256 19968 -128" "19648 -128 19968 0" "19648 0 19968 128" "19648 128 19968 256"; do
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
        AI) echo "circle_blackstone extra counts: cracked_polished_blackstone_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:cracked_polished_blackstone_bricks) spawner=$(scan_max3 "$ax" "$ay" "$az" minecraft:spawner)" ;;
        AJ) echo "small_nether_brick extra counts: nether_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:nether_bricks) red_nether_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:red_nether_bricks)" ;;
        AK) echo "ruined_portal extra counts: lava=$(scan_max3 "$ax" "$ay" "$az" minecraft:lava) soul_sand=$(scan_max3 "$ax" "$ay" "$az" minecraft:soul_sand) obsidian=$(scan_max3 "$ax" "$ay" "$az" minecraft:obsidian)" ;;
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

probe_place mns:circle_blackstone minecraft:polished_blackstone_bricks 11 AI "16896 0" "17024 64" "17152 -64" "17280 128" "17408 -128" "17536 0" "17664 0" "17792 64" "17920 -64" "18048 128" "18176 -128" "18304 0" "18432 0" "18560 64" "18688 -64" "18816 128" "18944 -128" "19072 0" "19200 0" "19328 64" "19456 -64" "19584 128" "19712 -128" "19840 0"
probe_place mns:small_nether_brick minecraft:cracked_nether_bricks 8 AJ "16896 -128" "17024 128" "17152 -64" "17280 64" "17408 0" "17536 -128" "17664 -128" "17792 128" "17920 -64" "18048 64" "18176 0" "18304 -128" "18432 128" "18560 -64" "18688 0" "18816 64" "18944 -128" "19072 128" "19200 -64" "19328 0"
probe_place mns:ruined_portal minecraft:deepslate_tile_slab 9 AK "16896 128" "17024 -128" "17152 0" "17280 64" "17408 -64" "17536 128" "17664 128" "17792 -128" "17920 0" "18048 64" "18176 -64" "18304 128" "18432 -128" "18560 0" "18688 64" "18816 -64" "18944 128" "19072 -128" "19200 0" "19328 64"
echo "PROBE DONE"
