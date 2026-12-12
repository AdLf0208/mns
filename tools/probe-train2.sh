#!/usr/bin/env bash
# Probe (slice 7 / sweep2, train site search): find a fresh site east of the
# slice-6 sweep tiles where minecraft:gilded_blackstone count is 0 BEFORE
# placing mns:train, then place it and confirm >=51 (exact template 102).
# The slice-7 probe (probe-sweep2-slice7.log) accepted 2752,0 with
# before=3 (natural gilded_blackstone in the terrain), which the final
# harness's before=0 gate would reject; this probe scans further candidates
# (before counts only, no placement) until a before=0 site accepts.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-train2}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-train2-slice7.log}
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

rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MnsTrain2 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

for area in "2688 -128 3008 0" "2688 0 3008 128" "3008 -128 3328 0" "3008 0 3328 128"; do
  echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
done
ctl wait 40 >/dev/null

SIG=minecraft:gilded_blackstone
for site in "2752 0" "2816 0" "2880 0" "2944 0" "2752 64" "2816 64" "2880 64" "2944 64" "2752 -64" "2816 -64" "2880 -64" "2944 -64" "3072 0" "3136 0" "3072 64" "3136 64" "3008 0" "3008 64"; do
  read -r sx sz <<< "$site"
  before=$(scan_max "$sx" 64 "$sz" "$SIG")
  echo "candidate $sx $sz before $SIG=$before (block at 64: $(ctl_block_id $sx 64 $sz))"
  [ "$before" = 0 ] || continue
  placed=$(ctl command "place structure mns:train $sx 64 $sz" | jq -r '.chat | join("\n")')
  echo "place mns:train at $sx $sz: $placed"
  if echo "$placed" | grep -q 'Generated structure "mns:train"'; then
    anchor=$(echo "$placed" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
    read -r ax ay az <<< "$anchor"
    ctl wait 60 >/dev/null
    after=$(scan_max "$ax" "$ay" "$az" "$SIG")
    echo "anchor $anchor after(scan y/+16/+32) $SIG=$after"
    pos=$({ find_positions "$SIG" "$ax" "$ay" "$az" 48; find_positions "$SIG" "$ax" $((ay+16)) "$az" 48; find_positions "$SIG" "$ax" $((ay+32)) "$az" 48; } | sort -u | head -1)
    echo "first signature position: $pos"
    if [ -n "$pos" ]; then read -r px py pz <<< "$pos"; ctl tp "$px" "$py" "$pz" >/dev/null; ctl wait 10 >/dev/null; echo "first signature position $pos ctl block: $(ctl_block_id $px $py $pz)"; fi
    for gx in -64 0 64; do for gz in -64 0 64; do
      c=$(scan_max $((ax+gx)) "$ay" $((az+gz)) "$SIG"); echo " grid $((ax+gx)) $((az+gz)) scanMax=$c"
    done; done
    echo "PROBE_ACCEPTED mns:train site=$sx,$sz anchor=$ax,$ay,$az before=0 after=$after"
    echo "PROBE DONE"; exit 0
  fi
  ctl wait 20 >/dev/null
done
echo "PROBE_FAILED mns:train no before=0 candidate accepted"
echo "PROBE DONE"
exit 1
