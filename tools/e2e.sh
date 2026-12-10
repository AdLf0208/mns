#!/usr/bin/env bash
# Fail-capable in-game leg for slice 1 + slice 2 (spawner/loot readback):
# carried structures placed in a real level by the game's own jigsaw
# assembler, from the data this package carries.
#
#   ports/tools/launcher-game.sh build mns
#   eval "$(ports/tools/launcher-game.sh env mns)"
#   ports/tools/build-slot.sh run --job e2e-mns --port ports/mns --step e2e -- \
#       bash ports/mns/tools/e2e.sh
#
# Slice-1 assertions (thresholds derived from the templates):
#  A. mns:shrine (size 1, one template): its 1_21_0/shrine.nbt holds 10
#     gold_block; the search box goes 0 -> >= 5 gold_block.
#  B. mns:sword (size 1, one tall template): 79 gilded_blackstone in
#     1_21_0/sword.nbt; 0 -> >= 20.
#  C. mns:small_arena (size 20, multi-piece jigsaw): its middle piece alone
#     holds 8 deepslate_brick_stairs; 0 -> >= 8.
#  D. /mns status names the carried counts and the one blocked processor.
#  E. The same Nightly without the package answers
#     `There is no structure with type "mns:shrine"` and places nothing.
#
# Slice-2 assertions (expected values derived from the carried data BEFORE
# playing; see notes.md "Slice 2 expectations"):
#  F. Spawner runtime effect: the carried processor list
#     `mns:small_arena_spawners` is one `horizon:spawner_mobs` processor
#     (ports/mns/data/mns/worldgen/processor_list/small_arena_spawners.json)
#     with weighted mobs minecraft:zombified_piglin (5), minecraft:magma_cube
#     (3) and minecraft:skeleton (2). Every small_arena piece pool that
#     carries a spawner (start_pool/front/back/left) names that processor.
#     The template spawner block entities ship with an EMPTY placeholder
#     SpawnData{entity:{}} (measured in the .nbt palettes), so a placed
#     spawner whose `data get block ... SpawnData` names one of those three
#     ids proves the processor ran; an empty entity proves it did not.
#     The readback teleports next to each spawner first, so a
#     "not a block entity" reply cannot be a chunk-loading artefact.
#     Before placement the spawner count at the arena site must be 0.
#  G. Loot roll: the carried template selected at 26.3 for
#     mns:medium_house (1_21_5/houses/medium_house_1 via the pool's
#     `locations`) holds two loot containers: a BARREL at template [7,5,7]
#     with LootTable mns:chests/houses and a chest at [10,6,7] with
#     mns:chests/uncommon (measured in the .nbt; the houses container is
#     the barrel, not a chest).
#     The houses table (data/mns/loot_table/chests/houses.json) rolls from a
#     24-item union (see HOUSES_UNION below; the two `minecraft:empty`
#     entries roll nothing). The harness reads each placed chest's
#     LootTable back, interacts with the houses one, and asserts the parsed
#     `ctl container` contents are non-empty and wholly inside that union.
#     Before placement the chest count at the house site must be 0.
#
# `/place` anchors at the structure's sampled start height, not the
# requested y (the betterdungeons/mns slice-1 lesson), so counts and
# find-block searches run at the anchor height and above it.
#
# SELFTEST=structure inverts F (a spawner mob in the expected union must
# fail the inverted assertion), which must fail: that proves the assertion
# is alive. Headless: no screenshot oracle is claimed.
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

# Slice-2 expected unions (derived from the carried data, stated in the
# header before any play).
EXPECTED_MOBS="minecraft:zombified_piglin minecraft:magma_cube minecraft:skeleton"
HOUSES_UNION="minecraft:ancient_debris minecraft:arrow minecraft:cooked_porkchop minecraft:crimson_fungus minecraft:crimson_nylium minecraft:crimson_roots minecraft:crying_obsidian minecraft:diamond_pickaxe minecraft:diamond_shovel minecraft:gilded_blackstone minecraft:glowstone minecraft:gold_block minecraft:gold_nugget minecraft:golden_apple minecraft:golden_axe minecraft:golden_carrot minecraft:leather minecraft:netherite_scrap minecraft:netherite_upgrade_smithing_template minecraft:porkchop minecraft:saddle minecraft:snout_armor_trim_smithing_template minecraft:soul_sand minecraft:string"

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

