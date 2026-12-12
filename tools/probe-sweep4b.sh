#!/usr/bin/env bash
# Probe 2 (slice 9 / sweep4 diagnosis): probe-sweep4-slice9.log placed
# medium_crimson_fungus_2 exactly (120 at 4672,0) but medium_warped_fungus
# (4992,0) and crimson_forge (5312,0) replied Generated with after=0 and no
# signature position in the anchor/+16/+32 or +/-64 grid searches. This
# probe places each at its first candidate and scans a wide grid
# (dx -256..256, dz -128..128, tp y 0..128) for the signature block, plus
# column tops at the candidate centre and chunk centre+7, before any
# carry-defect conclusion.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep4b}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep4b-slice9.log}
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
ctl_block_id() { ctl block "$1" "$2" "$3" 2>/dev/null | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true; }
column_top() {
  local x=$1 z=$2 y id
  for y in $(seq 120 -1 0); do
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
ctl open MnsSweep4b 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
for area in "4608 -128 4928 0" "4608 0 4928 128" "4928 -128 5248 0" "4928 0 5248 128" "5248 -128 5568 0" "5248 0 5568 128" "5568 -128 5888 0" "5568 0 5888 128"; do
  echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
done
ctl wait 40 >/dev/null

wide_scan() {
  local id=$1 sig=$2 sx=$3 sz=$4
  echo "== WIDE $id sig=$sig site=$sx $sz"
  ctl tp "$sx" 64 "$sz" >/dev/null; ctl wait 10 >/dev/null
  echo "column centre-top=$(column_top "$sx" "$sz") chunk-centre+7-top=$(column_top $(( (sx/16)*16+7 )) $(( (sz/16)*16+7 )))"
  local placed=$(ctl command "place structure $id $sx 64 $sz" | jq -r '.chat | join("\n")')
  echo "place $id at $sx $sz: $placed"
  ctl wait 60 >/dev/null
  echo "-- nonzero wide counts (tp grid dx=-256..256 step64, dz=-128..128 step64, y in 0 32 64 96 128, radius48):"
  local hits=0 dx dz yy c
  for yy in 0 32 64 96 128; do
    for dx in -256 -192 -128 -64 0 64 128 192 256; do
      for dz in -128 -64 0 64 128; do
        ctl tp $((sx+dx)) "$yy" $((sz+dz)) >/dev/null; ctl wait 2 >/dev/null
        c=$(count "$sig")
        if [ "$c" != 0 ]; then echo " hit tp=$((sx+dx)) $yy $((sz+dz)) count=$c"; hits=$((hits+1)); fi
      done
    done
  done
  echo "wide hits=$hits"
  echo "-- anchor-area positions per y (0 32 64 96 128):"
  for yy in 0 32 64 96 128; do
    ctl tp "$sx" "$yy" "$sz" >/dev/null; ctl wait 5 >/dev/null
    echo " y=$yy count=$(count "$sig") nearest=$(ctl find-block "$sig" 48 | jq -c '.nearest[:3]')"
  done
  echo "-- column after placement at centre (top 5 non-air):"
  local shown=0 y id2
  for y in $(seq 120 -1 0); do
    id2=$(ctl_block_id "$sx" "$y" "$sz")
    case "$id2" in minecraft:air|minecraft:cave_air|"") continue ;; *) echo "  $sx $y $sz $id2"; shown=$((shown+1)); [ "$shown" -ge 5 ] && break ;; esac
  done
}

wide_scan mns:medium_warped_fungus minecraft:warped_wart_block 4992 0
wide_scan mns:crimson_forge minecraft:polished_granite 5312 0
# Also try a second candidate for each, wide scan only if first was empty is
# handled by reading this log; place second sites and report anchor counts.
for spec in "mns:medium_warped_fungus minecraft:warped_wart_block 5056 0" "mns:crimson_forge minecraft:polished_granite 5376 0"; do
  read -r id sig sx sz <<< "$spec"
  echo "== SECOND $id site=$sx $sz centre-top=$(column_top "$sx" "$sz")"
  placed=$(ctl command "place structure $id $sx 64 $sz" | jq -r '.chat | join("\n")')
  echo "place $id at $sx $sz: $placed"
  ctl wait 60 >/dev/null
  for yy in 0 32 64 96 128; do
    ctl tp "$sx" "$yy" "$sz" >/dev/null; ctl wait 5 >/dev/null
    echo " second y=$yy count=$(count "$sig") nearest=$(ctl find-block "$sig" 48 | jq -c '.nearest[:3]')"
  done
done
echo "PROBE2 DONE"
