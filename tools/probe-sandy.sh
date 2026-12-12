#!/usr/bin/env bash
# Probe (slice 8 / sweep3, sandy_skull diagnosis): probe-sweep3-slice8.log
# placed grave_yard (91 soul_soil) and medium_crimson_fungus (166
# nether_wart_block) exactly, but sandy_skull refused /place at every
# before=0 candidate east of x=3328 (4032..4288,0) and every land-looking
# candidate had natural sandstone before>0. This probe discriminates:
#  (a) pool/template decode failure at the pin (sandy would refuse even at
#      a chunk whose liquid-top start check passes for grave_yard at
#      3456,64 and medium_crimson_fungus at 3712,0), vs
#  (b) terrain/start-check refusal (liquid top at the chunk centre+7), by
#      trying known-accepted chunks first, then a step-64 grid over the
#      force-loaded east tiles, skipping before>0 sites, until one accepts.
# Signature (re-derived tools/nbt.py): 1_21_0/sandy_skull (14x13x19) holds
# exactly 290 minecraft:sandstone, first [7,1,15]. Threshold >=145.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=${LEG:-probe-sandy}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/probe-sandy-slice8.log}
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
ctl open MnsSweep3 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

for area in "3328 -128 3648 0" "3328 0 3648 128" "3648 -128 3968 0" "3648 0 3968 128" "3968 -128 4288 0" "3968 0 4288 128" "4288 -128 4608 0" "4288 0 4608 128" "4608 -128 4928 0" "4608 0 4928 128"; do
  echo "forceload $area: $(ctl command "forceload add $area" | jq -r '.chat | join("\n")')"
done
ctl wait 40 >/dev/null

# Column classification at the start-check cell (chunk corner +7,+7) and at
# the candidate centre: topmost non-air block scanning y=120..30.
column_top() {
  local x=$1 z=$2 y id
  for y in $(seq 120 -1 30); do
    id=$(ctl_block_id "$x" "$y" "$z")
    case "$id" in
      minecraft:air|minecraft:cave_air|"") continue ;;
      *) echo "$id@$y"; return 0 ;;
    esac
  done
  echo "none"
}

try_site() {
  local sx=$1 sz=$2
  local ccx=$(( (sx/16)*16 + 7 )) ccz=$(( (sz/16)*16 + 7 ))
  local before=$(scan_max "$sx" 64 "$sz" minecraft:sandstone)
  echo "candidate $sx $sz before sandstone=$before block@64=$(ctl_block_id $sx 64 $sz)"
  if [ "$before" != 0 ]; then echo "candidate $sx $sz skipped: sandstone present"; return 1; fi
  local topc=$(column_top "$ccx" "$ccz")
  local topm=$(column_top "$sx" "$sz")
  echo "candidate $sx $sz chunk-centre-top=$topc centre-top=$topm"
  local placed=$(ctl command "place structure mns:sandy_skull $sx 64 $sz" | jq -r '.chat | join("\n")')
  echo "place mns:sandy_skull at $sx $sz: $placed"
  if echo "$placed" | grep -q 'Generated structure "mns:sandy_skull"'; then
    anchor=$(echo "$placed" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
    read -r ax ay az <<< "$anchor"
    ctl wait 60 >/dev/null
    after=$(scan_max "$ax" 64 "$az" minecraft:sandstone)
    echo "anchor $anchor after sandstone=$after"
    echo "signature positions:"
    { find_positions minecraft:sandstone "$ax" "$ay" "$az" 48; find_positions minecraft:sandstone "$ax" $((ay+16)) "$az" 48; find_positions minecraft:sandstone "$ax" $((ay+32)) "$az" 48; } | sort -u | head -20
    pos=$({ find_positions minecraft:sandstone "$ax" "$ay" "$az" 48; find_positions minecraft:sandstone "$ax" $((ay+16)) "$az" 48; find_positions minecraft:sandstone "$ax" $((ay+32)) "$az" 48; } | sort -u | head -1)
    if [ -n "$pos" ]; then read -r px py pz <<< "$pos"; ctl tp "$px" "$py" "$pz" >/dev/null; ctl wait 10 >/dev/null; echo "first signature position $pos ctl block: $(ctl_block_id $px $py $pz)"; fi
    echo "PROBE_ACCEPTED sandy_skull site=$sx,$sz anchor=$ax,$ay,$az after=$after"
    return 0
  fi
  ctl wait 20 >/dev/null
  return 1
}

echo "== known-accepted chunks first (grave_yard 3456,64; medium_crimson_fungus 3712,0 in probe-sweep3)"
for site in "3456 64" "3712 0"; do read -r sx sz <<< "$site"; if try_site "$sx" "$sz"; then echo "DONE accepted at known chunk"; exit 0; fi; done

echo "== step-64 grid over east tiles"
for sz in 0 64 -64 128 -128; do
  for sx in $(seq 3392 64 4928); do
    if try_site "$sx" "$sz"; then echo "DONE accepted at $sx $sz"; exit 0; fi
  done
done
echo "PROBE_FAILED sandy_skull no candidate accepted in grid"
echo "== scratch files (for pool warnings in game logs):"
find "$SCRATCH" -maxdepth 4 -type f | head -50
for f in $(find "$SCRATCH" -name '*.log' -o -name 'latest.log' 2>/dev/null | head -5); do echo "--- $f"; grep -i "sandy\|template pool\|left out" "$f" | head -20; tail -30 "$f"; done
