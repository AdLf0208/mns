#!/usr/bin/env bash
# Fail-capable in-game leg for slice 1: three carried families placed in a real
# level by the game's own jigsaw assembler, from the data this package carries.
#
#   ports/tools/launcher-game.sh build mns
#   eval "$(ports/tools/launcher-game.sh env mns)"
#   ports/tools/build-slot.sh run --job e2e-mns --port ports/mns --step e2e -- \
#       bash ports/mns/tools/e2e.sh
#
# Assertions (thresholds derived from the templates, tools/inventory.py):
#  A. mns:shrine (size 1, one template): its 1_21_0/shrine.nbt holds 10
#     gold_block; the search box goes 0 -> >= 5 gold_block.
#  B. mns:sword (size 1, one tall template): 79 gilded_blackstone in
#     1_21_0/sword.nbt; 0 -> >= 20.
#  C. mns:small_arena (size 20, multi-piece jigsaw): its middle piece alone
#     holds 8 deepslate_brick_stairs; 0 -> >= 8.
#  /place anchors at the structure's sampled start height, not the requested
#  y (the betterdungeons lesson), so after each place the player teleports to
#  the replied anchor before counting.
#  D. /mns status names the carried counts and the one blocked processor.
#  E. The same Nightly without the package answers
#     `There is no structure with type "mns:shrine"` and places nothing.
#
# SELFTEST=structure inverts A (the box must still be empty), which must fail:
# that proves the assertion is alive. Headless: no screenshot oracle is claimed.
#
#   GAME=$CONTROL_GAME tools/e2e.sh          # control leg: must FAIL (EXIT:1)
#   SELFTEST=structure tools/e2e.sh          # inverted assertion: must FAIL (EXIT:1)
set -Eeuo pipefail
trap 'echo "FAILED at line $LINENO: $BASH_COMMAND" >&2' ERR

CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
PORT=$CLONE/ports/mns
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-11cd443}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mns/horizon-client}
CONTROL_GAME=${CONTROL_GAME:-/home/adlf/.cache/horizon-e2e/11cd443/control/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
SELFTEST=${SELFTEST:-0}
LEG=${LEG:-launcher}
[ "$GAME" = "$CONTROL_GAME" ] && LEG=${LEG_OVERRIDE:-launcher-control}
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mns-$LEG.sock}

for f in "$CTL" "$GAME"; do
    [ -x "$f" ] || { echo "missing binary: $f" >&2; exit 1; }
done
[ -d "$RES/assets" ] || { echo "missing prepared resources: $RES" >&2; exit 1; }

mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/e2e-$LEG.log}
exec > >(tee "$LOG") 2>&1

SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mns-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home
export HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data
export XDG_CONFIG_HOME=$SCRATCH/config
export HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
rm -f "$SOCK"

