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
# Slice-3 assertions (expected values derived from the carried data BEFORE
# playing; see notes.md "Slice 3 expectations"):
#  H. Trial-spawner/vault BE readback: the carried processor list
#     `mns:dragon_arena_pillars`
#     (data/mns/worldgen/processor_list/dragon_arena_pillars.json) is the
#     carry's form of the library's trial_spawner/vault
#     randomizing processors: `minecraft:rule` + `horizon:edit` rules that
#     set trial-spawner `normal_config`/`ominous_config` from the carried
#     configs (data/mns/trial_spawner/dragon_arena/{normal,ominous}.json)
#     and vault `config.loot_table` to `mns:vaults/dragon_arena/main`
#     (normal: key minecraft:trial_key) or
#     `mns:vaults/dragon_arena/main_ominous` (ominous:
#     minecraft:ominous_trial_key) for every facing/ominous/state
#     combination. The templates the 26.3 pools select ship trial-spawner
#     BEs with only a placeholder `spawn_data{entity:{}}` (no config at
#     all: measured in head/r1/c2 palettes).
#     Measured pin behaviour (slice 3, probe-trial-be-slice3.log): a
#     *string* config id the pin's trial-config registry does not know is
#     dropped at block-entity load (that registry is loaded only from the
#     prepared vanilla root, never from a mod overlay), while an inline
#     config compound persists. Patch 3 in tools/apply_patches.py
#     therefore inlines the carried configs into the rule edit data, so
#     the assertion fingerprints the INLINE normal config by values only
#     the carried dragon normal config has: `simultaneous_mobs: 3.0f`
#     (3.0 in normal.json; default 1) and its loot eject
#     `mns:spawners/dragon_arena/trial_reward_key` — neither can appear in
#     a placeholder BE. The c2 vaults (2 normal + 1 ominous in
#     1_21_5/dragon_arena/c2) read back their config loot tables (the
#     template BEs already carry them and the pin vault BE keeps them).
#     Before placement trial_spawner and vault counts at the dragon site
#     must be 0. The head piece (the start piece) alone holds 1 trial
#     spawner (template [42,2,22] of 48x41x47), so the readback searches
#     the anchor, anchor+32 and a +/-64 grid around the anchor
#     (anchor-aware like slices 1/2).
#
# Slice-4 assertions (expected values derived from the carried data BEFORE
# playing; see notes.md "Slice 4 expectations"):
#  I. Large-arena trial-spawner/vault BE readback: the carried processor
#     list `mns:large_arena_pillars`
#     (data/mns/worldgen/processor_list/large_arena_pillars.json) is the
#     same minecraft:rule + horizon:edit family, carrying patch 3's
#     inlined configs from data/mns/trial_spawner/large_arena/{normal,
#     ominous}.json (normal: simultaneous_mobs 2.0, total_mobs 7.0,
#     ticks 40, potentials wither_skeleton 3 / skeleton 2, loot eject
#     mns:spawners/large_arena/trial_reward_key; ominous:
#     simultaneous_mobs 3.0, total_mobs 10.0, ticks 30, loot
#     .../trial_reward_key_ominous) and vault config.loot_table
#     mns:vaults/large_arena/main (normal) / main_ominous (ominous).
#     Templates the 26.3 pools select (measured in the .nbt palettes):
#     start r1 (1_21_9) holds 2 vaults with main already in their BEs;
#     l1 (1_21_9) holds 1 trial spawner + 2 vaults; l2 (1_21_0) holds 1
#     trial spawner; r2 (1_21_0) holds 2 trial spawners. Patch 3 covers
#     the large list in the shipped zip (0 string config refs remain;
#     inline simultaneous 2.0/3.0 and total 7.0/10.0 present). Before
#     placement trial_spawner and vault counts at the large site must
#     be 0; searches scan the anchor, +16/+32 and a +/-64 grid
#     (anchor-aware like slices 1-3; structure start_height absolute 35).
#     The normal fingerprint is loot + total_mobs: 7.0f + NO
#     simultaneous_mobs field in the one normal_config readback:
#     measured deviation from the brief's literal "2.0f verbatim" —
#     the pin's TrialConfig default simultaneous_mobs is exactly 2.0
#     (crates/horizon-client-render/src/chunk/block_entity.rs:475 at
#     the pin) and its encoder omits fields equal to the default
#     (crates/horizon-client/src/mobs/trial_spawner.rs:106-127), so
#     the carried 2.0 (and ticks 40, the added-per-player 1.0/2.0)
#     decode back to 2.0 but never encode. Absence is still
#     fail-capable: a normal slot carrying any other simultaneous
#     value (e.g. the ominous 3.0 swapped in) would encode the field
#     and fail; loot + total 7.0f (default is 6.0, hence encoded)
#     separate it from the vanilla default config.
#
# Slice-5 assertions (expected values derived from the carried data BEFORE
# playing; see notes.md "Slice 5 expectations"):
#  J. Pillar-processor readback: the carried list
#     `mns:large_arena_pillars` starts with `horizon:pillar`
#     (ports/mns/data/mns/worldgen/processor_list/large_arena_pillars.json):
#     direction down, pillar_length 128, original_replaced_block
#     minecraft:chiseled_deepslate, one trigger minecraft:orange_stained_glass
#     -> replacement minecraft:deepslate, and a pillar_state_randomizer
#     (default minecraft:deepslate; entries minecraft:magma_block prob 0.35
#     at max_y 32, minecraft:cobbled_deepslate prob 0.2). Measured in every
#     template the 26.3 large_arena pools select (r1/l1 1_21_9, l2/r2
#     1_21_0, l3/r3 1_21_9), ALL orange_stained_glass triggers sit at template
#     y=0 (r1/l1: 1179 each; l2/r2: 573; l3/r3: 515), so the cell below a
#     trigger is absent from the template (outside it): a column written
#     there cannot be template-baked. At the pin the processor turns each
#     trigger cell into original_replaced_block (chiseled_deepslate) and
#     fills downward from the trigger through world blocks that do not
#     occlude, to the first land, within 128 (crates/horizon-world/src/
#     worldgen/structure/processor/pillars.rs, Pillar::process at the pin).
#     The cell above a trigger is a floor block (most often
#     deepslate_bricks/deepslate_tiles/cracked_deepslate_bricks), which
#     separates a pillar sheet base from template-internal chiseled walls.
#     Measured at the buried 768 site (probe-pillar2-slice5.log): the
#     sheet lands at world y=35 (start_height absolute 35; vaults at
#     y=40 = 35+5 and trials at y=38/57-58 = 35+template_y confirm the
#     piece origin), under ~27 blocks of terrain (surface ~62), so
#     every sampled sheet cell has occluding stone directly below and
#     the processor grows nothing there (its passable/first-land rule).
#     Natural generation's enhanced-terrain kernel carve clears below
#     the piece before placement; a live /place does not run it. Leg J
#     therefore carves one disclosed shaft (724, y0..35, 40; a proven
#     sheet cell: y35 chiseled, y36 deepslate_bricks above) to air
#     before placement in the leg-I loop -- the template holds no block
#     below y=0 there -- and requires: before counts of
#     chiseled_deepslate and orange_stained_glass at the accepted site
#     are 0 (leg-I candidate loop); after placement the orange count
#     is 0 (every trigger replaced); the shaft base reads
#     minecraft:chiseled_deepslate with a floor block above; and the
#     35 shaft cells y34..y0 all read back in the randomizer set
#     {deepslate, cobbled_deepslate, magma_block} by parsed `ctl
#     block`, at least one of them minecraft:deepslate, with the land
#     at y=-1 printed as terminator. A column of template air/glass,
#     surviving orange triggers, or a break in the shaft fails.
#
# Slice-6 assertions (expected values derived from the carried data BEFORE
# playing; see notes.md "Slice 6 expectations"):
#  K. mns:warped_house placement: every one of the 6 templates the 26.3
#     start pool selects (1_21_0 warped_house_1/2/3/6, 1_21_4 _4/_5) holds
#     EXACTLY 78 minecraft:warped_planks (measured in the .nbt palettes;
#     variant-invariant), first at template [4,0,5] ([4,0,4] in _6). Before
#     placement warped_planks at the accepted site = 0; after, >= 39 (half
#     the exact template count), and a signature position from find-block
#     reads back minecraft:warped_planks by polled `ctl block`.
#  L. mns:copper_tower placement: its single template
#     (1_21_0/copper_tower, 13x17x18) holds EXACTLY 111
#     minecraft:mud_bricks, first at template [2,0,11]. Before = 0; after
#     >= 55 (half), polled `ctl block` signature readback likewise.
#  M. mns:mega_fortress placement (the one structure whose pools carry
#     `mns:pillars_armored`): start pool is the single element
#     mega_crossing_center_1 (1_21_9, processor mns:pillars_armored, size
#     43x48x43): 3163 minecraft:red_nether_bricks (first [0,1,13]), 853
#     minecraft:red_stained_glass pillar triggers (first [2,0,2]), and 4
#     spawners at template [16,30,16]/[16,30,26]/[26,30,16]/[26,30,26]
#     (offsets -5/+5 from the template centre 21,21) with placeholder
#     SpawnData. The structure's start_height is absolute 19 (fixed_height
#     land search), so the start spawners land at anchor_y-15 (19+30) on
#     the anchor +/-5 square, whatever the piece rotation (the square is
#     rotation-symmetric). Before placement red_nether_bricks = 0; after,
#     >= 500 within radius 48 of the anchor at y=anchor, +16/+32 heights
#     (start template alone carries 3163). The pillars_armored processor
#     must then have run: red_stained_glass after = 0 (every trigger
#     replaced), at least one derived-square spawner reads back
#     minecraft:spawner by polled `ctl block` and its SpawnData names a
#     mob in the carried pillars_armored union {wither_skeleton, blaze,
#     skeleton} (data/mns/worldgen/processor_list/pillars_armored.json).
#     Measured carry defect behind this leg (patch 4, slice 6):
#     mega_fortress ships jigsaw size 128, and the pin decode bounds depth
#     to 0..=20 (`jigsaw_reach_in_range`, start.rs), decoding it
#     Unsupported so it never placed (probe-mega2-slice6.log: 13 chunks,
#     0 blocks); tools/apply_patches.py patch 4 caps depth at 20
#     (betterfortresses precedent), red DEPTH CHECK:FAIL -> green, 0.1.3.
#
# SELFTEST=structure inverts M (a qualifying derived-square spawner +
# red-trigger replacement must fail the inverted assertion), which must
# fail: that proves the assertion is alive. (Slice 2 inverted F, slice 3
# inverted H, slice 4 inverted I, slice 5 inverted J the same way; the
# inversion now sits on the newest readback.) Headless: no screenshot
# oracle is claimed.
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
# Slice-3 expected inline-config fingerprints (from the carried
# data/mns/trial_spawner/dragon_arena/{normal,ominous}.json, stated above;
# patch 3 inlines them because the pin drops mod string config ids).
EXPECTED_TRIAL_NORMAL="mns:spawners/dragon_arena/trial_reward_key"
EXPECTED_TRIAL_OMINOUS="mns:spawners/dragon_arena/trial_reward_key_ominous"
EXPECTED_VAULT_MAIN="mns:vaults/dragon_arena/main"
EXPECTED_VAULT_OMINOUS="mns:vaults/dragon_arena/main_ominous"
# Slice-4 expected inline-config fingerprints (from the carried
# data/mns/trial_spawner/large_arena/{normal,ominous}.json, stated above).
EXPECTED_LARGE_TRIAL_NORMAL="mns:spawners/large_arena/trial_reward_key"
EXPECTED_LARGE_TRIAL_OMINOUS="mns:spawners/large_arena/trial_reward_key_ominous"
EXPECTED_LARGE_VAULT_MAIN="mns:vaults/large_arena/main"
EXPECTED_LARGE_VAULT_OMINOUS="mns:vaults/large_arena/main_ominous"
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