# find_positions <block> <cx> <cy> <cz> <radius>: unique "x y z" lines for the
# nearest loaded blocks of a kind around a search centre (ctl find-block
# returns the nearest 16 with positions).
find_positions() {
    local block=$1 cx=$2 cy=$3 cz=$4 radius=$5
    ctl tp "$cx" "$cy" "$cz" >/dev/null
    ctl wait 10 >/dev/null
    ctl find-block "$block" "$radius" \
        | jq -r '.nearest[]? | "\(.pos[0]) \(.pos[1]) \(.pos[2])"'
}

# data_get <x> <y> <z> [path...]: the chat reply text of `data get block`.
data_get() {
    local x=$1 y=$2 z=$3; shift 3
    ctl command "data get block $x $y $z $*" | jq -r '.chat | join("\n")'
}

# place_and_count <structure id> <site x> <signature block> <threshold> <label>
# Sets LAST_ANCHOR_X/Y/Z to the replied anchor of the placement.
LAST_ANCHOR_X= LAST_ANCHOR_Y= LAST_ANCHOR_Z=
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
    local anchor
    anchor=$(echo "$placed" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
    read -r LAST_ANCHOR_X LAST_ANCHOR_Y LAST_ANCHOR_Z <<< "$anchor"
    echo "anchor: $anchor"
    ctl wait 40 >/dev/null
    local after
    after=$(scan_max "$LAST_ANCHOR_X" "$LAST_ANCHOR_Y" "$LAST_ANCHOR_Z" "$sig")
    echo "after $label: $sig=$after (threshold $threshold)"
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
# Slice-2 house candidates sit east of the slice-1 sites; load them too.
FORCELOAD2=$(ctl command "forceload add 176 -24 352 88" | jq -r '.chat | join("\n")')
echo "$FORCELOAD2"
echo "$FORCELOAD2" | grep -q 'force loaded' || fail "the house sites were not force-loaded"
ctl wait 40 >/dev/null

say "A. mns:shrine (size 1; 10 gold_block in its template)"
# Site x=0 is a water column at this seed (measured with ctl block), and the
# shrine's own cannot_spawn_in_liquid start check rightly refuses it; x=16 is land.
place_and_count mns:shrine 16 gold_block 5 shrine
say "B. mns:sword (size 1; 79 gilded_blackstone in its template)"
place_and_count mns:sword 128 gilded_blackstone 20 sword

say "F-before. no spawner at the small_arena site before placement"
ARENA_BEFORE=$(scan_max -128 64 0 minecraft:spawner)
echo "before small_arena: minecraft:spawner=$ARENA_BEFORE"
[ "$ARENA_BEFORE" = 0 ] || fail "a spawner was already at the small_arena site before placing it ($ARENA_BEFORE)"

say "C. mns:small_arena (size 20 jigsaw; 8 deepslate_brick_stairs in its middle piece)"
place_and_count mns:small_arena -128 deepslate_brick_stairs 8 small_arena
ARENA_AX=$LAST_ANCHOR_X; ARENA_AY=$LAST_ANCHOR_Y; ARENA_AZ=$LAST_ANCHOR_Z
echo "small_arena anchor: $ARENA_AX $ARENA_AY $ARENA_AZ"

say "F. spawner SpawnData readback (horizon:spawner_mobs processor)"
echo "expected mobs (carried small_arena_spawners): $EXPECTED_MOBS"
SPAWNERS=$({
    find_positions minecraft:spawner "$ARENA_AX" "$ARENA_AY" "$ARENA_AZ" 48
    find_positions minecraft:spawner "$ARENA_AX" $((ARENA_AY + 32)) "$ARENA_AZ" 48
    find_positions minecraft:spawner $((ARENA_AX + 24)) $((ARENA_AY + 16)) $((ARENA_AZ + 24)) 48
} | sort -u)
echo "spawner positions found: $(echo "$SPAWNERS" | grep -c . || true)"
echo "$SPAWNERS"
[ -n "$SPAWNERS" ] || fail "no spawner block exists after placing mns:small_arena near anchor $ARENA_AX $ARENA_AY $ARENA_AZ"
SPAWNER_MATCHES=0
SPAWNER_FIRST_MATCH=""
while read -r sx sy sz; do
    [ -n "$sx" ] || continue
    # Stand next to the spawner before reading it: `data get block` on a
    # block entity in an unloaded chunk also answers "not a block entity",
    # so distance must not be able to explain a missing readback.
    ctl tp $((sx + 2)) $((sy + 1)) "$sz" >/dev/null
    ctl wait 10 >/dev/null
    SPAWN_DATA=$(data_get "$sx" "$sy" "$sz" SpawnData)
    MOB=$(printf '%s' "$SPAWN_DATA" | grep -oE 'minecraft:[a-z_]+' | head -1 || true)
    if [ -z "$MOB" ]; then
        SPAWN_ID=$(data_get "$sx" "$sy" "$sz" SpawnData.entity.id)
        MOB=$(printf '%s' "$SPAWN_ID" | grep -oE 'minecraft:[a-z_]+' | head -1 || true)
        echo "spawner at $sx $sy $sz SpawnData.entity.id reply: $SPAWN_ID -> mob=${MOB:-NONE}"
    else
        echo "spawner at $sx $sy $sz SpawnData: $SPAWN_DATA -> mob=$MOB"
    fi
    case " $EXPECTED_MOBS " in
        *" $MOB "*)
            SPAWNER_MATCHES=$((SPAWNER_MATCHES + 1))
            [ -n "$SPAWNER_FIRST_MATCH" ] || SPAWNER_FIRST_MATCH="$sx $sy $sz $MOB"
            ;;
    esac
