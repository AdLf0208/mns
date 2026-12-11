#!/usr/bin/env bash
# Diagnostic probe (slice 3): why did placed dragon_arena trial spawners
# keep the template placeholder? Dumps block states + whole BEs for trial
# spawners, vaults and ordinary spawners around the placed anchor, plus
# any processor decode errors in the game log.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-probe.sock}
SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mns-probe.XXXXXX)
export HORIZON_HOME=$SCRATCH/home HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
rm -f "$SOCK"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
finish() { local s=$?; ctl quit >/dev/null 2>&1 || true; sleep 1;
  echo "--- game log processor/structure errors ---"
  grep -iE "processor|decode|dragon|trial|vault|error|warn" "$SCRATCH"/home/logs/latest.log 2>/dev/null | head -60 || echo "(no latest.log)"
  ls "$SCRATCH"/home/logs/ 2>/dev/null || true
  rm -rf "$SCRATCH" || true; echo "PROBE EXIT:$s"; }
trap finish EXIT
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
ctl open MnsProbe 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
ctl tp 512 64 0 >/dev/null
ctl command "forceload add 480 -96 640 96" >/dev/null
ctl wait 40 >/dev/null
echo "place: $(ctl command 'place structure mns:dragon_arena 512 64 0' | jq -r '.chat|join("\n")')"
ctl wait 60 >/dev/null
for block in minecraft:trial_spawner minecraft:vault minecraft:spawner; do
  echo "=== $block positions (grid around 512,~64,0) ==="
  POS=$({
    for gx in -64 0 64; do for gz in -64 0 64; do for gy in 0 16 32; do
      ctl tp $((512+gx)) $((64+gy)) $((0+gz)) >/dev/null; ctl wait 5 >/dev/null
      ctl find-block "$block" 48 | jq -r '.nearest[]? | "\(.pos[0]) \(.pos[1]) \(.pos[2])"'
    done; done; done
  } | sort -u)
  echo "$POS"
  while read -r x y z; do
    [ -n "$x" ] || continue
    ctl tp $((x+2)) $((y+1)) "$z" >/dev/null; ctl wait 5 >/dev/null
    echo "--- $block at $x $y $z"
    echo "state: $(ctl block "$x" "$y" "$z" 2>&1)"
    echo "whole: $(ctl command "data get block $x $y $z" | jq -r '.chat|join("\n")')"
  done <<EOF
$POS
EOF
done
echo "PROBE_DONE"