# ctl_block_id <x> <y> <z>: the block id parsed from `ctl block <x> <y> <z>`.
ctl_block_id() {
    ctl block "$1" "$2" "$3" 2>/dev/null | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true
}

# poll_block_eq <x> <y> <z> <expected>: echo the block id once `ctl block`
# reads <expected> (placement readbacks poll, slice-5 lesson), else the
# last id seen after the tries. Echoes "id" only; callers compare.
poll_block_eq() {
    local x=$1 y=$2 z=$3 want=$4 id="" try
    ctl tp "$x" "$y" "$z" >/dev/null
    ctl wait 10 >/dev/null
    for try in 1 2 3 4 5 6 7 8 9 10; do
        id=$(ctl_block_id "$x" "$y" "$z")
        [ "$id" = "$want" ] && break
        ctl wait 10 >/dev/null
    done
    echo "$id"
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
# Slice-3 dragon_arena candidates sit further east; load them too (two
# calls: one 384x192 area is 325 chunks, over the 256-chunk cap, measured).
FORCELOAD3=$(ctl command "forceload add 352 -96 736 0" | jq -r '.chat | join("\n")')
echo "$FORCELOAD3"
echo "$FORCELOAD3" | grep -q 'force loaded' || fail "the dragon_arena sites (south half) were not force-loaded"
FORCELOAD4=$(ctl command "forceload add 352 0 736 96" | jq -r '.chat | join("\n")')
echo "$FORCELOAD4"
echo "$FORCELOAD4" | grep -q 'force loaded' || fail "the dragon_arena sites (north half) were not force-loaded"
# Slice-4 large_arena candidates sit further east; load them too (two
# calls, same 256-chunk cap as the dragon sites).
FORCELOAD5=$(ctl command "forceload add 736 -96 1088 0" | jq -r '.chat | join("\n")')
echo "$FORCELOAD5"
echo "$FORCELOAD5" | grep -q 'force loaded' || fail "the large_arena sites (south half) were not force-loaded"
FORCELOAD6=$(ctl command "forceload add 736 0 1088 96" | jq -r '.chat | join("\n")')
echo "$FORCELOAD6"
echo "$FORCELOAD6" | grep -q 'force loaded' || fail "the large_arena sites (north half) were not force-loaded"
# Slice-6 sweep sites sit further east (warped_house ~1152, copper_tower
# ~1408, mega_fortress ~1792 with its +/-128 reach); load them in
# <=256-chunk tiles (320x128 blocks = 189 chunks, probe-sweep measured).
for area in "1088 -128 1408 0" "1088 0 1408 128" "1408 -128 1728 0" "1728 -128 2048 0" "1408 0 1728 128" "1728 0 2048 128"; do
    FORCELOAD_SWEEP=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP"
    echo "$FORCELOAD_SWEEP" | grep -q 'force loaded' || fail "the sweep sites ($area) were not force-loaded"
done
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
# The SELFTEST=structure inversion moved to slice-3 leg H below (it
# inverts the trial-spawner normal_config readback there).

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

say "H. mns:dragon_arena trial-spawner/vault BE readback (dragon_arena_pillars processor)"
echo "expected inline normal_config fingerprint: loot $EXPECTED_TRIAL_NORMAL + simultaneous_mobs: 3.0f (carried dragon normal.json)"
echo "expected inline ominous_config fingerprint: loot $EXPECTED_TRIAL_OMINOUS + simultaneous_mobs: 4.0f (carried dragon ominous.json)"
echo "expected vault loot tables: $EXPECTED_VAULT_MAIN (normal) / $EXPECTED_VAULT_OMINOUS (ominous)"
DRAGON_ID=""
DRAGON_AX= DRAGON_AY= DRAGON_AZ=
DRAGON_SITE_X=512 DRAGON_SITE_Z=0
for site in "512 0" "576 0" "448 0" "640 0" "512 64" "512 -64" "384 0" "704 0"; do
    read -r dx0 dz0 <<< "$site"
    BEFORE_TRIAL=$(scan_max "$dx0" 64 "$dz0" minecraft:trial_spawner)
    BEFORE_VAULT=$(scan_max "$dx0" 64 "$dz0" minecraft:vault)
    echo "candidate site $dx0 $dz0: before minecraft:trial_spawner=$BEFORE_TRIAL minecraft:vault=$BEFORE_VAULT"
    { [ "$BEFORE_TRIAL" = 0 ] && [ "$BEFORE_VAULT" = 0 ]; } \
        || { echo "site $dx0 $dz0 already has a trial spawner or vault; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:dragon_arena $dx0 64 $dz0" | jq -r '.chat | join("\n")')
    echo "place mns:dragon_arena at $dx0 $dz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:dragon_arena"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r DRAGON_AX DRAGON_AY DRAGON_AZ <<< "$ANCHOR"
        DRAGON_ID="$dx0 $dz0"
        DRAGON_SITE_X=$dx0 DRAGON_SITE_Z=$dz0
        echo "dragon_arena anchor: $ANCHOR"
        break
    fi
    echo "site $dx0 $dz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$DRAGON_ID" ] || fail "mns:dragon_arena placed at no candidate site (every site refused or had a trial spawner/vault)"