done <<EOF
$SPAWNERS
EOF
echo "spawner readbacks in the expected union: $SPAWNER_MATCHES (first: ${SPAWNER_FIRST_MATCH:-none})"
[ "$SPAWNER_MATCHES" -ge 1 ] \
    || fail "no placed spawner names an expected mob ($EXPECTED_MOBS) in its SpawnData; the horizon:spawner_mobs processor did not run or wrote a placeholder"
if [ "$SELFTEST" = structure ]; then
    say "selftest: the matching spawner must fail the inverted assertion"
    fail "SELFTEST: spawner at $SPAWNER_FIRST_MATCH is in the expected union, so the assertion is alive"
fi

say "D. /mns status"
STATUS=$(ctl command "mns status" | jq -r '.chat | join("\n")')
echo "$STATUS"
echo "$STATUS" | grep -q '52 structures' || fail "the readout does not name the carried structures: $STATUS"
echo "$STATUS" | grep -q 'moogs_structures:equip_armor_stand_processor' \
    || fail "the readout does not name the blocked processor: $STATUS"

say "G. mns:medium_house chest loot (mns:chests/houses)"
echo "expected loot union (carried houses table, 24 items): $HOUSES_UNION"
HOUSE_ID=""
HOUSE_AX= HOUSE_AY= HOUSE_AZ=
for site in "256 0" "320 0" "224 0" "256 64" "192 0" "288 32"; do
    read -r hx hz <<< "$site"
    BEFORE_CHEST=$(scan_max "$hx" 64 "$hz" minecraft:chest)
    BEFORE_BARREL=$(scan_max "$hx" 64 "$hz" minecraft:barrel)
    echo "candidate site $hx $hz: before minecraft:chest=$BEFORE_CHEST minecraft:barrel=$BEFORE_BARREL"
    { [ "$BEFORE_CHEST" = 0 ] && [ "$BEFORE_BARREL" = 0 ]; } \
        || { echo "site $hx $hz already has a chest or barrel; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:medium_house $hx 64 $hz" | jq -r '.chat | join("\n")')
    echo "place mns:medium_house at $hx $hz reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:medium_house"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r HOUSE_AX HOUSE_AY HOUSE_AZ <<< "$ANCHOR"
        HOUSE_ID="$hx $hz"
        echo "medium_house anchor: $ANCHOR"
        break
    fi
    echo "site $hx $hz refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$HOUSE_ID" ] || fail "mns:medium_house placed at no candidate site (every site refused or had a chest)"
