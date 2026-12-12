#!/usr/bin/env bash
# Probe (slice 11 / sweep6, before final harness): place the three sweep-6
# structures at fresh LOW sites past the slice-10 tiles (east of x=8448),
# learning anchor behaviour and exact signature counts. Signatures
# re-derived with tools/nbt.py from the carried templates (shipped-zip
# entries byte-identical, measured before playing):
#  - medium_warped_well (1_21_0/wells/medium_warped_well, 9x10x9):
#    EXACTLY 36 minecraft:warped_slab, first [1,2,4] (also 12
#    polished_blackstone_brick_slab); threshold >=18. Its jigsaw block
#    [4,0,0] (mns:medium_warped_well_top) couples to the lower side piece
#    (1_21_0/wells/medium_warped_well_lower, 9x8x9: 95 nether_bricks,
#    48 lava, 1 barrel, 0 warped_slab), so the slab count proves the
#    start piece and the barrel/nether_bricks counts prove the lower.
#  - medium_crimson_well (1_21_0/wells/medium_crimson_well, 9x10x9):
#    EXACTLY 36 minecraft:crimson_slab, first [1,2,4] (also 12
#    polished_blackstone_brick_slab); threshold >=18. Lower side piece
#    likewise (96 nether_bricks, 48 lava, 1 barrel, 0 crimson_slab).
#  - smoking_shrine (1_21_9/smoking_shrine, 13x9x13):
#    EXACTLY 55 minecraft:polished_blackstone_brick_slab, first [2,2,5]
#    (also 52 polished_blackstone, 9 soul_campfire); threshold >=27.
# All three: structure size 1 (pin depth bound 0..=20, start.rs:341-343),
# no max_distance_from_center key (pin defaults 80/4064 in 1..=128 /
# 1..=4064, start.rs:324-336,341-343), start_height absolute 0,
# single-element start pools of weight 1, processors minecraft:empty,
# land search highest_land.
#
# Terrain: fresh sites past the slice-10 tiles are unmeasured; the centre
# column top (and the chunk +7,+7 start-check column top) is measured
# per site BEFORE placing; a site is "low" when its centre top is at
# y<=80 and is not water/lava/ice (slice-9/10 lesson: ocean/high refusals
# are terrain until a probe proves otherwise).
# Not a gate leg: output feeds the exact sites/thresholds in tools/e2e.sh.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep6}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep6-slice11.log}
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
ctl open MnsSweep6 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles PAST slice-10 tiles (which end at x=8768 in
# probes / 8448 in e2e), covering candidates x=8576..10368, z=-256..256:
# each tile 320x128 blocks, under the 256-chunk cap.
for area in "8448 -256 8768 -128" "8448 -128 8768 0" "8448 0 8768 128" "8448 128 8768 256" \
            "8768 -256 9088 -128" "8768 -128 9088 0" "8768 0 9088 128" "8768 128 9088 256" \
            "9088 -256 9408 -128" "9088 -128 9408 0" "9088 0 9408 128" "9088 128 9408 256" \
            "9408 -256 9728 -128" "9408 -128 9728 0" "9408 0 9728 128" "9408 128 9728 256" \
            "9728 -256 10048 -128" "9728 -128 10048 0" "9728 0 10048 128" "9728 128 10048 256" \
            "10048 -256 10368 -128" "10048 -128 10368 0" "10048 0 10368 128" "10048 128 10368 256"; do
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
      case "$label" in
        Z|AA) echo "well extra counts: polished_blackstone_brick_slab=$(scan_max3 "$ax" "$ay" "$az" minecraft:polished_blackstone_brick_slab) nether_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:nether_bricks) barrel=$(scan_max3 "$ax" "$ay" "$az" minecraft:barrel) lava=$(scan_max3 "$ax" "$ay" "$az" minecraft:lava)" ;;
        AB) echo "smoking_shrine extra counts: soul_campfire=$(scan_max3 "$ax" "$ay" "$az" minecraft:soul_campfire) polished_blackstone=$(scan_max3 "$ax" "$ay" "$az" minecraft:polished_blackstone)" ;;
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

probe_place mns:medium_warped_well minecraft:warped_slab 18 Z "8576 0" "8704 64" "8832 -64" "8960 0" "9088 64" "9216 -128" "9344 0" "9472 64" "9600 -64" "9728 0" "9856 128" "9984 -128"
probe_place mns:medium_crimson_well minecraft:crimson_slab 18 AA "8576 64" "8832 0" "8960 -64" "9216 0" "9344 64" "9600 0" "9728 -64" "9856 0" "9984 64" "10112 -128"
probe_place mns:smoking_shrine minecraft:polished_blackstone_brick_slab 27 AB "8704 -128" "8960 128" "9088 -128" "9344 -64" "9600 128" "9856 -64" "9984 0" "10112 64"
echo "PROBE DONE"