ctl wait 60 >/dev/null

# Anchor-aware search: the head (start) piece holds 1 trial spawner within
# its 48x41x47 bounds; the c2 piece (3 vaults + 1 trial spawner) attaches
# by jigsaw, so search a +/-64 grid at the anchor, +16 and +32 heights.
find_grid() {
    local block=$1 ax=$2 ay=$3 az=$4
    local gx gy gz
    for gx in -64 0 64; do
        for gz in -64 0 64; do
            for gy in 0 16 32; do
                find_positions "$block" $((ax + gx)) $((ay + gy)) $((az + gz)) 48
            done
        done
    done
}
TRIALS=$({ find_grid minecraft:trial_spawner "$DRAGON_AX" "$DRAGON_AY" "$DRAGON_AZ"; } | sort -u)
echo "trial_spawner positions found near the dragon_arena anchor: $(echo "$TRIALS" | grep -c . || true)"
echo "$TRIALS"
[ -n "$TRIALS" ] || fail "no trial_spawner block exists after placing mns:dragon_arena near anchor $DRAGON_AX $DRAGON_AY $DRAGON_AZ"
VAULTS=$({ find_grid minecraft:vault "$DRAGON_AX" "$DRAGON_AY" "$DRAGON_AZ"; } | sort -u)
echo "vault positions found near the dragon_arena anchor: $(echo "$VAULTS" | grep -c . || true)"
echo "$VAULTS"
[ -n "$VAULTS" ] || fail "no vault block exists after placing mns:dragon_arena near anchor $DRAGON_AX $DRAGON_AY $DRAGON_AZ"

TRIAL_MATCHES=0
TRIAL_OMINOUS_MATCHES=0
TRIAL_FIRST_MATCH=""
while read -r tx ty tz; do
    [ -n "$tx" ] || continue
    ctl tp $((tx + 2)) $((ty + 1)) "$tz" >/dev/null
    ctl wait 10 >/dev/null
    NC=$(data_get "$tx" "$ty" "$tz" normal_config)
    echo "trial_spawner at $tx $ty $tz normal_config: $NC"
    WHOLE=""
    if ! printf '%s' "$NC" | grep -q "$EXPECTED_TRIAL_NORMAL"; then
        WHOLE=$(data_get "$tx" "$ty" "$tz")
        echo "trial_spawner at $tx $ty $tz whole block data: $WHOLE"
    fi
    # Inline-config fingerprint: the carried dragon normal config's loot
    # eject id plus its simultaneous_mobs value; a placeholder BE has
    # neither (probe-trial-be-slice3.log pins the encode form).
    if { printf '%s' "$NC" | grep -q "$EXPECTED_TRIAL_NORMAL" \
        || printf '%s' "$WHOLE" | grep -q "$EXPECTED_TRIAL_NORMAL"; } \
        && { printf '%s' "$NC" | grep -q "simultaneous_mobs: 3.0f" \
        || printf '%s' "$WHOLE" | grep -q "simultaneous_mobs: 3.0f"; }; then
        TRIAL_MATCHES=$((TRIAL_MATCHES + 1))
        [ -n "$TRIAL_FIRST_MATCH" ] || TRIAL_FIRST_MATCH="$tx $ty $tz"
        OC=$(data_get "$tx" "$ty" "$tz" ominous_config)
        echo "trial_spawner at $tx $ty $tz ominous_config: $OC"
        if { printf '%s' "$OC" | grep -q "$EXPECTED_TRIAL_OMINOUS" \
            || printf '%s' "$WHOLE" | grep -q "$EXPECTED_TRIAL_OMINOUS"; } \
            && { printf '%s' "$OC" | grep -q "simultaneous_mobs: 4.0f" \
            || printf '%s' "$WHOLE" | grep -q "simultaneous_mobs: 4.0f"; }; then
            TRIAL_OMINOUS_MATCHES=$((TRIAL_OMINOUS_MATCHES + 1))
        fi
    fi
done <<EOF
$TRIALS
EOF
echo "trial readbacks fingerprinting the inline normal_config (loot $EXPECTED_TRIAL_NORMAL + simultaneous_mobs 3.0f): $TRIAL_MATCHES (first: ${TRIAL_FIRST_MATCH:-none}); ominous (loot $EXPECTED_TRIAL_OMINOUS + simultaneous_mobs 4.0f): $TRIAL_OMINOUS_MATCHES"
[ "$TRIAL_MATCHES" -ge 1 ] \
    || fail "no placed trial spawner carries the inline dragon normal_config (loot $EXPECTED_TRIAL_NORMAL, simultaneous_mobs: 3.0f); the dragon_arena_pillars trial rule+edit processor did not run, its string config id was dropped at BE load, or it wrote a placeholder"
[ "$TRIAL_OMINOUS_MATCHES" -ge 1 ] \
    || fail "no placed trial spawner carries the inline dragon ominous_config (loot $EXPECTED_TRIAL_OMINOUS, simultaneous_mobs: 4.0f)"

VAULT_MAIN_MATCHES=0
VAULT_OMINOUS_MATCHES=0
VAULT_FIRST_MATCH=""
while read -r vx vy vz; do
    [ -n "$vx" ] || continue
    ctl tp $((vx + 2)) $((vy + 1)) "$vz" >/dev/null
    ctl wait 10 >/dev/null
    CFG=$(data_get "$vx" "$vy" "$vz" config)
    LT=$(data_get "$vx" "$vy" "$vz" config.loot_table)
    echo "vault at $vx $vy $vz config: $CFG"
    echo "vault at $vx $vy $vz config.loot_table: $LT"
    COMBINED="$CFG $LT"
    if ! printf '%s' "$COMBINED" | grep -qE 'mns:vaults/dragon_arena/main(_ominous)?'; then
        WHOLE=$(data_get "$vx" "$vy" "$vz")
        echo "vault at $vx $vy $vz whole block data: $WHOLE"
        COMBINED="$COMBINED $WHOLE"
    fi
    # Check the ominous id first: it contains the normal id as a prefix.
    if printf '%s' "$COMBINED" | grep -q "$EXPECTED_VAULT_OMINOUS"; then
        VAULT_OMINOUS_MATCHES=$((VAULT_OMINOUS_MATCHES + 1))
        [ -n "$VAULT_FIRST_MATCH" ] || VAULT_FIRST_MATCH="$vx $vy $vz $EXPECTED_VAULT_OMINOUS"
    elif printf '%s' "$COMBINED" | grep -q "$EXPECTED_VAULT_MAIN"; then
        VAULT_MAIN_MATCHES=$((VAULT_MAIN_MATCHES + 1))
        [ -n "$VAULT_FIRST_MATCH" ] || VAULT_FIRST_MATCH="$vx $vy $vz $EXPECTED_VAULT_MAIN"
    fi
done <<EOF
$VAULTS
EOF
echo "vault readbacks naming loot_table $EXPECTED_VAULT_MAIN: $VAULT_MAIN_MATCHES; naming $EXPECTED_VAULT_OMINOUS: $VAULT_OMINOUS_MATCHES (first: ${VAULT_FIRST_MATCH:-none})"
[ $((VAULT_MAIN_MATCHES + VAULT_OMINOUS_MATCHES)) -ge 1 ] \
    || fail "no placed vault names loot_table $EXPECTED_VAULT_MAIN or $EXPECTED_VAULT_OMINOUS; the dragon_arena_pillars vault rule+edit processor did not run"
[ "$VAULT_MAIN_MATCHES" -ge 1 ] \
    || fail "no placed vault names the normal loot_table $EXPECTED_VAULT_MAIN (c2 carries 2 normal vaults)"