ctl wait 40 >/dev/null

CHESTS=$({
    find_positions minecraft:chest "$HOUSE_AX" "$HOUSE_AY" "$HOUSE_AZ" 32
    find_positions minecraft:chest $((HOUSE_AX + 9)) $((HOUSE_AY + 16)) $((HOUSE_AZ + 5)) 32
    find_positions minecraft:chest "$HOUSE_AX" $((HOUSE_AY + 32)) "$HOUSE_AZ" 32
    find_positions minecraft:barrel "$HOUSE_AX" "$HOUSE_AY" "$HOUSE_AZ" 32
    find_positions minecraft:barrel $((HOUSE_AX + 9)) $((HOUSE_AY + 16)) $((HOUSE_AZ + 5)) 32
    find_positions minecraft:barrel "$HOUSE_AX" $((HOUSE_AY + 32)) "$HOUSE_AZ" 32
} | sort -u)
echo "loot-container positions found near the house anchor: $(echo "$CHESTS" | grep -c . || true)"
echo "$CHESTS"
[ -n "$CHESTS" ] || fail "no chest or barrel exists after placing mns:medium_house near anchor $HOUSE_AX $HOUSE_AY $HOUSE_AZ"

HOUSES_CHEST=""
while read -r cx cy cz; do
    [ -n "$cx" ] || continue
    LT=$(data_get "$cx" "$cy" "$cz" LootTable)
    TABLE=$(printf '%s' "$LT" | grep -oE 'mns:chests/[a-z_/]+' | head -1 || true)
    if [ -z "$TABLE" ]; then
        WHOLE=$(data_get "$cx" "$cy" "$cz")
        TABLE=$(printf '%s' "$WHOLE" | grep -oE 'mns:chests/[a-z_/]+' | head -1 || true)
        echo "chest at $cx $cy $cz LootTable reply: $LT; whole-block loot table: ${TABLE:-NONE}"
    else
        echo "chest at $cx $cy $cz LootTable: $LT -> $TABLE"
    fi
    [ "$TABLE" = "mns:chests/houses" ] && HOUSES_CHEST="$cx $cy $cz"
done <<EOF
$CHESTS
EOF
[ -n "$HOUSES_CHEST" ] || fail "no placed medium_house chest names LootTable mns:chests/houses (chests found: $CHESTS)"
read -r HCX HCY HCZ <<< "$HOUSES_CHEST"
echo "houses chest at $HCX $HCY $HCZ"

# Interact (opens + rolls the loot table), then read the container back.
# The barrel sits inside the house with solid blocks on most sides
# (template neighbours of [7,5,7]: spawner east, campfire west,
# prismarine south), so a stand cell is only used when `ctl block`
# proves the feet and head cells are air; standing on top of the barrel
# (offset 0 1 0) is tried first. Measured failure of the naive offsets:
# tp into a solid template block leaves the player ~8 blocks away and
# `interact` refuses ("out of reach (5.0)").
CONTAINER_JSON=""
CONTAINER_ITEMS=""
for offs in "0 1 0" "0 0 -1" "0 1 -1" "0 0 1" "0 1 1" "-1 0 0" "1 0 0" \
            "-1 1 0" "1 1 0" "0 0 -2" "0 1 -2" "0 0 2" "0 1 2" \
            "-2 0 0" "2 0 0" "-2 1 0" "2 1 0" "0 2 0"; do
    read -r ox oy oz <<< "$offs"
    tx=$((HCX + ox)); ty=$((HCY + oy)); tz=$((HCZ + oz))
    FEET=$(ctl block "$tx" "$ty" "$tz" 2>/dev/null | grep -oE 'minecraft:[a-z_]+' | head -1 || true)
    HEAD=$(ctl block "$tx" $((ty + 1)) "$tz" 2>/dev/null | grep -oE 'minecraft:[a-z_]+' | head -1 || true)
    case "$FEET" in minecraft:air|minecraft:cave_air|"") ;; *) echo "stand offset $offs: feet cell is $FEET, skipping"; continue ;; esac
    case "$HEAD" in minecraft:air|minecraft:cave_air|"") ;; *) echo "stand offset $offs: head cell is $HEAD, skipping"; continue ;; esac
    ctl tp "$tx" "$ty" "$tz" >/dev/null
    ctl wait 10 >/dev/null
    ctl look-at-block "$HCX" "$HCY" "$HCZ" >/dev/null 2>&1 || true
    INTERACT_OUT=$(ctl interact "$HCX" "$HCY" "$HCZ" 2>&1 || true)
    echo "interact container from offset $offs: $INTERACT_OUT"
    ctl wait 20 >/dev/null
    CONTAINER_JSON=$(ctl container "$HCX" "$HCY" "$HCZ" 2>&1 || true)
    echo "container at $HCX $HCY $HCZ: $CONTAINER_JSON"
    CONTAINER_ITEMS=$(printf '%s' "$CONTAINER_JSON" \
        | jq -r '[(.slots // .result.slots // [])[]? | select(. != null) | "\((.item // .id // .name)) \(.count // 1)"] | join(", ")' 2>/dev/null || true)
    ctl close >/dev/null 2>&1 || true
    [ -n "$CONTAINER_ITEMS" ] && break
    echo "container still empty from offset $offs; trying the next stand-off"