ctl() { "$CTL" --socket "$SOCK" "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }
say() { echo "== $* =="; }
count() { ctl find-block "$1" 48 | jq -r '.count'; }

finish() {
    local status=$?
    ctl quit >/dev/null 2>&1 || true
    sleep 1
    rm -rf "$SCRATCH" || true
    echo "E2E EXIT:$status"
}
trap finish EXIT

launch_world() {
    local game=$1 name=$2
    rm -f "$SOCK"
    ctl launch --game "$game" --headless --resources "$RES" --no-pause >/dev/null
    [ -S "$SOCK" ] || fail "the game did not start: no socket at $SOCK"
    echo "release: $(ctl hello | jq -r '.release')"
    ctl open "$name" 20261105 creative >/dev/null
    ctl wait-ready 400 >/dev/null
    ctl command "gamerule spawn_mobs false" >/dev/null
}

# scan_max <x> <y> <z> <block>: the largest count in a 48-block search from
# the anchor height and 32 above it. `/place` replies with the requested
# position, but the moogs piece-limited assembler moves the start onto the
# highest land (measured: mns:sword's template lands at y≈94 for a request
# at y=64), so a single-height scan at the requested y can miss the piece.
scan_max() {
    local x=$1 y=$2 z=$3 sig=$4 best=0 c
    for yy in "$y" $((y + 32)); do
        ctl tp "$x" "$yy" "$z" >/dev/null
        ctl wait 20 >/dev/null
        c=$(count "$sig")
        [ "$c" -gt "$best" ] && best=$c
    done
    echo "$best"
}

# place_and_count <structure id> <site x> <signature block> <threshold> <label>
place_and_count() {
    local id=$1 site=$2 sig=$3 threshold=$4 label=$5
    local before
    before=$(scan_max "$site" 64 0 "$sig")
    echo "before $label: $sig=$before"
    [ "$before" = 0 ] || fail "$sig was already in the search box before placing $id ($before)"
    local placed
    placed=$(ctl command "place structure $id $site 64 0" | jq -r '.chat | join("\n")')
    echo "place $id reply: $placed"
    echo "$placed" | grep -q "Generated structure \"$id\"" \
        || fail "the engine did not place $id: $placed"
    local anchor ax ay az
    anchor=$(echo "$placed" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
    read -r ax ay az <<< "$anchor"
    echo "anchor: $anchor"
    ctl wait 40 >/dev/null
    local after
    after=$(scan_max "$ax" "$ay" "$az" "$sig")
    echo "after $label: $sig=$after (threshold $threshold)"
    if [ "$SELFTEST" = structure ] && [ "$label" = shrine ]; then
        say "selftest: the search box must still be empty (must fail)"
        [ "$after" -ge "$threshold" ] && fail "SELFTEST: $id is in the box, so the assertion is alive" || true
        echo "SELFTEST unexpectedly found an empty box"
        exit 0
    fi
    [ "$after" -ge "$threshold" ] || fail "only $after $sig after placing $id (need >= $threshold)"
    echo "$after"
}

say "leg $LEG: $GAME"
launch_world "$GAME" MnsStructures

say "sites force-loaded and settled"
ctl tp 0 64 0 >/dev/null
ctl wait 40 >/dev/null
ctl command "forceload remove all" >/dev/null
FORCELOAD=$(ctl command "forceload add -160 -24 160 24" | jq -r '.chat | join("\n")')
echo "$FORCELOAD"
echo "$FORCELOAD" | grep -q 'force loaded' || fail "the sites were not force-loaded"
ctl wait 40 >/dev/null

say "A. mns:shrine (size 1; 10 gold_block in its template)"
# Site x=0 is a water column at this seed (measured with ctl block), and the
# shrine's own cannot_spawn_in_liquid start check rightly refuses it; x=16 is land.
place_and_count mns:shrine 16 gold_block 5 shrine
say "B. mns:sword (size 1; 79 gilded_blackstone in its template)"
place_and_count mns:sword 128 gilded_blackstone 20 sword
say "C. mns:small_arena (size 20 jigsaw; 8 deepslate_brick_stairs in its middle piece)"
place_and_count mns:small_arena -128 deepslate_brick_stairs 8 small_arena

say "D. /mns status"
STATUS=$(ctl command "mns status" | jq -r '.chat | join("\n")')
echo "$STATUS"
echo "$STATUS" | grep -q '52 structures' || fail "the readout does not name the carried structures: $STATUS"
echo "$STATUS" | grep -q 'moogs_structures:equip_armor_stand_processor' \
    || fail "the readout does not name the blocked processor: $STATUS"

if [ "$GAME" = "$CONTROL_GAME" ]; then
    fail "the control game placed the structures (this leg must fail)"
fi

say "E. the same Nightly without the package"
ctl quit >/dev/null 2>&1 || true
sleep 2
rm -f "$SOCK"
SCRATCH2=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mns-$LEG-change.XXXXXX)
export HORIZON_HOME=$SCRATCH2/home HORIZON_LAUNCHER_HOME=$SCRATCH2/launcher
export XDG_DATA_HOME=$SCRATCH2/data XDG_CONFIG_HOME=$SCRATCH2/config
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH2"
launch_world "$CONTROL_GAME" MnsStructures
ctl tp 16 64 0 >/dev/null
ctl command "forceload add -24 -24 48 24" >/dev/null
ctl wait 40 >/dev/null
WITHOUT_PLACE=$(ctl command "place structure mns:shrine 16 64 0" \
    | jq -r '.chat | join("\n")')
echo "place without the package: $WITHOUT_PLACE"
ctl wait 20 >/dev/null
WITHOUT_GOLD=$(count gold_block)
echo "without the package: gold_block=$WITHOUT_GOLD"
echo "$WITHOUT_PLACE" | grep -q 'There is no structure with type "mns:shrine"' \
    || fail "the control game placed the shrine: $WITHOUT_PLACE"
[ "$WITHOUT_GOLD" = 0 ] || fail "the control game placed $WITHOUT_GOLD gold_block"
rm -rf "$SCRATCH2" || true

echo "PASS: /place structure placed mns:shrine (>=5 gold_block from its 10), mns:sword (>=20 gilded_blackstone from its 79) and mns:small_arena (>=8 deepslate_brick_stairs from its middle piece) at their replied anchors; /mns status names 52 structures and the blocked equip_armor_stand processor; the same Nightly without the package answers 'There is no structure with type \"mns:shrine\"' and places nothing"