say "I. mns:large_arena trial-spawner/vault BE readback (large_arena_pillars processor)"
echo "expected inline normal_config fingerprint: loot $EXPECTED_LARGE_TRIAL_NORMAL + total_mobs: 7.0f + no simultaneous_mobs field (carried large normal.json simultaneous_mobs 2.0 is the pin TrialConfig default, omitted by its encoder; see header)"
echo "expected inline ominous_config fingerprint: loot $EXPECTED_LARGE_TRIAL_OMINOUS + simultaneous_mobs: 3.0f + total_mobs: 10.0f (carried large ominous.json)"
echo "expected vault loot tables: $EXPECTED_LARGE_VAULT_MAIN (normal) / $EXPECTED_LARGE_VAULT_OMINOUS (ominous)"
LARGE_ID=""
LARGE_AX= LARGE_AY= LARGE_AZ=
LARGE_SITE_X=768 LARGE_SITE_Z=0
for site in "768 0" "832 0" "896 0" "768 64" "768 -64" "960 0" "1024 0" "832 64"; do
    read -r lx0 lz0 <<< "$site"
    BEFORE_LARGE_TRIAL=$(scan_max "$lx0" 64 "$lz0" minecraft:trial_spawner)
    BEFORE_LARGE_VAULT=$(scan_max "$lx0" 64 "$lz0" minecraft:vault)
    BEFORE_LARGE_CHISELED=$(scan_max "$lx0" 64 "$lz0" minecraft:chiseled_deepslate)
    BEFORE_LARGE_ORANGE=$(scan_max "$lx0" 64 "$lz0" minecraft:orange_stained_glass)
    echo "candidate site $lx0 $lz0: before minecraft:trial_spawner=$BEFORE_LARGE_TRIAL minecraft:vault=$BEFORE_LARGE_VAULT minecraft:chiseled_deepslate=$BEFORE_LARGE_CHISELED minecraft:orange_stained_glass=$BEFORE_LARGE_ORANGE"
    { [ "$BEFORE_LARGE_TRIAL" = 0 ] && [ "$BEFORE_LARGE_VAULT" = 0 ] && [ "$BEFORE_LARGE_CHISELED" = 0 ] && [ "$BEFORE_LARGE_ORANGE" = 0 ]; } \
        || { echo "site $lx0 $lz0 already has a trial spawner, vault, chiseled_deepslate or orange_stained_glass; skipping"; continue; }
    if [ "$lx0" = 768 ] && [ "$lz0" = 0 ]; then
        echo "pillar shaft preparation (leg J): carve air below the proven sheet cell 724 35 40 (probe-pillar2: y35 sheet, y36 deepslate_bricks) before placement, mimicking the enhanced-terrain kernel carve a live /place does not run"
        ctl tp 724 60 40 >/dev/null
        ctl wait 10 >/dev/null
        echo "shaft land before: 724 -1 40=$(ctl_block_id 724 -1 40) 724 0 40=$(ctl_block_id 724 0 40)"
        echo "trigger cell before carve: 724 35 40=$(ctl_block_id 724 35 40) (natural stone: first_land_y at the pin stops there, so the shaft must include y35)"
        SHAFT_FILL=$(ctl command "fill 724 0 40 724 35 40 minecraft:air" | jq -r '.chat | join("\n")')
        echo "fill shaft reply: $SHAFT_FILL"
        echo "shaft cells after carve: 724 34 40=$(ctl_block_id 724 34 40) 724 20 40=$(ctl_block_id 724 20 40) 724 0 40=$(ctl_block_id 724 0 40)"
    fi
    PLACED=$(ctl command "place structure mns:large_arena $lx0 64 $lz0" | jq -r '.chat | join("\n")')
    echo "place mns:large_arena at $lx0 $lz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:large_arena"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r LARGE_AX LARGE_AY LARGE_AZ <<< "$ANCHOR"
        LARGE_ID="$lx0 $lz0"
        LARGE_SITE_X=$lx0 LARGE_SITE_Z=$lz0
        echo "large_arena anchor: $ANCHOR"
        break
    fi
    echo "site $lx0 $lz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$LARGE_ID" ] || fail "mns:large_arena placed at no candidate site (every site refused or had a trial spawner/vault)"
ctl wait 60 >/dev/null

# Anchor-aware search: the start piece r1 (31x47x48, 2 vaults) anchors the
# structure; l1/l2/r2 pieces attach by jigsaw and carry the trial spawners,
# so search a +/-64 grid at the anchor, +16 and +32 heights (like leg H).
LARGE_TRIALS=$({ find_grid minecraft:trial_spawner "$LARGE_AX" "$LARGE_AY" "$LARGE_AZ"; } | sort -u)
echo "trial_spawner positions found near the large_arena anchor: $(echo "$LARGE_TRIALS" | grep -c . || true)"
echo "$LARGE_TRIALS"
[ -n "$LARGE_TRIALS" ] || fail "no trial_spawner block exists after placing mns:large_arena near anchor $LARGE_AX $LARGE_AY $LARGE_AZ"
LARGE_VAULTS=$({ find_grid minecraft:vault "$LARGE_AX" "$LARGE_AY" "$LARGE_AZ"; } | sort -u)
echo "vault positions found near the large_arena anchor: $(echo "$LARGE_VAULTS" | grep -c . || true)"
echo "$LARGE_VAULTS"
[ -n "$LARGE_VAULTS" ] || fail "no vault block exists after placing mns:large_arena near anchor $LARGE_AX $LARGE_AY $LARGE_AZ"

LARGE_TRIAL_MATCHES=0
LARGE_TRIAL_OMINOUS_MATCHES=0
LARGE_TRIAL_FIRST_MATCH=""
while read -r tx ty tz; do
    [ -n "$tx" ] || continue
    ctl tp $((tx + 2)) $((ty + 1)) "$tz" >/dev/null
    ctl wait 10 >/dev/null
    NC=$(data_get "$tx" "$ty" "$tz" normal_config)
    echo "trial_spawner at $tx $ty $tz normal_config: $NC"
    WHOLE=""
    # Inline-config fingerprint on this one normal_config readback:
    # loot eject id + total_mobs 7.0f, and no simultaneous_mobs field
    # (the carried 2.0 is the pin default and its encoder omits it;
    # header). The whole-block fallback is only logged on a miss —
    # it also carries ominous_config, whose simultaneous field must
    # not be able to satisfy (or spoil) the normal absence check.
    if { printf '%s' "$NC" | grep -q "$EXPECTED_LARGE_TRIAL_NORMAL" \
        && printf '%s' "$NC" | grep -q "total_mobs: 7.0f" \
        && ! printf '%s' "$NC" | grep -q "simultaneous_mobs:"; }; then
        LARGE_TRIAL_MATCHES=$((LARGE_TRIAL_MATCHES + 1))
        [ -n "$LARGE_TRIAL_FIRST_MATCH" ] || LARGE_TRIAL_FIRST_MATCH="$tx $ty $tz"
        OC=$(data_get "$tx" "$ty" "$tz" ominous_config)
        echo "trial_spawner at $tx $ty $tz ominous_config: $OC"
        if { printf '%s' "$OC" | grep -q "$EXPECTED_LARGE_TRIAL_OMINOUS" \
            || printf '%s' "$WHOLE" | grep -q "$EXPECTED_LARGE_TRIAL_OMINOUS"; } \
            && { printf '%s' "$OC" | grep -q "simultaneous_mobs: 3.0f" \
            || printf '%s' "$WHOLE" | grep -q "simultaneous_mobs: 3.0f"; } \
            && { printf '%s' "$OC" | grep -q "total_mobs: 10.0f" \
            || printf '%s' "$WHOLE" | grep -q "total_mobs: 10.0f"; }; then
            LARGE_TRIAL_OMINOUS_MATCHES=$((LARGE_TRIAL_OMINOUS_MATCHES + 1))
        fi
    else
        WHOLE=$(data_get "$tx" "$ty" "$tz")
        echo "trial_spawner at $tx $ty $tz whole block data (normal fingerprint missed): $WHOLE"
    fi
