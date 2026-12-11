#!/usr/bin/env bash
# Probe (slice 6, before final harness): place the three sweep structures
# at fresh east sites, learn anchor->world origin/rotation by matching
# find-block signature positions against the template coordinates derived
# in the e2e header (slice-6 section), and print ctl block readbacks.
# Not a gate leg: output feeds the exact readback offsets in tools/e2e.sh.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sweep}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sweep-slice6.log}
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
data_get() { local x=$1 y=$2 z=$3; shift 3; ctl command "data get block $x $y $z $*" | jq -r '.chat | join("\n")'; }
find_grid() { local block=$1 ax=$2 ay=$3 az=$4 gx gy gz; for gx in -64 0 64; do for gz in -64 0 64; do for gy in 0 16 32; do find_positions "$block" $((ax+gx)) $((ay+gy)) $((az+gz)) 48; done; done; done; }

rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "no socket"; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MnsSweep 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

# forceload east tiles (each <=256 chunks: 320x128 blocks = 21x9=189)
for area in "1088 -128 1408 0" "1088 0 1408 128" "1408 -128 1728 0" "1728 -128 2048 0" "1408 0 1728 128" "1728 0 2048 128"; do
  echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
done
ctl wait 40 >/dev/null

probe_place() {
  local id=$1 sig=$2; shift 2
  echo "== PROBE $id signature $sig candidates: $*"
  for site in "$@"; do
    read -r sx sz <<< "$site"
    before=$(scan_max "$sx" 64 "$sz" "$sig")
    echo "candidate $sx $sz before $sig=$before (block at 64: $(ctl tp $sx 64 $sz >/dev/null; ctl wait 5 >/dev/null; ctl_block_id $sx 64 $sz))"
    placed=$(ctl command "place structure $id $sx 64 $sz" | jq -r '.chat | join("\n")')
    echo "place $id at $sx $sz: $placed"
    if echo "$placed" | grep -q "Generated structure \"$id\""; then
      anchor=$(echo "$placed" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
      read -r ax ay az <<< "$anchor"
      ctl wait 60 >/dev/null
      after64=$(scan_max "$ax" 64 "$az" "$sig")
      echo "anchor $anchor after(scan64/80/96) $sig=$after64"
      echo "signature positions near anchor (48r, anchor/+16/+32):"
      { find_positions "$sig" "$ax" "$ay" "$az" 48; find_positions "$sig" "$ax" $((ay+16)) "$az" 48; find_positions "$sig" "$ax" $((ay+32)) "$az" 48; } | sort -u | head -20 | tee /dev/stderr
      echo "grid counts:"
      for gx in -64 0 64; do for gz in -64 0 64; do
        c=$(scan_max $((ax+gx)) 19 "$((az+gz))" "$sig" 2>/dev/null || echo "?")
        echo " grid $((ax+gx)) $((az+gz)) scanMax(y19/35/51)=$c"
      done; done
      echo "PROBE_ACCEPTED $id site=$sx,$sz anchor=$ax,$ay,$az after=$after64"
      return 0
    fi
    ctl wait 20 >/dev/null
  done
  echo "PROBE_FAILED $id no candidate accepted"
  return 1
}

probe_place mns:warped_house minecraft:warped_planks "1152 0" "1216 0" "1088 0" "1152 64" "1280 0" "1088 -64"
WH_AX=${LAST_AX:-}; 
# readback of first warped_planks found near accepted warped site printed above; also dump spawner/red for mega below in dedicated block

probe_place mns:copper_tower minecraft:mud_bricks "1408 0" "1472 0" "1344 0" "1408 64" "1536 0"

echo "== PROBE mega_fortress dedicated (fixed_height 19)"
MEGA=[]
for site in "1792 0" "1728 0" "1856 0" "1792 64"; do
  read -r sx sz <<< "$site"
  before=$(scan_max "$sx" 64 "$sz" minecraft:red_nether_bricks)
  echo "candidate $sx $sz before red_nether_bricks=$before"
  placed=$(ctl command "place structure mns:mega_fortress $sx 64 $sz" | jq -r '.chat | join("\n")')
  echo "place mns:mega_fortress at $sx $sz: $placed"
  if echo "$placed" | grep -q 'Generated structure "mns:mega_fortress"'; then
    anchor=$(echo "$placed" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
    read -r ax ay az <<< "$anchor"
    echo "MEGA anchor $anchor"
    ctl wait 120 >/dev/null
    for yy in 19 35 51 64 80; do
      ctl tp "$ax" "$yy" "$az" >/dev/null; ctl wait 10 >/dev/null
      echo " tp $ax $yy $az red_nether_bricks=$(count minecraft:red_nether_bricks) red_glass=$(count minecraft:red_stained_glass) spawner=$(count minecraft:spawner) chiseled=$(count minecraft:chiseled_deepslate)"
    done
    echo "red_nether_bricks positions:"
    { find_grid minecraft:red_nether_bricks "$ax" 19 "$az"; } | sort -u | head -20
    echo "spawner positions (grid):"
    SPAWNS=$({ find_grid minecraft:spawner "$ax" 19 "$az"; } | sort -u)
    echo "$SPAWNS"
    while read -r px py pz; do
      [ -n "$px" ] || continue
      ctl tp $((px+2)) $((py+1)) "$pz" >/dev/null; ctl wait 10 >/dev/null
      echo " spawner $px $py $pz block=$(ctl_block_id $px $py $pz) SpawnData=$(data_get $px $py $pz SpawnData)"
    done <<EOF
$SPAWNS
EOF
    echo "red/lime glass after:"
    for yy in 19 35 51; do ctl tp "$ax" "$yy" "$az" >/dev/null; ctl wait 10 >/dev/null; echo "  y$yy red=$(count minecraft:red_stained_glass) lime=$(count minecraft:lime_stained_glass)"; done
    break
  fi
  ctl wait 20 >/dev/null
done
echo "PROBE DONE"
