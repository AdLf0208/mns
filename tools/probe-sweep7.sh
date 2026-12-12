#!/usr/bin/env bash
# Probe (slice 12 / sweep7, before final harness): place the three sweep-7
# structures at fresh LOW sites past the slice-11 tiles (east of x=10368),
# learning anchor behaviour and exact signature counts. Signatures
# re-derived with tools/nbt.py from the carried templates (shipped-zip
# entries byte-identical, measured before playing):
#  - crimson_lava_well (1_21_0/wells/crimson_lava_well, 7x11x7):
#    EXACTLY 32 minecraft:polished_granite_slab, first [0,1,2] (also 24
#    polished_granite, 28 granite_wall, 9 lava); threshold >=16.
#  - warped_dome (1_21_0/warped_dome, 22x15x26):
#    EXACTLY 192 minecraft:warped_slab, first [4,7,9]; threshold >=96.
#  - large_blackstone_walls (1_21_0/ruins/large_blackstone_wall, 20x10x5):
#    EXACTLY 61 minecraft:cracked_polished_blackstone_bricks, first [1,1,0];
#    threshold >=30.
# All three: structure size 1 (pin depth bound 0..=20, start.rs:341-343),
# no max_distance_from_center key (pin defaults 80/4064 in 1..=128 /
# 1..=4064, start.rs:324-336), start_height absolute 0, single-element
# start pools of weight 1, processors minecraft:empty, land search
# highest_land, horizon:start_checks liquid=top, no jigsaw blocks.
#
# Terrain: fresh sites past the slice-11 tiles are unmeasured; the centre
# column top AND the chunk +7,+7 start-check column top are measured
# per site BEFORE placing; a site is "low" when BOTH tops are at
# y<=80 and is not water/lava/ice (slice-9/10 lesson: ocean/high refusals
# are terrain until a probe proves otherwise).
# Not a gate leg: output feeds the exact sites/thresholds in tools/e2e.sh.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep7}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep7-slice12.log}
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
ctl open MnsSweep7 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload fresh east tiles PAST slice-11 tiles (which end at x=10368),
# covering candidates x=10368..13568, z=-256..256: each tile 320x128.
for area in "10368 -256 10688 -128" "10368 -128 10688 0" "10368 0 10688 128" "10368 128 10688 256" \
            "10688 -256 11008 -128" "10688 -128 11008 0" "10688 0 11008 128" "10688 128 11008 256" \
            "11008 -256 11328 -128" "11008 -128 11328 0" "11008 0 11328 128" "11008 128 11328 256" \
            "11328 -256 11648 -128" "11328 -128 11648 0" "11328 0 11648 128" "11328 128 11648 256" \
            "11648 -256 11968 -128" "11648 -128 11968 0" "11648 0 11968 128" "11648 128 11968 256" \
            "11968 -256 12288 -128" "11968 -128 12288 0" "11968 0 12288 128" "11968 128 12288 256" \
            "12288 -256 12608 -128" "12288 -128 12608 0" "12288 0 12608 128" "12288 128 12608 256" \
            "12608 -256 12928 -128" "12608 -128 12928 0" "12608 0 12928 128" "12608 128 12928 256" \
            "12928 -256 13248 -128" "12928 -128 13248 0" "12928 0 13248 128" "12928 128 13248 256" \
            "13248 -256 13568 -128" "13248 -128 13568 0" "13248 0 13568 128" "13248 128 13568 256"; do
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
        AC) echo "crimson_lava_well extra counts: polished_granite=$(scan_max3 "$ax" "$ay" "$az" minecraft:polished_granite) granite_wall=$(scan_max3 "$ax" "$ay" "$az" minecraft:granite_wall) lava=$(scan_max3 "$ax" "$ay" "$az" minecraft:lava)" ;;
        AD) echo "warped_dome extra counts: cobbled_deepslate_slab=$(scan_max3 "$ax" "$ay" "$az" minecraft:cobbled_deepslate_slab) warped_fence=$(scan_max3 "$ax" "$ay" "$az" minecraft:warped_fence)" ;;
        AE) echo "large_blackstone_walls extra counts: polished_blackstone_bricks=$(scan_max3 "$ax" "$ay" "$az" minecraft:polished_blackstone_bricks) polished_blackstone=$(scan_max3 "$ax" "$ay" "$az" minecraft:polished_blackstone) blackstone=$(scan_max3 "$ax" "$ay" "$az" minecraft:blackstone)" ;;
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

probe_place mns:crimson_lava_well minecraft:polished_granite_slab 16 AC "10496 0" "10624 64" "10752 -64" "10880 0" "11008 64" "11136 -128" "11264 0" "11392 64" "11520 -64" "11648 0" "11776 128" "11904 -128" "12032 0" "12160 64" "12288 -64" "12416 0" "12544 64" "12672 -128" "12800 0" "12928 64" "13056 -64" "13184 0" "13312 64" "13440 -128"
probe_place mns:warped_dome minecraft:warped_slab 96 AD "10496 -128" "10880 128" "11264 -64" "11648 64" "12032 -128" "12416 128" "12800 -64" "13184 64" "13568 0"
probe_place mns:large_blackstone_walls minecraft:cracked_polished_blackstone_bricks 30 AE "10496 128" "10880 -64" "11264 128" "11648 -128" "12032 64" "12416 -64" "12800 128" "13184 -64" "13568 64"
echo "PROBE DONE"