done <<EOF
$LARGE_TRIALS
EOF
echo "large trial readbacks fingerprinting the inline normal_config (loot $EXPECTED_LARGE_TRIAL_NORMAL + total_mobs: 7.0f + no simultaneous_mobs field, i.e. the carried 2.0 pin default): $LARGE_TRIAL_MATCHES (first: ${LARGE_TRIAL_FIRST_MATCH:-none}); ominous (loot $EXPECTED_LARGE_TRIAL_OMINOUS + simultaneous_mobs: 3.0f + total_mobs: 10.0f): $LARGE_TRIAL_OMINOUS_MATCHES"
[ "$LARGE_TRIAL_MATCHES" -ge 1 ] \
    || fail "no placed trial spawner carries the inline large normal_config (loot $EXPECTED_LARGE_TRIAL_NORMAL, total_mobs: 7.0f, simultaneous_mobs field absent = carried 2.0 pin default); the large_arena_pillars trial rule+edit processor did not run, patch 3 did not inline the large list, or it wrote a placeholder"
[ "$LARGE_TRIAL_OMINOUS_MATCHES" -ge 1 ] \
    || fail "no placed trial spawner carries the inline large ominous_config (loot $EXPECTED_LARGE_TRIAL_OMINOUS, simultaneous_mobs: 3.0f, total_mobs: 10.0f)"

LARGE_VAULT_MAIN_MATCHES=0
LARGE_VAULT_OMINOUS_MATCHES=0
LARGE_VAULT_FIRST_MATCH=""
while read -r vx vy vz; do
    [ -n "$vx" ] || continue
    ctl tp $((vx + 2)) $((vy + 1)) "$vz" >/dev/null
    ctl wait 10 >/dev/null
    CFG=$(data_get "$vx" "$vy" "$vz" config)
    LT=$(data_get "$vx" "$vy" "$vz" config.loot_table)
    echo "vault at $vx $vy $vz config: $CFG"
    echo "vault at $vx $vy $vz config.loot_table: $LT"
    COMBINED="$CFG $LT"
    if ! printf '%s' "$COMBINED" | grep -qE 'mns:vaults/large_arena/main(_ominous)?'; then
        WHOLE=$(data_get "$vx" "$vy" "$vz")
        echo "vault at $vx $vy $vz whole block data: $WHOLE"
        COMBINED="$COMBINED $WHOLE"
    fi
    # Check the ominous id first: it contains the normal id as a prefix.
    if printf '%s' "$COMBINED" | grep -q "$EXPECTED_LARGE_VAULT_OMINOUS"; then
        LARGE_VAULT_OMINOUS_MATCHES=$((LARGE_VAULT_OMINOUS_MATCHES + 1))
        [ -n "$LARGE_VAULT_FIRST_MATCH" ] || LARGE_VAULT_FIRST_MATCH="$vx $vy $vz $EXPECTED_LARGE_VAULT_OMINOUS"
    elif printf '%s' "$COMBINED" | grep -q "$EXPECTED_LARGE_VAULT_MAIN"; then
        LARGE_VAULT_MAIN_MATCHES=$((LARGE_VAULT_MAIN_MATCHES + 1))
        [ -n "$LARGE_VAULT_FIRST_MATCH" ] || LARGE_VAULT_FIRST_MATCH="$vx $vy $vz $EXPECTED_LARGE_VAULT_MAIN"
    fi
done <<EOF
$LARGE_VAULTS
EOF
echo "large vault readbacks naming loot_table $EXPECTED_LARGE_VAULT_MAIN: $LARGE_VAULT_MAIN_MATCHES; naming $EXPECTED_LARGE_VAULT_OMINOUS: $LARGE_VAULT_OMINOUS_MATCHES (first: ${LARGE_VAULT_FIRST_MATCH:-none})"
[ $((LARGE_VAULT_MAIN_MATCHES + LARGE_VAULT_OMINOUS_MATCHES)) -ge 1 ] \
    || fail "no placed vault names loot_table $EXPECTED_LARGE_VAULT_MAIN or $EXPECTED_LARGE_VAULT_OMINOUS; the large_arena_pillars vault rule+edit processor did not run"

say "J. pillar-processor readback (horizon:pillar in large_arena_pillars)"
echo "expected: trigger minecraft:orange_stained_glass at template y=0 becomes minecraft:chiseled_deepslate and grows a down column (length 128) of the pillar_state_randomizer {minecraft:deepslate (default), minecraft:cobbled_deepslate, minecraft:magma_block at y<=32} through the cells below the template (template-absent), with a floor block above the base"
echo "measured site fact (probe-pillar2-slice5.log): at the buried 768 site the sheet (world y=35, start_height absolute 35) lies under ~27 blocks of terrain (surface ~62), so every sampled sheet cell has occluding stone directly below and the processor grows nothing there; natural generation's enhanced-terrain kernel carve clears below the piece first (crates/horizon-world/src/worldgen/structure/enhanced_terrain.rs), which a live /place does not run. Leg J therefore carves one disclosed shaft below a proven sheet cell before placement (in the leg-I loop) and reads the column in that shaft"
ORANGE_AFTER=$(scan_max "$LARGE_SITE_X" 64 "$LARGE_SITE_Z" minecraft:orange_stained_glass)
echo "after mns:large_arena at the accepted site $LARGE_SITE_X $LARGE_SITE_Z: minecraft:orange_stained_glass=$ORANGE_AFTER (before at that candidate: minecraft:orange_stained_glass=$BEFORE_LARGE_ORANGE minecraft:chiseled_deepslate=$BEFORE_LARGE_CHISELED)"
[ "$ORANGE_AFTER" = 0 ] || fail "orange_stained_glass pillar triggers remain after placing mns:large_arena ($ORANGE_AFTER in the search box); the horizon:pillar processor did not replace the triggers"
SHAFT_X=724
SHAFT_Z=40
echo "pillar shaft column at $SHAFT_X $SHAFT_Z (sheet cell proven in probe-pillar2: y35 chiseled after placement, y36 deepslate_bricks above it; shaft y0..35 carved to air before placement (including the trigger cell, whose natural stone would otherwise stop first_land_y at the sheet), land at y-1):"
BASE_ID=$(ctl_block_id "$SHAFT_X" 35 "$SHAFT_Z")
ABOVE_ID=$(ctl_block_id "$SHAFT_X" 36 "$SHAFT_Z")
echo "pillar column cell $SHAFT_X 35 $SHAFT_Z $BASE_ID (base, above=$ABOVE_ID)"
PILLAR_BASE="$SHAFT_X 35 $SHAFT_Z"
PILLAR_DEPTH=0
PILLAR_FIRST=""
PILLAR_LAST=""
PILLAR_DEEPSLATE_CELLS=0
COLUMN_OK=1
for cy in $(seq 34 -1 0); do
    cid=$(ctl_block_id "$SHAFT_X" "$cy" "$SHAFT_Z")
    echo "pillar column cell $SHAFT_X $cy $SHAFT_Z $cid"
    case "$cid" in
        minecraft:deepslate|minecraft:cobbled_deepslate|minecraft:magma_block)
            PILLAR_DEPTH=$((PILLAR_DEPTH + 1))
            [ -n "$PILLAR_FIRST" ] || PILLAR_FIRST="$SHAFT_X $cy $SHAFT_Z $cid"
            PILLAR_LAST="$SHAFT_X $cy $SHAFT_Z $cid"
            [ "$cid" = "minecraft:deepslate" ] && PILLAR_DEEPSLATE_CELLS=$((PILLAR_DEEPSLATE_CELLS + 1))
            ;;
        *) COLUMN_OK=0; echo "pillar column BREAK at $SHAFT_X $cy $SHAFT_Z $cid (not in the randomizer set)" ;;
    esac
done
TERM1=$(ctl_block_id "$SHAFT_X" -1 "$SHAFT_Z")
TERM2=$(ctl_block_id "$SHAFT_X" -2 "$SHAFT_Z")
echo "pillar column terminator cells: $SHAFT_X -1 $SHAFT_Z $TERM1; $SHAFT_X -2 $SHAFT_Z $TERM2 (first land below the shaft)"
echo "pillar shaft result: base=$BASE_ID above=$ABOVE_ID depth=$PILLAR_DEPTH first_below=${PILLAR_FIRST:-none} last_below=${PILLAR_LAST:-none} deepslate_cells=$PILLAR_DEEPSLATE_CELLS column_ok=$COLUMN_OK orange_after=$ORANGE_AFTER"
[ "$BASE_ID" = "minecraft:chiseled_deepslate" ] || fail "the shaft sheet cell $SHAFT_X 35 $SHAFT_Z reads $BASE_ID, not minecraft:chiseled_deepslate; the horizon:pillar trigger replacement did not land there"
case "$ABOVE_ID" in
    minecraft:deepslate_bricks|minecraft:deepslate_tiles|minecraft:cracked_deepslate_bricks|minecraft:deepslate|minecraft:cobbled_deepslate) ;;
    *) fail "the cell above the shaft base $SHAFT_X 36 $SHAFT_Z reads $ABOVE_ID, not a template floor block; $SHAFT_X 35 $SHAFT_Z is not a pillar sheet cell" ;;