done
[ -n "$CONTAINER_ITEMS" ] || fail "the houses chest at $HCX $HCY $HCZ rolled no items (container: $CONTAINER_JSON)"
echo "houses chest contents: $CONTAINER_ITEMS"
# Every rolled item must be inside the carried houses union.
ITEMS_OK=1
for entry in $(printf '%s' "$CONTAINER_ITEMS" | tr ',' ' '); do
    case "$entry" in
        minecraft:*|*:*) ;;
        [0-9]*) continue ;;
        *) entry="minecraft:$entry" ;;
    esac
    case " $HOUSES_UNION " in
        *" $entry "*) ;;
        *) echo "item outside the houses union: $entry"; ITEMS_OK=0 ;;
    esac
done
[ "$ITEMS_OK" = 1 ] || fail "the houses chest rolled an item outside the carried mns:chests/houses union: $CONTAINER_ITEMS"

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
WITHOUT_ARENA=$(ctl command "place structure mns:small_arena -128 64 0" \
    | jq -r '.chat | join("\n")')
echo "place small_arena without the package: $WITHOUT_ARENA"
echo "$WITHOUT_ARENA" | grep -q 'There is no structure with type "mns:small_arena"' \
    || fail "the control game placed small_arena: $WITHOUT_ARENA"
WITHOUT_SPAWNER=$(scan_max -128 64 0 minecraft:spawner)
echo "without the package at the arena site: minecraft:spawner=$WITHOUT_SPAWNER"
[ "$WITHOUT_SPAWNER" = 0 ] || fail "the control game placed $WITHOUT_SPAWNER spawners"
WITHOUT_HOUSE=$(ctl command "place structure mns:medium_house 256 64 0" \
    | jq -r '.chat | join("\n")')
echo "place medium_house without the package: $WITHOUT_HOUSE"
echo "$WITHOUT_HOUSE" | grep -q 'There is no structure with type "mns:medium_house"' \
    || fail "the control game placed medium_house: $WITHOUT_HOUSE"
WITHOUT_CHEST=$(scan_max 256 64 0 minecraft:chest)
echo "without the package at the house site: minecraft:chest=$WITHOUT_CHEST"
[ "$WITHOUT_CHEST" = 0 ] || fail "the control game placed $WITHOUT_CHEST chests"
rm -rf "$SCRATCH2" || true

echo "PASS: /place structure placed mns:shrine (>=5 gold_block from its 10), mns:sword (>=20 gilded_blackstone from its 79) and mns:small_arena (>=8 deepslate_brick_stairs from its middle piece) at their replied anchors; a placed small_arena spawner names SpawnData mob $SPAWNER_FIRST_MATCH (in the carried union: $EXPECTED_MOBS); the mns:medium_house houses chest at $HOUSES_CHEST rolled non-empty contents inside the carried mns:chests/houses union: $CONTAINER_ITEMS; /mns status names 52 structures and the blocked equip_armor_stand processor; the same Nightly without the package answers 'There is no structure with type \"mns:shrine\"' (and small_arena/medium_house) and places nothing"
