#!/usr/bin/env bash
# Diagnostic probe 2 (slice 3): does the live game's trial-spawner BE keep
# (a) a vanilla registry config id, (b) a mod-namespaced config id
# (mns:dragon_arena/normal), (c) an inline config compound?
set -uo pipefail
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-probe2.sock}
SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mns-probe2.XXXXXX)
export HORIZON_HOME=$SCRATCH/home HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"; rm -f "$SOCK"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
get() { ctl command "data get block 0 64 0 $1" | jq -r '.chat|join("\n")'; }
finish() { ctl quit >/dev/null 2>&1 || true; rm -rf "$SCRATCH" || true; echo "PROBE2_DONE"; }
trap finish EXIT
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
ctl open MnsProbe2 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
ctl tp 0 64 0 >/dev/null; ctl wait 20 >/dev/null
echo "setblock: $(ctl command 'setblock 0 64 0 minecraft:trial_spawner' | jq -r '.chat|join("\n")')"
ctl wait 20 >/dev/null
echo "baseline whole: $(get '')"
echo "merge vanilla id: $(ctl command 'data merge block 0 64 0 {normal_config:"minecraft:trial_chamber/breeze/normal",ominous_config:"minecraft:trial_chamber/breeze/ominous"}' | jq -r '.chat|join("\n")')"
ctl wait 20 >/dev/null
echo "after vanilla whole: $(get '')"
echo "merge mns id: $(ctl command 'data merge block 0 64 0 {normal_config:"mns:dragon_arena/normal",ominous_config:"mns:dragon_arena/ominous"}' | jq -r '.chat|join("\n")')"
ctl wait 20 >/dev/null
echo "after mns whole: $(get '')"
echo "merge inline: $(ctl command 'data merge block 0 64 0 {normal_config:{total_mobs:10.0,spawn_range:4}}' | jq -r '.chat|join("\n")')"
ctl wait 20 >/dev/null
echo "after inline whole: $(get '')"