esac
[ "$COLUMN_OK" = 1 ] || fail "the pillar shaft column under $PILLAR_BASE broke before y=0 (depth $PILLAR_DEPTH); the horizon:pillar processor did not fill the carved air below the sheet"
[ "$PILLAR_DEPTH" = 35 ] || fail "the pillar shaft column depth is $PILLAR_DEPTH, expected 35 (y34..y0)"
[ "$PILLAR_DEEPSLATE_CELLS" -ge 1 ] || fail "the pillar shaft column contains no minecraft:deepslate cell (randomizer draws: $PILLAR_DEPTH cells, 0 deepslate)"

if [ ${SELFTEST} = structure ]; then
    # (inversion moved to leg M below, slice 6: the newest readback)
    say "selftest: leg J assertion passed; the SELFTEST inversion now sits on leg M"
fi

say "K. mns:warped_house placement (78 warped_planks in every selected template)"
echo "expected: before minecraft:warped_planks=0 at the accepted site; after >= 39 (half of the exact template count 78); a find-block signature position reads back minecraft:warped_planks by polled ctl block"
WARPED_ID=""
WARPED_AX= WARPED_AY= WARPED_AZ=
WARPED_SITE_X=1152 WARPED_SITE_Z=64
for site in "1152 0" "1216 0" "1088 0" "1152 64" "1280 0" "1088 -64"; do
    read -r wx0 wz0 <<< "$site"
    BEFORE_WARPED=$(scan_max "$wx0" 64 "$wz0" minecraft:warped_planks)
    echo "candidate site $wx0 $wz0: before minecraft:warped_planks=$BEFORE_WARPED"
    [ "$BEFORE_WARPED" = 0 ] || { echo "site $wx0 $wz0 already has warped_planks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:warped_house $wx0 64 $wz0" | jq -r '.chat | join("\n")')
    echo "place mns:warped_house at $wx0 $wz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:warped_house"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r WARPED_AX WARPED_AY WARPED_AZ <<< "$ANCHOR"
        WARPED_ID="$wx0 $wz0"
        WARPED_SITE_X=$wx0 WARPED_SITE_Z=$wz0
        echo "warped_house anchor: $ANCHOR"
        break
    fi
    echo "site $wx0 $wz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$WARPED_ID" ] || fail "mns:warped_house placed at no candidate site (every site refused or had warped_planks)"
ctl wait 40 >/dev/null
WARPED_AFTER=$(scan_max "$WARPED_AX" "$WARPED_AY" "$WARPED_AZ" minecraft:warped_planks)
echo "after mns:warped_house at anchor $WARPED_AX $WARPED_AY $WARPED_AZ: minecraft:warped_planks=$WARPED_AFTER (threshold 39 = half of the exact template count 78)"
[ "$WARPED_AFTER" -ge 39 ] || fail "only $WARPED_AFTER warped_planks after placing mns:warped_house (need >= 39)"
WARPED_POS=$({
    find_positions minecraft:warped_planks "$WARPED_AX" "$WARPED_AY" "$WARPED_AZ" 48
    find_positions minecraft:warped_planks "$WARPED_AX" $((WARPED_AY + 16)) "$WARPED_AZ" 48
    find_positions minecraft:warped_planks "$WARPED_AX" $((WARPED_AY + 32)) "$WARPED_AZ" 48
} | sort -u | head -1)
echo "warped_house first signature position: $WARPED_POS"
[ -n "$WARPED_POS" ] || fail "no warped_planks position found after placing mns:warped_house near anchor $WARPED_AX $WARPED_AY $WARPED_AZ"
read -r WPX WPY WPZ <<< "$WARPED_POS"
WARPED_READBACK=$(poll_block_eq "$WPX" "$WPY" "$WPZ" minecraft:warped_planks)
echo "ctl block readback at warped_house signature position $WPX $WPY $WPZ: $WARPED_READBACK (expected minecraft:warped_planks)"
[ "$WARPED_READBACK" = "minecraft:warped_planks" ] \
    || fail "the warped_house signature position $WPX $WPY $WPZ reads $WARPED_READBACK by ctl block, not minecraft:warped_planks"

say "L. mns:copper_tower placement (111 mud_bricks in its single template)"
echo "expected: before minecraft:mud_bricks=0 at the accepted site; after >= 55 (half of the exact template count 111); a find-block signature position reads back minecraft:mud_bricks by polled ctl block"
COPPER_ID=""
COPPER_AX= COPPER_AY= COPPER_AZ=
COPPER_SITE_X=1408 COPPER_SITE_Z=0
for site in "1408 0" "1472 0" "1344 0" "1408 64" "1536 0"; do
    read -r cx0 cz0 <<< "$site"
    BEFORE_COPPER=$(scan_max "$cx0" 64 "$cz0" minecraft:mud_bricks)
    echo "candidate site $cx0 $cz0: before minecraft:mud_bricks=$BEFORE_COPPER"
    [ "$BEFORE_COPPER" = 0 ] || { echo "site $cx0 $cz0 already has mud_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:copper_tower $cx0 64 $cz0" | jq -r '.chat | join("\n")')
    echo "place mns:copper_tower at $cx0 $cz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:copper_tower"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r COPPER_AX COPPER_AY COPPER_AZ <<< "$ANCHOR"
        COPPER_ID="$cx0 $cz0"
        COPPER_SITE_X=$cx0 COPPER_SITE_Z=$cz0
        echo "copper_tower anchor: $ANCHOR"
        break
    fi
    echo "site $cx0 $cz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$COPPER_ID" ] || fail "mns:copper_tower placed at no candidate site (every site refused or had mud_bricks)"
ctl wait 40 >/dev/null
COPPER_AFTER=$(scan_max "$COPPER_AX" "$COPPER_AY" "$COPPER_AZ" minecraft:mud_bricks)
echo "after mns:copper_tower at anchor $COPPER_AX $COPPER_AY $COPPER_AZ: minecraft:mud_bricks=$COPPER_AFTER (threshold 55 = half of the exact template count 111)"
[ "$COPPER_AFTER" -ge 55 ] || fail "only $COPPER_AFTER mud_bricks after placing mns:copper_tower (need >= 55)"
COPPER_POS=$({
    find_positions minecraft:mud_bricks "$COPPER_AX" "$COPPER_AY" "$COPPER_AZ" 48
    find_positions minecraft:mud_bricks "$COPPER_AX" $((COPPER_AY + 16)) "$COPPER_AZ" 48
    find_positions minecraft:mud_bricks "$COPPER_AX" $((COPPER_AY + 32)) "$COPPER_AZ" 48
} | sort -u | head -1)
echo "copper_tower first signature position: $COPPER_POS"
[ -n "$COPPER_POS" ] || fail "no mud_bricks position found after placing mns:copper_tower near anchor $COPPER_AX $COPPER_AY $COPPER_AZ"
read -r CPX CPY CPZ <<< "$COPPER_POS"
COPPER_READBACK=$(poll_block_eq "$CPX" "$CPY" "$CPZ" minecraft:mud_bricks)
echo "ctl block readback at copper_tower signature position $CPX $CPY $CPZ: $COPPER_READBACK (expected minecraft:mud_bricks)"
[ "$COPPER_READBACK" = "minecraft:mud_bricks" ] \
    || fail "the copper_tower signature position $CPX $CPY $CPZ reads $COPPER_READBACK by ctl block, not minecraft:mud_bricks"

