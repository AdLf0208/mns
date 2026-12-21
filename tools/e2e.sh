#!/usr/bin/env bash
# Fail-capable in-game leg for slice 1 + slice 2 (spawner/loot readback):
# carried structures placed in a real level by the game's own jigsaw
# assembler, from the data this package carries.
#
#   ports/tools/gh-slice.sh prepare (hosted) mns
#   eval "$(ports/tools/hosted workflow env (gh-slice.sh) mns)"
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
# Slice-7 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 7
# expectations"):
#  N. mns:giant_skull placement: its single 26.3-selected template
#     (1_21_9/giant_skull, 35x32x47, start pool processors
#     mns:wither_skeleton_spawners) holds EXACTLY 70
#     minecraft:nether_wart_block, first at template [6,0,15]. Structure
#     size 1, start_height absolute 0 (pin decode: depth 1 in 0..=20,
#     default max_distance 80/4064 in 1..=128 / 1..=4064, single-element
#     start pool weight 1 — no patch-4-style decode bound applies).
#     Before = 0 at the accepted site; after >= 35 (half of 70), scans at
#     anchor/+16/+32 (max parsed radius-48 count), polled `ctl block`
#     signature readback (with a +/-64 grid fallback via find_grid).
#  O. mns:nether_wart_farm placement: its single template
#     (1_21_0/nether_wart_farm, 18x20x15, processors minecraft:empty)
#     holds EXACTLY 63 minecraft:nether_wart (first [0,1,6]; also 64
#     soul_sand). Size 1, start_height absolute 0, same in-range decode
#     as N. Before = 0; after >= 31, same anchor-aware scans/readback.
#  P. mns:train placement: its single 26.3-selected template
#     (1_21_9/train, 37x13x18, processors minecraft:empty) holds EXACTLY
#     102 minecraft:gilded_blackstone, first at template [10,0,17].
#     Size 1, start_height absolute 0, same in-range decode as N.
#     Before = 0 (candidates with natural gilded_blackstone in the box
#     are skipped — probe-sweep2-slice7.log measured before=3 at 2752,0
#     in a world where two structures had just been placed, while
#     probe-train2-slice7.log measured before=0 at the same site in a
#     fresh world; the candidate loop therefore tries many sites);
#     after >= 51, same anchor-aware scans/readback.
#
# Slice-8 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 8
# expectations"):
#  Q. mns:grave_yard placement: its single template (1_21_0/grave_yard,
#     18x8x10, start-pool processors mns:wither_skeleton_spawners) holds
#     EXACTLY 91 minecraft:soul_soil, first at template [0,0,2]. Size 1,
#     start_height absolute 0, land search highest_land (pin decode:
#     depth 1 in 0..=20, default max_distance 80/4064 in 1..=128 /
#     1..=4064, single-element start pool weight 1 — no patch-4-style
#     decode bound applies). Before = 0 at the accepted site (probe:
#     3456,64 accepted after 3392,0/3456,0/3520,0/3392,64 refused, after
#     = 91 exact, first signature position 3453 63 64); after >= 45 (the
#     brief threshold, half of 91 rounded down), scans at
#     anchor/+16/+32, polled ctl block signature readback with a +/-64
#     grid fallback.
#  R. mns:medium_crimson_fungus placement: its single 26.3-selected
#     template (1_21_0/nature/medium_crimson_fungus_1, 11x20x11,
#     processors minecraft:empty) holds EXACTLY 166
#     minecraft:nether_wart_block, first at template [1,11,2]. Size 1,
#     start_height absolute 0, land search lowest_land, same in-range
#     decode as Q. Before = 0; after >= 83 (half of 166), same
#     anchor-aware scans/readback (probe: 3712,0 accepted first try,
#     after = 166 exact, first signature position 3707 75 1).
#  S. mns:sandy_skull placement: its single template (1_21_0/sandy_skull,
#     14x13x19, processors minecraft:empty) holds EXACTLY 290
#     minecraft:sandstone, first at template [7,1,15]. Size 1,
#     start_height absolute 0, land search highest_land, same in-range
#     decode as Q. Sandstone is natural in deserts, so candidates are
#     only attempted when the measured before count is 0 (probe grid:
#     before>0 at the desert candidates 4032,64=1292, 4096,64=2759,
#     4352,0=467 etc. — all skipped). Before = 0 at the accepted site;
#     after >= 145 (half of 290), same scans/readback. Measured probe
#     refusals are terrain, not carry defects: at the before=0
#     candidates 3968,0/4032,0/4160,0 the chunk-centre column top is
#     minecraft:water@62, and at 3904,0/4288,0 it is minecraft:ice@62
#     (the liquid-top start check reads the chunk corner +7,+7 column),
#     while at 4096,0/4224,0 it is a minecraft:snow layer over packed
#     ice — all refused /place. At 4544,0 (chunk-centre top
#     minecraft:snow@63 over land, before=0 measured) it placed with
#     after = 290 exact, first signature position 4538 73 1
#     (probe-sweep3-slice8.log, probe-sandy-slice8.log).
#
# Slice-9 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 9
# expectations"):
#  T. mns:medium_crimson_fungus_2 placement: its single 26.3-selected
#     template (1_21_0/nature/medium_crimson_fungus_2, 12x17x10,
#     processors minecraft:empty) holds EXACTLY 120
#     minecraft:nether_wart_block, first at template [2,8,5]. Size 1,
#     start_height absolute 0, land search lowest_land (pin decode:
#     depth 1 in 0..=20, default max_distance 80/4064 in 1..=128 /
#     1..=4064, single-element start pool weight 1 — no patch-4-style
#     decode bound applies). Before = 0 at the accepted site (fresh
#     sites east of x=4608); after >= 60 (half of 120), scans at
#     anchor/+16/+32, polled ctl block signature readback with a +/-64
#     grid fallback.
#  U. mns:medium_warped_fungus placement: its single template
#     (1_21_0/nature/medium_warped_fungus_1, 9x22x9, processors
#     minecraft:empty) holds EXACTLY 179 minecraft:warped_wart_block,
#     first at template [0,11,3]. Size 1, start_height absolute 0,
#     land search lowest_land, same in-range decode as T. Before = 0;
#     after >= 89 (floor of half of 179), same anchor-aware scans/readback.
#  V. mns:crimson_forge placement: its single 26.3-selected template
#     (1_21_5/crimson_forge, 19x12x16, processors minecraft:empty) holds
#     EXACTLY 188 minecraft:polished_granite, first at template [0,0,1].
#     Size 1, start_height absolute 0, land search highest_land, same
#     in-range decode as T. Before = 0 at the accepted site; after >= 94
#     (half of 188), same scans/readback.
#
# Slice-10 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 10
# expectations"):
#  W. mns:medium_warped_fungus_2 placement: its single 26.3-selected
#     template (1_21_0/nature/medium_warped_fungus_2, 13x14x8, processors
#     minecraft:empty) holds EXACTLY 116 minecraft:warped_wart_block,
#     first at template [0,6,2] (also 21 warped_hyphae). Size 1,
#     start_height absolute 0, land search lowest_land (pin decode:
#     depth 1 in 0..=20, default max_distance 80/4064 in 1..=128 /
#     1..=4064, single-element start pool weight 1 — no patch-4-style
#     decode bound applies). Before = 0 at the accepted site (fresh low
#     site east of x=5888; probe-sweep5-slice10.log: centre-top
#     minecraft:snow@64 at 7360,0, after = 116 exact, first signature
#     position 7359 73 2); after >= 58 (half of 116), scans at
#     anchor/+16/+32, polled ctl block signature readback with a +/-64
#     grid fallback. The centre-column top (and the chunk +7,+7
#     start-check column top) is measured before placing at every
#     candidate (slice-9 high-site lesson).
#  X. mns:warped_pool placement: its start template (1_21_0/warped_pool,
#     15x12x15, processors minecraft:empty) holds EXACTLY 42
#     minecraft:warped_wart_block (the sweep pointer's "42"), first at
#     [4,3,11], and 39 minecraft:warped_nylium. Its jigsaw block [5,0,0]
#     (mns:warped_pool_top, down_west) couples to the side pool
#     (1_21_0/warped_pool_lower, 15x7x15: 26 more warped_wart_block, 38
#     warped_nylium, 1 chest), so both pieces together carry 68
#     warped_wart_block / 77 warped_nylium (probe measured exactly
#     those combined counts at 7616,64: centre-top snow@66, after
#     warped_wart_block=68, warped_nylium=77, chest=1). Size 1,
#     start_height absolute 0, land search highest_land, same in-range
#     decode as W. Before = 0; after >= 21 on warped_wart_block (half
#     of the start template's 42) AND >= 60 on warped_nylium (above the
#     start piece's 39 alone, so the lower side piece must have
#     attached), same anchor-aware scans/readback.
#  Y. mns:soul_fire placement: its single template (1_21_0/soul_fire,
#     10x15x9, processors minecraft:empty) holds EXACTLY 92
#     minecraft:deepslate_brick_slab, first at template [1,10,4].
#     Size 1, start_height absolute 0, land search highest_land, same
#     in-range decode as W. Before = 0 (probe: grass_block@70 centre
#     top at 8384,-128, after = 92 exact, first signature position
#     8381 81 -128); after >= 46 (half of 92), same scans/readback.
#
# Slice-11 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 11
# expectations"):
#  Z. mns:medium_warped_well placement: its single 26.3-selected template
#     (1_21_0/wells/medium_warped_well, 9x10x9, processors
#     minecraft:empty) holds EXACTLY 36 minecraft:warped_slab, first at
#     [1,2,4] (also 12 polished_blackstone_brick_slab). Size 1,
#     start_height absolute 0, land search highest_land (pin decode:
#     depth 1 in 0..=20, default max_distance 80/4064 in 1..=128 /
#     1..=4064, single-element start pool weight 1 — no patch-4-style
#     decode bound applies). Its jigsaw block couples to the lower side
#     piece (9x8x9: 95 nether_bricks, 48 lava, 1 barrel, 0 warped_slab),
#     so the leg also asserts minecraft:barrel >= 1 (the lower piece
#     must have attached). Before = 0 at the accepted site (fresh east of
#     x=8448; probe-sweep6-slice11.log: site 9728,0 centre-top
#     grass_block@71, after = 36 exact, barrel = 1, lava = 48, first
#     position 9725 73 0); after >= 18 (half of 36), scans at
#     anchor/+16/+32, polled ctl block signature readback with a +/-64
#     grid fallback. Centre-top checked before placing; probe refusals
#     at 8960,0/9472,64 were the chunk +7,+7 column at water@62 (the
#     liquid-top start check), terrain not carry.
#  AA. mns:medium_crimson_well placement: its single template
#     (1_21_0/wells/medium_crimson_well, 9x10x9, processors
#     minecraft:empty) holds EXACTLY 36 minecraft:crimson_slab, first at
#     [1,2,4] (also 12 polished_blackstone_brick_slab). Same decode as Z.
#     Lower side piece likewise (96 nether_bricks, 48 lava, 1 barrel).
#     Before = 0; after >= 18, same scans/readback (probe: site 9216,0
#     centre-top grass_block@63, after = 36 exact, barrel = 1, first
#     position 9213 69 -1); refusal at 8832,0 was chunk+7 water@62.
#  AB. mns:smoking_shrine placement: its single 26.3-selected template
#     (1_21_9/smoking_shrine, 13x9x13, processors minecraft:empty) holds
#     EXACTLY 55 minecraft:polished_blackstone_brick_slab, first at
#     [2,2,5] (also 52 polished_blackstone, 9 soul_campfire). Same
#     decode as Z. Before = 0; after >= 27 (floor of half of 55), same
#     scans/readback (probe: site 9984,0 centre-top oak_leaves@71,
#     after = 55 exact, soul_campfire = 9, first position 9980 70 0).
#
# Slice-12 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 12
# expectations"):
#  AC. mns:crimson_lava_well placement: its single template
#     (1_21_0/wells/crimson_lava_well, 7x11x7, processors minecraft:empty)
#     holds EXACTLY 32 minecraft:polished_granite_slab, first [0,1,2]
#     (also 24 polished_granite, 28 granite_wall, 9 lava). Size 1,
#     start_height absolute 0, land search highest_land (pin decode:
#     depth 1 in 0..=20, default max_distance 80/4064 in 1..=128 /
#     1..=4064, single-element start pool weight 1 — no patch-4-style
#     decode bound applies; no jigsaw blocks). Before = 0 at the accepted
#     site (fresh east of x=10368; probe-sweep7-slice12.log: site
#     10752,-64 centre-top minecraft:short_grass@72, chunk+7-top
#     minecraft:vine@75, after = 32 exact, polished_granite=24,
#     granite_wall=28, lava=9, first position 10750 75 -64); after >= 16,
#     scans at anchor/+16/+32, polled ctl block signature readback with a
#     +/-64 grid fallback. Centre-top AND chunk+7,+7 tops are checked
#     (both low/non-liquid) before placing at every candidate.
#  AD. mns:warped_dome placement: its single template
#     (1_21_0/warped_dome, 22x15x26, processors minecraft:empty) holds
#     EXACTLY 192 minecraft:warped_slab, first [4,7,9] (also 141
#     cobbled_deepslate_slab, 60 warped_fence). Same decode as AC.
#     Before = 0; after >= 96, same scans/readback (probe: site
#     11264,-64 centre-top minecraft:sand@63, chunk+7-top
#     minecraft:sand@64, after = 192 exact, first position 11261 74 -64).
#  AE. mns:large_blackstone_walls placement: its single template
#     (1_21_0/ruins/large_blackstone_wall, 20x10x5, processors
#     minecraft:empty) holds EXACTLY 61
#     minecraft:cracked_polished_blackstone_bricks, first [1,1,0] (also 24
#     polished_blackstone_bricks, 9 polished_blackstone, 8 blackstone).
#     Same decode as AC. Before = 0; after >= 30 (floor of half of 61),
#     same scans/readback (probe: site 10496,128 centre-top
#     minecraft:dark_oak_leaves@71, chunk+7-top
#     minecraft:dark_oak_leaves@75, after = 61 exact, first position
#     10487 67 129).
#
# Slice-13 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 13
# expectations"):
#  AF. mns:circle_nether_brick placement: its single 26.3-selected template
#     (1_21_5/ruins/circle_nether_brick, 17x10x17, processors
#     mns:circle_nether_brick_spawners) holds EXACTLY 39
#     minecraft:cracked_nether_bricks, first [0,1,7] (also 24
#     nether_bricks, 2 spawners). Size 1, start_height absolute 0, land
#     search highest_land (pin decode: depth 1 in 0..=20, default
#     max_distance 80/4064 in 1..=128 / 1..=4064, single-element start
#     pool weight 1 — no patch-4-style decode bound applies). Before = 0
#     at the accepted site (fresh east of x=13568; probe-sweep8-slice13.log:
#     site 13824,64 centre-top minecraft:sand@67, chunk+7-top
#     minecraft:sand@67, after = 39 exact, first position 13816 70 63;
#     13696,0 skipped, both tops minecraft:water@62); after >= 19 (floor
#     of half of 39), scans at anchor/+16/+32, polled ctl block signature
#     readback with a +/-64 grid fallback. Centre-top AND chunk+7,+7 tops
#     are checked (both low/non-liquid) before placing at every candidate.
#  AG. mns:large_nether_brick placement: its single template
#     (1_21_0/ruins/large_nether_brick, 22x9x10, processors
#     minecraft:empty) holds EXACTLY 33 minecraft:cracked_nether_bricks,
#     first [0,1,3] (also 29 nether_bricks, 8 red_nether_bricks). Same
#     decode as AF. Before = 0; after >= 16 (floor of half of 33), same
#     scans/readback (probe: site 13696,-128 centre-top
#     minecraft:sand@63, chunk+7-top minecraft:sand@62, after = 33 exact,
#     nether_bricks=29, first position 13694 64 -130).
#  AH. mns:lava_pool placement: its single template (1_21_0/lava_pool,
#     23x5x22, processors minecraft:empty, land search lowest_land) holds
#     EXACTLY 80 minecraft:nether_bricks, first [4,1,9] (also 55
#     soul_sand, 43 soul_soil). Same decode as AF. Its jigsaw block
#     [2,0,0] (mns:lava_pool_top) couples to the lower side piece
#     (1_21_0/lava_pool_lower, 23x3x22: 18 lava, 4 ancient_debris,
#     1 gold_block, 0 nether_bricks), so the nether_bricks count is the
#     start template's alone. Before = 0; after >= 40 (half of 80), same
#     scans/readback (probe: site 14208,-128 centre-top
#     minecraft:grass_block@65, chunk+7-top minecraft:grass_block@69,
#     after = 80 exact, soul_sand=56 with the lower piece, first position
#     14202 68 -128; 13696,128 and 13952,0 skipped before placing,
#     chunk+7-top minecraft:water@62).
#
# Slice-14 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 14
# expectations"):
#  AI. mns:circle_blackstone placement: its single 26.3-selected template
#     (1_21_0/ruins/circle_blackstone, 15x6x18, processors
#     mns:wither_skeleton_spawners) holds EXACTLY 22
#     minecraft:polished_blackstone_bricks, first [0,0,5] (also 17
#     cracked_polished_blackstone_bricks, 1 spawner). Size 1, no jigsaw
#     blocks. Before = 0 at the accepted site (fresh east of x=16768;
#     probe-sweep9-slice14.log: site 17152,-64 centre-top
#     minecraft:grass_block@62, chunk+7-top minecraft:spruce_leaves@68,
#     after = 22 exact, first position 17148 63 -64; 16896,0 skipped, both
#     tops minecraft:water@62, and 17024,64 skipped, centre-top
#     minecraft:spruce_leaves@104); after >= 11, scans at anchor/+16/+32,
#     polled ctl block signature readback with a +/-64 grid fallback.
#     Centre-top AND chunk+7,+7 tops are checked (both low/non-liquid)
#     before placing at every candidate.
#  AJ. mns:small_nether_brick placement: its single template
#     (1_21_0/ruins/small_nether_brick, 10x8x11, processors
#     minecraft:empty) holds EXACTLY 17 minecraft:cracked_nether_bricks,
#     first [1,1,2] (also 14 nether_bricks). Same decode as AI, no jigsaw
#     blocks. Before = 0; after >= 8 (floor of half of 17), same
#     scans/readback (probe: site 17152,-64 centre-top
#     minecraft:grass_block@62, chunk+7-top minecraft:grass_block@62,
#     after = 17 exact, first position 17148 65 -60; 16896,-128 skipped,
#     both tops minecraft:water@62, and 17024,128 skipped, both tops
#     none). The accepted site coincides with AI's: AI's template holds
#     no cracked_nether_bricks, so the before=0 measurement at that site
#     still holds after AI placed there, exactly as in the probe order.
#  AK. mns:ruined_portal placement: its single template
#     (1_21_0/ruins/ruined_portal, 13x13x18, processors
#     minecraft:empty) holds EXACTLY 19 minecraft:deepslate_tile_slab,
#     first [7,0,11] (also 38 lava, 16 soul_sand, 4 obsidian). Same
#     decode as AI, no jigsaw blocks. Before = 0; after >= 9 (floor of
#     half of 19), same scans/readback (probe: site 16896,128 centre-top
#     minecraft:spruce_leaves@73, chunk+7-top minecraft:grass_block@69,
#     after = 19 exact, first position 16891 70 128).
#
#
# Slice-15 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 15
# expectations"):
#  AL. mns:bridge_1 placement: its single 26.3-selected template
#     (1_21_0/bridges/bridge_1, 5x5x9, processors minecraft:empty) holds
#     EXACTLY 24 minecraft:polished_blackstone_bricks, first [1,1,0]
#     (also 18 basalt, 3 soul_lantern). Size 1, no jigsaw blocks, land
#     search lowest_land, piece_limited min_y 30 / max_y 32. Before = 0;
#     after >= 12 (half of 24), scans/readback as AI (probe:
#     site 18432,128 centre-top minecraft:spruce_leaves@73, chunk+7-top
#     minecraft:spruce_leaves@69, after = 24 exact, first position
#     18431 31 125; water skips before it).
#  AM. mns:leafy_rubble placement: its single template
#     (1_21_0/ruins/leafy_rubble, 8x6x9, processors minecraft:empty,
#     land search highest_land) holds EXACTLY 18
#     minecraft:deepslate_tiles, first [3,1,2] (also 15 mangrove_roots).
#     Same decode as AL (liquid-top start checks). Before = 0; after
#     >= 9 (half of 18), same scans/readback (probe: site 18304,64
#     centre-top minecraft:fern@63, chunk+7-top
#     minecraft:spruce_leaves@74, after = 18 exact, first position
#     18301 65 61).
#  AN. mns:medium_blackstone placement: its single template
#     (1_21_0/ruins/medium_blackstone, 10x6x8, processors
#     minecraft:empty, land search highest_land) holds EXACTLY 18
#     minecraft:polished_blackstone_bricks, first [0,1,7] (also 12
#     cracked_polished_blackstone_bricks, 10 polished_blackstone_brick_slab).
#     Same decode as AL. Before = 0; after >= 9 (half of 18), same
#     scans/readback (probe: site 18688,-64 centre-top
#     minecraft:fern@67, chunk+7-top minecraft:podzol@63, after = 18 exact,
#     first position 18684 67 -61; the low 18432,64 candidate refused in
#     probe order, a terrain/start-check fact, not a carry defect).
#
# Slice-16 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 16
# expectations"):
#  AO. mns:bridge_2 placement: its single 26.3-selected template
#     (1_21_0/bridges/bridge_2, 17x4x5, processors minecraft:empty) holds
#     EXACTLY 31 minecraft:polished_blackstone_bricks, first [0,1,1]
#     (also 30 basalt, 24 crimson_fence_gate). Size 1, no jigsaw blocks,
#     land search lowest_land, piece_limited/start_checks min_y 30 /
#     max_y 32. Before = 0; after >= 15 (floor of half of 31),
#     scans/readback as AL (probe: site 19200,0 centre-top
#     minecraft:grass_block@62, chunk+7-top minecraft:oak_leaves@67,
#     before = 0, after = 31 exact, basalt = 30, crimson_fence_gate = 24,
#     first position 19199 31 -2).
#  AP. mns:bridge_3 placement: its single template
#     (1_21_0/bridges/bridge_3, 5x5x9, processors minecraft:empty, land
#     search lowest_land, piece_limited/start_checks min_y 30 / max_y 32)
#     holds EXACTLY 22 minecraft:polished_blackstone_bricks, first
#     [1,1,1] (also 18 basalt, 12 crimson_fence_gate, 3 soul_lantern).
#     Same decode as AO. Before = 0; after >= 11 (half of 22), same
#     scans/readback (probe: site 20224,64 centre-top
#     minecraft:short_grass@77, chunk+7-top minecraft:grass_block@76,
#     before = 0, after = 22 exact, soul_lantern = 3, first position
#     20223 31 61; earlier candidates skipped on water/none/high tops).
#  AQ. mns:large_blackstone_pillars placement: its single template
#     (1_21_0/ruins/large_blackstone_pillars, 13x11x13, processors
#     minecraft:empty, land search highest_land, no_liquid,
#     start_checks liquid=top) holds EXACTLY 30
#     minecraft:cracked_polished_blackstone_bricks, first [1,1,1] (also
#     27 polished_blackstone_bricks, 10 polished_blackstone_brick_slab).
#     Same size-1 decode. Before = 0; after >= 15 (half of 30), same
#     scans/readback (probe: site 19200,-64 centre-top
#     minecraft:grass_block@65, chunk+7-top minecraft:oak_leaves@66,
#     before = 0, after = 30 exact, polished_blackstone_bricks = 27,
#     polished_blackstone_brick_slab = 10, first position 19200 66 -63).
# Slice-17 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 17
# expectations"):
#  AR. mns:bridge_4 placement: its single 26.3-selected template
#     (1_21_0/bridges/bridge_4, 5x5x13, processors minecraft:empty) holds
#     EXACTLY 23 minecraft:polished_blackstone_bricks, first [1,1,2]
#     (also 24 basalt, 18 crimson_fence_gate, 4 soul_lantern). Size 1, no
#     jigsaw blocks, land search lowest_land, piece_limited/start_checks
#     min_y 30 / max_y 32. Before = 0; after >= 11 (floor of half of 23),
#     scans/readback as AO (probe-sweep12-slice17.log: site 23104,128
#     centre-top minecraft:short_grass@66, chunk+7-top
#     minecraft:grass_block@65, before = 0, after = 23 exact, basalt = 24,
#     crimson_fence_gate = 18, soul_lantern = 4, first position
#     23103 31 124; earlier candidates skipped on water@62 tops, a
#     grass_block@99/oak_leaves@102 high pair and none/none tops).
#  AS. mns:bridge_5 placement: its single template
#     (1_21_0/bridges/bridge_5, 9x5x13, processors minecraft:empty, land
#     search lowest_land, piece_limited/start_checks min_y 30 / max_y 32)
#     holds EXACTLY 35 minecraft:polished_blackstone_bricks, first
#     [0,1,1] (also 30 basalt, 24 crimson_fence_gate, 3 soul_lantern).
#     Same decode as AR. Before = 0; after >= 17 (floor of half of 35),
#     same scans/readback (probe: site 22976,0 centre-top
#     minecraft:grass_block@75, chunk+7-top minecraft:grass_block@65,
#     before = 0, after = 35 exact, basalt = 30, first position
#     22973 31 -1; earlier candidates skipped on water@62 tops, a
#     grass_block@105/109 high pair and none/none tops).
#  AT. mns:bridge_6 placement: its single template
#     (1_21_0/bridges/bridge_6, 5x5x5, processors minecraft:empty, land
#     search lowest_land, piece_limited/start_checks min_y 30 / max_y 32)
#     holds EXACTLY 11 minecraft:polished_blackstone_bricks, first
#     [1,1,0] (also 11 basalt, 6 crimson_fence_gate, 2 soul_lantern).
#     Same decode as AR. Before = 0; after >= 5 (floor of half of 11),
#     same scans/readback (probe: site 22592,64 centre-top
#     minecraft:birch_leaves@75, chunk+7-top minecraft:birch_leaves@68,
#     before = 0, after = 11 exact, basalt = 11, first position
#     22591 31 62; earlier candidates skipped on water@62 tops).
#
# Slice-18 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 18
# expectations"; packaged templates 26216/9896/34751 B, byte-identical to
# the port files, derivation-slice18.txt):
#  AU. mns:large_house_1 placement: its single 26.3-selected template
#     (1_21_9/houses/large_house_1, 47x45x21, processors
#     mns:large_house_spawners) holds EXACTLY 1336
#     minecraft:polished_blackstone_bricks, first [4,0,12] (also 629
#     nether_bricks, 411 warped_planks, 368 blackstone). Size 1, no jigsaw
#     blocks, land search highest_land, horizon:start_checks liquid=top.
#     Before = 0 at the accepted site (fresh east of x=24128; probe-sweep13-
#     slice18.log: site 24192,0 centre-top minecraft:grass_block@72,
#     chunk+7-top minecraft:grass_block@71, before = 0, after = 1336 exact
#     by scan_max3 at anchor and at the site — the reachable-count
#     confirmation for this large piece: no clipping, the full template
#     count is within the anchor scans, first position 24188 82 0); after
#     >= 668 (half of 1336), scans/readback as AR.
#  AV. mns:medium_house_2 placement: its single 26.3-selected template
#     (1_21_5/houses/medium_house_2, 19x14x11, processors
#     mns:piglin_spawners) holds EXACTLY 113
#     minecraft:polished_blackstone_bricks, first [4,1,4] (also 89
#     blackstone, 85 crimson_planks). Same decode as AU except land search
#     lowest_land. Before = 0 (probe: site 27264,-128 centre-top
#     minecraft:oak_leaves@73, chunk+7-top minecraft:grass_block@70, after
#     = 113 exact, first position 27262 80 -130; earlier candidates skipped
#     on water@62 tops, a grass_block@103/birch_leaves@112 high pair, none
#     tops, a chunk+7 oak_leaves@82 top and a chunk+7 water@62 top); after
#     >= 56 (floor of half of 113), same scans/readback. AU and AV share
#     the polished_blackstone_bricks signature, so their sites are kept
#     far apart (24192,0 vs 27264,-128).
#  AW. mns:nether_tower placement: its single 26.3-selected template
#     (1_21_4/nether_tower, 23x46x23, processors minecraft:empty) holds
#     EXACTLY 1030 minecraft:polished_blackstone, first [1,3,1] (also 1016
#     deepslate_bricks, 625 cobbled_deepslate, 453 red_nether_bricks).
#     Same decode as AU. Before = 0 (probe: site 27136,64 centre-top
#     minecraft:short_grass@71, chunk+7-top minecraft:grass_block@73,
#     after = 1030 exact, first position 27130 74 63; earlier candidates
#     skipped on water@62 tops, stone@85 tops and none tops); after >= 515
#     (half of 1030), same scans/readback.
# SELFTEST=structure inverts AW (the newest placement:
# nether_tower must fail the inverted assertion), which must
# fail: that proves the assertion is alive. (Slice 2 inverted F, slice 3
# inverted H, slice 4 inverted I, slice 5 inverted J, slice 6 inverted
# M, slice 7 inverted P, slice 8 inverted S, slice 9 inverted V, slice
# 10 inverted Y, slice 11 inverted AB, slice 12 inverted AE, slice 13
# inverted AH, slice 14 inverted AK, slice 15 inverted AN, slice 16
# inverted AQ, slice 17 inverted AT the same way; the inversion now sits
# on the newest readback.)
# Slice-19 assertions (expected values derived from the carried templates
# BEFORE playing, measured with tools/nbt.py; see notes.md "Slice 19
# expectations"; derivation-slice19.txt). All seven are single-template
# size-1 ruins (no jigsaw blocks, processors minecraft:empty,
# horizon:start_checks liquid=top, piece_limited highest_land/no_liquid,
# start_height absolute 0). Signature counts are only 1-4 cells, so each
# threshold (>=2 where the count is >=3, else >=1) is paired with TWO
# distinct polled ctl block readbacks per id (signature cell + a second
# distinct template block) so a single-cell coincidence cannot pass.
#  AX. mns:very_small_blackstone (1_21_0/ruins/very_small_blackstone_1,
#     3x5x2): EXACTLY 3 minecraft:polished_blackstone_bricks, first [1,1,0]
#     -> >=2; second minecraft:polished_blackstone_brick_slab x2.
#  AY. mns:very_small_blackstone_2 (_2, 2x5x4): EXACTLY 4
#     minecraft:polished_blackstone_brick_slab, first [0,1,3] -> >=2; second
#     minecraft:cracked_polished_blackstone_bricks x3.
#  AZ. mns:very_small_blackstone_3 (_3, 2x5x3): EXACTLY 3
#     minecraft:cracked_polished_blackstone_bricks, first [0,1,1] -> >=2;
#     second minecraft:polished_blackstone_bricks x2.
#  BA. mns:very_small_blackstone_4 (_4, 2x4x1): 1 each of cracked/polished
#     bricks, wall, stairs; signature cracked x1 first [1,1,0] -> >=1;
#     second minecraft:polished_blackstone_bricks x1.
#  BB. mns:very_small_nether_brick: patch 5 (slice 19) rewires its
#     start_pool from the jar's mns:very_small_blackstone_start_pool to
#     mns:very_small_nether_brick_start_pool -> very_small_nether_brick_1
#     (3x4x3): the jar ships that pool/template referenced by no structure
#     (upstream copy-paste defect, not reuse; derivation-slice19.txt).
#     EXACTLY 3 minecraft:cracked_nether_bricks, first [1,1,0] -> >=2;
#     second minecraft:nether_brick_slab x2.
#  BC. mns:very_small_nether_brick_2 (_2, 2x4x2): EXACTLY 2
#     minecraft:nether_bricks, first [1,1,1] -> >=1; second
#     minecraft:nether_brick_slab x1.
#  BD. mns:very_small_nether_brick_3 (_3, 2x4x2): EXACTLY 3
#     minecraft:cracked_nether_bricks, first [1,1,0] -> >=2; second
#     minecraft:nether_brick_wall x1.
# SELFTEST=structure inverts BD (the newest placement); after this family
# every carried structure is placed in game (52 of 52) and the sweep ends.
#
# Slice-21 assertions (expected values derived from the carried data BEFORE
# playing; see notes.md "Slice 21"): the container loot tables, rolled in game.
#  BE. Reuses the placed mns:medium_house (leg G) and mns:grave_yard (leg Q):
#     the medium_house template (1_21_5/houses/medium_house_1) holds a chest at
#     [10,6,7] with LootTable mns:chests/uncommon; the grave_yard template
#     (1_21_0/grave_yard) holds three barrels, [13,0,7] naming
#     mns:chests/treasure (the other two uncommon). For each: read the
#     LootTable back with `data get block`, open the container with
#     `ctl interact` from a stand cell proved air (feet+head), read
#     `ctl container`, and assert the parsed contents are non-empty and every
#     entry is inside that table's union (UNCOMMON_UNION 32 items,
#     TREASURE_UNION 21 items, derived from the carried JSON). The unmodded
#     control cannot place either structure, so no container exists there.
# SELFTEST=structure now inverts BE3 (the newest assertion), which must fail:
# that proves the assertion is alive.
#
# Slice-22 assertions (the carried-loot top-up; expected values derived from the
# carried data BEFORE playing; see notes.md "Slice 22"):
#  BE3. Reuses the placed mns:small_arena (leg C; anchor ARENA_AX/Y/Z). The 26.3
#     pools select 1_21_0/small_arena/middle (start) and
#     1_21_5/small_arena/front (jigsaw child). Measured in the packaged .nbt:
#     middle holds 10 chests naming mns:chests/small_arena/mid and 2 naming
#     .../rare; front holds 8 chests mid, 2 chests rare and 6 barrels naming
#     .../gold_treasure. Each table's union is derived from its carried JSON
#     (MID_UNION 26 items, RARE_UNION 24, GOLD_UNION 20; the shipped mns.hmod
#     copy matches the tree). For each table a placed container of the right
#     block is found near the anchor (extra search centres, because ctl
#     find-block returns the nearest 16 per call and the front piece attaches
#     away from the start anchor), its LootTable is read back with
#     `data get block`, it is opened with `ctl interact` from a stand cell
#     proved air (feet+head, solid floor), and the parsed `ctl container`
#     contents must be non-empty and wholly inside that table's union. The
#     unmodded control cannot place small_arena, so no container exists there.
#
# Slice-23 assertions (the mega_fortress chest family; expected values derived
# from the carried data BEFORE playing; see notes.md "Slice 23";
# derivation-slice23.txt):
#  BE4. Reuses the placed mns:mega_fortress (leg M; anchor MEGA_AX/Y/Z). The
#     26.3 start pool selects 1_21_9/mega_fortress/start/mega_crossing_center_1;
#     measured in the packaged .nbt (346 templates under mega_fortress): the
#     start piece alone holds chests naming intact_treasure (x1), tnt_room
#     (x2), intact_uncommon (x4), intact_gold_treasure (x4), brewing_scraps
#     (x4) and intact_library (x5); other pieces name intact (137 containers)
#     and intact_base (97). ravaged, ravaged_treasure and ruined are named by
#     NO template anywhere in the package, so no container can carry them
#     (recorded, not a gap in the work). Each union is derived from its carried
#     JSON (var/migration/mns-gate/unite.py; every minecraft:item entry, empty
#     excluded, plus minecraft:enchanted_book for intact_library because its
#     book entries carry BOTH enchant_with_levels and enchant_randomly, each of
#     which turns a book into an enchanted book).
#     For each of the eight tables one placed container of the right block is
#     found near the anchor (grid centres, because ctl find-block returns the
#     nearest 16 per call), its LootTable is read back with `data get block`,
#     it is opened from a stand cell proved air (feet+head, solid floor), and
#     the parsed `ctl container` contents must be non-empty and wholly inside
#     that table's union. The unmodded control cannot place mega_fortress.
# SELFTEST=structure now inverts BE4 (the newest assertion), which must fail:
# that proves the assertion is alive.
#
# Slice-24 assertions (the arena chest tables; expected values derived from the
# carried data BEFORE playing; see notes.md "Slice 24";
# derivation-slice24.txt):
#  BE5. Reuses the placed mns:dragon_arena (leg H; anchor DRAGON_AX/Y/Z) and
#     mns:large_arena (leg I/J; anchor LARGE_AX/Y/Z). Measured in the packaged
#     .nbt: dragon_arena holds 8 chests naming mns:chests/dragon_arena/epic and
#     5 naming .../mid; large_arena holds 31 containers naming
#     mns:chests/large_arena/common and 52 naming .../treasure (chests AND
#     trapped_chests), so the treasure search accepts both block ids. Each
#     union is derived from its carried JSON (var/migration/mns-gate/unite.py;
#     every minecraft:item entry, empty excluded, plus minecraft:enchanted_book
#     where a book entry carries an enchant modifier): epic 31, mid 21,
#     common 26, treasure 20 items.
#     For each of the four tables one placed container of the right block is
#     found near the anchor (3x3 grid centres, because ctl find-block returns
#     the nearest 16 per call and the arena pieces attach away from the start
#     anchor), its LootTable is read back with `data get block`, it is opened
#     from a stand cell proved air (feet+head, solid floor), and the parsed
#     `ctl container` contents must be non-empty and wholly inside that
#     table's union. The arena display chests sit under a purple_stained_glass
#     floor with no hand-visible face, so (ROLL_CLEAR_ABOVE=1) the harness
#     clears the non-air cells directly above the container after a first
#     failed pass, as a player would break the decorative glass; the cell just
#     above then stands on the container itself. The unmodded control cannot
#     place the arenas.
# SELFTEST=structure now inverts BE5 (the newest assertion), which must fail:
# that proves the assertion is alive.
#
# Slice-25 assertions (the vault reward tables; expected values derived from the
# carried data BEFORE playing; see notes.md "Slice 25";
# evidence/mns/repin-7ec3f5b/derivation-slice25.txt):
#  BE6. Reuses the placed mns:dragon_arena (leg H) and mns:large_arena (leg
#     I/J). The counts at the gate: dragon_arena main x2, main_ominous x1;
#     large_arena main x4, main_ominous x0 (recorded).
#     The vault is NOT a container at the pin (`BlockEntity::Vault(_)` answers
#     `&mut []` from slots_mut, containers.rs), so `ctl container` on a vault is
#     always empty and the container assertion cannot pass. The roll is read
#     from the vault itself instead: give the key item read from
#     `config.key_item` (minecraft:trial_key / minecraft:ominous_trial_key),
#     wait until the block's `vault_state=active` (its server tick needs a
#     non-rewarded player's BLOCK position within the 4.0 activation range),
#     interact, then read `server_data.items_to_eject` (the rolled stacks, the
#     same list the ejection pops) and the ejected item entities
#     (`ctl entities`). The stand-off search carves a two-high pocket directly
#     in front of the vault first (distance 1, then 2, same y, floor made
#     solid) because the sealed arena niches had no natural standable cell
#     (measured, runs 50298937641/50368302583), logs each landed position and
#     state read, and falls back to the natural cube. Each
#     table's union is derived from its carried JSON
#     (var/migration/mns-gate/unite.py): dragon_arena main 10, main_ominous 11;
#     large_arena main 13, main_ominous 14 items, with
#     minecraft:enchanted_book because book entries carry enchant_randomly.
#     Every rolled entry must be non-empty and wholly inside its table's union.
#     The unmodded control cannot place the arenas.
# SELFTEST=structure now inverts BE6 (the newest assertion), which must fail:
# that proves the assertion is alive.
#
# Slice-26 assertions (the trial-spawner reward tables; expected values derived
# from the carried data BEFORE playing; see notes.md "Slice 26";
# evidence/mns/repin-7ec3f5b/derivation-slice26.txt):
#  BE7. The four tables the carried inline trial configs name:
#     mns:spawners/{dragon_arena,large_arena}/trial_reward_key[_ominous] (5
#     items each; the four .../trial_reward_consumables[_ominous] tables are
#     named by no carried file and stay recorded unrollable).
#     The pin's trial spawner (crates/horizon-client/src/mobs/trial_spawner.rs)
#     detects only NON-CREATIVE players (PlayerDetector.NO_CREATIVE_PLAYERS),
#     spawns its wave mobs while one stands within required_player_range with
#     line of sight, and 40 ticks after the last tracked mob is gone
#     (DELAY_BEFORE_EJECT) ejects its loot_tables_to_eject, one roll per
#     detected player every 30 ticks (TIME_BETWEEN_EJECTIONS). So the leg
#     turns the player survival (resistance 4 is 100 % reduction, plus
#     strength/fire resistance/regeneration), stands at a placed arena
#     spawner whose config names the table, waits for the block's
#     trial_spawner_state=active, kills every wave mob (ctl hunt/attack; a
#     bounded /kill only when the walker cannot reach one, counted and
#     logged), clears the mob drops and steps away, then asserts the ejected
#     item entities (`ctl entities ... minecraft:item`) are non-empty and
#     wholly inside the table's union. The ominous legs run after the normal
#     ones with Bad Omen (what the ominous bottle grants): the spawner
#     converts it to Trial Omen and switches to its inline ominous config
#     (ominous=true). The unmodded control cannot place the arenas.
# SELFTEST=structure now inverts BE7 (the newest assertion), which must fail:
# that proves the assertion is alive.
#
# Slice-27 assertions (the last carried reward table with no carrier; expected
# values derived from the carried data BEFORE playing; see notes.md "Slice 27";
# evidence/mns/repin-7ec3f5b/derivation-slice27.txt):
#  BE8. mns:vaults/large_arena/main_ominous (14 items). Carrier census: the
#     placed large_arena vaults (leg I) are all normal; measured from the jar
#     and the package, the 5 large_arena template files hold 10 vaults, every
#     one ominous=false with the carried rule setting large_arena/main (the
#     only ominous vault in the whole carry is one dragon_arena vault). So the
#     brief's carrier assertion (find a placed vault naming main_ominous, put
#     minecraft:ominous_trial_key in the held slot, wait for vault_state=active
#     within 4 blocks, interact, read server_data.items_to_eject and the ejected
#     item entities) is impossible without inventing an ominous vault; the leg
#     keeps that branch for the day the carry gains one and otherwise records
#     blocked(no-ominous-vault-template).
#     What remains provable is the table itself: /loot give @s loot
#     mns:vaults/large_arena/main_ominous rolls it through the game's loot
#     engine, and every given item id must be non-empty and wholly inside the
#     14-item union (unite.py derivation).
#     BE8 runs right after leg J (the vaults exist from leg I) and before BE7,
#     so the inverted leg still reaches its assertion inside the workflow's
#     40-minute SELFTEST budget.
# SELFTEST=structure now inverts BE8 (the newest assertion), which must fail:
# that proves the assertion is alive.
#
# Offscreen, with one screenshot of the arena after the trial assertions
# (owner ruling 2026-12-19: an in-game slice captures frames in the same
# default leg; the PNGs travel the e2e-shots artifact and are deleted locally
# after the verdict is recorded).
#
#   GAME=$CONTROL_GAME tools/e2e.sh          # control leg: must FAIL (EXIT:1)
#   SELFTEST=structure tools/e2e.sh          # inverted assertion: must FAIL (EXIT:1)
set -Eeuo pipefail
trap 'echo "FAILED at line $LINENO: $BASH_COMMAND" >&2' ERR

CLONE=${CLONE:-$PWD}
PORT=${PORT:-$CLONE}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mns/repin-7ec3f5b}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/7ec3f5b/mns/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/7ec3f5b/mns/horizon-client}
CONTROL_GAME=${CONTROL_GAME:-/home/adlf/.cache/horizon-e2e/7ec3f5b/control/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-13-7ec3f5b/.local/horizon-client/26.3}}
SELFTEST=${SELFTEST:-0}
# The hosted workflow's inverted leg passes SELFTEST=1; `structure` is this
# harness's inversion selector, so 1 selects the same inverted assertion.
if [ "$SELFTEST" = 1 ]; then SELFTEST=structure; fi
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
# Slice-21 expected unions (derived from the carried data before playing:
# data/mns/loot_table/chests/{uncommon,treasure}.json; every minecraft:item
# entry, minecraft:empty entries excluded, plus the id-changing modifier:
# vanilla's enchant_randomly on a book yields minecraft:enchanted_book
# (measured in game, run 49948338218: the uncommon chest rolled one).
UNCOMMON_UNION="minecraft:ancient_debris minecraft:arrow minecraft:bone_block minecraft:book minecraft:cooked_porkchop minecraft:crossbow minecraft:crying_obsidian minecraft:diamond_pickaxe minecraft:diamond_shovel minecraft:enchanted_book minecraft:gilded_blackstone minecraft:gold_block minecraft:gold_ingot minecraft:gold_nugget minecraft:golden_apple minecraft:golden_axe minecraft:golden_boots minecraft:golden_carrot minecraft:golden_chestplate minecraft:golden_helmet minecraft:golden_leggings minecraft:golden_sword minecraft:iron_block minecraft:iron_ingot minecraft:iron_nugget minecraft:iron_sword minecraft:netherite_scrap minecraft:netherite_upgrade_smithing_template minecraft:obsidian minecraft:piglin_banner_pattern minecraft:snout_armor_trim_smithing_template minecraft:spectral_arrow minecraft:string"
TREASURE_UNION="minecraft:ancient_debris minecraft:crying_obsidian minecraft:diamond minecraft:diamond_boots minecraft:diamond_chestplate minecraft:diamond_helmet minecraft:diamond_leggings minecraft:diamond_sword minecraft:enchanted_golden_apple minecraft:gilded_blackstone minecraft:gold_block minecraft:gold_ingot minecraft:iron_block minecraft:iron_ingot minecraft:magma_cream minecraft:netherite_ingot minecraft:netherite_scrap minecraft:netherite_upgrade_smithing_template minecraft:quartz minecraft:snout_armor_trim_smithing_template minecraft:spectral_arrow"
# Slice-22 expected unions (derived from the carried data before playing:
# data/mns/loot_table/chests/small_arena/{mid,rare,gold_treasure}.json, read
# from the shipped mns.hmod too; every minecraft:item entry, empty excluded,
# plus minecraft:enchanted_book for rare's enchant_randomly on a book).
MID_UNION="minecraft:arrow minecraft:baked_potato minecraft:bone minecraft:bow minecraft:bread minecraft:coal minecraft:cooked_porkchop minecraft:gold_nugget minecraft:golden_carrot minecraft:iron_horse_armor minecraft:iron_nugget minecraft:iron_sword minecraft:leather_boots minecraft:leather_chestplate minecraft:leather_helmet minecraft:leather_leggings minecraft:mushroom_stew minecraft:name_tag minecraft:nether_brick minecraft:quartz minecraft:rotten_flesh minecraft:saddle minecraft:shield minecraft:stone_sword minecraft:string minecraft:wooden_sword"
RARE_UNION="minecraft:book minecraft:bow minecraft:crossbow minecraft:diamond minecraft:diamond_horse_armor minecraft:enchanted_book minecraft:enchanted_golden_apple minecraft:ender_pearl minecraft:glowstone_dust minecraft:gold_ingot minecraft:golden_apple minecraft:iron_axe minecraft:iron_boots minecraft:iron_chestplate minecraft:iron_helmet minecraft:iron_horse_armor minecraft:iron_ingot minecraft:iron_leggings minecraft:iron_sword minecraft:music_disc_mall minecraft:name_tag minecraft:ominous_bottle minecraft:quartz minecraft:redstone minecraft:saddle"
GOLD_UNION="minecraft:bell minecraft:crossbow minecraft:diamond minecraft:enchanted_golden_apple minecraft:gilded_blackstone minecraft:glistering_melon_slice minecraft:gold_block minecraft:gold_ingot minecraft:gold_nugget minecraft:golden_apple minecraft:golden_axe minecraft:golden_boots minecraft:golden_carrot minecraft:golden_chestplate minecraft:golden_helmet minecraft:golden_leggings minecraft:golden_pickaxe minecraft:golden_sword minecraft:music_disc_pigstep minecraft:raw_gold"
# Slice-23 expected unions (derived from the carried data before playing:
# data/mns/loot_table/chests/mega_fortress/*.json with
# var/migration/mns-gate/unite.py; output recorded at
# ports/_shared/evidence/mns/repin-7ec3f5b/derivation-slice23.txt; every
# minecraft:item entry, minecraft:empty excluded, plus
# minecraft:enchanted_book for intact_library).
MF_BREWING_UNION="minecraft:blaze_powder minecraft:blaze_rod minecraft:brewing_stand minecraft:cauldron minecraft:fermented_spider_eye minecraft:ghast_tear minecraft:glass_bottle minecraft:glowstone minecraft:glowstone_dust minecraft:gunpowder minecraft:magma_cream minecraft:nether_wart minecraft:redstone minecraft:soul_sand minecraft:spider_eye minecraft:sugar"
MF_LIBRARY_UNION="minecraft:book minecraft:bookshelf minecraft:candle minecraft:chiseled_bookshelf minecraft:enchanted_book minecraft:feather minecraft:glow_ink_sac minecraft:ink_sac minecraft:nether_star minecraft:paper minecraft:soul_lantern minecraft:soul_torch minecraft:writable_book"
MF_TREASURE_UNION="minecraft:ancient_debris minecraft:crossbow minecraft:crying_obsidian minecraft:diamond minecraft:diamond_boots minecraft:diamond_chestplate minecraft:diamond_helmet minecraft:diamond_leggings minecraft:diamond_pickaxe minecraft:diamond_sword minecraft:enchanted_golden_apple minecraft:gold_block minecraft:gold_ingot minecraft:iron_block minecraft:iron_ingot minecraft:music_disc_pigstep minecraft:netherite_ingot minecraft:netherite_scrap minecraft:netherite_upgrade_smithing_template minecraft:spectral_arrow"
MF_UNCOMMON_UNION="minecraft:arrow minecraft:crossbow minecraft:crying_obsidian minecraft:diamond minecraft:ender_pearl minecraft:gold_block minecraft:gold_ingot minecraft:gold_nugget minecraft:golden_apple minecraft:iron_block minecraft:iron_ingot minecraft:iron_nugget minecraft:magma_cream minecraft:nether_brick minecraft:quartz minecraft:spectral_arrow minecraft:string"
MF_GOLD_UNION="minecraft:bell minecraft:crossbow minecraft:diamond minecraft:enchanted_golden_apple minecraft:gilded_blackstone minecraft:glistering_melon_slice minecraft:gold_block minecraft:gold_ingot minecraft:gold_nugget minecraft:golden_apple minecraft:golden_axe minecraft:golden_boots minecraft:golden_carrot minecraft:golden_chestplate minecraft:golden_helmet minecraft:golden_leggings minecraft:golden_pickaxe minecraft:golden_sword minecraft:music_disc_pigstep minecraft:raw_gold"
MF_TNT_UNION="minecraft:coal minecraft:crying_obsidian minecraft:end_crystal minecraft:fire_charge minecraft:flint minecraft:gunpowder minecraft:paper minecraft:redstone minecraft:respawn_anchor minecraft:sand minecraft:string minecraft:tnt minecraft:tnt_minecart minecraft:wind_charge"
MF_INTACT_UNION="minecraft:bread minecraft:chainmail_helmet minecraft:coal minecraft:flint_and_steel minecraft:gold_ingot minecraft:golden_carrot minecraft:golden_horse_armor minecraft:iron_horse_armor minecraft:iron_ingot minecraft:nether_brick minecraft:quartz minecraft:saddle minecraft:torch"
MF_BASE_UNION="minecraft:flint_and_steel minecraft:gold_ingot minecraft:golden_carrot minecraft:golden_horse_armor minecraft:iron_ingot minecraft:mushroom_stew minecraft:nether_brick minecraft:obsidian minecraft:saddle minecraft:torch"
# Slice-24 expected unions (derived from the carried data before playing:
# data/mns/loot_table/chests/{dragon_arena,large_arena}/*.json with
# var/migration/mns-gate/unite.py; output recorded at
# ports/_shared/evidence/mns/repin-7ec3f5b/derivation-slice24.txt; every
# minecraft:item entry, minecraft:empty excluded, plus
# minecraft:enchanted_book where a book entry carries an enchant modifier).
DA_EPIC_UNION="minecraft:ancient_debris minecraft:book minecraft:bow minecraft:crossbow minecraft:crying_obsidian minecraft:diamond minecraft:diamond_axe minecraft:diamond_block minecraft:diamond_boots minecraft:diamond_chestplate minecraft:diamond_helmet minecraft:diamond_leggings minecraft:diamond_sword minecraft:emerald_block minecraft:enchanted_book minecraft:enchanted_golden_apple minecraft:gilded_blackstone minecraft:gold_block minecraft:heavy_core minecraft:music_disc_creator minecraft:music_disc_pigstep minecraft:netherite_boots minecraft:netherite_chestplate minecraft:netherite_helmet minecraft:netherite_ingot minecraft:netherite_leggings minecraft:netherite_scrap minecraft:netherite_sword minecraft:netherite_upgrade_smithing_template minecraft:totem_of_undying minecraft:wind_charge"
DA_MID_UNION="minecraft:arrow minecraft:book minecraft:cooked_beef minecraft:diamond minecraft:diamond_horse_armor minecraft:enchanted_book minecraft:enchanted_golden_apple minecraft:gilded_blackstone minecraft:gold_ingot minecraft:golden_carrot minecraft:iron_ingot minecraft:iron_sword minecraft:music_disc_mall minecraft:music_disc_mellohi minecraft:name_tag minecraft:netherite_scrap minecraft:ominous_bottle minecraft:potion minecraft:quartz minecraft:saddle minecraft:tipped_arrow"
LA_COMMON_UNION="minecraft:arrow minecraft:blackstone minecraft:bow minecraft:bread minecraft:cooked_porkchop minecraft:fire_charge minecraft:flint_and_steel minecraft:gold_ingot minecraft:gold_nugget minecraft:golden_apple minecraft:golden_carrot minecraft:golden_horse_armor minecraft:iron_axe minecraft:iron_boots minecraft:iron_chestplate minecraft:iron_helmet minecraft:iron_horse_armor minecraft:iron_ingot minecraft:iron_leggings minecraft:iron_sword minecraft:mushroom_stew minecraft:nether_brick minecraft:quartz minecraft:saddle minecraft:shield minecraft:torch"
LA_TREASURE_UNION="minecraft:ancient_debris minecraft:bow minecraft:crossbow minecraft:crying_obsidian minecraft:diamond minecraft:diamond_axe minecraft:diamond_boots minecraft:diamond_chestplate minecraft:diamond_helmet minecraft:diamond_leggings minecraft:diamond_sword minecraft:emerald minecraft:enchanted_golden_apple minecraft:gilded_blackstone minecraft:gold_block minecraft:music_disc_pigstep minecraft:netherite_ingot minecraft:netherite_scrap minecraft:netherite_upgrade_smithing_template minecraft:totem_of_undying"
# Slice-25 expected unions (derived from the carried data before playing:
# data/mns/loot_table/vaults/{dragon_arena,large_arena}/{main,main_ominous}.json
# with var/migration/mns-gate/unite.py; output recorded at
# ports/_shared/evidence/mns/repin-7ec3f5b/derivation-slice25.txt; every
# minecraft:item entry, empty excluded, plus minecraft:enchanted_book where a
# book entry carries enchant_randomly). large_arena main_ominous is derived but
# no placed vault carries it (x0 placed, recorded).
VAULT_DA_MAIN_UNION="minecraft:book minecraft:bow minecraft:diamond minecraft:diamond_chestplate minecraft:enchanted_book minecraft:enchanted_golden_apple minecraft:music_disc_creator minecraft:netherite_axe minecraft:netherite_scrap minecraft:totem_of_undying"
VAULT_DA_OMINOUS_UNION="minecraft:book minecraft:diamond minecraft:enchanted_book minecraft:enchanted_golden_apple minecraft:heavy_core minecraft:music_disc_pigstep minecraft:netherite_chestplate minecraft:netherite_ingot minecraft:netherite_sword minecraft:totem_of_undying minecraft:wind_charge"
VAULT_LA_MAIN_UNION="minecraft:book minecraft:bow minecraft:diamond minecraft:diamond_chestplate minecraft:diamond_leggings minecraft:diamond_sword minecraft:enchanted_book minecraft:enchanted_golden_apple minecraft:gold_ingot minecraft:iron_ingot minecraft:music_disc_mall minecraft:music_disc_mellohi minecraft:totem_of_undying"
VAULT_LA_OMINOUS_UNION="minecraft:book minecraft:diamond minecraft:diamond_axe minecraft:diamond_boots minecraft:diamond_chestplate minecraft:diamond_helmet minecraft:enchanted_book minecraft:enchanted_golden_apple minecraft:gold_block minecraft:music_disc_5 minecraft:music_disc_otherside minecraft:netherite_scrap minecraft:totem_of_undying minecraft:wind_charge"
# Slice-26 expected unions (derived from the carried data before playing:
# data/mns/loot_table/spawners/{dragon_arena,large_arena}/trial_reward_key*.json
# with var/migration/mns-gate/unite.py; output recorded at
# ports/_shared/evidence/mns/repin-7ec3f5b/derivation-slice26.txt; every
# minecraft:item entry, minecraft:empty excluded).
TRIAL_DA_NORMAL_UNION="minecraft:cooked_beef minecraft:golden_carrot minecraft:splash_potion minecraft:tipped_arrow minecraft:trial_key"
TRIAL_DA_OMINOUS_UNION="minecraft:enchanted_golden_apple minecraft:ominous_bottle minecraft:ominous_trial_key minecraft:splash_potion minecraft:tipped_arrow"
TRIAL_LA_NORMAL_UNION="minecraft:arrow minecraft:cooked_beef minecraft:golden_carrot minecraft:potion minecraft:trial_key"
TRIAL_LA_OMINOUS_UNION="minecraft:enchanted_golden_apple minecraft:ominous_bottle minecraft:ominous_trial_key minecraft:potion minecraft:tipped_arrow"
# The ominous state also dispenses from items_to_drop_when_ominous, a field the
# carried configs omit so the vanilla default applies (derived from the prepared
# resources data/minecraft/loot_table/spawners/trial_chamber/items_to_drop_when_ominous.json):
# the ominous legs therefore allow these alongside the carried table, and still
# require at least one item from the carried table itself.
VANILLA_OMINOUS_UNION="minecraft:arrow minecraft:fire_charge minecraft:lingering_potion minecraft:wind_charge"

for f in "$CTL" "$GAME"; do
    [ -x "$f" ] || { echo "missing binary: $f" >&2; exit 1; }
done
[ -d "$RES/assets" ] || { echo "missing prepared resources: $RES" >&2; exit 1; }

LOG=${LOG:-$EVIDENCE/e2e-$LEG.log}
mkdir -p "$(dirname "$LOG")" "$(dirname "$SOCK")"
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
    # Headless for the scenario: the offscreen client is several times slower
    # and its timing broke unrelated legs (runs 50472924558..50665830611). The
    # owner's screenshot ruling is served by the short offscreen relaunch in
    # phase V, inside this same default e2e leg.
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

# scan_max3 <x> <y> <z> <block>: like scan_max but also at y+16 (slice-7
# legs scan the anchor height, +16 and +32, brief requirement).
scan_max3() {
    local x=$1 y=$2 z=$3 sig=$4 best=0 c
    for yy in "$y" $((y + 16)) $((y + 32)); do
        ctl tp "$x" "$yy" "$z" >/dev/null
        ctl wait 10 >/dev/null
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
    # The tp must hold before the search: find-block reads the client's loaded
    # chunks, and a tp into an unloaded chunk snaps back (measured on the
    # offscreen client, run 50590385548: containers found but no cell loaded).
    hold_tp "$cx" "$cy" "$cz" >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    # A transient ctl error (unloaded position, socket hiccup) must not abort
    # the whole slice: an empty answer just means no positions from this centre.
    ctl find-block "$block" "$radius" 2>/dev/null \
        | jq -r '.nearest[]? | "\(.pos[0]) \(.pos[1]) \(.pos[2])"' || true
}

# ctl_block_id <x> <y> <z>: the block id parsed from `ctl block <x> <y> <z>`.
ctl_block_id() {
    ctl block "$1" "$2" "$3" 2>/dev/null | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true
}

# column_top <x> <z>: "minecraft:<id>@<y>" of the topmost non-air block
# scanning y=140..20 (slice-10 centre-top check, the slice-9 lesson).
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

# is_low_top <block@y>: a low site for slice-10 legs: centre top at
# y<=80 and not a liquid/ice cap (the liquid-top start check refuses
# water/lava tops; high sites lose the lowest-land piece).
is_low_top() {
    local t=$1
    local b=${t%@*}
    local y=${t##*@}
    case "$b" in
        minecraft:water|minecraft:lava|minecraft:ice|minecraft:packed_ice|minecraft:blue_ice) return 1 ;;
    esac
    [ "$y" != "$t" ] && [ "$y" -le 80 ]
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

# block_json_loaded <x> <y> <z>: the `ctl block` reply once the chunk is loaded.
# An unloaded chunk answers the default state with "loaded":false (slice-23
# lesson); under the offscreen client the load can lag, so retry a few times
# instead of skipping the cell.
block_json_loaded() {
    local x=$1 y=$2 z=$3 reply try
    for try in 1 2 3 4 5 6; do
        reply=$(ctl block "$x" "$y" "$z" 2>/dev/null || true)
        case "$reply" in
            ""|*'"loaded":false'*) ctl wait 5 >/dev/null ;;
            *) printf '%s' "$reply"; return 0 ;;
        esac
    done
    return 1
}

# wait_block_loaded <x> <y> <z>: block until `ctl block` at the position is
# loaded (or give up after ~200 ticks). A container's chunk must be on the
# client before any stand-off cell around it can be judged.
wait_block_loaded() {
    local x=$1 y=$2 z=$3 try
    for try in $(seq 1 20); do
        [ -n "$(block_json_loaded "$x" "$y" "$z" || true)" ] && return 0
        ctl wait 5 >/dev/null
    done
    return 1
}

# roll_named_container <label> <block> <LootTable id> <union> <cx> <cy> <cz> <radius>
#   [extra-centre-x extra-centre-y extra-centre-z ...]
# Finds a placed container of <block> whose LootTable is <table>, opens it from a
# stand cell proved air (feet+head), rolls the table and asserts every parsed
# entry is inside <union>. Sets ROLLED_POS and ROLLED_ITEMS. <block> may be a
# space-separated list (slice 24: large_arena/treasure is carried by chests AND
# trapped_chests). Each extra centre
# (a triple, slices 14/22) widens the search: `ctl find-block` returns only the
# nearest 16 per call (radius clamped to 64), and a multi-piece structure's
# child pieces attach away from the start anchor. ROLL_MAX_TRIES (default 40)
# caps the stand-cell attempts.
ROLLED_POS=""
ROLLED_ITEMS=""
ROLL_MAX_TRIES=40
roll_named_container() {
    local label=$1 block=$2 table=$3 union=$4 cx=$5 cy=$6 cz=$7 radius=$8
    shift 8
    local positions px py pz lt chosen="" ox oy oz tx ty tz feet head
    local floor out cjson items entry ok=1 attempt cands tried prio found feet_json head_json ordered
    local lx ly lz in_reach landed where
    local centres=() centre ccx ccy ccz cap=${ROLL_MAX_TRIES:-40}
    centres=("$cx $cy $cz")
    while [ $# -ge 3 ]; do
        centres+=("$1 $2 $3")
        shift 3
    done
    positions=""
    # A distant site (the previous leg placed 30k blocks away) needs its chunks
    # loaded before find-block can see anything: retry with a real wait.
    local heights="0 16 32" h
    [ ${#centres[@]} -gt 1 ] && heights="-16 0 16 32"
    for attempt in 1 2 3 4 5 6 7 8 9 10; do
        positions=""
        for centre in "${centres[@]}"; do
            read -r ccx ccy ccz <<< "$centre"
            # Guarded: a transient pipeline failure (sort killed under
            # memory pressure, measured run 50656172536) must not abort.
            found=$(
                for b in $block; do
                    for h in $heights; do
                        find_positions "$b" "$ccx" $((ccy + h + 16 * (attempt - 1))) "$ccz" "$radius"
                    done
                done | sort -u || true)
            [ -n "$found" ] && positions+="$found"$'\n'
        done
        positions=$(printf '%s' "$positions" | sed '/^$/d' | sort -u || true)
        [ -n "$positions" ] && break
        where=$(ctl state 2>/dev/null | jq -r '.player.block_pos | @tsv' 2>/dev/null || true)
        echo "$label: no $block seen yet at attempt $attempt (chunks loading at $cx $cy $cz; player at ${where:-unknown}); re-forceloading"
        ctl command "forceload add $((cx - 16)) $((cz - 16)) $((cx + 16)) $((cz + 16))" >/dev/null 2>&1 || true
        ctl wait 60 >/dev/null
    done
    [ -n "$positions" ] || fail "$label: no $block found near $cx $cy $cz"
    local matches=() match nmatches=0 ntried=0
    while read -r px py pz; do
        [ -n "$px" ] || continue
        lt=$(data_get "$px" "$py" "$pz" LootTable)
        echo "$label: $block at $px $py $pz LootTable reply: $lt"
        case "$lt" in
            *"$table"*) matches+=("$px $py $pz") ;;
        esac
    done <<EOF
$positions
EOF
    nmatches=${#matches[@]}
    [ "$nmatches" -gt 0 ] || fail "$label: no placed $block names LootTable $table (candidates: $positions)"
    echo "$label: $nmatches placed $block container(s) name $table; trying them in order"
    items=""
    # Candidate stand cells: a cube around the container, ordered by the
    # eye-to-block distance the interact reach actually measures (integer
    # score: 16*(dx^2+dz^2) + (4*dy+4)^2, eye 1.62 above the feet and the
    # block centre 0.5 above its floor; <= 400 is the 5.0 reach), keeping
    # only cells whose feet AND head are air and whose block below the
    # feet is solid. A mid-air cell drops the player before the interact
    # (measured on the medium_house chest: the first air cell was 6.8
    # blocks away by the time it was used), and cells enclosed by the
    # house's blocks are refused by the game's own face-visibility check.
    # The medium_house chest's only standable line-of-sight cells are
    # (-1,-2,-4)/(1,-2,-4) at 4.22 blocks in template space (measured with
    # tools/nbt.py), so the cube reaches 4 and 3 below.
    cands=$(for ox in -4 -3 -2 -1 0 1 2 3 4; do
        for oy in -3 -2 -1 0 1 2 3; do
            for oz in -4 -3 -2 -1 0 1 2 3 4; do
                d16=$((16 * (ox * ox + oz * oz) + (4 * oy + 4) * (4 * oy + 4)))
                [ "$d16" -le 400 ] || continue
                printf '%s %s %s %s\n' "$d16" "$ox" "$oy" "$oz"
            done
        done
    done | sort -n -k1,1 | cut -d' ' -f2-)
    # The medium_house chest's only standable line-of-sight cells are
    # (+-1,-2,+-4) in template space (measured with tools/nbt.py); a
    # placement rotation/mirror may swap x and z, so both orientations are
    # tried first, before the general scan. Even earlier: the cell right in
    # front of each of the container's six faces (and one further out), whose
    # ray reaches that face directly unless the side is walled in (the
    # measured unopenable chest of run 49939172516 had no visible face from
    # the distance-ordered cube at all).
    local dx dy dz
    prio=""
    for d in "1 0 0" "-1 0 0" "0 1 0" "0 -1 0" "0 0 1" "0 0 -1"; do
        read -r dx dy dz <<< "$d"
        prio="$prio$dx $dy $dz"$'\n'"$((2 * dx)) $((2 * dy)) $((2 * dz))"$'\n'
    done
    for ox in -1 1; do
        for oz in -4 4; do
            prio="$prio$ox -2 $oz"$'\n'"$oz -2 $ox"$'\n'
        done
    done
    cands="$prio$cands"
    # One container at a time: an enclosed chest (no visible face from any
    # reachable cell, measured on the small_arena, run 49939172516) cannot be
    # opened by hand, so move to the next matching container instead of
    # failing on the first. At most 8 containers are tried.
    for match in "${matches[@]}"; do
        ntried=$((ntried + 1))
        [ "$ntried" -le 8 ] || { echo "$label: tried 8 $table containers without an openable one; stopping the search"; break; }
        read -r px py pz <<< "$match"
        echo "$label: trying $block at $px $py $pz ($table)"
        hold_tp "$px" $((py + 2)) "$pz" >/dev/null 2>&1 || true
        wait_block_loaded "$px" "$py" "$pz" || echo "$label: the container's chunk never reported loaded; trying the cells anyway"
        for pass in 1 2; do
        tried=0
        # Prefer stand cells in the container's own chunk: a tp into a chunk
        # the client has not loaded snaps back to the last loaded position
        # (measured: every stand-off of the first mega_fortress chest landed
        # at the last find-block centre, 1856 71 64, run 50066217876), so the
        # same-chunk cells are tried before the rest of the cube.
        ordered=$(while read -r ox oy oz; do
            [ -n "$ox" ] || continue
            if [ $(( (px + ox) >> 4 )) -eq $(( px >> 4 )) ] && [ $(( (pz + oz) >> 4 )) -eq $(( pz >> 4 )) ]; then
                echo "0 $ox $oy $oz"
            else
                echo "1 $ox $oy $oz"
            fi
        done <<EOF
$cands
EOF
        )
        ordered=$(printf '%s\n' "$ordered" | sort -n -k1,1 -s | cut -d' ' -f2-)
        while read -r ox oy oz; do
        [ -n "$ox" ] || continue
        [ "$tried" -lt "$cap" ] || break
        tx=$((px + ox)); ty=$((py + oy)); tz=$((pz + oz))
        feet_json=$(block_json_loaded "$tx" "$ty" "$tz" || true)
        [ -n "$feet_json" ] || continue
        head_json=$(block_json_loaded "$tx" $((ty + 1)) "$tz" || true)
        [ -n "$head_json" ] || continue
        feet=$(printf '%s' "$feet_json" | grep -oE 'minecraft:[a-z_]+' | head -1 || true)
        head=$(printf '%s' "$head_json" | grep -oE 'minecraft:[a-z_]+' | head -1 || true)
        floor=$(block_json_loaded "$tx" $((ty - 1)) "$tz" 2>/dev/null | grep -oE 'minecraft:[a-z_]+' | head -1 || true)
        case "$feet" in minecraft:air|minecraft:cave_air|minecraft:void_air) ;; *) continue ;; esac
        case "$head" in minecraft:air|minecraft:cave_air|minecraft:void_air) ;; *) continue ;; esac
        case "$floor" in ""|minecraft:air|minecraft:cave_air|minecraft:void_air) continue ;; esac
        tried=$((tried + 1))
        ctl tp "$tx" "$ty" "$tz" >/dev/null
        ctl wait 10 >/dev/null
        # The tp can fail to hold (a cell over a drop lets the player fall
        # tens of blocks inside an arena, measured run 49961485130: the
        # chest read "19.9 blocks away" from a cell 1 block from it). Measure
        # where the player actually is and skip the interact when the chest
        # is then out of the 5.0 reach.
        landed=$(ctl state 2>/dev/null | jq -r '.player.position | @tsv' 2>/dev/null || true)
        lx=$tx ly=$ty lz=$tz
        [ -n "$landed" ] && read -r lx ly lz <<< "$landed"
        in_reach=$(awk -v x="$lx" -v y="$ly" -v z="$lz" -v px="$px" -v py="$py" -v pz="$pz" 'BEGIN{
            dx=(px+0.5)-x; dy=(py+0.5)-(y+1.62); dz=(pz+0.5)-z;
            printf "%d", ((dx*dx+dy*dy+dz*dz) <= 25.0) }')
        if [ "$in_reach" != 1 ]; then
            echo "$label: tp to $tx $ty $tz landed at ${landed:-unknown}, out of reach of $px $py $pz; skipping this stand-off"
            continue
        fi
        ctl look-at-block "$px" "$py" "$pz" >/dev/null 2>&1 || true
        out=$(ctl interact "$px" "$py" "$pz" 2>&1 || true)
        echo "$label: interact from offset $ox $oy $oz (stand $tx $ty $tz): $out"
        ctl wait 20 >/dev/null
        cjson=$(ctl container "$px" "$py" "$pz" 2>&1 || true)
        echo "$label: container at $px $py $pz: $cjson"
        items=$(printf '%s' "$cjson" \
            | jq -r '[(.slots // .result.slots // [])[]? | select(. != null) | "\((.item // .id // .name)) \(.count // 1)"] | join(", ")' 2>/dev/null || true)
        ctl close >/dev/null 2>&1 || true
        [ -n "$items" ] && break
        echo "$label: container still empty from offset $ox $oy $oz; trying the next stand-off"
    done <<EOF
$ordered
EOF
        [ -n "$items" ] && break
        # ROLL_CLEAR_ABOVE=1 (slice 24: the arena display chests sit under a
        # purple_stained_glass floor with no hand-visible face): after the
        # first full pass failed, clear the non-air cells directly above the
        # container, as a player would break the decorative glass, and retry
        # once. The cell just above the container then has the container
        # itself as its solid floor, so it is a valid stand cell.
        if [ "${ROLL_CLEAR_ABOVE:-0}" = 1 ] && [ "$pass" = 1 ]; then
            local dy cid cleared=0
            for dy in 1 2; do
                cid=$(ctl_block_id "$px" $((py + dy)) "$pz")
                case "$cid" in
                    ""|minecraft:air|minecraft:cave_air|minecraft:void_air) ;;
                    *)
                        echo "$label: clearing $cid at $px $((py + dy)) $pz above the $table container (decorative seal; a player would break it)"
                        ctl command "setblock $px $((py + dy)) $pz air" >/dev/null
                        cleared=1
                        ;;
                esac
            done
            if [ "$cleared" = 1 ]; then
                echo "$label: retrying the $table container at $px $py $pz after clearing above"
                continue
            fi
        fi
        break
        done
        [ -n "$items" ] && break
        echo "$label: no stand-off opened the $table container at $px $py $pz; trying the next one"
    done
    [ -n "$items" ] || fail "$label: no $table container could be opened and rolled (tried $ntried)"
    echo "$label contents: $items"
    for entry in $(printf '%s' "$items" | tr ',' ' '); do
        case "$entry" in
            minecraft:*|*:*) ;;
            [0-9]*) continue ;;
            *) entry="minecraft:$entry" ;;
        esac
        case " $union " in
            *" $entry "*) ;;
            *) echo "$label: item outside the union: $entry"; ok=0 ;;
        esac
    done
    [ "$ok" = 1 ] || fail "$label rolled an item outside the carried union: $items"
    ROLLED_POS="$px $py $pz"
    ROLLED_ITEMS="$items"
}

# block_loaded <x> <y> <z>: the block id once the position reports
# loaded:true. An unloaded chunk answers the default state (air) with
# `"loaded":false` (slice-23 lesson), and the client's copy lags a server
# setblock by a tick or two, so read with retries instead of trusting one reply.
block_loaded() {
    local x=$1 y=$2 z=$3 reply id try
    id=""
    for try in 1 2 3 4 5 6; do
        reply=$(ctl block "$x" "$y" "$z" 2>/dev/null || true)
        id=$(printf '%s' "$reply" | grep -oE 'minecraft:[a-z_0-9]+' | head -1 || true)
        case "$reply" in
            *'"loaded":false'*) ;;
            *) echo "$id"; return 0 ;;
        esac
        ctl wait 5 >/dev/null
    done
    echo "$id"
}

# cell_is_block_entity <x> <y> <z>: true when the position holds a block entity
# (vault, chest, spawner, trial spawner, barrel...). Read server-side with
# `data get block`, which answers regardless of what the client has loaded, so a
# carve never destroys a container or another vault.
cell_is_block_entity() {
    local reply
    reply=$(data_get "$1" "$2" "$3")
    case "$reply" in
        *'has the following block data'*) return 0 ;;
        *) return 1 ;;
    esac
}

# roll_vault <label> <LootTable id> <union> <key item> <vault positions text>
# Opens one placed vault carrying <LootTable id> and asserts its rolled reward
# is non-empty and wholly inside <union>. A vault is not a container at the
# pin (`BlockEntity::Vault` answers `&mut []` from slots_mut in containers.rs),
# so the roll is read from the vault's own `server_data.items_to_eject` and the
# item entities it throws. The vault only reads `active` while a non-rewarded
# player's BLOCK position is within its 4.0 activation range
# (horizon-client-render/src/vault.rs, update_connected_players). The arena
# vaults sit in sealed niches whose client chunks load late, so the search
# carves a two-high pocket around the vault first (distance 1 then 2, all four
# horizontal directions, floor made solid, never a block entity), teleports
# into it, and only then reads the block state with loaded-aware retries; the
# natural cube is the fallback, ordered same-chunk-first. Every stand-off logs
# its landed position and the state read. Sets ROLLED_POS and ROLLED_ITEMS.
ROLLED_POS=""
ROLLED_ITEMS=""
roll_vault() {
    local label=$1 table=$2 union=$3 key=$4 positions=$5
    local vx vy vz lt cfg_key facing fx fz prio cands ordered kind a b c d2 ux uz pair
    local tx ty tz feet head floor tried landed lx ly lz in_reach st st_json try out ej ej_now entry
    local ids ents seen ok cleared left rw cjson key_put sel held i dist fid
    cands=$(for ox in -3 -2 -1 0 1 2 3; do
        for oy in -3 -2 -1 0 1 2; do
            for oz in -3 -2 -1 0 1 2 3; do
                d2=$((ox * ox + oy * oy + oz * oz))
                if [ "$d2" -ge 5 ] && [ "$d2" -le 15 ]; then
                    printf 'N %s %s %s\n' "$ox" "$oy" "$oz"
                fi
            done
        done
    done)
    while read -r vx vy vz; do
        [ -n "$vx" ] || continue
        lt=$(data_get "$vx" "$vy" "$vz" config.loot_table)
        case "$lt" in
            *"\"$table\""*) ;;
            *) continue ;;
        esac
        echo "$label: vault at $vx $vy $vz names loot_table $table (reply: $lt)"
        # The brief's literal vehicle, measured and recorded: a vault has no
        # container slots at the pin (`BlockEntity::Vault(_) => &mut []` in
        # slots_mut), so this reply is empty by design and the assertion below
        # uses the vault's own reward path instead.
        cjson=$(ctl container "$vx" "$vy" "$vz" 2>&1 || true)
        echo "$label: ctl container at $vx $vy $vz (literal brief vehicle): $cjson"
        rw=$(data_get "$vx" "$vy" "$vz" server_data.rewarded_players)
        case "$rw" in
            *'I;'*) echo "$label: vault at $vx $vy $vz already rewarded this player ($rw); skipping"; continue ;;
        esac
        cfg_key=$(data_get "$vx" "$vy" "$vz" config.key_item)
        echo "$label: vault at $vx $vy $vz config.key_item: $cfg_key"
        case "$cfg_key" in
            *"\"$key\""*) ;;
            *) fail "$label: vault at $vx $vy $vz expects key ${cfg_key:-unknown}, not $key" ;;
        esac
        # A vault rewards each player once and throws its stacks on the floor:
        # the arena vaults sit a few blocks apart, so clear leftovers first and
        # prove the box is empty, keeping this roll's entities its own.
        cleared=$(ctl command "kill @e[type=minecraft:item]" | jq -r '.chat | join("\n")')
        echo "$label: cleared item entities before the roll: $cleared"
        ctl wait 2 >/dev/null
        left=$(ctl entities 8 minecraft:item | jq -r '.entities | length' 2>/dev/null || echo unknown)
        echo "$label: item entities left within 8: $left"
        [ "$left" = 0 ] || fail "$label: $left item entities remain before the roll; the box is not clean"
        # Put the key in the held slot directly: `give` can land in the main
        # inventory once the hotbar fills (measured, run 50266096789:
        # "could not select minecraft:trial_key in the hotbar"), and
        # `select ITEM` only searches hotbar slots 1-9.
        key_put=$(ctl command "item replace entity @s hotbar.0 with $key" | jq -r '.chat | join("\n")')
        echo "$label: put the key in the held slot: $key_put"
        # The server writes the slot, the client hears of it a tick or two
        # later (measured, runs 50266096789/50283596804: select right after the
        # replace still read the previous key or null), so poll the held stack.
        held="none"
        for try in 1 2 3 4 5 6; do
            sel=$(ctl select 1 2>&1 || true)
            echo "$label: select hotbar 1 (try $try): $sel"
            held=$(printf '%s' "$sel" | jq -r '.held.item // "none"' 2>/dev/null || echo none)
            if [ "$held" = "$key" ]; then break; fi
            ctl wait 5 >/dev/null
        done
        if [ "$held" != "$key" ]; then
            echo "$label: the held item reads $held, not $key; trying the next vault"
            continue
        fi
        # The facing is a client read and may answer unloaded; the four
        # directions below cover every face anyway.
        facing=$(ctl block "$vx" "$vy" "$vz" 2>/dev/null | grep -oE 'facing=[a-z]+' | head -1 | cut -d= -f2 || true)
        case "$facing" in
            north) fx=0; fz=-1 ;;
            south) fx=0; fz=1 ;;
            east) fx=1; fz=0 ;;
            west) fx=-1; fz=0 ;;
            *) fx=1; fz=0 ;;
        esac
        echo "$label: vault at $vx $vy $vz faces ${facing:-unknown} (front offset $fx 0 $fz)"
        # Candidate order: carved pockets around the vault (the face a player's
        # use path reaches first, then the other three), then the natural cube
        # ordered same-chunk-first (a tp into an unloaded chunk snaps back).
        prio=""
        for pair in "$fx:$fz" "$(( -fx )):$(( -fz ))" "$fz:$(( -fx ))" "$(( -fz )):$fx"; do
            ux=${pair%%:*}; uz=${pair##*:}
            for dist in 1 2; do
                prio="$prio"F" $dist $((ux * dist)) $((uz * dist))"$'\n'
            done
        done
        ordered=$(while read -r kind a b c; do
            [ -n "$kind" ] || continue
            if [ $(( (vx + a) >> 4 )) -eq $(( vx >> 4 )) ] && [ $(( (vz + c) >> 4 )) -eq $(( vz >> 4 )) ]; then
                echo "0 $kind $a $b $c"
            else
                echo "1 $kind $a $b $c"
            fi
        done <<EOF
$cands
EOF
        )
        ordered=$(printf '%s\n' "$ordered" | sort -n -k1,1 -s | cut -d' ' -f2-)
        prio="$prio$ordered"$'\n'
        tried=0
        ok=0
        while read -r kind a b c; do
            [ -n "$kind" ] || continue
            if [ "$kind" = N ] && [ "$tried" -ge 8 ]; then break; fi
            case "$kind" in
                F) tx=$((vx + b)); ty=$vy; tz=$((vz + c)) ;;
                N) tx=$((vx + a)); ty=$((vy + b)); tz=$((vz + c)) ;;
                *) echo "$label: unknown stand-off record '$kind $a $b $c'; skipping"; continue ;;
            esac
            if [ "$kind" = F ]; then
                if cell_is_block_entity "$tx" "$ty" "$tz"; then
                    echo "$label: cell $tx $ty $tz holds a block entity; not carving it"
                    continue
                fi
                echo "$label: carving a two-high pocket at $tx $ty $tz (distance $a)"
                ctl command "setblock $tx $ty $tz air" >/dev/null 2>&1 || true
                ctl command "setblock $tx $((ty + 1)) $tz air" >/dev/null 2>&1 || true
                if ! cell_is_block_entity "$tx" $((ty - 1)) "$tz"; then
                    ctl command "setblock $tx $((ty - 1)) $tz minecraft:nether_bricks" >/dev/null 2>&1 || true
                fi
                ctl wait 2 >/dev/null
            else
                fid=$(block_loaded "$tx" $((ty - 1)) "$tz")
                case "$fid" in
                    ""|minecraft:air|minecraft:cave_air|minecraft:void_air) continue ;;
                esac
                feet=$(block_loaded "$tx" "$ty" "$tz")
                case "$feet" in
                    minecraft:air|minecraft:cave_air|minecraft:void_air) ;;
                    *) continue ;;
                esac
                head=$(block_loaded "$tx" $((ty + 1)) "$tz")
                case "$head" in
                    minecraft:air|minecraft:cave_air|minecraft:void_air) ;;
                    *) continue ;;
                esac
            fi
            tried=$((tried + 1))
            ctl tp "$tx" "$ty" "$tz" >/dev/null
            ctl wait 10 >/dev/null
            landed=$(ctl state 2>/dev/null | jq -r '.player.position | @tsv' 2>/dev/null || true)
            lx=$tx; ly=$ty; lz=$tz
            if [ -n "$landed" ]; then read -r lx ly lz <<< "$landed"; fi
            echo "$label: stand $tx $ty $tz -> landed $lx $ly $lz"
            in_reach=$(awk -v x="$lx" -v y="$ly" -v z="$lz" -v px="$vx" -v py="$vy" -v pz="$vz" 'BEGIN{
                dx=(px+0.5)-x; dy=(py+0.5)-(y+1.62); dz=(pz+0.5)-z;
                printf "%d", ((dx*dx+dy*dy+dz*dz) <= 25.0) }')
            if [ "$in_reach" != 1 ]; then
                echo "$label: tp to $tx $ty $tz landed at ${landed:-unknown}, out of reach of $vx $vy $vz; skipping this stand-off"
                continue
            fi
            st=""
            for try in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
                st_json=$(ctl block "$vx" "$vy" "$vz" 2>/dev/null || true)
                case "$st_json" in
                    *'"loaded":false'*) st="" ;;
                    *) st=$(printf '%s' "$st_json" | grep -oE 'vault_state=[a-z]+' | head -1 || true) ;;
                esac
                case "$st" in
                    vault_state=active|vault_state=unlocking|vault_state=ejecting) break ;;
                esac
                ctl wait 10 >/dev/null
            done
            echo "$label: vault at $vx $vy $vz state from stand-off $tx $ty $tz: ${st:-unreadable}"
            case "$st" in
                vault_state=active|vault_state=unlocking|vault_state=ejecting) ;;
                *)
                    echo "$label: vault at $vx $vy $vz is not active from $tx $ty $tz; trying the next stand-off"
                    continue ;;
            esac
            ctl look-at-block "$vx" "$vy" "$vz" >/dev/null 2>&1 || true
            out=$(ctl interact "$vx" "$vy" "$vz" 2>&1 || true)
            echo "$label: interact from stand $tx $ty $tz (offset $a $b $c): $out"
            ctl wait 3 >/dev/null
            ej=$(data_get "$vx" "$vy" "$vz" server_data.items_to_eject)
            echo "$label: server_data.items_to_eject right after the key: $ej"
            case "$ej" in
                *'id:'*) ;;
                *) echo "$label: the vault took no key from $tx $ty $tz; trying the next stand-off"; continue ;;
            esac
            ids=$(printf '%s' "$ej" | grep -oE 'id: "[a-z0-9_:]+"' | sed 's/id: //; s/"//g' | sort -u | tr '\n' ' ')
            echo "$label: rolled stacks in server_data.items_to_eject: $ids"
            seen="$ids"
            for try in $(seq 1 60); do
                ents=$(ctl entities 8 minecraft:item | jq -r '.entities[]? | select(.kind=="item") | .item.item' 2>/dev/null || true)
                if [ -n "$ents" ]; then seen="$seen $ents"; fi
                ej_now=$(data_get "$vx" "$vy" "$vz" server_data.items_to_eject)
                case "$ej_now" in
                    *'id:'*) ;;
                    *) if [ -n "$ents" ]; then break; fi ;;
                esac
                ctl wait 10 >/dev/null
            done
            ROLLED_POS="$vx $vy $vz"
            ROLLED_ITEMS=$(printf '%s\n' $seen | sort -u | tr '\n' ' ')
            echo "$label: ejected item ids collected: $ROLLED_ITEMS"
            for entry in $ROLLED_ITEMS; do
                case " $union " in
                    *" $entry "*) ;;
                    *) fail "$label: item $entry is outside the carried union ($union)" ;;
                esac
            done
            ok=1
            break
        done <<EOF_STAND
$prio
EOF_STAND
        if [ "$ok" = 1 ]; then break; fi
    done <<EOF_POS
$positions
EOF_POS
    [ "$ok" = 1 ] || fail "$label: no placed vault carrying $table could be opened and rolled"
}

# loot_table_roll <label> <LootTable id> <union>
# Rolls a carried loot table through the game's `/loot give` command and
# asserts the rolled stacks are non-empty and wholly inside <union>. Used when
# no carried template can carry the table (measured: every large_arena vault is
# normal, so no placed vault can name large_arena/main_ominous): /loot runs the
# same carried table data through the game's loot engine. Sets LOOTED_ITEMS.
LOOTED_ITEMS=""
loot_table_roll() {
    local label=$1 table=$2 union=$3
    local items entry try left
    ctl command "clear @s" >/dev/null 2>&1 || true
    left=""
    for try in 1 2 3 4 5 6; do
        ctl wait 2 >/dev/null
        left=$(inv_counts | awk '{print $1}' | sort -u)
        [ -z "$left" ] && break
    done
    [ -z "$left" ] || fail "$label: the inventory still holds $left after clear"
    echo "$label: rolling $table with /loot give"
    ctl command "loot give @s loot $table" | jq -r '.chat | join("\n")' || true
    # The server writes the inventory; the client copy lags a tick or two
    # (the same lag measured on `give` in the trial legs), so poll for it.
    items=""
    for try in 1 2 3 4 5 6; do
        ctl wait 5 >/dev/null
        items=$(inv_counts | awk '{print $1}' | sort -u)
        [ -n "$items" ] && break
    done
    echo "$label: inventory item ids after the roll (try $try): $(printf '%s' "$items" | tr '\n' ' ')"
    [ -n "$items" ] || fail "$label: /loot gave nothing for $table"
    for entry in $items; do
        case " $union " in
            *" $entry "*) ;;
            *) fail "$label: item $entry is outside the carried union ($union)" ;;
        esac
    done
    LOOTED_ITEMS=$(printf '%s\n' $items | tr '\n' ' ')
}

# --- slice 26: trial-spawner reward helpers --------------------------------
# The pin's trial spawner (crates/horizon-client/src/mobs/trial_spawner.rs)
# detects only non-creative players (NO_CREATIVE_PLAYERS), spawns its waves
# while one stands in range with line of sight, and ejects its config's
# loot_tables_to_eject 40 ticks after the last tracked mob is gone. These
# helpers drive one placed arena spawner at a time.

# trial_state_at <x> <y> <z>: "<trial_spawner_state> <ominous>" from the
# block's properties, or "" when the position is not loaded.
trial_state_at() {
    local reply st om
    reply=$(ctl block "$1" "$2" "$3" 2>/dev/null || true)
    case "$reply" in
        *'"loaded":false'*) echo ""; return 0 ;;
    esac
    st=$(printf '%s' "$reply" | grep -oE 'trial_spawner_state=[a-z_]+' | head -1 | cut -d= -f2 || true)
    om=$(printf '%s' "$reply" | grep -oE 'ominous=(true|false)' | head -1 | cut -d= -f2 || true)
    echo "${st:-unknown} ${om:-unknown}"
}

# trial_positions_naming <positions text> <config key> <loot table id>: the
# spawner positions whose config names the carried table.
trial_positions_naming() {
    local positions=$1 key=$2 loot=$3 x y z v
    while read -r x y z; do
        [ -n "$x" ] || continue
        ctl tp $((x + 2)) $((y + 1)) "$z" >/dev/null
        ctl wait 5 >/dev/null
        v=$(data_get "$x" "$y" "$z" "$key")
        case "$v" in
            *"$loot"*) echo "$x $y $z" ;;
        esac
    done <<EOF
$positions
EOF
}

# hold_tp <x> <y> <z>: teleport until the position sticks. A tp to a chunk the
# client has not loaded (or, in survival, a long jump the server refuses) snaps
# back to the last loaded position (measured: 250 blocks back to the other
# arena in the slice-26 runs); retrying lets the chunk load settle. Echoes the
# landed position; returns 1 when it never held within a few blocks.
hold_tp() {
    local x=$1 y=$2 z=$3 try lx ly lz
    for try in 1 2 3 4 5 6 7 8 9 10; do
        if [ "$try" -le 4 ]; then
            ctl tp "$x" "$y" "$z" >/dev/null
        else
            # The vanilla command path as the fallback: some long jumps are
            # refused for the direct move but accepted by the server command.
            ctl command "tp @s $x $y $z" >/dev/null 2>&1 || true
        fi
        ctl wait 10 >/dev/null
        lx= ly= lz=
        read -r lx ly lz <<< "$(ctl state 2>/dev/null | jq -r '.player.block_pos | @tsv' 2>/dev/null || true)" || true
        if [ -n "$lx" ] && [ $(((lx - x) * (lx - x) + (ly - y) * (ly - y) + (lz - z) * (lz - z))) -le 16 ]; then
            echo "tp to $x $y $z held at $lx $ly $lz after $try attempt(s)"
            return 0
        fi
        echo "tp to $x $y $z did not hold (at ${lx:-?} ${ly:-?} ${lz:-?}), retry $try"
    done
    return 1
}

# trial_step_away <x> <y> <z>: move the player a few blocks off the spawner so
# the ejected stacks are not picked up; a cell with air feet+head is preferred.
trial_step_away() {
    local x=$1 y=$2 z=$3 off ox oy oz tx ty tz feet head
    for off in "4 0 0" "-4 0 0" "0 0 4" "0 0 -4" "4 1 0" "-4 1 0" "0 1 4" "0 1 -4"; do
        read -r ox oy oz <<< "$off"
        tx=$((x + ox)); ty=$((y + oy)); tz=$((z + oz))
        feet=$(block_loaded "$tx" "$ty" "$tz")
        case "$feet" in minecraft:air|minecraft:cave_air|minecraft:void_air) ;; *) continue ;; esac
        head=$(block_loaded "$tx" $((ty + 1)) "$tz")
        case "$head" in minecraft:air|minecraft:cave_air|minecraft:void_air) ;; *) continue ;; esac
        ctl tp "$tx" "$ty" "$tz" >/dev/null
        echo "stepped away to $tx $ty $tz for the reward ejection"
        return 0
    done
    echo "no air cell 4 blocks off the spawner; staying at the stand cell"
}

# trial_carve <x> <y> <z>: last resort when an active spawner adds no mob for
# 30 rounds: open a 5x4x5 air chamber around it (a player would mine the room
# open), keeping the spawner and every block entity, and lay a floor.
trial_carve() {
    local x=$1 y=$2 z=$3 ox oy oz tx ty tz
    for ox in -2 -1 0 1 2; do
        for oy in -1 0 1 2; do
            for oz in -2 -1 0 1 2; do
                [ "$ox" = 0 ] && [ "$oy" = 0 ] && [ "$oz" = 0 ] && continue
                tx=$((x + ox)); ty=$((y + oy)); tz=$((z + oz))
                if cell_is_block_entity "$tx" "$ty" "$tz"; then continue; fi
                ctl command "setblock $tx $ty $tz air" >/dev/null 2>&1 || true
            done
        done
    done
    ctl command "fill $((x - 2)) $((y - 2)) $((z - 2)) $((x + 2)) $((y - 2)) $((z + 2)) minecraft:nether_bricks replace minecraft:air" >/dev/null 2>&1 || true
}

# trial_stand_cell <label> <x> <y> <z> <0|1>: try stand cells around the
# spawner until the block reads active (and ominous when 1) with the player
# registered; the state transition is the oracle for detection + line of
# sight. Sets TRIAL_STAND.
TRIAL_STAND=""
trial_stand_cell() {
    local label=$1 x=$2 y=$3 z=$4 want=$5 offs ox oy oz tx ty tz feet head st om rp try landed lx ly lz dx dy dz tries=0 skips=0
    TRIAL_STAND=""
    # The caller has already brought the player next to the spawner
    # (trial_run: a verified tp in creative, then survival): ctl block is a
    # client read, and a chunk the client never loaded answers "loaded":false.
    # Candidate cells: air for feet and head; the floor is not required --
    # the player may fall to it, and the landed position is checked against
    # the spawner's 14-block detection range afterwards.
    offs=$(for oy in 0 1 -1 2; do
        for ox in -4 -3 -2 -1 0 1 2 3 4; do
            for oz in -4 -3 -2 -1 0 1 2 3 4; do
                [ "$ox" = 0 ] && [ "$oz" = 0 ] && continue
                d=$((ox * ox + oz * oz + oy * oy * 4))
                [ "$d" -le 20 ] || continue
                printf '%s %s %s\n' "$ox" "$oy" "$oz"
            done
        done
    done | awk '{ d=$1*$1+$3*$3+4*$2*$2; printf "%d %s %s %s\n", d, $1, $2, $3 }' | sort -n -k1,1 | cut -d' ' -f2-)
    # One triple per line: read them line-wise (an unquoted `for` would split
    # each triple into words and pair them with stale values).
    while read -r ox oy oz; do
        [ "$tries" -lt 60 ] || break
        tx=$((x + ox)); ty=$((y + oy)); tz=$((z + oz))
        feet=$(block_loaded "$tx" "$ty" "$tz")
        case "$feet" in
            minecraft:air|minecraft:cave_air|minecraft:void_air) ;;
            *)
                skips=$((skips + 1))
                [ "$skips" -le 8 ] && echo "$label: stand $tx $ty $tz ($ox $oy $oz): feet cell is ${feet:-unloaded}, skipping"
                continue ;;
        esac
        head=$(block_loaded "$tx" $((ty + 1)) "$tz")
        case "$head" in
            minecraft:air|minecraft:cave_air|minecraft:void_air) ;;
            *)
                skips=$((skips + 1))
                [ "$skips" -le 8 ] && echo "$label: stand $tx $ty $tz ($ox $oy $oz): head cell is ${head:-unloaded}, skipping"
                continue ;;
        esac
        tries=$((tries + 1))
        ctl tp "$tx" "$ty" "$tz" >/dev/null
        ctl wait 20 >/dev/null
        lx=$tx ly=$ty lz=$tz
        landed=$(ctl state 2>/dev/null | jq -r '.player.block_pos | @tsv' 2>/dev/null || true)
        if [ -n "$landed" ]; then read -r lx ly lz <<< "$landed"; fi
        dx=$((lx - x)); dy=$((ly - y)); dz=$((lz - z))
        if [ $((dx * dx + dy * dy + dz * dz)) -gt 169 ]; then
            echo "$label: stand $tx $ty $tz landed at $lx $ly $lz, beyond 13 of the spawner; skipping"
            continue
        fi
        echo "$label: stand $tx $ty $tz ($ox $oy $oz) -> landed $lx $ly $lz"
        for try in 1 2 3 4; do
            st=unknown om=unknown rp=""
            read -r st om <<< "$(trial_state_at "$x" "$y" "$z")" || true
            rp=$(data_get "$x" "$y" "$z" registered_players)
            echo "$label: state $st ominous $om registered_players: $rp"
            # active alone is not proof: a template spawner can start active.
            # The player must be registered too, or the reward path would
            # close its shutter with no reward when the waves end.
            if [ "$st" = active ] && { [ "$want" = 0 ] || [ "$om" = true ]; } \
                && printf '%s' "$rp" | grep -q 'I;'; then
                TRIAL_STAND="$lx $ly $lz"
                return 0
            fi
            ctl wait 20 >/dev/null
        done
    done <<EOF
$offs
EOF
    return 1
}

# trial_fight <label> <x> <y> <z>: kills the spawner's wave mobs until it
# leaves active for the reward states. ctl hunt (walk + hit, collects drops)
# first; a bounded /kill only for a mob the walker could not reach, counted
# and logged. Clears the mob drops and steps away before the ejection.
trial_fight() {
    local label=$1 x=$2 y=$3 z=$4 round st om etab rp mobs mid ty picked=0 cmd_killed=0 idle=0 prepped=0
    for round in $(seq 1 150); do
        st=unknown om=unknown
        read -r st om <<< "$(trial_state_at "$x" "$y" "$z")" || true
        # A hunt can walk the player away from the spawner; come back so the
        # next mob list (radius 16 around the player) still sees the waves.
        if [ -n "$TRIAL_STAND" ]; then ctl tp $TRIAL_STAND >/dev/null 2>&1 || true; fi
        case "$st" in
            waiting_for_reward_ejection)
                if [ "$prepped" = 0 ]; then
                    prepped=1
                    # Server truth, not the client block state (which lags):
                    # ejecting_loot_table is set exactly when the eject ran.
                    etab=$(data_get "$x" "$y" "$z" ejecting_loot_table)
                    rp=$(data_get "$x" "$y" "$z" registered_players)
                    echo "$label: wave done (state $st after $picked player kills + $cmd_killed command kills); ejecting_loot_table: $etab; registered_players: $rp"
                    case "$etab" in
                        *mns:*)
                            echo "$label: the eject already ran, so no cleanup and no step-away: the reward is on the ground or already in the inventory"
                            ctl wait 10 >/dev/null
                            return 0
                            ;;
                        *)
                            if ! printf '%s' "$rp" | grep -q 'I;'; then
                                echo "$label: no registered player at the reward state (server truth), so no eject can happen; abandoning this spawner"
                                return 2
                            fi
                            # Safe window: the reward cannot exist yet (40 ticks away).
                            # Remove leftovers (their loot lands a tick or two later) and
                            # clear the drops twice; the inventory is NOT cleared here --
                            # a stack the player already picked up must survive.
                            ctl command "kill @e[type=!player,distance=..32]" >/dev/null 2>&1 || true
                            ctl wait 5 >/dev/null
                            ctl command "kill @e[type=minecraft:item,distance=..64]" >/dev/null 2>&1 || true
                            trial_step_away "$x" "$y" "$z"
                            # No second clear: with mob_drops off nothing can drop
                            # after it, and a second clear 10 ticks later could land
                            # after the eject and delete the reward.
                            ;;
                    esac
                fi
                # From here on, stay put: hunting a leftover mob walked the
                # player past the spawner while it ejected (measured run
                # 50529161958: the reward was never seen on the ground).
                ctl wait 10 >/dev/null
                continue
                ;;
            ejecting_reward|cooldown)
                echo "$label: the spawner left active (state $st) after $picked player kills + $cmd_killed command kills"
                [ "$prepped" = 1 ] || trial_step_away "$x" "$y" "$z"
                return 0
                ;;
        esac
        mobs=$(ctl entities 16 2>/dev/null | jq -r --argjson sx "$x" --argjson sy "$y" --argjson sz "$z" '(.entities // [])[] | select(.kind=="mob") | select((((.pos[0]-$sx)*(.pos[0]-$sx)) + ((.pos[1]-$sy)*(.pos[1]-$sy)) + ((.pos[2]-$sz)*(.pos[2]-$sz))) <= 144) | "\(.id) \(.type)"' 2>/dev/null || true)
        if [ $((round % 10)) = 0 ]; then
            echo "$label: round $round state $st ominous $om mobs near: $(printf '%s\n' $mobs | grep -c . || true) total_mobs_spawned: $(data_get "$x" "$y" "$z" total_mobs_spawned)"
        fi
        if [ -z "$mobs" ]; then
            idle=$((idle + 1))
            if [ "$idle" -ge 30 ] && [ "$st" = active ]; then
                echo "$label: 30 rounds with no mob near the spawner while active; carving a chamber (last resort, recorded)"
                trial_carve "$x" "$y" "$z"
                idle=0
            fi
            ctl wait 10 >/dev/null
            continue
        fi
        idle=0
        while read -r mid ty; do
            [ -n "$mid" ] || continue
            echo "$label: wave mob $mid $ty"
            if ctl hunt "$mid" --timeout 6 >/dev/null 2>&1; then
                picked=$((picked + 1))
            else
                echo "$label: hunt of $mid failed; trying one attack"
                if ctl attack "$mid" >/dev/null 2>&1; then
                    picked=$((picked + 1))
                else
                    echo "$label: attack of $mid failed too; removing it with the game's /kill (recorded)"
                    ctl command "kill @e[type=$ty,distance=..24]" >/dev/null 2>&1 || true
                    cmd_killed=$((cmd_killed + 1))
                fi
            fi
            # Read the spawner right after every kill: the reward state lasts
            # 40 ticks, and a long hunt can span it -- the clear must run while
            # the state is still waiting_for_reward_ejection, before the eject.
            st=unknown om=unknown
            read -r st om <<< "$(trial_state_at "$x" "$y" "$z")" || true
            [ "$st" = active ] || break
        done <<EOF
$mobs
EOF
        ctl wait 10 >/dev/null
    done
    return 1
}

# trial_reward <label> <x> <y> <z> <union> <table>: collects the ejected item
# ids until the spawner cools down; asserts non-empty and wholly in the union.
# Two channels: item entities near the spawner, and (when those miss) the
# inventory delta after walking onto the spawner and collecting.
TRIAL_ITEMS=""
inv_counts() { ctl inventory 2>/dev/null | jq -r '(.counts // {}) | to_entries[] | "\(.key) \(.value)"' 2>/dev/null | sort || true; }
trial_reward() {
    local label=$1 x=$2 y=$3 z=$4 union=$5 extra=$6 table=$7 st om ids entry try seen="" settled=0 after picked strict_hit=0 bedata
    for try in $(seq 1 80); do
        st=unknown om=unknown
        read -r st om <<< "$(trial_state_at "$x" "$y" "$z")" || true
        ids=$(ctl entities 12 minecraft:item 2>/dev/null | jq -r --argjson sx "$x" --argjson sy "$y" --argjson sz "$z" '.entities[]? | select(.kind=="item") | select((((.pos[0]-$sx)*(.pos[0]-$sx)) + ((.pos[1]-$sy)*(.pos[1]-$sy)) + ((.pos[2]-$sz)*(.pos[2]-$sz))) <= 36) | .item.item' 2>/dev/null || true)
        [ -n "$ids" ] && seen="$seen $ids"
        [ -n "$ids" ] && echo "$label: poll $try state $st items near the spawner: $ids"
        [ -z "$ids" ] \
            && echo "$label: poll $try state $st no item within 6; items within 12: $(ctl entities 12 minecraft:item 2>/dev/null | jq -r '[.entities[]? | select(.kind=="item") | "\(.item.item)@\(.pos|map(floor)|join(","))"] | join(" ")' 2>/dev/null || true)"
        # Keep polling for a settling window after the state leaves
        # ejecting_reward: the block state syncs before the spawned item
        # entities reach the client (measured 2026-12-19: a mob-drop bone
        # was seen and the loop broke before the reward stacks appeared).
        case "$st" in
            cooldown|waiting_for_players|inactive)
                settled=$((settled + 1))
                [ "$settled" -ge 8 ] && break ;;
            *) settled=0 ;;
        esac
        ctl wait 10 >/dev/null
    done
    # Second channel: the ejected stacks may land out of the box (a hole under
    # the spawner) or be picked up on the way. Walk onto the spawner, collect,
    # and read the inventory: the reward channel cleared it before the eject,
    # so any item of the table's union there is the reward.
    hold_tp "$x" $((y + 2)) "$z" >/dev/null 2>&1 || true
    ctl collect 8 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    after=$(inv_counts)
    picked=$(printf '%s\n' "$after" | awk '{print $1}' | while read -r id; do
        case " $union " in *" $id "*) echo "$id" ;; esac
    done | tr '\n' ' ')
    echo "$label: inventory after collecting (union items): ${picked:-none}; full inventory: $(printf '%s' "$after" | tr '\n' ' ')"
    seen="$seen $picked"
    TRIAL_ITEMS=$(printf '%s\n' $seen | sort -u | tr '\n' ' ' | sed 's/ $//')
    echo "$label: ejected item ids collected (ground + inventory): ${TRIAL_ITEMS:-none} (state $st)"
    if [ -z "$TRIAL_ITEMS" ]; then
        bedata=$(data_get "$x" "$y" "$z")
        echo "$label: the spawner's block data at the failure: $bedata"
        fail "$label: the trial spawner ejected nothing for $table (state $st); the reward path did not run"
    fi
    for entry in $TRIAL_ITEMS; do
        case " $union " in
            *" $entry "*) strict_hit=$((strict_hit + 1)); continue ;;
        esac
        case " $extra " in
            *" $entry "*) echo "$label: item $entry is from the allowed side table, not the carried union"; continue ;;
        esac
        fail "$label: ejected item $entry is outside the carried $table union ($union) and the allowed side table ($extra)"
    done
    [ "$strict_hit" -ge 1 ] || fail "$label: no ejected item came from the carried $table union ($union); got: $TRIAL_ITEMS"
    # Keep the next leg's box clean: the ejected stacks stay on the ground.
    ctl command "kill @e[type=minecraft:item,distance=..64]" >/dev/null 2>&1 || true
}

# trial_run <label> <positions> <config key> <table> <union> <0|1>: tries each
# candidate spawner until one completes config readback + activation + waves +
# reward. Sets TRIAL_POS and TRIAL_ITEMS.
TRIAL_USED=""
trial_run() {
    local label=$1 positions=$2 key=$3 table=$4 union=$5 extra=$6 want=$7 x y z cfg
    [ -n "$positions" ] || fail "$label: no placed trial spawner names $table in its $key (the carried inline config is missing)"
    while read -r x y z; do
        [ -n "$x" ] || continue
        case " $TRIAL_USED " in *" $x $y $z "*) continue ;; esac
        echo "$label: trying the placed trial spawner at $x $y $z"
        cfg=$(data_get "$x" "$y" "$z" "$key")
        echo "$label: $x $y $z $key: $cfg"
        case "$cfg" in
            *"$table"*) ;;
            *) echo "$label: $x $y $z does not name $table; skipping"; TRIAL_USED="$TRIAL_USED $x $y $z"; continue ;;
        esac
        # Approach in creative (a long tp is refused in survival, measured in
        # the slice-26 runs: it snapped back to the other arena), then switch
        # to survival only for the fight: the spawner ignores creative players.
        ctl command "gamemode creative" >/dev/null 2>&1 || true
        if ! hold_tp $((x + 2)) $((y + 1)) "$z"; then
            echo "$label: could not hold a teleport near $x $y $z; trying the next one"
            TRIAL_USED="$TRIAL_USED $x $y $z"
            continue
        fi
        ctl command "gamemode survival" >/dev/null
        # A clean inventory at the start of the wave: the reward channel reads
        # it, so nothing from an earlier leg may be in it.
        ctl command "clear @s" >/dev/null 2>&1 || true
        ctl command "item replace entity @s hotbar.0 with minecraft:netherite_sword" >/dev/null 2>&1 || true
        ctl select 1 >/dev/null 2>&1 || true
        if trial_stand_cell "$label" "$x" "$y" "$z" "$want" \
            && trial_fight "$label" "$x" "$y" "$z"; then
            trial_reward "$label" "$x" "$y" "$z" "$union" "$extra" "$table"
            ctl command "gamemode creative" >/dev/null 2>&1 || true
            TRIAL_POS="$x $y $z"
            TRIAL_USED="$TRIAL_USED $x $y $z"
            return 0
        fi
        ctl command "gamemode creative" >/dev/null 2>&1 || true
        echo "$label: the spawner at $x $y $z did not complete a wave cycle; trying the next one"
        TRIAL_USED="$TRIAL_USED $x $y $z"
    done <<EOF
$positions
EOF
    fail "$label: no placed trial spawner could run a full wave cycle and eject $table"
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
# Slice-7 sweep-2 sites sit further east (giant_skull ~2176,
# nether_wart_farm ~2432, train ~2752 with fallbacks to ~3136); load the
# same <=256-chunk tiles the slice-7 probes used (plus the train
# fallback tile past 3008, probe-train2-slice7.log).
for area in "2048 -128 2368 0" "2048 0 2368 128" "2368 -128 2688 0" "2368 0 2688 128" "2688 -128 3008 0" "2688 0 3008 128" "3008 -128 3328 0" "3008 0 3328 128"; do
    FORCELOAD_SWEEP2=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP2"
    echo "$FORCELOAD_SWEEP2" | grep -q 'force loaded' || fail "the sweep-2 sites ($area) were not force-loaded"
done
# Slice-8 sweep-3 sites sit further east of x=3328 (grave_yard ~3456,
# medium_crimson_fungus ~3712, sandy_skull ~4544); load the same
# <=256-chunk tiles the slice-8 probes used.
for area in "3328 -128 3648 0" "3328 0 3648 128" "3648 -128 3968 0" "3648 0 3968 128" "3968 -128 4288 0" "3968 0 4288 128" "4288 -128 4608 0" "4288 0 4608 128"; do
    FORCELOAD_SWEEP3=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP3"
    echo "$FORCELOAD_SWEEP3" | grep -q 'force loaded' || fail "the sweep-3 sites ($area) were not force-loaded"
done
# Slice-9 sweep-4 sites sit further east of x=4608
# (medium_crimson_fungus_2 ~4672, medium_warped_fungus ~4992,
# crimson_forge ~5312); load the same <=256-chunk tiles the slice-9
# probe used.
for area in "4608 -128 4928 0" "4608 0 4928 128" "4928 -128 5248 0" "4928 0 5248 128" "5248 -128 5568 0" "5248 0 5568 128" "5568 -128 5888 0" "5568 0 5888 128"; do
    FORCELOAD_SWEEP4=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP4"
    echo "$FORCELOAD_SWEEP4" | grep -q 'force loaded' || fail "the sweep-4 sites ($area) were not force-loaded"
done
# Slice-10 sweep-5 sites sit further east of x=5888 (medium_warped_fungus_2
# ~7360,0, warped_pool ~7616,64, soul_fire ~8384,-128; the 5888..7168 band
# is ocean at this seed, probe-sweep5b-slice10.log); load <=256-chunk tiles
# covering the measured low-land candidates.
for area in "7168 -128 7488 0" "7168 0 7488 128" "7488 -128 7808 0" "7488 0 7808 128" "7808 -256 8128 -128" "7808 -128 8128 0" "7808 0 8128 128" "8128 -256 8448 -128" "8128 -128 8448 0" "8128 0 8448 128"; do
    FORCELOAD_SWEEP5=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP5"
    echo "$FORCELOAD_SWEEP5" | grep -q 'force loaded' || fail "the sweep-5 sites ($area) were not force-loaded"
done
# Slice-11 sweep-6 sites sit further east of x=8448 (medium_crimson_well
# ~9216,0, medium_warped_well ~9728,0, smoking_shrine ~9984,0; the
# probe's measured low sites); load <=256-chunk tiles covering them.
for area in "8768 -128 9088 0" "8768 0 9088 128" "9088 -128 9408 0" "9088 0 9408 128" "9408 -128 9728 0" "9408 0 9728 128" "9728 -128 10048 0" "9728 0 10048 128" "10048 -128 10368 0" "10048 0 10368 128"; do
    FORCELOAD_SWEEP6=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP6"
    echo "$FORCELOAD_SWEEP6" | grep -q 'force loaded' || fail "the sweep-6 sites ($area) were not force-loaded"
done
# Slice-12 sweep-7 sites sit further east of x=10368 (large_blackstone_walls
# ~10496,128, crimson_lava_well ~10752,-64, warped_dome ~11264,-64; the
# probe's measured low sites with centre+chunk+7 gated); load <=256-chunk
# tiles covering them and the fallbacks.
for area in "10368 -128 10688 0" "10368 0 10688 128" "10368 128 10688 256" "10688 -128 11008 0" "10688 0 11008 128" "10688 128 11008 256" "11008 -128 11328 0" "11008 0 11328 128" "11008 128 11328 256" "11328 -128 11648 0" "11328 0 11648 128" "11328 128 11648 256" "11648 -128 11968 0" "11648 0 11968 128" "11648 128 11968 256" "11968 -128 12288 0" "11968 0 12288 128" "11968 128 12288 256" "12288 -128 12608 0" "12288 0 12608 128" "12288 128 12608 256" "12608 -128 12928 0" "12608 0 12928 128" "12608 128 12928 256" "12928 -128 13248 0" "12928 0 13248 128" "12928 128 13248 256" "13248 -128 13568 0" "13248 0 13568 128" "13248 128 13568 256"; do
    FORCELOAD_SWEEP7=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP7"
    echo "$FORCELOAD_SWEEP7" | grep -q 'force loaded' || fail "the sweep-7 sites ($area) were not force-loaded"
done
# Slice-13 sweep-8 sites sit further east of x=13568 (large_nether_brick
# ~13696,-128, circle_nether_brick ~13824,64, lava_pool ~14208,-128; the
# probe's measured low sites with centre+chunk+7 gated); load <=256-chunk
# tiles covering them and the fallbacks.
for area in "13568 -256 13888 -128" "13568 -128 13888 0" "13568 0 13888 128" "13568 128 13888 256" "13888 -256 14208 -128" "13888 -128 14208 0" "13888 0 14208 128" "13888 128 14208 256" "14208 -256 14528 -128" "14208 -128 14528 0" "14208 0 14528 128" "14208 128 14528 256"; do
    FORCELOAD_SWEEP8=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP8"
    echo "$FORCELOAD_SWEEP8" | grep -q 'force loaded' || fail "the sweep-8 sites ($area) were not force-loaded"
done
# Slice-14 sweep-9 sites sit further east of x=16768 (ruined_portal
# ~16896,128, circle_blackstone/small_nether_brick ~17152,-64; the
# probe's measured low sites with centre+chunk+7 gated); load <=256-chunk
# tiles covering them and the fallbacks.
for area in "16768 -256 17088 -128" "16768 -128 17088 0" "16768 0 17088 128" "16768 128 17088 256" "17088 -256 17408 -128" "17088 -128 17408 0" "17088 0 17408 128" "17088 128 17408 256" "17408 -256 17728 -128" "17408 -128 17728 0" "17408 0 17728 128" "17408 128 17728 256" "17728 -256 18048 -128" "17728 -128 18048 0" "17728 0 18048 128" "17728 128 18048 256"; do
    FORCELOAD_SWEEP9=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP9"
    echo "$FORCELOAD_SWEEP9" | grep -q 'force loaded' || fail "the sweep-9 sites ($area) were not force-loaded"
done
# Slice-15 sweep-10 sites sit further east of x=18048 (leafy_rubble
# ~18304,64, bridge_1 ~18432,128, medium_blackstone ~18688,-64; the
# probe's measured low sites with centre+chunk+7 gated); load <=256-chunk
# tiles covering them and the fallbacks.
for area in "18048 -256 18368 -128" "18048 -128 18368 0" "18048 0 18368 128" "18048 128 18368 256" "18368 -256 18688 -128" "18368 -128 18688 0" "18368 0 18688 128" "18368 128 18688 256" "18688 -256 19008 -128" "18688 -128 19008 0" "18688 0 19008 128" "18688 128 19008 256"; do
    FORCELOAD_SWEEP10=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP10"
    echo "$FORCELOAD_SWEEP10" | grep -q 'force loaded' || fail "the sweep-10 sites ($area) were not force-loaded"
done
# Slice-16 sweep-11 sites sit further east of x=19008 (bridge_2
# ~19200,0, large_blackstone_pillars ~19200,-64, bridge_3 ~20224,64; the
# probe's measured low sites with centre+chunk+7 gated); load <=256-chunk
# tiles covering them and the fallbacks.
for area in "19008 -256 19328 -128" "19008 -128 19328 0" "19008 0 19328 128" "19008 128 19328 256" "19328 -256 19648 -128" "19328 -128 19648 0" "19328 0 19648 128" "19328 128 19648 256" "19648 -256 19968 -128" "19648 -128 19968 0" "19648 0 19968 128" "19648 128 19968 256" "19968 -256 20288 -128" "19968 -128 20288 0" "19968 0 20288 128" "19968 128 20288 256" "20288 -256 20608 -128" "20288 -128 20608 0" "20288 0 20608 128" "20288 128 20608 256"; do
    FORCELOAD_SWEEP11=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP11"
    echo "$FORCELOAD_SWEEP11" | grep -q 'force loaded' || fail "the sweep-11 sites ($area) were not force-loaded"
done
# Slice-17 sweep-12 sites sit further east of x=20608 (bridge_6
# ~22592,64, bridge_5 ~22976,0, bridge_4 ~23104,128; the probe's measured
# low sites with centre+chunk+7 gated); load <=256-chunk tiles covering
# them and the fallbacks, as the probe did.
for area in "20608 -256 20928 -128" "20608 -128 20928 0" "20608 0 20928 128" "20608 128 20928 256" "20928 -256 21248 -128" "20928 -128 21248 0" "20928 0 21248 128" "20928 128 21248 256" "21248 -256 21568 -128" "21248 -128 21568 0" "21248 0 21568 128" "21248 128 21568 256" "21568 -256 21888 -128" "21568 -128 21888 0" "21568 0 21888 128" "21568 128 21888 256" "21888 -256 22208 -128" "21888 -128 22208 0" "21888 0 22208 128" "21888 128 22208 256" "22208 -256 22528 -128" "22208 -128 22528 0" "22208 0 22528 128" "22208 128 22528 256" "22528 -256 22848 -128" "22528 -128 22848 0" "22528 0 22848 128" "22528 128 22848 256" "22848 -256 23168 -128" "22848 -128 23168 0" "22848 0 23168 128" "22848 128 23168 256" "23168 -256 23488 -128" "23168 -128 23488 0" "23168 0 23488 128" "23168 128 23488 256" "23488 -256 23808 -128" "23488 -128 23808 0" "23488 0 23808 128" "23488 128 23808 256" "23808 -256 24128 -128" "23808 -128 24128 0" "23808 0 24128 128" "23808 128 24128 256"; do
    FORCELOAD_SWEEP12=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
    echo "$FORCELOAD_SWEEP12"
    echo "$FORCELOAD_SWEEP12" | grep -q 'force loaded' || fail "the sweep-12 sites ($area) were not force-loaded"
done
# Slice-18 sweep-13 sites sit further east of x=24128 (large_house_1
# ~24192,0, nether_tower ~27136,64, medium_house_2 ~27264,-128; the probe's
# measured low sites with centre+chunk+7 gated); load <=256-chunk tiles
# covering them and the first fallbacks (the probe covered 24128..28288;
# the e2e loads the accepted-site columns only, as in slices 14/15 — the
# first full-tile attempt timed out in the ctl shim under load after the
# 24768 column, kept as slice18-modded-prefix.log).
for x0 in 24128 24448 27008 27328; do
    for z0 in -256 -128 0 128; do
        area="$x0 $z0 $((x0 + 320)) $((z0 + 128))"
        FORCELOAD_SWEEP13=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
        echo "$FORCELOAD_SWEEP13"
        echo "$FORCELOAD_SWEEP13" | grep -q 'force loaded' || fail "the sweep-13 sites ($area) were not force-loaded"
    done
done
# Slice-19 sweep-14 sites sit further east of x=28288 (very_small_blackstone
# ~28480,64, _2 ~28736,128, _3 ~29120,64, _4/nether_brick ~29632,0,
# nether_brick_2/_3 ~30016,128; the probe's measured low sites with
# centre+chunk+7 gated); load the accepted-site columns only, as in
# slice 18 (the probe covered 28288..30848).
for x0 in 28288 28608 28928 29248 29568 29888; do
    for z0 in -256 -128 0 128; do
        area="$x0 $z0 $((x0 + 320)) $((z0 + 128))"
        FORCELOAD_SWEEP14=$(ctl command "forceload add $area" | jq -r '.chat | join("\n")')
        echo "$FORCELOAD_SWEEP14"
        echo "$FORCELOAD_SWEEP14" | grep -q 'force loaded' || fail "the sweep-14 sites ($area) were not force-loaded"
    done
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
# BE7 runs before this leg and leaves the player at the dragon arena; ctl
# block reads the client's loaded chunks, so come back before reading.
hold_tp "$SHAFT_X" 60 "$SHAFT_Z" >/dev/null 2>&1 || ctl tp "$SHAFT_X" 60 "$SHAFT_Z" >/dev/null
ctl wait 20 >/dev/null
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

say "BE8. large_arena main_ominous: carrier census + the carried table rolled in game"
echo "expected union (carried table): mns:vaults/large_arena/main_ominous (14 items): $VAULT_LA_OMINOUS_UNION"
echo "template census (measured before playing, jar and package): every large_arena vault is normal (5 template files hold 10 vaults, ominous=false, config $EXPECTED_LARGE_VAULT_MAIN); no carried large_arena template holds an ominous vault, so the prescribed carrier (a placed vault naming $EXPECTED_LARGE_VAULT_OMINOUS) cannot exist in this world"
VAULT_LAO_POS=""
VAULT_LAO_ITEMS=""
if [ "$LARGE_VAULT_OMINOUS_MATCHES" -gt 0 ]; then
    roll_vault "BE8a large_arena main_ominous vault" "$EXPECTED_LARGE_VAULT_OMINOUS" "$VAULT_LA_OMINOUS_UNION" minecraft:ominous_trial_key "$LARGE_VAULTS"
    VAULT_LAO_POS=$ROLLED_POS VAULT_LAO_ITEMS=$ROLLED_ITEMS
else
    echo "BE8a: $LARGE_VAULT_OMINOUS_MATCHES placed vaults name $EXPECTED_LARGE_VAULT_OMINOUS (leg I census); the brief's vault carrier is absent: blocked(no-ominous-vault-template), the table is rolled through /loot below"
fi
loot_table_roll "BE8b large_arena main_ominous table" "$EXPECTED_LARGE_VAULT_OMINOUS" "$VAULT_LA_OMINOUS_UNION"
if [ ${SELFTEST} = structure ]; then
    fail "SELFTEST: the carried mns:vaults/large_arena/main_ominous table rolled non-empty items wholly inside its 14-item union ($LOOTED_ITEMS), so the assertion is alive (selftest, must fail) (selftest: must fail)"
fi

say "BE7. trial-spawner reward tables ejected in game (the 4 tables the carried configs name)"
echo "expected unions (carried tables, derived before playing: evidence/mns/repin-7ec3f5b/derivation-slice26.txt):"
echo "  mns:spawners/dragon_arena/trial_reward_key (5 items): $TRIAL_DA_NORMAL_UNION"
echo "  mns:spawners/dragon_arena/trial_reward_key_ominous (5 items): $TRIAL_DA_OMINOUS_UNION"
echo "  mns:spawners/large_arena/trial_reward_key (5 items): $TRIAL_LA_NORMAL_UNION"
echo "  mns:spawners/large_arena/trial_reward_key_ominous (5 items): $TRIAL_LA_OMINOUS_UNION"
echo "the 4 trial_reward_consumables[_ominous] tables are named by no carried file: recorded unrollable"
echo "pin mechanics: the trial spawner detects only NON-CREATIVE players (NO_CREATIVE_PLAYERS), spawns wave mobs while one stands in range with line of sight, and 40 ticks after the last tracked mob is gone ejects its loot_tables_to_eject, one roll per detected player every 30 ticks (crates/horizon-client/src/mobs/trial_spawner.rs DELAY_BEFORE_EJECT/TIME_BETWEEN_EJECTIONS)"
DA_NORMAL_TRIALS=$(trial_positions_naming "$TRIALS" normal_config "$EXPECTED_TRIAL_NORMAL")
DA_OMINOUS_TRIALS=$(trial_positions_naming "$TRIALS" ominous_config "$EXPECTED_TRIAL_OMINOUS")
LA_NORMAL_TRIALS=$(trial_positions_naming "$LARGE_TRIALS" normal_config "$EXPECTED_LARGE_TRIAL_NORMAL")
LA_OMINOUS_TRIALS=$(trial_positions_naming "$LARGE_TRIALS" ominous_config "$EXPECTED_LARGE_TRIAL_OMINOUS")
count_pos() { printf '%s\n' "$1" | grep -c . || true; }
echo "placed trial spawners naming each table: dragon normal $(count_pos "$DA_NORMAL_TRIALS"), dragon ominous $(count_pos "$DA_OMINOUS_TRIALS"), large normal $(count_pos "$LA_NORMAL_TRIALS"), large ominous $(count_pos "$LA_OMINOUS_TRIALS")"
# The spawner ignores creative players, and survival damage would end the leg:
# resistance 4 is 100 % reduction, strength 9 one-hit kills, fire resistance
# covers blaze. Effects and the sword go on first, while still creative, so a
# fall between the gamemode switch and the first stand cell cannot hurt.
ctl command "difficulty normal" >/dev/null || true
ctl command "gamerule spawn_mobs true" >/dev/null
# No mob loot during the trial legs: killed wave mobs then drop nothing, so the
# only item the reward box can hold is the spawner's own eject (the eject rolls
# its loot table directly, not through a mob death).
ctl command "gamerule mob_drops false" >/dev/null
ctl command "gamerule block_drops false" >/dev/null
ctl command "effect give @s minecraft:resistance 3600 4 true" >/dev/null
ctl command "effect give @s minecraft:regeneration 3600 2 true" >/dev/null
ctl command "effect give @s minecraft:fire_resistance 3600 0 true" >/dev/null
ctl command "effect give @s minecraft:strength 3600 9 true" >/dev/null
ctl command "item replace entity @s hotbar.0 with minecraft:netherite_sword" >/dev/null
ctl select 1 >/dev/null 2>&1 || true
trial_run "BE7a dragon_arena trial reward (normal)" "$DA_NORMAL_TRIALS" normal_config "$EXPECTED_TRIAL_NORMAL" "$TRIAL_DA_NORMAL_UNION" "" 0
DA_TRIAL_POS=$TRIAL_POS DA_TRIAL_ITEMS=$TRIAL_ITEMS
trial_run "BE7b large_arena trial reward (normal)" "$LA_NORMAL_TRIALS" normal_config "$EXPECTED_LARGE_TRIAL_NORMAL" "$TRIAL_LA_NORMAL_UNION" "" 0
LA_TRIAL_POS=$TRIAL_POS LA_TRIAL_ITEMS=$TRIAL_ITEMS
# Bad Omen is what the ominous bottle grants; the spawner converts it to
# Trial Omen and switches to its inline ominous config (ominous=true).
ctl command "effect give @s minecraft:bad_omen 120 0 true" >/dev/null
trial_run "BE7c dragon_arena trial reward (ominous)" "$DA_OMINOUS_TRIALS" ominous_config "$EXPECTED_TRIAL_OMINOUS" "$TRIAL_DA_OMINOUS_UNION" "$VANILLA_OMINOUS_UNION" 1
DA_OMINOUS_TRIAL_POS=$TRIAL_POS DA_OMINOUS_TRIAL_ITEMS=$TRIAL_ITEMS
trial_run "BE7d large_arena trial reward (ominous)" "$LA_OMINOUS_TRIALS" ominous_config "$EXPECTED_LARGE_TRIAL_OMINOUS" "$TRIAL_LA_OMINOUS_UNION" "$VANILLA_OMINOUS_UNION" 1
LA_OMINOUS_TRIAL_POS=$TRIAL_POS LA_OMINOUS_TRIAL_ITEMS=$TRIAL_ITEMS
ctl command "gamemode creative" >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
ctl command "gamerule mob_drops true" >/dev/null
ctl command "gamerule block_drops true" >/dev/null
ctl command "effect clear @s" >/dev/null 2>&1 || true
ctl command "kill @e[type=!player,distance=..64]" >/dev/null 2>&1 || true

if [ ${SELFTEST} = structure ]; then
    say "selftest: leg BE7 assertion passed; the SELFTEST inversion now sits on leg BE8"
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
    # (inversion moved to leg P below, slice 7: the newest readback)
    say "selftest: leg M assertion passed; the SELFTEST inversion now sits on leg P"
fi

say "N. mns:giant_skull placement (70 nether_wart_block in its single template)"
echo "expected: before minecraft:nether_wart_block=0 at the accepted site; after >= 35 (half of the exact template count 70) by scan_max3 at anchor/+16/+32; a signature position reads back minecraft:nether_wart_block by polled ctl block (probe-sweep2-slice7.log: site 2176,0 accepted after 2112,0 refused, after=70, first position 2167 64 -1)"
GIANT_ID=""
GIANT_AX= GIANT_AY= GIANT_AZ=
GIANT_SITE_X=2176 GIANT_SITE_Z=0
for site in "2176 0" "2112 0" "2240 0" "2176 64" "2240 64" "2176 -64" "2048 0" "2304 0"; do
    read -r gx0 gz0 <<< "$site"
    BEFORE_GIANT=$(scan_max3 "$gx0" 64 "$gz0" minecraft:nether_wart_block)
    echo "candidate site $gx0 $gz0: before minecraft:nether_wart_block=$BEFORE_GIANT"
    [ "$BEFORE_GIANT" = 0 ] || { echo "site $gx0 $gz0 already has nether_wart_block; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:giant_skull $gx0 64 $gz0" | jq -r '.chat | join("\n")')
    echo "place mns:giant_skull at $gx0 $gz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:giant_skull"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r GIANT_AX GIANT_AY GIANT_AZ <<< "$ANCHOR"
        GIANT_ID="$gx0 $gz0"
        GIANT_SITE_X=$gx0 GIANT_SITE_Z=$gz0
        echo "giant_skull anchor: $ANCHOR"
        break
    fi
    echo "site $gx0 $gz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$GIANT_ID" ] || fail "mns:giant_skull placed at no candidate site (every site refused or had nether_wart_block)"
ctl wait 40 >/dev/null
GIANT_AFTER=$(scan_max3 "$GIANT_AX" "$GIANT_AY" "$GIANT_AZ" minecraft:nether_wart_block)
echo "after mns:giant_skull at anchor $GIANT_AX $GIANT_AY $GIANT_AZ: minecraft:nether_wart_block=$GIANT_AFTER (threshold 35 = half of the exact template count 70)"
[ "$GIANT_AFTER" -ge 35 ] || fail "only $GIANT_AFTER nether_wart_block after placing mns:giant_skull (need >= 35)"
GIANT_POS=$({
    find_positions minecraft:nether_wart_block "$GIANT_AX" "$GIANT_AY" "$GIANT_AZ" 48
    find_positions minecraft:nether_wart_block "$GIANT_AX" $((GIANT_AY + 16)) "$GIANT_AZ" 48
    find_positions minecraft:nether_wart_block "$GIANT_AX" $((GIANT_AY + 32)) "$GIANT_AZ" 48
} | sort -u | head -1)
if [ -z "$GIANT_POS" ]; then
    echo "giant_skull: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    GIANT_POS=$({ find_grid minecraft:nether_wart_block "$GIANT_AX" "$GIANT_AY" "$GIANT_AZ"; } | sort -u | head -1)
fi
echo "giant_skull first signature position: $GIANT_POS"
[ -n "$GIANT_POS" ] || fail "no nether_wart_block position found after placing mns:giant_skull near anchor $GIANT_AX $GIANT_AY $GIANT_AZ"
read -r GPX GPY GPZ <<< "$GIANT_POS"
GIANT_READBACK=$(poll_block_eq "$GPX" "$GPY" "$GPZ" minecraft:nether_wart_block)
echo "ctl block readback at giant_skull signature position $GPX $GPY $GPZ: $GIANT_READBACK (expected minecraft:nether_wart_block)"
[ "$GIANT_READBACK" = "minecraft:nether_wart_block" ] \
    || fail "the giant_skull signature position $GPX $GPY $GPZ reads $GIANT_READBACK by ctl block, not minecraft:nether_wart_block"

say "O. mns:nether_wart_farm placement (63 nether_wart in its single template)"
echo "expected: before minecraft:nether_wart=0 at the accepted site; after >= 31 (half of the exact template count 63, brief threshold) by scan_max3 at anchor/+16/+32; polled ctl block signature readback (probe-sweep2-slice7.log: site 2432,64 accepted after 2432,0/2496,0/2560,0 refused, after=63, first position 2428 72 60)"
FARM_ID=""
FARM_AX= FARM_AY= FARM_AZ=
FARM_SITE_X=2432 FARM_SITE_Z=64
for site in "2432 64" "2432 0" "2496 0" "2560 0" "2560 64" "2432 -64" "2496 64" "2368 0"; do
    read -r fx0 fz0 <<< "$site"
    BEFORE_FARM=$(scan_max3 "$fx0" 64 "$fz0" minecraft:nether_wart)
    echo "candidate site $fx0 $fz0: before minecraft:nether_wart=$BEFORE_FARM"
    [ "$BEFORE_FARM" = 0 ] || { echo "site $fx0 $fz0 already has nether_wart; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:nether_wart_farm $fx0 64 $fz0" | jq -r '.chat | join("\n")')
    echo "place mns:nether_wart_farm at $fx0 $fz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:nether_wart_farm"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r FARM_AX FARM_AY FARM_AZ <<< "$ANCHOR"
        FARM_ID="$fx0 $fz0"
        FARM_SITE_X=$fx0 FARM_SITE_Z=$fz0
        echo "nether_wart_farm anchor: $ANCHOR"
        break
    fi
    echo "site $fx0 $fz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$FARM_ID" ] || fail "mns:nether_wart_farm placed at no candidate site (every site refused or had nether_wart)"
ctl wait 40 >/dev/null
FARM_AFTER=$(scan_max3 "$FARM_AX" "$FARM_AY" "$FARM_AZ" minecraft:nether_wart)
echo "after mns:nether_wart_farm at anchor $FARM_AX $FARM_AY $FARM_AZ: minecraft:nether_wart=$FARM_AFTER (threshold 31)"
[ "$FARM_AFTER" -ge 31 ] || fail "only $FARM_AFTER nether_wart after placing mns:nether_wart_farm (need >= 31)"
FARM_POS=$({
    find_positions minecraft:nether_wart "$FARM_AX" "$FARM_AY" "$FARM_AZ" 48
    find_positions minecraft:nether_wart "$FARM_AX" $((FARM_AY + 16)) "$FARM_AZ" 48
    find_positions minecraft:nether_wart "$FARM_AX" $((FARM_AY + 32)) "$FARM_AZ" 48
} | sort -u | head -1)
if [ -z "$FARM_POS" ]; then
    echo "nether_wart_farm: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    FARM_POS=$({ find_grid minecraft:nether_wart "$FARM_AX" "$FARM_AY" "$FARM_AZ"; } | sort -u | head -1)
fi
echo "nether_wart_farm first signature position: $FARM_POS"
[ -n "$FARM_POS" ] || fail "no nether_wart position found after placing mns:nether_wart_farm near anchor $FARM_AX $FARM_AY $FARM_AZ"
read -r FPX FPY FPZ <<< "$FARM_POS"
FARM_READBACK=$(poll_block_eq "$FPX" "$FPY" "$FPZ" minecraft:nether_wart)
echo "ctl block readback at nether_wart_farm signature position $FPX $FPY $FPZ: $FARM_READBACK (expected minecraft:nether_wart)"
[ "$FARM_READBACK" = "minecraft:nether_wart" ] \
    || fail "the nether_wart_farm signature position $FPX $FPY $FPZ reads $FARM_READBACK by ctl block, not minecraft:nether_wart"

say "P. mns:train placement (102 gilded_blackstone in its single template)"
echo "expected: before minecraft:gilded_blackstone=0 at the accepted site (candidates with natural gilded are skipped; see header); after >= 51 (half of the exact template count 102) by scan_max3 at anchor/+16/+32; polled ctl block signature readback (probe-train2-slice7.log: site 2752,0 before=0 accepted, after=102, first position 2747 76 -3)"
TRAIN_ID=""
TRAIN_AX= TRAIN_AY= TRAIN_AZ=
TRAIN_SITE_X=2752 TRAIN_SITE_Z=0
for site in "2752 0" "2816 0" "2880 0" "2752 64" "2816 64" "2880 64" "2752 -64" "2816 -64" "2880 -64" "2944 0" "2944 64" "2944 -64" "3072 0" "3136 0" "3072 64" "3136 64" "3008 0" "3008 64"; do
    read -r tx0 tz0 <<< "$site"
    BEFORE_TRAIN=$(scan_max3 "$tx0" 64 "$tz0" minecraft:gilded_blackstone)
    echo "candidate site $tx0 $tz0: before minecraft:gilded_blackstone=$BEFORE_TRAIN"
    [ "$BEFORE_TRAIN" = 0 ] || { echo "site $tx0 $tz0 already has gilded_blackstone; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:train $tx0 64 $tz0" | jq -r '.chat | join("\n")')
    echo "place mns:train at $tx0 $tz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:train"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r TRAIN_AX TRAIN_AY TRAIN_AZ <<< "$ANCHOR"
        TRAIN_ID="$tx0 $tz0"
        TRAIN_SITE_X=$tx0 TRAIN_SITE_Z=$tz0
        echo "train anchor: $ANCHOR"
        break
    fi
    echo "site $tx0 $tz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$TRAIN_ID" ] || fail "mns:train placed at no candidate site (every site refused or had gilded_blackstone)"
ctl wait 40 >/dev/null
TRAIN_AFTER=$(scan_max3 "$TRAIN_AX" "$TRAIN_AY" "$TRAIN_AZ" minecraft:gilded_blackstone)
echo "after mns:train at anchor $TRAIN_AX $TRAIN_AY $TRAIN_AZ: minecraft:gilded_blackstone=$TRAIN_AFTER (threshold 51 = half of the exact template count 102)"
[ "$TRAIN_AFTER" -ge 51 ] || fail "only $TRAIN_AFTER gilded_blackstone after placing mns:train (need >= 51)"
TRAIN_POS=$({
    find_positions minecraft:gilded_blackstone "$TRAIN_AX" "$TRAIN_AY" "$TRAIN_AZ" 48
    find_positions minecraft:gilded_blackstone "$TRAIN_AX" $((TRAIN_AY + 16)) "$TRAIN_AZ" 48
    find_positions minecraft:gilded_blackstone "$TRAIN_AX" $((TRAIN_AY + 32)) "$TRAIN_AZ" 48
} | sort -u | head -1)
if [ -z "$TRAIN_POS" ]; then
    echo "train: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    TRAIN_POS=$({ find_grid minecraft:gilded_blackstone "$TRAIN_AX" "$TRAIN_AY" "$TRAIN_AZ"; } | sort -u | head -1)
fi
echo "train first signature position: $TRAIN_POS"
[ -n "$TRAIN_POS" ] || fail "no gilded_blackstone position found after placing mns:train near anchor $TRAIN_AX $TRAIN_AY $TRAIN_AZ"
read -r TPX TPY TPZ <<< "$TRAIN_POS"
TRAIN_READBACK=$(poll_block_eq "$TPX" "$TPY" "$TPZ" minecraft:gilded_blackstone)
echo "ctl block readback at train signature position $TPX $TPY $TPZ: $TRAIN_READBACK (expected minecraft:gilded_blackstone)"
[ "$TRAIN_READBACK" = "minecraft:gilded_blackstone" ] \
    || fail "the train signature position $TPX $TPY $TPZ reads $TRAIN_READBACK by ctl block, not minecraft:gilded_blackstone"

if [ ${SELFTEST} = structure ]; then
    # (inversion moved to leg V below, slice 9: the newest readback)
    say "selftest: leg P assertion passed; the SELFTEST inversion now sits on leg V"
fi

say "Q. mns:grave_yard placement (91 soul_soil in its single template)"
echo "expected: before minecraft:soul_soil=0 at the accepted site; after >= 45 (brief threshold, half of the exact template count 91 rounded down) by scan_max3 at anchor/+16/+32; polled ctl block signature readback (probe-sweep3-slice8.log: site 3456,64 accepted after 3392,0/3456,0/3520,0/3392,64 refused, after=91 exact, first position 3453 63 64)"
GRAVE_ID=""
GRAVE_AX= GRAVE_AY= GRAVE_AZ=
GRAVE_SITE_X=3456 GRAVE_SITE_Z=64
for site in "3456 64" "3392 0" "3456 0" "3520 0" "3392 64" "3520 64" "3392 -64" "3584 0" "3456 -64" "3520 -64"; do
    read -r gx0 gz0 <<< "$site"
    BEFORE_GRAVE=$(scan_max3 "$gx0" 64 "$gz0" minecraft:soul_soil)
    echo "candidate site $gx0 $gz0: before minecraft:soul_soil=$BEFORE_GRAVE"
    [ "$BEFORE_GRAVE" = 0 ] || { echo "site $gx0 $gz0 already has soul_soil; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:grave_yard $gx0 64 $gz0" | jq -r '.chat | join("\n")')
    echo "place mns:grave_yard at $gx0 $gz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:grave_yard"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r GRAVE_AX GRAVE_AY GRAVE_AZ <<< "$ANCHOR"
        GRAVE_ID="$gx0 $gz0"
        GRAVE_SITE_X=$gx0 GRAVE_SITE_Z=$gz0
        echo "grave_yard anchor: $ANCHOR"
        break
    fi
    echo "site $gx0 $gz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$GRAVE_ID" ] || fail "mns:grave_yard placed at no candidate site (every site refused or had soul_soil)"
ctl wait 40 >/dev/null
GRAVE_AFTER=$(scan_max3 "$GRAVE_AX" "$GRAVE_AY" "$GRAVE_AZ" minecraft:soul_soil)
echo "after mns:grave_yard at anchor $GRAVE_AX $GRAVE_AY $GRAVE_AZ: minecraft:soul_soil=$GRAVE_AFTER (threshold 45 = brief threshold for the exact template count 91)"
[ "$GRAVE_AFTER" -ge 45 ] || fail "only $GRAVE_AFTER soul_soil after placing mns:grave_yard (need >= 45)"
GRAVE_POS=$({
    find_positions minecraft:soul_soil "$GRAVE_AX" "$GRAVE_AY" "$GRAVE_AZ" 48
    find_positions minecraft:soul_soil "$GRAVE_AX" $((GRAVE_AY + 16)) "$GRAVE_AZ" 48
    find_positions minecraft:soul_soil "$GRAVE_AX" $((GRAVE_AY + 32)) "$GRAVE_AZ" 48
} | sort -u | head -1)
if [ -z "$GRAVE_POS" ]; then
    echo "grave_yard: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    GRAVE_POS=$({ find_grid minecraft:soul_soil "$GRAVE_AX" "$GRAVE_AY" "$GRAVE_AZ"; } | sort -u | head -1)
fi
echo "grave_yard first signature position: $GRAVE_POS"
[ -n "$GRAVE_POS" ] || fail "no soul_soil position found after placing mns:grave_yard near anchor $GRAVE_AX $GRAVE_AY $GRAVE_AZ"
read -r GPX2 GPY2 GPZ2 <<< "$GRAVE_POS"
GRAVE_READBACK=$(poll_block_eq "$GPX2" "$GPY2" "$GPZ2" minecraft:soul_soil)
echo "ctl block readback at grave_yard signature position $GPX2 $GPY2 $GPZ2: $GRAVE_READBACK (expected minecraft:soul_soil)"
[ "$GRAVE_READBACK" = "minecraft:soul_soil" ] \
    || fail "the grave_yard signature position $GPX2 $GPY2 $GPZ2 reads $GRAVE_READBACK by ctl block, not minecraft:soul_soil"

say "R. mns:medium_crimson_fungus placement (166 nether_wart_block in its single template)"
echo "expected: before minecraft:nether_wart_block=0 at the accepted site; after >= 83 (half of the exact template count 166) by scan_max3 at anchor/+16/+32; polled ctl block signature readback (probe-sweep3-slice8.log: site 3712,0 accepted first try, after=166 exact, first position 3707 75 1)"
FUNGUS_ID=""
FUNGUS_AX= FUNGUS_AY= FUNGUS_AZ=
FUNGUS_SITE_X=3712 FUNGUS_SITE_Z=0
for site in "3712 0" "3776 0" "3840 0" "3712 64" "3776 64" "3712 -64" "3904 0" "3648 0"; do
    read -r fx0 fz0 <<< "$site"
    BEFORE_FUNGUS=$(scan_max3 "$fx0" 64 "$fz0" minecraft:nether_wart_block)
    echo "candidate site $fx0 $fz0: before minecraft:nether_wart_block=$BEFORE_FUNGUS"
    [ "$BEFORE_FUNGUS" = 0 ] || { echo "site $fx0 $fz0 already has nether_wart_block; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:medium_crimson_fungus $fx0 64 $fz0" | jq -r '.chat | join("\n")')
    echo "place mns:medium_crimson_fungus at $fx0 $fz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:medium_crimson_fungus"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r FUNGUS_AX FUNGUS_AY FUNGUS_AZ <<< "$ANCHOR"
        FUNGUS_ID="$fx0 $fz0"
        FUNGUS_SITE_X=$fx0 FUNGUS_SITE_Z=$fz0
        echo "medium_crimson_fungus anchor: $ANCHOR"
        break
    fi
    echo "site $fx0 $fz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$FUNGUS_ID" ] || fail "mns:medium_crimson_fungus placed at no candidate site (every site refused or had nether_wart_block)"
ctl wait 40 >/dev/null
FUNGUS_AFTER=$(scan_max3 "$FUNGUS_AX" "$FUNGUS_AY" "$FUNGUS_AZ" minecraft:nether_wart_block)
echo "after mns:medium_crimson_fungus at anchor $FUNGUS_AX $FUNGUS_AY $FUNGUS_AZ: minecraft:nether_wart_block=$FUNGUS_AFTER (threshold 83 = half of the exact template count 166)"
[ "$FUNGUS_AFTER" -ge 83 ] || fail "only $FUNGUS_AFTER nether_wart_block after placing mns:medium_crimson_fungus (need >= 83)"
FUNGUS_POS=$({
    find_positions minecraft:nether_wart_block "$FUNGUS_AX" "$FUNGUS_AY" "$FUNGUS_AZ" 48
    find_positions minecraft:nether_wart_block "$FUNGUS_AX" $((FUNGUS_AY + 16)) "$FUNGUS_AZ" 48
    find_positions minecraft:nether_wart_block "$FUNGUS_AX" $((FUNGUS_AY + 32)) "$FUNGUS_AZ" 48
} | sort -u | head -1)
if [ -z "$FUNGUS_POS" ]; then
    echo "medium_crimson_fungus: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    FUNGUS_POS=$({ find_grid minecraft:nether_wart_block "$FUNGUS_AX" "$FUNGUS_AY" "$FUNGUS_AZ"; } | sort -u | head -1)
fi
echo "medium_crimson_fungus first signature position: $FUNGUS_POS"
[ -n "$FUNGUS_POS" ] || fail "no nether_wart_block position found after placing mns:medium_crimson_fungus near anchor $FUNGUS_AX $FUNGUS_AY $FUNGUS_AZ"
read -r FPX2 FPY2 FPZ2 <<< "$FUNGUS_POS"
FUNGUS_READBACK=$(poll_block_eq "$FPX2" "$FPY2" "$FPZ2" minecraft:nether_wart_block)
echo "ctl block readback at medium_crimson_fungus signature position $FPX2 $FPY2 $FPZ2: $FUNGUS_READBACK (expected minecraft:nether_wart_block)"
[ "$FUNGUS_READBACK" = "minecraft:nether_wart_block" ] \
    || fail "the medium_crimson_fungus signature position $FPX2 $FPY2 $FPZ2 reads $FUNGUS_READBACK by ctl block, not minecraft:nether_wart_block"

say "S. mns:sandy_skull placement (290 sandstone in its single template)"
echo "expected: before minecraft:sandstone=0 at the accepted site (desert candidates with natural sandstone are skipped; see header); after >= 145 (half of the exact template count 290) by scan_max3 at anchor/+16/+32; polled ctl block signature readback (probe-sandy-slice8.log: site 4544,0 before=0 accepted after the water/ice/snow-top refusals at 3904,0/3968,0/4032,0/4096,0/4160,0/4224,0/4288,0, after=290 exact, first position 4538 73 1)"
SANDY_ID=""
SANDY_AX= SANDY_AY= SANDY_AZ=
SANDY_SITE_X=4544 SANDY_SITE_Z=0
for site in "4544 0" "3904 0" "3968 0" "4032 0" "4096 0" "4160 0" "4224 0" "4288 0" "4544 64" "4544 -64" "4480 0" "4416 0"; do
    read -r sx0 sz0 <<< "$site"
    BEFORE_SANDY=$(scan_max3 "$sx0" 64 "$sz0" minecraft:sandstone)
    echo "candidate site $sx0 $sz0: before minecraft:sandstone=$BEFORE_SANDY"
    [ "$BEFORE_SANDY" = 0 ] || { echo "site $sx0 $sz0 already has sandstone; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:sandy_skull $sx0 64 $sz0" | jq -r '.chat | join("\n")')
    echo "place mns:sandy_skull at $sx0 $sz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:sandy_skull"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r SANDY_AX SANDY_AY SANDY_AZ <<< "$ANCHOR"
        SANDY_ID="$sx0 $sz0"
        SANDY_SITE_X=$sx0 SANDY_SITE_Z=$sz0
        echo "sandy_skull anchor: $ANCHOR"
        break
    fi
    echo "site $sx0 $sz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$SANDY_ID" ] || fail "mns:sandy_skull placed at no candidate site (every site refused or had sandstone)"
ctl wait 40 >/dev/null
SANDY_AFTER=$(scan_max3 "$SANDY_AX" "$SANDY_AY" "$SANDY_AZ" minecraft:sandstone)
echo "after mns:sandy_skull at anchor $SANDY_AX $SANDY_AY $SANDY_AZ: minecraft:sandstone=$SANDY_AFTER (threshold 145 = half of the exact template count 290)"
[ "$SANDY_AFTER" -ge 145 ] || fail "only $SANDY_AFTER sandstone after placing mns:sandy_skull (need >= 145)"
SANDY_POS=$({
    find_positions minecraft:sandstone "$SANDY_AX" "$SANDY_AY" "$SANDY_AZ" 48
    find_positions minecraft:sandstone "$SANDY_AX" $((SANDY_AY + 16)) "$SANDY_AZ" 48
    find_positions minecraft:sandstone "$SANDY_AX" $((SANDY_AY + 32)) "$SANDY_AZ" 48
} | sort -u | head -1)
if [ -z "$SANDY_POS" ]; then
    echo "sandy_skull: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    SANDY_POS=$({ find_grid minecraft:sandstone "$SANDY_AX" "$SANDY_AY" "$SANDY_AZ"; } | sort -u | head -1)
fi
echo "sandy_skull first signature position: $SANDY_POS"
[ -n "$SANDY_POS" ] || fail "no sandstone position found after placing mns:sandy_skull near anchor $SANDY_AX $SANDY_AY $SANDY_AZ"
read -r SPX SPY SPZ <<< "$SANDY_POS"
SANDY_READBACK=$(poll_block_eq "$SPX" "$SPY" "$SPZ" minecraft:sandstone)
echo "ctl block readback at sandy_skull signature position $SPX $SPY $SPZ: $SANDY_READBACK (expected minecraft:sandstone)"
[ "$SANDY_READBACK" = "minecraft:sandstone" ] \
    || fail "the sandy_skull signature position $SPX $SPY $SPZ reads $SANDY_READBACK by ctl block, not minecraft:sandstone"

if [ ${SELFTEST} = structure ]; then
    # (inversion moved to leg V below, slice 9: the newest readback)
    say "selftest: leg S assertion passed; the SELFTEST inversion now sits on leg V"
fi

say "T. mns:medium_crimson_fungus_2 placement (120 nether_wart_block in its single template)"
echo "expected: before minecraft:nether_wart_block=0 at the accepted site (fresh east of x=4608); after >= 60 (half of the exact template count 120) by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep4-slice9.log: site 4672,0 accepted first try, after=120 exact, first position 4671 76 -2)"
FUNGUS2_ID=""
FUNGUS2_AX= FUNGUS2_AY= FUNGUS2_AZ=
FUNGUS2_SITE_X=4672 FUNGUS2_SITE_Z=0
for site in "4672 0" "4736 0" "4800 0" "4672 64" "4736 64" "4864 0" "4672 -64" "4608 0"; do
    read -r f2x0 f2z0 <<< "$site"
    BEFORE_FUNGUS2=$(scan_max3 "$f2x0" 64 "$f2z0" minecraft:nether_wart_block)
    echo "candidate site $f2x0 $f2z0: before minecraft:nether_wart_block=$BEFORE_FUNGUS2"
    [ "$BEFORE_FUNGUS2" = 0 ] || { echo "site $f2x0 $f2z0 already has nether_wart_block; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:medium_crimson_fungus_2 $f2x0 64 $f2z0" | jq -r '.chat | join("\n")')
    echo "place mns:medium_crimson_fungus_2 at $f2x0 $f2z0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:medium_crimson_fungus_2"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r FUNGUS2_AX FUNGUS2_AY FUNGUS2_AZ <<< "$ANCHOR"
        FUNGUS2_ID="$f2x0 $f2z0"
        FUNGUS2_SITE_X=$f2x0 FUNGUS2_SITE_Z=$f2z0
        echo "medium_crimson_fungus_2 anchor: $ANCHOR"
        break
    fi
    echo "site $f2x0 $f2z0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$FUNGUS2_ID" ] || fail "mns:medium_crimson_fungus_2 placed at no candidate site (every site refused or had nether_wart_block)"
ctl wait 40 >/dev/null
FUNGUS2_AFTER=$(scan_max3 "$FUNGUS2_AX" "$FUNGUS2_AY" "$FUNGUS2_AZ" minecraft:nether_wart_block)
echo "after mns:medium_crimson_fungus_2 at anchor $FUNGUS2_AX $FUNGUS2_AY $FUNGUS2_AZ: minecraft:nether_wart_block=$FUNGUS2_AFTER (threshold 60 = half of the exact template count 120)"
[ "$FUNGUS2_AFTER" -ge 60 ] || fail "only $FUNGUS2_AFTER nether_wart_block after placing mns:medium_crimson_fungus_2 (need >= 60)"
FUNGUS2_POS=$({
    find_positions minecraft:nether_wart_block "$FUNGUS2_AX" "$FUNGUS2_AY" "$FUNGUS2_AZ" 48
    find_positions minecraft:nether_wart_block "$FUNGUS2_AX" $((FUNGUS2_AY + 16)) "$FUNGUS2_AZ" 48
    find_positions minecraft:nether_wart_block "$FUNGUS2_AX" $((FUNGUS2_AY + 32)) "$FUNGUS2_AZ" 48
} | sort -u | head -1)
if [ -z "$FUNGUS2_POS" ]; then
    echo "medium_crimson_fungus_2: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    FUNGUS2_POS=$({ find_grid minecraft:nether_wart_block "$FUNGUS2_AX" "$FUNGUS2_AY" "$FUNGUS2_AZ"; } | sort -u | head -1)
fi
echo "medium_crimson_fungus_2 first signature position: $FUNGUS2_POS"
[ -n "$FUNGUS2_POS" ] || fail "no nether_wart_block position found after placing mns:medium_crimson_fungus_2 near anchor $FUNGUS2_AX $FUNGUS2_AY $FUNGUS2_AZ"
read -r F2PX F2PY F2PZ <<< "$FUNGUS2_POS"
FUNGUS2_READBACK=$(poll_block_eq "$F2PX" "$F2PY" "$F2PZ" minecraft:nether_wart_block)
echo "ctl block readback at medium_crimson_fungus_2 signature position $F2PX $F2PY $F2PZ: $FUNGUS2_READBACK (expected minecraft:nether_wart_block)"
[ "$FUNGUS2_READBACK" = "minecraft:nether_wart_block" ] \
    || fail "the medium_crimson_fungus_2 signature position $F2PX $F2PY $F2PZ reads $FUNGUS2_READBACK by ctl block, not minecraft:nether_wart_block"

say "U. mns:medium_warped_fungus placement (179 warped_wart_block in its single template)"
echo "expected: before minecraft:warped_wart_block=0 at the accepted site; after >= 89 (floor of half of the exact template count 179) by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep4d-slice9.log: site 4672,64 centre-top minecraft:snow@69 accepted, after=179 exact; high east sites 4992,0/5056,0 surface ~110 placed with no signature in a wide grid — terrain, probe-sweep4b/c-slice9.log; carry proven exact at low 3712,0 too)"
WARPEDF_ID=""
WARPEDF_AX= WARPEDF_AY= WARPEDF_AZ=
WARPEDF_SITE_X=4672 WARPEDF_SITE_Z=64
for site in "4672 64" "4736 64" "4800 64" "4864 64" "4672 -64" "4736 -64" "4672 0" "4992 64"; do
    read -r wfx0 wfz0 <<< "$site"
    BEFORE_WARPEDF=$(scan_max3 "$wfx0" 64 "$wfz0" minecraft:warped_wart_block)
    echo "candidate site $wfx0 $wfz0: before minecraft:warped_wart_block=$BEFORE_WARPEDF"
    [ "$BEFORE_WARPEDF" = 0 ] || { echo "site $wfx0 $wfz0 already has warped_wart_block; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:medium_warped_fungus $wfx0 64 $wfz0" | jq -r '.chat | join("\n")')
    echo "place mns:medium_warped_fungus at $wfx0 $wfz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:medium_warped_fungus"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r WARPEDF_AX WARPEDF_AY WARPEDF_AZ <<< "$ANCHOR"
        WARPEDF_ID="$wfx0 $wfz0"
        WARPEDF_SITE_X=$wfx0 WARPEDF_SITE_Z=$wfz0
        echo "medium_warped_fungus anchor: $ANCHOR"
        break
    fi
    echo "site $wfx0 $wfz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$WARPEDF_ID" ] || fail "mns:medium_warped_fungus placed at no candidate site (every site refused or had warped_wart_block)"
ctl wait 40 >/dev/null
WARPEDF_AFTER=$(scan_max3 "$WARPEDF_AX" "$WARPEDF_AY" "$WARPEDF_AZ" minecraft:warped_wart_block)
echo "after mns:medium_warped_fungus at anchor $WARPEDF_AX $WARPEDF_AY $WARPEDF_AZ: minecraft:warped_wart_block=$WARPEDF_AFTER (threshold 89 = floor of half of the exact template count 179)"
[ "$WARPEDF_AFTER" -ge 89 ] || fail "only $WARPEDF_AFTER warped_wart_block after placing mns:medium_warped_fungus (need >= 89)"
WARPEDF_POS=$({
    find_positions minecraft:warped_wart_block "$WARPEDF_AX" "$WARPEDF_AY" "$WARPEDF_AZ" 48
    find_positions minecraft:warped_wart_block "$WARPEDF_AX" $((WARPEDF_AY + 16)) "$WARPEDF_AZ" 48
    find_positions minecraft:warped_wart_block "$WARPEDF_AX" $((WARPEDF_AY + 32)) "$WARPEDF_AZ" 48
} | sort -u | head -1)
if [ -z "$WARPEDF_POS" ]; then
    echo "medium_warped_fungus: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    WARPEDF_POS=$({ find_grid minecraft:warped_wart_block "$WARPEDF_AX" "$WARPEDF_AY" "$WARPEDF_AZ"; } | sort -u | head -1)
fi
echo "medium_warped_fungus first signature position: $WARPEDF_POS"
[ -n "$WARPEDF_POS" ] || fail "no warped_wart_block position found after placing mns:medium_warped_fungus near anchor $WARPEDF_AX $WARPEDF_AY $WARPEDF_AZ"
read -r WFPX WFPY WFPZ <<< "$WARPEDF_POS"
WARPEDF_READBACK=$(poll_block_eq "$WFPX" "$WFPY" "$WFPZ" minecraft:warped_wart_block)
echo "ctl block readback at medium_warped_fungus signature position $WFPX $WFPY $WFPZ: $WARPEDF_READBACK (expected minecraft:warped_wart_block)"
[ "$WARPEDF_READBACK" = "minecraft:warped_wart_block" ] \
    || fail "the medium_warped_fungus signature position $WFPX $WFPY $WFPZ reads $WARPEDF_READBACK by ctl block, not minecraft:warped_wart_block"

say "V. mns:crimson_forge placement (188 polished_granite in its single template)"
echo "expected: before minecraft:polished_granite=0 at the accepted site; after >= 94 (half of the exact template count 188) by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep4b-slice9.log: site 5376,0 accepted with after=188 at standard scans, nearest 5379 75 2; at 5312,0 the piece lands y95..106 on ~96 terrain and was found only from tp y128)"
FORGE_ID=""
FORGE_AX= FORGE_AY= FORGE_AZ=
FORGE_SITE_X=5376 FORGE_SITE_Z=0
for site in "5376 0" "5440 0" "5504 0" "5376 64" "5440 64" "5312 0" "5376 -64" "5568 0"; do
    read -r fgx0 fgz0 <<< "$site"
    BEFORE_FORGE=$(scan_max3 "$fgx0" 64 "$fgz0" minecraft:polished_granite)
    echo "candidate site $fgx0 $fgz0: before minecraft:polished_granite=$BEFORE_FORGE"
    [ "$BEFORE_FORGE" = 0 ] || { echo "site $fgx0 $fgz0 already has polished_granite; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:crimson_forge $fgx0 64 $fgz0" | jq -r '.chat | join("\n")')
    echo "place mns:crimson_forge at $fgx0 $fgz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:crimson_forge"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r FORGE_AX FORGE_AY FORGE_AZ <<< "$ANCHOR"
        FORGE_ID="$fgx0 $fgz0"
        FORGE_SITE_X=$fgx0 FORGE_SITE_Z=$fgz0
        echo "crimson_forge anchor: $ANCHOR"
        break
    fi
    echo "site $fgx0 $fgz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$FORGE_ID" ] || fail "mns:crimson_forge placed at no candidate site (every site refused or had polished_granite)"
ctl wait 40 >/dev/null
FORGE_AFTER=$(scan_max3 "$FORGE_AX" "$FORGE_AY" "$FORGE_AZ" minecraft:polished_granite)
echo "after mns:crimson_forge at anchor $FORGE_AX $FORGE_AY $FORGE_AZ: minecraft:polished_granite=$FORGE_AFTER (threshold 94 = half of the exact template count 188)"
[ "$FORGE_AFTER" -ge 94 ] || fail "only $FORGE_AFTER polished_granite after placing mns:crimson_forge (need >= 94)"
FORGE_POS=$({
    find_positions minecraft:polished_granite "$FORGE_AX" "$FORGE_AY" "$FORGE_AZ" 48
    find_positions minecraft:polished_granite "$FORGE_AX" $((FORGE_AY + 16)) "$FORGE_AZ" 48
    find_positions minecraft:polished_granite "$FORGE_AX" $((FORGE_AY + 32)) "$FORGE_AZ" 48
} | sort -u | head -1)
if [ -z "$FORGE_POS" ]; then
    echo "crimson_forge: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    FORGE_POS=$({ find_grid minecraft:polished_granite "$FORGE_AX" "$FORGE_AY" "$FORGE_AZ"; } | sort -u | head -1)
fi
echo "crimson_forge first signature position: $FORGE_POS"
[ -n "$FORGE_POS" ] || fail "no polished_granite position found after placing mns:crimson_forge near anchor $FORGE_AX $FORGE_AY $FORGE_AZ"
read -r FGPX FGPY FGPZ <<< "$FORGE_POS"
FORGE_READBACK=$(poll_block_eq "$FGPX" "$FGPY" "$FGPZ" minecraft:polished_granite)
echo "ctl block readback at crimson_forge signature position $FGPX $FGPY $FGPZ: $FORGE_READBACK (expected minecraft:polished_granite)"
[ "$FORGE_READBACK" = "minecraft:polished_granite" ] \
    || fail "the crimson_forge signature position $FGPX $FGPY $FGPZ reads $FORGE_READBACK by ctl block, not minecraft:polished_granite"

if [ ${SELFTEST} = structure ]; then
    # (inversion moved to leg Y below, slice 10: the newest readback)
    say "selftest: leg V assertion passed; the SELFTEST inversion now sits on leg Y"
fi

say "W. mns:medium_warped_fungus_2 placement (116 warped_wart_block in its single template)"
echo "expected: centre-top checked before placing (low: y<=80, non-liquid); before minecraft:warped_wart_block=0 at the accepted site (fresh east of x=5888); after >= 58 (half of the exact template count 116) by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep5-slice10.log: site 7360,0 centre-top minecraft:snow@64, chunk+7-top minecraft:snow@64, after=116 exact, first position 7359 73 2)"
WFUNG2_ID=""
WFUNG2_AX= WFUNG2_AY= WFUNG2_AZ=
WFUNG2_SITE_X=7360 WFUNG2_SITE_Z=0
for site in "7360 0" "8128 0" "7744 0" "7488 -64"; do
    read -r w2x0 w2z0 <<< "$site"
    ctl tp "$w2x0" 80 "$w2z0" >/dev/null; ctl wait 10 >/dev/null
    WFUNG2_TOP=$(column_top "$w2x0" "$w2z0")
    WFUNG2_TOP7=$(column_top $(( (w2x0/16)*16 + 7 )) $(( (w2z0/16)*16 + 7 )))
    echo "candidate site $w2x0 $w2z0 centre-top=$WFUNG2_TOP chunk+7-top=$WFUNG2_TOP7 (checked before placing)"
    is_low_top "$WFUNG2_TOP" || { echo "centre-top $WFUNG2_TOP is not low/non-liquid; skipping site $w2x0 $w2z0"; continue; }
    BEFORE_WFUNG2=$(scan_max3 "$w2x0" 64 "$w2z0" minecraft:warped_wart_block)
    echo "candidate site $w2x0 $w2z0: before minecraft:warped_wart_block=$BEFORE_WFUNG2"
    [ "$BEFORE_WFUNG2" = 0 ] || { echo "site $w2x0 $w2z0 already has warped_wart_block; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:medium_warped_fungus_2 $w2x0 64 $w2z0" | jq -r '.chat | join("\n")')
    echo "place mns:medium_warped_fungus_2 at $w2x0 $w2z0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:medium_warped_fungus_2"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r WFUNG2_AX WFUNG2_AY WFUNG2_AZ <<< "$ANCHOR"
        WFUNG2_ID="$w2x0 $w2z0"
        WFUNG2_SITE_X=$w2x0 WFUNG2_SITE_Z=$w2z0
        echo "medium_warped_fungus_2 anchor: $ANCHOR"
        break
    fi
    echo "site $w2x0 $w2z0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$WFUNG2_ID" ] || fail "mns:medium_warped_fungus_2 placed at no candidate site (every site refused, had warped_wart_block, or was not low)"
ctl wait 40 >/dev/null
WFUNG2_AFTER=$(scan_max3 "$WFUNG2_AX" "$WFUNG2_AY" "$WFUNG2_AZ" minecraft:warped_wart_block)
echo "after mns:medium_warped_fungus_2 at anchor $WFUNG2_AX $WFUNG2_AY $WFUNG2_AZ: minecraft:warped_wart_block=$WFUNG2_AFTER (threshold 58 = half of the exact template count 116)"
[ "$WFUNG2_AFTER" -ge 58 ] || fail "only $WFUNG2_AFTER warped_wart_block after placing mns:medium_warped_fungus_2 (need >= 58)"
WFUNG2_POS=$({
    find_positions minecraft:warped_wart_block "$WFUNG2_AX" "$WFUNG2_AY" "$WFUNG2_AZ" 48
    find_positions minecraft:warped_wart_block "$WFUNG2_AX" $((WFUNG2_AY + 16)) "$WFUNG2_AZ" 48
    find_positions minecraft:warped_wart_block "$WFUNG2_AX" $((WFUNG2_AY + 32)) "$WFUNG2_AZ" 48
} | sort -u | head -1)
if [ -z "$WFUNG2_POS" ]; then
    echo "medium_warped_fungus_2: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    WFUNG2_POS=$({ find_grid minecraft:warped_wart_block "$WFUNG2_AX" "$WFUNG2_AY" "$WFUNG2_AZ"; } | sort -u | head -1)
fi
echo "medium_warped_fungus_2 first signature position: $WFUNG2_POS"
[ -n "$WFUNG2_POS" ] || fail "no warped_wart_block position found after placing mns:medium_warped_fungus_2 near anchor $WFUNG2_AX $WFUNG2_AY $WFUNG2_AZ"
read -r W2PX W2PY W2PZ <<< "$WFUNG2_POS"
WFUNG2_READBACK=$(poll_block_eq "$W2PX" "$W2PY" "$W2PZ" minecraft:warped_wart_block)
echo "ctl block readback at medium_warped_fungus_2 signature position $W2PX $W2PY $W2PZ: $WFUNG2_READBACK (expected minecraft:warped_wart_block)"
[ "$WFUNG2_READBACK" = "minecraft:warped_wart_block" ] \
    || fail "the medium_warped_fungus_2 signature position $W2PX $W2PY $W2PZ reads $WFUNG2_READBACK by ctl block, not minecraft:warped_wart_block"

say "X. mns:warped_pool placement (42 warped_wart_block in the start template, 26 more + 38 nylium in the lower side piece)"
echo "expected: centre-top checked before placing (low: y<=80, non-liquid); before minecraft:warped_wart_block=0 at the accepted site; after >= 21 on warped_wart_block (half of the start template's exact 42; both pieces together carry 68) and >= 60 on warped_nylium (start piece alone carries 39, both pieces 77, so the side piece must attach) by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep5-slice10.log: site 7616,64 centre-top minecraft:snow@66, after warped_wart_block=68 / warped_nylium=77 / chest=1, first wart position 7610 72 63)"
WPOOL_ID=""
WPOOL_AX= WPOOL_AY= WPOOL_AZ=
WPOOL_SITE_X=7616 WPOOL_SITE_Z=64
for site in "7616 64" "8128 -64" "8384 0"; do
    read -r wpx0 wpz0 <<< "$site"
    ctl tp "$wpx0" 80 "$wpz0" >/dev/null; ctl wait 10 >/dev/null
    WPOOL_TOP=$(column_top "$wpx0" "$wpz0")
    WPOOL_TOP7=$(column_top $(( (wpx0/16)*16 + 7 )) $(( (wpz0/16)*16 + 7 )))
    echo "candidate site $wpx0 $wpz0 centre-top=$WPOOL_TOP chunk+7-top=$WPOOL_TOP7 (checked before placing)"
    is_low_top "$WPOOL_TOP" || { echo "centre-top $WPOOL_TOP is not low/non-liquid; skipping site $wpx0 $wpz0"; continue; }
    BEFORE_WPOOL=$(scan_max3 "$wpx0" 64 "$wpz0" minecraft:warped_wart_block)
    echo "candidate site $wpx0 $wpz0: before minecraft:warped_wart_block=$BEFORE_WPOOL"
    [ "$BEFORE_WPOOL" = 0 ] || { echo "site $wpx0 $wpz0 already has warped_wart_block; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:warped_pool $wpx0 64 $wpz0" | jq -r '.chat | join("\n")')
    echo "place mns:warped_pool at $wpx0 $wpz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:warped_pool"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r WPOOL_AX WPOOL_AY WPOOL_AZ <<< "$ANCHOR"
        WPOOL_ID="$wpx0 $wpz0"
        WPOOL_SITE_X=$wpx0 WPOOL_SITE_Z=$wpz0
        echo "warped_pool anchor: $ANCHOR"
        break
    fi
    echo "site $wpx0 $wpz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$WPOOL_ID" ] || fail "mns:warped_pool placed at no candidate site (every site refused, had warped_wart_block, or was not low)"
ctl wait 40 >/dev/null
WPOOL_AFTER=$(scan_max3 "$WPOOL_AX" "$WPOOL_AY" "$WPOOL_AZ" minecraft:warped_wart_block)
echo "after mns:warped_pool at anchor $WPOOL_AX $WPOOL_AY $WPOOL_AZ: minecraft:warped_wart_block=$WPOOL_AFTER (threshold 21 = half of the start template's exact 42; both pieces carry 68)"
[ "$WPOOL_AFTER" -ge 21 ] || fail "only $WPOOL_AFTER warped_wart_block after placing mns:warped_pool (need >= 21)"
WPOOL_NYLIUM_AFTER=$(scan_max3 "$WPOOL_AX" "$WPOOL_AY" "$WPOOL_AZ" minecraft:warped_nylium)
echo "after mns:warped_pool: minecraft:warped_nylium=$WPOOL_NYLIUM_AFTER (threshold 60: start piece alone 39, both pieces 77 — the lower side piece must have attached)"
[ "$WPOOL_NYLIUM_AFTER" -ge 60 ] || fail "only $WPOOL_NYLIUM_AFTER warped_nylium after placing mns:warped_pool (need >= 60, above the start piece's 39 alone)"
WPOOL_POS=$({
    find_positions minecraft:warped_wart_block "$WPOOL_AX" "$WPOOL_AY" "$WPOOL_AZ" 48
    find_positions minecraft:warped_wart_block "$WPOOL_AX" $((WPOOL_AY + 16)) "$WPOOL_AZ" 48
    find_positions minecraft:warped_wart_block "$WPOOL_AX" $((WPOOL_AY + 32)) "$WPOOL_AZ" 48
} | sort -u | head -1)
if [ -z "$WPOOL_POS" ]; then
    echo "warped_pool: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    WPOOL_POS=$({ find_grid minecraft:warped_wart_block "$WPOOL_AX" "$WPOOL_AY" "$WPOOL_AZ"; } | sort -u | head -1)
fi
echo "warped_pool first signature position: $WPOOL_POS"
[ -n "$WPOOL_POS" ] || fail "no warped_wart_block position found after placing mns:warped_pool near anchor $WPOOL_AX $WPOOL_AY $WPOOL_AZ"
read -r WPPX WPPY WPPZ <<< "$WPOOL_POS"
WPOOL_READBACK=$(poll_block_eq "$WPPX" "$WPPY" "$WPPZ" minecraft:warped_wart_block)
echo "ctl block readback at warped_pool signature position $WPPX $WPPY $WPPZ: $WPOOL_READBACK (expected minecraft:warped_wart_block)"
[ "$WPOOL_READBACK" = "minecraft:warped_wart_block" ] \
    || fail "the warped_pool signature position $WPPX $WPPY $WPPZ reads $WPOOL_READBACK by ctl block, not minecraft:warped_wart_block"

say "Y. mns:soul_fire placement (92 deepslate_brick_slab in its single template)"
echo "expected: centre-top checked before placing (low: y<=80, non-liquid); before minecraft:deepslate_brick_slab=0 at the accepted site; after >= 46 (half of the exact template count 92) by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep5-slice10.log: site 8384,-128 centre-top minecraft:grass_block@70, after=92 exact, first position 8381 81 -128)"
SOULF_ID=""
SOULF_AX= SOULF_AY= SOULF_AZ=
SOULF_SITE_X=8384 SOULF_SITE_Z=-128
for site in "8384 -128" "8256 -64" "7872 -64"; do
    read -r sfx0 sfz0 <<< "$site"
    ctl tp "$sfx0" 80 "$sfz0" >/dev/null; ctl wait 10 >/dev/null
    SOULF_TOP=$(column_top "$sfx0" "$sfz0")
    SOULF_TOP7=$(column_top $(( (sfx0/16)*16 + 7 )) $(( (sfx0/16)*16 + 7 )))
    echo "candidate site $sfx0 $sfz0 centre-top=$SOULF_TOP chunk+7-top=$SOULF_TOP7 (checked before placing)"
    is_low_top "$SOULF_TOP" || { echo "centre-top $SOULF_TOP is not low/non-liquid; skipping site $sfx0 $sfz0"; continue; }
    BEFORE_SOULF=$(scan_max3 "$sfx0" 64 "$sfz0" minecraft:deepslate_brick_slab)
    echo "candidate site $sfx0 $sfz0: before minecraft:deepslate_brick_slab=$BEFORE_SOULF"
    [ "$BEFORE_SOULF" = 0 ] || { echo "site $sfx0 $sfz0 already has deepslate_brick_slab; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:soul_fire $sfx0 64 $sfz0" | jq -r '.chat | join("\n")')
    echo "place mns:soul_fire at $sfx0 $sfz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:soul_fire"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r SOULF_AX SOULF_AY SOULF_AZ <<< "$ANCHOR"
        SOULF_ID="$sfx0 $sfz0"
        SOULF_SITE_X=$sfx0 SOULF_SITE_Z=$sfz0
        echo "soul_fire anchor: $ANCHOR"
        break
    fi
    echo "site $sfx0 $sfz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$SOULF_ID" ] || fail "mns:soul_fire placed at no candidate site (every site refused, had deepslate_brick_slab, or was not low)"
ctl wait 40 >/dev/null
SOULF_AFTER=$(scan_max3 "$SOULF_AX" "$SOULF_AY" "$SOULF_AZ" minecraft:deepslate_brick_slab)
echo "after mns:soul_fire at anchor $SOULF_AX $SOULF_AY $SOULF_AZ: minecraft:deepslate_brick_slab=$SOULF_AFTER (threshold 46 = half of the exact template count 92)"
[ "$SOULF_AFTER" -ge 46 ] || fail "only $SOULF_AFTER deepslate_brick_slab after placing mns:soul_fire (need >= 46)"
SOULF_POS=$({
    find_positions minecraft:deepslate_brick_slab "$SOULF_AX" "$SOULF_AY" "$SOULF_AZ" 48
    find_positions minecraft:deepslate_brick_slab "$SOULF_AX" $((SOULF_AY + 16)) "$SOULF_AZ" 48
    find_positions minecraft:deepslate_brick_slab "$SOULF_AX" $((SOULF_AY + 32)) "$SOULF_AZ" 48
} | sort -u | head -1)
if [ -z "$SOULF_POS" ]; then
    echo "soul_fire: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    SOULF_POS=$({ find_grid minecraft:deepslate_brick_slab "$SOULF_AX" "$SOULF_AY" "$SOULF_AZ"; } | sort -u | head -1)
fi
echo "soul_fire first signature position: $SOULF_POS"
[ -n "$SOULF_POS" ] || fail "no deepslate_brick_slab position found after placing mns:soul_fire near anchor $SOULF_AX $SOULF_AY $SOULF_AZ"
read -r SFPX SFPY SFPZ <<< "$SOULF_POS"
SOULF_READBACK=$(poll_block_eq "$SFPX" "$SFPY" "$SFPZ" minecraft:deepslate_brick_slab)
echo "ctl block readback at soul_fire signature position $SFPX $SFPY $SFPZ: $SOULF_READBACK (expected minecraft:deepslate_brick_slab)"
[ "$SOULF_READBACK" = "minecraft:deepslate_brick_slab" ] \
    || fail "the soul_fire signature position $SFPX $SFPY $SFPZ reads $SOULF_READBACK by ctl block, not minecraft:deepslate_brick_slab"

if [ ${SELFTEST} = structure ]; then
    # (inversion moved to leg AB below, slice 11: the newest readback)
    say "selftest: leg Y assertion passed; the SELFTEST inversion now sits on leg AB"
fi

say "Z. mns:medium_warped_well placement (36 warped_slab in its single template)"
echo "expected: centre-top checked before placing (low: y<=80, non-liquid); before minecraft:warped_slab=0 at the accepted site (fresh east of x=8448); after >= 18 (half of the exact template count 36) by scan_max3 at anchor/+16/+32 and minecraft:barrel >= 1 (the lower side piece attached); polled ctl block signature readback with +/-64 grid fallback (probe-sweep6-slice11.log: site 9728,0 centre-top minecraft:grass_block@71, chunk+7-top minecraft:birch_leaves@76, after=36 exact, barrel=1, lava=48, first position 9725 73 0; refusals at 8960,0/9472,64 were chunk+7 water@62)"
WWELL_ID=""
WWELL_AX= WWELL_AY= WWELL_AZ=
WWELL_SITE_X=9728 WWELL_SITE_Z=0
for site in "9728 0" "8960 0" "9472 64" "9984 64" "9216 64" "9856 0"; do
    read -r wzx0 wzz0 <<< "$site"
    ctl tp "$wzx0" 80 "$wzz0" >/dev/null; ctl wait 10 >/dev/null
    WWELL_TOP=$(column_top "$wzx0" "$wzz0")
    WWELL_TOP7=$(column_top $(( (wzx0/16)*16 + 7 )) $(( (wzz0/16)*16 + 7 )))
    echo "candidate site $wzx0 $wzz0 centre-top=$WWELL_TOP chunk+7-top=$WWELL_TOP7 (checked before placing)"
    is_low_top "$WWELL_TOP" || { echo "centre-top $WWELL_TOP is not low/non-liquid; skipping site $wzx0 $wzz0"; continue; }
    BEFORE_WWELL=$(scan_max3 "$wzx0" 64 "$wzz0" minecraft:warped_slab)
    echo "candidate site $wzx0 $wzz0: before minecraft:warped_slab=$BEFORE_WWELL"
    [ "$BEFORE_WWELL" = 0 ] || { echo "site $wzx0 $wzz0 already has warped_slab; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:medium_warped_well $wzx0 64 $wzz0" | jq -r '.chat | join("\n")')
    echo "place mns:medium_warped_well at $wzx0 $wzz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:medium_warped_well"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r WWELL_AX WWELL_AY WWELL_AZ <<< "$ANCHOR"
        WWELL_ID="$wzx0 $wzz0"
        WWELL_SITE_X=$wzx0 WWELL_SITE_Z=$wzz0
        echo "medium_warped_well anchor: $ANCHOR"
        break
    fi
    echo "site $wzx0 $wzz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$WWELL_ID" ] || fail "mns:medium_warped_well placed at no candidate site (every site refused, had warped_slab, or was not low)"
ctl wait 40 >/dev/null
WWELL_AFTER=$(scan_max3 "$WWELL_AX" "$WWELL_AY" "$WWELL_AZ" minecraft:warped_slab)
echo "after mns:medium_warped_well at anchor $WWELL_AX $WWELL_AY $WWELL_AZ: minecraft:warped_slab=$WWELL_AFTER (threshold 18 = half of the exact template count 36)"
[ "$WWELL_AFTER" -ge 18 ] || fail "only $WWELL_AFTER warped_slab after placing mns:medium_warped_well (need >= 18)"
WWELL_BARREL=$(scan_max3 "$WWELL_AX" "$WWELL_AY" "$WWELL_AZ" minecraft:barrel)
echo "after mns:medium_warped_well: minecraft:barrel=$WWELL_BARREL (threshold 1: the lower side piece, with its 1 barrel, must have attached)"
[ "$WWELL_BARREL" -ge 1 ] || fail "no barrel after placing mns:medium_warped_well; the lower side piece did not attach"
WWELL_POS=$({
    find_positions minecraft:warped_slab "$WWELL_AX" "$WWELL_AY" "$WWELL_AZ" 48
    find_positions minecraft:warped_slab "$WWELL_AX" $((WWELL_AY + 16)) "$WWELL_AZ" 48
    find_positions minecraft:warped_slab "$WWELL_AX" $((WWELL_AY + 32)) "$WWELL_AZ" 48
} | sort -u | head -1)
if [ -z "$WWELL_POS" ]; then
    echo "medium_warped_well: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    WWELL_POS=$({ find_grid minecraft:warped_slab "$WWELL_AX" "$WWELL_AY" "$WWELL_AZ"; } | sort -u | head -1)
fi
echo "medium_warped_well first signature position: $WWELL_POS"
[ -n "$WWELL_POS" ] || fail "no warped_slab position found after placing mns:medium_warped_well near anchor $WWELL_AX $WWELL_AY $WWELL_AZ"
read -r WWPX WWPY WWPZ <<< "$WWELL_POS"
WWELL_READBACK=$(poll_block_eq "$WWPX" "$WWPY" "$WWPZ" minecraft:warped_slab)
echo "ctl block readback at medium_warped_well signature position $WWPX $WWPY $WWPZ: $WWELL_READBACK (expected minecraft:warped_slab)"
[ "$WWELL_READBACK" = "minecraft:warped_slab" ] \
    || fail "the medium_warped_well signature position $WWPX $WWPY $WWPZ reads $WWELL_READBACK by ctl block, not minecraft:warped_slab"

say "AA. mns:medium_crimson_well placement (36 crimson_slab in its single template)"
echo "expected: centre-top checked before placing (low: y<=80, non-liquid); before minecraft:crimson_slab=0 at the accepted site; after >= 18 (half of the exact template count 36) by scan_max3 at anchor/+16/+32 and minecraft:barrel >= 1 (the lower side piece attached); polled ctl block signature readback with +/-64 grid fallback (probe-sweep6-slice11.log: site 9216,0 centre-top minecraft:grass_block@63, chunk+7-top minecraft:oak_leaves@70, after=36 exact, barrel=1, first position 9213 69 -1; refusal at 8832,0 was chunk+7 water@62)"
CWELL_ID=""
CWELL_AX= CWELL_AY= CWELL_AZ=
CWELL_SITE_X=9216 CWELL_SITE_Z=0
for site in "9216 0" "8832 0" "9728 64" "9984 0" "9472 0"; do
    read -r cwzx0 cwzz0 <<< "$site"
    ctl tp "$cwzx0" 80 "$cwzz0" >/dev/null; ctl wait 10 >/dev/null
    CWELL_TOP=$(column_top "$cwzx0" "$cwzz0")
    CWELL_TOP7=$(column_top $(( (cwzx0/16)*16 + 7 )) $(( (cwzz0/16)*16 + 7 )))
    echo "candidate site $cwzx0 $cwzz0 centre-top=$CWELL_TOP chunk+7-top=$CWELL_TOP7 (checked before placing)"
    is_low_top "$CWELL_TOP" || { echo "centre-top $CWELL_TOP is not low/non-liquid; skipping site $cwzx0 $cwzz0"; continue; }
    BEFORE_CWELL=$(scan_max3 "$cwzx0" 64 "$cwzz0" minecraft:crimson_slab)
    echo "candidate site $cwzx0 $cwzz0: before minecraft:crimson_slab=$BEFORE_CWELL"
    [ "$BEFORE_CWELL" = 0 ] || { echo "site $cwzx0 $cwzz0 already has crimson_slab; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:medium_crimson_well $cwzx0 64 $cwzz0" | jq -r '.chat | join("\n")')
    echo "place mns:medium_crimson_well at $cwzx0 $cwzz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:medium_crimson_well"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r CWELL_AX CWELL_AY CWELL_AZ <<< "$ANCHOR"
        CWELL_ID="$cwzx0 $cwzz0"
        CWELL_SITE_X=$cwzx0 CWELL_SITE_Z=$cwzz0
        echo "medium_crimson_well anchor: $ANCHOR"
        break
    fi
    echo "site $cwzx0 $cwzz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$CWELL_ID" ] || fail "mns:medium_crimson_well placed at no candidate site (every site refused, had crimson_slab, or was not low)"
ctl wait 40 >/dev/null
CWELL_AFTER=$(scan_max3 "$CWELL_AX" "$CWELL_AY" "$CWELL_AZ" minecraft:crimson_slab)
echo "after mns:medium_crimson_well at anchor $CWELL_AX $CWELL_AY $CWELL_AZ: minecraft:crimson_slab=$CWELL_AFTER (threshold 18 = half of the exact template count 36)"
[ "$CWELL_AFTER" -ge 18 ] || fail "only $CWELL_AFTER crimson_slab after placing mns:medium_crimson_well (need >= 18)"
CWELL_BARREL=$(scan_max3 "$CWELL_AX" "$CWELL_AY" "$CWELL_AZ" minecraft:barrel)
echo "after mns:medium_crimson_well: minecraft:barrel=$CWELL_BARREL (threshold 1: the lower side piece, with its 1 barrel, must have attached)"
[ "$CWELL_BARREL" -ge 1 ] || fail "no barrel after placing mns:medium_crimson_well; the lower side piece did not attach"
CWELL_POS=$({
    find_positions minecraft:crimson_slab "$CWELL_AX" "$CWELL_AY" "$CWELL_AZ" 48
    find_positions minecraft:crimson_slab "$CWELL_AX" $((CWELL_AY + 16)) "$CWELL_AZ" 48
    find_positions minecraft:crimson_slab "$CWELL_AX" $((CWELL_AY + 32)) "$CWELL_AZ" 48
} | sort -u | head -1)
if [ -z "$CWELL_POS" ]; then
    echo "medium_crimson_well: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    CWELL_POS=$({ find_grid minecraft:crimson_slab "$CWELL_AX" "$CWELL_AY" "$CWELL_AZ"; } | sort -u | head -1)
fi
echo "medium_crimson_well first signature position: $CWELL_POS"
[ -n "$CWELL_POS" ] || fail "no crimson_slab position found after placing mns:medium_crimson_well near anchor $CWELL_AX $CWELL_AY $CWELL_AZ"
read -r CWPX CWPY CWPZ <<< "$CWELL_POS"
CWELL_READBACK=$(poll_block_eq "$CWPX" "$CWPY" "$CWPZ" minecraft:crimson_slab)
echo "ctl block readback at medium_crimson_well signature position $CWPX $CWPY $CWPZ: $CWELL_READBACK (expected minecraft:crimson_slab)"
[ "$CWELL_READBACK" = "minecraft:crimson_slab" ] \
    || fail "the medium_crimson_well signature position $CWPX $CWPY $CWPZ reads $CWELL_READBACK by ctl block, not minecraft:crimson_slab"

say "AB. mns:smoking_shrine placement (55 polished_blackstone_brick_slab in its single template)"
echo "expected: centre-top checked before placing (low: y<=80, non-liquid); before minecraft:polished_blackstone_brick_slab=0 at the accepted site; after >= 27 (floor of half of the exact template count 55) by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep6-slice11.log: site 9984,0 centre-top minecraft:oak_leaves@71, chunk+7-top minecraft:dark_oak_leaves@76, after=55 exact, soul_campfire=9, first position 9980 70 0)"
SMOKE_ID=""
SMOKE_AX= SMOKE_AY= SMOKE_AZ=
SMOKE_SITE_X=9984 SMOKE_SITE_Z=0
for site in "9984 0" "9728 -64" "9472 -64" "10240 0"; do
    read -r smx0 smz0 <<< "$site"
    ctl tp "$smx0" 80 "$smz0" >/dev/null; ctl wait 10 >/dev/null
    SMOKE_TOP=$(column_top "$smx0" "$smz0")
    SMOKE_TOP7=$(column_top $(( (smx0/16)*16 + 7 )) $(( (smz0/16)*16 + 7 )))
    echo "candidate site $smx0 $smz0 centre-top=$SMOKE_TOP chunk+7-top=$SMOKE_TOP7 (checked before placing)"
    is_low_top "$SMOKE_TOP" || { echo "centre-top $SMOKE_TOP is not low/non-liquid; skipping site $smx0 $smz0"; continue; }
    BEFORE_SMOKE=$(scan_max3 "$smx0" 64 "$smz0" minecraft:polished_blackstone_brick_slab)
    echo "candidate site $smx0 $smz0: before minecraft:polished_blackstone_brick_slab=$BEFORE_SMOKE"
    [ "$BEFORE_SMOKE" = 0 ] || { echo "site $smx0 $smz0 already has polished_blackstone_brick_slab; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:smoking_shrine $smx0 64 $smz0" | jq -r '.chat | join("\n")')
    echo "place mns:smoking_shrine at $smx0 $smz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:smoking_shrine"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r SMOKE_AX SMOKE_AY SMOKE_AZ <<< "$ANCHOR"
        SMOKE_ID="$smx0 $smz0"
        SMOKE_SITE_X=$smx0 SMOKE_SITE_Z=$smz0
        echo "smoking_shrine anchor: $ANCHOR"
        break
    fi
    echo "site $smx0 $smz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$SMOKE_ID" ] || fail "mns:smoking_shrine placed at no candidate site (every site refused, had polished_blackstone_brick_slab, or was not low)"
ctl wait 40 >/dev/null
SMOKE_AFTER=$(scan_max3 "$SMOKE_AX" "$SMOKE_AY" "$SMOKE_AZ" minecraft:polished_blackstone_brick_slab)
echo "after mns:smoking_shrine at anchor $SMOKE_AX $SMOKE_AY $SMOKE_AZ: minecraft:polished_blackstone_brick_slab=$SMOKE_AFTER (threshold 27 = floor of half of the exact template count 55)"
[ "$SMOKE_AFTER" -ge 27 ] || fail "only $SMOKE_AFTER polished_blackstone_brick_slab after placing mns:smoking_shrine (need >= 27)"
SMOKE_POS=$({
    find_positions minecraft:polished_blackstone_brick_slab "$SMOKE_AX" "$SMOKE_AY" "$SMOKE_AZ" 48
    find_positions minecraft:polished_blackstone_brick_slab "$SMOKE_AX" $((SMOKE_AY + 16)) "$SMOKE_AZ" 48
    find_positions minecraft:polished_blackstone_brick_slab "$SMOKE_AX" $((SMOKE_AY + 32)) "$SMOKE_AZ" 48
} | sort -u | head -1)
if [ -z "$SMOKE_POS" ]; then
    echo "smoking_shrine: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    SMOKE_POS=$({ find_grid minecraft:polished_blackstone_brick_slab "$SMOKE_AX" "$SMOKE_AY" "$SMOKE_AZ"; } | sort -u | head -1)
fi
echo "smoking_shrine first signature position: $SMOKE_POS"
[ -n "$SMOKE_POS" ] || fail "no polished_blackstone_brick_slab position found after placing mns:smoking_shrine near anchor $SMOKE_AX $SMOKE_AY $SMOKE_AZ"
read -r SMPX SMPY SMPZ <<< "$SMOKE_POS"
SMOKE_READBACK=$(poll_block_eq "$SMPX" "$SMPY" "$SMPZ" minecraft:polished_blackstone_brick_slab)
echo "ctl block readback at smoking_shrine signature position $SMPX $SMPY $SMPZ: $SMOKE_READBACK (expected minecraft:polished_blackstone_brick_slab)"
[ "$SMOKE_READBACK" = "minecraft:polished_blackstone_brick_slab" ] \
    || fail "the smoking_shrine signature position $SMPX $SMPY $SMPZ reads $SMOKE_READBACK by ctl block, not minecraft:polished_blackstone_brick_slab"

if [ ${SELFTEST} = structure ]; then
    # (inversion moved to leg AE below, slice 12: the newest readback)
    say "selftest: leg AB assertion passed; the SELFTEST inversion now sits on leg AE"
fi

say "AC. mns:crimson_lava_well placement (32 polished_granite_slab in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_granite_slab=0 at the accepted site; after >= 16 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep7-slice12.log: site 10752,-64 centre-top minecraft:short_grass@72, chunk+7-top minecraft:vine@75, after=32 exact, first position 10750 75 -64)"
LAVAWELL_ID=""
LAVAWELL_AX= LAVAWELL_AY= LAVAWELL_AZ=
LAVAWELL_SITE_X=10752 LAVAWELL_SITE_Z=-64
LAVAWELL_TOP="" LAVAWELL_TOP7=""
for site in "10752 -64" "10880 0" "11008 64" "11264 0" "11520 -64" "11648 0" "11904 -128" "12032 0" "12288 -64" "12416 0" "12672 -128" "12800 0" "13056 -64" "13184 0" "13312 64"; do
    read -r lavawellx0 lavawellz0 <<< "$site"
    ctl tp "$lavawellx0" 80 "$lavawellz0" >/dev/null; ctl wait 10 >/dev/null
    LAVAWELL_TOP=$(column_top "$lavawellx0" "$lavawellz0")
    LAVAWELL_TOP7=$(column_top $(( (lavawellx0/16)*16 + 7 )) $(( (lavawellz0/16)*16 + 7 )))
    echo "candidate site $lavawellx0 $lavawellz0 centre-top=$LAVAWELL_TOP chunk+7-top=$LAVAWELL_TOP7 (checked before placing)"
    is_low_top "$LAVAWELL_TOP" && is_low_top "$LAVAWELL_TOP7" || { echo "centre-top $LAVAWELL_TOP or chunk+7-top $LAVAWELL_TOP7 is not low/non-liquid; skipping site $lavawellx0 $lavawellz0"; continue; }
    BEFORE_LAVAWELL=$(scan_max3 "$lavawellx0" 64 "$lavawellz0" minecraft:polished_granite_slab)
    echo "candidate site $lavawellx0 $lavawellz0: before minecraft:polished_granite_slab=$BEFORE_LAVAWELL"
    [ "$BEFORE_LAVAWELL" = 0 ] || { echo "site $lavawellx0 $lavawellz0 already has minecraft:polished_granite_slab; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:crimson_lava_well $lavawellx0 64 $lavawellz0" | jq -r '.chat | join("\n")')
    echo "place mns:crimson_lava_well at $lavawellx0 $lavawellz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:crimson_lava_well"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r LAVAWELL_AX LAVAWELL_AY LAVAWELL_AZ <<< "$ANCHOR"
        LAVAWELL_ID="$lavawellx0 $lavawellz0"
        LAVAWELL_SITE_X=$lavawellx0 LAVAWELL_SITE_Z=$lavawellz0
        echo "crimson_lava_well anchor: $ANCHOR"
        break
    fi
    echo "site $lavawellx0 $lavawellz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$LAVAWELL_ID" ] || fail "mns:crimson_lava_well placed at no candidate site (every site refused, had minecraft:polished_granite_slab, or was not low)"
ctl wait 40 >/dev/null
LAVAWELL_AFTER=$(scan_max3 "$LAVAWELL_AX" "$LAVAWELL_AY" "$LAVAWELL_AZ" minecraft:polished_granite_slab)
echo "after mns:crimson_lava_well at anchor $LAVAWELL_AX $LAVAWELL_AY $LAVAWELL_AZ: minecraft:polished_granite_slab=$LAVAWELL_AFTER (threshold 16 = half of the exact template count 32)"
[ "$LAVAWELL_AFTER" -ge 16 ] || fail "only $LAVAWELL_AFTER minecraft:polished_granite_slab after placing mns:crimson_lava_well (need >= 16)"
LAVAWELL_POS=$({
    find_positions minecraft:polished_granite_slab "$LAVAWELL_AX" "$LAVAWELL_AY" "$LAVAWELL_AZ" 48
    find_positions minecraft:polished_granite_slab "$LAVAWELL_AX" $(( LAVAWELL_AY + 16 )) "$LAVAWELL_AZ" 48
    find_positions minecraft:polished_granite_slab "$LAVAWELL_AX" $(( LAVAWELL_AY + 32 )) "$LAVAWELL_AZ" 48
} | sort -u | head -1)
if [ -z "$LAVAWELL_POS" ]; then
    echo "crimson_lava_well: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    LAVAWELL_POS=$({ find_grid minecraft:polished_granite_slab "$LAVAWELL_AX" "$LAVAWELL_AY" "$LAVAWELL_AZ"; } | sort -u | head -1)
fi
echo "crimson_lava_well first signature position: $LAVAWELL_POS"
[ -n "$LAVAWELL_POS" ] || fail "no minecraft:polished_granite_slab position found after placing mns:crimson_lava_well near anchor $LAVAWELL_AX $LAVAWELL_AY $LAVAWELL_AZ"
read -r LAVAWELLPX LAVAWELLPY LAVAWELLPZ <<< "$LAVAWELL_POS"
LAVAWELL_READBACK=$(poll_block_eq "$LAVAWELLPX" "$LAVAWELLPY" "$LAVAWELLPZ" minecraft:polished_granite_slab)
echo "ctl block readback at crimson_lava_well signature position $LAVAWELLPX $LAVAWELLPY $LAVAWELLPZ: $LAVAWELL_READBACK (expected minecraft:polished_granite_slab)"
[ "$LAVAWELL_READBACK" = "minecraft:polished_granite_slab" ] \
    || fail "the crimson_lava_well signature position $LAVAWELLPX $LAVAWELLPY $LAVAWELLPZ reads $LAVAWELL_READBACK by ctl block, not minecraft:polished_granite_slab"

say "AD. mns:warped_dome placement (192 warped_slab in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:warped_slab=0 at the accepted site; after >= 96 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep7-slice12.log: site 11264,-64 centre-top minecraft:sand@63, chunk+7-top minecraft:sand@64, after=192 exact, first position 11261 74 -64)"
WDOME_ID=""
WDOME_AX= WDOME_AY= WDOME_AZ=
WDOME_SITE_X=11264 WDOME_SITE_Z=-64
WDOME_TOP="" WDOME_TOP7=""
for site in "11264 -64" "11648 64" "12032 -128" "12416 128" "12800 -64" "13184 64"; do
    read -r wdomex0 wdomez0 <<< "$site"
    ctl tp "$wdomex0" 80 "$wdomez0" >/dev/null; ctl wait 10 >/dev/null
    WDOME_TOP=$(column_top "$wdomex0" "$wdomez0")
    WDOME_TOP7=$(column_top $(( (wdomex0/16)*16 + 7 )) $(( (wdomez0/16)*16 + 7 )))
    echo "candidate site $wdomex0 $wdomez0 centre-top=$WDOME_TOP chunk+7-top=$WDOME_TOP7 (checked before placing)"
    is_low_top "$WDOME_TOP" && is_low_top "$WDOME_TOP7" || { echo "centre-top $WDOME_TOP or chunk+7-top $WDOME_TOP7 is not low/non-liquid; skipping site $wdomex0 $wdomez0"; continue; }
    BEFORE_WDOME=$(scan_max3 "$wdomex0" 64 "$wdomez0" minecraft:warped_slab)
    echo "candidate site $wdomex0 $wdomez0: before minecraft:warped_slab=$BEFORE_WDOME"
    [ "$BEFORE_WDOME" = 0 ] || { echo "site $wdomex0 $wdomez0 already has minecraft:warped_slab; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:warped_dome $wdomex0 64 $wdomez0" | jq -r '.chat | join("\n")')
    echo "place mns:warped_dome at $wdomex0 $wdomez0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:warped_dome"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r WDOME_AX WDOME_AY WDOME_AZ <<< "$ANCHOR"
        WDOME_ID="$wdomex0 $wdomez0"
        WDOME_SITE_X=$wdomex0 WDOME_SITE_Z=$wdomez0
        echo "warped_dome anchor: $ANCHOR"
        break
    fi
    echo "site $wdomex0 $wdomez0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$WDOME_ID" ] || fail "mns:warped_dome placed at no candidate site (every site refused, had minecraft:warped_slab, or was not low)"
ctl wait 40 >/dev/null
WDOME_AFTER=$(scan_max3 "$WDOME_AX" "$WDOME_AY" "$WDOME_AZ" minecraft:warped_slab)
echo "after mns:warped_dome at anchor $WDOME_AX $WDOME_AY $WDOME_AZ: minecraft:warped_slab=$WDOME_AFTER (threshold 96 = half of the exact template count 192)"
[ "$WDOME_AFTER" -ge 96 ] || fail "only $WDOME_AFTER minecraft:warped_slab after placing mns:warped_dome (need >= 96)"
WDOME_POS=$({
    find_positions minecraft:warped_slab "$WDOME_AX" "$WDOME_AY" "$WDOME_AZ" 48
    find_positions minecraft:warped_slab "$WDOME_AX" $(( WDOME_AY + 16 )) "$WDOME_AZ" 48
    find_positions minecraft:warped_slab "$WDOME_AX" $(( WDOME_AY + 32 )) "$WDOME_AZ" 48
} | sort -u | head -1)
if [ -z "$WDOME_POS" ]; then
    echo "warped_dome: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    WDOME_POS=$({ find_grid minecraft:warped_slab "$WDOME_AX" "$WDOME_AY" "$WDOME_AZ"; } | sort -u | head -1)
fi
echo "warped_dome first signature position: $WDOME_POS"
[ -n "$WDOME_POS" ] || fail "no minecraft:warped_slab position found after placing mns:warped_dome near anchor $WDOME_AX $WDOME_AY $WDOME_AZ"
read -r WDOMEPX WDOMEPY WDOMEPZ <<< "$WDOME_POS"
WDOME_READBACK=$(poll_block_eq "$WDOMEPX" "$WDOMEPY" "$WDOMEPZ" minecraft:warped_slab)
echo "ctl block readback at warped_dome signature position $WDOMEPX $WDOMEPY $WDOMEPZ: $WDOME_READBACK (expected minecraft:warped_slab)"
[ "$WDOME_READBACK" = "minecraft:warped_slab" ] \
    || fail "the warped_dome signature position $WDOMEPX $WDOMEPY $WDOMEPZ reads $WDOME_READBACK by ctl block, not minecraft:warped_slab"

say "AE. mns:large_blackstone_walls placement (61 cracked_polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:cracked_polished_blackstone_bricks=0 at the accepted site; after >= 30 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep7-slice12.log: site 10496,128 centre-top minecraft:dark_oak_leaves@71, chunk+7-top minecraft:dark_oak_leaves@75, after=61 exact, first position 10487 67 129)"
LBWALL_ID=""
LBWALL_AX= LBWALL_AY= LBWALL_AZ=
LBWALL_SITE_X=10496 LBWALL_SITE_Z=128
LBWALL_TOP="" LBWALL_TOP7=""
for site in "10496 128" "10880 -64" "11264 128" "11648 -128" "12032 64" "12416 -64" "12800 128" "13184 -64"; do
    read -r lbwallx0 lbwallz0 <<< "$site"
    ctl tp "$lbwallx0" 80 "$lbwallz0" >/dev/null; ctl wait 10 >/dev/null
    LBWALL_TOP=$(column_top "$lbwallx0" "$lbwallz0")
    LBWALL_TOP7=$(column_top $(( (lbwallx0/16)*16 + 7 )) $(( (lbwallz0/16)*16 + 7 )))
    echo "candidate site $lbwallx0 $lbwallz0 centre-top=$LBWALL_TOP chunk+7-top=$LBWALL_TOP7 (checked before placing)"
    is_low_top "$LBWALL_TOP" && is_low_top "$LBWALL_TOP7" || { echo "centre-top $LBWALL_TOP or chunk+7-top $LBWALL_TOP7 is not low/non-liquid; skipping site $lbwallx0 $lbwallz0"; continue; }
    BEFORE_LBWALL=$(scan_max3 "$lbwallx0" 64 "$lbwallz0" minecraft:cracked_polished_blackstone_bricks)
    echo "candidate site $lbwallx0 $lbwallz0: before minecraft:cracked_polished_blackstone_bricks=$BEFORE_LBWALL"
    [ "$BEFORE_LBWALL" = 0 ] || { echo "site $lbwallx0 $lbwallz0 already has minecraft:cracked_polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:large_blackstone_walls $lbwallx0 64 $lbwallz0" | jq -r '.chat | join("\n")')
    echo "place mns:large_blackstone_walls at $lbwallx0 $lbwallz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:large_blackstone_walls"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r LBWALL_AX LBWALL_AY LBWALL_AZ <<< "$ANCHOR"
        LBWALL_ID="$lbwallx0 $lbwallz0"
        LBWALL_SITE_X=$lbwallx0 LBWALL_SITE_Z=$lbwallz0
        echo "large_blackstone_walls anchor: $ANCHOR"
        break
    fi
    echo "site $lbwallx0 $lbwallz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$LBWALL_ID" ] || fail "mns:large_blackstone_walls placed at no candidate site (every site refused, had minecraft:cracked_polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
LBWALL_AFTER=$(scan_max3 "$LBWALL_AX" "$LBWALL_AY" "$LBWALL_AZ" minecraft:cracked_polished_blackstone_bricks)
echo "after mns:large_blackstone_walls at anchor $LBWALL_AX $LBWALL_AY $LBWALL_AZ: minecraft:cracked_polished_blackstone_bricks=$LBWALL_AFTER (threshold 30 = floor of half of the exact template count 61)"
[ "$LBWALL_AFTER" -ge 30 ] || fail "only $LBWALL_AFTER minecraft:cracked_polished_blackstone_bricks after placing mns:large_blackstone_walls (need >= 30)"
LBWALL_POS=$({
    find_positions minecraft:cracked_polished_blackstone_bricks "$LBWALL_AX" "$LBWALL_AY" "$LBWALL_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$LBWALL_AX" $(( LBWALL_AY + 16 )) "$LBWALL_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$LBWALL_AX" $(( LBWALL_AY + 32 )) "$LBWALL_AZ" 48
} | sort -u | head -1)
if [ -z "$LBWALL_POS" ]; then
    echo "large_blackstone_walls: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    LBWALL_POS=$({ find_grid minecraft:cracked_polished_blackstone_bricks "$LBWALL_AX" "$LBWALL_AY" "$LBWALL_AZ"; } | sort -u | head -1)
fi
echo "large_blackstone_walls first signature position: $LBWALL_POS"
[ -n "$LBWALL_POS" ] || fail "no minecraft:cracked_polished_blackstone_bricks position found after placing mns:large_blackstone_walls near anchor $LBWALL_AX $LBWALL_AY $LBWALL_AZ"
read -r LBWALLPX LBWALLPY LBWALLPZ <<< "$LBWALL_POS"
LBWALL_READBACK=$(poll_block_eq "$LBWALLPX" "$LBWALLPY" "$LBWALLPZ" minecraft:cracked_polished_blackstone_bricks)
echo "ctl block readback at large_blackstone_walls signature position $LBWALLPX $LBWALLPY $LBWALLPZ: $LBWALL_READBACK (expected minecraft:cracked_polished_blackstone_bricks)"
[ "$LBWALL_READBACK" = "minecraft:cracked_polished_blackstone_bricks" ] \
    || fail "the large_blackstone_walls signature position $LBWALLPX $LBWALLPY $LBWALLPZ reads $LBWALL_READBACK by ctl block, not minecraft:cracked_polished_blackstone_bricks"

if [ ${SELFTEST} = structure ]; then
    # (inversion moved to leg AH below, slice 13: the newest readback)
    say "selftest: leg AE assertion passed; the SELFTEST inversion now sits on leg AH"
fi

say "AF. mns:circle_nether_brick placement (39 cracked_nether_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:cracked_nether_bricks=0 at the accepted site; after >= 19 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep8-slice13.log: site 13824,64 centre-top minecraft:sand@67, chunk+7-top minecraft:sand@67, after=39 exact, first position 13816 70 63; 13696,0 skipped, both tops minecraft:water@62)"
CIRCLE_ID=""
CIRCLE_AX= CIRCLE_AY= CIRCLE_AZ=
CIRCLE_SITE_X=13824 CIRCLE_SITE_Z=64
CIRCLE_TOP="" CIRCLE_TOP7=""
for site in "13824 64" "13696 0" "13952 -64" "14080 0" "14208 64" "14336 -64" "14464 0"; do
    read -r circlex0 circlez0 <<< "$site"
    ctl tp "$circlex0" 80 "$circlez0" >/dev/null; ctl wait 10 >/dev/null
    CIRCLE_TOP=$(column_top "$circlex0" "$circlez0")
    CIRCLE_TOP7=$(column_top $(( (circlex0/16)*16 + 7 )) $(( (circlez0/16)*16 + 7 )))
    echo "candidate site $circlex0 $circlez0 centre-top=$CIRCLE_TOP chunk+7-top=$CIRCLE_TOP7 (checked before placing)"
    is_low_top "$CIRCLE_TOP" && is_low_top "$CIRCLE_TOP7" || { echo "centre-top $CIRCLE_TOP or chunk+7-top $CIRCLE_TOP7 is not low/non-liquid; skipping site $circlex0 $circlez0"; continue; }
    BEFORE_CIRCLE=$(scan_max3 "$circlex0" 64 "$circlez0" minecraft:cracked_nether_bricks)
    echo "candidate site $circlex0 $circlez0: before minecraft:cracked_nether_bricks=$BEFORE_CIRCLE"
    [ "$BEFORE_CIRCLE" = 0 ] || { echo "site $circlex0 $circlez0 already has minecraft:cracked_nether_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:circle_nether_brick $circlex0 64 $circlez0" | jq -r '.chat | join("\n")')
    echo "place mns:circle_nether_brick at $circlex0 $circlez0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:circle_nether_brick"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r CIRCLE_AX CIRCLE_AY CIRCLE_AZ <<< "$ANCHOR"
        CIRCLE_ID="$circlex0 $circlez0"
        CIRCLE_SITE_X=$circlex0 CIRCLE_SITE_Z=$circlez0
        echo "circle_nether_brick anchor: $ANCHOR"
        break
    fi
    echo "site $circlex0 $circlez0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$CIRCLE_ID" ] || fail "mns:circle_nether_brick placed at no candidate site (every site refused, had minecraft:cracked_nether_bricks, or was not low)"
ctl wait 40 >/dev/null
CIRCLE_AFTER=$(scan_max3 "$CIRCLE_AX" "$CIRCLE_AY" "$CIRCLE_AZ" minecraft:cracked_nether_bricks)
echo "after mns:circle_nether_brick at anchor $CIRCLE_AX $CIRCLE_AY $CIRCLE_AZ: minecraft:cracked_nether_bricks=$CIRCLE_AFTER (threshold 19 = floor of half of the exact template count 39)"
[ "$CIRCLE_AFTER" -ge 19 ] || fail "only $CIRCLE_AFTER minecraft:cracked_nether_bricks after placing mns:circle_nether_brick (need >= 19)"
CIRCLE_POS=$({
    find_positions minecraft:cracked_nether_bricks "$CIRCLE_AX" "$CIRCLE_AY" "$CIRCLE_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$CIRCLE_AX" $(( CIRCLE_AY + 16 )) "$CIRCLE_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$CIRCLE_AX" $(( CIRCLE_AY + 32 )) "$CIRCLE_AZ" 48
} | sort -u | head -1)
if [ -z "$CIRCLE_POS" ]; then
    echo "circle_nether_brick: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    CIRCLE_POS=$({ find_grid minecraft:cracked_nether_bricks "$CIRCLE_AX" "$CIRCLE_AY" "$CIRCLE_AZ"; } | sort -u | head -1)
fi
echo "circle_nether_brick first signature position: $CIRCLE_POS"
[ -n "$CIRCLE_POS" ] || fail "no minecraft:cracked_nether_bricks position found after placing mns:circle_nether_brick near anchor $CIRCLE_AX $CIRCLE_AY $CIRCLE_AZ"
read -r CIRCLEPX CIRCLEPY CIRCLEPZ <<< "$CIRCLE_POS"
CIRCLE_READBACK=$(poll_block_eq "$CIRCLEPX" "$CIRCLEPY" "$CIRCLEPZ" minecraft:cracked_nether_bricks)
echo "ctl block readback at circle_nether_brick signature position $CIRCLEPX $CIRCLEPY $CIRCLEPZ: $CIRCLE_READBACK (expected minecraft:cracked_nether_bricks)"
[ "$CIRCLE_READBACK" = "minecraft:cracked_nether_bricks" ] \
    || fail "the circle_nether_brick signature position $CIRCLEPX $CIRCLEPY $CIRCLEPZ reads $CIRCLE_READBACK by ctl block, not minecraft:cracked_nether_bricks"

say "AG. mns:large_nether_brick placement (33 cracked_nether_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:cracked_nether_bricks=0 at the accepted site; after >= 16 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep8-slice13.log: site 13696,-128 centre-top minecraft:sand@63, chunk+7-top minecraft:sand@62, after=33 exact, first position 13694 64 -130)"
LARGEBRICK_ID=""
LARGEBRICK_AX= LARGEBRICK_AY= LARGEBRICK_AZ=
LARGEBRICK_SITE_X=13696 LARGEBRICK_SITE_Z=-128
LARGEBRICK_TOP="" LARGEBRICK_TOP7=""
for site in "13696 -128" "13952 128" "14208 -64" "14464 64"; do
    read -r largebrickx0 largebrickz0 <<< "$site"
    ctl tp "$largebrickx0" 80 "$largebrickz0" >/dev/null; ctl wait 10 >/dev/null
    LARGEBRICK_TOP=$(column_top "$largebrickx0" "$largebrickz0")
    LARGEBRICK_TOP7=$(column_top $(( (largebrickx0/16)*16 + 7 )) $(( (largebrickz0/16)*16 + 7 )))
    echo "candidate site $largebrickx0 $largebrickz0 centre-top=$LARGEBRICK_TOP chunk+7-top=$LARGEBRICK_TOP7 (checked before placing)"
    is_low_top "$LARGEBRICK_TOP" && is_low_top "$LARGEBRICK_TOP7" || { echo "centre-top $LARGEBRICK_TOP or chunk+7-top $LARGEBRICK_TOP7 is not low/non-liquid; skipping site $largebrickx0 $largebrickz0"; continue; }
    BEFORE_LARGEBRICK=$(scan_max3 "$largebrickx0" 64 "$largebrickz0" minecraft:cracked_nether_bricks)
    echo "candidate site $largebrickx0 $largebrickz0: before minecraft:cracked_nether_bricks=$BEFORE_LARGEBRICK"
    [ "$BEFORE_LARGEBRICK" = 0 ] || { echo "site $largebrickx0 $largebrickz0 already has minecraft:cracked_nether_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:large_nether_brick $largebrickx0 64 $largebrickz0" | jq -r '.chat | join("\n")')
    echo "place mns:large_nether_brick at $largebrickx0 $largebrickz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:large_nether_brick"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r LARGEBRICK_AX LARGEBRICK_AY LARGEBRICK_AZ <<< "$ANCHOR"
        LARGEBRICK_ID="$largebrickx0 $largebrickz0"
        LARGEBRICK_SITE_X=$largebrickx0 LARGEBRICK_SITE_Z=$largebrickz0
        echo "large_nether_brick anchor: $ANCHOR"
        break
    fi
    echo "site $largebrickx0 $largebrickz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$LARGEBRICK_ID" ] || fail "mns:large_nether_brick placed at no candidate site (every site refused, had minecraft:cracked_nether_bricks, or was not low)"
ctl wait 40 >/dev/null
LARGEBRICK_AFTER=$(scan_max3 "$LARGEBRICK_AX" "$LARGEBRICK_AY" "$LARGEBRICK_AZ" minecraft:cracked_nether_bricks)
echo "after mns:large_nether_brick at anchor $LARGEBRICK_AX $LARGEBRICK_AY $LARGEBRICK_AZ: minecraft:cracked_nether_bricks=$LARGEBRICK_AFTER (threshold 16 = floor of half of the exact template count 33)"
[ "$LARGEBRICK_AFTER" -ge 16 ] || fail "only $LARGEBRICK_AFTER minecraft:cracked_nether_bricks after placing mns:large_nether_brick (need >= 16)"
LARGEBRICK_POS=$({
    find_positions minecraft:cracked_nether_bricks "$LARGEBRICK_AX" "$LARGEBRICK_AY" "$LARGEBRICK_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$LARGEBRICK_AX" $(( LARGEBRICK_AY + 16 )) "$LARGEBRICK_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$LARGEBRICK_AX" $(( LARGEBRICK_AY + 32 )) "$LARGEBRICK_AZ" 48
} | sort -u | head -1)
if [ -z "$LARGEBRICK_POS" ]; then
    echo "large_nether_brick: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    LARGEBRICK_POS=$({ find_grid minecraft:cracked_nether_bricks "$LARGEBRICK_AX" "$LARGEBRICK_AY" "$LARGEBRICK_AZ"; } | sort -u | head -1)
fi
echo "large_nether_brick first signature position: $LARGEBRICK_POS"
[ -n "$LARGEBRICK_POS" ] || fail "no minecraft:cracked_nether_bricks position found after placing mns:large_nether_brick near anchor $LARGEBRICK_AX $LARGEBRICK_AY $LARGEBRICK_AZ"
read -r LARGEBRICKPX LARGEBRICKPY LARGEBRICKPZ <<< "$LARGEBRICK_POS"
LARGEBRICK_READBACK=$(poll_block_eq "$LARGEBRICKPX" "$LARGEBRICKPY" "$LARGEBRICKPZ" minecraft:cracked_nether_bricks)
echo "ctl block readback at large_nether_brick signature position $LARGEBRICKPX $LARGEBRICKPY $LARGEBRICKPZ: $LARGEBRICK_READBACK (expected minecraft:cracked_nether_bricks)"
[ "$LARGEBRICK_READBACK" = "minecraft:cracked_nether_bricks" ] \
    || fail "the large_nether_brick signature position $LARGEBRICKPX $LARGEBRICKPY $LARGEBRICKPZ reads $LARGEBRICK_READBACK by ctl block, not minecraft:cracked_nether_bricks"

say "AH. mns:lava_pool placement (80 nether_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:nether_bricks=0 at the accepted site; after >= 40 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep8-slice13.log: site 14208,-128 centre-top minecraft:grass_block@65, chunk+7-top minecraft:grass_block@69, after=80 exact, soul_sand=56 with the lower piece, first position 14202 68 -128; 13696,128 and 13952,0 skipped before placing, chunk+7-top minecraft:water@62)"
LAVAPOOL_ID=""
LAVAPOOL_AX= LAVAPOOL_AY= LAVAPOOL_AZ=
LAVAPOOL_SITE_X=14208 LAVAPOOL_SITE_Z=-128
LAVAPOOL_TOP="" LAVAPOOL_TOP7=""
for site in "14208 -128" "13696 128" "13952 0" "14464 -64"; do
    read -r lavapoolx0 lavapoolz0 <<< "$site"
    ctl tp "$lavapoolx0" 80 "$lavapoolz0" >/dev/null; ctl wait 10 >/dev/null
    LAVAPOOL_TOP=$(column_top "$lavapoolx0" "$lavapoolz0")
    LAVAPOOL_TOP7=$(column_top $(( (lavapoolx0/16)*16 + 7 )) $(( (lavapoolz0/16)*16 + 7 )))
    echo "candidate site $lavapoolx0 $lavapoolz0 centre-top=$LAVAPOOL_TOP chunk+7-top=$LAVAPOOL_TOP7 (checked before placing)"
    is_low_top "$LAVAPOOL_TOP" && is_low_top "$LAVAPOOL_TOP7" || { echo "centre-top $LAVAPOOL_TOP or chunk+7-top $LAVAPOOL_TOP7 is not low/non-liquid; skipping site $lavapoolx0 $lavapoolz0"; continue; }
    BEFORE_LAVAPOOL=$(scan_max3 "$lavapoolx0" 64 "$lavapoolz0" minecraft:nether_bricks)
    echo "candidate site $lavapoolx0 $lavapoolz0: before minecraft:nether_bricks=$BEFORE_LAVAPOOL"
    [ "$BEFORE_LAVAPOOL" = 0 ] || { echo "site $lavapoolx0 $lavapoolz0 already has minecraft:nether_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:lava_pool $lavapoolx0 64 $lavapoolz0" | jq -r '.chat | join("\n")')
    echo "place mns:lava_pool at $lavapoolx0 $lavapoolz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:lava_pool"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r LAVAPOOL_AX LAVAPOOL_AY LAVAPOOL_AZ <<< "$ANCHOR"
        LAVAPOOL_ID="$lavapoolx0 $lavapoolz0"
        LAVAPOOL_SITE_X=$lavapoolx0 LAVAPOOL_SITE_Z=$lavapoolz0
        echo "lava_pool anchor: $ANCHOR"
        break
    fi
    echo "site $lavapoolx0 $lavapoolz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$LAVAPOOL_ID" ] || fail "mns:lava_pool placed at no candidate site (every site refused, had minecraft:nether_bricks, or was not low)"
ctl wait 40 >/dev/null
LAVAPOOL_AFTER=$(scan_max3 "$LAVAPOOL_AX" "$LAVAPOOL_AY" "$LAVAPOOL_AZ" minecraft:nether_bricks)
echo "after mns:lava_pool at anchor $LAVAPOOL_AX $LAVAPOOL_AY $LAVAPOOL_AZ: minecraft:nether_bricks=$LAVAPOOL_AFTER (threshold 40 = half of the exact template count 80)"
[ "$LAVAPOOL_AFTER" -ge 40 ] || fail "only $LAVAPOOL_AFTER minecraft:nether_bricks after placing mns:lava_pool (need >= 40)"
LAVAPOOL_POS=$({
    find_positions minecraft:nether_bricks "$LAVAPOOL_AX" "$LAVAPOOL_AY" "$LAVAPOOL_AZ" 48
    find_positions minecraft:nether_bricks "$LAVAPOOL_AX" $(( LAVAPOOL_AY + 16 )) "$LAVAPOOL_AZ" 48
    find_positions minecraft:nether_bricks "$LAVAPOOL_AX" $(( LAVAPOOL_AY + 32 )) "$LAVAPOOL_AZ" 48
} | sort -u | head -1)
if [ -z "$LAVAPOOL_POS" ]; then
    echo "lava_pool: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    LAVAPOOL_POS=$({ find_grid minecraft:nether_bricks "$LAVAPOOL_AX" "$LAVAPOOL_AY" "$LAVAPOOL_AZ"; } | sort -u | head -1)
fi
echo "lava_pool first signature position: $LAVAPOOL_POS"
[ -n "$LAVAPOOL_POS" ] || fail "no minecraft:nether_bricks position found after placing mns:lava_pool near anchor $LAVAPOOL_AX $LAVAPOOL_AY $LAVAPOOL_AZ"
read -r LAVAPOOLPX LAVAPOOLPY LAVAPOOLPZ <<< "$LAVAPOOL_POS"
LAVAPOOL_READBACK=$(poll_block_eq "$LAVAPOOLPX" "$LAVAPOOLPY" "$LAVAPOOLPZ" minecraft:nether_bricks)
echo "ctl block readback at lava_pool signature position $LAVAPOOLPX $LAVAPOOLPY $LAVAPOOLPZ: $LAVAPOOL_READBACK (expected minecraft:nether_bricks)"
[ "$LAVAPOOL_READBACK" = "minecraft:nether_bricks" ] \
    || fail "the lava_pool signature position $LAVAPOOLPX $LAVAPOOLPY $LAVAPOOLPZ reads $LAVAPOOL_READBACK by ctl block, not minecraft:nether_bricks"

if [ ${SELFTEST} = structure ]; then
    # (inversion moved to leg AN below, slice 15: the newest readback)
    say "selftest: leg AH assertion passed; the SELFTEST inversion now sits on leg AN"
fi

say "AI. mns:circle_blackstone placement (22 polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 11 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep9-slice14.log: site 17152,-64 centre-top minecraft:grass_block@62, chunk+7-top minecraft:spruce_leaves@68, after=22 exact, first position 17148 63 -64; 16896,0 skipped, both tops minecraft:water@62, and 17024,64 skipped, centre-top minecraft:spruce_leaves@104)"
CBSTONE_ID=""
CBSTONE_AX= CBSTONE_AY= CBSTONE_AZ=
CBSTONE_SITE_X=17152 CBSTONE_SITE_Z=-64
CBSTONE_TOP="" CBSTONE_TOP7=""
for site in "17152 -64" "16896 0" "17024 64" "17280 128" "17408 -128" "17536 0" "17664 0" "17792 64" "17920 -64" "18048 128"; do
    read -r cbstonex0 cbstonez0 <<< "$site"
    ctl tp "$cbstonex0" 80 "$cbstonez0" >/dev/null; ctl wait 10 >/dev/null
    CBSTONE_TOP=$(column_top "$cbstonex0" "$cbstonez0")
    CBSTONE_TOP7=$(column_top $(( (cbstonex0/16)*16 + 7 )) $(( (cbstonez0/16)*16 + 7 )))
    echo "candidate site $cbstonex0 $cbstonez0 centre-top=$CBSTONE_TOP chunk+7-top=$CBSTONE_TOP7 (checked before placing)"
    is_low_top "$CBSTONE_TOP" && is_low_top "$CBSTONE_TOP7" || { echo "centre-top $CBSTONE_TOP or chunk+7-top $CBSTONE_TOP7 is not low/non-liquid; skipping site $cbstonex0 $cbstonez0"; continue; }
    BEFORE_CBSTONE=$(scan_max3 "$cbstonex0" 64 "$cbstonez0" minecraft:polished_blackstone_bricks)
    echo "candidate site $cbstonex0 $cbstonez0: before minecraft:polished_blackstone_bricks=$BEFORE_CBSTONE"
    [ "$BEFORE_CBSTONE" = 0 ] || { echo "site $cbstonex0 $cbstonez0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:circle_blackstone $cbstonex0 64 $cbstonez0" | jq -r '.chat | join("\n")')
    echo "place mns:circle_blackstone at $cbstonex0 $cbstonez0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:circle_blackstone"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r CBSTONE_AX CBSTONE_AY CBSTONE_AZ <<< "$ANCHOR"
        CBSTONE_ID="$cbstonex0 $cbstonez0"
        CBSTONE_SITE_X=$cbstonex0 CBSTONE_SITE_Z=$cbstonez0
        echo "circle_blackstone anchor: $ANCHOR"
        break
    fi
    echo "site $cbstonex0 $cbstonez0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$CBSTONE_ID" ] || fail "mns:circle_blackstone placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
CBSTONE_AFTER=$(scan_max3 "$CBSTONE_AX" "$CBSTONE_AY" "$CBSTONE_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:circle_blackstone at anchor $CBSTONE_AX $CBSTONE_AY $CBSTONE_AZ: minecraft:polished_blackstone_bricks=$CBSTONE_AFTER (threshold 11 = half of the exact template count 22)"
[ "$CBSTONE_AFTER" -ge 11 ] || fail "only $CBSTONE_AFTER minecraft:polished_blackstone_bricks after placing mns:circle_blackstone (need >= 11)"
CBSTONE_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$CBSTONE_AX" "$CBSTONE_AY" "$CBSTONE_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$CBSTONE_AX" $(( CBSTONE_AY + 16 )) "$CBSTONE_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$CBSTONE_AX" $(( CBSTONE_AY + 32 )) "$CBSTONE_AZ" 48
} | sort -u | head -1)
if [ -z "$CBSTONE_POS" ]; then
    echo "circle_blackstone: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    CBSTONE_POS=$({ find_grid minecraft:polished_blackstone_bricks "$CBSTONE_AX" "$CBSTONE_AY" "$CBSTONE_AZ"; } | sort -u | head -1)
fi
echo "circle_blackstone first signature position: $CBSTONE_POS"
[ -n "$CBSTONE_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:circle_blackstone near anchor $CBSTONE_AX $CBSTONE_AY $CBSTONE_AZ"
read -r CBSTONEPX CBSTONEPY CBSTONEPZ <<< "$CBSTONE_POS"
CBSTONE_READBACK=$(poll_block_eq "$CBSTONEPX" "$CBSTONEPY" "$CBSTONEPZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at circle_blackstone signature position $CBSTONEPX $CBSTONEPY $CBSTONEPZ: $CBSTONE_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$CBSTONE_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the circle_blackstone signature position $CBSTONEPX $CBSTONEPY $CBSTONEPZ reads $CBSTONE_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AJ. mns:small_nether_brick placement (17 cracked_nether_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:cracked_nether_bricks=0 at the accepted site; after >= 8 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep9-slice14.log: site 17152,-64 centre-top minecraft:grass_block@62, chunk+7-top minecraft:grass_block@62, after=17 exact, first position 17148 65 -60; 16896,-128 skipped, both tops minecraft:water@62, and 17024,128 skipped, both tops none)"
SMALLBRICK_ID=""
SMALLBRICK_AX= SMALLBRICK_AY= SMALLBRICK_AZ=
SMALLBRICK_SITE_X=17152 SMALLBRICK_SITE_Z=-64
SMALLBRICK_TOP="" SMALLBRICK_TOP7=""
for site in "17152 -64" "16896 -128" "17024 128" "17280 64" "17408 0" "17536 -128" "17664 -128" "17792 128" "17920 -64" "18048 64"; do
    read -r smallbrickx0 smallbrickz0 <<< "$site"
    ctl tp "$smallbrickx0" 80 "$smallbrickz0" >/dev/null; ctl wait 10 >/dev/null
    SMALLBRICK_TOP=$(column_top "$smallbrickx0" "$smallbrickz0")
    SMALLBRICK_TOP7=$(column_top $(( (smallbrickx0/16)*16 + 7 )) $(( (smallbrickz0/16)*16 + 7 )))
    echo "candidate site $smallbrickx0 $smallbrickz0 centre-top=$SMALLBRICK_TOP chunk+7-top=$SMALLBRICK_TOP7 (checked before placing)"
    is_low_top "$SMALLBRICK_TOP" && is_low_top "$SMALLBRICK_TOP7" || { echo "centre-top $SMALLBRICK_TOP or chunk+7-top $SMALLBRICK_TOP7 is not low/non-liquid; skipping site $smallbrickx0 $smallbrickz0"; continue; }
    BEFORE_SMALLBRICK=$(scan_max3 "$smallbrickx0" 64 "$smallbrickz0" minecraft:cracked_nether_bricks)
    echo "candidate site $smallbrickx0 $smallbrickz0: before minecraft:cracked_nether_bricks=$BEFORE_SMALLBRICK"
    [ "$BEFORE_SMALLBRICK" = 0 ] || { echo "site $smallbrickx0 $smallbrickz0 already has minecraft:cracked_nether_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:small_nether_brick $smallbrickx0 64 $smallbrickz0" | jq -r '.chat | join("\n")')
    echo "place mns:small_nether_brick at $smallbrickx0 $smallbrickz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:small_nether_brick"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r SMALLBRICK_AX SMALLBRICK_AY SMALLBRICK_AZ <<< "$ANCHOR"
        SMALLBRICK_ID="$smallbrickx0 $smallbrickz0"
        SMALLBRICK_SITE_X=$smallbrickx0 SMALLBRICK_SITE_Z=$smallbrickz0
        echo "small_nether_brick anchor: $ANCHOR"
        break
    fi
    echo "site $smallbrickx0 $smallbrickz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$SMALLBRICK_ID" ] || fail "mns:small_nether_brick placed at no candidate site (every site refused, had minecraft:cracked_nether_bricks, or was not low)"
ctl wait 40 >/dev/null
SMALLBRICK_AFTER=$(scan_max3 "$SMALLBRICK_AX" "$SMALLBRICK_AY" "$SMALLBRICK_AZ" minecraft:cracked_nether_bricks)
echo "after mns:small_nether_brick at anchor $SMALLBRICK_AX $SMALLBRICK_AY $SMALLBRICK_AZ: minecraft:cracked_nether_bricks=$SMALLBRICK_AFTER (threshold 8 = floor of half of the exact template count 17)"
[ "$SMALLBRICK_AFTER" -ge 8 ] || fail "only $SMALLBRICK_AFTER minecraft:cracked_nether_bricks after placing mns:small_nether_brick (need >= 8)"
SMALLBRICK_POS=$({
    find_positions minecraft:cracked_nether_bricks "$SMALLBRICK_AX" "$SMALLBRICK_AY" "$SMALLBRICK_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$SMALLBRICK_AX" $(( SMALLBRICK_AY + 16 )) "$SMALLBRICK_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$SMALLBRICK_AX" $(( SMALLBRICK_AY + 32 )) "$SMALLBRICK_AZ" 48
} | sort -u | head -1)
if [ -z "$SMALLBRICK_POS" ]; then
    echo "small_nether_brick: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    SMALLBRICK_POS=$({ find_grid minecraft:cracked_nether_bricks "$SMALLBRICK_AX" "$SMALLBRICK_AY" "$SMALLBRICK_AZ"; } | sort -u | head -1)
fi
echo "small_nether_brick first signature position: $SMALLBRICK_POS"
[ -n "$SMALLBRICK_POS" ] || fail "no minecraft:cracked_nether_bricks position found after placing mns:small_nether_brick near anchor $SMALLBRICK_AX $SMALLBRICK_AY $SMALLBRICK_AZ"
read -r SMALLBRICKPX SMALLBRICKPY SMALLBRICKPZ <<< "$SMALLBRICK_POS"
SMALLBRICK_READBACK=$(poll_block_eq "$SMALLBRICKPX" "$SMALLBRICKPY" "$SMALLBRICKPZ" minecraft:cracked_nether_bricks)
echo "ctl block readback at small_nether_brick signature position $SMALLBRICKPX $SMALLBRICKPY $SMALLBRICKPZ: $SMALLBRICK_READBACK (expected minecraft:cracked_nether_bricks)"
[ "$SMALLBRICK_READBACK" = "minecraft:cracked_nether_bricks" ] \
    || fail "the small_nether_brick signature position $SMALLBRICKPX $SMALLBRICKPY $SMALLBRICKPZ reads $SMALLBRICK_READBACK by ctl block, not minecraft:cracked_nether_bricks"

say "AK. mns:ruined_portal placement (19 deepslate_tile_slab in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:deepslate_tile_slab=0 at the accepted site; after >= 9 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep9-slice14.log: site 16896,128 centre-top minecraft:spruce_leaves@73, chunk+7-top minecraft:grass_block@69, after=19 exact, first position 16891 70 128)"
RUINEDPORTAL_ID=""
RUINEDPORTAL_AX= RUINEDPORTAL_AY= RUINEDPORTAL_AZ=
RUINEDPORTAL_SITE_X=16896 RUINEDPORTAL_SITE_Z=128
RUINEDPORTAL_TOP="" RUINEDPORTAL_TOP7=""
for site in "16896 128" "17024 -128" "17152 0" "17280 64" "17408 -64" "17536 128" "17664 128" "17792 -128" "17920 0" "18048 64"; do
    read -r ruinedportalx0 ruinedportalz0 <<< "$site"
    ctl tp "$ruinedportalx0" 80 "$ruinedportalz0" >/dev/null; ctl wait 10 >/dev/null
    RUINEDPORTAL_TOP=$(column_top "$ruinedportalx0" "$ruinedportalz0")
    RUINEDPORTAL_TOP7=$(column_top $(( (ruinedportalx0/16)*16 + 7 )) $(( (ruinedportalz0/16)*16 + 7 )))
    echo "candidate site $ruinedportalx0 $ruinedportalz0 centre-top=$RUINEDPORTAL_TOP chunk+7-top=$RUINEDPORTAL_TOP7 (checked before placing)"
    is_low_top "$RUINEDPORTAL_TOP" && is_low_top "$RUINEDPORTAL_TOP7" || { echo "centre-top $RUINEDPORTAL_TOP or chunk+7-top $RUINEDPORTAL_TOP7 is not low/non-liquid; skipping site $ruinedportalx0 $ruinedportalz0"; continue; }
    BEFORE_RUINEDPORTAL=$(scan_max3 "$ruinedportalx0" 64 "$ruinedportalz0" minecraft:deepslate_tile_slab)
    echo "candidate site $ruinedportalx0 $ruinedportalz0: before minecraft:deepslate_tile_slab=$BEFORE_RUINEDPORTAL"
    [ "$BEFORE_RUINEDPORTAL" = 0 ] || { echo "site $ruinedportalx0 $ruinedportalz0 already has minecraft:deepslate_tile_slab; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:ruined_portal $ruinedportalx0 64 $ruinedportalz0" | jq -r '.chat | join("\n")')
    echo "place mns:ruined_portal at $ruinedportalx0 $ruinedportalz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:ruined_portal"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r RUINEDPORTAL_AX RUINEDPORTAL_AY RUINEDPORTAL_AZ <<< "$ANCHOR"
        RUINEDPORTAL_ID="$ruinedportalx0 $ruinedportalz0"
        RUINEDPORTAL_SITE_X=$ruinedportalx0 RUINEDPORTAL_SITE_Z=$ruinedportalz0
        echo "ruined_portal anchor: $ANCHOR"
        break
    fi
    echo "site $ruinedportalx0 $ruinedportalz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$RUINEDPORTAL_ID" ] || fail "mns:ruined_portal placed at no candidate site (every site refused, had minecraft:deepslate_tile_slab, or was not low)"
ctl wait 40 >/dev/null
RUINEDPORTAL_AFTER=$(scan_max3 "$RUINEDPORTAL_AX" "$RUINEDPORTAL_AY" "$RUINEDPORTAL_AZ" minecraft:deepslate_tile_slab)
echo "after mns:ruined_portal at anchor $RUINEDPORTAL_AX $RUINEDPORTAL_AY $RUINEDPORTAL_AZ: minecraft:deepslate_tile_slab=$RUINEDPORTAL_AFTER (threshold 9 = floor of half of the exact template count 19)"
[ "$RUINEDPORTAL_AFTER" -ge 9 ] || fail "only $RUINEDPORTAL_AFTER minecraft:deepslate_tile_slab after placing mns:ruined_portal (need >= 9)"
RUINEDPORTAL_POS=$({
    find_positions minecraft:deepslate_tile_slab "$RUINEDPORTAL_AX" "$RUINEDPORTAL_AY" "$RUINEDPORTAL_AZ" 48
    find_positions minecraft:deepslate_tile_slab "$RUINEDPORTAL_AX" $(( RUINEDPORTAL_AY + 16 )) "$RUINEDPORTAL_AZ" 48
    find_positions minecraft:deepslate_tile_slab "$RUINEDPORTAL_AX" $(( RUINEDPORTAL_AY + 32 )) "$RUINEDPORTAL_AZ" 48
} | sort -u | head -1)
if [ -z "$RUINEDPORTAL_POS" ]; then
    echo "ruined_portal: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    RUINEDPORTAL_POS=$({ find_grid minecraft:deepslate_tile_slab "$RUINEDPORTAL_AX" "$RUINEDPORTAL_AY" "$RUINEDPORTAL_AZ"; } | sort -u | head -1)
fi
echo "ruined_portal first signature position: $RUINEDPORTAL_POS"
[ -n "$RUINEDPORTAL_POS" ] || fail "no minecraft:deepslate_tile_slab position found after placing mns:ruined_portal near anchor $RUINEDPORTAL_AX $RUINEDPORTAL_AY $RUINEDPORTAL_AZ"
read -r RUINEDPORTALPX RUINEDPORTALPY RUINEDPORTALPZ <<< "$RUINEDPORTAL_POS"
RUINEDPORTAL_READBACK=$(poll_block_eq "$RUINEDPORTALPX" "$RUINEDPORTALPY" "$RUINEDPORTALPZ" minecraft:deepslate_tile_slab)
echo "ctl block readback at ruined_portal signature position $RUINEDPORTALPX $RUINEDPORTALPY $RUINEDPORTALPZ: $RUINEDPORTAL_READBACK (expected minecraft:deepslate_tile_slab)"
[ "$RUINEDPORTAL_READBACK" = "minecraft:deepslate_tile_slab" ] \
    || fail "the ruined_portal signature position $RUINEDPORTALPX $RUINEDPORTALPY $RUINEDPORTALPZ reads $RUINEDPORTAL_READBACK by ctl block, not minecraft:deepslate_tile_slab"

if [ ${SELFTEST} = structure ]; then
    # (inversion moved to leg AQ below, slice 16: the newest readback)
    say "selftest: leg AK assertion passed; the SELFTEST inversion now sits on leg AT"
fi
say "AL. mns:bridge_1 placement (24 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 12 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep10-slice15.log: site 18432,128 centre-top minecraft:spruce_leaves@73, chunk+7-top minecraft:spruce_leaves@69, after=24 exact, basalt=18, soul_lantern=3, first position 18431 31 125; 18048,0 / 18176,64 / 18304,-64 skipped, both tops minecraft:water@62)"
BRIDGE_ID=""
BRIDGE_AX= BRIDGE_AY= BRIDGE_AZ=
BRIDGE_SITE_X=18432 BRIDGE_SITE_Z=128
BRIDGE_TOP="" BRIDGE_TOP7=""
for site in "18432 128" "18048 0" "18176 64" "18304 -64" "18560 -128" "18688 0" "18816 64" "18944 -64" "19072 128"; do
    read -r bridgexx0 bridgexz0 <<< "$site"
    ctl tp "$bridgexx0" 80 "$bridgexz0" >/dev/null; ctl wait 10 >/dev/null
    BRIDGE_TOP=$(column_top "$bridgexx0" "$bridgexz0")
    BRIDGE_TOP7=$(column_top $(( (bridgexx0/16)*16 + 7 )) $(( (bridgexz0/16)*16 + 7 )))
    echo "candidate site $bridgexx0 $bridgexz0 centre-top=$BRIDGE_TOP chunk+7-top=$BRIDGE_TOP7 (checked before placing)"
    is_low_top "$BRIDGE_TOP" && is_low_top "$BRIDGE_TOP7" || { echo "centre-top $BRIDGE_TOP or chunk+7-top $BRIDGE_TOP7 is not low/non-liquid; skipping site $bridgexx0 $bridgexz0"; continue; }
    BEFORE_BRIDGE=$(scan_max3 "$bridgexx0" 64 "$bridgexz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $bridgexx0 $bridgexz0: before minecraft:polished_blackstone_bricks=$BEFORE_BRIDGE"
    [ "$BEFORE_BRIDGE" = 0 ] || { echo "site $bridgexx0 $bridgexz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:bridge_1 $bridgexx0 64 $bridgexz0" | jq -r '.chat | join("\n")')
    echo "place mns:bridge_1 at $bridgexx0 $bridgexz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:bridge_1"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r BRIDGE_AX BRIDGE_AY BRIDGE_AZ <<< "$ANCHOR"
        BRIDGE_ID="$bridgexx0 $bridgexz0"
        BRIDGE_SITE_X=$bridgexx0 BRIDGE_SITE_Z=$bridgexz0
        echo "mns:bridge_1 anchor: $ANCHOR"
        break
    fi
    echo "site $bridgexx0 $bridgexz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$BRIDGE_ID" ] || fail "mns:bridge_1 placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
BRIDGE_AFTER=$(scan_max3 "$BRIDGE_AX" "$BRIDGE_AY" "$BRIDGE_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:bridge_1 at anchor $BRIDGE_AX $BRIDGE_AY $BRIDGE_AZ: minecraft:polished_blackstone_bricks=$BRIDGE_AFTER (threshold 12 = half/floor-of-half of the exact template count 24)"
[ "$BRIDGE_AFTER" -ge 12 ] || fail "only $BRIDGE_AFTER minecraft:polished_blackstone_bricks after placing mns:bridge_1 (need >= 12)"
BRIDGE_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE_AX" "$BRIDGE_AY" "$BRIDGE_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE_AX" $(( BRIDGE_AY + 16 )) "$BRIDGE_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE_AX" $(( BRIDGE_AY + 32 )) "$BRIDGE_AZ" 48
} | sort -u | head -1)
if [ -z "$BRIDGE_POS" ]; then
    echo "mns:bridge_1: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    BRIDGE_POS=$({ find_grid minecraft:polished_blackstone_bricks "$BRIDGE_AX" "$BRIDGE_AY" "$BRIDGE_AZ"; } | sort -u | head -1)
fi
echo "mns:bridge_1 first signature position: $BRIDGE_POS"
[ -n "$BRIDGE_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:bridge_1 near anchor $BRIDGE_AX $BRIDGE_AY $BRIDGE_AZ"
read -r BRIDGEPX BRIDGEPY BRIDGEPZ <<< "$BRIDGE_POS"
BRIDGE_READBACK=$(poll_block_eq "$BRIDGEPX" "$BRIDGEPY" "$BRIDGEPZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:bridge_1 signature position $BRIDGEPX $BRIDGEPY $BRIDGEPZ: $BRIDGE_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$BRIDGE_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:bridge_1 signature position $BRIDGEPX $BRIDGEPY $BRIDGEPZ reads $BRIDGE_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AM. mns:leafy_rubble placement (18 minecraft:deepslate_tiles in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:deepslate_tiles=0 at the accepted site; after >= 9 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep10-slice15.log: site 18304,64 centre-top minecraft:fern@63, chunk+7-top minecraft:spruce_leaves@74, after=18 exact, mangrove_roots=15, first position 18301 65 61; 18048,128 / 18176,-128 skipped, both tops minecraft:water@62)"
LEAFY_ID=""
LEAFY_AX= LEAFY_AY= LEAFY_AZ=
LEAFY_SITE_X=18304 LEAFY_SITE_Z=64
LEAFY_TOP="" LEAFY_TOP7=""
for site in "18304 64" "18048 128" "18176 -128" "18432 0" "18560 -64" "18688 128" "18816 -128" "18944 0" "19072 64"; do
    read -r leafyxx0 leafyxz0 <<< "$site"
    ctl tp "$leafyxx0" 80 "$leafyxz0" >/dev/null; ctl wait 10 >/dev/null
    LEAFY_TOP=$(column_top "$leafyxx0" "$leafyxz0")
    LEAFY_TOP7=$(column_top $(( (leafyxx0/16)*16 + 7 )) $(( (leafyxz0/16)*16 + 7 )))
    echo "candidate site $leafyxx0 $leafyxz0 centre-top=$LEAFY_TOP chunk+7-top=$LEAFY_TOP7 (checked before placing)"
    is_low_top "$LEAFY_TOP" && is_low_top "$LEAFY_TOP7" || { echo "centre-top $LEAFY_TOP or chunk+7-top $LEAFY_TOP7 is not low/non-liquid; skipping site $leafyxx0 $leafyxz0"; continue; }
    BEFORE_LEAFY=$(scan_max3 "$leafyxx0" 64 "$leafyxz0" minecraft:deepslate_tiles)
    echo "candidate site $leafyxx0 $leafyxz0: before minecraft:deepslate_tiles=$BEFORE_LEAFY"
    [ "$BEFORE_LEAFY" = 0 ] || { echo "site $leafyxx0 $leafyxz0 already has minecraft:deepslate_tiles; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:leafy_rubble $leafyxx0 64 $leafyxz0" | jq -r '.chat | join("\n")')
    echo "place mns:leafy_rubble at $leafyxx0 $leafyxz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:leafy_rubble"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r LEAFY_AX LEAFY_AY LEAFY_AZ <<< "$ANCHOR"
        LEAFY_ID="$leafyxx0 $leafyxz0"
        LEAFY_SITE_X=$leafyxx0 LEAFY_SITE_Z=$leafyxz0
        echo "mns:leafy_rubble anchor: $ANCHOR"
        break
    fi
    echo "site $leafyxx0 $leafyxz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$LEAFY_ID" ] || fail "mns:leafy_rubble placed at no candidate site (every site refused, had minecraft:deepslate_tiles, or was not low)"
ctl wait 40 >/dev/null
LEAFY_AFTER=$(scan_max3 "$LEAFY_AX" "$LEAFY_AY" "$LEAFY_AZ" minecraft:deepslate_tiles)
echo "after mns:leafy_rubble at anchor $LEAFY_AX $LEAFY_AY $LEAFY_AZ: minecraft:deepslate_tiles=$LEAFY_AFTER (threshold 9 = half/floor-of-half of the exact template count 18)"
[ "$LEAFY_AFTER" -ge 9 ] || fail "only $LEAFY_AFTER minecraft:deepslate_tiles after placing mns:leafy_rubble (need >= 9)"
LEAFY_POS=$({
    find_positions minecraft:deepslate_tiles "$LEAFY_AX" "$LEAFY_AY" "$LEAFY_AZ" 48
    find_positions minecraft:deepslate_tiles "$LEAFY_AX" $(( LEAFY_AY + 16 )) "$LEAFY_AZ" 48
    find_positions minecraft:deepslate_tiles "$LEAFY_AX" $(( LEAFY_AY + 32 )) "$LEAFY_AZ" 48
} | sort -u | head -1)
if [ -z "$LEAFY_POS" ]; then
    echo "mns:leafy_rubble: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    LEAFY_POS=$({ find_grid minecraft:deepslate_tiles "$LEAFY_AX" "$LEAFY_AY" "$LEAFY_AZ"; } | sort -u | head -1)
fi
echo "mns:leafy_rubble first signature position: $LEAFY_POS"
[ -n "$LEAFY_POS" ] || fail "no minecraft:deepslate_tiles position found after placing mns:leafy_rubble near anchor $LEAFY_AX $LEAFY_AY $LEAFY_AZ"
read -r LEAFYPX LEAFYPY LEAFYPZ <<< "$LEAFY_POS"
LEAFY_READBACK=$(poll_block_eq "$LEAFYPX" "$LEAFYPY" "$LEAFYPZ" minecraft:deepslate_tiles)
echo "ctl block readback at mns:leafy_rubble signature position $LEAFYPX $LEAFYPY $LEAFYPZ: $LEAFY_READBACK (expected minecraft:deepslate_tiles)"
[ "$LEAFY_READBACK" = "minecraft:deepslate_tiles" ] \
    || fail "the mns:leafy_rubble signature position $LEAFYPX $LEAFYPY $LEAFYPZ reads $LEAFY_READBACK by ctl block, not minecraft:deepslate_tiles"

say "AN. mns:medium_blackstone placement (18 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 9 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep10-slice15.log: site 18688,-64 centre-top minecraft:fern@67, chunk+7-top minecraft:podzol@63, after=18 exact, cracked_polished_blackstone_bricks=12, first position 18684 67 -61; 18432,64 low/before=0 but refused (terrain/start-check fact, probe order); 18048,-64 / 18176,128 / 18304,-128 skipped, both tops minecraft:water@62)"
MEDIUMBS_ID=""
MEDIUMBS_AX= MEDIUMBS_AY= MEDIUMBS_AZ=
MEDIUMBS_SITE_X=18688 MEDIUMBS_SITE_Z=-64
MEDIUMBS_TOP="" MEDIUMBS_TOP7=""
for site in "18688 -64" "18048 -64" "18176 128" "18304 -128" "18432 64" "18560 0" "18816 128" "18944 -128" "19072 0"; do
    read -r mediumbsxx0 mediumbsxz0 <<< "$site"
    ctl tp "$mediumbsxx0" 80 "$mediumbsxz0" >/dev/null; ctl wait 10 >/dev/null
    MEDIUMBS_TOP=$(column_top "$mediumbsxx0" "$mediumbsxz0")
    MEDIUMBS_TOP7=$(column_top $(( (mediumbsxx0/16)*16 + 7 )) $(( (mediumbsxz0/16)*16 + 7 )))
    echo "candidate site $mediumbsxx0 $mediumbsxz0 centre-top=$MEDIUMBS_TOP chunk+7-top=$MEDIUMBS_TOP7 (checked before placing)"
    is_low_top "$MEDIUMBS_TOP" && is_low_top "$MEDIUMBS_TOP7" || { echo "centre-top $MEDIUMBS_TOP or chunk+7-top $MEDIUMBS_TOP7 is not low/non-liquid; skipping site $mediumbsxx0 $mediumbsxz0"; continue; }
    BEFORE_MEDIUMBS=$(scan_max3 "$mediumbsxx0" 64 "$mediumbsxz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $mediumbsxx0 $mediumbsxz0: before minecraft:polished_blackstone_bricks=$BEFORE_MEDIUMBS"
    [ "$BEFORE_MEDIUMBS" = 0 ] || { echo "site $mediumbsxx0 $mediumbsxz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:medium_blackstone $mediumbsxx0 64 $mediumbsxz0" | jq -r '.chat | join("\n")')
    echo "place mns:medium_blackstone at $mediumbsxx0 $mediumbsxz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:medium_blackstone"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r MEDIUMBS_AX MEDIUMBS_AY MEDIUMBS_AZ <<< "$ANCHOR"
        MEDIUMBS_ID="$mediumbsxx0 $mediumbsxz0"
        MEDIUMBS_SITE_X=$mediumbsxx0 MEDIUMBS_SITE_Z=$mediumbsxz0
        echo "mns:medium_blackstone anchor: $ANCHOR"
        break
    fi
    echo "site $mediumbsxx0 $mediumbsxz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$MEDIUMBS_ID" ] || fail "mns:medium_blackstone placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
MEDIUMBS_AFTER=$(scan_max3 "$MEDIUMBS_AX" "$MEDIUMBS_AY" "$MEDIUMBS_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:medium_blackstone at anchor $MEDIUMBS_AX $MEDIUMBS_AY $MEDIUMBS_AZ: minecraft:polished_blackstone_bricks=$MEDIUMBS_AFTER (threshold 9 = half/floor-of-half of the exact template count 18)"
[ "$MEDIUMBS_AFTER" -ge 9 ] || fail "only $MEDIUMBS_AFTER minecraft:polished_blackstone_bricks after placing mns:medium_blackstone (need >= 9)"
MEDIUMBS_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$MEDIUMBS_AX" "$MEDIUMBS_AY" "$MEDIUMBS_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$MEDIUMBS_AX" $(( MEDIUMBS_AY + 16 )) "$MEDIUMBS_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$MEDIUMBS_AX" $(( MEDIUMBS_AY + 32 )) "$MEDIUMBS_AZ" 48
} | sort -u | head -1)
if [ -z "$MEDIUMBS_POS" ]; then
    echo "mns:medium_blackstone: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    MEDIUMBS_POS=$({ find_grid minecraft:polished_blackstone_bricks "$MEDIUMBS_AX" "$MEDIUMBS_AY" "$MEDIUMBS_AZ"; } | sort -u | head -1)
fi
echo "mns:medium_blackstone first signature position: $MEDIUMBS_POS"
[ -n "$MEDIUMBS_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:medium_blackstone near anchor $MEDIUMBS_AX $MEDIUMBS_AY $MEDIUMBS_AZ"
read -r MEDIUMBSPX MEDIUMBSPY MEDIUMBSPZ <<< "$MEDIUMBS_POS"
MEDIUMBS_READBACK=$(poll_block_eq "$MEDIUMBSPX" "$MEDIUMBSPY" "$MEDIUMBSPZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:medium_blackstone signature position $MEDIUMBSPX $MEDIUMBSPY $MEDIUMBSPZ: $MEDIUMBS_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$MEDIUMBS_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:medium_blackstone signature position $MEDIUMBSPX $MEDIUMBSPY $MEDIUMBSPZ reads $MEDIUMBS_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AO. mns:bridge_2 placement (31 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 15 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep11-slice16.log: site 19200,0 centre-top minecraft:grass_block@62, chunk+7-top minecraft:oak_leaves@67, before=0, after=31 exact, basalt=30, crimson_fence_gate=24, first position 19199 31 -2)"
BRIDGE2_ID=""
BRIDGE2_AX= BRIDGE2_AY= BRIDGE2_AZ=
BRIDGE2_SITE_X=19200 BRIDGE2_SITE_Z=0
BRIDGE2_TOP="" BRIDGE2_TOP7=""
for site in "19200 0" "19328 64" "19456 -64" "19584 128" "19712 -128" "19840 0" "19968 64" "20096 -64" "20224 128"; do
    read -r bridge2x0 bridge2xz0 <<< "$site"
    ctl tp "$bridge2x0" 80 "$bridge2xz0" >/dev/null; ctl wait 10 >/dev/null
    BRIDGE2_TOP=$(column_top "$bridge2x0" "$bridge2xz0")
    BRIDGE2_TOP7=$(column_top $(( (bridge2x0/16)*16 + 7 )) $(( (bridge2xz0/16)*16 + 7 )))
    echo "candidate site $bridge2x0 $bridge2xz0 centre-top=$BRIDGE2_TOP chunk+7-top=$BRIDGE2_TOP7 (checked before placing)"
    is_low_top "$BRIDGE2_TOP" && is_low_top "$BRIDGE2_TOP7" || { echo "centre-top $BRIDGE2_TOP or chunk+7-top $BRIDGE2_TOP7 is not low/non-liquid; skipping site $bridge2x0 $bridge2xz0"; continue; }
    BEFORE_BRIDGE2=$(scan_max3 "$bridge2x0" 64 "$bridge2xz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $bridge2x0 $bridge2xz0: before minecraft:polished_blackstone_bricks=$BEFORE_BRIDGE2"
    [ "$BEFORE_BRIDGE2" = 0 ] || { echo "site $bridge2x0 $bridge2xz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:bridge_2 $bridge2x0 64 $bridge2xz0" | jq -r '.chat | join("\n")')
    echo "place mns:bridge_2 at $bridge2x0 $bridge2xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:bridge_2"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r BRIDGE2_AX BRIDGE2_AY BRIDGE2_AZ <<< "$ANCHOR"
        BRIDGE2_ID="$bridge2x0 $bridge2xz0"
        BRIDGE2_SITE_X=$bridge2x0 BRIDGE2_SITE_Z=$bridge2xz0
        echo "mns:bridge_2 anchor: $ANCHOR"
        break
    fi
    echo "site $bridge2x0 $bridge2xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$BRIDGE2_ID" ] || fail "mns:bridge_2 placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
BRIDGE2_AFTER=$(scan_max3 "$BRIDGE2_AX" "$BRIDGE2_AY" "$BRIDGE2_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:bridge_2 at anchor $BRIDGE2_AX $BRIDGE2_AY $BRIDGE2_AZ: minecraft:polished_blackstone_bricks=$BRIDGE2_AFTER (threshold 15 = half/floor-of-half of the exact template count 31)"
[ "$BRIDGE2_AFTER" -ge 15 ] || fail "only $BRIDGE2_AFTER minecraft:polished_blackstone_bricks after placing mns:bridge_2 (need >= 15)"
BRIDGE2_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE2_AX" "$BRIDGE2_AY" "$BRIDGE2_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE2_AX" $(( BRIDGE2_AY + 16 )) "$BRIDGE2_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE2_AX" $(( BRIDGE2_AY + 32 )) "$BRIDGE2_AZ" 48
} | sort -u | head -1)
if [ -z "$BRIDGE2_POS" ]; then
    echo "mns:bridge_2: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    BRIDGE2_POS=$({ find_grid minecraft:polished_blackstone_bricks "$BRIDGE2_AX" "$BRIDGE2_AY" "$BRIDGE2_AZ"; } | sort -u | head -1)
fi
echo "mns:bridge_2 first signature position: $BRIDGE2_POS"
[ -n "$BRIDGE2_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:bridge_2 near anchor $BRIDGE2_AX $BRIDGE2_AY $BRIDGE2_AZ"
read -r BRIDGE2PX BRIDGE2PY BRIDGE2PZ <<< "$BRIDGE2_POS"
BRIDGE2_READBACK=$(poll_block_eq "$BRIDGE2PX" "$BRIDGE2PY" "$BRIDGE2PZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:bridge_2 signature position $BRIDGE2PX $BRIDGE2PY $BRIDGE2PZ: $BRIDGE2_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$BRIDGE2_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:bridge_2 signature position $BRIDGE2PX $BRIDGE2PY $BRIDGE2PZ reads $BRIDGE2_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AP. mns:bridge_3 placement (22 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 11 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep11-slice16.log: site 20224,64 centre-top minecraft:short_grass@77, chunk+7-top minecraft:grass_block@76, before=0, after=22 exact, soul_lantern=3, first position 20223 31 61; 19200,128 / 19584,64 / 19968,-128 skipped on water tops, 19328,-128 / 19456,0 on none tops, 19840,128 on high tops)"
BRIDGE3_ID=""
BRIDGE3_AX= BRIDGE3_AY= BRIDGE3_AZ=
BRIDGE3_SITE_X=20224 BRIDGE3_SITE_Z=64
BRIDGE3_TOP="" BRIDGE3_TOP7=""
for site in "20224 64" "19200 128" "19328 -128" "19456 0" "19584 64" "19712 -64" "19840 128" "19968 -128" "20096 0" "20352 -64" "20480 128"; do
    read -r bridge3x0 bridge3xz0 <<< "$site"
    ctl tp "$bridge3x0" 80 "$bridge3xz0" >/dev/null; ctl wait 10 >/dev/null
    BRIDGE3_TOP=$(column_top "$bridge3x0" "$bridge3xz0")
    BRIDGE3_TOP7=$(column_top $(( (bridge3x0/16)*16 + 7 )) $(( (bridge3xz0/16)*16 + 7 )))
    echo "candidate site $bridge3x0 $bridge3xz0 centre-top=$BRIDGE3_TOP chunk+7-top=$BRIDGE3_TOP7 (checked before placing)"
    is_low_top "$BRIDGE3_TOP" && is_low_top "$BRIDGE3_TOP7" || { echo "centre-top $BRIDGE3_TOP or chunk+7-top $BRIDGE3_TOP7 is not low/non-liquid; skipping site $bridge3x0 $bridge3xz0"; continue; }
    BEFORE_BRIDGE3=$(scan_max3 "$bridge3x0" 64 "$bridge3xz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $bridge3x0 $bridge3xz0: before minecraft:polished_blackstone_bricks=$BEFORE_BRIDGE3"
    [ "$BEFORE_BRIDGE3" = 0 ] || { echo "site $bridge3x0 $bridge3xz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:bridge_3 $bridge3x0 64 $bridge3xz0" | jq -r '.chat | join("\n")')
    echo "place mns:bridge_3 at $bridge3x0 $bridge3xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:bridge_3"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r BRIDGE3_AX BRIDGE3_AY BRIDGE3_AZ <<< "$ANCHOR"
        BRIDGE3_ID="$bridge3x0 $bridge3xz0"
        BRIDGE3_SITE_X=$bridge3x0 BRIDGE3_SITE_Z=$bridge3xz0
        echo "mns:bridge_3 anchor: $ANCHOR"
        break
    fi
    echo "site $bridge3x0 $bridge3xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$BRIDGE3_ID" ] || fail "mns:bridge_3 placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
BRIDGE3_AFTER=$(scan_max3 "$BRIDGE3_AX" "$BRIDGE3_AY" "$BRIDGE3_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:bridge_3 at anchor $BRIDGE3_AX $BRIDGE3_AY $BRIDGE3_AZ: minecraft:polished_blackstone_bricks=$BRIDGE3_AFTER (threshold 11 = half/floor-of-half of the exact template count 22)"
[ "$BRIDGE3_AFTER" -ge 11 ] || fail "only $BRIDGE3_AFTER minecraft:polished_blackstone_bricks after placing mns:bridge_3 (need >= 11)"
BRIDGE3_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE3_AX" "$BRIDGE3_AY" "$BRIDGE3_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE3_AX" $(( BRIDGE3_AY + 16 )) "$BRIDGE3_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE3_AX" $(( BRIDGE3_AY + 32 )) "$BRIDGE3_AZ" 48
} | sort -u | head -1)
if [ -z "$BRIDGE3_POS" ]; then
    echo "mns:bridge_3: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    BRIDGE3_POS=$({ find_grid minecraft:polished_blackstone_bricks "$BRIDGE3_AX" "$BRIDGE3_AY" "$BRIDGE3_AZ"; } | sort -u | head -1)
fi
echo "mns:bridge_3 first signature position: $BRIDGE3_POS"
[ -n "$BRIDGE3_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:bridge_3 near anchor $BRIDGE3_AX $BRIDGE3_AY $BRIDGE3_AZ"
read -r BRIDGE3PX BRIDGE3PY BRIDGE3PZ <<< "$BRIDGE3_POS"
BRIDGE3_READBACK=$(poll_block_eq "$BRIDGE3PX" "$BRIDGE3PY" "$BRIDGE3PZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:bridge_3 signature position $BRIDGE3PX $BRIDGE3PY $BRIDGE3PZ: $BRIDGE3_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$BRIDGE3_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:bridge_3 signature position $BRIDGE3PX $BRIDGE3PY $BRIDGE3PZ reads $BRIDGE3_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AQ. mns:large_blackstone_pillars placement (30 minecraft:cracked_polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:cracked_polished_blackstone_bricks=0 at the accepted site; after >= 15 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep11-slice16.log: site 19200,-64 centre-top minecraft:grass_block@65, chunk+7-top minecraft:oak_leaves@66, before=0, after=30 exact, polished_blackstone_bricks=27, polished_blackstone_brick_slab=10, first position 19200 66 -63)"
PILLARS_ID=""
PILLARS_AX= PILLARS_AY= PILLARS_AZ=
PILLARS_SITE_X=19200 PILLARS_SITE_Z=-64
PILLARS_TOP="" PILLARS_TOP7=""
for site in "19200 -64" "19328 0" "19456 128" "19584 -128" "19712 64" "19840 -64" "19968 0" "20096 128" "20224 -128"; do
    read -r pillarsx0 pillarsxz0 <<< "$site"
    ctl tp "$pillarsx0" 80 "$pillarsxz0" >/dev/null; ctl wait 10 >/dev/null
    PILLARS_TOP=$(column_top "$pillarsx0" "$pillarsxz0")
    PILLARS_TOP7=$(column_top $(( (pillarsx0/16)*16 + 7 )) $(( (pillarsxz0/16)*16 + 7 )))
    echo "candidate site $pillarsx0 $pillarsxz0 centre-top=$PILLARS_TOP chunk+7-top=$PILLARS_TOP7 (checked before placing)"
    is_low_top "$PILLARS_TOP" && is_low_top "$PILLARS_TOP7" || { echo "centre-top $PILLARS_TOP or chunk+7-top $PILLARS_TOP7 is not low/non-liquid; skipping site $pillarsx0 $pillarsxz0"; continue; }
    BEFORE_PILLARS=$(scan_max3 "$pillarsx0" 64 "$pillarsxz0" minecraft:cracked_polished_blackstone_bricks)
    echo "candidate site $pillarsx0 $pillarsxz0: before minecraft:cracked_polished_blackstone_bricks=$BEFORE_PILLARS"
    [ "$BEFORE_PILLARS" = 0 ] || { echo "site $pillarsx0 $pillarsxz0 already has minecraft:cracked_polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:large_blackstone_pillars $pillarsx0 64 $pillarsxz0" | jq -r '.chat | join("\n")')
    echo "place mns:large_blackstone_pillars at $pillarsx0 $pillarsxz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:large_blackstone_pillars"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r PILLARS_AX PILLARS_AY PILLARS_AZ <<< "$ANCHOR"
        PILLARS_ID="$pillarsx0 $pillarsxz0"
        PILLARS_SITE_X=$pillarsx0 PILLARS_SITE_Z=$pillarsxz0
        echo "mns:large_blackstone_pillars anchor: $ANCHOR"
        break
    fi
    echo "site $pillarsx0 $pillarsxz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$PILLARS_ID" ] || fail "mns:large_blackstone_pillars placed at no candidate site (every site refused, had minecraft:cracked_polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
PILLARS_AFTER=$(scan_max3 "$PILLARS_AX" "$PILLARS_AY" "$PILLARS_AZ" minecraft:cracked_polished_blackstone_bricks)
echo "after mns:large_blackstone_pillars at anchor $PILLARS_AX $PILLARS_AY $PILLARS_AZ: minecraft:cracked_polished_blackstone_bricks=$PILLARS_AFTER (threshold 15 = half/floor-of-half of the exact template count 30)"
[ "$PILLARS_AFTER" -ge 15 ] || fail "only $PILLARS_AFTER minecraft:cracked_polished_blackstone_bricks after placing mns:large_blackstone_pillars (need >= 15)"
PILLARS_POS=$({
    find_positions minecraft:cracked_polished_blackstone_bricks "$PILLARS_AX" "$PILLARS_AY" "$PILLARS_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$PILLARS_AX" $(( PILLARS_AY + 16 )) "$PILLARS_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$PILLARS_AX" $(( PILLARS_AY + 32 )) "$PILLARS_AZ" 48
} | sort -u | head -1)
if [ -z "$PILLARS_POS" ]; then
    echo "mns:large_blackstone_pillars: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    PILLARS_POS=$({ find_grid minecraft:cracked_polished_blackstone_bricks "$PILLARS_AX" "$PILLARS_AY" "$PILLARS_AZ"; } | sort -u | head -1)
fi
echo "mns:large_blackstone_pillars first signature position: $PILLARS_POS"
[ -n "$PILLARS_POS" ] || fail "no minecraft:cracked_polished_blackstone_bricks position found after placing mns:large_blackstone_pillars near anchor $PILLARS_AX $PILLARS_AY $PILLARS_AZ"
read -r PILLARSPX PILLARSPY PILLARSPZ <<< "$PILLARS_POS"
PILLARS_READBACK=$(poll_block_eq "$PILLARSPX" "$PILLARSPY" "$PILLARSPZ" minecraft:cracked_polished_blackstone_bricks)
echo "ctl block readback at mns:large_blackstone_pillars signature position $PILLARSPX $PILLARSPY $PILLARSPZ: $PILLARS_READBACK (expected minecraft:cracked_polished_blackstone_bricks)"
[ "$PILLARS_READBACK" = "minecraft:cracked_polished_blackstone_bricks" ] \
    || fail "the mns:large_blackstone_pillars signature position $PILLARSPX $PILLARSPY $PILLARSPZ reads $PILLARS_READBACK by ctl block, not minecraft:cracked_polished_blackstone_bricks"

say "AR. mns:bridge_4 placement (23 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 11 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep12-slice17.log: site 23104,128 centre-top minecraft:short_grass@66, chunk+7-top minecraft:grass_block@65, before=0, after=23 exact, basalt=24, crimson_fence_gate=18, soul_lantern=4, first position 23103 31 124)"
BRIDGE4_ID=""
BRIDGE4_AX= BRIDGE4_AY= BRIDGE4_AZ=
BRIDGE4_SITE_X=23104 BRIDGE4_SITE_Z=128
BRIDGE4_TOP="" BRIDGE4_TOP7=""
for site in "23104 128" "23232 -128" "23360 0" "23488 64" "23616 -64" "23744 128" "23872 -128" "24000 0"; do
    read -r bridge4x0 bridge4xz0 <<< "$site"
    ctl tp "$bridge4x0" 80 "$bridge4xz0" >/dev/null; ctl wait 10 >/dev/null
    BRIDGE4_TOP=$(column_top "$bridge4x0" "$bridge4xz0")
    BRIDGE4_TOP7=$(column_top $(( (bridge4x0/16)*16 + 7 )) $(( (bridge4xz0/16)*16 + 7 )))
    echo "candidate site $bridge4x0 $bridge4xz0 centre-top=$BRIDGE4_TOP chunk+7-top=$BRIDGE4_TOP7 (checked before placing)"
    is_low_top "$BRIDGE4_TOP" && is_low_top "$BRIDGE4_TOP7" || { echo "centre-top $BRIDGE4_TOP or chunk+7-top $BRIDGE4_TOP7 is not low/non-liquid; skipping site $bridge4x0 $bridge4xz0"; continue; }
    BEFORE_BRIDGE4=$(scan_max3 "$bridge4x0" 64 "$bridge4xz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $bridge4x0 $bridge4xz0: before minecraft:polished_blackstone_bricks=$BEFORE_BRIDGE4"
    [ "$BEFORE_BRIDGE4" = 0 ] || { echo "site $bridge4x0 $bridge4xz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:bridge_4 $bridge4x0 64 $bridge4xz0" | jq -r '.chat | join("\n")')
    echo "place mns:bridge_4 at $bridge4x0 $bridge4xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:bridge_4"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r BRIDGE4_AX BRIDGE4_AY BRIDGE4_AZ <<< "$ANCHOR"
        BRIDGE4_ID="$bridge4x0 $bridge4xz0"
        BRIDGE4_SITE_X=$bridge4x0 BRIDGE4_SITE_Z=$bridge4xz0
        echo "mns:bridge_4 anchor: $ANCHOR"
        break
    fi
    echo "site $bridge4x0 $bridge4xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$BRIDGE4_ID" ] || fail "mns:bridge_4 placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
BRIDGE4_AFTER=$(scan_max3 "$BRIDGE4_AX" "$BRIDGE4_AY" "$BRIDGE4_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:bridge_4 at anchor $BRIDGE4_AX $BRIDGE4_AY $BRIDGE4_AZ: minecraft:polished_blackstone_bricks=$BRIDGE4_AFTER (threshold 11 = floor of half of the exact template count 23)"
[ "$BRIDGE4_AFTER" -ge 11 ] || fail "only $BRIDGE4_AFTER minecraft:polished_blackstone_bricks after placing mns:bridge_4 (need >= 11)"
BRIDGE4_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE4_AX" "$BRIDGE4_AY" "$BRIDGE4_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE4_AX" $(( BRIDGE4_AY + 16 )) "$BRIDGE4_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE4_AX" $(( BRIDGE4_AY + 32 )) "$BRIDGE4_AZ" 48
} | sort -u | head -1)
if [ -z "$BRIDGE4_POS" ]; then
    echo "mns:bridge_4: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    BRIDGE4_POS=$({ find_grid minecraft:polished_blackstone_bricks "$BRIDGE4_AX" "$BRIDGE4_AY" "$BRIDGE4_AZ"; } | sort -u | head -1)
fi
echo "mns:bridge_4 first signature position: $BRIDGE4_POS"
[ -n "$BRIDGE4_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:bridge_4 near anchor $BRIDGE4_AX $BRIDGE4_AY $BRIDGE4_AZ"
read -r BRIDGE4PX BRIDGE4PY BRIDGE4PZ <<< "$BRIDGE4_POS"
BRIDGE4_READBACK=$(poll_block_eq "$BRIDGE4PX" "$BRIDGE4PY" "$BRIDGE4PZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:bridge_4 signature position $BRIDGE4PX $BRIDGE4PY $BRIDGE4PZ: $BRIDGE4_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$BRIDGE4_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:bridge_4 signature position $BRIDGE4PX $BRIDGE4PY $BRIDGE4PZ reads $BRIDGE4_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AS. mns:bridge_5 placement (35 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 17 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep12-slice17.log: site 22976,0 centre-top minecraft:grass_block@75, chunk+7-top minecraft:grass_block@65, before=0, after=35 exact, basalt=30, crimson_fence_gate=24, soul_lantern=3, first position 22973 31 -1)"
BRIDGE5_ID=""
BRIDGE5_AX= BRIDGE5_AY= BRIDGE5_AZ=
BRIDGE5_SITE_X=22976 BRIDGE5_SITE_Z=0
BRIDGE5_TOP="" BRIDGE5_TOP7=""
for site in "22976 0" "23104 64" "23232 -64" "23360 128" "23488 -128" "23616 0" "23744 64" "23872 -64" "24000 128"; do
    read -r bridge5x0 bridge5xz0 <<< "$site"
    ctl tp "$bridge5x0" 80 "$bridge5xz0" >/dev/null; ctl wait 10 >/dev/null
    BRIDGE5_TOP=$(column_top "$bridge5x0" "$bridge5xz0")
    BRIDGE5_TOP7=$(column_top $(( (bridge5x0/16)*16 + 7 )) $(( (bridge5xz0/16)*16 + 7 )))
    echo "candidate site $bridge5x0 $bridge5xz0 centre-top=$BRIDGE5_TOP chunk+7-top=$BRIDGE5_TOP7 (checked before placing)"
    is_low_top "$BRIDGE5_TOP" && is_low_top "$BRIDGE5_TOP7" || { echo "centre-top $BRIDGE5_TOP or chunk+7-top $BRIDGE5_TOP7 is not low/non-liquid; skipping site $bridge5x0 $bridge5xz0"; continue; }
    BEFORE_BRIDGE5=$(scan_max3 "$bridge5x0" 64 "$bridge5xz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $bridge5x0 $bridge5xz0: before minecraft:polished_blackstone_bricks=$BEFORE_BRIDGE5"
    [ "$BEFORE_BRIDGE5" = 0 ] || { echo "site $bridge5x0 $bridge5xz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:bridge_5 $bridge5x0 64 $bridge5xz0" | jq -r '.chat | join("\n")')
    echo "place mns:bridge_5 at $bridge5x0 $bridge5xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:bridge_5"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r BRIDGE5_AX BRIDGE5_AY BRIDGE5_AZ <<< "$ANCHOR"
        BRIDGE5_ID="$bridge5x0 $bridge5xz0"
        BRIDGE5_SITE_X=$bridge5x0 BRIDGE5_SITE_Z=$bridge5xz0
        echo "mns:bridge_5 anchor: $ANCHOR"
        break
    fi
    echo "site $bridge5x0 $bridge5xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$BRIDGE5_ID" ] || fail "mns:bridge_5 placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
BRIDGE5_AFTER=$(scan_max3 "$BRIDGE5_AX" "$BRIDGE5_AY" "$BRIDGE5_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:bridge_5 at anchor $BRIDGE5_AX $BRIDGE5_AY $BRIDGE5_AZ: minecraft:polished_blackstone_bricks=$BRIDGE5_AFTER (threshold 17 = floor of half of the exact template count 35)"
[ "$BRIDGE5_AFTER" -ge 17 ] || fail "only $BRIDGE5_AFTER minecraft:polished_blackstone_bricks after placing mns:bridge_5 (need >= 17)"
BRIDGE5_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE5_AX" "$BRIDGE5_AY" "$BRIDGE5_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE5_AX" $(( BRIDGE5_AY + 16 )) "$BRIDGE5_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE5_AX" $(( BRIDGE5_AY + 32 )) "$BRIDGE5_AZ" 48
} | sort -u | head -1)
if [ -z "$BRIDGE5_POS" ]; then
    echo "mns:bridge_5: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    BRIDGE5_POS=$({ find_grid minecraft:polished_blackstone_bricks "$BRIDGE5_AX" "$BRIDGE5_AY" "$BRIDGE5_AZ"; } | sort -u | head -1)
fi
echo "mns:bridge_5 first signature position: $BRIDGE5_POS"
[ -n "$BRIDGE5_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:bridge_5 near anchor $BRIDGE5_AX $BRIDGE5_AY $BRIDGE5_AZ"
read -r BRIDGE5PX BRIDGE5PY BRIDGE5PZ <<< "$BRIDGE5_POS"
BRIDGE5_READBACK=$(poll_block_eq "$BRIDGE5PX" "$BRIDGE5PY" "$BRIDGE5PZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:bridge_5 signature position $BRIDGE5PX $BRIDGE5PY $BRIDGE5PZ: $BRIDGE5_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$BRIDGE5_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:bridge_5 signature position $BRIDGE5PX $BRIDGE5PY $BRIDGE5PZ reads $BRIDGE5_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AT. mns:bridge_6 placement (11 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 5 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep12-slice17.log: site 22592,64 centre-top minecraft:birch_leaves@75, chunk+7-top minecraft:birch_leaves@68, before=0, after=11 exact, basalt=11, crimson_fence_gate=6, soul_lantern=2, first position 22591 31 62)"
BRIDGE6_ID=""
BRIDGE6_AX= BRIDGE6_AY= BRIDGE6_AZ=
BRIDGE6_SITE_X=22592 BRIDGE6_SITE_Z=64
BRIDGE6_TOP="" BRIDGE6_TOP7=""
for site in "22592 64" "22720 -64" "22848 0" "22976 128" "23104 -128" "23232 64" "23360 -64" "23488 0" "23616 128" "23744 -128" "23872 64" "24000 -64"; do
    read -r bridge6x0 bridge6xz0 <<< "$site"
    ctl tp "$bridge6x0" 80 "$bridge6xz0" >/dev/null; ctl wait 10 >/dev/null
    BRIDGE6_TOP=$(column_top "$bridge6x0" "$bridge6xz0")
    BRIDGE6_TOP7=$(column_top $(( (bridge6x0/16)*16 + 7 )) $(( (bridge6xz0/16)*16 + 7 )))
    echo "candidate site $bridge6x0 $bridge6xz0 centre-top=$BRIDGE6_TOP chunk+7-top=$BRIDGE6_TOP7 (checked before placing)"
    is_low_top "$BRIDGE6_TOP" && is_low_top "$BRIDGE6_TOP7" || { echo "centre-top $BRIDGE6_TOP or chunk+7-top $BRIDGE6_TOP7 is not low/non-liquid; skipping site $bridge6x0 $bridge6xz0"; continue; }
    BEFORE_BRIDGE6=$(scan_max3 "$bridge6x0" 64 "$bridge6xz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $bridge6x0 $bridge6xz0: before minecraft:polished_blackstone_bricks=$BEFORE_BRIDGE6"
    [ "$BEFORE_BRIDGE6" = 0 ] || { echo "site $bridge6x0 $bridge6xz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:bridge_6 $bridge6x0 64 $bridge6xz0" | jq -r '.chat | join("\n")')
    echo "place mns:bridge_6 at $bridge6x0 $bridge6xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:bridge_6"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r BRIDGE6_AX BRIDGE6_AY BRIDGE6_AZ <<< "$ANCHOR"
        BRIDGE6_ID="$bridge6x0 $bridge6xz0"
        BRIDGE6_SITE_X=$bridge6x0 BRIDGE6_SITE_Z=$bridge6xz0
        echo "mns:bridge_6 anchor: $ANCHOR"
        break
    fi
    echo "site $bridge6x0 $bridge6xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$BRIDGE6_ID" ] || fail "mns:bridge_6 placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
BRIDGE6_AFTER=$(scan_max3 "$BRIDGE6_AX" "$BRIDGE6_AY" "$BRIDGE6_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:bridge_6 at anchor $BRIDGE6_AX $BRIDGE6_AY $BRIDGE6_AZ: minecraft:polished_blackstone_bricks=$BRIDGE6_AFTER (threshold 5 = floor of half of the exact template count 11)"
[ "$BRIDGE6_AFTER" -ge 5 ] || fail "only $BRIDGE6_AFTER minecraft:polished_blackstone_bricks after placing mns:bridge_6 (need >= 5)"
BRIDGE6_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE6_AX" "$BRIDGE6_AY" "$BRIDGE6_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE6_AX" $(( BRIDGE6_AY + 16 )) "$BRIDGE6_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$BRIDGE6_AX" $(( BRIDGE6_AY + 32 )) "$BRIDGE6_AZ" 48
} | sort -u | head -1)
if [ -z "$BRIDGE6_POS" ]; then
    echo "mns:bridge_6: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    BRIDGE6_POS=$({ find_grid minecraft:polished_blackstone_bricks "$BRIDGE6_AX" "$BRIDGE6_AY" "$BRIDGE6_AZ"; } | sort -u | head -1)
fi
echo "mns:bridge_6 first signature position: $BRIDGE6_POS"
[ -n "$BRIDGE6_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:bridge_6 near anchor $BRIDGE6_AX $BRIDGE6_AY $BRIDGE6_AZ"
read -r BRIDGE6PX BRIDGE6PY BRIDGE6PZ <<< "$BRIDGE6_POS"
BRIDGE6_READBACK=$(poll_block_eq "$BRIDGE6PX" "$BRIDGE6PY" "$BRIDGE6PZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:bridge_6 signature position $BRIDGE6PX $BRIDGE6PY $BRIDGE6PZ: $BRIDGE6_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$BRIDGE6_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:bridge_6 signature position $BRIDGE6PX $BRIDGE6PY $BRIDGE6PZ reads $BRIDGE6_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AU. mns:large_house_1 placement (1336 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 668 by scan_max3 at anchor/+16/+32 (probe reachable count = 1336 exact, full template within the anchor scans); polled ctl block signature readback with +/-64 grid fallback (probe-sweep13-slice18.log: site 24192,0 centre-top minecraft:grass_block@72, chunk+7-top minecraft:grass_block@71, before=0, after=1336 exact, nether_bricks=629, warped_planks=411, blackstone=368, first position 24188 82 0)"
LH1_ID=""
LH1_AX= LH1_AY= LH1_AZ=
LH1_SITE_X=24192 LH1_SITE_Z=0
LH1_TOP="" LH1_TOP7=""
for site in "24192 0" "24320 64" "24448 -64" "24576 128" "24704 -128" "24832 0" "24960 64" "25088 -64" "25216 128" "25344 -128" "25472 0" "25600 64" "25728 -64" "25856 128" "25984 -128" "26112 0" "26240 64" "26368 -64" "26496 128" "26624 -128" "26752 0" "26880 64" "27008 -64" "27136 128"; do
    read -r lh1x0 lh1xz0 <<< "$site"
    ctl tp "$lh1x0" 80 "$lh1xz0" >/dev/null; ctl wait 10 >/dev/null
    LH1_TOP=$(column_top "$lh1x0" "$lh1xz0")
    LH1_TOP7=$(column_top $(( (lh1x0/16)*16 + 7 )) $(( (lh1xz0/16)*16 + 7 )))
    echo "candidate site $lh1x0 $lh1xz0 centre-top=$LH1_TOP chunk+7-top=$LH1_TOP7 (checked before placing)"
    is_low_top "$LH1_TOP" && is_low_top "$LH1_TOP7" || { echo "centre-top $LH1_TOP or chunk+7-top $LH1_TOP7 is not low/non-liquid; skipping site $lh1x0 $lh1xz0"; continue; }
    BEFORE_LH1=$(scan_max3 "$lh1x0" 64 "$lh1xz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $lh1x0 $lh1xz0: before minecraft:polished_blackstone_bricks=$BEFORE_LH1"
    [ "$BEFORE_LH1" = 0 ] || { echo "site $lh1x0 $lh1xz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:large_house_1 $lh1x0 64 $lh1xz0" | jq -r '.chat | join("\n")')
    echo "place mns:large_house_1 at $lh1x0 $lh1xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:large_house_1"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r LH1_AX LH1_AY LH1_AZ <<< "$ANCHOR"
        LH1_ID="$lh1x0 $lh1xz0"
        LH1_SITE_X=$lh1x0 LH1_SITE_Z=$lh1xz0
        echo "mns:large_house_1 anchor: $ANCHOR"
        break
    fi
    echo "site $lh1x0 $lh1xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$LH1_ID" ] || fail "mns:large_house_1 placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
LH1_AFTER=$(scan_max3 "$LH1_AX" "$LH1_AY" "$LH1_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:large_house_1 at anchor $LH1_AX $LH1_AY $LH1_AZ: minecraft:polished_blackstone_bricks=$LH1_AFTER (threshold 668 = half of the exact template count 1336; probe reachable count 1336)"
[ "$LH1_AFTER" -ge 668 ] || fail "only $LH1_AFTER minecraft:polished_blackstone_bricks after placing mns:large_house_1 (need >= 668)"
LH1_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$LH1_AX" "$LH1_AY" "$LH1_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$LH1_AX" $(( LH1_AY + 16 )) "$LH1_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$LH1_AX" $(( LH1_AY + 32 )) "$LH1_AZ" 48
} | sort -u | head -1)
if [ -z "$LH1_POS" ]; then
    echo "mns:large_house_1: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    LH1_POS=$({ find_grid minecraft:polished_blackstone_bricks "$LH1_AX" "$LH1_AY" "$LH1_AZ"; } | sort -u | head -1)
fi
echo "mns:large_house_1 first signature position: $LH1_POS"
[ -n "$LH1_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:large_house_1 near anchor $LH1_AX $LH1_AY $LH1_AZ"
read -r LH1PX LH1PY LH1PZ <<< "$LH1_POS"
LH1_READBACK=$(poll_block_eq "$LH1PX" "$LH1PY" "$LH1PZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:large_house_1 signature position $LH1PX $LH1PY $LH1PZ: $LH1_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$LH1_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:large_house_1 signature position $LH1PX $LH1PY $LH1PZ reads $LH1_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AV. mns:medium_house_2 placement (113 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 56 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep13-slice18.log: site 27264,-128 centre-top minecraft:oak_leaves@73, chunk+7-top minecraft:grass_block@70, before=0, after=113 exact, blackstone=89, crimson_planks=85, first position 27262 80 -130)"
MH2_ID=""
MH2_AX= MH2_AY= MH2_AZ=
MH2_SITE_X=27264 MH2_SITE_Z=-128
MH2_TOP="" MH2_TOP7=""
for site in "27264 -128" "27392 0" "27520 64" "27648 -64" "27776 128" "27904 -128" "28032 0" "28160 64"; do
    read -r mh2x0 mh2xz0 <<< "$site"
    ctl tp "$mh2x0" 80 "$mh2xz0" >/dev/null; ctl wait 10 >/dev/null
    MH2_TOP=$(column_top "$mh2x0" "$mh2xz0")
    MH2_TOP7=$(column_top $(( (mh2x0/16)*16 + 7 )) $(( (mh2xz0/16)*16 + 7 )))
    echo "candidate site $mh2x0 $mh2xz0 centre-top=$MH2_TOP chunk+7-top=$MH2_TOP7 (checked before placing)"
    is_low_top "$MH2_TOP" && is_low_top "$MH2_TOP7" || { echo "centre-top $MH2_TOP or chunk+7-top $MH2_TOP7 is not low/non-liquid; skipping site $mh2x0 $mh2xz0"; continue; }
    BEFORE_MH2=$(scan_max3 "$mh2x0" 64 "$mh2xz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $mh2x0 $mh2xz0: before minecraft:polished_blackstone_bricks=$BEFORE_MH2"
    [ "$BEFORE_MH2" = 0 ] || { echo "site $mh2x0 $mh2xz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:medium_house_2 $mh2x0 64 $mh2xz0" | jq -r '.chat | join("\n")')
    echo "place mns:medium_house_2 at $mh2x0 $mh2xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:medium_house_2"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r MH2_AX MH2_AY MH2_AZ <<< "$ANCHOR"
        MH2_ID="$mh2x0 $mh2xz0"
        MH2_SITE_X=$mh2x0 MH2_SITE_Z=$mh2xz0
        echo "mns:medium_house_2 anchor: $ANCHOR"
        break
    fi
    echo "site $mh2x0 $mh2xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$MH2_ID" ] || fail "mns:medium_house_2 placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
MH2_AFTER=$(scan_max3 "$MH2_AX" "$MH2_AY" "$MH2_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:medium_house_2 at anchor $MH2_AX $MH2_AY $MH2_AZ: minecraft:polished_blackstone_bricks=$MH2_AFTER (threshold 56 = floor of half of the exact template count 113)"
[ "$MH2_AFTER" -ge 56 ] || fail "only $MH2_AFTER minecraft:polished_blackstone_bricks after placing mns:medium_house_2 (need >= 56)"
MH2_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$MH2_AX" "$MH2_AY" "$MH2_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$MH2_AX" $(( MH2_AY + 16 )) "$MH2_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$MH2_AX" $(( MH2_AY + 32 )) "$MH2_AZ" 48
} | sort -u | head -1)
if [ -z "$MH2_POS" ]; then
    echo "mns:medium_house_2: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    MH2_POS=$({ find_grid minecraft:polished_blackstone_bricks "$MH2_AX" "$MH2_AY" "$MH2_AZ"; } | sort -u | head -1)
fi
echo "mns:medium_house_2 first signature position: $MH2_POS"
[ -n "$MH2_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:medium_house_2 near anchor $MH2_AX $MH2_AY $MH2_AZ"
read -r MH2PX MH2PY MH2PZ <<< "$MH2_POS"
MH2_READBACK=$(poll_block_eq "$MH2PX" "$MH2PY" "$MH2PZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:medium_house_2 signature position $MH2PX $MH2PY $MH2PZ: $MH2_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$MH2_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:medium_house_2 signature position $MH2PX $MH2PY $MH2PZ reads $MH2_READBACK by ctl block, not minecraft:polished_blackstone_bricks"

say "AW. mns:nether_tower placement (1030 minecraft:polished_blackstone in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone=0 at the accepted site; after >= 515 by scan_max3 at anchor/+16/+32; polled ctl block signature readback with +/-64 grid fallback (probe-sweep13-slice18.log: site 27136,64 centre-top minecraft:short_grass@71, chunk+7-top minecraft:grass_block@73, before=0, after=1030 exact, deepslate_bricks=1016, cobbled_deepslate=625, red_nether_bricks=453, first position 27130 74 63)"
NT_ID=""
NT_AX= NT_AY= NT_AZ=
NT_SITE_X=27136 NT_SITE_Z=64
NT_TOP="" NT_TOP7=""
for site in "27136 64" "27264 -64" "27392 128" "27520 -128" "27648 0" "27776 64" "27904 -64" "28032 128" "28160 -128" "28288 0"; do
    read -r ntx0 ntxz0 <<< "$site"
    ctl tp "$ntx0" 80 "$ntxz0" >/dev/null; ctl wait 10 >/dev/null
    NT_TOP=$(column_top "$ntx0" "$ntxz0")
    NT_TOP7=$(column_top $(( (ntx0/16)*16 + 7 )) $(( (ntxz0/16)*16 + 7 )))
    echo "candidate site $ntx0 $ntxz0 centre-top=$NT_TOP chunk+7-top=$NT_TOP7 (checked before placing)"
    is_low_top "$NT_TOP" && is_low_top "$NT_TOP7" || { echo "centre-top $NT_TOP or chunk+7-top $NT_TOP7 is not low/non-liquid; skipping site $ntx0 $ntxz0"; continue; }
    BEFORE_NT=$(scan_max3 "$ntx0" 64 "$ntxz0" minecraft:polished_blackstone)
    echo "candidate site $ntx0 $ntxz0: before minecraft:polished_blackstone=$BEFORE_NT"
    [ "$BEFORE_NT" = 0 ] || { echo "site $ntx0 $ntxz0 already has minecraft:polished_blackstone; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:nether_tower $ntx0 64 $ntxz0" | jq -r '.chat | join("\n")')
    echo "place mns:nether_tower at $ntx0 $ntxz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:nether_tower"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r NT_AX NT_AY NT_AZ <<< "$ANCHOR"
        NT_ID="$ntx0 $ntxz0"
        NT_SITE_X=$ntx0 NT_SITE_Z=$ntxz0
        echo "mns:nether_tower anchor: $ANCHOR"
        break
    fi
    echo "site $ntx0 $ntxz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$NT_ID" ] || fail "mns:nether_tower placed at no candidate site (every site refused, had minecraft:polished_blackstone, or was not low)"
ctl wait 40 >/dev/null
NT_AFTER=$(scan_max3 "$NT_AX" "$NT_AY" "$NT_AZ" minecraft:polished_blackstone)
echo "after mns:nether_tower at anchor $NT_AX $NT_AY $NT_AZ: minecraft:polished_blackstone=$NT_AFTER (threshold 515 = half of the exact template count 1030)"
[ "$NT_AFTER" -ge 515 ] || fail "only $NT_AFTER minecraft:polished_blackstone after placing mns:nether_tower (need >= 515)"
NT_POS=$({
    find_positions minecraft:polished_blackstone "$NT_AX" "$NT_AY" "$NT_AZ" 48
    find_positions minecraft:polished_blackstone "$NT_AX" $(( NT_AY + 16 )) "$NT_AZ" 48
    find_positions minecraft:polished_blackstone "$NT_AX" $(( NT_AY + 32 )) "$NT_AZ" 48
} | sort -u | head -1)
if [ -z "$NT_POS" ]; then
    echo "mns:nether_tower: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    NT_POS=$({ find_grid minecraft:polished_blackstone "$NT_AX" "$NT_AY" "$NT_AZ"; } | sort -u | head -1)
fi
echo "mns:nether_tower first signature position: $NT_POS"
[ -n "$NT_POS" ] || fail "no minecraft:polished_blackstone position found after placing mns:nether_tower near anchor $NT_AX $NT_AY $NT_AZ"
read -r NTPX NTPY NTPZ <<< "$NT_POS"
NT_READBACK=$(poll_block_eq "$NTPX" "$NTPY" "$NTPZ" minecraft:polished_blackstone)
echo "ctl block readback at mns:nether_tower signature position $NTPX $NTPY $NTPZ: $NT_READBACK (expected minecraft:polished_blackstone)"
[ "$NT_READBACK" = "minecraft:polished_blackstone" ] \
    || fail "the mns:nether_tower signature position $NTPX $NTPY $NTPZ reads $NT_READBACK by ctl block, not minecraft:polished_blackstone"

say "AX. mns:very_small_blackstone placement (3 minecraft:polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_bricks=0 at the accepted site; after >= 2 by scan_max3 at anchor/+16/+32; TWO distinct polled ctl block readbacks (signature + polished_blackstone_brick_slab second block) with +/-64 grid fallback (probe-sweep14-slice19.log: site 28480,64 centre-top minecraft:spruce_leaves@69, chunk+7-top minecraft:sand@62, before=0, after=3 exact, first position 28480 64 64, second position 28480 64 65)"
VSB_ID=""
VSB_AX= VSB_AY= VSB_AZ=
VSB_SITE_X=28480 VSB_SITE_Z=64
VSB_TOP="" VSB_TOP7=""
for site in "28352 0" "28480 64" "28608 -64" "28736 128" "28864 -128" "28992 0" "29120 64" "29248 -64" "29376 128" "29504 -128" "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128"; do
    read -r vsbx0 vsbxz0 <<< "$site"
    ctl tp "$vsbx0" 80 "$vsbxz0" >/dev/null; ctl wait 10 >/dev/null
    VSB_TOP=$(column_top "$vsbx0" "$vsbxz0")
    VSB_TOP7=$(column_top $(( (vsbx0/16)*16 + 7 )) $(( (vsbxz0/16)*16 + 7 )))
    echo "candidate site $vsbx0 $vsbxz0 centre-top=$VSB_TOP chunk+7-top=$VSB_TOP7 (checked before placing)"
    is_low_top "$VSB_TOP" && is_low_top "$VSB_TOP7" || { echo "centre-top $VSB_TOP or chunk+7-top $VSB_TOP7 is not low/non-liquid; skipping site $vsbx0 $vsbxz0"; continue; }
    BEFORE_VSB=$(scan_max3 "$vsbx0" 64 "$vsbxz0" minecraft:polished_blackstone_bricks)
    echo "candidate site $vsbx0 $vsbxz0: before minecraft:polished_blackstone_bricks=$BEFORE_VSB"
    [ "$BEFORE_VSB" = 0 ] || { echo "site $vsbx0 $vsbxz0 already has minecraft:polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:very_small_blackstone $vsbx0 64 $vsbxz0" | jq -r '.chat | join("\n")')
    echo "place mns:very_small_blackstone at $vsbx0 $vsbxz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:very_small_blackstone"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r VSB_AX VSB_AY VSB_AZ <<< "$ANCHOR"
        VSB_ID="$vsbx0 $vsbxz0"
        VSB_SITE_X=$vsbx0 VSB_SITE_Z=$vsbxz0
        echo "mns:very_small_blackstone anchor: $ANCHOR"
        break
    fi
    echo "site $vsbx0 $vsbxz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$VSB_ID" ] || fail "mns:very_small_blackstone placed at no candidate site (every site refused, had minecraft:polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
VSB_AFTER=$(scan_max3 "$VSB_AX" "$VSB_AY" "$VSB_AZ" minecraft:polished_blackstone_bricks)
echo "after mns:very_small_blackstone at anchor $VSB_AX $VSB_AY $VSB_AZ: minecraft:polished_blackstone_bricks=$VSB_AFTER (threshold 2, exact template count 3)"
[ "$VSB_AFTER" -ge 2 ] || fail "only $VSB_AFTER minecraft:polished_blackstone_bricks after placing mns:very_small_blackstone (need >= 2)"
VSB_POS=$({
    find_positions minecraft:polished_blackstone_bricks "$VSB_AX" "$VSB_AY" "$VSB_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$VSB_AX" $(( VSB_AY + 16 )) "$VSB_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$VSB_AX" $(( VSB_AY + 32 )) "$VSB_AZ" 48
} | sort -u | head -1)
if [ -z "$VSB_POS" ]; then
    echo "mns:very_small_blackstone: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    VSB_POS=$({ find_grid minecraft:polished_blackstone_bricks "$VSB_AX" "$VSB_AY" "$VSB_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_blackstone first signature position: $VSB_POS"
[ -n "$VSB_POS" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:very_small_blackstone near anchor $VSB_AX $VSB_AY $VSB_AZ"
read -r VSB_PX VSB_PY VSB_PZ <<< "$VSB_POS"
VSB_READBACK=$(poll_block_eq "$VSB_PX" "$VSB_PY" "$VSB_PZ" minecraft:polished_blackstone_bricks)
echo "ctl block readback at mns:very_small_blackstone signature position $VSB_PX $VSB_PY $VSB_PZ: $VSB_READBACK (expected minecraft:polished_blackstone_bricks)"
[ "$VSB_READBACK" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:very_small_blackstone signature position $VSB_PX $VSB_PY $VSB_PZ reads $VSB_READBACK by ctl block, not minecraft:polished_blackstone_bricks"
VSB_POS2=$({
    find_positions minecraft:polished_blackstone_brick_slab "$VSB_AX" "$VSB_AY" "$VSB_AZ" 48
    find_positions minecraft:polished_blackstone_brick_slab "$VSB_AX" $(( VSB_AY + 16 )) "$VSB_AZ" 48
    find_positions minecraft:polished_blackstone_brick_slab "$VSB_AX" $(( VSB_AY + 32 )) "$VSB_AZ" 48
} | sort -u | head -1)
if [ -z "$VSB_POS2" ]; then
    echo "mns:very_small_blackstone: no second-block position at anchor/+16/+32; falling back to the +/-64 grid"
    VSB_POS2=$({ find_grid minecraft:polished_blackstone_brick_slab "$VSB_AX" "$VSB_AY" "$VSB_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_blackstone second-block position: $VSB_POS2"
[ -n "$VSB_POS2" ] || fail "no minecraft:polished_blackstone_brick_slab position found after placing mns:very_small_blackstone near anchor $VSB_AX $VSB_AY $VSB_AZ"
read -r VSB_QX VSB_QY VSB_QZ <<< "$VSB_POS2"
VSB_READBACK2=$(poll_block_eq "$VSB_QX" "$VSB_QY" "$VSB_QZ" minecraft:polished_blackstone_brick_slab)
echo "ctl block second readback at mns:very_small_blackstone second-block position $VSB_QX $VSB_QY $VSB_QZ: $VSB_READBACK2 (expected minecraft:polished_blackstone_brick_slab)"
[ "$VSB_READBACK2" = "minecraft:polished_blackstone_brick_slab" ] \
    || fail "the mns:very_small_blackstone second-block position $VSB_QX $VSB_QY $VSB_QZ reads $VSB_READBACK2 by ctl block, not minecraft:polished_blackstone_brick_slab"

say "AY. mns:very_small_blackstone_2 placement (4 minecraft:polished_blackstone_brick_slab in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:polished_blackstone_brick_slab=0 at the accepted site; after >= 2 by scan_max3 at anchor/+16/+32; TWO distinct polled ctl block readbacks (signature + cracked_polished_blackstone_bricks second block) with +/-64 grid fallback (probe-sweep14-slice19.log: site 28736,128 centre-top minecraft:grass_block@66, chunk+7-top minecraft:spruce_leaves@72, before=0, after=4 exact, first position 28735 67 129, second position 28735 68 128)"
VSB2_ID=""
VSB2_AX= VSB2_AY= VSB2_AZ=
VSB2_SITE_X=28736 VSB2_SITE_Z=128
VSB2_TOP="" VSB2_TOP7=""
for site in "28736 128" "28864 -128" "28992 0" "29120 64" "29248 -64" "29376 128" "29504 -128" "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128"; do
    read -r vsb2x0 vsb2xz0 <<< "$site"
    ctl tp "$vsb2x0" 80 "$vsb2xz0" >/dev/null; ctl wait 10 >/dev/null
    VSB2_TOP=$(column_top "$vsb2x0" "$vsb2xz0")
    VSB2_TOP7=$(column_top $(( (vsb2x0/16)*16 + 7 )) $(( (vsb2xz0/16)*16 + 7 )))
    echo "candidate site $vsb2x0 $vsb2xz0 centre-top=$VSB2_TOP chunk+7-top=$VSB2_TOP7 (checked before placing)"
    is_low_top "$VSB2_TOP" && is_low_top "$VSB2_TOP7" || { echo "centre-top $VSB2_TOP or chunk+7-top $VSB2_TOP7 is not low/non-liquid; skipping site $vsb2x0 $vsb2xz0"; continue; }
    BEFORE_VSB2=$(scan_max3 "$vsb2x0" 64 "$vsb2xz0" minecraft:polished_blackstone_brick_slab)
    echo "candidate site $vsb2x0 $vsb2xz0: before minecraft:polished_blackstone_brick_slab=$BEFORE_VSB2"
    [ "$BEFORE_VSB2" = 0 ] || { echo "site $vsb2x0 $vsb2xz0 already has minecraft:polished_blackstone_brick_slab; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:very_small_blackstone_2 $vsb2x0 64 $vsb2xz0" | jq -r '.chat | join("\n")')
    echo "place mns:very_small_blackstone_2 at $vsb2x0 $vsb2xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:very_small_blackstone_2"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r VSB2_AX VSB2_AY VSB2_AZ <<< "$ANCHOR"
        VSB2_ID="$vsb2x0 $vsb2xz0"
        VSB2_SITE_X=$vsb2x0 VSB2_SITE_Z=$vsb2xz0
        echo "mns:very_small_blackstone_2 anchor: $ANCHOR"
        break
    fi
    echo "site $vsb2x0 $vsb2xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$VSB2_ID" ] || fail "mns:very_small_blackstone_2 placed at no candidate site (every site refused, had minecraft:polished_blackstone_brick_slab, or was not low)"
ctl wait 40 >/dev/null
VSB2_AFTER=$(scan_max3 "$VSB2_AX" "$VSB2_AY" "$VSB2_AZ" minecraft:polished_blackstone_brick_slab)
echo "after mns:very_small_blackstone_2 at anchor $VSB2_AX $VSB2_AY $VSB2_AZ: minecraft:polished_blackstone_brick_slab=$VSB2_AFTER (threshold 2, exact template count 4)"
[ "$VSB2_AFTER" -ge 2 ] || fail "only $VSB2_AFTER minecraft:polished_blackstone_brick_slab after placing mns:very_small_blackstone_2 (need >= 2)"
VSB2_POS=$({
    find_positions minecraft:polished_blackstone_brick_slab "$VSB2_AX" "$VSB2_AY" "$VSB2_AZ" 48
    find_positions minecraft:polished_blackstone_brick_slab "$VSB2_AX" $(( VSB2_AY + 16 )) "$VSB2_AZ" 48
    find_positions minecraft:polished_blackstone_brick_slab "$VSB2_AX" $(( VSB2_AY + 32 )) "$VSB2_AZ" 48
} | sort -u | head -1)
if [ -z "$VSB2_POS" ]; then
    echo "mns:very_small_blackstone_2: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    VSB2_POS=$({ find_grid minecraft:polished_blackstone_brick_slab "$VSB2_AX" "$VSB2_AY" "$VSB2_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_blackstone_2 first signature position: $VSB2_POS"
[ -n "$VSB2_POS" ] || fail "no minecraft:polished_blackstone_brick_slab position found after placing mns:very_small_blackstone_2 near anchor $VSB2_AX $VSB2_AY $VSB2_AZ"
read -r VSB2_PX VSB2_PY VSB2_PZ <<< "$VSB2_POS"
VSB2_READBACK=$(poll_block_eq "$VSB2_PX" "$VSB2_PY" "$VSB2_PZ" minecraft:polished_blackstone_brick_slab)
echo "ctl block readback at mns:very_small_blackstone_2 signature position $VSB2_PX $VSB2_PY $VSB2_PZ: $VSB2_READBACK (expected minecraft:polished_blackstone_brick_slab)"
[ "$VSB2_READBACK" = "minecraft:polished_blackstone_brick_slab" ] \
    || fail "the mns:very_small_blackstone_2 signature position $VSB2_PX $VSB2_PY $VSB2_PZ reads $VSB2_READBACK by ctl block, not minecraft:polished_blackstone_brick_slab"
VSB2_POS2=$({
    find_positions minecraft:cracked_polished_blackstone_bricks "$VSB2_AX" "$VSB2_AY" "$VSB2_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$VSB2_AX" $(( VSB2_AY + 16 )) "$VSB2_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$VSB2_AX" $(( VSB2_AY + 32 )) "$VSB2_AZ" 48
} | sort -u | head -1)
if [ -z "$VSB2_POS2" ]; then
    echo "mns:very_small_blackstone_2: no second-block position at anchor/+16/+32; falling back to the +/-64 grid"
    VSB2_POS2=$({ find_grid minecraft:cracked_polished_blackstone_bricks "$VSB2_AX" "$VSB2_AY" "$VSB2_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_blackstone_2 second-block position: $VSB2_POS2"
[ -n "$VSB2_POS2" ] || fail "no minecraft:cracked_polished_blackstone_bricks position found after placing mns:very_small_blackstone_2 near anchor $VSB2_AX $VSB2_AY $VSB2_AZ"
read -r VSB2_QX VSB2_QY VSB2_QZ <<< "$VSB2_POS2"
VSB2_READBACK2=$(poll_block_eq "$VSB2_QX" "$VSB2_QY" "$VSB2_QZ" minecraft:cracked_polished_blackstone_bricks)
echo "ctl block second readback at mns:very_small_blackstone_2 second-block position $VSB2_QX $VSB2_QY $VSB2_QZ: $VSB2_READBACK2 (expected minecraft:cracked_polished_blackstone_bricks)"
[ "$VSB2_READBACK2" = "minecraft:cracked_polished_blackstone_bricks" ] \
    || fail "the mns:very_small_blackstone_2 second-block position $VSB2_QX $VSB2_QY $VSB2_QZ reads $VSB2_READBACK2 by ctl block, not minecraft:cracked_polished_blackstone_bricks"

say "AZ. mns:very_small_blackstone_3 placement (3 minecraft:cracked_polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:cracked_polished_blackstone_bricks=0 at the accepted site; after >= 2 by scan_max3 at anchor/+16/+32; TWO distinct polled ctl block readbacks (signature + polished_blackstone_bricks second block) with +/-64 grid fallback (probe-sweep14-slice19.log: site 29120,64 centre-top minecraft:dark_oak_leaves@74, chunk+7-top minecraft:dark_oak_leaves@78, before=0, after=3 exact, first position 29120 69 64, second position 29120 69 63)"
VSB3_ID=""
VSB3_AX= VSB3_AY= VSB3_AZ=
VSB3_SITE_X=29120 VSB3_SITE_Z=64
VSB3_TOP="" VSB3_TOP7=""
for site in "29120 64" "29248 -64" "29376 128" "29504 -128" "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128"; do
    read -r vsb3x0 vsb3xz0 <<< "$site"
    ctl tp "$vsb3x0" 80 "$vsb3xz0" >/dev/null; ctl wait 10 >/dev/null
    VSB3_TOP=$(column_top "$vsb3x0" "$vsb3xz0")
    VSB3_TOP7=$(column_top $(( (vsb3x0/16)*16 + 7 )) $(( (vsb3xz0/16)*16 + 7 )))
    echo "candidate site $vsb3x0 $vsb3xz0 centre-top=$VSB3_TOP chunk+7-top=$VSB3_TOP7 (checked before placing)"
    is_low_top "$VSB3_TOP" && is_low_top "$VSB3_TOP7" || { echo "centre-top $VSB3_TOP or chunk+7-top $VSB3_TOP7 is not low/non-liquid; skipping site $vsb3x0 $vsb3xz0"; continue; }
    BEFORE_VSB3=$(scan_max3 "$vsb3x0" 64 "$vsb3xz0" minecraft:cracked_polished_blackstone_bricks)
    echo "candidate site $vsb3x0 $vsb3xz0: before minecraft:cracked_polished_blackstone_bricks=$BEFORE_VSB3"
    [ "$BEFORE_VSB3" = 0 ] || { echo "site $vsb3x0 $vsb3xz0 already has minecraft:cracked_polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:very_small_blackstone_3 $vsb3x0 64 $vsb3xz0" | jq -r '.chat | join("\n")')
    echo "place mns:very_small_blackstone_3 at $vsb3x0 $vsb3xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:very_small_blackstone_3"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r VSB3_AX VSB3_AY VSB3_AZ <<< "$ANCHOR"
        VSB3_ID="$vsb3x0 $vsb3xz0"
        VSB3_SITE_X=$vsb3x0 VSB3_SITE_Z=$vsb3xz0
        echo "mns:very_small_blackstone_3 anchor: $ANCHOR"
        break
    fi
    echo "site $vsb3x0 $vsb3xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$VSB3_ID" ] || fail "mns:very_small_blackstone_3 placed at no candidate site (every site refused, had minecraft:cracked_polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
VSB3_AFTER=$(scan_max3 "$VSB3_AX" "$VSB3_AY" "$VSB3_AZ" minecraft:cracked_polished_blackstone_bricks)
echo "after mns:very_small_blackstone_3 at anchor $VSB3_AX $VSB3_AY $VSB3_AZ: minecraft:cracked_polished_blackstone_bricks=$VSB3_AFTER (threshold 2, exact template count 3)"
[ "$VSB3_AFTER" -ge 2 ] || fail "only $VSB3_AFTER minecraft:cracked_polished_blackstone_bricks after placing mns:very_small_blackstone_3 (need >= 2)"
VSB3_POS=$({
    find_positions minecraft:cracked_polished_blackstone_bricks "$VSB3_AX" "$VSB3_AY" "$VSB3_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$VSB3_AX" $(( VSB3_AY + 16 )) "$VSB3_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$VSB3_AX" $(( VSB3_AY + 32 )) "$VSB3_AZ" 48
} | sort -u | head -1)
if [ -z "$VSB3_POS" ]; then
    echo "mns:very_small_blackstone_3: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    VSB3_POS=$({ find_grid minecraft:cracked_polished_blackstone_bricks "$VSB3_AX" "$VSB3_AY" "$VSB3_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_blackstone_3 first signature position: $VSB3_POS"
[ -n "$VSB3_POS" ] || fail "no minecraft:cracked_polished_blackstone_bricks position found after placing mns:very_small_blackstone_3 near anchor $VSB3_AX $VSB3_AY $VSB3_AZ"
read -r VSB3_PX VSB3_PY VSB3_PZ <<< "$VSB3_POS"
VSB3_READBACK=$(poll_block_eq "$VSB3_PX" "$VSB3_PY" "$VSB3_PZ" minecraft:cracked_polished_blackstone_bricks)
echo "ctl block readback at mns:very_small_blackstone_3 signature position $VSB3_PX $VSB3_PY $VSB3_PZ: $VSB3_READBACK (expected minecraft:cracked_polished_blackstone_bricks)"
[ "$VSB3_READBACK" = "minecraft:cracked_polished_blackstone_bricks" ] \
    || fail "the mns:very_small_blackstone_3 signature position $VSB3_PX $VSB3_PY $VSB3_PZ reads $VSB3_READBACK by ctl block, not minecraft:cracked_polished_blackstone_bricks"
VSB3_POS2=$({
    find_positions minecraft:polished_blackstone_bricks "$VSB3_AX" "$VSB3_AY" "$VSB3_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$VSB3_AX" $(( VSB3_AY + 16 )) "$VSB3_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$VSB3_AX" $(( VSB3_AY + 32 )) "$VSB3_AZ" 48
} | sort -u | head -1)
if [ -z "$VSB3_POS2" ]; then
    echo "mns:very_small_blackstone_3: no second-block position at anchor/+16/+32; falling back to the +/-64 grid"
    VSB3_POS2=$({ find_grid minecraft:polished_blackstone_bricks "$VSB3_AX" "$VSB3_AY" "$VSB3_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_blackstone_3 second-block position: $VSB3_POS2"
[ -n "$VSB3_POS2" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:very_small_blackstone_3 near anchor $VSB3_AX $VSB3_AY $VSB3_AZ"
read -r VSB3_QX VSB3_QY VSB3_QZ <<< "$VSB3_POS2"
VSB3_READBACK2=$(poll_block_eq "$VSB3_QX" "$VSB3_QY" "$VSB3_QZ" minecraft:polished_blackstone_bricks)
echo "ctl block second readback at mns:very_small_blackstone_3 second-block position $VSB3_QX $VSB3_QY $VSB3_QZ: $VSB3_READBACK2 (expected minecraft:polished_blackstone_bricks)"
[ "$VSB3_READBACK2" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:very_small_blackstone_3 second-block position $VSB3_QX $VSB3_QY $VSB3_QZ reads $VSB3_READBACK2 by ctl block, not minecraft:polished_blackstone_bricks"

say "BA. mns:very_small_blackstone_4 placement (1 minecraft:cracked_polished_blackstone_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:cracked_polished_blackstone_bricks=0 at the accepted site; after >= 1 by scan_max3 at anchor/+16/+32; TWO distinct polled ctl block readbacks (signature + polished_blackstone_bricks second block) with +/-64 grid fallback (probe-sweep14-slice19.log: site 29632,0 centre-top minecraft:sand@67, chunk+7-top minecraft:red_tulip@68, before=0, after=1 exact, first position 29632 68 -1, second position 29632 69 -1)"
VSB4_ID=""
VSB4_AX= VSB4_AY= VSB4_AZ=
VSB4_SITE_X=29632 VSB4_SITE_Z=0
VSB4_TOP="" VSB4_TOP7=""
for site in "29504 -128" "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128"; do
    read -r vsb4x0 vsb4xz0 <<< "$site"
    ctl tp "$vsb4x0" 80 "$vsb4xz0" >/dev/null; ctl wait 10 >/dev/null
    VSB4_TOP=$(column_top "$vsb4x0" "$vsb4xz0")
    VSB4_TOP7=$(column_top $(( (vsb4x0/16)*16 + 7 )) $(( (vsb4xz0/16)*16 + 7 )))
    echo "candidate site $vsb4x0 $vsb4xz0 centre-top=$VSB4_TOP chunk+7-top=$VSB4_TOP7 (checked before placing)"
    is_low_top "$VSB4_TOP" && is_low_top "$VSB4_TOP7" || { echo "centre-top $VSB4_TOP or chunk+7-top $VSB4_TOP7 is not low/non-liquid; skipping site $vsb4x0 $vsb4xz0"; continue; }
    BEFORE_VSB4=$(scan_max3 "$vsb4x0" 64 "$vsb4xz0" minecraft:cracked_polished_blackstone_bricks)
    echo "candidate site $vsb4x0 $vsb4xz0: before minecraft:cracked_polished_blackstone_bricks=$BEFORE_VSB4"
    [ "$BEFORE_VSB4" = 0 ] || { echo "site $vsb4x0 $vsb4xz0 already has minecraft:cracked_polished_blackstone_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:very_small_blackstone_4 $vsb4x0 64 $vsb4xz0" | jq -r '.chat | join("\n")')
    echo "place mns:very_small_blackstone_4 at $vsb4x0 $vsb4xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:very_small_blackstone_4"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r VSB4_AX VSB4_AY VSB4_AZ <<< "$ANCHOR"
        VSB4_ID="$vsb4x0 $vsb4xz0"
        VSB4_SITE_X=$vsb4x0 VSB4_SITE_Z=$vsb4xz0
        echo "mns:very_small_blackstone_4 anchor: $ANCHOR"
        break
    fi
    echo "site $vsb4x0 $vsb4xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$VSB4_ID" ] || fail "mns:very_small_blackstone_4 placed at no candidate site (every site refused, had minecraft:cracked_polished_blackstone_bricks, or was not low)"
ctl wait 40 >/dev/null
VSB4_AFTER=$(scan_max3 "$VSB4_AX" "$VSB4_AY" "$VSB4_AZ" minecraft:cracked_polished_blackstone_bricks)
echo "after mns:very_small_blackstone_4 at anchor $VSB4_AX $VSB4_AY $VSB4_AZ: minecraft:cracked_polished_blackstone_bricks=$VSB4_AFTER (threshold 1, exact template count 1)"
[ "$VSB4_AFTER" -ge 1 ] || fail "only $VSB4_AFTER minecraft:cracked_polished_blackstone_bricks after placing mns:very_small_blackstone_4 (need >= 1)"
VSB4_POS=$({
    find_positions minecraft:cracked_polished_blackstone_bricks "$VSB4_AX" "$VSB4_AY" "$VSB4_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$VSB4_AX" $(( VSB4_AY + 16 )) "$VSB4_AZ" 48
    find_positions minecraft:cracked_polished_blackstone_bricks "$VSB4_AX" $(( VSB4_AY + 32 )) "$VSB4_AZ" 48
} | sort -u | head -1)
if [ -z "$VSB4_POS" ]; then
    echo "mns:very_small_blackstone_4: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    VSB4_POS=$({ find_grid minecraft:cracked_polished_blackstone_bricks "$VSB4_AX" "$VSB4_AY" "$VSB4_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_blackstone_4 first signature position: $VSB4_POS"
[ -n "$VSB4_POS" ] || fail "no minecraft:cracked_polished_blackstone_bricks position found after placing mns:very_small_blackstone_4 near anchor $VSB4_AX $VSB4_AY $VSB4_AZ"
read -r VSB4_PX VSB4_PY VSB4_PZ <<< "$VSB4_POS"
VSB4_READBACK=$(poll_block_eq "$VSB4_PX" "$VSB4_PY" "$VSB4_PZ" minecraft:cracked_polished_blackstone_bricks)
echo "ctl block readback at mns:very_small_blackstone_4 signature position $VSB4_PX $VSB4_PY $VSB4_PZ: $VSB4_READBACK (expected minecraft:cracked_polished_blackstone_bricks)"
[ "$VSB4_READBACK" = "minecraft:cracked_polished_blackstone_bricks" ] \
    || fail "the mns:very_small_blackstone_4 signature position $VSB4_PX $VSB4_PY $VSB4_PZ reads $VSB4_READBACK by ctl block, not minecraft:cracked_polished_blackstone_bricks"
VSB4_POS2=$({
    find_positions minecraft:polished_blackstone_bricks "$VSB4_AX" "$VSB4_AY" "$VSB4_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$VSB4_AX" $(( VSB4_AY + 16 )) "$VSB4_AZ" 48
    find_positions minecraft:polished_blackstone_bricks "$VSB4_AX" $(( VSB4_AY + 32 )) "$VSB4_AZ" 48
} | sort -u | head -1)
if [ -z "$VSB4_POS2" ]; then
    echo "mns:very_small_blackstone_4: no second-block position at anchor/+16/+32; falling back to the +/-64 grid"
    VSB4_POS2=$({ find_grid minecraft:polished_blackstone_bricks "$VSB4_AX" "$VSB4_AY" "$VSB4_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_blackstone_4 second-block position: $VSB4_POS2"
[ -n "$VSB4_POS2" ] || fail "no minecraft:polished_blackstone_bricks position found after placing mns:very_small_blackstone_4 near anchor $VSB4_AX $VSB4_AY $VSB4_AZ"
read -r VSB4_QX VSB4_QY VSB4_QZ <<< "$VSB4_POS2"
VSB4_READBACK2=$(poll_block_eq "$VSB4_QX" "$VSB4_QY" "$VSB4_QZ" minecraft:polished_blackstone_bricks)
echo "ctl block second readback at mns:very_small_blackstone_4 second-block position $VSB4_QX $VSB4_QY $VSB4_QZ: $VSB4_READBACK2 (expected minecraft:polished_blackstone_bricks)"
[ "$VSB4_READBACK2" = "minecraft:polished_blackstone_bricks" ] \
    || fail "the mns:very_small_blackstone_4 second-block position $VSB4_QX $VSB4_QY $VSB4_QZ reads $VSB4_READBACK2 by ctl block, not minecraft:polished_blackstone_bricks"

say "BB. mns:very_small_nether_brick placement (3 minecraft:cracked_nether_bricks in its single template after patch 5)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:cracked_nether_bricks=0 at the accepted site; after >= 2 by scan_max3 at anchor/+16/+32; TWO distinct polled ctl block readbacks (signature + nether_brick_slab second block) with +/-64 grid fallback (probe-sweep14-slice19.log: site 29632,0 centre-top minecraft:polished_blackstone_brick_wall@68 after BA placed there, chunk+7-top minecraft:red_tulip@68, before=0, after=3 exact, first position 29631 68 0, second position 29632 68 1)"
VNB_ID=""
VNB_AX= VNB_AY= VNB_AZ=
VNB_SITE_X=29632 VNB_SITE_Z=0
VNB_TOP="" VNB_TOP7=""
for site in "29632 0" "29760 64" "29888 -64" "30016 128" "30144 -128"; do
    read -r vnbxx0 vnbxxz0 <<< "$site"
    ctl tp "$vnbxx0" 80 "$vnbxxz0" >/dev/null; ctl wait 10 >/dev/null
    VNB_TOP=$(column_top "$vnbxx0" "$vnbxxz0")
    VNB_TOP7=$(column_top $(( (vnbxx0/16)*16 + 7 )) $(( (vnbxxz0/16)*16 + 7 )))
    echo "candidate site $vnbxx0 $vnbxxz0 centre-top=$VNB_TOP chunk+7-top=$VNB_TOP7 (checked before placing)"
    is_low_top "$VNB_TOP" && is_low_top "$VNB_TOP7" || { echo "centre-top $VNB_TOP or chunk+7-top $VNB_TOP7 is not low/non-liquid; skipping site $vnbxx0 $vnbxxz0"; continue; }
    BEFORE_VNB=$(scan_max3 "$vnbxx0" 64 "$vnbxxz0" minecraft:cracked_nether_bricks)
    echo "candidate site $vnbxx0 $vnbxxz0: before minecraft:cracked_nether_bricks=$BEFORE_VNB"
    [ "$BEFORE_VNB" = 0 ] || { echo "site $vnbxx0 $vnbxxz0 already has minecraft:cracked_nether_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:very_small_nether_brick $vnbxx0 64 $vnbxxz0" | jq -r '.chat | join("\n")')
    echo "place mns:very_small_nether_brick at $vnbxx0 $vnbxxz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:very_small_nether_brick"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r VNB_AX VNB_AY VNB_AZ <<< "$ANCHOR"
        VNB_ID="$vnbxx0 $vnbxxz0"
        VNB_SITE_X=$vnbxx0 VNB_SITE_Z=$vnbxxz0
        echo "mns:very_small_nether_brick anchor: $ANCHOR"
        break
    fi
    echo "site $vnbxx0 $vnbxxz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$VNB_ID" ] || fail "mns:very_small_nether_brick placed at no candidate site (every site refused, had minecraft:cracked_nether_bricks, or was not low)"
ctl wait 40 >/dev/null
VNB_AFTER=$(scan_max3 "$VNB_AX" "$VNB_AY" "$VNB_AZ" minecraft:cracked_nether_bricks)
echo "after mns:very_small_nether_brick at anchor $VNB_AX $VNB_AY $VNB_AZ: minecraft:cracked_nether_bricks=$VNB_AFTER (threshold 2, exact template count 3)"
[ "$VNB_AFTER" -ge 2 ] || fail "only $VNB_AFTER minecraft:cracked_nether_bricks after placing mns:very_small_nether_brick (need >= 2)"
VNB_POS=$({
    find_positions minecraft:cracked_nether_bricks "$VNB_AX" "$VNB_AY" "$VNB_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$VNB_AX" $(( VNB_AY + 16 )) "$VNB_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$VNB_AX" $(( VNB_AY + 32 )) "$VNB_AZ" 48
} | sort -u | head -1)
if [ -z "$VNB_POS" ]; then
    echo "mns:very_small_nether_brick: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    VNB_POS=$({ find_grid minecraft:cracked_nether_bricks "$VNB_AX" "$VNB_AY" "$VNB_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_nether_brick first signature position: $VNB_POS"
[ -n "$VNB_POS" ] || fail "no minecraft:cracked_nether_bricks position found after placing mns:very_small_nether_brick near anchor $VNB_AX $VNB_AY $VNB_AZ"
read -r VNB_PX VNB_PY VNB_PZ <<< "$VNB_POS"
VNB_READBACK=$(poll_block_eq "$VNB_PX" "$VNB_PY" "$VNB_PZ" minecraft:cracked_nether_bricks)
echo "ctl block readback at mns:very_small_nether_brick signature position $VNB_PX $VNB_PY $VNB_PZ: $VNB_READBACK (expected minecraft:cracked_nether_bricks)"
[ "$VNB_READBACK" = "minecraft:cracked_nether_bricks" ] \
    || fail "the mns:very_small_nether_brick signature position $VNB_PX $VNB_PY $VNB_PZ reads $VNB_READBACK by ctl block, not minecraft:cracked_nether_bricks"
VNB_POS2=$({
    find_positions minecraft:nether_brick_slab "$VNB_AX" "$VNB_AY" "$VNB_AZ" 48
    find_positions minecraft:nether_brick_slab "$VNB_AX" $(( VNB_AY + 16 )) "$VNB_AZ" 48
    find_positions minecraft:nether_brick_slab "$VNB_AX" $(( VNB_AY + 32 )) "$VNB_AZ" 48
} | sort -u | head -1)
if [ -z "$VNB_POS2" ]; then
    echo "mns:very_small_nether_brick: no second-block position at anchor/+16/+32; falling back to the +/-64 grid"
    VNB_POS2=$({ find_grid minecraft:nether_brick_slab "$VNB_AX" "$VNB_AY" "$VNB_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_nether_brick second-block position: $VNB_POS2"
[ -n "$VNB_POS2" ] || fail "no minecraft:nether_brick_slab position found after placing mns:very_small_nether_brick near anchor $VNB_AX $VNB_AY $VNB_AZ"
read -r VNB_QX VNB_QY VNB_QZ <<< "$VNB_POS2"
VNB_READBACK2=$(poll_block_eq "$VNB_QX" "$VNB_QY" "$VNB_QZ" minecraft:nether_brick_slab)
echo "ctl block second readback at mns:very_small_nether_brick second-block position $VNB_QX $VNB_QY $VNB_QZ: $VNB_READBACK2 (expected minecraft:nether_brick_slab)"
[ "$VNB_READBACK2" = "minecraft:nether_brick_slab" ] \
    || fail "the mns:very_small_nether_brick second-block position $VNB_QX $VNB_QY $VNB_QZ reads $VNB_READBACK2 by ctl block, not minecraft:nether_brick_slab"

say "BC. mns:very_small_nether_brick_2 placement (2 minecraft:nether_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:nether_bricks=0 at the accepted site; after >= 1 by scan_max3 at anchor/+16/+32; TWO distinct polled ctl block readbacks (signature + nether_brick_slab second block) with +/-64 grid fallback (probe-sweep14-slice19.log: site 30016,128 centre-top minecraft:grass_block@72, chunk+7-top minecraft:grass_block@75, before=0, after=2 exact, first position 30016 73 128, second position 30015 73 128)"
VNB2_ID=""
VNB2_AX= VNB2_AY= VNB2_AZ=
VNB2_SITE_X=30016 VNB2_SITE_Z=128
VNB2_TOP="" VNB2_TOP7=""
for site in "29888 -64" "30016 128" "30144 -128"; do
    read -r vnb2x0 vnb2xz0 <<< "$site"
    ctl tp "$vnb2x0" 80 "$vnb2xz0" >/dev/null; ctl wait 10 >/dev/null
    VNB2_TOP=$(column_top "$vnb2x0" "$vnb2xz0")
    VNB2_TOP7=$(column_top $(( (vnb2x0/16)*16 + 7 )) $(( (vnb2xz0/16)*16 + 7 )))
    echo "candidate site $vnb2x0 $vnb2xz0 centre-top=$VNB2_TOP chunk+7-top=$VNB2_TOP7 (checked before placing)"
    is_low_top "$VNB2_TOP" && is_low_top "$VNB2_TOP7" || { echo "centre-top $VNB2_TOP or chunk+7-top $VNB2_TOP7 is not low/non-liquid; skipping site $vnb2x0 $vnb2xz0"; continue; }
    BEFORE_VNB2=$(scan_max3 "$vnb2x0" 64 "$vnb2xz0" minecraft:nether_bricks)
    echo "candidate site $vnb2x0 $vnb2xz0: before minecraft:nether_bricks=$BEFORE_VNB2"
    [ "$BEFORE_VNB2" = 0 ] || { echo "site $vnb2x0 $vnb2xz0 already has minecraft:nether_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:very_small_nether_brick_2 $vnb2x0 64 $vnb2xz0" | jq -r '.chat | join("\n")')
    echo "place mns:very_small_nether_brick_2 at $vnb2x0 $vnb2xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:very_small_nether_brick_2"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r VNB2_AX VNB2_AY VNB2_AZ <<< "$ANCHOR"
        VNB2_ID="$vnb2x0 $vnb2xz0"
        VNB2_SITE_X=$vnb2x0 VNB2_SITE_Z=$vnb2xz0
        echo "mns:very_small_nether_brick_2 anchor: $ANCHOR"
        break
    fi
    echo "site $vnb2x0 $vnb2xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$VNB2_ID" ] || fail "mns:very_small_nether_brick_2 placed at no candidate site (every site refused, had minecraft:nether_bricks, or was not low)"
ctl wait 40 >/dev/null
VNB2_AFTER=$(scan_max3 "$VNB2_AX" "$VNB2_AY" "$VNB2_AZ" minecraft:nether_bricks)
echo "after mns:very_small_nether_brick_2 at anchor $VNB2_AX $VNB2_AY $VNB2_AZ: minecraft:nether_bricks=$VNB2_AFTER (threshold 1, exact template count 2)"
[ "$VNB2_AFTER" -ge 1 ] || fail "only $VNB2_AFTER minecraft:nether_bricks after placing mns:very_small_nether_brick_2 (need >= 1)"
VNB2_POS=$({
    find_positions minecraft:nether_bricks "$VNB2_AX" "$VNB2_AY" "$VNB2_AZ" 48
    find_positions minecraft:nether_bricks "$VNB2_AX" $(( VNB2_AY + 16 )) "$VNB2_AZ" 48
    find_positions minecraft:nether_bricks "$VNB2_AX" $(( VNB2_AY + 32 )) "$VNB2_AZ" 48
} | sort -u | head -1)
if [ -z "$VNB2_POS" ]; then
    echo "mns:very_small_nether_brick_2: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    VNB2_POS=$({ find_grid minecraft:nether_bricks "$VNB2_AX" "$VNB2_AY" "$VNB2_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_nether_brick_2 first signature position: $VNB2_POS"
[ -n "$VNB2_POS" ] || fail "no minecraft:nether_bricks position found after placing mns:very_small_nether_brick_2 near anchor $VNB2_AX $VNB2_AY $VNB2_AZ"
read -r VNB2_PX VNB2_PY VNB2_PZ <<< "$VNB2_POS"
VNB2_READBACK=$(poll_block_eq "$VNB2_PX" "$VNB2_PY" "$VNB2_PZ" minecraft:nether_bricks)
echo "ctl block readback at mns:very_small_nether_brick_2 signature position $VNB2_PX $VNB2_PY $VNB2_PZ: $VNB2_READBACK (expected minecraft:nether_bricks)"
[ "$VNB2_READBACK" = "minecraft:nether_bricks" ] \
    || fail "the mns:very_small_nether_brick_2 signature position $VNB2_PX $VNB2_PY $VNB2_PZ reads $VNB2_READBACK by ctl block, not minecraft:nether_bricks"
VNB2_POS2=$({
    find_positions minecraft:nether_brick_slab "$VNB2_AX" "$VNB2_AY" "$VNB2_AZ" 48
    find_positions minecraft:nether_brick_slab "$VNB2_AX" $(( VNB2_AY + 16 )) "$VNB2_AZ" 48
    find_positions minecraft:nether_brick_slab "$VNB2_AX" $(( VNB2_AY + 32 )) "$VNB2_AZ" 48
} | sort -u | head -1)
if [ -z "$VNB2_POS2" ]; then
    echo "mns:very_small_nether_brick_2: no second-block position at anchor/+16/+32; falling back to the +/-64 grid"
    VNB2_POS2=$({ find_grid minecraft:nether_brick_slab "$VNB2_AX" "$VNB2_AY" "$VNB2_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_nether_brick_2 second-block position: $VNB2_POS2"
[ -n "$VNB2_POS2" ] || fail "no minecraft:nether_brick_slab position found after placing mns:very_small_nether_brick_2 near anchor $VNB2_AX $VNB2_AY $VNB2_AZ"
read -r VNB2_QX VNB2_QY VNB2_QZ <<< "$VNB2_POS2"
VNB2_READBACK2=$(poll_block_eq "$VNB2_QX" "$VNB2_QY" "$VNB2_QZ" minecraft:nether_brick_slab)
echo "ctl block second readback at mns:very_small_nether_brick_2 second-block position $VNB2_QX $VNB2_QY $VNB2_QZ: $VNB2_READBACK2 (expected minecraft:nether_brick_slab)"
[ "$VNB2_READBACK2" = "minecraft:nether_brick_slab" ] \
    || fail "the mns:very_small_nether_brick_2 second-block position $VNB2_QX $VNB2_QY $VNB2_QZ reads $VNB2_READBACK2 by ctl block, not minecraft:nether_brick_slab"

say "BD. mns:very_small_nether_brick_3 placement (3 minecraft:cracked_nether_bricks in its single template)"
echo "expected: centre-top AND chunk+7,+7 checked before placing (both low: y<=80, non-liquid); before minecraft:cracked_nether_bricks=0 at the accepted site; after >= 2 by scan_max3 at anchor/+16/+32; TWO distinct polled ctl block readbacks (signature + nether_brick_wall second block) with +/-64 grid fallback (probe-sweep14-slice19.log: site 30016,128 centre-top minecraft:nether_brick_wall@75 after BC placed there, chunk+7-top minecraft:grass_block@75, before=0, after=3 exact, first position 30016 73 127, second position 30015 73 127)"
VNB3_ID=""
VNB3_AX= VNB3_AY= VNB3_AZ=
VNB3_SITE_X=30016 VNB3_SITE_Z=128
VNB3_TOP="" VNB3_TOP7=""
for site in "30016 128" "30144 -128"; do
    read -r vnb3x0 vnb3xz0 <<< "$site"
    ctl tp "$vnb3x0" 80 "$vnb3xz0" >/dev/null; ctl wait 10 >/dev/null
    VNB3_TOP=$(column_top "$vnb3x0" "$vnb3xz0")
    VNB3_TOP7=$(column_top $(( (vnb3x0/16)*16 + 7 )) $(( (vnb3xz0/16)*16 + 7 )))
    echo "candidate site $vnb3x0 $vnb3xz0 centre-top=$VNB3_TOP chunk+7-top=$VNB3_TOP7 (checked before placing)"
    is_low_top "$VNB3_TOP" && is_low_top "$VNB3_TOP7" || { echo "centre-top $VNB3_TOP or chunk+7-top $VNB3_TOP7 is not low/non-liquid; skipping site $vnb3x0 $vnb3xz0"; continue; }
    BEFORE_VNB3=$(scan_max3 "$vnb3x0" 64 "$vnb3xz0" minecraft:cracked_nether_bricks)
    echo "candidate site $vnb3x0 $vnb3xz0: before minecraft:cracked_nether_bricks=$BEFORE_VNB3"
    [ "$BEFORE_VNB3" = 0 ] || { echo "site $vnb3x0 $vnb3xz0 already has minecraft:cracked_nether_bricks; skipping"; continue; }
    PLACED=$(ctl command "place structure mns:very_small_nether_brick_3 $vnb3x0 64 $vnb3xz0" | jq -r '.chat | join("\n")')
    echo "place mns:very_small_nether_brick_3 at $vnb3x0 $vnb3xz0 reply: $PLACED"
    if echo "$PLACED" | grep -q 'Generated structure "mns:very_small_nether_brick_3"'; then
        ANCHOR=$(echo "$PLACED" | grep -oE 'at -?[0-9]+, -?[0-9]+, -?[0-9]+' | head -1 | sed 's/at //; s/,//g')
        read -r VNB3_AX VNB3_AY VNB3_AZ <<< "$ANCHOR"
        VNB3_ID="$vnb3x0 $vnb3xz0"
        VNB3_SITE_X=$vnb3x0 VNB3_SITE_Z=$vnb3xz0
        echo "mns:very_small_nether_brick_3 anchor: $ANCHOR"
        break
    fi
    echo "site $vnb3x0 $vnb3xz0 refused the placement; trying the next candidate"
    ctl wait 20 >/dev/null
done
[ -n "$VNB3_ID" ] || fail "mns:very_small_nether_brick_3 placed at no candidate site (every site refused, had minecraft:cracked_nether_bricks, or was not low)"
ctl wait 40 >/dev/null
VNB3_AFTER=$(scan_max3 "$VNB3_AX" "$VNB3_AY" "$VNB3_AZ" minecraft:cracked_nether_bricks)
echo "after mns:very_small_nether_brick_3 at anchor $VNB3_AX $VNB3_AY $VNB3_AZ: minecraft:cracked_nether_bricks=$VNB3_AFTER (threshold 2, exact template count 3)"
[ "$VNB3_AFTER" -ge 2 ] || fail "only $VNB3_AFTER minecraft:cracked_nether_bricks after placing mns:very_small_nether_brick_3 (need >= 2)"
VNB3_POS=$({
    find_positions minecraft:cracked_nether_bricks "$VNB3_AX" "$VNB3_AY" "$VNB3_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$VNB3_AX" $(( VNB3_AY + 16 )) "$VNB3_AZ" 48
    find_positions minecraft:cracked_nether_bricks "$VNB3_AX" $(( VNB3_AY + 32 )) "$VNB3_AZ" 48
} | sort -u | head -1)
if [ -z "$VNB3_POS" ]; then
    echo "mns:very_small_nether_brick_3: no signature position at anchor/+16/+32; falling back to the +/-64 grid"
    VNB3_POS=$({ find_grid minecraft:cracked_nether_bricks "$VNB3_AX" "$VNB3_AY" "$VNB3_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_nether_brick_3 first signature position: $VNB3_POS"
[ -n "$VNB3_POS" ] || fail "no minecraft:cracked_nether_bricks position found after placing mns:very_small_nether_brick_3 near anchor $VNB3_AX $VNB3_AY $VNB3_AZ"
read -r VNB3_PX VNB3_PY VNB3_PZ <<< "$VNB3_POS"
VNB3_READBACK=$(poll_block_eq "$VNB3_PX" "$VNB3_PY" "$VNB3_PZ" minecraft:cracked_nether_bricks)
echo "ctl block readback at mns:very_small_nether_brick_3 signature position $VNB3_PX $VNB3_PY $VNB3_PZ: $VNB3_READBACK (expected minecraft:cracked_nether_bricks)"
[ "$VNB3_READBACK" = "minecraft:cracked_nether_bricks" ] \
    || fail "the mns:very_small_nether_brick_3 signature position $VNB3_PX $VNB3_PY $VNB3_PZ reads $VNB3_READBACK by ctl block, not minecraft:cracked_nether_bricks"
VNB3_POS2=$({
    find_positions minecraft:nether_brick_wall "$VNB3_AX" "$VNB3_AY" "$VNB3_AZ" 48
    find_positions minecraft:nether_brick_wall "$VNB3_AX" $(( VNB3_AY + 16 )) "$VNB3_AZ" 48
    find_positions minecraft:nether_brick_wall "$VNB3_AX" $(( VNB3_AY + 32 )) "$VNB3_AZ" 48
} | sort -u | head -1)
if [ -z "$VNB3_POS2" ]; then
    echo "mns:very_small_nether_brick_3: no second-block position at anchor/+16/+32; falling back to the +/-64 grid"
    VNB3_POS2=$({ find_grid minecraft:nether_brick_wall "$VNB3_AX" "$VNB3_AY" "$VNB3_AZ"; } | sort -u | head -1)
fi
echo "mns:very_small_nether_brick_3 second-block position: $VNB3_POS2"
[ -n "$VNB3_POS2" ] || fail "no minecraft:nether_brick_wall position found after placing mns:very_small_nether_brick_3 near anchor $VNB3_AX $VNB3_AY $VNB3_AZ"
read -r VNB3_QX VNB3_QY VNB3_QZ <<< "$VNB3_POS2"
VNB3_READBACK2=$(poll_block_eq "$VNB3_QX" "$VNB3_QY" "$VNB3_QZ" minecraft:nether_brick_wall)
echo "ctl block second readback at mns:very_small_nether_brick_3 second-block position $VNB3_QX $VNB3_QY $VNB3_QZ: $VNB3_READBACK2 (expected minecraft:nether_brick_wall)"
[ "$VNB3_READBACK2" = "minecraft:nether_brick_wall" ] \
    || fail "the mns:very_small_nether_brick_3 second-block position $VNB3_QX $VNB3_QY $VNB3_QZ reads $VNB3_READBACK2 by ctl block, not minecraft:nether_brick_wall"


if [ ${SELFTEST} = structure ]; then
    say "selftest: leg BD assertion passed; the SELFTEST inversion now sits on leg BE"
fi

say "BE. carried loot tables rolled in game (mns:chests/uncommon, mns:chests/treasure)"
echo "expected loot unions (carried tables): mns:chests/uncommon (32 items): $UNCOMMON_UNION"
echo "expected loot unions (carried tables): mns:chests/treasure (21 items): $TREASURE_UNION"
echo "containers measured in the packaged .nbt: 1_21_5/houses/medium_house_1 [10,6,7] minecraft:chest mns:chests/uncommon; 1_21_0/grave_yard [13,0,7] minecraft:barrel mns:chests/treasure (plus two uncommon barrels)"
roll_named_container "BE1 medium_house chest" minecraft:chest mns:chests/uncommon "$UNCOMMON_UNION" "$HOUSE_AX" "$HOUSE_AY" "$HOUSE_AZ" 32
H_UNCOMMON_POS=$ROLLED_POS H_UNCOMMON_ITEMS=$ROLLED_ITEMS
roll_named_container "BE2 grave_yard barrel" minecraft:barrel mns:chests/treasure "$TREASURE_UNION" "$GRAVE_AX" "$GRAVE_AY" "$GRAVE_AZ" 32
G_TREASURE_POS=$ROLLED_POS G_TREASURE_ITEMS=$ROLLED_ITEMS

say "BE3. small_arena carried loot tables rolled in game (mid, rare, gold_treasure)"
echo "expected loot unions (carried tables): mns:chests/small_arena/mid (26 items): $MID_UNION"
echo "expected loot unions (carried tables): mns:chests/small_arena/rare (24 items): $RARE_UNION"
echo "expected loot unions (carried tables): mns:chests/small_arena/gold_treasure (20 items): $GOLD_UNION"
echo "containers measured in the packaged .nbt: 1_21_0/small_arena/middle (start) holds 10 chests mns:chests/small_arena/mid and 2 chests rare; 1_21_5/small_arena/front holds 8 chests mid, 2 chests rare and 6 barrels gold_treasure"
ROLL_MAX_TRIES=80
roll_named_container "BE3a small_arena mid chest" minecraft:chest mns:chests/small_arena/mid "$MID_UNION" "$ARENA_AX" "$ARENA_AY" "$ARENA_AZ" 48
A_MID_POS=$ROLLED_POS A_MID_ITEMS=$ROLLED_ITEMS
roll_named_container "BE3b small_arena rare chest" minecraft:chest mns:chests/small_arena/rare "$RARE_UNION" "$ARENA_AX" "$ARENA_AY" "$ARENA_AZ" 48 "$((ARENA_AX + 24)) $((ARENA_AY + 16)) $((ARENA_AZ + 24))" "$((ARENA_AX - 24)) $((ARENA_AY + 16)) $((ARENA_AZ - 24))"
A_RARE_POS=$ROLLED_POS A_RARE_ITEMS=$ROLLED_ITEMS
# The arena's child pieces attach up to the structure's max distance (116),
# so a 5x5 grid at 48-block spacing (coverage +-144) reaches every piece, not
# the former 3x3 (+-96): the barrels were outside it in run 50682314888.
A_CENTRES=""
for ox in -96 -48 0 48 96; do
    for oz in -96 -48 0 48 96; do
        A_CENTRES="$A_CENTRES $((ARENA_AX + ox)) $ARENA_AY $((ARENA_AZ + oz))"
    done
done
roll_named_container "BE3c small_arena gold_treasure barrel" minecraft:barrel mns:chests/small_arena/gold_treasure "$GOLD_UNION" "$ARENA_AX" "$ARENA_AY" "$ARENA_AZ" 48 $A_CENTRES
A_GOLD_POS=$ROLLED_POS A_GOLD_ITEMS=$ROLLED_ITEMS
ROLL_MAX_TRIES=40

if [ ${SELFTEST} = structure ]; then
    say "selftest: leg BE3 assertion passed; the SELFTEST inversion now sits on leg BE4"
fi

say "BE4. mega_fortress carried loot tables rolled in game (8 tables named by its templates)"
echo "expected loot unions (carried tables): mns:chests/mega_fortress/brewing_scraps (16 items): $MF_BREWING_UNION"
echo "expected loot unions (carried tables): mns:chests/mega_fortress/intact_library (13 items): $MF_LIBRARY_UNION"
echo "expected loot unions (carried tables): mns:chests/mega_fortress/intact_treasure (20 items): $MF_TREASURE_UNION"
echo "expected loot unions (carried tables): mns:chests/mega_fortress/intact_uncommon (17 items): $MF_UNCOMMON_UNION"
echo "expected loot unions (carried tables): mns:chests/mega_fortress/intact_gold_treasure (20 items): $MF_GOLD_UNION"
echo "expected loot unions (carried tables): mns:chests/mega_fortress/tnt_room (14 items): $MF_TNT_UNION"
echo "expected loot unions (carried tables): mns:chests/mega_fortress/intact (13 items): $MF_INTACT_UNION"
echo "expected loot unions (carried tables): mns:chests/mega_fortress/intact_base (10 items): $MF_BASE_UNION"
echo "containers measured in the packaged .nbt: 1_21_9/mega_fortress/start/mega_crossing_center_1 (the 26.3 start) holds chests naming intact_treasure x1, tnt_room x2, intact_uncommon x4, intact_gold_treasure x4, brewing_scraps x4 and intact_library x5; other pieces name intact (137 containers) and intact_base (97); ravaged, ravaged_treasure and ruined are named by no template anywhere in the package"
# The start piece sits within radius 64 of the anchor, but a child piece can
# attach up to max_distance_from_center 128 away (the structure json), and
# ctl find-block returns only the nearest 16 per call: search a 3x3 grid of
# centres at +/-64 so every table's containers are reachable.
MF_CENTRES=""
for ox in -64 0 64; do
    for oz in -64 0 64; do
        MF_CENTRES="$MF_CENTRES $((MEGA_AX + ox)) $((MEGA_AY)) $((MEGA_AZ + oz))"
    done
done
ROLL_MAX_TRIES=80
roll_named_container "BE4a mega_fortress brewing_scraps chest" minecraft:chest mns:chests/mega_fortress/brewing_scraps "$MF_BREWING_UNION" "$MEGA_AX" "$MEGA_AY" "$MEGA_AZ" 64 $MF_CENTRES
MF_BREWING_POS=$ROLLED_POS MF_BREWING_ITEMS=$ROLLED_ITEMS
roll_named_container "BE4b mega_fortress intact_library chest" minecraft:chest mns:chests/mega_fortress/intact_library "$MF_LIBRARY_UNION" "$MEGA_AX" "$MEGA_AY" "$MEGA_AZ" 64 $MF_CENTRES
MF_LIBRARY_POS=$ROLLED_POS MF_LIBRARY_ITEMS=$ROLLED_ITEMS
roll_named_container "BE4c mega_fortress intact_treasure chest" minecraft:chest mns:chests/mega_fortress/intact_treasure "$MF_TREASURE_UNION" "$MEGA_AX" "$MEGA_AY" "$MEGA_AZ" 64 $MF_CENTRES
MF_TREASURE_POS=$ROLLED_POS MF_TREASURE_ITEMS=$ROLLED_ITEMS
roll_named_container "BE4d mega_fortress intact_uncommon chest" minecraft:chest mns:chests/mega_fortress/intact_uncommon "$MF_UNCOMMON_UNION" "$MEGA_AX" "$MEGA_AY" "$MEGA_AZ" 64 $MF_CENTRES
MF_UNCOMMON_POS=$ROLLED_POS MF_UNCOMMON_ITEMS=$ROLLED_ITEMS
roll_named_container "BE4e mega_fortress intact_gold_treasure chest" minecraft:chest mns:chests/mega_fortress/intact_gold_treasure "$MF_GOLD_UNION" "$MEGA_AX" "$MEGA_AY" "$MEGA_AZ" 64 $MF_CENTRES
MF_GOLD_POS=$ROLLED_POS MF_GOLD_ITEMS=$ROLLED_ITEMS
roll_named_container "BE4f mega_fortress tnt_room chest" minecraft:chest mns:chests/mega_fortress/tnt_room "$MF_TNT_UNION" "$MEGA_AX" "$MEGA_AY" "$MEGA_AZ" 64 $MF_CENTRES
MF_TNT_POS=$ROLLED_POS MF_TNT_ITEMS=$ROLLED_ITEMS
roll_named_container "BE4g mega_fortress intact chest" minecraft:chest mns:chests/mega_fortress/intact "$MF_INTACT_UNION" "$MEGA_AX" "$MEGA_AY" "$MEGA_AZ" 64 $MF_CENTRES
MF_INTACT_POS=$ROLLED_POS MF_INTACT_ITEMS=$ROLLED_ITEMS
roll_named_container "BE4h mega_fortress intact_base chest" minecraft:chest mns:chests/mega_fortress/intact_base "$MF_BASE_UNION" "$MEGA_AX" "$MEGA_AY" "$MEGA_AZ" 64 $MF_CENTRES
MF_BASE_POS=$ROLLED_POS MF_BASE_ITEMS=$ROLLED_ITEMS
ROLL_MAX_TRIES=40

if [ ${SELFTEST} = structure ]; then
    say "selftest: leg BE4 assertion passed; the SELFTEST inversion now sits on leg BE5"
fi

say "BE5. arena carried loot tables rolled in game (dragon_arena epic/mid, large_arena common/treasure)"
echo "expected loot unions (carried tables): mns:chests/dragon_arena/epic (31 items): $DA_EPIC_UNION"
echo "expected loot unions (carried tables): mns:chests/dragon_arena/mid (21 items): $DA_MID_UNION"
echo "expected loot unions (carried tables): mns:chests/large_arena/common (26 items): $LA_COMMON_UNION"
echo "expected loot unions (carried tables): mns:chests/large_arena/treasure (20 items): $LA_TREASURE_UNION"
echo "containers measured in the packaged .nbt: dragon_arena holds 8 chests naming mns:chests/dragon_arena/epic and 5 naming .../mid (head 1, c1 1, l1 2, r2 1); large_arena holds 31 containers naming mns:chests/large_arena/common and 52 naming .../treasure (chests AND trapped_chests)"
# The arena pieces attach by jigsaw away from the start anchor (up to the
# structure's max distance, 116 after patch 6) and ctl find-block returns only
# the nearest 16 per call: search a 3x3 grid of centres at +/-64.
DA_CENTRES=""
LA_CENTRES=""
for ox in -64 0 64; do
    for oz in -64 0 64; do
        DA_CENTRES="$DA_CENTRES $((DRAGON_AX + ox)) $DRAGON_AY $((DRAGON_AZ + oz))"
        LA_CENTRES="$LA_CENTRES $((LARGE_AX + ox)) $LARGE_AY $((LARGE_AZ + oz))"
    done
done
ROLL_MAX_TRIES=80
ROLL_CLEAR_ABOVE=1
roll_named_container "BE5a dragon_arena epic chest" minecraft:chest mns:chests/dragon_arena/epic "$DA_EPIC_UNION" "$DRAGON_AX" "$DRAGON_AY" "$DRAGON_AZ" 64 $DA_CENTRES
DA_EPIC_POS=$ROLLED_POS DA_EPIC_ITEMS=$ROLLED_ITEMS
roll_named_container "BE5b dragon_arena mid chest" minecraft:chest mns:chests/dragon_arena/mid "$DA_MID_UNION" "$DRAGON_AX" "$DRAGON_AY" "$DRAGON_AZ" 64 $DA_CENTRES
DA_MID_POS=$ROLLED_POS DA_MID_ITEMS=$ROLLED_ITEMS
roll_named_container "BE5c large_arena common chest" minecraft:chest mns:chests/large_arena/common "$LA_COMMON_UNION" "$LARGE_AX" "$LARGE_AY" "$LARGE_AZ" 64 $LA_CENTRES
LA_COMMON_POS=$ROLLED_POS LA_COMMON_ITEMS=$ROLLED_ITEMS
roll_named_container "BE5d large_arena treasure container" "minecraft:chest minecraft:trapped_chest" mns:chests/large_arena/treasure "$LA_TREASURE_UNION" "$LARGE_AX" "$LARGE_AY" "$LARGE_AZ" 64 $LA_CENTRES
LA_TREASURE_POS=$ROLLED_POS LA_TREASURE_ITEMS=$ROLLED_ITEMS
ROLL_CLEAR_ABOVE=0
ROLL_MAX_TRIES=40

if [ ${SELFTEST} = structure ]; then
    say "selftest: leg BE5 assertion passed; the SELFTEST inversion now sits on leg BE6"
fi

say "BE6. vault reward tables rolled in game (dragon_arena main/main_ominous, large_arena main/main_ominous)"
echo "expected union (carried table): mns:vaults/dragon_arena/main (10 items): $VAULT_DA_MAIN_UNION"
echo "expected union (carried table): mns:vaults/dragon_arena/main_ominous (11 items): $VAULT_DA_OMINOUS_UNION"
echo "expected union (carried table): mns:vaults/large_arena/main (13 items): $VAULT_LA_MAIN_UNION"
echo "expected union (carried table): mns:vaults/large_arena/main_ominous (14 items): $VAULT_LA_OMINOUS_UNION"
echo "vault BEs measured in the packaged .nbt: dragon_arena 4 main + 2 main_ominous; large_arena 10 main (all versions); placed at the gate: dragon_arena main x2/main_ominous x1, large_arena main x4/main_ominous x0"
echo "a vault is not a container at the pin (BlockEntity::Vault slots_mut is &mut []), so the roll is read from server_data.items_to_eject and the ejected item entities, not ctl container"
roll_vault "BE6a dragon_arena main vault" mns:vaults/dragon_arena/main "$VAULT_DA_MAIN_UNION" minecraft:trial_key "$VAULTS"
VAULT_DA_POS=$ROLLED_POS VAULT_DA_ITEMS=$ROLLED_ITEMS
roll_vault "BE6b dragon_arena main_ominous vault" mns:vaults/dragon_arena/main_ominous "$VAULT_DA_OMINOUS_UNION" minecraft:ominous_trial_key "$VAULTS"
VAULT_DAO_POS=$ROLLED_POS VAULT_DAO_ITEMS=$ROLLED_ITEMS
roll_vault "BE6c large_arena main vault" mns:vaults/large_arena/main "$VAULT_LA_MAIN_UNION" minecraft:trial_key "$LARGE_VAULTS"
VAULT_LA_POS=$ROLLED_POS VAULT_LA_ITEMS=$ROLLED_ITEMS
echo "mns:vaults/large_arena/main_ominous: $LARGE_VAULT_OMINOUS_MATCHES placed vault(s) in the placed pieces, recorded unrollable in this world"

# V. Vision evidence (owner ruling 2026-12-19): one offscreen frame of the
# placed dragon arena, captured inside this same default e2e leg. The
# scenario runs headless above; this short offscreen relaunch of the same
# saved world and bytes is the capture, not a separate rebuild or lease.
if [ ${SELFTEST} != structure ]; then
    say "V. vision evidence: one offscreen frame of the placed dragon arena"
    ctl quit >/dev/null 2>&1 || true
    for _try in $(seq 1 180); do
        pgrep -f -- "^$GAME( |$)" >/dev/null 2>&1 || break
        sleep 1
    done
    rm -f "$SOCK"
    ctl launch --game "$GAME" --offscreen --render-distance 8 --width 640 --height 360 --resources "$RES" --no-pause >/dev/null
    [ -S "$SOCK" ] || fail "the vision relaunch did not start: no socket at $SOCK"
    ctl open MnsStructures 20261105 creative >/dev/null
    ctl wait-ready 400 >/dev/null
    read -r SHOT_X SHOT_Y SHOT_Z <<< "$DA_TRIAL_POS"
    hold_tp "$SHOT_X" $((SHOT_Y + 2)) "$SHOT_Z" >/dev/null 2>&1 || true
    ctl wait 40 >/dev/null
    SHOT_DIR=${SHOT_DIR:-$PWD/e2e-shots}
    mkdir -p "$SHOT_DIR"
    if ctl screenshot "$SHOT_DIR/mns-$LEG-BE7.png" >/dev/null 2>&1; then
        echo "screenshot written: $SHOT_DIR/mns-$LEG-BE7.png"
    else
        fail "the offscreen screenshot failed at $SHOT_DIR/mns-$LEG-BE7.png (no frame to read back)"
    fi
    ctl quit >/dev/null 2>&1 || true
    for _try in $(seq 1 180); do
        pgrep -f -- "^$GAME( |$)" >/dev/null 2>&1 || break
        sleep 1
    done
fi

if [ "$GAME" = "$CONTROL_GAME" ]; then
    fail "the control game placed the structures (this leg must fail)"
fi

say "E. the same Nightly without the package"
ctl quit >/dev/null 2>&1 || true
# The old game frees the socket on its own schedule (measured twice on
# slice 14: the second launch's hello answered, then `ctl open` failed
# UNREACHABLE/exit 3 while the first game was still exiting over the
# now ~30k forceloaded chunks; the standalone control leg opens fine).
# Wait for the process executing the modded game binary to exit before
# relaunching onto the same socket path (measurements precedent,
# 2026-12-09). Anchored match: a plain substring also hits this leg's
# own argv, which carries --game $GAME at launch time.
for _try in $(seq 1 180); do
    pgrep -f -- "^$GAME( |$)" >/dev/null 2>&1 || break
    sleep 1
done
if pgrep -f -- "^$GAME( |$)" >/dev/null 2>&1; then
    echo "phase E: modded game still running after 180s wait; continuing with socket removal"
else
    echo "phase E: modded game process exited before the control relaunch"
fi
sleep 1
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
WITHOUT_GIANT=$(ctl command "place structure mns:giant_skull $GIANT_SITE_X 64 $GIANT_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place giant_skull without the package: $WITHOUT_GIANT"
echo "$WITHOUT_GIANT" | grep -q 'There is no structure with type "mns:giant_skull"' \
    || fail "the control game placed giant_skull: $WITHOUT_GIANT"
WITHOUT_GIANT_COUNT=$(scan_max3 "$GIANT_SITE_X" 64 "$GIANT_SITE_Z" minecraft:nether_wart_block)
echo "without the package at the giant_skull site: minecraft:nether_wart_block=$WITHOUT_GIANT_COUNT"
[ "$WITHOUT_GIANT_COUNT" = 0 ] || fail "the control game placed $WITHOUT_GIANT_COUNT nether_wart_block"
WITHOUT_FARM=$(ctl command "place structure mns:nether_wart_farm $FARM_SITE_X 64 $FARM_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place nether_wart_farm without the package: $WITHOUT_FARM"
echo "$WITHOUT_FARM" | grep -q 'There is no structure with type "mns:nether_wart_farm"' \
    || fail "the control game placed nether_wart_farm: $WITHOUT_FARM"
WITHOUT_FARM_COUNT=$(scan_max3 "$FARM_SITE_X" 64 "$FARM_SITE_Z" minecraft:nether_wart)
echo "without the package at the nether_wart_farm site: minecraft:nether_wart=$WITHOUT_FARM_COUNT"
[ "$WITHOUT_FARM_COUNT" = 0 ] || fail "the control game placed $WITHOUT_FARM_COUNT nether_wart"
WITHOUT_TRAIN=$(ctl command "place structure mns:train $TRAIN_SITE_X 64 $TRAIN_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place train without the package: $WITHOUT_TRAIN"
echo "$WITHOUT_TRAIN" | grep -q 'There is no structure with type "mns:train"' \
    || fail "the control game placed train: $WITHOUT_TRAIN"
WITHOUT_TRAIN_COUNT=$(scan_max3 "$TRAIN_SITE_X" 64 "$TRAIN_SITE_Z" minecraft:gilded_blackstone)
echo "without the package at the train site: minecraft:gilded_blackstone=$WITHOUT_TRAIN_COUNT"
[ "$WITHOUT_TRAIN_COUNT" = 0 ] || fail "the control game placed $WITHOUT_TRAIN_COUNT gilded_blackstone"
WITHOUT_GRAVE=$(ctl command "place structure mns:grave_yard $GRAVE_SITE_X 64 $GRAVE_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place grave_yard without the package: $WITHOUT_GRAVE"
echo "$WITHOUT_GRAVE" | grep -q 'There is no structure with type "mns:grave_yard"' \
    || fail "the control game placed grave_yard: $WITHOUT_GRAVE"
WITHOUT_GRAVE_COUNT=$(scan_max3 "$GRAVE_SITE_X" 64 "$GRAVE_SITE_Z" minecraft:soul_soil)
echo "without the package at the grave_yard site: minecraft:soul_soil=$WITHOUT_GRAVE_COUNT"
[ "$WITHOUT_GRAVE_COUNT" = 0 ] || fail "the control game placed $WITHOUT_GRAVE_COUNT soul_soil"
WITHOUT_FUNGUS=$(ctl command "place structure mns:medium_crimson_fungus $FUNGUS_SITE_X 64 $FUNGUS_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place medium_crimson_fungus without the package: $WITHOUT_FUNGUS"
echo "$WITHOUT_FUNGUS" | grep -q 'There is no structure with type "mns:medium_crimson_fungus"' \
    || fail "the control game placed medium_crimson_fungus: $WITHOUT_FUNGUS"
WITHOUT_FUNGUS_COUNT=$(scan_max3 "$FUNGUS_SITE_X" 64 "$FUNGUS_SITE_Z" minecraft:nether_wart_block)
echo "without the package at the medium_crimson_fungus site: minecraft:nether_wart_block=$WITHOUT_FUNGUS_COUNT"
[ "$WITHOUT_FUNGUS_COUNT" = 0 ] || fail "the control game placed $WITHOUT_FUNGUS_COUNT nether_wart_block"
WITHOUT_SANDY=$(ctl command "place structure mns:sandy_skull $SANDY_SITE_X 64 $SANDY_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place sandy_skull without the package: $WITHOUT_SANDY"
echo "$WITHOUT_SANDY" | grep -q 'There is no structure with type "mns:sandy_skull"' \
    || fail "the control game placed sandy_skull: $WITHOUT_SANDY"
WITHOUT_SANDY_COUNT=$(scan_max3 "$SANDY_SITE_X" 64 "$SANDY_SITE_Z" minecraft:sandstone)
echo "without the package at the sandy_skull site: minecraft:sandstone=$WITHOUT_SANDY_COUNT"
[ "$WITHOUT_SANDY_COUNT" = 0 ] || fail "the control game placed $WITHOUT_SANDY_COUNT sandstone"
WITHOUT_FUNGUS2=$(ctl command "place structure mns:medium_crimson_fungus_2 $FUNGUS2_SITE_X 64 $FUNGUS2_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place medium_crimson_fungus_2 without the package: $WITHOUT_FUNGUS2"
echo "$WITHOUT_FUNGUS2" | grep -q 'There is no structure with type "mns:medium_crimson_fungus_2"' \
    || fail "the control game placed medium_crimson_fungus_2: $WITHOUT_FUNGUS2"
WITHOUT_FUNGUS2_COUNT=$(scan_max3 "$FUNGUS2_SITE_X" 64 "$FUNGUS2_SITE_Z" minecraft:nether_wart_block)
echo "without the package at the medium_crimson_fungus_2 site: minecraft:nether_wart_block=$WITHOUT_FUNGUS2_COUNT"
[ "$WITHOUT_FUNGUS2_COUNT" = 0 ] || fail "the control game placed $WITHOUT_FUNGUS2_COUNT nether_wart_block"
WITHOUT_WARPEDF=$(ctl command "place structure mns:medium_warped_fungus $WARPEDF_SITE_X 64 $WARPEDF_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place medium_warped_fungus without the package: $WITHOUT_WARPEDF"
echo "$WITHOUT_WARPEDF" | grep -q 'There is no structure with type "mns:medium_warped_fungus"' \
    || fail "the control game placed medium_warped_fungus: $WITHOUT_WARPEDF"
WITHOUT_WARPEDF_COUNT=$(scan_max3 "$WARPEDF_SITE_X" 64 "$WARPEDF_SITE_Z" minecraft:warped_wart_block)
echo "without the package at the medium_warped_fungus site: minecraft:warped_wart_block=$WITHOUT_WARPEDF_COUNT"
[ "$WITHOUT_WARPEDF_COUNT" = 0 ] || fail "the control game placed $WITHOUT_WARPEDF_COUNT warped_wart_block"
WITHOUT_FORGE=$(ctl command "place structure mns:crimson_forge $FORGE_SITE_X 64 $FORGE_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place crimson_forge without the package: $WITHOUT_FORGE"
echo "$WITHOUT_FORGE" | grep -q 'There is no structure with type "mns:crimson_forge"' \
    || fail "the control game placed crimson_forge: $WITHOUT_FORGE"
WITHOUT_FORGE_COUNT=$(scan_max3 "$FORGE_SITE_X" 64 "$FORGE_SITE_Z" minecraft:polished_granite)
echo "without the package at the crimson_forge site: minecraft:polished_granite=$WITHOUT_FORGE_COUNT"
[ "$WITHOUT_FORGE_COUNT" = 0 ] || fail "the control game placed $WITHOUT_FORGE_COUNT polished_granite"
WITHOUT_WFUNG2=$(ctl command "place structure mns:medium_warped_fungus_2 $WFUNG2_SITE_X 64 $WFUNG2_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place medium_warped_fungus_2 without the package: $WITHOUT_WFUNG2"
echo "$WITHOUT_WFUNG2" | grep -q 'There is no structure with type "mns:medium_warped_fungus_2"' \
    || fail "the control game placed medium_warped_fungus_2: $WITHOUT_WFUNG2"
WITHOUT_WFUNG2_COUNT=$(scan_max3 "$WFUNG2_SITE_X" 64 "$WFUNG2_SITE_Z" minecraft:warped_wart_block)
echo "without the package at the medium_warped_fungus_2 site: minecraft:warped_wart_block=$WITHOUT_WFUNG2_COUNT"
[ "$WITHOUT_WFUNG2_COUNT" = 0 ] || fail "the control game placed $WITHOUT_WFUNG2_COUNT warped_wart_block"
WITHOUT_WPOOL=$(ctl command "place structure mns:warped_pool $WPOOL_SITE_X 64 $WPOOL_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place warped_pool without the package: $WITHOUT_WPOOL"
echo "$WITHOUT_WPOOL" | grep -q 'There is no structure with type "mns:warped_pool"' \
    || fail "the control game placed warped_pool: $WITHOUT_WPOOL"
WITHOUT_WPOOL_COUNT=$(scan_max3 "$WPOOL_SITE_X" 64 "$WPOOL_SITE_Z" minecraft:warped_wart_block)
echo "without the package at the warped_pool site: minecraft:warped_wart_block=$WITHOUT_WPOOL_COUNT"
[ "$WITHOUT_WPOOL_COUNT" = 0 ] || fail "the control game placed $WITHOUT_WPOOL_COUNT warped_wart_block"
WITHOUT_WPOOL_NYLIUM=$(scan_max3 "$WPOOL_SITE_X" 64 "$WPOOL_SITE_Z" minecraft:warped_nylium)
echo "without the package at the warped_pool site: minecraft:warped_nylium=$WITHOUT_WPOOL_NYLIUM"
[ "$WITHOUT_WPOOL_NYLIUM" = 0 ] || fail "the control game placed $WITHOUT_WPOOL_NYLIUM warped_nylium"
WITHOUT_SOULF=$(ctl command "place structure mns:soul_fire $SOULF_SITE_X 64 $SOULF_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place soul_fire without the package: $WITHOUT_SOULF"
echo "$WITHOUT_SOULF" | grep -q 'There is no structure with type "mns:soul_fire"' \
    || fail "the control game placed soul_fire: $WITHOUT_SOULF"
WITHOUT_SOULF_COUNT=$(scan_max3 "$SOULF_SITE_X" 64 "$SOULF_SITE_Z" minecraft:deepslate_brick_slab)
echo "without the package at the soul_fire site: minecraft:deepslate_brick_slab=$WITHOUT_SOULF_COUNT"
[ "$WITHOUT_SOULF_COUNT" = 0 ] || fail "the control game placed $WITHOUT_SOULF_COUNT deepslate_brick_slab"
WITHOUT_WWELL=$(ctl command "place structure mns:medium_warped_well $WWELL_SITE_X 64 $WWELL_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place medium_warped_well without the package: $WITHOUT_WWELL"
echo "$WITHOUT_WWELL" | grep -q 'There is no structure with type "mns:medium_warped_well"' \
    || fail "the control game placed medium_warped_well: $WITHOUT_WWELL"
WITHOUT_WWELL_COUNT=$(scan_max3 "$WWELL_SITE_X" 64 "$WWELL_SITE_Z" minecraft:warped_slab)
echo "without the package at the medium_warped_well site: minecraft:warped_slab=$WITHOUT_WWELL_COUNT"
[ "$WITHOUT_WWELL_COUNT" = 0 ] || fail "the control game placed $WITHOUT_WWELL_COUNT warped_slab"
WITHOUT_CWELL=$(ctl command "place structure mns:medium_crimson_well $CWELL_SITE_X 64 $CWELL_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place medium_crimson_well without the package: $WITHOUT_CWELL"
echo "$WITHOUT_CWELL" | grep -q 'There is no structure with type "mns:medium_crimson_well"' \
    || fail "the control game placed medium_crimson_well: $WITHOUT_CWELL"
WITHOUT_CWELL_COUNT=$(scan_max3 "$CWELL_SITE_X" 64 "$CWELL_SITE_Z" minecraft:crimson_slab)
echo "without the package at the medium_crimson_well site: minecraft:crimson_slab=$WITHOUT_CWELL_COUNT"
[ "$WITHOUT_CWELL_COUNT" = 0 ] || fail "the control game placed $WITHOUT_CWELL_COUNT crimson_slab"
WITHOUT_SMOKE=$(ctl command "place structure mns:smoking_shrine $SMOKE_SITE_X 64 $SMOKE_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place smoking_shrine without the package: $WITHOUT_SMOKE"
echo "$WITHOUT_SMOKE" | grep -q 'There is no structure with type "mns:smoking_shrine"' \
    || fail "the control game placed smoking_shrine: $WITHOUT_SMOKE"
WITHOUT_SMOKE_COUNT=$(scan_max3 "$SMOKE_SITE_X" 64 "$SMOKE_SITE_Z" minecraft:polished_blackstone_brick_slab)
echo "without the package at the smoking_shrine site: minecraft:polished_blackstone_brick_slab=$WITHOUT_SMOKE_COUNT"
[ "$WITHOUT_SMOKE_COUNT" = 0 ] || fail "the control game placed $WITHOUT_SMOKE_COUNT polished_blackstone_brick_slab"
WITHOUT_LAVAWELL=$(ctl command "place structure mns:crimson_lava_well $LAVAWELL_SITE_X 64 $LAVAWELL_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place crimson_lava_well without the package: $WITHOUT_LAVAWELL"
echo "$WITHOUT_LAVAWELL" | grep -q 'There is no structure with type "mns:crimson_lava_well"' \
    || fail "the control game placed crimson_lava_well: $WITHOUT_LAVAWELL"
WITHOUT_LAVAWELL_COUNT=$(scan_max3 "$LAVAWELL_SITE_X" 64 "$LAVAWELL_SITE_Z" minecraft:polished_granite_slab)
echo "without the package at the crimson_lava_well site: minecraft:polished_granite_slab=$WITHOUT_LAVAWELL_COUNT"
[ "$WITHOUT_LAVAWELL_COUNT" = 0 ] || fail "the control game placed $WITHOUT_LAVAWELL_COUNT polished_granite_slab"
WITHOUT_WDOME=$(ctl command "place structure mns:warped_dome $WDOME_SITE_X 64 $WDOME_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place warped_dome without the package: $WITHOUT_WDOME"
echo "$WITHOUT_WDOME" | grep -q 'There is no structure with type "mns:warped_dome"' \
    || fail "the control game placed warped_dome: $WITHOUT_WDOME"
WITHOUT_WDOME_COUNT=$(scan_max3 "$WDOME_SITE_X" 64 "$WDOME_SITE_Z" minecraft:warped_slab)
echo "without the package at the warped_dome site: minecraft:warped_slab=$WITHOUT_WDOME_COUNT"
[ "$WITHOUT_WDOME_COUNT" = 0 ] || fail "the control game placed $WITHOUT_WDOME_COUNT warped_slab"
WITHOUT_LBWALL=$(ctl command "place structure mns:large_blackstone_walls $LBWALL_SITE_X 64 $LBWALL_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place large_blackstone_walls without the package: $WITHOUT_LBWALL"
echo "$WITHOUT_LBWALL" | grep -q 'There is no structure with type "mns:large_blackstone_walls"' \
    || fail "the control game placed large_blackstone_walls: $WITHOUT_LBWALL"
WITHOUT_LBWALL_COUNT=$(scan_max3 "$LBWALL_SITE_X" 64 "$LBWALL_SITE_Z" minecraft:cracked_polished_blackstone_bricks)
echo "without the package at the large_blackstone_walls site: minecraft:cracked_polished_blackstone_bricks=$WITHOUT_LBWALL_COUNT"
[ "$WITHOUT_LBWALL_COUNT" = 0 ] || fail "the control game placed $WITHOUT_LBWALL_COUNT cracked_polished_blackstone_bricks"
WITHOUT_CIRCLE=$(ctl command "place structure mns:circle_nether_brick $CIRCLE_SITE_X 64 $CIRCLE_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place circle_nether_brick without the package: $WITHOUT_CIRCLE"
echo "$WITHOUT_CIRCLE" | grep -q 'There is no structure with type "mns:circle_nether_brick"' \
    || fail "the control game placed circle_nether_brick: $WITHOUT_CIRCLE"
WITHOUT_CIRCLE_COUNT=$(scan_max3 "$CIRCLE_SITE_X" 64 "$CIRCLE_SITE_Z" minecraft:cracked_nether_bricks)
echo "without the package at the circle_nether_brick site: minecraft:cracked_nether_bricks=$WITHOUT_CIRCLE_COUNT"
[ "$WITHOUT_CIRCLE_COUNT" = 0 ] || fail "the control game placed $WITHOUT_CIRCLE_COUNT cracked_nether_bricks"
WITHOUT_LARGEBRICK=$(ctl command "place structure mns:large_nether_brick $LARGEBRICK_SITE_X 64 $LARGEBRICK_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place large_nether_brick without the package: $WITHOUT_LARGEBRICK"
echo "$WITHOUT_LARGEBRICK" | grep -q 'There is no structure with type "mns:large_nether_brick"' \
    || fail "the control game placed large_nether_brick: $WITHOUT_LARGEBRICK"
WITHOUT_LARGEBRICK_COUNT=$(scan_max3 "$LARGEBRICK_SITE_X" 64 "$LARGEBRICK_SITE_Z" minecraft:cracked_nether_bricks)
echo "without the package at the large_nether_brick site: minecraft:cracked_nether_bricks=$WITHOUT_LARGEBRICK_COUNT"
[ "$WITHOUT_LARGEBRICK_COUNT" = 0 ] || fail "the control game placed $WITHOUT_LARGEBRICK_COUNT cracked_nether_bricks"
WITHOUT_LAVAPOOL=$(ctl command "place structure mns:lava_pool $LAVAPOOL_SITE_X 64 $LAVAPOOL_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place lava_pool without the package: $WITHOUT_LAVAPOOL"
echo "$WITHOUT_LAVAPOOL" | grep -q 'There is no structure with type "mns:lava_pool"' \
    || fail "the control game placed lava_pool: $WITHOUT_LAVAPOOL"
WITHOUT_LAVAPOOL_COUNT=$(scan_max3 "$LAVAPOOL_SITE_X" 64 "$LAVAPOOL_SITE_Z" minecraft:nether_bricks)
echo "without the package at the lava_pool site: minecraft:nether_bricks=$WITHOUT_LAVAPOOL_COUNT"
[ "$WITHOUT_LAVAPOOL_COUNT" = 0 ] || fail "the control game placed $WITHOUT_LAVAPOOL_COUNT nether_bricks"
WITHOUT_CBSTONE=$(ctl command "place structure mns:circle_blackstone $CBSTONE_SITE_X 64 $CBSTONE_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place circle_blackstone without the package: $WITHOUT_CBSTONE"
echo "$WITHOUT_CBSTONE" | grep -q 'There is no structure with type "mns:circle_blackstone"' \
    || fail "the control game placed circle_blackstone: $WITHOUT_CBSTONE"
WITHOUT_CBSTONE_COUNT=$(scan_max3 "$CBSTONE_SITE_X" 64 "$CBSTONE_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the circle_blackstone site: minecraft:polished_blackstone_bricks=$WITHOUT_CBSTONE_COUNT"
[ "$WITHOUT_CBSTONE_COUNT" = 0 ] || fail "the control game placed $WITHOUT_CBSTONE_COUNT polished_blackstone_bricks"
WITHOUT_SMALLBRICK=$(ctl command "place structure mns:small_nether_brick $SMALLBRICK_SITE_X 64 $SMALLBRICK_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place small_nether_brick without the package: $WITHOUT_SMALLBRICK"
echo "$WITHOUT_SMALLBRICK" | grep -q 'There is no structure with type "mns:small_nether_brick"' \
    || fail "the control game placed small_nether_brick: $WITHOUT_SMALLBRICK"
WITHOUT_SMALLBRICK_COUNT=$(scan_max3 "$SMALLBRICK_SITE_X" 64 "$SMALLBRICK_SITE_Z" minecraft:cracked_nether_bricks)
echo "without the package at the small_nether_brick site: minecraft:cracked_nether_bricks=$WITHOUT_SMALLBRICK_COUNT"
[ "$WITHOUT_SMALLBRICK_COUNT" = 0 ] || fail "the control game placed $WITHOUT_SMALLBRICK_COUNT cracked_nether_bricks"
WITHOUT_RUINEDPORTAL=$(ctl command "place structure mns:ruined_portal $RUINEDPORTAL_SITE_X 64 $RUINEDPORTAL_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place ruined_portal without the package: $WITHOUT_RUINEDPORTAL"
echo "$WITHOUT_RUINEDPORTAL" | grep -q 'There is no structure with type "mns:ruined_portal"' \
    || fail "the control game placed ruined_portal: $WITHOUT_RUINEDPORTAL"
WITHOUT_RUINEDPORTAL_COUNT=$(scan_max3 "$RUINEDPORTAL_SITE_X" 64 "$RUINEDPORTAL_SITE_Z" minecraft:deepslate_tile_slab)
echo "without the package at the ruined_portal site: minecraft:deepslate_tile_slab=$WITHOUT_RUINEDPORTAL_COUNT"
[ "$WITHOUT_RUINEDPORTAL_COUNT" = 0 ] || fail "the control game placed $WITHOUT_RUINEDPORTAL_COUNT deepslate_tile_slab"

WITHOUT_BRIDGE=$(ctl command "place structure mns:bridge_1 $BRIDGE_SITE_X 64 $BRIDGE_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place bridge_1 without the package: $WITHOUT_BRIDGE"
echo "$WITHOUT_BRIDGE" | grep -q 'There is no structure with type "mns:bridge_1"' \
    || fail "the control game placed bridge_1: $WITHOUT_BRIDGE"
WITHOUT_BRIDGE_COUNT=$(scan_max3 "$BRIDGE_SITE_X" 64 "$BRIDGE_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the bridge_1 site: minecraft:polished_blackstone_bricks=$WITHOUT_BRIDGE_COUNT"
[ "$WITHOUT_BRIDGE_COUNT" = 0 ] || fail "the control game placed $WITHOUT_BRIDGE_COUNT polished_blackstone_bricks"
WITHOUT_LEAFY=$(ctl command "place structure mns:leafy_rubble $LEAFY_SITE_X 64 $LEAFY_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place leafy_rubble without the package: $WITHOUT_LEAFY"
echo "$WITHOUT_LEAFY" | grep -q 'There is no structure with type "mns:leafy_rubble"' \
    || fail "the control game placed leafy_rubble: $WITHOUT_LEAFY"
WITHOUT_LEAFY_COUNT=$(scan_max3 "$LEAFY_SITE_X" 64 "$LEAFY_SITE_Z" minecraft:deepslate_tiles)
echo "without the package at the leafy_rubble site: minecraft:deepslate_tiles=$WITHOUT_LEAFY_COUNT"
[ "$WITHOUT_LEAFY_COUNT" = 0 ] || fail "the control game placed $WITHOUT_LEAFY_COUNT deepslate_tiles"
WITHOUT_MEDIUMBS=$(ctl command "place structure mns:medium_blackstone $MEDIUMBS_SITE_X 64 $MEDIUMBS_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place medium_blackstone without the package: $WITHOUT_MEDIUMBS"
echo "$WITHOUT_MEDIUMBS" | grep -q 'There is no structure with type "mns:medium_blackstone"' \
    || fail "the control game placed medium_blackstone: $WITHOUT_MEDIUMBS"
WITHOUT_MEDIUMBS_COUNT=$(scan_max3 "$MEDIUMBS_SITE_X" 64 "$MEDIUMBS_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the medium_blackstone site: minecraft:polished_blackstone_bricks=$WITHOUT_MEDIUMBS_COUNT"
[ "$WITHOUT_MEDIUMBS_COUNT" = 0 ] || fail "the control game placed $WITHOUT_MEDIUMBS_COUNT polished_blackstone_bricks"
WITHOUT_BRIDGE2=$(ctl command "place structure mns:bridge_2 $BRIDGE2_SITE_X 64 $BRIDGE2_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place bridge_2 without the package: $WITHOUT_BRIDGE2"
echo "$WITHOUT_BRIDGE2" | grep -q 'There is no structure with type "mns:bridge_2"' \
    || fail "the control game placed bridge_2: $WITHOUT_BRIDGE2"
WITHOUT_BRIDGE2_COUNT=$(scan_max3 "$BRIDGE2_SITE_X" 64 "$BRIDGE2_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the bridge_2 site: minecraft:polished_blackstone_bricks=$WITHOUT_BRIDGE2_COUNT"
[ "$WITHOUT_BRIDGE2_COUNT" = 0 ] || fail "the control game placed $WITHOUT_BRIDGE2_COUNT polished_blackstone_bricks"
WITHOUT_BRIDGE3=$(ctl command "place structure mns:bridge_3 $BRIDGE3_SITE_X 64 $BRIDGE3_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place bridge_3 without the package: $WITHOUT_BRIDGE3"
echo "$WITHOUT_BRIDGE3" | grep -q 'There is no structure with type "mns:bridge_3"' \
    || fail "the control game placed bridge_3: $WITHOUT_BRIDGE3"
WITHOUT_BRIDGE3_COUNT=$(scan_max3 "$BRIDGE3_SITE_X" 64 "$BRIDGE3_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the bridge_3 site: minecraft:polished_blackstone_bricks=$WITHOUT_BRIDGE3_COUNT"
[ "$WITHOUT_BRIDGE3_COUNT" = 0 ] || fail "the control game placed $WITHOUT_BRIDGE3_COUNT polished_blackstone_bricks"
WITHOUT_PILLARS=$(ctl command "place structure mns:large_blackstone_pillars $PILLARS_SITE_X 64 $PILLARS_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place large_blackstone_pillars without the package: $WITHOUT_PILLARS"
echo "$WITHOUT_PILLARS" | grep -q 'There is no structure with type "mns:large_blackstone_pillars"' \
    || fail "the control game placed large_blackstone_pillars: $WITHOUT_PILLARS"
WITHOUT_PILLARS_COUNT=$(scan_max3 "$PILLARS_SITE_X" 64 "$PILLARS_SITE_Z" minecraft:cracked_polished_blackstone_bricks)
echo "without the package at the large_blackstone_pillars site: minecraft:cracked_polished_blackstone_bricks=$WITHOUT_PILLARS_COUNT"
[ "$WITHOUT_PILLARS_COUNT" = 0 ] || fail "the control game placed $WITHOUT_PILLARS_COUNT cracked_polished_blackstone_bricks"
WITHOUT_BRIDGE4=$(ctl command "place structure mns:bridge_4 $BRIDGE4_SITE_X 64 $BRIDGE4_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place bridge_4 without the package: $WITHOUT_BRIDGE4"
echo "$WITHOUT_BRIDGE4" | grep -q 'There is no structure with type "mns:bridge_4"' \
    || fail "the control game placed bridge_4: $WITHOUT_BRIDGE4"
WITHOUT_BRIDGE4_COUNT=$(scan_max3 "$BRIDGE4_SITE_X" 64 "$BRIDGE4_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the bridge_4 site: minecraft:polished_blackstone_bricks=$WITHOUT_BRIDGE4_COUNT"
[ "$WITHOUT_BRIDGE4_COUNT" = 0 ] || fail "the control game placed $WITHOUT_BRIDGE4_COUNT polished_blackstone_bricks"
WITHOUT_BRIDGE5=$(ctl command "place structure mns:bridge_5 $BRIDGE5_SITE_X 64 $BRIDGE5_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place bridge_5 without the package: $WITHOUT_BRIDGE5"
echo "$WITHOUT_BRIDGE5" | grep -q 'There is no structure with type "mns:bridge_5"' \
    || fail "the control game placed bridge_5: $WITHOUT_BRIDGE5"
WITHOUT_BRIDGE5_COUNT=$(scan_max3 "$BRIDGE5_SITE_X" 64 "$BRIDGE5_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the bridge_5 site: minecraft:polished_blackstone_bricks=$WITHOUT_BRIDGE5_COUNT"
[ "$WITHOUT_BRIDGE5_COUNT" = 0 ] || fail "the control game placed $WITHOUT_BRIDGE5_COUNT polished_blackstone_bricks"
WITHOUT_BRIDGE6=$(ctl command "place structure mns:bridge_6 $BRIDGE6_SITE_X 64 $BRIDGE6_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place bridge_6 without the package: $WITHOUT_BRIDGE6"
echo "$WITHOUT_BRIDGE6" | grep -q 'There is no structure with type "mns:bridge_6"' \
    || fail "the control game placed bridge_6: $WITHOUT_BRIDGE6"
WITHOUT_BRIDGE6_COUNT=$(scan_max3 "$BRIDGE6_SITE_X" 64 "$BRIDGE6_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the bridge_6 site: minecraft:polished_blackstone_bricks=$WITHOUT_BRIDGE6_COUNT"
[ "$WITHOUT_BRIDGE6_COUNT" = 0 ] || fail "the control game placed $WITHOUT_BRIDGE6_COUNT polished_blackstone_bricks"
WITHOUT_LH1=$(ctl command "place structure mns:large_house_1 $LH1_SITE_X 64 $LH1_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place large_house_1 without the package: $WITHOUT_LH1"
echo "$WITHOUT_LH1" | grep -q 'There is no structure with type "mns:large_house_1"' \
    || fail "the control game placed large_house_1: $WITHOUT_LH1"
WITHOUT_LH1_COUNT=$(scan_max3 "$LH1_SITE_X" 64 "$LH1_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the large_house_1 site: minecraft:polished_blackstone_bricks=$WITHOUT_LH1_COUNT"
[ "$WITHOUT_LH1_COUNT" = 0 ] || fail "the control game placed $WITHOUT_LH1_COUNT polished_blackstone_bricks"
WITHOUT_MH2=$(ctl command "place structure mns:medium_house_2 $MH2_SITE_X 64 $MH2_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place medium_house_2 without the package: $WITHOUT_MH2"
echo "$WITHOUT_MH2" | grep -q 'There is no structure with type "mns:medium_house_2"' \
    || fail "the control game placed medium_house_2: $WITHOUT_MH2"
WITHOUT_MH2_COUNT=$(scan_max3 "$MH2_SITE_X" 64 "$MH2_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the medium_house_2 site: minecraft:polished_blackstone_bricks=$WITHOUT_MH2_COUNT"
[ "$WITHOUT_MH2_COUNT" = 0 ] || fail "the control game placed $WITHOUT_MH2_COUNT polished_blackstone_bricks"
WITHOUT_NT=$(ctl command "place structure mns:nether_tower $NT_SITE_X 64 $NT_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place nether_tower without the package: $WITHOUT_NT"
echo "$WITHOUT_NT" | grep -q 'There is no structure with type "mns:nether_tower"' \
    || fail "the control game placed nether_tower: $WITHOUT_NT"
WITHOUT_NT_COUNT=$(scan_max3 "$NT_SITE_X" 64 "$NT_SITE_Z" minecraft:polished_blackstone)
echo "without the package at the nether_tower site: minecraft:polished_blackstone=$WITHOUT_NT_COUNT"
[ "$WITHOUT_NT_COUNT" = 0 ] || fail "the control game placed $WITHOUT_NT_COUNT polished_blackstone"
WITHOUT_VSB=$(ctl command "place structure mns:very_small_blackstone $VSB_SITE_X 64 $VSB_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place very_small_blackstone without the package: $WITHOUT_VSB"
echo "$WITHOUT_VSB" | grep -q 'There is no structure with type "mns:very_small_blackstone"' \
    || fail "the control game placed very_small_blackstone: $WITHOUT_VSB"
WITHOUT_VSB_COUNT=$(scan_max3 "$VSB_SITE_X" 64 "$VSB_SITE_Z" minecraft:polished_blackstone_bricks)
echo "without the package at the very_small_blackstone site: minecraft:polished_blackstone_bricks=$WITHOUT_VSB_COUNT"
[ "$WITHOUT_VSB_COUNT" = 0 ] || fail "the control game placed $WITHOUT_VSB_COUNT polished_blackstone_bricks"
WITHOUT_VSB2=$(ctl command "place structure mns:very_small_blackstone_2 $VSB2_SITE_X 64 $VSB2_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place very_small_blackstone_2 without the package: $WITHOUT_VSB2"
echo "$WITHOUT_VSB2" | grep -q 'There is no structure with type "mns:very_small_blackstone_2"' \
    || fail "the control game placed very_small_blackstone_2: $WITHOUT_VSB2"
WITHOUT_VSB2_COUNT=$(scan_max3 "$VSB2_SITE_X" 64 "$VSB2_SITE_Z" minecraft:polished_blackstone_brick_slab)
echo "without the package at the very_small_blackstone_2 site: minecraft:polished_blackstone_brick_slab=$WITHOUT_VSB2_COUNT"
[ "$WITHOUT_VSB2_COUNT" = 0 ] || fail "the control game placed $WITHOUT_VSB2_COUNT polished_blackstone_brick_slab"
WITHOUT_VSB3=$(ctl command "place structure mns:very_small_blackstone_3 $VSB3_SITE_X 64 $VSB3_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place very_small_blackstone_3 without the package: $WITHOUT_VSB3"
echo "$WITHOUT_VSB3" | grep -q 'There is no structure with type "mns:very_small_blackstone_3"' \
    || fail "the control game placed very_small_blackstone_3: $WITHOUT_VSB3"
WITHOUT_VSB3_COUNT=$(scan_max3 "$VSB3_SITE_X" 64 "$VSB3_SITE_Z" minecraft:cracked_polished_blackstone_bricks)
echo "without the package at the very_small_blackstone_3 site: minecraft:cracked_polished_blackstone_bricks=$WITHOUT_VSB3_COUNT"
[ "$WITHOUT_VSB3_COUNT" = 0 ] || fail "the control game placed $WITHOUT_VSB3_COUNT cracked_polished_blackstone_bricks"
WITHOUT_VSB4=$(ctl command "place structure mns:very_small_blackstone_4 $VSB4_SITE_X 64 $VSB4_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place very_small_blackstone_4 without the package: $WITHOUT_VSB4"
echo "$WITHOUT_VSB4" | grep -q 'There is no structure with type "mns:very_small_blackstone_4"' \
    || fail "the control game placed very_small_blackstone_4: $WITHOUT_VSB4"
WITHOUT_VSB4_COUNT=$(scan_max3 "$VSB4_SITE_X" 64 "$VSB4_SITE_Z" minecraft:cracked_polished_blackstone_bricks)
echo "without the package at the very_small_blackstone_4 site: minecraft:cracked_polished_blackstone_bricks=$WITHOUT_VSB4_COUNT"
[ "$WITHOUT_VSB4_COUNT" = 0 ] || fail "the control game placed $WITHOUT_VSB4_COUNT cracked_polished_blackstone_bricks"
WITHOUT_VNB=$(ctl command "place structure mns:very_small_nether_brick $VNB_SITE_X 64 $VNB_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place very_small_nether_brick without the package: $WITHOUT_VNB"
echo "$WITHOUT_VNB" | grep -q 'There is no structure with type "mns:very_small_nether_brick"' \
    || fail "the control game placed very_small_nether_brick: $WITHOUT_VNB"
WITHOUT_VNB_COUNT=$(scan_max3 "$VNB_SITE_X" 64 "$VNB_SITE_Z" minecraft:cracked_nether_bricks)
echo "without the package at the very_small_nether_brick site: minecraft:cracked_nether_bricks=$WITHOUT_VNB_COUNT"
[ "$WITHOUT_VNB_COUNT" = 0 ] || fail "the control game placed $WITHOUT_VNB_COUNT cracked_nether_bricks"
WITHOUT_VNB2=$(ctl command "place structure mns:very_small_nether_brick_2 $VNB2_SITE_X 64 $VNB2_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place very_small_nether_brick_2 without the package: $WITHOUT_VNB2"
echo "$WITHOUT_VNB2" | grep -q 'There is no structure with type "mns:very_small_nether_brick_2"' \
    || fail "the control game placed very_small_nether_brick_2: $WITHOUT_VNB2"
WITHOUT_VNB2_COUNT=$(scan_max3 "$VNB2_SITE_X" 64 "$VNB2_SITE_Z" minecraft:nether_bricks)
echo "without the package at the very_small_nether_brick_2 site: minecraft:nether_bricks=$WITHOUT_VNB2_COUNT"
[ "$WITHOUT_VNB2_COUNT" = 0 ] || fail "the control game placed $WITHOUT_VNB2_COUNT nether_bricks"
WITHOUT_VNB3=$(ctl command "place structure mns:very_small_nether_brick_3 $VNB3_SITE_X 64 $VNB3_SITE_Z" \
    | jq -r '.chat | join("\n")')
echo "place very_small_nether_brick_3 without the package: $WITHOUT_VNB3"
echo "$WITHOUT_VNB3" | grep -q 'There is no structure with type "mns:very_small_nether_brick_3"' \
    || fail "the control game placed very_small_nether_brick_3: $WITHOUT_VNB3"
WITHOUT_VNB3_COUNT=$(scan_max3 "$VNB3_SITE_X" 64 "$VNB3_SITE_Z" minecraft:cracked_nether_bricks)
echo "without the package at the very_small_nether_brick_3 site: minecraft:cracked_nether_bricks=$WITHOUT_VNB3_COUNT"
[ "$WITHOUT_VNB3_COUNT" = 0 ] || fail "the control game placed $WITHOUT_VNB3_COUNT cracked_nether_bricks"
rm -rf "$SCRATCH2" || true

echo "PASS: /place structure placed mns:shrine (>=5 gold_block from its 10), mns:sword (>=20 gilded_blackstone from its 79) and mns:small_arena (>=8 deepslate_brick_stairs from its middle piece) at their replied anchors; a placed small_arena spawner names SpawnData mob $SPAWNER_FIRST_MATCH (in the carried union: $EXPECTED_MOBS); the mns:medium_house houses chest at $HOUSES_CHEST rolled non-empty contents inside the carried mns:chests/houses union: $CONTAINER_ITEMS; the mns:medium_house uncommon chest at $H_UNCOMMON_POS rolled non-empty contents inside the carried mns:chests/uncommon union: $H_UNCOMMON_ITEMS; the mns:grave_yard treasure barrel at $G_TREASURE_POS rolled non-empty contents inside the carried mns:chests/treasure union: $G_TREASURE_ITEMS; the placed mns:dragon_arena trial spawner at $TRIAL_FIRST_MATCH carries the inline dragon normal_config (loot $EXPECTED_TRIAL_NORMAL, simultaneous_mobs: 3.0f; ominous matches: $TRIAL_OMINOUS_MATCHES) and its vaults name loot_table $EXPECTED_VAULT_MAIN x$VAULT_MAIN_MATCHES / $EXPECTED_VAULT_OMINOUS x$VAULT_OMINOUS_MATCHES (first: $VAULT_FIRST_MATCH); the placed mns:large_arena trial spawner at $LARGE_TRIAL_FIRST_MATCH carries the inline large normal_config (loot $EXPECTED_LARGE_TRIAL_NORMAL, total_mobs: 7.0f, simultaneous_mobs field absent = carried 2.0 pin default; ominous matches: $LARGE_TRIAL_OMINOUS_MATCHES) and its vaults name loot_table $EXPECTED_LARGE_VAULT_MAIN x$LARGE_VAULT_MAIN_MATCHES / $EXPECTED_LARGE_VAULT_OMINOUS x$LARGE_VAULT_OMINOUS_MATCHES (first: $LARGE_VAULT_FIRST_MATCH); /mns status names 52 structures and the blocked equip_armor_stand processor; the same Nightly without the package answers 'There is no structure with type \"mns:shrine\"' (and small_arena/medium_house/dragon_arena/large_arena) and places nothing; a placed chiseled_deepslate pillar base at $PILLAR_BASE (above-cell a floor block, orange triggers after placement: $ORANGE_AFTER) grows a depth-$PILLAR_DEPTH randomizer column below the template ($PILLAR_DEEPSLATE_CELLS minecraft:deepslate cells, first below $PILLAR_FIRST, last below $PILLAR_LAST) where the template holds no block; the placed mns:warped_house at $WARPED_SITE_X $WARPED_SITE_Z carries $WARPED_AFTER warped_planks (signature readback $WARPED_READBACK at $WARPED_POS), the placed mns:copper_tower at $COPPER_SITE_X $COPPER_SITE_Z carries $COPPER_AFTER mud_bricks (signature readback $COPPER_READBACK at $COPPER_POS), and the placed mns:mega_fortress at $MEGA_SITE_X $MEGA_SITE_Z carries $MEGA_RED_BEST red_nether_bricks with $MEGA_RED_GLASS_AFTER red triggers left and its derived-square spawner at $MEGA_DERIVED naming $MEGA_DERIVED_MOB (grid union matches: $MEGA_SPAWNER_MATCHES); the same Nightly without the package also refuses mns:warped_house/mns:copper_tower/mns:mega_fortress and places nothing there; the placed mns:giant_skull at $GIANT_SITE_X $GIANT_SITE_Z carries $GIANT_AFTER nether_wart_block (signature readback $GIANT_READBACK at $GPX $GPY $GPZ), the placed mns:nether_wart_farm at $FARM_SITE_X $FARM_SITE_Z carries $FARM_AFTER nether_wart (signature readback $FARM_READBACK at $FPX $FPY $FPZ), and the placed mns:train at $TRAIN_SITE_X $TRAIN_SITE_Z carries $TRAIN_AFTER gilded_blackstone (signature readback $TRAIN_READBACK at $TPX $TPY $TPZ); the same Nightly without the package also refuses mns:giant_skull/mns:nether_wart_farm/mns:train and places nothing there; the placed mns:grave_yard at $GRAVE_SITE_X $GRAVE_SITE_Z carries $GRAVE_AFTER soul_soil (signature readback $GRAVE_READBACK at $GPX2 $GPY2 $GPZ2), the placed mns:medium_crimson_fungus at $FUNGUS_SITE_X $FUNGUS_SITE_Z carries $FUNGUS_AFTER nether_wart_block (signature readback $FUNGUS_READBACK at $FPX2 $FPY2 $FPZ2), and the placed mns:sandy_skull at $SANDY_SITE_X $SANDY_SITE_Z carries $SANDY_AFTER sandstone (signature readback $SANDY_READBACK at $SPX $SPY $SPZ); the same Nightly without the package also refuses mns:grave_yard/mns:medium_crimson_fungus/mns:sandy_skull and places nothing there; the placed mns:medium_crimson_fungus_2 at $FUNGUS2_SITE_X $FUNGUS2_SITE_Z carries $FUNGUS2_AFTER nether_wart_block (signature readback $FUNGUS2_READBACK at $F2PX $F2PY $F2PZ), the placed mns:medium_warped_fungus at $WARPEDF_SITE_X $WARPEDF_SITE_Z carries $WARPEDF_AFTER warped_wart_block (signature readback $WARPEDF_READBACK at $WFPX $WFPY $WFPZ), and the placed mns:crimson_forge at $FORGE_SITE_X $FORGE_SITE_Z carries $FORGE_AFTER polished_granite (signature readback $FORGE_READBACK at $FGPX $FGPY $FGPZ); the same Nightly without the package also refuses mns:medium_crimson_fungus_2/mns:medium_warped_fungus/mns:crimson_forge and places nothing there; the placed mns:medium_warped_fungus_2 at $WFUNG2_SITE_X $WFUNG2_SITE_Z (centre-top $WFUNG2_TOP) carries $WFUNG2_AFTER warped_wart_block (signature readback $WFUNG2_READBACK at $W2PX $W2PY $W2PZ), the placed mns:warped_pool at $WPOOL_SITE_X $WPOOL_SITE_Z (centre-top $WPOOL_TOP) carries $WPOOL_AFTER warped_wart_block and $WPOOL_NYLIUM_AFTER warped_nylium (signature readback $WPOOL_READBACK at $WPPX $WPPY $WPPZ; nylium >= 60 proves the lower side piece attached), and the placed mns:soul_fire at $SOULF_SITE_X $SOULF_SITE_Z (centre-top $SOULF_TOP) carries $SOULF_AFTER deepslate_brick_slab (signature readback $SOULF_READBACK at $SFPX $SFPY $SFPZ); the same Nightly without the package also refuses mns:medium_warped_fungus_2/mns:warped_pool/mns:soul_fire ; the placed mns:crimson_lava_well at $LAVAWELL_SITE_X $LAVAWELL_SITE_Z (centre-top $LAVAWELL_TOP, chunk+7-top $LAVAWELL_TOP7) carries $LAVAWELL_AFTER polished_granite_slab (signature readback $LAVAWELL_READBACK at $LAVAWELLPX $LAVAWELLPY $LAVAWELLPZ), the placed mns:warped_dome at $WDOME_SITE_X $WDOME_SITE_Z (centre-top $WDOME_TOP, chunk+7-top $WDOME_TOP7) carries $WDOME_AFTER warped_slab (signature readback $WDOME_READBACK at $WDOMEPX $WDOMEPY $WDOMEPZ), and the placed mns:large_blackstone_walls at $LBWALL_SITE_X $LBWALL_SITE_Z (centre-top $LBWALL_TOP, chunk+7-top $LBWALL_TOP7) carries $LBWALL_AFTER cracked_polished_blackstone_bricks (signature readback $LBWALL_READBACK at $LBWALLPX $LBWALLPY $LBWALLPZ); the same Nightly without the package also refuses mns:crimson_lava_well/mns:warped_dome/mns:large_blackstone_walls and places nothing thereand places nothing there; the placed mns:circle_nether_brick at $CIRCLE_SITE_X $CIRCLE_SITE_Z (centre-top $CIRCLE_TOP, chunk+7-top $CIRCLE_TOP7) carries $CIRCLE_AFTER cracked_nether_bricks (signature readback $CIRCLE_READBACK at $CIRCLEPX $CIRCLEPY $CIRCLEPZ), the placed mns:large_nether_brick at $LARGEBRICK_SITE_X $LARGEBRICK_SITE_Z (centre-top $LARGEBRICK_TOP, chunk+7-top $LARGEBRICK_TOP7) carries $LARGEBRICK_AFTER cracked_nether_bricks (signature readback $LARGEBRICK_READBACK at $LARGEBRICKPX $LARGEBRICKPY $LARGEBRICKPZ), and the placed mns:lava_pool at $LAVAPOOL_SITE_X $LAVAPOOL_SITE_Z (centre-top $LAVAPOOL_TOP, chunk+7-top $LAVAPOOL_TOP7) carries $LAVAPOOL_AFTER nether_bricks (signature readback $LAVAPOOL_READBACK at $LAVAPOOLPX $LAVAPOOLPY $LAVAPOOLPZ); the same Nightly without the package also refuses mns:circle_nether_brick/mns:large_nether_brick/mns:lava_pool and places nothing there; the placed mns:circle_blackstone at $CBSTONE_SITE_X $CBSTONE_SITE_Z (centre-top $CBSTONE_TOP, chunk+7-top $CBSTONE_TOP7) carries $CBSTONE_AFTER polished_blackstone_bricks (signature readback $CBSTONE_READBACK at $CBSTONEPX $CBSTONEPY $CBSTONEPZ), the placed mns:small_nether_brick at $SMALLBRICK_SITE_X $SMALLBRICK_SITE_Z (centre-top $SMALLBRICK_TOP, chunk+7-top $SMALLBRICK_TOP7) carries $SMALLBRICK_AFTER cracked_nether_bricks (signature readback $SMALLBRICK_READBACK at $SMALLBRICKPX $SMALLBRICKPY $SMALLBRICKPZ), and the placed mns:ruined_portal at $RUINEDPORTAL_SITE_X $RUINEDPORTAL_SITE_Z (centre-top $RUINEDPORTAL_TOP, chunk+7-top $RUINEDPORTAL_TOP7) carries $RUINEDPORTAL_AFTER deepslate_tile_slab (signature readback $RUINEDPORTAL_READBACK at $RUINEDPORTALPX $RUINEDPORTALPY $RUINEDPORTALPZ); the same Nightly without the package also refuses mns:circle_blackstone/mns:small_nether_brick/mns:ruined_portal and places nothing there; the placed mns:bridge_1 at $BRIDGE_SITE_X $BRIDGE_SITE_Z (centre-top $BRIDGE_TOP, chunk+7-top $BRIDGE_TOP7) carries $BRIDGE_AFTER polished_blackstone_bricks (signature readback $BRIDGE_READBACK at $BRIDGEPX $BRIDGEPY $BRIDGEPZ), the placed mns:leafy_rubble at $LEAFY_SITE_X $LEAFY_SITE_Z (centre-top $LEAFY_TOP, chunk+7-top $LEAFY_TOP7) carries $LEAFY_AFTER deepslate_tiles (signature readback $LEAFY_READBACK at $LEAFYPX $LEAFYPY $LEAFYPZ), and the placed mns:medium_blackstone at $MEDIUMBS_SITE_X $MEDIUMBS_SITE_Z (centre-top $MEDIUMBS_TOP, chunk+7-top $MEDIUMBS_TOP7) carries $MEDIUMBS_AFTER polished_blackstone_bricks (signature readback $MEDIUMBS_READBACK at $MEDIUMBSPX $MEDIUMBSPY $MEDIUMBSPZ); the same Nightly without the package also refuses mns:bridge_1/mns:leafy_rubble/mns:medium_blackstone and places nothing there; the placed mns:bridge_2 at $BRIDGE2_SITE_X $BRIDGE2_SITE_Z (centre-top $BRIDGE2_TOP, chunk+7-top $BRIDGE2_TOP7) carries $BRIDGE2_AFTER polished_blackstone_bricks (signature readback $BRIDGE2_READBACK at $BRIDGE2PX $BRIDGE2PY $BRIDGE2PZ), the placed mns:bridge_3 at $BRIDGE3_SITE_X $BRIDGE3_SITE_Z (centre-top $BRIDGE3_TOP, chunk+7-top $BRIDGE3_TOP7) carries $BRIDGE3_AFTER polished_blackstone_bricks (signature readback $BRIDGE3_READBACK at $BRIDGE3PX $BRIDGE3PY $BRIDGE3PZ), and the placed mns:large_blackstone_pillars at $PILLARS_SITE_X $PILLARS_SITE_Z (centre-top $PILLARS_TOP, chunk+7-top $PILLARS_TOP7) carries $PILLARS_AFTER cracked_polished_blackstone_bricks (signature readback $PILLARS_READBACK at $PILLARSPX $PILLARSPY $PILLARSPZ); the same Nightly without the package also refuses mns:bridge_2/mns:bridge_3/mns:large_blackstone_pillars and places nothing there; the placed mns:bridge_4 at $BRIDGE4_SITE_X $BRIDGE4_SITE_Z (centre-top $BRIDGE4_TOP, chunk+7-top $BRIDGE4_TOP7) carries $BRIDGE4_AFTER polished_blackstone_bricks (signature readback $BRIDGE4_READBACK at $BRIDGE4PX $BRIDGE4PY $BRIDGE4PZ), the placed mns:bridge_5 at $BRIDGE5_SITE_X $BRIDGE5_SITE_Z (centre-top $BRIDGE5_TOP, chunk+7-top $BRIDGE5_TOP7) carries $BRIDGE5_AFTER polished_blackstone_bricks (signature readback $BRIDGE5_READBACK at $BRIDGE5PX $BRIDGE5PY $BRIDGE5PZ), and the placed mns:bridge_6 at $BRIDGE6_SITE_X $BRIDGE6_SITE_Z (centre-top $BRIDGE6_TOP, chunk+7-top $BRIDGE6_TOP7) carries $BRIDGE6_AFTER polished_blackstone_bricks (signature readback $BRIDGE6_READBACK at $BRIDGE6PX $BRIDGE6PY $BRIDGE6PZ); the same Nightly without the package also refuses mns:bridge_4/mns:bridge_5/mns:bridge_6 and places nothing there; the placed mns:large_house_1 at $LH1_SITE_X $LH1_SITE_Z (centre-top $LH1_TOP, chunk+7-top $LH1_TOP7) carries $LH1_AFTER polished_blackstone_bricks (signature readback $LH1_READBACK at $LH1PX $LH1PY $LH1PZ), the placed mns:medium_house_2 at $MH2_SITE_X $MH2_SITE_Z (centre-top $MH2_TOP, chunk+7-top $MH2_TOP7) carries $MH2_AFTER polished_blackstone_bricks (signature readback $MH2_READBACK at $MH2PX $MH2PY $MH2PZ), and the placed mns:nether_tower at $NT_SITE_X $NT_SITE_Z (centre-top $NT_TOP, chunk+7-top $NT_TOP7) carries $NT_AFTER polished_blackstone (signature readback $NT_READBACK at $NTPX $NTPY $NTPZ); the same Nightly without the package also refuses mns:large_house_1/mns:medium_house_2/mns:nether_tower and places nothing there; the placed mns:small_arena mid chest at $A_MID_POS rolled non-empty contents inside the carried mns:chests/small_arena/mid union: $A_MID_ITEMS; the rare chest at $A_RARE_POS rolled non-empty contents inside the carried mns:chests/small_arena/rare union: $A_RARE_ITEMS; the gold_treasure barrel at $A_GOLD_POS rolled non-empty contents inside the carried mns:chests/small_arena/gold_treasure union: $A_GOLD_ITEMS; the placed mns:mega_fortress chests at $MF_BREWING_POS/$MF_LIBRARY_POS/$MF_TREASURE_POS/$MF_UNCOMMON_POS/$MF_GOLD_POS/$MF_TNT_POS/$MF_INTACT_POS/$MF_BASE_POS rolled non-empty contents wholly inside the carried mns:chests/mega_fortress/{brewing_scraps,intact_library,intact_treasure,intact_uncommon,intact_gold_treasure,tnt_room,intact,intact_base} unions: $MF_BREWING_ITEMS | $MF_LIBRARY_ITEMS | $MF_TREASURE_ITEMS | $MF_UNCOMMON_ITEMS | $MF_GOLD_ITEMS | $MF_TNT_ITEMS | $MF_INTACT_ITEMS | $MF_BASE_ITEMS; the placed mns:dragon_arena chest at $DA_EPIC_POS rolled non-empty contents inside the carried mns:chests/dragon_arena/epic union: $DA_EPIC_ITEMS; the chest at $DA_MID_POS inside the carried mns:chests/dragon_arena/mid union: $DA_MID_ITEMS; the placed mns:large_arena chest at $LA_COMMON_POS inside the carried mns:chests/large_arena/common union: $LA_COMMON_ITEMS; the container at $LA_TREASURE_POS inside the carried mns:chests/large_arena/treasure union: $LA_TREASURE_ITEMS; the placed mns:dragon_arena vault at $VAULT_DA_POS rolled non-empty contents wholly inside the carried mns:vaults/dragon_arena/main union: $VAULT_DA_ITEMS; the ominous vault at $VAULT_DAO_POS inside mns:vaults/dragon_arena/main_ominous union: $VAULT_DAO_ITEMS; the placed mns:large_arena vault at $VAULT_LA_POS inside mns:vaults/large_arena/main union: $VAULT_LA_ITEMS (large_arena/main_ominous: 0 placed, recorded unrollable); the placed mns:dragon_arena trial spawner at $DA_TRIAL_POS ejected non-empty rewards wholly inside mns:spawners/dragon_arena/trial_reward_key: $DA_TRIAL_ITEMS, the placed mns:large_arena trial spawner at $LA_TRIAL_POS inside mns:spawners/large_arena/trial_reward_key: $LA_TRIAL_ITEMS, the ominous dragon spawner at $DA_OMINOUS_TRIAL_POS inside mns:spawners/dragon_arena/trial_reward_key_ominous: $DA_OMINOUS_TRIAL_ITEMS, and the ominous large spawner at $LA_OMINOUS_TRIAL_POS inside mns:spawners/large_arena/trial_reward_key_ominous: $LA_OMINOUS_TRIAL_ITEMS; the placed mns:large_arena vaults carry $LARGE_VAULT_MAIN_MATCHES normal / $LARGE_VAULT_OMINOUS_MATCHES ominous configs (no carried large_arena template holds an ominous vault: blocked(no-ominous-vault-template)) and the carried mns:vaults/large_arena/main_ominous table rolled non-empty items wholly inside its 14-item union through /loot: $LOOTED_ITEMS"
