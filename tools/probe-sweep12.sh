#!/usr/bin/env bash
# Probe (slice 17 / sweep12, before final harness): place the three sweep-12
# structures at fresh LOW sites past x=20608 (east of the slice-16 tiles),
# learning anchor behaviour and exact signature counts. Signatures
# re-derived here with tools/nbt.py from the carried templates (packaged
# .hmod entries 933/1174/586 B, byte-identical to the port files;
# evidence derivation-slice17.txt):
#  - bridge_4 (1_21_0/bridges/bridge_4, 5x5x13,
#    processors minecraft:empty):
#    EXACTLY 23 minecraft:polished_blackstone_bricks, first [1,1,2] (also 24
#    basalt, 18 crimson_fence_gate, 4 soul_lantern); threshold >=11.
#  - bridge_5 (1_21_0/bridges/bridge_5, 9x5x13,
#    processors minecraft:empty):
#    EXACTLY 35 minecraft:polished_blackstone_bricks, first [0,1,1] (also 30
#    basalt, 24 crimson_fence_gate, 3 soul_lantern); threshold >=17.
#  - bridge_6 (1_21_0/bridges/bridge_6, 5x5x5,
#    processors minecraft:empty):
#    EXACTLY 11 minecraft:polished_blackstone_bricks, first [1,1,0]
#    (also 11 basalt, 6 crimson_fence_gate, 2 soul_lantern); threshold >=5.
# All three: structure size 1 (pin depth bound 0..=20, start.rs:341-343),
# no max_distance_from_center key (pin defaults 80/4064 in 1..=128 /
# 1..=4064, start.rs:324-336), start_height absolute 0, single-element
# start pools of weight 1, no jigsaw blocks in any template (single piece
# each). Bridges: piece_limited min_y 30 / max_y 32, lowest_land,
# start_checks min_y 30 / max_y 32.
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
LEG=${LEG:-probe-sweep12}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep12-slice17.log}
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
ctl open MnsSweep12 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles PAST slice-16 tiles (which end at x=20608),
# covering candidates x=20608..24128, z=-256..256: each tile 320x128.
for area in "20608 -256 20928 -128" "20608 -128 20928 0" "20608 0 20928 128" "20608 128 20928 256" "20928 -256 21248 -128" "20928 -128 21248 0" "20928 0 21248 128" "20928 128 21248 256" "21248 -256 21568 -128" "21248 -128 21568 0" "21248 0 21568 128" "21248 128 21568 256" "21568 -256 21888 -128" "21568 -128 21888 0" "21568 0 21888 128" "21568 128 21888 256" "21888 -256 22208 -128" "21888 -128 22208 0" "21888 0 22208 128" "21888 128 22208 256" "22208 -256 22528 -128" "22208 -128 22528 0" "22208 0 22528 128" "22208 128 22528 256" "22528 -256 22848 -128" "22528 -128 22848 0" "22528 0 22848 128" "22528 128 22848 256" "22848 -256 23168 -128" "22848 -128 23168 0" "22848 0 23168 128" "22848 128 23168 256" "23168 -256 23488 -128" "23168 -128 23488 0" "23168 0 23488 128" "23168 128 23488 256" "23488 -256 23808 -128" "23488 -128 23808 0" "23488 0 23808 128" "23488 128 23808 256" "23808 -256 24128 -128" "23808 -128 24128 0" "23808 0 24128 128" "23808 128 24128 256"; do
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
        AR) echo "bridge_4 extra counts: basalt=$(scan_max3 "$ax" "$ay" "$az" minecraft:basalt) crimson_fence_gate=$(scan_max3 "$ax" "$ay" "$az" minecraft:crimson_fence_gate) soul_lantern=$(scan_max3 "$ax" "$ay" "$az" minecraft:soul_lantern)" ;;
        AS) echo "bridge_5 extra counts: basalt=$(scan_max3 "$ax" "$ay" "$az" minecraft:basalt) crimson_fence_gate=$(scan_max3 "$ax" "$ay" "$az" minecraft:crimson_fence_gate) soul_lantern=$(scan_max3 "$ax" "$ay" "$az" minecraft:soul_lantern)" ;;
        AT) echo "bridge_6 extra counts: basalt=$(scan_max3 "$ax" "$ay" "$az" minecraft:basalt) crimson_fence_gate=$(scan_max3 "$ax" "$ay" "$az" minecraft:crimson_fence_gate) soul_lantern=$(scan_max3 "$ax" "$ay" "$az" minecraft:soul_lantern)" ;;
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

probe_place mns:bridge_4 minecraft:polished_blackstone_bricks 11 AR "20800 0" "20928 64" "21056 -64" "21184 128" "21312 -128" "21440 0" "21568 64" "21696 -64" "21824 128" "21952 -128" "22080 0" "22208 64" "22336 -64" "22464 128" "22592 -128" "22720 0" "22848 64" "22976 -64" "23104 128" "23232 -128" "23360 0" "23488 64" "23616 -64" "23744 128" "23872 -128" "24000 0"
probe_place mns:bridge_5 minecraft:polished_blackstone_bricks 17 AS "20800 128" "20928 -128" "21056 0" "21184 64" "21312 -64" "21440 128" "21568 -128" "21696 0" "21824 64" "21952 -64" "22080 128" "22208 -128" "22336 0" "22464 64" "22592 -64" "22720 128" "22848 -128" "22976 0" "23104 64" "23232 -64" "23360 128" "23488 -128" "23616 0" "23744 64" "23872 -64" "24000 128"
probe_place mns:bridge_6 minecraft:polished_blackstone_bricks 5 AT "20800 -64" "20928 0" "21056 128" "21184 -128" "21312 64" "21440 -64" "21568 0" "21696 128" "21824 -128" "21952 64" "22080 -64" "22208 0" "22336 128" "22464 -128" "22592 64" "22720 -64" "22848 0" "22976 128" "23104 -128" "23232 64" "23360 -64" "23488 0" "23616 128" "23744 -128" "23872 64" "24000 -64"
echo "PROBE DONE"