say "M. mns:mega_fortress placement + pillars_armored readback (start template: 3163 red_nether_bricks, 853 red triggers, 4 spawners)"
echo "expected: before minecraft:red_nether_bricks=0 at the accepted site; after >= 500 within radius 48 at anchor y19/+16/+32; red_stained_glass after = 0 (pillars_armored triggers replaced); a derived-square start spawner (anchor +/-5, anchor_y-15) reads minecraft:spawner and names a mob in {minecraft:wither_skeleton, minecraft:blaze, minecraft:skeleton}; grid spawners likewise (union count >= 1)"
MEGA_ID=""
MEGA_AX= MEGA_AY= MEGA_AZ=
MEGA_SITE_X=1792 MEGA_SITE_Z=0
for site in "1792 0" "1728 0" "1856 0" "1792 64" "1792 -64" "1664 0"; do
    read -r mx0 mz0 <<< "$site"
    BEFORE_MEGA=$(scan_max "$mx0" 64 "$mz0" minecraft:red_nether_bricks)
    echo "candidate site $mx0 $mz0: before minecraft:red_nether_bricks=$BEFORE_MEGA"
    [ "$BEFORE_MEGA" = 0 ] || { echo "site $mx0 $mz0 already has red_nether_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:mega_fortress $mx0 64 $mz0" | jq -r '.chat | join("\n")')
    echo "place mns:mega_fortress at $mx0 $mz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:mega_fortress"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r MEGA_AX MEGA_AY MEGA_AZ <<< "$ANCHOR"
        MEGA_ID="$mx0 $mz0"
        MEGA_SITE_X=$mx0 MEGA_SITE_Z=$mz0
        echo "mega_fortress anchor: $ANCHOR"
        break
    fi
    echo "site $mx0 $mz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$MEGA_ID" ] || fail "mns:mega_fortress placed at no candidate site (every site refused or had red_nether_bricks)"
ctl wait 120 >/dev/null
# Anchor-aware counts: fixed_height puts the start piece at y=19; scan the
# anchor height (19) from the request anchor and +16/+32 (brief), taking
# the max parsed radius-48 count, and print every height.
MEGA_RED_BEST=0
for myy in 19 35 51; do
    ctl tp "$MEGA_AX" "$myy" "$MEGA_AZ" >/dev/null
    ctl wait 10 >/dev/null
    MC=$(count minecraft:red_nether_bricks)
    echo "mega_fortress red_nether_bricks at tp y=$myy: $MC"
    [ "$MC" -gt "$MEGA_RED_BEST" ] && MEGA_RED_BEST=$MC
done
echo "after mns:mega_fortress: minecraft:red_nether_bricks=$MEGA_RED_BEST (threshold 500; start template alone carries 3163)"
[ "$MEGA_RED_BEST" -ge 500 ] || fail "only $MEGA_RED_BEST red_nether_bricks after placing mns:mega_fortress (need >= 500)"
MEGA_RED_GLASS_AFTER=$(scan_max "$MEGA_AX" 19 "$MEGA_AZ" minecraft:red_stained_glass)
echo "after mns:mega_fortress: minecraft:red_stained_glass=$MEGA_RED_GLASS_AFTER (expected 0: the 853 start-template triggers are replaced by pillars_armored)"
[ "$MEGA_RED_GLASS_AFTER" = 0 ] \
    || fail "red_stained_glass pillar triggers remain after placing mns:mega_fortress ($MEGA_RED_GLASS_AFTER in the search box); the pillars_armored horizon:pillar processor did not replace them"
# Derived-square start spawners: template [16,30,16]/[16,30,26]/[26,30,16]/
# [26,30,26], start_height 19 => world y = anchor_y-15, offsets -5/+5 from
# the anchor centre (rotation-symmetric square).
MEGA_SPAWNER_Y=$((MEGA_AY - 15))
MEGA_DERIVED=""
MEGA_DERIVED_MOB=""
for offs in "-5 -5" "-5 5" "5 -5" "5 5"; do
    read -r ox oz <<< "$offs"
    dx=$((MEGA_AX + ox)); dz=$((MEGA_AZ + oz))
    DID=$(poll_block_eq "$dx" "$MEGA_SPAWNER_Y" "$dz" minecraft:spawner)
    echo "derived-square cell $dx $MEGA_SPAWNER_Y $dz ctl block: $DID (expected minecraft:spawner)"
    if [ "$DID" = "minecraft:spawner" ] && [ -z "$MEGA_DERIVED" ]; then
        SD=$(data_get "$dx" "$MEGA_SPAWNER_Y" "$dz" SpawnData)
        MOB=$(printf '%s' "$SD" | grep -oE 'minecraft:[a-z_]+' | head -1 || true)
        echo "derived spawner at $dx $MEGA_SPAWNER_Y $dz SpawnData: $SD -> mob=${MOB:-NONE}"
        case " minecraft:wither_skeleton minecraft:blaze minecraft:skeleton " in
            *" $MOB "*) MEGA_DERIVED="$dx $MEGA_SPAWNER_Y $dz"; MEGA_DERIVED_MOB=$MOB ;;
            *) echo "derived-square spawner mob $MOB is outside the pillars_armored union; trying the next cell" ;;
        esac
    fi
done
[ -n "$MEGA_DERIVED" ] \
    || fail "no derived-square start spawner (anchor +/-5, y=$MEGA_SPAWNER_Y) reads minecraft:spawner naming a pillars_armored union mob; the start piece did not land at its template-derived position or pillars_armored spawner_mobs did not run"
# Grid spawner union count (all pieces, +/-64 grid at y19 like legs H/I).
MEGA_SPAWNERS=$({ find_grid minecraft:spawner "$MEGA_AX" 19 "$MEGA_AZ"; } | sort -u)
echo "mega_fortress spawner positions (grid): $(echo "$MEGA_SPAWNERS" | grep -c . || true)"
echo "$MEGA_SPAWNERS"
MEGA_SPAWNER_MATCHES=0
while read -r sx sy sz; do
    [ -n "$sx" ] || continue
    ctl tp $((sx + 2)) $((sy + 1)) "$sz" >/dev/null
    ctl wait 10 >/dev/null
    SD=$(data_get "$sx" "$sy" "$sz" SpawnData)
    MOB=$(printf '%s' "$SD" | grep -oE 'minecraft:[a-z_]+' | head -1 || true)
    echo "mega spawner at $sx $sy $sz SpawnData: $SD -> mob=${MOB:-NONE}"
    case " minecraft:wither_skeleton minecraft:blaze minecraft:skeleton " in
        *" $MOB "*) MEGA_SPAWNER_MATCHES=$((MEGA_SPAWNER_MATCHES + 1)) ;;
    esac
done <<EOF
$MEGA_SPAWNERS
EOF
echo "mega spawner readbacks in the pillars_armored union: $MEGA_SPAWNER_MATCHES"
[ "$MEGA_SPAWNER_MATCHES" -ge 1 ] \
    || fail "no placed mega_fortress spawner names a pillars_armored union mob (wither_skeleton/blaze/skeleton)"

if [ ${SELFTEST} = structure ]; then
    say "selftest: the qualifying mega_fortress readbacks must fail the inverted assertion"
    fail "SELFTEST: the placed mns:mega_fortress at anchor $MEGA_AX $MEGA_AY $MEGA_AZ carries $MEGA_RED_BEST red_nether_bricks with $MEGA_RED_GLASS_AFTER red triggers left, and its derived-square spawner at $MEGA_DERIVED names $MEGA_DERIVED_MOB (grid union matches: $MEGA_SPAWNER_MATCHES), so the assertion is alive"
fi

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
WITHOUT_DRAGON=$(ctl command "place structure mns:dragon_arena $DRAGON_SITE_X 64 $DRAGON_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place dragon_arena without the package: $WITHOUT_DRAGON"
echo "$WITHOUT_DRAGON" | grep -q 'There is no structure with type "mns:dragon_arena"' \
    || fail "the control game placed dragon_arena: $WITHOUT_DRAGON"
WITHOUT_TRIAL=$(scan_max "$DRAGON_SITE_X" 64 "$DRAGON_SITE_Z" minecraft:trial_spawner)
echo "without the package at the dragon site: minecraft:trial_spawner=$WITHOUT_TRIAL"
[ "$WITHOUT_TRIAL" = 0 ] || fail "the control game placed $WITHOUT_TRIAL trial spawners"
WITHOUT_VAULT=$(scan_max "$DRAGON_SITE_X" 64 "$DRAGON_SITE_Z" minecraft:vault)
echo "without the package at the dragon site: minecraft:vault=$WITHOUT_VAULT"
[ "$WITHOUT_VAULT" = 0 ] || fail "the control game placed $WITHOUT_VAULT vaults"
WITHOUT_LARGE=$(ctl command "place structure mns:large_arena $LARGE_SITE_X 64 $LARGE_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place large_arena without the package: $WITHOUT_LARGE"
echo "$WITHOUT_LARGE" | grep -q 'There is no structure with type "mns:large_arena"' \
    || fail "the control game placed large_arena: $WITHOUT_LARGE"
WITHOUT_LARGE_TRIAL=$(scan_max "$LARGE_SITE_X" 64 "$LARGE_SITE_Z" minecraft:trial_spawner)
echo "without the package at the large site: minecraft:trial_spawner=$WITHOUT_LARGE_TRIAL"
[ "$WITHOUT_LARGE_TRIAL" = 0 ] || fail "the control game placed $WITHOUT_LARGE_TRIAL trial spawners"
WITHOUT_LARGE_VAULT=$(scan_max "$LARGE_SITE_X" 64 "$LARGE_SITE_Z" minecraft:vault)
echo "without the package at the large site: minecraft:vault=$WITHOUT_LARGE_VAULT"
WITHOUT_LARGE_CHISELED=$(scan_max "$LARGE_SITE_X" 64 "$LARGE_SITE_Z" minecraft:chiseled_deepslate)
echo "without the package at the large site: minecraft:chiseled_deepslate=$WITHOUT_LARGE_CHISELED"
[ "$WITHOUT_LARGE_CHISELED" = 0 ] || fail "the control game placed $WITHOUT_LARGE_CHISELED chiseled_deepslate blocks at the large site"
WITHOUT_LARGE_ORANGE=$(scan_max "$LARGE_SITE_X" 64 "$LARGE_SITE_Z" minecraft:orange_stained_glass)
echo "without the package at the large site: minecraft:orange_stained_glass=$WITHOUT_LARGE_ORANGE"
[ "$WITHOUT_LARGE_ORANGE" = 0 ] || fail "the control game placed $WITHOUT_LARGE_ORANGE orange_stained_glass blocks at the large site"
[ "$WITHOUT_LARGE_VAULT" = 0 ] || fail "the control game placed $WITHOUT_LARGE_VAULT vaults"
WITHOUT_WARPED=$(ctl command "place structure mns:warped_house $WARPED_SITE_X 64 $WARPED_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place warped_house without the package: $WITHOUT_WARPED"
echo "$WITHOUT_WARPED" | grep -q 'There is no structure with type "mns:warped_house"' \
    || fail "the control game placed warped_house: $WITHOUT_WARPED"
WITHOUT_WARPED_COUNT=$(scan_max "$WARPED_SITE_X" 64 "$WARPED_SITE_Z" minecraft:warped_planks)
echo "without the package at the warped_house site: minecraft:warped_planks=$WITHOUT_WARPED_COUNT"
[ "$WITHOUT_WARPED_COUNT" = 0 ] || fail "the control game placed $WITHOUT_WARPED_COUNT warped_planks"
WITHOUT_COPPER=$(ctl command "place structure mns:copper_tower $COPPER_SITE_X 64 $COPPER_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place copper_tower without the package: $WITHOUT_COPPER"
echo "$WITHOUT_COPPER" | grep -q 'There is no structure with type "mns:copper_tower"' \
    || fail "the control game placed copper_tower: $WITHOUT_COPPER"
WITHOUT_MUD=$(scan_max "$COPPER_SITE_X" 64 "$COPPER_SITE_Z" minecraft:mud_bricks)
echo "without the package at the copper_tower site: minecraft:mud_bricks=$WITHOUT_MUD"
[ "$WITHOUT_MUD" = 0 ] || fail "the control game placed $WITHOUT_MUD mud_bricks"
WITHOUT_MEGA=$(ctl command "place structure mns:mega_fortress $MEGA_SITE_X 64 $MEGA_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place mega_fortress without the package: $WITHOUT_MEGA"
echo "$WITHOUT_MEGA" | grep -q 'There is no structure with type "mns:mega_fortress"' \
    || fail "the control game placed mega_fortress: $WITHOUT_MEGA"
WITHOUT_MEGA_RED=$(scan_max "$MEGA_SITE_X" 19 "$MEGA_SITE_Z" minecraft:red_nether_bricks)
echo "without the package at the mega_fortress site: minecraft:red_nether_bricks=$WITHOUT_MEGA_RED"
[ "$WITHOUT_MEGA_RED" = 0 ] || fail "the control game placed $WITHOUT_MEGA_RED red_nether_bricks"
# Derived-square cells specifically (a natural dungeon spawner elsewhere
# in the search box would not be this structure's start spawner).
for offs in "-5 -5" "-5 5" "5 -5" "5 5"; do
    read -r ox oz <<< "$offs"
    CELL=$(ctl_block_id $((MEGA_SITE_X + ox)) 49 $((MEGA_SITE_Z + oz)))
    echo "without the package at derived mega cell $((MEGA_SITE_X + ox)) 49 $((MEGA_SITE_Z + oz)): $CELL"
    [ "$CELL" != "minecraft:spawner" ] || fail "the control game placed a spawner at the derived mega cell $((MEGA_SITE_X + ox)) 49 $((MEGA_SITE_Z + oz))"
done
rm -rf "$SCRATCH2" || true

echo "PASS: /place structure placed mns:shrine (>=5 gold_block from its 10), mns:sword (>=20 gilded_blackstone from its 79) and mns:small_arena (>=8 deepslate_brick_stairs from its middle piece) at their replied anchors; a placed small_arena spawner names SpawnData mob $SPAWNER_FIRST_MATCH (in the carried union: $EXPECTED_MOBS); the mns:medium_house houses chest at $HOUSES_CHEST rolled non-empty contents inside the carried mns:chests/houses union: $CONTAINER_ITEMS; the placed mns:dragon_arena trial spawner at $TRIAL_FIRST_MATCH carries the inline dragon normal_config (loot $EXPECTED_TRIAL_NORMAL, simultaneous_mobs: 3.0f; ominous matches: $TRIAL_OMINOUS_MATCHES) and its vaults name loot_table $EXPECTED_VAULT_MAIN x$VAULT_MAIN_MATCHES / $EXPECTED_VAULT_OMINOUS x$VAULT_OMINOUS_MATCHES (first: $VAULT_FIRST_MATCH); the placed mns:large_arena trial spawner at $LARGE_TRIAL_FIRST_MATCH carries the inline large normal_config (loot $EXPECTED_LARGE_TRIAL_NORMAL, total_mobs: 7.0f, simultaneous_mobs field absent = carried 2.0 pin default; ominous matches: $LARGE_TRIAL_OMINOUS_MATCHES) and its vaults name loot_table $EXPECTED_LARGE_VAULT_MAIN x$LARGE_VAULT_MAIN_MATCHES / $EXPECTED_LARGE_VAULT_OMINOUS x$LARGE_VAULT_OMINOUS_MATCHES (first: $LARGE_VAULT_FIRST_MATCH); /mns status names 52 structures and the blocked equip_armor_stand processor; the same Nightly without the package answers 'There is no structure with type \"mns:shrine\"' (and small_arena/medium_house/dragon_arena/large_arena) and places nothing; a placed chiseled_deepslate pillar base at $PILLAR_BASE (above-cell a floor block, orange triggers after placement: $ORANGE_AFTER) grows a depth-$PILLAR_DEPTH randomizer column below the template ($PILLAR_DEEPSLATE_CELLS minecraft:deepslate cells, first below $PILLAR_FIRST, last below $PILLAR_LAST) where the template holds no block; the placed mns:warped_house at $WARPED_SITE_X $WARPED_SITE_Z carries $WARPED_AFTER warped_planks (signature readback $WARPED_READBACK at $WARPED_POS), the placed mns:copper_tower at $COPPER_SITE_X $COPPER_SITE_Z carries $COPPER_AFTER mud_bricks (signature readback $COPPER_READBACK at $COPPER_POS), and the placed mns:mega_fortress at $MEGA_SITE_X $MEGA_SITE_Z carries $MEGA_RED_BEST red_nether_bricks with $MEGA_RED_GLASS_AFTER red triggers left and its derived-square spawner at $MEGA_DERIVED naming $MEGA_DERIVED_MOB (grid union matches: $MEGA_SPAWNER_MATCHES); the same Nightly without the package also refuses mns:warped_house/mns:copper_tower/mns:mega_fortress and places nothing there"
