# mns — Moog's Nether Structures for Horizon

Slice 1: the jar's 52 Nether structures carried to 26.3 data on the vanilla
jigsaw route (the required `moogs_structures` library's types map to
`minecraft:jigsaw` and the `horizon:` worldgen keys at the pin), three of them
placed in a real game, and the one processor with no game-side form recorded
blocked. No structure type is registered by this port: the definitions name
the *library's* type, not an `mns:` type, and the pin's carry already maps
that library type. The only native code is the `/mns status` readout.

| | |
|---|---|
| mod | MoogsNetherStructures 3.1.1 (`MoogsNetherStructures-universal-1.21-3.1.1.jar`, 3,916,038 B, SHA-256 `46e05062…be7f6`) |
| class · tier · kind · role | `content` · `data` · `mech` · `core`, priority P1 (ledger row `pending`) |
| licence | **LGPL-3.0-only — rank 1 (copyleft, publishable with source)** |
| upstream repo | `https://github.com/FinnSetchell/MoogsNetherStructures2`, shallow clone at HEAD `12b36fc` ("Get Nether Structures 3.2.0 ready for release"; the jar's 3.1.1 data is the same tree — `mega_fortress.json` byte-identical between jar and HEAD, sampled). Clone deleted after recording (below); the jar stays in `ports/_shared/licence-cache/` as evidence |
| pins | Horizon `11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` + horizon-mixins `e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, `api = "0.2"`, `package_format` 6, version `0.1.4` (slice 19 pool fix; 0.1.3 was slice 6) |
| package | `mns.hmod` — 803 entries, 3,932,044 B, SHA-256 `bcab5b6fa31499f8c9704ad7c5c31e542c1141b7891bbc1d500cefdfb00d575a` (built twice in one lease, byte-identical). 0.1.3 (slices 6–18) was `e413bfe4…61a3` (3,932,046 B); slice 3–5's 0.1.2 was `cf96c3a9…e6b2` (3,932,042 B); slice 2's 0.1.1 was `defe074e…e80` (3,929,572 B); slice 1's 0.1.0 was `e711862a…e97f` (3,928,285 B) |
| in-game | **PASS** at `11cd443`: shrine/sword/small_arena placed with exact template signature counts; unmodded control refuses; `SELFTEST=structure` fails as required. Slice 2 adds: all 8 placed small_arena spawners name a mob from the carried `small_arena_spawners` union in `SpawnData`, and the `mns:medium_house` houses barrel rolls items wholly inside the carried `mns:chests/houses` union. Slice 3 adds: placed `mns:dragon_arena` trial spawners carry the inline dragon configs (fingerprinted below) and its vaults read back `config.loot_table` `mns:vaults/dragon_arena/main` ×2 / `main_ominous` ×1. Slice 4 adds: placed `mns:large_arena` trial spawners carry the inline large configs (normal ×4 fingerprinted below; the carried `simultaneous_mobs: 2.0` is the pin default and its encoder omits it) and its vaults read back `config.loot_table` `mns:vaults/large_arena/main` ×4  Slice 5 adds: at the buried 768 site the large_arena pillar triggers are all replaced (orange count 0 after placement) and a depth-35 randomizer column (13 deepslate cells) grows below a placed chiseled_deepslate sheet base in a disclosed carved shaft (y34..y0, terminator land at y-1). Slice 6 adds: placed `mns:warped_house` (78/78 warped_planks), `mns:copper_tower` (111/111 mud_bricks) and `mns:mega_fortress` (4,885 red_nether_bricks in radius, red triggers 0, derived-square spawner naming skeleton; 9 of 52 structures now placed in game). Slice 7 adds: placed `mns:giant_skull` (70/70 nether_wart_block), `mns:nether_wart_farm` (63/63 nether_wart) and `mns:train` (102/102 gilded_blackstone); 12 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 8 adds: placed `mns:grave_yard` (91/91 soul_soil), `mns:medium_crimson_fungus` (166/166 nether_wart_block) and `mns:sandy_skull` (290/290 sandstone at the measured-zero site 4544,0); 15 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 9 adds: placed `mns:medium_crimson_fungus_2` (120/120 nether_wart_block), `mns:medium_warped_fungus` (179/179 warped_wart_block at the low site 4672,64; high east sites diagnosed terrain, not carry) and `mns:crimson_forge` (188/188 polished_granite at 5376,0); 18 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 10 adds: placed `mns:medium_warped_fungus_2` (116/116 warped_wart_block at centre-top snow@64 site 7360,0), `mns:warped_pool` (68/68 warped_wart_block and 77/77 warped_nylium — start piece plus lower side piece — at 7616,64) and `mns:soul_fire` (92/92 deepslate_brick_slab at 8384,-128); 21 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 11 adds: placed `mns:medium_warped_well` (36/36 warped_slab at 9728,0, lower piece barrel=1), `mns:medium_crimson_well` (36/36 crimson_slab at 9216,0, barrel=1) and `mns:smoking_shrine` (55/55 polished_blackstone_brick_slab at 9984,0); 24 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 12 adds: placed `mns:crimson_lava_well` (32/32 polished_granite_slab at 10752,-64), `mns:warped_dome` (192/192 warped_slab at 11264,-64) and `mns:large_blackstone_walls` (61/61 cracked_polished_blackstone_bricks at 10496,128); 27 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 13 adds: placed `mns:circle_nether_brick` (39/39 cracked_nether_bricks at 13824,64), `mns:large_nether_brick` (33/33 cracked_nether_bricks at 13696,-128) and `mns:lava_pool` (80/80 nether_bricks at 14208,-128); 30 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 14 adds: placed `mns:circle_blackstone` (22/22 polished_blackstone_bricks at 17152,-64), `mns:small_nether_brick` (17/17 cracked_nether_bricks at 17152,-64) and `mns:ruined_portal` (19/19 deepslate_tile_slab at 16896,128); 33 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 15 adds: placed `mns:bridge_1` (24/24 polished_blackstone_bricks at 18432,128), `mns:leafy_rubble` (18/18 deepslate_tiles at 18304,64) and `mns:medium_blackstone` (18/18 polished_blackstone_bricks at 18688,-64); 36 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 16 adds: placed `mns:bridge_2` (31/31 polished_blackstone_bricks at 19200,0), `mns:bridge_3` (22/22 polished_blackstone_bricks at 20224,64) and `mns:large_blackstone_pillars` (30/30 cracked_polished_blackstone_bricks at 19200,-64); 39 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 17 adds: placed `mns:bridge_4` (23/23 polished_blackstone_bricks at 23104,128), `mns:bridge_5` (35/35 polished_blackstone_bricks at 22976,0) and `mns:bridge_6` (11/11 polished_blackstone_bricks at 22592,64); 42 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 18 adds: placed `mns:large_house_1` (1336/1336 polished_blackstone_bricks at 24192,0 — the probe-confirmed reachable count for this large piece, full template within the anchor scans, no clipping), `mns:medium_house_2` (113/113 polished_blackstone_bricks at 27264,-128) and `mns:nether_tower` (1030/1030 polished_blackstone at 27136,64); 45 of 52 structures now placed in game; package unchanged 0.1.3 (evidence-only slice). Slice 19 adds: placed the last seven `very_small_*` ruins (very_small_blackstone 3/3 polished_blackstone_bricks at 28480,64, _2 4/4 slab at 28736,128, _3 3/3 cracked at 29120,64, _4 1/1 cracked at 29632,0, very_small_nether_brick 3/3 cracked_nether_bricks at 29632,0 after patch 5 rewired its start pool off the jar's blackstone pool, _2 2/2 nether_bricks at 30016,128, _3 3/3 cracked_nether_bricks at 30016,128 — each with two distinct polled `ctl block` readbacks); **52 of 52 structures now placed in game — the placement sweep is complete**; package **0.1.4** (defect fix + bump, slice 19) |

## Licence evidence (read from the artefacts)

- Jar `META-INF/neoforge.mods.toml`: `license = 'GNU Lesser General Public
  License v3.0'`, modId `mns`, version `3.1.1`, authors `FinnDog`, credits
  "Built by Phantax", and a **mandatory** dependency on `moogs_structures`
  `[3.3.0,)`. The jar ships **no** licence file (0 licence/copying entries).
- Upstream repo: a single root `LICENSE` (LGPL-3.0 text, carried as
  `LICENSE`) and **no** `ASSET_LICENSE`. Following the YUNG ports' precedent
  (single-licence repos carry their templates under that licence), the
  jar-derived templates/data/lang travel under LGPL-3.0-only with the
  attribution files (`LICENSE`, `LICENSE-NOTICE.md`) inside the package.
  Rank 1 is publishable under the same licence with the complete
  corresponding source (this crate). Local-only until the maintainer
  approves publishing (ARCHITECTURE §8). No publishing was done in this slice.

## Jar inventory (measured; `tools/inventory.py`, evidence `inventory.json`)

946 entries, 0 classes, 0 mixins — a data-only jar.

| family | count |
|---|---:|
| `worldgen/structure/*.json` (all `moogs_structures:moogs_structures_generic_nether_jigsaw_structure`) | 52 |
| `worldgen/structure_set/*.json` (all `moogs_structures:advanced_random_spread`) | 42 (every structure is in some set) |
| `worldgen/template_pool/*.json` | 168 (307 elements, all `moogs_structures:versioned_single_pool_element`) |
| `worldgen/processor_list/*.json` | 12 |
| `structure/**/*.nbt` | 476 (version folders 1_21_0: 294, 1_21_2: 19, 1_21_4: 12, 1_21_5: 30, 1_21_6: 3, 1_21_9: 118) |
| `loot_table/**/*.json` | 34 |
| `tags/worldgen/biome/has_structure/*.json` | 5 (`crimson_biomes`, `nether_biomes` (`#minecraft:is_nether`), `nether_wastes_biomes`, `soul_biomes`, `warped_biomes`) |
| `assets/mns/lang/en_us.json` | 1 (7 keys) + `icon.png` |

Processor types used (31 uses): `spawner_randomizing_processor` 11,
`pillar_processor` 9, `vanilla_loot_swap_processor` 6,
`trial_spawner_randomizing_processor` 2, `vault_randomizing_processor` 2,
`equip_armor_stand_processor` 1 (in `pillars_armored.json:92`, upstream repo
line likewise).

## Parent-surface gate and classification (the library is required; its surface is the carry)

`moogs_structures` (ledger `blocked(api-planned)`, library class) is **not**
scaffolded here — a library maps to Horizon API surface, and at this pin that
surface exists as data routes, measured before any code:

- SDK `surface.json` stamps `Registrar::register_structure_type`
  (`parts/structures.rs:19`) — an own `StructureType` would be possible, but
  no definition names an `mns:` type; registering the library's
  `moogs_structures:` namespace from this mod is not the registrar's route
  (the id lives in the calling mod's namespace).
- The pin's `horizon-port-pack` carry maps the library wholesale
  (`worldgen.rs:31-40` `NETHER_JIGSAWS`, `processors.rs:214,335,371,381,400`):
  generic-nether type → `minecraft:jigsaw` + `horizon:start_checks` +
  `horizon:piece_limited` (+ `horizon:enhanced_terrain_adaptation` where the
  jar sets one, 52/52 files carry the key); `advanced_random_spread` →
  `minecraft:random_spread` at 1.65× spacing; versioned elements →
  `minecraft:single_pool_element`; spawner/pillar processors →
  `horizon:spawner_mobs` / `horizon:pillar`; trial-spawner/vault →
  `minecraft:rule` with the `horizon:edit` modifier. This is the mvs
  precedent's route (`ports/mvs/notes.md`), measured again here rather than
  assumed.

| jar family | route | proof |
|---|---|---|
| 52 structures (library nether-jigsaw type) | **data-route** → `minecraft:jigsaw` | carry `unsupported: {}`; shrine/sword/small_arena placed in game (below); all 52 types checked by `verify_content.py` |
| 42 structure sets (`advanced_random_spread`) | **data-route** → `minecraft:random_spread`, spacing/separation ×1.65 half-up | `verify_content.py` recomputes every set from the jar (e.g. mega_fortress 116→191, 76→125) |
| mega_fortress set `when_replacing` | not ported (carry `rules_lost: when_replacing ×1`) | the preset is the library's replace-vanilla-fortress mechanism, off by default in the jar's own `replace_vanilla.json` |
| 168 pools / 307 versioned elements | **data-route** → `minecraft:single_pool_element`, 26.3 `location` | `verify_content.py`: every element's template file exists in the package |
| 476 templates | carried (6 version folders; the 26.3 locations select 1_21_0/1_21_9… per element) | palette ids all resolve in the 26.3 tables (`verify_content.py`); unused-version templates are inert bytes, as in mvs |
| spawner_randomizing ×11 | **data-route** → `horizon:spawner_mobs` | carried processor census in `verify_content.py`; in-game spawner readback is the next slice |
| pillar ×9 | **data-route** → `horizon:pillar` | same |
| trial_spawner ×2, vault ×2 | **data-route** → `minecraft:rule` + `horizon:edit` | same (the 4 gives in the census) |
| vanilla_loot_swap ×6 | dropped by the carry as a no-op: its preset (`replace_nether_fortress`) is `default_enabled: false` in the jar's `data/mns/moogs_structures/replace_vanilla.json` | processors.rs:371-380 at the pin |
| **equip_armor_stand ×1** | **`blocked(no-moogs-surface\|moogs_structures:equip_armor_stand_processor)`** | carry `processors_dropped: {…equip_armor_stand_processor: 1}`; the symbol appears nowhere in the pin's port-pack or world processor sources (grep measured). The rest of `pillars_armored` carries |
| 34 loot tables | carried, upgraded to 26.3 shapes (`conditions`→`condition`, `functions`→`modifier`, uniform rolls typed) | `verify_content.py` count; chest-roll assertion in game is the next slice |
| 5 biome tags | carried | `nether_biomes` keeps `#minecraft:is_nether` |
| `data/moogs_structures/tags/worldgen/structure/{no_basalt,no_delta}.json` (all 52 ids) | not ported — they stay in the carry's `outside/` (another namespace). The basalt-delta avoidance they express for the library's Java assembler has no carried key (no `exclusion_zone` in any carried structure), so structures may start in basalt deltas where the Java mod would not | carry-report `outside:` |
| `spawn_overrides` (mega_fortress monster spawns; warped_house piglins) | carried in the JSON, not run — the engine ignores `spawn_overrides` for mod structures (betterdungeons precedent) | record only |
| 7 lang keys | carried verbatim (modmenu links, inert in Horizon) | — |

No family needed an own `StructureType`: every definition takes the data
route. The brief's TDD condition ("any native rule") is met by the runtime
classification tests instead (below).

## Upstream defects fixed

1. **`minecraft:chain` does not exist at 26.3** (147 templates name it).
   `tools/apply_patches.py` rewrites the length-prefixed NBT string to
   `minecraft:iron_chain` (red: `CHAIN CHECK:FAIL …147`, exit 1; green after).
   A user sees chains where the templates hang them instead of air.
2. **The spawn column at (0,·,0) on seed 20261105 is water**, so the shrine's
   own `cannot_spawn_in_liquid` check refuses a `/place` there — measured,
   correct upstream behaviour, not a defect; the harness places at land
   sites and says why. (Recorded because the first e2e leg failed exactly
   there: `Failed to place structure`.)
3. **Placed spawners lost their block entity at the pin** (slice 2,
   measured in game). The pin's `horizon:spawner_mobs` processor replaces
   the spawner's whole block-entity NBT with one holding
   `SpawnData`/`SpawnPotentials` but no `id`
   (`crates/horizon-world/src/worldgen/structure/processor.rs:1291`,
   `SpawnerMobs::nbt` at :656–676), and the live loader refuses a block
   entity without an id (`crates/horizon-client/src/save.rs:1102,1116`
   `decode_block_entity_for_block`), so every structure-placed spawner
   arrived with no block entity: `data get block … SpawnData` answered
   "The target block is not a block entity" for all 8 small_arena
   spawners, while a natural cave-spider dungeon spawner in the same
   search box read back `{entity: {id: "minecraft:cave_spider"}}` — the
   differential that separates the processor from chunk loading
   (reproduced with the player teleported next to each spawner;
   `evidence/mns/repin-11cd443/slice2-spawner-prefix.log`).
   **Port fix:** `tools/apply_patches.py` patch 2 appends, after every
   `horizon:spawner_mobs` in the 11 carried lists, a `minecraft:rule`
   (`blockstate_match` on `minecraft:spawner`) whose `horizon:edit`
   modifier merges `id: minecraft:mob_spawner` into the block entity;
   the mob pick, weights and fields stay the pin processor's. Red first:
   `SPAWNER CHECK:FAIL … 11 processor lists` exit 1
   (`spawner-patch-red.log`); green after. Bumped 0.1.0 → 0.1.1. A user
   sees arena/house spawners that actually spawn their mobs instead of
   inert spawner blocks. Worth an upstream report (the pin defect is in
   `SpawnerMobs::nbt` vs `decode_block_entity_for_block`); not filed —
   the orchestrator files upstream reports.
4. **Placed trial spawners lost their config at the pin** (slice 3,
   measured in game). The carried `minecraft:rule` + `horizon:edit`
   processors in `dragon_arena_pillars`/`large_arena_pillars` set
   `normal_config`/`ominous_config` to string ids
   (`mns:dragon_arena/normal` etc.), and the processor does run (the
   dragon spawner_mobs in the same lists assigned mobs;
   `probe-dragon-slice3.log`). But the pin's trial-config registry is
   loaded only from the prepared vanilla root (filesystem walk of
   `<root>/data/<ns>/trial_spawner`: `world_rest.rs:164`,
   `crates/horizon-client/src/mobs/trial_spawner.rs:174-214`), never from
   a mod package's data overlay, so the BE slot decode
   (`trial_spawner.rs:531-539`) resolves no `mns:` id and
   `unwrap_or_default()` drops it; `save` then omits the slot. Every
   placed dragon_arena trial spawner read back the template placeholder
   `{spawn_data: {entity: {}}, id: "minecraft:trial_spawner"}` with no
   config. Discriminator, same live game (probe-trial-be-slice3.log):
   merging `normal_config:"minecraft:trial_chamber/breeze/normal"`
   persisted, merging `normal_config:"mns:dragon_arena/normal"` vanished,
   merging an inline compound persisted. **Port fix:**
   `tools/apply_patches.py` patch 3 replaces every string
   `normal_config`/`ominous_config` in rule edit data (48 references
   across the two arena lists) with the inline contents of its carried
   registry file (`data/mns/trial_spawner/<path>.json`); the pin's inline
   decode (`trial_spawner.rs:540-543`) keeps them, and `data get block`
   then shows the config compound. Red first: `TRIAL CHECK:FAIL … 48
   trial config references` exit 1 (`trial-patch-red.log`); green after.
   Bumped 0.1.1 → 0.1.2. Semantic difference: the saved BE carries the
   config inline instead of by registry reference (the pin has no route
   for a mod-namespaced reference); every gameplay value is the carried
   config's. A user sees dragon/large arena trial spawners running their
   authored waves instead of the vanilla default config. Worth an
   upstream report (the pin should load trial configs from the data
   overlay); not filed — the orchestrator files upstream reports.

5. **`mns:mega_fortress` could not place at the pin** (slice 6, measured
   in game). The jar's definition carries jigsaw `size` (depth) **128**,
   the moogs library's own widened bound, and the carry mapped the type
   to `minecraft:jigsaw` keeping it. The pin decode bounds depth to
   `0..=20` (`jigsaw_reach_in_range`, vanilla `JigsawStructure`'s codec
   bound; `crates/horizon-world/src/worldgen/structure/start.rs`) and
   decodes anything outside to `StructureKind::Unsupported`, so
   `generate` returns None before the piece-limited assembler runs:
   `/place structure mns:mega_fortress` answered `Failed to place
   structure` at all 13 probed chunks (requested y 19/64/80; 0 blocks
   placed; `evidence/mns/repin-11cd443/probe-mega2-slice6.log`).
   **Port fix:** `tools/apply_patches.py` patch 4 caps any carried
   jigsaw depth above 20 at 20 (the betterfortresses precedent: jar
   46 -> 20). Red first: `DEPTH CHECK:FAIL ... mega_fortress.json
   size=128` exit 1 (`depth-patch-red.log`); green after. Bumped
   0.1.2 -> 0.1.3. Semantic difference: the fortress layout is shallower
   (depth-20 assembler bound) than the jar's depth-128 one; start piece,
   pools, processors and the 128-block max distance are unchanged, and
   the placed fortress still carries 4,885 red_nether_bricks in the
   radius-48 box (slice-6 leg M). Worth an upstream report (the pin's
   piece-limited decode could accept the library depth the assembler
   itself honours); not filed, the orchestrator files upstream reports.
6. **`mns:very_small_nether_brick` placed the blackstone ruin** (slice 19,
   measured in the jar). The jar's structure declares
   `start_pool: mns:very_small_blackstone_start_pool` (selecting
   `1_21_0/ruins/very_small_blackstone_1`), while the jar also ships
   `mns:very_small_nether_brick_start_pool` -> `very_small_nether_brick_1`
   (a coherent 3x4x3 nether-brick ruin: 3 cracked_nether_bricks, first
   [1,1,0]) referenced by **no** structure in the jar (grep over every
   jar JSON: only the pool file itself). Every sibling follows 1:1 naming
   (`very_small_blackstone` -> blackstone_1, `very_small_nether_brick_2`
   -> nether_brick_2, ...), so the wiring is an upstream copy-paste
   defect, not reuse; the carry replicated it faithfully
   (`evidence/mns/repin-11cd443/derivation-slice19.txt`). A user placing
   `mns:very_small_nether_brick` in the Java mod (or in 0.1.3) got the
   blackstone_1 ruin, and the nether_brick_1 template could never place.
   **Port fix:** `tools/apply_patches.py` patch 5 sets the structure's
   `start_pool` to `mns:very_small_nether_brick_start_pool`. Red first:
   `POOL CHECK:FAIL … very_small_nether_brick.json
   start_pool=mns:very_small_blackstone_start_pool` exit 1
   (`pool-patch-red.log`); green after (`pool-patch-green.log`). Bumped
   0.1.3 -> 0.1.4. Staying compatible where cheap: the blackstone ruin
   still places under its own id `mns:very_small_blackstone` (slice-19
   leg AX, exact 3), so no content is lost — only the misnamed alias is
   corrected. Worth an upstream report (one-line jar data fix);
   not filed, the orchestrator files upstream reports.

## The port (files)

| file | role |
|---|---|
| `horizon-mod.toml`, `Cargo.toml` | flat native package, pin `11cd443`, version 0.1.4 |
| `src/runtime.rs` | pure classification routes, 1.65× spacing rule, status readout; 6 unit tests |
| `src/lib.rs` | the one `impl Hooks`: `/mns`, `/mns status` |
| `data/mns/…`, `assets/mns/…` | the carry (796 files) + chain patch |
| `LICENSE`, `LICENSE-NOTICE.md` | LGPL-3.0-only attribution (package carries both) |
| `tools/inventory.py` | jar census → evidence `inventory.json` |
| `tools/apply_patches.py --check` | chain rename + spawner id-restore rule + trial-config inlining + jigsaw depth cap 20 + very_small_nether_brick start-pool rewire (each red→green above) |
| `tools/verify_content.py` | jar-vs-carried fidelity: types, 1.65× sets, pool locations, processor census, palette ids vs 26.3 tables, chain absence, jar hash |
| `tools/check.sh` | the ladder in one lease (below) |
| `tools/e2e.sh` | the in-game leg (below) |
| `carry-report.json`, `check.json` | the carry tool's own verdicts, as shipped evidence |

Toolchain: `horizon-port-pack` + `cargo-horizon-mod` built from the pin
checkout (`cargo build --locked -p horizon-port-pack-cli -p cargo-horizon-mod`,
`CARGO_INCREMENTAL=0`, `CARGO_TARGET_DIR=ports/mns/target/carry-tool`) through
`build-slot.sh` with **`BUILD_LOCAL=1` scoped to that compile step** (the
betterstrongholds precedent: forwarded compile output does not pull the
binaries back). `horizon-port-pack check` → **"Partly. 34 loot tables, 750
worldgen files port; not 1 structure processor written in Java"** (exit 0,
`evidence/mns/check-cli.txt`). The carry (796 files, `carry-report.json`):
262 types mapped, 34 loot upgraded, `unsupported: {}`, `rules_lost:
{when_replacing: 1}`, `processors_dropped: {equip_armor_stand_processor: 1}`,
all other moogs processors carried. The ladder's package steps also ran
`BUILD_LOCAL=1`-scoped (slot-leased, local) because the remote runner could
not resolve the port-relative script path (exit 127 measured) — every other
step (unit/clippy/fmt, e2e legs) ran through the slot registry normally.

Skills: superpowers/using-superpowers, writing-plans, test-driven-development, systematic-debugging, verification-before-completion; BeautifulRust/rust-best-practices

## Verification

### TDD (runtime classification)

RED first (`evidence/mns/repin-11cd443/sdk-test-red.log`): 4 failed / 2
passed against stubs — `every_jar_structure_type_takes_the_jigsaw_carry_route`,
`the_five_library_processors_the_carry_maps_are_carried`,
`spacing_scales_by_165_half_up_like_the_carry` (116≠191),
`the_status_readout_names_the_counts_and_the_blocked_processor`. GREEN after:
**6 passed** (`sdk-test.log`).

### Ladder (`tools/check.sh`, one slot lease, `evidence/mns/repin-11cd443/sdk-test.log`)

| step | result |
|---|---|
| `cargo test --offline` | 6 passed, 0 failed |
| `cargo clippy --offline --all-targets -- -D warnings` | clean |
| `cargo fmt --check` | clean |
| `cargo horizon-mod build` ×2 | byte-identical: `e711862a…e97f` |
| `cargo horizon-mod check` | exit 0 — native-mod, `native-1/11cd4438…/e59da909…`, for 26.3, 3,928,285 B, 803 entries |
| `cargo horizon-mod fits --build 11cd4438…` | `11cd443  made for` |
| `tools/apply_patches.py --check` | `CHAIN CHECK:PASS` |
| `tools/verify_content.py` | `VERIFY:PASS structures=52 sets=42 pools=168 processors={horizon:pillar: 9, horizon:spawner_mobs: 11, minecraft:rule: 4} templates=476 loot=34` |

### In game (`tools/e2e.sh` via `launcher-game.sh build mns`; evidence `evidence/mns/repin-11cd443/`)

Headless, seed 20261105, creative Overworld. Thresholds derived from the
templates (`inventory.json` signature counts): shrine's `1_21_0/shrine.nbt`
holds 10 `gold_block` → assert ≥5; sword's holds 79 `gilded_blackstone` →
assert ≥20; small_arena's middle piece holds 8 `deepslate_brick_stairs` →
assert ≥8. `/place` replies with the requested position, but the moogs
piece-limited assembler moves starts onto the highest land (measured:
sword's template lands at y≈94 for a request at y=64 — the anchor-depth
lesson), so each count scans the anchor height and anchor+32, before and
after, at land sites (x=16 shrine — x=0 is water and the shrine's own start
check refuses it; x=128 sword; x=−128 small_arena).

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — gold_block 0→**10**, gilded_blackstone 0→**79** (exact template counts), deepslate_brick_stairs 0→**190**; `/mns status` → `mns: 52 structures on the minecraft:jigsaw carry route, 42 sets, 168 pools, 12 processor lists, 476 templates, 34 loot tables` + the blocked line; control phase: `There is no structure with type "mns:shrine"`, gold 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `FAIL: the engine did not place mns:shrine: There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — `FAIL: SELFTEST: mns:shrine is in the box, so the assertion is alive` |

No screenshot was taken (headless legs; no visual claim). Gates:
`check-e2e-logs.py mns --strict` → `logs=3 ok=3 missing-exit=0 bad-exit=0`
(the `mns` form; `mns-e2e` finds no directory), exit 0.

### Coverage

| family | status | proof |
|---|---|---|
| shrine, sword, small_arena structures | tested | in-game legs above (exact signature counts) |
| warped_house, copper_tower, mega_fortress structures | tested | in-game legs K/L/M (slice-6 section): warped_planks 0→**78** (exact), mud_bricks 0→**111** (exact), red_nether_bricks 0→**4,885** with red triggers 0 and derived-square spawner in the pillars_armored union; 9 of 52 structures placed in game at slice 6 |
| giant_skull, nether_wart_farm, train structures | tested | in-game legs N/O/P (slice-7 section): nether_wart_block 0→**70**, nether_wart 0→**63**, gilded_blackstone 0→**102** (all exact template counts; thresholds ≥35/≥31/≥51), polled `ctl block` signature readbacks at 2167 64 -1 / 2555 68 61 / 2808 80 8; unmodded control refuses all three ids with counts 0; 12 of 52 structures placed in game |
| grave_yard, medium_crimson_fungus, sandy_skull structures | tested | in-game legs Q/R/S (slice-8 section): soul_soil 0->**91**, nether_wart_block 0->**166**, sandstone 0->**290** (all exact template counts; thresholds >=45/>=83/>=145), polled `ctl block` signature readbacks at 3453 63 64 / 3707 75 1 / 4538 73 1; unmodded control refuses all three ids with counts 0; 15 of 52 structures placed in game |
| medium_crimson_fungus_2, medium_warped_fungus, crimson_forge structures | tested | in-game legs T/U/V (slice-9 section): nether_wart_block 0->**120**, warped_wart_block 0->**179**, polished_granite 0->**188** (all exact template counts; thresholds >=60/>=89/>=94), polled `ctl block` signature readbacks at 4671 76 -2 / 4668 75 63 / 5371 76 -1; unmodded control refuses all three ids with counts 0; 18 of 52 structures placed in game |
| medium_warped_fungus_2, warped_pool, soul_fire structures | tested | in-game legs W/X/Y (slice-10 section): warped_wart_block 0->**116** (medium_warped_fungus_2 exact), warped_pool warped_wart_block 0->**68** (42 start + 26 lower side piece) and warped_nylium 0->**77** (39+38; the >=60 assert proves the side piece attached), deepslate_brick_slab 0->**92** (exact); thresholds >=58/>=21/>=46, polled `ctl block` signature readbacks at 7359 73 2 / 7610 72 63 / 8381 81 -128; unmodded control refuses all three ids with counts 0; 21 of 52 structures placed in game |
| medium_warped_well, medium_crimson_well, smoking_shrine structures | tested | in-game legs Z/AA/AB (slice-11 section): warped_slab 0->**36** (medium_warped_well exact, lower-piece barrel 1), crimson_slab 0->**36** (medium_crimson_well exact, barrel 1), polished_blackstone_brick_slab 0->**55** (smoking_shrine exact); thresholds >=18/>=18/>=27, polled `ctl block` signature readbacks at 9725 73 0 / 9213 69 -1 / 9980 70 0; unmodded control refuses all three ids with counts 0; 24 of 52 structures placed in game |
| crimson_lava_well, warped_dome, large_blackstone_walls structures | tested | in-game legs AC/AD/AE (slice-12 section): polished_granite_slab 0->**32**, warped_slab 0->**192**, cracked_polished_blackstone_bricks 0->**61** (all exact template counts; thresholds >=16/>=96/>=30), polled `ctl block` signature readbacks at 10750 75 -64 / 11261 74 -64 / 10487 67 129; unmodded control refuses all three ids with counts 0; 27 of 52 structures placed in game |
| circle_nether_brick, large_nether_brick, lava_pool structures | tested | in-game legs AF/AG/AH (slice-13 section): cracked_nether_bricks 0->**39** (circle), cracked_nether_bricks 0->**33** (large), nether_bricks 0->**80** (lava_pool) (all exact template counts; thresholds >=19/>=16/>=40), polled `ctl block` signature readbacks at 13816 70 63 / 13694 64 -130 / 14202 68 -128; unmodded control refuses all three ids with counts 0; 30 of 52 structures placed in game |
| circle_blackstone, small_nether_brick, ruined_portal structures | tested | in-game legs AI/AJ/AK (slice-14 section): polished_blackstone_bricks 0->**22** (circle_blackstone), cracked_nether_bricks 0->**17** (small_nether_brick), deepslate_tile_slab 0->**19** (ruined_portal) (all exact template counts; thresholds >=11/>=8/>=9), polled `ctl block` signature readbacks at 17148 63 -64 / 17148 65 -60 / 16891 70 128; unmodded control refuses all three ids with counts 0; 33 of 52 structures placed in game |
| bridge_1, leafy_rubble, medium_blackstone structures | tested | in-game legs AL/AM/AN (slice-15 section): polished_blackstone_bricks 0->**24** (bridge_1), deepslate_tiles 0->**18** (leafy_rubble), polished_blackstone_bricks 0->**18** (medium_blackstone) (all exact template counts; thresholds >=12/>=9/>=9), polled `ctl block` signature readbacks at 18431 31 125 / 18301 65 61 / 18684 67 -61; unmodded control refuses all three ids with counts 0; 36 of 52 structures placed in game |
| bridge_2, bridge_3, large_blackstone_pillars structures | tested | in-game legs AO/AP/AQ (slice-16 section): polished_blackstone_bricks 0->**31** (bridge_2), polished_blackstone_bricks 0->**22** (bridge_3), cracked_polished_blackstone_bricks 0->**30** (large_blackstone_pillars) (all exact template counts; thresholds >=15/>=11/>=15), polled `ctl block` signature readbacks at 19199 31 -2 / 20223 31 61 / 19200 66 -62; unmodded control refuses all three ids with counts 0; 39 of 52 structures placed in game |
| bridge_4, bridge_5, bridge_6 structures | tested | in-game legs AR/AS/AT (slice-17 section): polished_blackstone_bricks 0->**23** (bridge_4), polished_blackstone_bricks 0->**35** (bridge_5), polished_blackstone_bricks 0->**11** (bridge_6) (all exact template counts; thresholds >=11/>=17/>=5), polled `ctl block` signature readbacks at 23103 31 124 / 22973 31 -1 / 22591 31 62; unmodded control refuses all three ids with counts 0; 42 of 52 structures placed in game |
| large_house_1, medium_house_2, nether_tower structures | tested | in-game legs AU/AV/AW (slice-18 section): polished_blackstone_bricks 0->**1336** (large_house_1 exact, probe-confirmed reachable — no clipping within the anchor scans), polished_blackstone_bricks 0->**113** (medium_house_2 exact), polished_blackstone 0->**1030** (nether_tower exact) (all exact template counts; thresholds >=668/>=56/>=515), polled `ctl block` signature readbacks at 24188 82 0 / 27262 80 -130 / 27130 74 63; unmodded control refuses all three ids with counts 0; 45 of 52 structures placed in game |
| very_small_blackstone, _2, _3, _4, very_small_nether_brick, _2, _3 structures | tested | in-game legs AX/AY/AZ/BA/BB/BC/BD (slice-19 section): polished_blackstone_bricks 0->**3**, polished_blackstone_brick_slab 0->**4**, cracked_polished_blackstone_bricks 0->**3**, cracked_polished_blackstone_bricks 0->**1**, cracked_nether_bricks 0->**3** (BB after patch 5), nether_bricks 0->**2**, cracked_nether_bricks 0->**3** (all exact template counts; thresholds >=2/>=2/>=2/>=1/>=2/>=1/>=2), TWO distinct polled `ctl block` readbacks per id (signature + second block); unmodded control refuses all seven ids with counts 0; **52 of 52 structures placed in game — sweep complete** |
| 42 structure sets (1.65×) | tested (static) | `verify_content.py` recomputes all 42 from the jar |
| `when_replacing` alternate spread | not ported | carry `rules_lost` ×1; preset off by default upstream |
| 168 pools / 307 versioned elements | tested (static) | every location resolves to a packaged template |
| 476 templates | tested (static + 3 in game) | palette ids vs 26.3 tables; chain patch red→green |
| spawner_randomizing ×11 processors | **tested** (small_arena in game) | all 8 placed small_arena spawners name `SpawnData` mobs in the carried union {zombified_piglin 5, magma_cube 3, skeleton 2} (slice-2 leg F); the id-restore rule (defect 3) is applied to all 11 lists and census-checked (`SPAWNER CHECK:PASS`, rule count 4→15) |
| pillar ×9 processors | **tested** (large_arena in game, disclosed shaft) | trigger replacement everywhere (`orange_stained_glass` after placement = 0 at the buried 768 site, before = 0) and a depth-35 randomizer column read cell-by-cell below a placed chiseled_deepslate sheet base in a carved shaft (slice-5 leg J); at the buried site itself the sheet lies 27 blocks under the surface with occluding stone directly below, so nothing grows there without the generation kernel carve (measured, slice-5 section) |
| pillars_armored processor list (mega_fortress pools) | **tested** (mega_fortress in game) | its down-pillar replaced every trigger in the search box (`red_stained_glass` after placement = 0; start template carries 853) and its spawner_mobs assigned all 11 grid spawners union mobs {wither_skeleton, blaze, skeleton}, incl. the derived-square start spawner at 1787 49 -5 = skeleton (slice-6 leg M) |
| trial_spawner ×2, vault ×2 processors | **tested** (dragon_arena + large_arena in game) | all 3 placed dragon_arena trial spawners carry the inline dragon configs (normal fingerprint: loot `mns:spawners/dragon_arena/trial_reward_key` + `simultaneous_mobs: 3.0f`; ominous: `trial_reward_key_ominous` + `4.0f`); vaults read back `config.loot_table` `mns:vaults/dragon_arena/main` ×2 and `main_ominous` ×1 (slice-3 leg H). All 4 placed large_arena trial spawners carry the inline large configs (normal fingerprint: loot `mns:spawners/large_arena/trial_reward_key` + `total_mobs: 7.0f` + no `simultaneous_mobs` field — the carried 2.0 is the pin default, omitted by its encoder, slice-4 leg I); vaults read back `mns:vaults/large_arena/main` ×4 (`main_ominous` ×0 in the placed pieces) |
| vanilla_loot_swap ×6 | not ported | no-op while its preset is off (jar default) |
| equip_armor_stand ×1 | **blocked(no-moogs-surface\|moogs_structures:equip_armor_stand_processor)** | carry `processors_dropped` ×1; symbol absent at the pin |
| 34 loot tables | **tested** (houses in game) | the `mns:medium_house` houses barrel (template [7,5,7]) rolled 8 stacks wholly inside the carried 24-item `mns:chests/houses` union (slice-2 leg G); the other 33 tables are carried in upgraded shapes and census-checked |
| 5 biome tags, 7 lang keys | carried | — |
| no_basalt/no_delta library tags | not ported | carry `outside/`; basalt-delta avoidance unexpressed |
| `spawn_overrides` (mega_fortress, warped_house) | not ported | engine ignores the field for mod structures |

### Slice 2 — spawner + loot readback (0.1.1)

**Expectations stated before playing** (from the carried data;
`tools/e2e.sh` header): `mns:small_arena_spawners`
(`data/mns/worldgen/processor_list/small_arena_spawners.json`) is one
`horizon:spawner_mobs` with weighted mobs zombified_piglin 5, magma_cube 3,
skeleton 2, fields max_nearby 4 / delays 250–900 / spawn_count 3 /
required_player_range 16 / spawn_range 4. The middle and front templates
carry 6 + 2 spawner block entities with placeholder
`SpawnData{entity:{}}`. The `mns:medium_house` template selected at 26.3
(`1_21_5/houses/medium_house_1`) holds a **barrel** at [7,5,7] with
`LootTable mns:chests/houses` and a chest at [10,6,7] with
`mns:chests/uncommon`; the houses table's union is 24 items (rolls
1 + uniform 3–4 + 1 + 1; the two `minecraft:empty` entries roll nothing).

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped to
that lease only — slice 1's precedent, the remote runner cannot resolve
the port-relative script path; every other step ran through the slot
registry normally): unit **6 passed**, clippy `-D warnings` clean, fmt
clean, package built twice byte-identical (**0.1.1, 3,929,572 B,
`defe074e…e80`**), `check` exit 0, `fits` → `11cd443  made for`,
`CHAIN CHECK:PASS` + `SPAWNER CHECK:PASS`, `VERIFY:PASS …
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} …`
(`evidence/mns/repin-11cd443/sdk-test-slice2.log`).

In game (launcher build at 11cd443, seed 20261105, headless, no
`BUILD_LOCAL`): the pre-fix package failed leg F exactly as defect 3
describes (8 placed spawners "not a block entity", natural cave_spider
fine — `slice2-spawner-prefix.log`). On 0.1.1:

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slice-1 legs green same run (shrine gold 0→**10**, sword gilded 0→**79**, arena stairs 0→**190**); F: spawner count before = **0**, all **8** placed arena spawners name `SpawnData` mobs in the union (skeleton, magma_cube ×2, zombified_piglin ×5; first match `-117 73 3 minecraft:skeleton`); G: chest/barrel counts before = **0/0** at 224,64,0 (256 and 320 refused `Failed to place structure`), houses barrel at `226 74 -2` reads `LootTable "mns:chests/houses"`, interact+`ctl container` rolled **8 stacks** (diamond_shovel 1, leather 1, snout_armor_trim_smithing_template 1, leather 1, golden_axe 1, crimson_roots 1, crimson_roots 2, crying_obsidian 1) wholly inside the 24-item union; in-script unmodded control refuses shrine/small_arena/medium_house with 0 placed |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inverts F: `SELFTEST: spawner at -117 73 3 minecraft:skeleton is in the expected union, so the assertion is alive` |

Harness facts worth keeping: the houses container is a **barrel**, not a
chest (search both); its template neighbours are mostly solid, so the
interact loop only stands where `ctl block` proves the feet/head cells
are air (the winning offset was `0 0 2`; naive tp into the house leaves
the player ~8 blocks away and `interact` refuses out-of-reach).
`ctl hello` still prints release `0.1.0` on the modded game while the
exported package is 0.1.1 (`~/.cache/horizon-e2e/11cd443/mns/horizon-native-mods/mns/horizon-mod.toml`);
the in-game behaviour (legs F/G) is the evidence the 0.1.1 bytes ran.
No screenshot was taken (headless legs; no visual claim). Gates:
`check-slice.py mns --strict` and `check-e2e-logs.py mns --strict`
(the `mns` form) — see the slice report for the exits.

### Slice 3 — trial-spawner/vault BE readback (0.1.2)

**Expectations stated before playing** (from the carried data;
`tools/e2e.sh` header): `mns:dragon_arena_pillars`
(`data/mns/worldgen/processor_list/dragon_arena_pillars.json`) carries
`minecraft:rule` + `horizon:edit` processors setting trial-spawner
`normal_config`/`ominous_config` from `mns:dragon_arena/normal` /
`mns:dragon_arena/ominous` (carried files
`data/mns/trial_spawner/dragon_arena/{normal,ominous}.json`: normal
simultaneous 3.0, total 10.0, ticks 40, potentials wither_skeleton 6 /
blaze 3 / magma_cube(Size 2) 2, loot eject
`mns:spawners/dragon_arena/trial_reward_key`; ominous simultaneous 4.0,
total 14.0, ticks 30, loot `.../trial_reward_key_ominous`) and vault
`config.loot_table` `mns:vaults/dragon_arena/main` (normal, key
`trial_key`) / `main_ominous` (ominous key) for every
facing/ominous/state combination. Templates selected at 26.3: `head`
(start pool) holds 1 trial spawner ([42,2,22], placeholder BE), `r1`
holds 1, `c2` holds 1 trial + 3 vaults (2 normal with
`loot_table .../main`, 1 ominous with `.../main_ominous`, already in the
template BEs). Measured first run on 0.1.1: the processor ran (dragon
spawner_mobs assigned mobs) but every placed trial spawner kept the
placeholder with no config — defect 4 above; the in-game probe then
proved the pin drops mod string config ids while inline compounds
persist, and patch 3 inlines the configs. The brief's literal
"must name `mns:dragon_arena/normal`" is therefore asserted as the
inline fingerprint that only the carried dragon normal config carries
(loot eject id + `simultaneous_mobs: 3.0f`); the id string itself
cannot survive the pin loader (defect 4).

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped to
that lease only — slices 1/2 precedent, the remote runner cannot
resolve the port-relative script path; the launcher build used the same
scoped lease after one forwarded attempt exited 127; every e2e leg ran
through `build-slot.sh` with `BUILD_LOCAL` unset): unit **6 passed**,
clippy `-D warnings` clean, fmt clean, package built twice
byte-identical (**0.1.2, 3,932,042 B, `cf96c3a9…e6b2`**), `check` exit
0, `fits` → `11cd443  made for`, `CHAIN CHECK:PASS` +
`SPAWNER CHECK:PASS` + `TRIAL CHECK:PASS`, `VERIFY:PASS …
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} …`
(`evidence/mns/repin-11cd443/sdk-test-slice3b.log`).

In game (launcher build at 11cd443 with the 0.1.2 package, seed
20261105, headless):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slice-1/2 legs green same run (shrine gold 0→**10**, sword gilded 0→**79**, arena stairs 0→**190**, 8 arena spawners in union, houses barrel in union); **H**: dragon site before trial=**0** vault=**0** (512,64,0 accepted first try), all **3** placed trial spawners (511 33 -19, 530 34 -68, 547 35 -13) read back inline normal_config fingerprinting the carried dragon normal (e.g. `511, 33, -19 ... normal_config: {spawn_potentials: [{...wither_skeleton...weight: 6}, {...blaze...3}, {...magma_cube Size:2...2}], loot_tables_to_eject: [{data: "mns:spawners/dragon_arena/trial_reward_key", weight: 1}], simultaneous_mobs: 3.0f, total_mobs: 10.0f}`) and ominous (`...trial_reward_key_ominous... simultaneous_mobs: 4.0f, total_mobs: 14.0f`, 3 matches); vaults read back `config.loot_table "mns:vaults/dragon_arena/main"` ×2 (522 34 -60, 522 35 -59) and `"mns:vaults/dragon_arena/main_ominous"` ×1 (523 37 -59) via parsed `data get block … config` / `config.loot_table`; in-script unmodded control refuses dragon_arena with trial/vault counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inverts H: `SELFTEST: trial_spawner at 511 33 -19 carries the inline dragon normal_config (loot mns:spawners/dragon_arena/trial_reward_key, simultaneous_mobs: 3.0f), so the assertion is alive` |

Harness facts: the dragon site's pieces land at y≈31–37 for a y=64
request (structure `start_height` absolute 31), so the readback searches
the anchor, +16/+32 and a ±64 grid; one 384×192 forceload area exceeds
the 256-chunk cap, so it is loaded in two calls. `ctl hello` still
prints release `0.1.0`. No screenshot was taken (headless legs; no
visual claim).

### Slice 4 — large_arena trial-spawner/vault readback (0.1.2 unchanged, evidence only)

**Expectations stated before playing** (from the carried data;
`tools/e2e.sh` header): `mns:large_arena_pillars`
(`data/mns/worldgen/processor_list/large_arena_pillars.json`) carries
the same `minecraft:rule` + `horizon:edit` family as slice 3, with
patch 3 inlined (confirmed in the shipped zip before playing:
0 string `normal_config`/`ominous_config` refs remain; inline
simultaneous 2.0/3.0 and total 7.0/10.0 present, vault ids
`mns:vaults/large_arena/main` + `main_ominous`). Carried configs
`data/mns/trial_spawner/large_arena/{normal,ominous}.json`: normal
simultaneous 2.0, total 7.0, ticks 40, potentials wither_skeleton 3 /
skeleton 2, loot eject `mns:spawners/large_arena/trial_reward_key`;
ominous simultaneous 3.0, total 10.0, ticks 30, loot
`.../trial_reward_key_ominous`. Templates selected at 26.3 (measured
in the .nbt palettes): start `r1` (`1_21_9`) holds 2 vaults, `l1`
(`1_21_9`) 1 trial spawner + 2 vaults, `l2` (`1_21_0`) 1 trial
spawner, `r2` (`1_21_0`) 2 trial spawners.

**Measured deviation from the brief's literal expectation:** the
first leg-I run read back loot + `total_mobs: 7.0f` on all 4 placed
large trial spawners but no `simultaneous_mobs: 2.0f` field
(`slice4-large-prefix.log`, slices 1–3 legs green in the same run).
Root cause is the pin encoder, not the package: the pin's
`TrialConfig` default `simultaneous_mobs` is exactly 2.0
(`crates/horizon-client-render/src/chunk/block_entity.rs:475` at
the pin) and `TrialConfigExt::encode` omits fields equal to the
default (`crates/horizon-client/src/mobs/trial_spawner.rs:106-127`),
so the carried 2.0 (also ticks 40 and the added-per-player 1.0/2.0)
decodes to 2.0 but never encodes — the same class as slice 3's
string-id deviation. The assertion therefore fingerprints loot +
`total_mobs: 7.0f` (default 6.0, hence encoded) + no
`simultaneous_mobs` field in the one `normal_config` readback;
absence is fail-capable (any non-2.0 simultaneous value would
encode and fail, and loot/total separate it from the vanilla
default config). No package change: patch 3 already inlines the
large list correctly, so **0.1.2 is unchanged** (sha256
`cf96c3a9…e6b2` before and after the ladder rebuild).

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1`
scoped to that lease only, plus the launcher-game rebuild lease —
slices 1–3 precedent for the port-relative script path; every e2e
leg ran through `build-slot.sh` with `BUILD_LOCAL` unset): unit
**6 passed**, clippy `-D warnings` clean, fmt clean, package built
twice byte-identical (**0.1.2, 3,932,042 B, `cf96c3a9…e6b2`**),
`check` exit 0, `fits` → `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL CHECK:PASS`, `VERIFY:PASS …
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} …`
(`evidence/mns/repin-11cd443/sdk-test-slice4.log`,
`launcher-build-slice4.log`; the launcher rebuild reproduced the
same native build tag `03a54c25`).

In game (launcher build at 11cd443 with the 0.1.2 package, seed
20261105, headless):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slice-1/2/3 legs green same run (shrine gold 0→**10**, sword gilded 0→**79**, arena stairs 0→**190**, 8 arena spawners in union, houses barrel in union, dragon trial ×3 + vaults main ×2/main_ominous ×1); **I**: large site before trial=**0** vault=**0** (768,64,0 first candidate accepted), all **4** placed large trial spawners (733 38 24, 733 38 7, 738 58 6, 763 57 21) read back inline normal_config fingerprinting the carried large normal (e.g. `733, 38, 24 … normal_config: {spawn_potentials: [{…wither_skeleton…weight: 3}, {…skeleton…2}], loot_tables_to_eject: [{data: "mns:spawners/large_arena/trial_reward_key", weight: 1}], total_mobs: 7.0f}` — no simultaneous field, the carried 2.0 pin default) and ominous (`...trial_reward_key_ominous... simultaneous_mobs: 3.0f, total_mobs: 10.0f`, 4 matches); vaults read back `config.loot_table "mns:vaults/large_arena/main"` ×4 (first `755, 40, -13 … config: {key_item: {count: 1, id: "minecraft:trial_key"}, loot_table: "mns:vaults/large_arena/main"}`, parsed `config.loot_table` likewise), `main_ominous` ×0 in the placed pieces; in-script unmodded control refuses large_arena with trial/vault counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inverts I: `SELFTEST: trial_spawner at 733 38 24 carries the inline large normal_config (loot mns:spawners/large_arena/trial_reward_key, total_mobs: 7.0f, simultaneous_mobs field absent = carried 2.0 pin default), so the assertion is alive` |

Harness facts: the large site's pieces land at y≈38–58 for a y=64
request (structure `start_height` absolute 35, piece height 47), so
the readback searches the anchor, +16/+32 and a ±64 grid; the new
forceload area (736..1088) is loaded in two calls under the
256-chunk cap. `ctl hello` still prints release `0.1.0`. No
screenshot was taken (headless legs; no visual claim).

### Slice 5 — pillar-processor in-game readback (0.1.2 unchanged, evidence only)

**Expectations stated before playing** (from the carried data;
`tools/e2e.sh` header): `mns:large_arena_pillars`
(`data/mns/worldgen/processor_list/large_arena_pillars.json`) processor 0
is `horizon:pillar`: direction down, `pillar_length` 128,
`original_replaced_block` `minecraft:chiseled_deepslate`, trigger
`minecraft:orange_stained_glass` → replacement `minecraft:deepslate`,
and a `pillar_state_randomizer` (default `minecraft:deepslate`;
`minecraft:magma_block` probability 0.35 at `max_y` 32;
`minecraft:cobbled_deepslate` 0.2). At the pin
(`crates/horizon-world/src/worldgen/structure/processor/pillars.rs`,
`Pillar::process:325-385`) a trigger cell becomes the original block
and a column of randomizer states fills downward through
non-occluding world blocks to the first land within 128. Measured in
every template the 26.3 `large_arena` pools select (r1/l1 `1_21_9`,
l2/r2 `1_21_0`, l3/r3 `1_21_9`), **all** orange triggers sit at
template y=0 (1179/1179/573/573/515/515 cells), so the cells below a
trigger are outside the template; the cell above a trigger is a floor
block (r1: deepslate_bricks 612, deepslate_tiles 437, cracked 89,
deepslate 40, stairs 1). The structure's `start_height` is absolute
35, so the sheet lands at world y=35 (confirmed in game: vaults at
y=40 = 35+5, trials at y=38/57–58 = 35+template_y).

**Measured deviation 1 — the sheet is buried at the slice-4 site.**
Probe 2 (`evidence/mns/repin-11cd443/probe-pillar2-slice5.log`, grid
scan at y=35) finds the sheet over x≈720–772, z≈−14…46 with a
deepslate_bricks floor above sampled cells — and occluding natural
stone/ore directly below every sampled sheet cell: the terrain
surface at 768,0 is ~62, so the sheet sits ~27 blocks underground.
The processor correctly grows nothing there. Natural generation's
enhanced-terrain kernel carve clears below the piece before
placement (`enhanced_terrain.rs`); a live `/place` does not run it.

**Measured deviation 2 — the shaft must include the trigger cell.**
With a shaft carved only below the sheet (y0..34), the column still
did not grow (depth 0, `slice5-pillar-prefix3.log`). Root cause in
the pin code: `first_land_y` starts **at** the trigger cell, whose
pre-placement world block is natural stone, so terrain_y = 35 and
the fill loop breaks at the first cell below the trigger
(`pillars.rs:347-362`). Carving y35 as well (the generation kernel
carve clears the piece volume too) lets `first_land_y` scan to the
land at y=−1 and the column fills y34..y0. This is a harness
preparation gap for the live `/place` route, not a package or pin
defect: the trigger replacement itself ran everywhere (orange after
placement = 0). No package change: **0.1.2 unchanged**
(sha256 `cf96c3a9…e6b2` before and after).

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1`
scoped to that lease only, plus the launcher-game rebuild lease —
slices 1–4 precedent for the port-relative script path; every e2e
leg ran through `build-slot.sh` with `BUILD_LOCAL` unset): unit
**6 passed**, clippy `-D warnings` clean, fmt clean, package built
twice byte-identical (**0.1.2, 3,932,042 B, `cf96c3a9…e6b2`**),
`check` exit 0, `fits` → `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL CHECK:PASS`, `VERIFY:PASS …
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} …`
(`evidence/mns/repin-11cd443/sdk-test-slice5.log`,
`launcher-build-slice5.log`; the launcher rebuild reproduced the
same native build tag `03a54c25`).

In game (launcher build at 11cd443 with the 0.1.2 package, seed
20261105, headless):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slice-1/2/3/4 legs green same run (shrine gold 0→**10**, sword gilded 0→**79**, arena stairs 0→**190**, 8 arena spawners in union, houses barrel in union, dragon trial ×3 + vaults main ×2/main_ominous ×1, large trial ×4 + vaults main ×4); **J**: large site before chiseled_deepslate=**0** orange_stained_glass=**0** (768,64,0 first candidate accepted); shaft at 724,40 carved y0..35 (trigger cell before carve reads `minecraft:stone`, land at y=−1 reads `minecraft:deepslate`); after placement orange=**0** and the shaft column under base `724 35 40 minecraft:chiseled_deepslate` (above=`minecraft:deepslate_bricks`) reads cell-by-cell `724 34 40 minecraft:deepslate`, `724 33 40 minecraft:deepslate`, `724 32 40 minecraft:magma_block` (magma only at y≤32, as carried), … `724 1 40 minecraft:cobbled_deepslate`, `724 0 40 minecraft:magma_block` — **depth 35, 13 deepslate cells**, terminator `724 -1 40 minecraft:deepslate` (the untouched land); in-script unmodded control refuses large_arena with chiseled_deepslate=**0** orange_stained_glass=**0** |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inverts J: `SELFTEST: pillar base at 724 35 40 grows a depth-35 randomizer column (13 minecraft:deepslate cells, first 724 34 40 minecraft:deepslate, last 724 0 40 minecraft:magma_block) below the placed mns:large_arena, so the assertion is alive` |

Prefix runs kept as evidence: `slice5-pillar-prefix.log` (generic
candidate scan missed the buried sheet), `slice5-pillar-prefix2.log`
(same, after adding y=35 search centres), `slice5-pillar-prefix3.log`
(shaft carved below the sheet only — depth 0, the first_land_y
trigger-cell root cause above). Probe logs:
`probe-pillar-slice5.log`, `probe-pillar2-slice5.log` (sheet grid +
columns; the buried-site measurement). No screenshot was taken
(headless legs; no visual claim).

### Slice 6 — remaining-structure placement sweep, first three (0.1.3, depth-cap fix)

**Picks (measured equivalents stated):** the brief expected
`mega_fortress` / `warped_house` / one `pillars_armored` arena.
Measured in the carried data, `mns:pillars_armored` is not a structure:
it is a processor list, and its only pools are inside `mega_fortress`
(start pool + mega_crossing_east + roofed forks, grep over every pool's
`processors` field). Leg M therefore proves `mega_fortress` *with* its
pillars_armored processor, and the third leg is `mns:copper_tower`, a
single-template size-1 structure picked because its exact template
signature (111 mud_bricks) makes the threshold deterministic — the
brief's "measured equivalents acceptable".

**Expectations stated before playing** (from the templates;
`tools/e2e.sh` header, slice-6 section): warped_house — all 6 selected
variants hold exactly **78 warped_planks** (first [4,0,5]); assert
0 -> >=39. copper_tower — its single template holds exactly **111
mud_bricks** (first [2,0,11]); assert 0 -> >=55. mega_fortress — start
template (1_21_9 mega_crossing_center_1, 43x48x43, processors
pillars_armored) holds **3163 red_nether_bricks**, **853
red_stained_glass** triggers and **4 spawners** at template y=30,
offsets -5/+5 from centre (21,21); start_height absolute 19
(`fixed_height`), so the spawner square lands at anchor_y-15 on the
anchor +/-5 cells under any rotation. Assert red_nether_bricks
0 -> >=500 (radius 48 at y19/+16/+32), red_stained_glass after = 0,
and a derived-square spawner naming a mob in the pillars_armored union
{wither_skeleton, blaze, skeleton}
(`data/mns/worldgen/processor_list/pillars_armored.json`).

**Measured carry defect (defect 5 above):** mega_fortress refused
`/place` at 13 probed chunks on 0.1.2 (probe-mega2-slice6.log, 0 blocks
placed): jar depth 128 decodes Unsupported at the pin
(`jigsaw_reach_in_range`, depth bound 0..=20). Patch 4 caps depth at
20 (betterfortresses precedent); red `DEPTH CHECK:FAIL` (exit 1,
`depth-patch-red.log`) -> green. Bumped 0.1.2 -> 0.1.3.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only, plus the launcher-game rebuild lease, slices 1-5
precedent for the port-relative script path; every e2e leg ran through
`build-slot.sh` with `BUILD_LOCAL` unset): unit **6 passed**, clippy
`-D warnings` clean, fmt clean, package built twice byte-identical
(**0.1.3, 3,932,046 B, `e413bfe4...61a3`**), `check` exit 0, `fits` ->
`11cd443  made for`, `CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`,
`VERIFY:PASS ... processors={'horizon:pillar': 9,
'horizon:spawner_mobs': 11, 'minecraft:rule': 15} ...`
(`evidence/mns/repin-11cd443/sdk-test-slice6.log`,
`launcher-build-slice6.log`; launcher tag `97c15013`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-5 legs green same run (shrine gold 0->**10**, sword gilded 0->**79**, arena stairs 0->**190**, 8 arena spawners in union, houses barrel in union, dragon trial x3 + vaults main x2/main_ominous x1, large trial x4 + vaults main x4, pillar depth-35 column); **K**: warped site (1152,64 accepted after 1152,0/1216,0/1088,0 refused) before warped_planks=**0**, after **78**, polled `ctl block` at first signature position `1148 78 67` reads `minecraft:warped_planks`; **L**: copper site (1408,0 first candidate) before mud_bricks=**0**, after **111**, readback at `1405 64 -2` reads `minecraft:mud_bricks`; **M**: mega site (1792,0 first candidate) before red_nether_bricks=**0**, after **4,885** (y19; 4,883 at +16/+32), red_stained_glass after=**0**, derived-square cells all read `minecraft:spawner` by polled `ctl block`, first `1787 49 -5` SpawnData names `minecraft:skeleton`, grid spawners **11** all in the pillars_armored union; in-script unmodded control refuses warped_house/copper_tower/mega_fortress with counts 0 (derived mega cells read `minecraft:stone`) |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inverts M (inversion moved from J): `SELFTEST: the placed mns:mega_fortress at anchor 1792 64 0 carries 4885 red_nether_bricks with 0 red triggers left, and its derived-square spawner at 1787 49 -5 names minecraft:skeleton (grid union matches: 11), so the assertion is alive` |

Probe evidence kept: `probe-sweep-slice6-prefix.log` (0.1.2: warped 78
and copper 111 already exact; mega refused), `probe-mega2-slice6.log`
(13 chunks refused, 0 placed, the depth-cap measurement),
`probe-sweep-slice6.log` (0.1.3: all three place; mega counts and the
11 union spawners). Probe scripts: `tools/probe-sweep.sh`,
`tools/probe-mega2.sh`. No screenshot was taken (headless legs; no
visual claim). Placed-in-game coverage is now **9 of 52** structures.

### Slice 7 — remaining-structure placement sweep continued (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-7 section):
giant_skull — its single 26.3-selected template (`1_21_9/giant_skull`,
35x32x47, start-pool processors `mns:wither_skeleton_spawners`) holds
exactly **70 minecraft:nether_wart_block** (first [6,0,15]); assert
0 -> >=35. nether_wart_farm — its single template (`1_21_0/
nether_wart_farm`, 18x20x15, processors `minecraft:empty`) holds
exactly **63 minecraft:nether_wart** (first [0,1,6], plus 64 soul_sand);
assert 0 -> >=31. train — its single 26.3-selected template
(`1_21_9/train`, 37x13x18, processors `minecraft:empty`) holds exactly
**102 minecraft:gilded_blackstone** (first [10,0,17]); assert 0 -> >=51.

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs`), no `max_distance_from_center` key (pin default
80 horizontal / 4064 vertical, both in range 1..=128 / 1..=4064), and
single-element start pools of weight 1. No decode-bound defect of the
mega_fortress kind applies; all three place on the delivered 0.1.3
bytes, so **no package change** (sha256 `e413bfe4...61a3` before and
after; evidence-only slice, not a version).

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only — slices 1-6 precedent for the port-relative script
path; every e2e leg ran through `build-slot.sh` with `BUILD_LOCAL`
unset): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...` (`evidence/mns/repin-11cd443/
sdk-test-slice7.log`, `CHECK_EXIT:0`). No launcher rebuild was needed:
the launcher game in `~/.cache/horizon-e2e/11cd443/mns/` is the slice-6
build of these same 0.1.3 bytes, and the probes/e2e legs below ran on
it (`ctl hello` still prints release `0.1.0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl block`
readbacks):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-6 legs green same run (shrine gold 0->**10**, sword gilded 0->**79**, arena stairs 0->**190**, 8 arena spawners in union, houses barrel in union, dragon trial x3 + vaults main x2/main_ominous x1, large trial x4 + vaults main x4, pillar depth-35 column, warped 78, copper 111, mega 4,885 with 11 union spawners); **N**: giant site 2176,0 first candidate, before nether_wart_block=**0**, after **70**, readback at `2167 64 -1` = `minecraft:nether_wart_block`; **O**: farm candidate 2432,64 **skipped** (before nether_wart=**32** in the box), 2432,0/2496,0/2560,0 refused, 2560,64 accepted, before=**0**, after **63**, readback at `2555 68 61` = `minecraft:nether_wart`; **P**: train candidate 2752,0 **skipped** (before gilded_blackstone=**3**), 2816,0 accepted, before=**0**, after **102**, readback at `2808 80 8` = `minecraft:gilded_blackstone`; in-script unmodded control refuses giant_skull/nether_wart_farm/train with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from M to P (newest): `SELFTEST: the placed mns:train at anchor 2816 64 0 carries 102 gilded_blackstone (threshold 51, exact template 102), and its signature position 2808 80 8 reads minecraft:gilded_blackstone by ctl block, so the assertion is alive` |

Harness facts: the before>0 skips are the candidate loop working as
designed (fresh sites are not guaranteed signature-free in a world
where natural structure generation has run: the probe world measured
before=3 for gilded at 2752,0 after two placements and before=0 there
in a fresh train-only world — `probe-sweep2-slice7.log` vs
`probe-train2-slice7.log`). Probe scripts kept: `tools/probe-sweep2.sh`
(`probe-sweep2-slice7.log`: giant 2176,0 -> 70, farm 2432,64 -> 63,
train 2752,0 -> 102 in that world order), `tools/probe-train2.sh`
(train site search). No screenshot was taken (headless legs; no visual
claim). Placed-in-game coverage is now **12 of 52** structures.

### Slice 8 — remaining-structure placement sweep 3 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-8 section):
grave_yard — its single template (`1_21_0/grave_yard`, 18x8x10,
start-pool processors `mns:wither_skeleton_spawners`) holds exactly
**91 minecraft:soul_soil** (first [0,0,2]); assert 0 -> >=45 (the
brief threshold). medium_crimson_fungus — its single 26.3-selected
template (`1_21_0/nature/medium_crimson_fungus_1`, 11x20x11,
processors `minecraft:empty`, land search lowest_land) holds exactly
**166 minecraft:nether_wart_block** (first [1,11,2]); assert 0 -> >=83.
sandy_skull — its single template (`1_21_0/sandy_skull`, 14x13x19,
processors `minecraft:empty`) holds exactly **290
minecraft:sandstone** (first [7,1,15]); assert 0 -> >=145 at a site
whose measured before count is 0 (sandstone is natural in deserts).

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), single-element start pools of weight 1.
No decode-bound defect applies; all three place on the delivered
0.1.3 bytes, so **no package change** (sha256 `e413bfe4...61a3`
before and after; evidence-only slice, not a version). The carried
templates are byte-identical to the jar entries (measured).

**Sandy_skull refusals diagnosed before the final harness**
(`probe-sweep3-slice8.log`, `probe-sandy-slice8.log`): the first
candidate list placed grave_yard and medium_crimson_fungus exactly
but sandy_skull refused at every before=0 site. The diagnosis probe
(the pin's liquid-top start check reads the chunk corner +7,+7
column, `start_checks.rs:157-166`) measured the chunk-centre column
top at each refused before=0 candidate: `minecraft:water@62` at
3968,0 / 4032,0 / 4160,0, `minecraft:ice@62` at 3904,0 / 4288,0, and
a `minecraft:snow` layer at 4096,0 / 4224,0 — all refused `/place`.
Desert candidates with natural sandstone (4032,64 before=1292,
4096,64 before=2759, 4352,0 before=467, ...) were skipped by the
before=0 rule, never placed. At **4544,0** (before=0 measured,
chunk-centre top `minecraft:snow@63`) sandy_skull placed with the
exact template count. The refusals are terrain/start-check facts,
not a carry defect: no pool, processor or template change was made.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only — slices 1-7 precedent for the port-relative
script path; every e2e/probe leg ran through `build-slot.sh` with
`BUILD_LOCAL` unset): unit **6 passed**, clippy `-D warnings` clean,
fmt clean, package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...` (`evidence/mns/repin-11cd443/
sdk-test-slice8.log`, `CHECK_EXIT:0`). No launcher rebuild was
needed: the launcher game in `~/.cache/horizon-e2e/11cd443/mns/` is
the slice-6 build of these same 0.1.3 bytes, and the probes/e2e legs
below ran on it (`ctl hello` still prints release `0.1.0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-7 legs green same run (shrine gold 0->**10**, sword gilded 0->**79**, arena stairs 0->**190**, 8 arena spawners in union, houses barrel in union, dragon trial x3 + vaults main x2/main_ominous x1, large trial x4 + vaults main x4, pillar depth-35 column, warped 78, copper 111, mega 4,885 with 11 union spawners, giant_skull 70, nether_wart_farm 63, train 102); **Q**: grave site 3456,64 first candidate, before soul_soil=**0**, after **91**, readback at `3453 63 64` = `minecraft:soul_soil`; **R**: fungus site 3712,0 first candidate, before nether_wart_block=**0**, after **166**, readback at `3707 75 1` = `minecraft:nether_wart_block`; **S**: sandy site 4544,0 first candidate, before sandstone=**0**, after **290**, readback at `4538 73 1` = `minecraft:sandstone`; in-script unmodded control refuses grave_yard/medium_crimson_fungus/sandy_skull with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from P to S (newest): `SELFTEST: the placed mns:sandy_skull at anchor 4544 64 0 carries 290 sandstone (threshold 145, exact template 290), and its signature position 4538 73 1 reads minecraft:sandstone by ctl block, so the assertion is alive` |

Harness facts: the first modded run failed in the harness itself
after placing grave_yard (`slice8-e2e-prefix.log`: legs A-P green,
Q generated, then `anchor: unbound variable` — the Q leg read
lowercase `$anchor` where `$ANCHOR` was set; fixed and rerun green).
Probe scripts kept: `tools/probe-sweep3.sh` (`probe-sweep3-slice8.log`:
grave 3456,64 -> 91, fungus 3712,0 -> 166, sandy no candidate
accepted), `tools/probe-sandy.sh` (`probe-sandy-slice8.log`: sandy
diagnosis grid, accepted 4544,0 -> 290). No screenshot was taken
(headless legs; no visual claim). Placed-in-game coverage is now
**15 of 52** structures.

### Slice 9 — remaining-structure placement sweep 4 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-9 section):
medium_crimson_fungus_2 — its single 26.3-selected template
(`1_21_0/nature/medium_crimson_fungus_2`, 12x17x10, start-pool
processors `minecraft:empty`) holds exactly **120
minecraft:nether_wart_block** (first [2,8,5]); assert 0 -> >=60.
medium_warped_fungus — its single template (`1_21_0/nature/
medium_warped_fungus_1`, 9x22x9, processors `minecraft:empty`) holds
exactly **179 minecraft:warped_wart_block** (first [0,11,3]); assert
0 -> >=89 (floor of half). crimson_forge — its single 26.3-selected
template (`1_21_5/crimson_forge`, 19x12x16, processors
`minecraft:empty`) holds exactly **188
minecraft:polished_granite** (first [0,0,1]); assert 0 -> >=94.

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1. No decode-bound defect applies; all three
place on the delivered 0.1.3 bytes, so **no package change** (sha256
`e413bfe4...61a3` before and after; evidence-only slice, not a
version). The carried templates are byte-identical to the shipped-zip
entries (measured: 5756/4960/10009 B, zip == port).

**Terrain diagnosis before the final harness**
(`probe-sweep4-slice9.log`, `probe-sweep4b-slice9.log`,
`probe-sweep4c-slice9.log`, `probe-sweep4d-slice9.log`): the first
probe placed medium_crimson_fungus_2 exactly (4672,0 -> 120) but
medium_warped_fungus at 4992,0 and crimson_forge at 5312,0 replied
`Generated` with 0 signature in the anchor/+16/+32 and +/-64 searches.
Probe 2's wide grid (dx -256..256, dz -128..128, tp y 0..128) found
crimson_forge exact 188 at 5312,0 only from tp y128 (the piece lands
y95..106 on ~96 terrain at 5312; nearest signature 5313 106 0), and
exact 188 at standard scans at the lower 5376,0 site (nearest
5379 75 2). For medium_warped_fungus the wide grid found nothing at
4992,0/5056,0 (surface ~110, e.g. snow_block@110 at 4992), while the
same structure at the low known chunk 3712,0 placed exact (179
warped_wart_block + 38 warped_hyphae) and at the low east site
4672,64 (centre-top `minecraft:snow@69`) also exact 179. Conclusion:
the high-site failures are terrain/land-search placement facts (the
pin's lowest-land search is over the noise column, `land_in` in
`piece_limited.rs`), not a carry defect — the identical delivered
bytes place exact at low sites. No pool, processor or template change
was made; the final harness uses the low sites 4672,0 / 4672,64 /
5376,0.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only — slices 1-8 precedent for the port-relative
script path; every probe/e2e leg ran through `build-slot.sh` with
`BUILD_LOCAL` unset, and no launcher rebuild was needed because the
bytes are unchanged — the slice-6 launcher game in
`~/.cache/horizon-e2e/11cd443/mns/` is a build of these same 0.1.3
bytes): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...` (`evidence/mns/repin-11cd443/
sdk-test-slice9.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-8 legs green same run (shrine gold 0->**10**, sword gilded 0->**79**, arena stairs 0->**190**, 8 arena spawners in union, houses barrel in union, dragon trial x3 + vaults main x2/main_ominous x1, large trial x4 + vaults main x4, pillar depth-35 column, warped 78, copper 111, mega 4,885 with 11 union spawners, giant_skull 70, nether_wart_farm 63, train 102, grave_yard 91, medium_crimson_fungus 166, sandy_skull 290); **T**: fungus_2 site 4672,0 first candidate, before nether_wart_block=**0**, after **120**, readback at `4671 76 -2` = `minecraft:nether_wart_block`; **U**: warped_fungus site 4672,64 first candidate, before warped_wart_block=**0**, after **179**, readback at `4668 75 63` = `minecraft:warped_wart_block`; **V**: forge site 5376,0 first candidate, before polished_granite=**0**, after **188**, readback at `5371 76 -1` = `minecraft:polished_granite`; in-script unmodded control refuses medium_crimson_fungus_2/medium_warped_fungus/crimson_forge with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from S to V (newest): `SELFTEST: the placed mns:crimson_forge at anchor 5376 64 0 carries 188 polished_granite (threshold 94, exact template 188), and its signature position 5371 76 -1 reads minecraft:polished_granite by ctl block, so the assertion is alive` (the slot wrapper printed a post-release syntax-error tail and exited 2; the log's own last line is `E2E EXIT:1` as required) |

Harness facts: fresh sweep-4 forceload tiles east of x=4608
(4608..5888, each <=256 chunks) load in the e2e; the first modded
attempt with a bare `tools/e2e.sh` path exited 127 in the leased
shell (kept only in the slot output, no log written) and the rerun
green used `bash ports/mns/tools/e2e.sh`. Probe scripts kept:
`tools/probe-sweep4.sh` (`probe-sweep4-slice9.log`),
`tools/probe-sweep4b.sh` (`probe-sweep4b-slice9.log`),
`tools/probe-sweep4c.sh` (`probe-sweep4c-slice9.log`),
`tools/probe-sweep4d.sh` (`probe-sweep4d-slice9.log`). No screenshot
was taken (headless legs; no visual claim). Placed-in-game coverage
is now **18 of 52** structures.

### Slice 10 — remaining-structure placement sweep 5 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-10 section):
medium_warped_fungus_2 — its single 26.3-selected template
(`1_21_0/nature/medium_warped_fungus_2`, 13x14x8, start-pool processors
`minecraft:empty`, land search lowest_land) holds exactly **116
minecraft:warped_wart_block** (first [0,6,2]; also 21 warped_hyphae);
assert 0 -> >=58. warped_pool — its start template (`1_21_0/warped_pool`,
15x12x15, processors `minecraft:empty`, land search highest_land)
holds exactly **42 minecraft:warped_wart_block** (the sweep pointer's
"42"; first [4,3,11]) and **39 minecraft:warped_nylium**; assert
0 -> >=21 on warped_wart_block. Its jigsaw block [5,0,0]
(`mns:warped_pool_top`, down_west) couples to the side pool
(`1_21_0/warped_pool_lower`, 15x7x15: 26 more warped_wart_block, 38
warped_nylium, 1 chest), so the leg also asserts warped_nylium >=60
(above the start piece's 39 alone) to prove the side piece attaches at
size 1. soul_fire — its single template (`1_21_0/soul_fire`, 10x15x9,
processors `minecraft:empty`, land search highest_land) holds exactly
**92 minecraft:deepslate_brick_slab** (first [1,10,4]); assert
0 -> >=46.

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1. No decode-bound defect applies; all three
place on the delivered 0.1.3 bytes, so **no package change** (sha256
`e413bfe4...61a3` before and after; evidence-only slice, not a
version). The carried templates are byte-identical to the shipped-zip
entries (measured: 3889/6835/2786/4259 B, zip == port).

**Terrain diagnosis before the final harness**
(`probe-sweep5a-slice10.log`, `probe-sweep5b-slice10.log`,
`probe-sweep5-slice10.log`): the first survey measured every centre
column top at x=5952..6528 (lanes z=0/64/-64) as `minecraft:water@62`
or a packed_ice cap (65..70) — frozen ocean the liquid-top start
check refuses (that first probe run also exposed a harness-only
`is_low` unbound-variable bug, fixed in the probe script before any
placement). The coarse grid (x=5952..8704 step 128, z=-256..256 step
64, blocks at y90/80/70/64/60/50) stayed water/ice on those lanes
until low land appears around x=7360. The final harness measures the
centre-column top (and prints the chunk +7,+7 column top) before
placing at every candidate and skips sites whose centre top is not
low (y>80 or a water/lava/ice cap). Accepted sites, all first
candidates: W 7360,0 centre-top `minecraft:snow@64` (chunk+7 also
snow@64); X 7616,64 centre-top `minecraft:snow@66` (chunk+7-top
`minecraft:water@72` printed for the record — the placement still
generated and carried exact combined counts, so the centre column is
the operative gate here); Y 8384,-128 centre-top
`minecraft:grass_block@70` (chunk+7 measured `spruce_leaves@79` in
the probe and `none` in the final runs; exact placement either way).
Conclusion: the east-of-5888 refusals are ocean terrain, not a carry
defect and not a pin assembler `None` — the identical delivered bytes
place exact at the low sites. No pool, processor or template change
was made.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only — slices 1-9 precedent for the port-relative script
path; every probe/e2e leg ran through `build-slot.sh` with
`BUILD_LOCAL` unset in the local slot form of the `tools/e2e.sh`
header, and no launcher rebuild was needed because the bytes are
unchanged — the slice-6 launcher game in
`~/.cache/horizon-e2e/11cd443/mns/` is a build of these same 0.1.3
bytes): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...` (`evidence/mns/repin-11cd443/
sdk-test-slice10.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks, centre-top check before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-9 legs green same run (shrine gold 0->**10**, sword gilded 0->**79**, arena stairs 0->**190**, 8 arena spawners in union, houses barrel in union, dragon trial x3 + vaults main x2/main_ominous x1, large trial x4 + vaults main x4, pillar depth-35 column, warped 78, copper 111, mega 4,885 with 11 union spawners, giant_skull 70, nether_wart_farm 63, train 102, grave_yard 91, medium_crimson_fungus 166, sandy_skull 290, medium_crimson_fungus_2 120, medium_warped_fungus 179, crimson_forge 188); **W**: fungus_2 site 7360,0 first candidate, centre-top `minecraft:snow@64`, before warped_wart_block=**0**, after **116**, readback at `7359 73 2` = `minecraft:warped_wart_block`; **X**: pool site 7616,64 first candidate, centre-top `minecraft:snow@66`, before warped_wart_block=**0**, after **68** warped_wart_block and **77** warped_nylium (exact combined counts: both pieces attached), readback at `7610 72 63` = `minecraft:warped_wart_block`; **Y**: soul_fire site 8384,-128 first candidate, centre-top `minecraft:grass_block@70`, before deepslate_brick_slab=**0**, after **92**, readback at `8381 81 -128` = `minecraft:deepslate_brick_slab`; in-script unmodded control refuses medium_warped_fungus_2/warped_pool/soul_fire with counts 0 (warped_nylium also 0) |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from V to Y (newest): `SELFTEST: the placed mns:soul_fire at anchor 8384 64 -128 carries 92 deepslate_brick_slab (threshold 46, exact template 92), and its signature position 8381 81 -128 reads minecraft:deepslate_brick_slab by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-5 forceload tiles east of x=7168
(7168..8448) load in the e2e; two early probe attempts forwarded to
the remote runner failed exit 127 (port-relative path unresolved
there) / no horizon-ctl in the remote cache, so probe/e2e legs ran in
the local slot form (`build-slot.sh run --step e2e`) with
`BUILD_LOCAL` unset. Probe scripts kept: `tools/probe-sweep5.sh`
(`probe-sweep5-slice10.log`: all three accepted first try with exact
counts), `tools/probe-sweep5b.sh` (`probe-sweep5b-slice10.log`: coarse
terrain grid), `probe-sweep5a-slice10.log` (first survey, kept). No
screenshot was taken (headless legs; no visual claim). Placed-in-game
coverage is now **21 of 52** structures.

### Slice 11 — remaining-structure placement sweep 6 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-11 section):
medium_warped_well — its single 26.3-selected template
(`1_21_0/wells/medium_warped_well`, 9x10x9, processors
`minecraft:empty`) holds exactly **36 minecraft:warped_slab** (first
[1,2,4]; also 12 polished_blackstone_brick_slab); assert 0 -> >=18.
Its jigsaw block couples to the lower side piece
(`1_21_0/wells/medium_warped_well_lower`, 9x8x9: 95 nether_bricks,
48 lava, 1 barrel, 0 warped_slab), so the leg also asserts
`minecraft:barrel` >= 1. medium_crimson_well — its single template
(`1_21_0/wells/medium_crimson_well`, 9x10x9) holds exactly **36
minecraft:crimson_slab** (first [1,2,4]; also 12
polished_blackstone_brick_slab); assert 0 -> >=18, barrel >= 1 for
its lower piece (96 nether_bricks, 48 lava, 1 barrel).
smoking_shrine — its single 26.3-selected template
(`1_21_9/smoking_shrine`, 13x9x13) holds exactly **55
minecraft:polished_blackstone_brick_slab** (first [2,2,5]; also 52
polished_blackstone, 9 soul_campfire); assert 0 -> >=27.

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1. No decode-bound defect applies; all three
place on the delivered 0.1.3 bytes, so **no package change** (sha256
`e413bfe4...61a3` before and after; evidence-only slice, not a
version). The carried templates are byte-identical to the shipped-zip
entries (measured: 2988/2941/4308 B, zip == port).

**Terrain diagnosis before the final harness**
(`probe-sweep6-slice11.log`): the probe forceloaded fresh tiles past
the slice-10 tiles (x 8448..10368) and measured the centre-column top
(and chunk +7,+7 top) **before placing at every candidate**, skipping
non-low sites (centre top y>80, water/ice cap, or none/unloaded).
Refusals at 8960,0 and 9472,64 (medium_warped_well) and 8832,0
(medium_crimson_well): centre tops were low (`stone@67`,
`grass_block@62`, `grass_block@70`) with before=0 measured, but the
chunk +7,+7 column top was `minecraft:water@62` — the liquid-top
start check (`horizon:start_checks` liquid: top) refusing a water
column in the chunk corner. Accepted sites, all with exact counts:
Z 9728,0 centre-top `grass_block@71` (chunk+7 `birch_leaves@76`),
after warped_slab=36, barrel=1, lava=48; AA 9216,0 centre-top
`grass_block@63` (chunk+7 `oak_leaves@70`), after crimson_slab=36,
barrel=1; AB 9984,0 centre-top `oak_leaves@71` (chunk+7
`dark_oak_leaves@76`), after polished_blackstone_brick_slab=55,
soul_campfire=9. Conclusion: the refusals are terrain/start-check
facts, not a carry defect and not a pin assembler `None` — the
identical delivered bytes place exact at the low sites. No pool,
processor or template change was made.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only — slices 1-10 precedent for the port-relative
script path; every probe/e2e leg ran through `build-slot.sh` with
`BUILD_LOCAL` unset in the local slot form of the `tools/e2e.sh`
header, and no launcher rebuild was needed because the bytes are
unchanged — the slice-6 launcher game in
`~/.cache/horizon-e2e/11cd443/mns/` is a build of these same 0.1.3
bytes): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...` (`evidence/mns/repin-11cd443/
sdk-test-slice11.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks, centre-top check before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-10 legs green same run (shrine gold 0->**10**, sword gilded 0->**79**, arena stairs 0->**190**, 8 arena spawners in union, houses barrel in union, dragon trial x3 + vaults main x2/main_ominous x1, large trial x4 + vaults main x4, pillar depth-35 column, warped 78, copper 111, mega 4,885 with 11 union spawners, giant_skull 70, nether_wart_farm 63, train 102, grave_yard 91, medium_crimson_fungus 166, sandy_skull 290, medium_crimson_fungus_2 120, medium_warped_fungus 179, crimson_forge 188, medium_warped_fungus_2 116, warped_pool 68+77, soul_fire 92); **Z**: warped_well site 9728,0 first candidate, centre-top `minecraft:grass_block@71`, before warped_slab=**0**, after **36**, barrel=**1** (lower piece attached), readback at `9725 73 0` = `minecraft:warped_slab`; **AA**: crimson_well site 9216,0 first candidate, centre-top `minecraft:grass_block@63`, before crimson_slab=**0**, after **36**, barrel=**1**, readback at `9213 69 -1` = `minecraft:crimson_slab`; **AB**: smoking_shrine site 9984,0 first candidate, centre-top `minecraft:oak_leaves@71`, before polished_blackstone_brick_slab=**0**, after **55**, readback at `9980 70 0` = `minecraft:polished_blackstone_brick_slab`; in-script unmodded control refuses medium_warped_well/medium_crimson_well/smoking_shrine with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from Y to AB (newest): `SELFTEST: the placed mns:smoking_shrine at anchor 9984 64 0 carries 55 polished_blackstone_brick_slab (threshold 27, exact template 55), and its signature position 9980 70 0 reads minecraft:polished_blackstone_brick_slab by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-6 forceload tiles east of x=8448
(8768..10368) load in the e2e; probe/e2e legs ran in the local slot
form (`build-slot.sh run --step e2e`) with `BUILD_LOCAL` unset and
completed locally (no forwarded-to-remote failures this slice).
Probe script kept: `tools/probe-sweep6.sh`
(`probe-sweep6-slice11.log`: all three accepted with exact counts;
refusals at chunk+7 water@62 kept as the terrain diagnosis). No
screenshot was taken (headless legs; no visual claim). Placed-in-game
coverage is now **24 of 52** structures.

### Slice 12 — remaining-structure placement sweep 7 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-12 section):
crimson_lava_well — its single template (`1_21_0/wells/
crimson_lava_well`, 7x11x7, processors `minecraft:empty`) holds exactly
**32 minecraft:polished_granite_slab** (first [0,1,2]; also 24
polished_granite, 28 granite_wall, 9 lava); assert 0 -> >=16.
warped_dome — its single template (`1_21_0/warped_dome`, 22x15x26,
processors `minecraft:empty`) holds exactly **192
minecraft:warped_slab** (first [4,7,9]; also 141
cobbled_deepslate_slab); assert 0 -> >=96. large_blackstone_walls —
its single template (`1_21_0/ruins/large_blackstone_wall`, 20x10x5,
processors `minecraft:empty`) holds exactly **61
minecraft:cracked_polished_blackstone_bricks** (first [1,1,0]; also 24
polished_blackstone_bricks); assert 0 -> >=30 (floor of half).

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1, land search `highest_land`, no jigsaw blocks
in any template. No decode-bound defect applies; all three place on
the delivered 0.1.3 bytes, so **no package change** (sha256
`e413bfe4...61a3` before and after; evidence-only slice, not a
version). The carried templates are byte-identical to the shipped-zip
entries (measured: 802/3804/2875 B, zip == port).

**Terrain diagnosis before the final harness**
(`tools/probe-sweep7.sh`, `probe-sweep7-slice12.log`, EXIT:0): the
probe forceloaded fresh tiles past the slice-11 tiles (x
10368..13568, z -256..256) and measured the centre-column top **and**
the chunk +7,+7 column top before placing at every candidate,
requiring both low (y<=80, non-liquid/ice). Skips: 10496,0 (both tops
`none`), 10624,64 (chunk+7-top `minecraft:water@62`), 10496,-128
(both `minecraft:water@62`), 10880,128 (both `none`). Accepted sites,
all exact counts: AC 10752,-64 centre-top `minecraft:short_grass@72`
(chunk+7 `minecraft:vine@75`); AD 11264,-64 centre-top
`minecraft:sand@63` (chunk+7 `minecraft:sand@64`); AE 10496,128
centre-top `minecraft:dark_oak_leaves@71` (chunk+7
`minecraft:dark_oak_leaves@75`). Conclusion: the skips are
terrain/start-check facts (the `horizon:start_checks` liquid-top check
refuses water/unloaded columns), not a carry defect and not a pin
assembler `None` — the identical delivered bytes place exact at the
low sites. No pool, processor or template change was made.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1`
scoped to that lease only — slices 1-11 precedent for the
port-relative script path; every probe/e2e leg ran through
`build-slot.sh` with `BUILD_LOCAL` unset in the local slot form of
the `tools/e2e.sh` header, and no launcher rebuild was needed because
the bytes are unchanged — the slice-6 launcher game in
`~/.cache/horizon-e2e/11cd443/mns/` is a build of these same 0.1.3
bytes): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...` (`evidence/mns/repin-11cd443/
sdk-test-slice12.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks, centre-top AND chunk+7,+7 checks before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-11 legs green same run (shrine gold 0->10, sword gilded 0->79, arena stairs 0->190, 8 spawners, houses barrel, dragon/large trial+vaults, pillar depth-35, warped/copper/mega, giant/farm/train, grave/fungus/sandy, fungus2/warpfung/forge, warpfung2/pool/soul_fire, 2 wells + smoking_shrine); **AC**: lava_well site 10752,-64 first candidate, centre-top `minecraft:short_grass@72`, chunk+7-top `minecraft:vine@75`, before polished_granite_slab=**0**, after **32**, readback at `10750 75 -64` = `minecraft:polished_granite_slab`; **AD**: dome site 11264,-64 first candidate, centre-top `minecraft:sand@63`, chunk+7-top `minecraft:sand@64`, before warped_slab=**0**, after **192**, readback at `11261 74 -64` = `minecraft:warped_slab`; **AE**: walls site 10496,128 first candidate, centre-top `minecraft:dark_oak_leaves@71`, chunk+7-top `minecraft:dark_oak_leaves@75`, before cracked_polished_blackstone_bricks=**0**, after **61**, readback at `10487 67 129` = `minecraft:cracked_polished_blackstone_bricks`; in-script unmodded control refuses crimson_lava_well/warped_dome/large_blackstone_walls with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from AB to AE (newest): `SELFTEST: the placed mns:large_blackstone_walls at anchor 10496 64 128 carries 61 cracked_polished_blackstone_bricks (threshold 30, exact template 61), and its signature position 10487 67 129 reads minecraft:cracked_polished_blackstone_bricks by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-7 forceload tiles east of x=10368
(10368..13568, z -128..128 in the e2e; the probe covered -256..256)
load in the e2e; probe/e2e legs ran in the local slot form
(`build-slot.sh run --step e2e`) with `BUILD_LOCAL` unset and
completed locally (no forwarded-to-remote failures this slice; the
probe's first forceload echo lines had a harness-only jq quoting bug,
fixed in the probe script after the run — placements themselves were
unaffected, EXIT:0). Probe script kept: `tools/probe-sweep7.sh`
(`probe-sweep7-slice12.log`: all three accepted with exact counts;
water/none skips kept as the terrain diagnosis). No screenshot was
taken (headless legs; no visual claim). Placed-in-game coverage is
now **27 of 52** structures.

### Slice 13 — remaining-structure placement sweep 8 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-13 section):
circle_nether_brick — its single 26.3-selected template (`1_21_5/ruins/
circle_nether_brick`, 17x10x17, processors
`mns:circle_nether_brick_spawners`) holds exactly **39
minecraft:cracked_nether_bricks** (first [0,1,7]; also 24
nether_bricks, 2 spawners); assert 0 -> >=19 (floor of half).
large_nether_brick — its single template (`1_21_0/ruins/
large_nether_brick`, 22x9x10, processors `minecraft:empty`) holds
exactly **33 minecraft:cracked_nether_bricks** (first [0,1,3]; also 29
nether_bricks, 8 red_nether_bricks); assert 0 -> >=16 (floor of half).
lava_pool — its single template (`1_21_0/lava_pool`, 23x5x22,
processors `minecraft:empty`, land search `lowest_land`) holds exactly
**80 minecraft:nether_bricks** (first [4,1,9]; also 55 soul_sand, 43
soul_soil); assert 0 -> >=40. Its jigsaw block [2,0,0]
(`mns:lava_pool_top`) couples to the lower side piece
(`1_21_0/lava_pool_lower`, 23x3x22: 18 lava, 4 ancient_debris,
1 gold_block, 0 nether_bricks), so the nether_bricks count is the start
template's alone.

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1, `horizon:start_checks` liquid=top, no jigsaw
blocks in the circle/large templates. No decode-bound defect applies;
all three place on the delivered 0.1.3 bytes, so **no package change**
(sha256 `e413bfe4...61a3` before and after; evidence-only slice, not a
version). The packaged templates measure 7462/4792/6465 B in
`mns.hmod`, matching the port files.

**Terrain diagnosis before the final harness**
(`tools/probe-sweep8.sh`, `probe-sweep8-slice13.log`, EXIT:0): the
probe forceloaded fresh tiles past the slice-12 tiles (x
13568..16768, z -256..256) and measured the centre-column top **and**
the chunk +7,+7 column top before placing at every candidate,
requiring both low (y<=80, non-liquid/ice). Skips: 13696,0 (both tops
`minecraft:water@62`), 13696,128 (chunk+7-top `minecraft:water@62`),
13952,0 (chunk+7-top `minecraft:water@62`). Accepted sites, all exact
counts: AF 13824,64 centre-top `minecraft:sand@67` (chunk+7
`minecraft:sand@67`, after=39, also nether_bricks=24, spawner=2);
AG 13696,-128 centre-top `minecraft:sand@63` (chunk+7
`minecraft:sand@62`, after=33, also nether_bricks=29,
red_nether_bricks=8); AH 14208,-128 centre-top
`minecraft:grass_block@65` (chunk+7 `minecraft:grass_block@69`,
after=80, also soul_sand=56 with the lower piece, lava=236,
gold_block=1). Conclusion: the skips are terrain/start-check facts
(the `horizon:start_checks` liquid-top check refuses water columns),
not a carry defect and not a pin assembler `None` — the identical
delivered bytes place exact at the low sites. No pool, processor or
template change was made.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1`
scoped to that lease only — slices 1-12 precedent for the
port-relative script path; every probe/e2e leg ran through
`build-slot.sh` with `BUILD_LOCAL` unset in the local slot form of
the `tools/e2e.sh` header, and no launcher rebuild was needed because
the bytes are unchanged — the slice-6 launcher game in
`~/.cache/horizon-e2e/11cd443/mns/` is a build of these same 0.1.3
bytes): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...` (`evidence/mns/repin-11cd443/
sdk-test-slice13.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks, centre-top AND chunk+7,+7 checks before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-12 legs green same run (shrine gold 0->10, sword gilded 0->79, arena stairs 0->190, 8 spawners, houses barrel, dragon/large trial+vaults, pillar depth-35, warped/copper/mega, giant/farm/train, grave/fungus/sandy, fungus2/warpfung/forge, warpfung2/pool/soul_fire, 2 wells + smoking_shrine, crimson_lava_well/warped_dome/large_blackstone_walls); **AF**: circle site 13824,64 second candidate, centre-top `minecraft:sand@67`, chunk+7-top `minecraft:sand@67`, before cracked_nether_bricks=**0**, after **39**, readback at `13816 70 63` = `minecraft:cracked_nether_bricks`; **AG**: large site 13696,-128 first candidate, centre-top `minecraft:sand@63`, chunk+7-top `minecraft:sand@62`, before cracked_nether_bricks=**0**, after **33**, readback at `13694 64 -130` = `minecraft:cracked_nether_bricks`; **AH**: lava_pool site 14208,-128 third candidate, centre-top `minecraft:grass_block@65`, chunk+7-top `minecraft:grass_block@69`, before nether_bricks=**0**, after **80**, readback at `14202 68 -128` = `minecraft:nether_bricks`; in-script unmodded control refuses circle_nether_brick/large_nether_brick/lava_pool with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from AE to AH (newest): `SELFTEST: the placed mns:lava_pool at anchor 14208 64 -128 carries 80 nether_bricks (threshold 40, exact template 80), and its signature position 14202 68 -128 reads minecraft:nether_bricks by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-8 forceload tiles east of x=13568
(13568..16768 in the probe; the e2e forceload ends at 14528) load in
the e2e; probe/e2e legs ran in the local slot form
(`build-slot.sh run --step e2e`) with `BUILD_LOCAL` unset and
completed locally (no forwarded-to-remote failures this slice). A
respawned agent (this slice's second session) verified the deployed
probe/ladder/main/control logs by parsing them and re-running only
the stale selftest leg (the on-disk selftest log predated the harness
edit moving the inversion to AH), which reproduced the AH inversion
above. Probe script kept: `tools/probe-sweep8.sh`
(`probe-sweep8-slice13.log`: all three accepted with exact counts;
water skips kept as the terrain diagnosis). No screenshot was taken
(headless legs; no visual claim). Placed-in-game coverage is now
**30 of 52** structures.

### Slice 14 — remaining-structure placement sweep 9 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-14 section):
circle_blackstone — its single 26.3-selected template (`1_21_0/ruins/
circle_blackstone`, 15x6x18, start-pool processors
`mns:wither_skeleton_spawners`) holds exactly **22
minecraft:polished_blackstone_bricks** (first [0,0,5]; also 17
cracked_polished_blackstone_bricks, 1 spawner); assert 0 -> >=11.
small_nether_brick — its single template (`1_21_0/ruins/
small_nether_brick`, 10x8x11, processors `minecraft:empty`) holds
exactly **17 minecraft:cracked_nether_bricks** (first [1,1,2]; also 14
nether_bricks); assert 0 -> >=8 (floor of half).
ruined_portal — its single template (`1_21_0/ruins/ruined_portal`,
13x13x18, processors `minecraft:empty`) holds exactly **19
minecraft:deepslate_tile_slab** (first [7,0,11]; also 38 lava, 16
soul_sand, 4 obsidian); assert 0 -> >=9 (floor of half).

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1, `horizon:start_checks` liquid=top, land search
`highest_land`, no jigsaw blocks in any template. No decode-bound defect
applies; all three place on the delivered 0.1.3 bytes, so **no package
change** (sha256 `e413bfe4...61a3` before and after; evidence-only
slice, not a version). The packaged templates measure 4528/2431/7397 B
in `mns.hmod`, byte-identical to the port files.

**Terrain diagnosis before the final harness**
(`tools/probe-sweep9.sh`, `probe-sweep9-slice14.log`, EXIT:0): the
probe forceloaded fresh tiles past the slice-13 tiles (x
16768..19968, z -256..256) and measured the centre-column top **and**
the chunk +7,+7 column top before placing at every candidate,
requiring both low (y<=80, non-liquid/ice). Skips: 16896,0 (both tops
`minecraft:water@62`), 17024,64 (centre-top
`minecraft:spruce_leaves@104`), 16896,-128 (both tops
`minecraft:water@62`), 17024,128 (both tops `none`). Accepted sites,
all exact counts: AI 17152,-64 centre-top `minecraft:grass_block@62`
(chunk+7 `minecraft:spruce_leaves@68`, after=22, also
cracked_polished_blackstone_bricks=17, spawner=1); AJ 17152,-64
centre-top `minecraft:grass_block@62` (chunk+7
`minecraft:grass_block@62`, after=17, also nether_bricks=14,
red_nether_bricks=1 — the same site as AI: AI's template holds no
cracked_nether_bricks, so the before=0 measurement there still holds
after AI placed, exactly as in the probe order); AK 16896,128
centre-top `minecraft:spruce_leaves@73` (chunk+7
`minecraft:grass_block@69`, after=19, also soul_sand=16, obsidian=4).
Conclusion: the skips are terrain/start-check facts (the
`horizon:start_checks` liquid-top check refuses water/high columns),
not a carry defect and not a pin assembler `None` — the identical
delivered bytes place exact at the low sites. No pool, processor or
template change was made.

**Harness defect found and fixed in phase E (not the package):** the
first two modded runs (`slice14-modded-prefix.log` and
`slice14-modded-prefix2.log`, both legs A-AK green) failed in the
in-script unmodded phase E at the second game's `ctl open` with ctl
exit 3 (`UNREACHABLE`) after its `hello` had already answered
(`release: nightly-2026-12-06`), while the standalone control leg
(`e2e-launcher-control.log`) opened the same world fine. Root cause
is the measurements-diagnosed relaunch race (2026-12-09): the old
game frees/reaps its socket on its own schedule, and with ~30k
forceloaded chunks still exiting, `sleep 2` no longer covered it.
Fix in `tools/e2e.sh` only: after `ctl quit`, wait (bounded 180 x 1s)
for the process executing the modded game binary
(`pgrep -f "^$GAME( |$)"`) to exit before relaunching onto the same
socket path. The rerun then passed phase E (`phase E: modded game
process exited before the control relaunch` in
`e2e-launcher.log`). No package bytes changed.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1`
scoped to that lease only — slices 1-13 precedent for the
port-relative script path; every probe/e2e leg ran through
`build-slot.sh` with `BUILD_LOCAL` unset in the local slot form of
the `tools/e2e.sh` header (`run --step e2e`, which does not forward),
and no launcher rebuild was needed because the bytes are
unchanged — the slice-6 launcher game in
`~/.cache/horizon-e2e/11cd443/mns/` is a build of these same 0.1.3
bytes): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...` (`evidence/mns/repin-11cd443/
sdk-test-slice14.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks, centre-top AND chunk+7,+7 checks before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-13 legs green same run (shrine gold 0->10, sword gilded 0->79, arena stairs 0->190, 8 spawners, houses barrel, dragon/large trial+vaults, pillar depth-35, warped/copper/mega, giant/farm/train, grave/fungus/sandy, fungus2/warpfung/forge, warpfung2/pool/soul_fire, 2 wells + smoking_shrine, crimson_lava_well/warped_dome/large_blackstone_walls, circle_nether_brick/large_nether_brick/lava_pool); **AI**: circle_blackstone site 17152,-64 first candidate, centre-top `minecraft:grass_block@62`, chunk+7-top `minecraft:spruce_leaves@68`, before polished_blackstone_bricks=**0**, after **22**, readback at `17148 63 -64` = `minecraft:polished_blackstone_bricks`; **AJ**: small_nether_brick site 17152,-64 first candidate, centre-top `minecraft:grass_block@62`, chunk+7-top `minecraft:grass_block@62`, before cracked_nether_bricks=**0**, after **17**, readback at `17148 65 -60` = `minecraft:cracked_nether_bricks`; **AK**: ruined_portal site 16896,128 first candidate, centre-top `minecraft:spruce_leaves@73`, chunk+7-top `minecraft:grass_block@69`, before deepslate_tile_slab=**0**, after **19**, readback at `16891 70 128` = `minecraft:deepslate_tile_slab`; in-script unmodded control refuses circle_blackstone/small_nether_brick/ruined_portal with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from AH to AK (newest): `SELFTEST: the placed mns:ruined_portal at anchor 16896 64 128 carries 19 deepslate_tile_slab (threshold 9, exact template 19), and its signature position 16891 70 128 reads minecraft:deepslate_tile_slab by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-9 forceload tiles east of x=16768
(16768..18048 in the e2e; the probe covered 16768..19968) load in
the e2e; probe/e2e legs ran in the local slot form
(`build-slot.sh run --step e2e`) with `BUILD_LOCAL` unset and
completed locally (no forwarded-to-remote failures this slice; the
`run --step e2e` form does not forward, stated honestly). Two
prefix modded runs failed only at the phase-E relaunch race above
(kept as `slice14-modded-prefix.log` / `slice14-modded-prefix2.log`).
Probe script kept: `tools/probe-sweep9.sh`
(`probe-sweep9-slice14.log`: all three accepted with exact counts;
water/high/none skips kept as the terrain diagnosis). No screenshot
was taken (headless legs; no visual claim). Placed-in-game coverage
is now **33 of 52** structures.


### Slice 15 — remaining-structure placement sweep 10 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-15 section):
bridge_1 — its single 26.3-selected template (`1_21_0/bridges/
bridge_1`, 5x5x9, start-pool processors `minecraft:empty`, land
search `lowest_land`, piece_limited min_y 30 / max_y 32) holds
exactly **24 minecraft:polished_blackstone_bricks** (first [1,1,0];
also 18 basalt, 3 soul_lantern); assert 0 -> >=12 (half).
leafy_rubble — its single template (`1_21_0/ruins/leafy_rubble`,
8x6x9, processors `minecraft:empty`, land search `highest_land`)
holds exactly **18 minecraft:deepslate_tiles** (first [3,1,2]; also
15 mangrove_roots); assert 0 -> >=9 (half). medium_blackstone — its
single template (`1_21_0/ruins/medium_blackstone`, 10x6x8, processors
`minecraft:empty`, land search `highest_land`) holds exactly **18
minecraft:polished_blackstone_bricks** (first [0,1,7]; also 12
cracked_polished_blackstone_bricks, 10
polished_blackstone_brick_slab); assert 0 -> >=9 (half).

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1, no jigsaw blocks in any template. bridge_1's
`horizon:start_checks` is min_y 30 / max_y 32 (not the liquid-top form
the other two carry); its readback cell at y=31 is consistent with
that band. No decode-bound defect applies; all three place on the
delivered 0.1.3 bytes, so **no package change** (sha256
`e413bfe4...61a3` before and after; evidence-only slice, not a
version). The packaged templates measure 799/1382/1407 B in
`mns.hmod`, byte-identical to the port files.

**Terrain diagnosis before the final harness**
(`tools/probe-sweep10.sh`, `probe-sweep10-slice15.log`, EXIT:0): the
probe forceloaded fresh tiles past the slice-14 tiles (x
18048..20288, z -256..256) and measured the centre-column top **and**
the chunk +7,+7 column top before placing at every candidate,
requiring both low (y<=80, non-liquid/ice). Skips: 18048,0 /
18176,64 / 18304,-64 / 18048,128 / 18176,-128 / 18048,-64 /
18176,128 / 18304,-128 / 18560,0 (both tops `minecraft:water@62`).
Accepted sites, all exact counts: AL 18432,128 centre-top
`minecraft:spruce_leaves@73` (chunk+7 `minecraft:spruce_leaves@69`,
after=24, also basalt=18, soul_lantern=3); AM 18304,64 centre-top
`minecraft:fern@63` (chunk+7 `minecraft:spruce_leaves@74`, after=18,
also mangrove_roots=15); AN 18688,-64 centre-top
`minecraft:fern@67` (chunk+7 `minecraft:podzol@63`, after=18, also
cracked_polished_blackstone_bricks=12,
polished_blackstone_brick_slab=10). One further fact: AN's low
candidate 18432,64 (centre-top `minecraft:podzol@61`, chunk+7
`minecraft:spruce_leaves@67`, before=0 measured) refused
`Failed to place structure` in probe order — a terrain/start-check
fact, not a carry defect (the identical delivered bytes place exact
at 18688,-64, and the final harness keeps 18432,64 only as a later
fallback). Conclusion: the water skips and the one refusal are
terrain/start-check facts (the `horizon:start_checks` checks refuse
water columns), not a carry defect and not a pin assembler `None` —
the identical delivered bytes place exact at the low sites. No pool,
processor or template change was made.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1`
scoped to that lease only — slices 1-14 precedent for the
port-relative script path; every probe/e2e leg ran through
`build-slot.sh` with `BUILD_LOCAL` unset in the local slot form of
the `tools/e2e.sh` header (`run --step e2e`, which does not forward —
all legs completed locally under a slot lease, stated honestly), and
no launcher rebuild was needed because the bytes are unchanged —
the slice-6 launcher game in `~/.cache/horizon-e2e/11cd443/mns/` is
a build of these same 0.1.3 bytes): unit **6 passed**, clippy
`-D warnings` clean, fmt clean, package built twice byte-identical
(**0.1.3, 3,932,046 B, `e413bfe4...61a3`**), `check` exit 0, `fits` ->
`11cd443  made for`, `CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`,
`VERIFY:PASS ... processors={'horizon:pillar': 9,
'horizon:spawner_mobs': 11, 'minecraft:rule': 15} ...`
(`evidence/mns/repin-11cd443/sdk-test-slice15.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks, centre-top AND chunk+7,+7 checks before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-14 legs green same run (shrine gold 0->10, sword gilded 0->79, arena stairs 0->190, 8 spawners, houses barrel, dragon/large trial+vaults, pillar depth-35, warped/copper/mega, giant/farm/train, grave/fungus/sandy, fungus2/warpfung/forge, warpfung2/pool/soul_fire, 2 wells + smoking_shrine, crimson_lava_well/warped_dome/large_blackstone_walls, circle_nether_brick/large_nether_brick/lava_pool, circle_blackstone/small_nether_brick/ruined_portal); **AL**: bridge site 18432,128 first candidate, centre-top `minecraft:spruce_leaves@73`, chunk+7-top `minecraft:spruce_leaves@69`, before polished_blackstone_bricks=**0**, after **24**, readback at `18431 31 125` = `minecraft:polished_blackstone_bricks`; **AM**: leafy site 18304,64 first candidate, centre-top `minecraft:fern@63`, chunk+7-top `minecraft:spruce_leaves@74`, before deepslate_tiles=**0**, after **18**, readback at `18301 65 61` = `minecraft:deepslate_tiles`; **AN**: medium site 18688,-64 first candidate, centre-top `minecraft:fern@67`, chunk+7-top `minecraft:podzol@63`, before polished_blackstone_bricks=**0**, after **18**, readback at `18684 67 -61` = `minecraft:polished_blackstone_bricks`; in-script unmodded control refuses bridge_1/leafy_rubble/medium_blackstone with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from AK to AN (newest): `SELFTEST: the placed mns:medium_blackstone at anchor 18688 64 -64 carries 18 polished_blackstone_bricks (threshold 9, exact template 18), and its signature position 18684 67 -61 reads minecraft:polished_blackstone_bricks by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-10 forceload tiles east of x=18048
(18048..19008 in the e2e; the probe covered 18048..20288) load in
the e2e; probe/e2e legs ran in the local slot form
(`build-slot.sh run --step e2e`) with `BUILD_LOCAL` unset and
completed locally (no forwarded-to-remote failures this slice; the
`run --step e2e` form does not forward, stated honestly). Probe
script kept: `tools/probe-sweep10.sh`
(`probe-sweep10-slice15.log`: all three accepted with exact counts;
water skips and the 18432,64 refusal kept as the terrain diagnosis).
No screenshot was taken (headless legs; no visual claim). Placed-in-game
coverage is now **36 of 52** structures.


### Slice 16 — remaining-structure placement sweep 11 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-16 section):
bridge_2 — its single 26.3-selected template (`1_21_0/bridges/
bridge_2`, 17x4x5, start-pool processors `minecraft:empty`, land
search `lowest_land`, piece_limited/start_checks min_y 30 / max_y 32)
holds exactly **31 minecraft:polished_blackstone_bricks** (first
[0,1,1]; also 30 basalt, 24 crimson_fence_gate); assert 0 -> >=15
(floor of half). bridge_3 — its single template (`1_21_0/bridges/
bridge_3`, 5x5x9, processors `minecraft:empty`, same decode) holds
exactly **22 minecraft:polished_blackstone_bricks** (first [1,1,1];
also 18 basalt, 12 crimson_fence_gate, 3 soul_lantern); assert 0 ->
>=11 (half). large_blackstone_pillars — its single template
(`1_21_0/ruins/large_blackstone_pillars`, 13x11x13, processors
`minecraft:empty`, land search `highest_land`, `no_liquid`,
start_checks liquid=top) holds exactly **30
minecraft:cracked_polished_blackstone_bricks** (first [1,1,1]; also
27 polished_blackstone_bricks, 10 polished_blackstone_brick_slab);
assert 0 -> >=15 (half).

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1, no jigsaw blocks in any template. No
decode-bound defect applies; all three place on the delivered 0.1.3
bytes, so **no package change** (sha256 `e413bfe4...61a3` before and
after; evidence-only slice, not a version). The packaged templates
measure 909/795/4774 B in `mns.hmod`, byte-identical to the port files
(`evidence/mns/repin-11cd443/derivation-slice16.txt`).

**Terrain diagnosis before the final harness**
(`tools/probe-sweep11.sh`, `probe-sweep11-slice16.log`, EXIT:0): the
probe forceloaded fresh tiles past the slice-15 tiles (x
19008..22528, z -256..256) and measured the centre-column top **and**
the chunk +7,+7 column top before placing at every candidate,
requiring both low (y<=80, non-liquid/ice). AO and AQ accepted their
first candidates; AP skipped 19200,128 / 19584,64 / 19968,-128 (centre
top `minecraft:water@62`), 19328,-128 / 19456,0 / 19968,-128 / 20096,0
(both tops `none`), 19712,-64 (chunk+7-top `minecraft:short_grass@101`)
and 19840,128 (both tops at y140: `minecraft:dirt@140` /
`minecraft:stone@140`) before accepting 20224,64. Accepted sites, all
exact counts: AO 19200,0 centre-top `minecraft:grass_block@62`
(chunk+7 `minecraft:oak_leaves@67`, after=31, also basalt=30,
crimson_fence_gate=24); AP 20224,64 centre-top
`minecraft:short_grass@77` (chunk+7 `minecraft:grass_block@76`,
after=22, also soul_lantern=3); AQ 19200,-64 centre-top
`minecraft:grass_block@65` (chunk+7 `minecraft:oak_leaves@66`,
after=30, also polished_blackstone_bricks=27,
polished_blackstone_brick_slab=10). Conclusion: the skips are
terrain/start-check facts (the liquid-top and min/max-y start checks
refuse water/unloaded/high columns), not a carry defect and not a pin
assembler `None` — the identical delivered bytes place exact at the
low sites. No pool, processor or template change was made.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only — slices 1-15 precedent for the port-relative script
path; every probe/e2e leg ran through `build-slot.sh` with
`BUILD_LOCAL` unset in the local slot form of the `tools/e2e.sh`
header (`run --step e2e`, which does not forward — all legs completed
locally under a slot lease, stated honestly), and no launcher rebuild
was needed because the bytes are unchanged — the slice-6 launcher game
in `~/.cache/horizon-e2e/11cd443/mns/` is a build of these same 0.1.3
bytes): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...`
(`evidence/mns/repin-11cd443/sdk-test-slice16.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks, centre-top AND chunk+7,+7 checks before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-15 legs green same run (shrine gold 0->10, sword gilded 0->79, arena stairs 0->190, 8 spawners, houses barrel, dragon/large trial+vaults, pillar depth-35, warped/copper/mega, giant/farm/train, grave/fungus/sandy, fungus2/warpfung/forge, warpfung2/pool/soul_fire, 2 wells + smoking_shrine, crimson_lava_well/warped_dome/large_blackstone_walls, circle_nether_brick/large_nether_brick/lava_pool, circle_blackstone/small_nether_brick/ruined_portal, bridge_1/leafy_rubble/medium_blackstone); **AO**: bridge_2 site 19200,0 first candidate, centre-top `minecraft:grass_block@62`, chunk+7-top `minecraft:oak_leaves@67`, before polished_blackstone_bricks=**0**, after **31**, readback at `19199 31 -2` = `minecraft:polished_blackstone_bricks`; **AP**: bridge_3 site 20224,64 first candidate, centre-top `minecraft:short_grass@77`, chunk+7-top `minecraft:grass_block@76`, before polished_blackstone_bricks=**0**, after **22**, readback at `20223 31 61` = `minecraft:polished_blackstone_bricks`; **AQ**: pillars site 19200,-64 first candidate, centre-top `minecraft:grass_block@65`, chunk+7-top `minecraft:oak_leaves@66`, before cracked_polished_blackstone_bricks=**0**, after **30**, readback at `19200 66 -62` = `minecraft:cracked_polished_blackstone_bricks`; in-script unmodded control refuses bridge_2/bridge_3/large_blackstone_pillars with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from AN to AQ (newest): `SELFTEST: the placed mns:large_blackstone_pillars at anchor 19200 64 -64 carries 30 cracked_polished_blackstone_bricks (threshold 15, exact template 30), and its signature position 19200 66 -62 reads minecraft:cracked_polished_blackstone_bricks by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-11 forceload tiles east of x=19008
(19008..20608 in the e2e; the probe covered 19008..22528) load in the
e2e; probe/e2e legs ran in the local slot form
(`build-slot.sh run --step e2e`) with `BUILD_LOCAL` unset and
completed locally (no forwarded-to-remote failures this slice; the
`run --step e2e` form does not forward, stated honestly). Probe
script kept: `tools/probe-sweep11.sh`
(`probe-sweep11-slice16.log`: all three accepted with exact counts;
water/none/high skips kept as the terrain diagnosis). No screenshot
was taken (headless legs; no visual claim). Placed-in-game coverage
is now **39 of 52** structures.

### Slice 17 — remaining-structure placement sweep 12 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-17 section;
`evidence/mns/repin-11cd443/derivation-slice17.txt`):
bridge_4 — its single 26.3-selected template (`1_21_0/bridges/
bridge_4`, 5x5x13, start-pool processors `minecraft:empty`, land
search `lowest_land`, piece_limited/start_checks min_y 30 / max_y 32)
holds exactly **23 minecraft:polished_blackstone_bricks** (first
[1,1,2]; also 24 basalt, 18 crimson_fence_gate, 4 soul_lantern);
assert 0 -> >=11 (floor of half). bridge_5 — its single template
(`1_21_0/bridges/bridge_5`, 9x5x13, processors `minecraft:empty`,
same decode) holds exactly **35
minecraft:polished_blackstone_bricks** (first [0,1,1]; also 30
basalt, 24 crimson_fence_gate, 3 soul_lantern); assert 0 -> >=17
(floor of half). bridge_6 — its single template (`1_21_0/bridges/
bridge_6`, 5x5x5, processors `minecraft:empty`, same decode) holds
exactly **11 minecraft:polished_blackstone_bricks** (first [1,1,0];
also 11 basalt, 6 crimson_fence_gate, 2 soul_lantern); assert 0 ->
>=5 (floor of half).

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1, no jigsaw blocks in any template. No
decode-bound defect applies; all three place on the delivered 0.1.3
bytes, so **no package change** (sha256 `e413bfe4...61a3` before and
after; evidence-only slice, not a version). The packaged templates
measure 933/1174/586 B in `mns.hmod`, byte-identical to the port files
(`derivation-slice17.txt`).

**Terrain diagnosis before the final harness**
(`tools/probe-sweep12.sh`, `probe-sweep12-slice17.log`, EXIT:0): the
probe forceloaded fresh tiles past the slice-16 tiles (x
20608..24128, z -256..256) and measured the centre-column top **and**
the chunk +7,+7 column top before placing at every candidate,
requiring both low (y<=80, non-liquid/ice). AR accepted 23104,128
after skipping 18 candidates: the water@62 stretch 20800,0 through
22464,128 (14 sites, both tops water) plus 22592,-128 (centre-top
water@62, chunk+7 `minecraft:wildflowers@63`), 22720,0 (centre-top
`minecraft:grass_block@99` / chunk+7 `minecraft:oak_leaves@102`) and
22848,64 / 22976,-64 (both tops `none`); AS accepted 22976,0 after
17 skips (the water@62 stretch, 22720,128
(`minecraft:grass_block@105` / `@109`) and 22848,-128 (`none`)); AT
accepted 22592,64 after 14 skips, all on water@62 tops (20800,-64
through 22464,-128). Accepted sites, all exact counts: AR 23104,128
centre-top `minecraft:short_grass@66` (chunk+7
`minecraft:grass_block@65`, before=0, after=23, also basalt=24,
crimson_fence_gate=18, soul_lantern=4); AS 22976,0 centre-top
`minecraft:grass_block@75` (chunk+7 `minecraft:grass_block@65`,
before=0, after=35, also basalt=30, crimson_fence_gate=24,
soul_lantern=3); AT 22592,64 centre-top `minecraft:birch_leaves@75`
(chunk+7 `minecraft:birch_leaves@68`, before=0, after=11, also
basalt=11, crimson_fence_gate=6, soul_lantern=2). Conclusion: the
skips are terrain/start-check facts (the min/max-y and liquid-top
start checks refuse water/unloaded/high columns), not a carry defect
and not a pin assembler `None` — the identical delivered bytes place
exact at the low sites. No pool, processor or template change was
made.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only — slices 1-16 precedent for the port-relative script
path; every probe/e2e leg ran through `build-slot.sh` with
`BUILD_LOCAL` unset in the local slot form of the `tools/e2e.sh`
header (`run --step e2e`, which does not forward — all legs completed
locally under a slot lease, stated honestly), and no launcher rebuild
was needed because the bytes are unchanged — the slice-6 launcher game
in `~/.cache/horizon-e2e/11cd443/mns/` is a build of these same 0.1.3
bytes): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...`
(`evidence/mns/repin-11cd443/sdk-test-slice17.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks, centre-top AND chunk+7,+7 checks before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-16 legs green same run (shrine gold 0->10, sword gilded 0->79, arena stairs 0->190, 8 spawners, houses barrel, dragon/large trial+vaults, pillar depth-35, warped/copper/mega, giant/farm/train, grave/fungus/sandy, fungus2/warpfung/forge, warpfung2/pool/soul_fire, 2 wells + smoking_shrine, crimson_lava_well/warped_dome/large_blackstone_walls, circle_nether_brick/large_nether_brick/lava_pool, circle_blackstone/small_nether_brick/ruined_portal, bridge_1/leafy_rubble/medium_blackstone, bridge_2/bridge_3/large_blackstone_pillars); **AR**: bridge_4 site 23104,128 first candidate, centre-top `minecraft:short_grass@66`, chunk+7-top `minecraft:grass_block@65`, before polished_blackstone_bricks=**0**, after **23**, readback at `23103 31 124` = `minecraft:polished_blackstone_bricks`; **AS**: bridge_5 site 22976,0 first candidate, centre-top `minecraft:grass_block@75`, chunk+7-top `minecraft:grass_block@65`, before polished_blackstone_bricks=**0**, after **35**, readback at `22973 31 -1` = `minecraft:polished_blackstone_bricks`; **AT**: bridge_6 site 22592,64 first candidate, centre-top `minecraft:birch_leaves@75`, chunk+7-top `minecraft:birch_leaves@68`, before polished_blackstone_bricks=**0**, after **11**, readback at `22591 31 62` = `minecraft:polished_blackstone_bricks`; in-script unmodded control refuses bridge_4/bridge_5/bridge_6 with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from AQ to AT (newest): `SELFTEST: the placed mns:bridge_6 at anchor 22592 64 64 carries 11 polished_blackstone_bricks (threshold 5, exact template 11), and its signature position 22591 31 62 reads minecraft:polished_blackstone_bricks by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-12 forceload tiles east of x=20608
(20608..24128 in the e2e and the probe); probe/e2e legs ran in the
local slot form (`build-slot.sh run --step e2e`) with `BUILD_LOCAL`
unset and completed locally (no forwarded-to-remote failures this
slice; the `run --step e2e` form does not forward, stated honestly).
Probe script kept: `tools/probe-sweep12.sh`
(`probe-sweep12-slice17.log`: all three accepted with exact counts;
water/high/none skips kept as the terrain diagnosis). No screenshot
was taken (headless legs; no visual claim). Placed-in-game coverage
is now **42 of 52** structures.

### Slice 18 — remaining-structure placement sweep 13 (0.1.3 unchanged, evidence only)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-18 section;
`evidence/mns/repin-11cd443/derivation-slice18.txt`):
large_house_1 — its single 26.3-selected template (`1_21_9/houses/
large_house_1`, 47x45x21, start-pool processors
`mns:large_house_spawners`, land search `highest_land`) holds exactly
**1336 minecraft:polished_blackstone_bricks** (first [4,0,12]; also 629
nether_bricks, 411 warped_planks, 368 blackstone); assert 0 -> >=668
(half), subject to the probe confirming the reachable count for this
large piece. medium_house_2 — its single template (`1_21_5/houses/
medium_house_2`, 19x14x11, processors `mns:piglin_spawners`, land search
`lowest_land`) holds exactly **113
minecraft:polished_blackstone_bricks** (first [4,1,4]; also 89
blackstone, 85 crimson_planks); assert 0 -> >=56 (floor of half).
nether_tower — its single template (`1_21_4/nether_tower`, 23x46x23,
processors `minecraft:empty`, land search `highest_land`) holds exactly
**1030 minecraft:polished_blackstone** (first [1,3,1]; also 1016
deepslate_bricks, 625 cobbled_deepslate, 453 red_nether_bricks); assert
0 -> >=515 (half).

**Decode bounds checked before playing (patch-4 lesson):** all three
structures ship jigsaw `size` **1** (in the pin's 0..=20 depth bound,
`jigsaw_reach_in_range` in `crates/horizon-world/src/worldgen/
structure/start.rs:341-343`), no `max_distance_from_center` key (pin
default 80 horizontal / 4064 vertical at `start.rs:324-336`, both in
range 1..=128 / 1..=4064), `start_height` absolute 0, single-element
start pools of weight 1, no jigsaw blocks in any template (single piece
each), `horizon:start_checks` liquid=top, `no_liquid`. No decode-bound
defect applies; all three place on the delivered 0.1.3 bytes, so **no
package change** (sha256 `e413bfe4...61a3` before and after;
evidence-only slice, not a version). The packaged templates measure
26216/9896/34751 B in `mns.hmod`, byte-identical to the port files
(`derivation-slice18.txt`).

**Reachable-count confirmation for large_house_1 (probe, before the
final harness):** (`tools/probe-sweep13.sh`,
`probe-sweep13-slice18.log`, EXIT:0): AU placed at the first candidate
24192,0 and the anchor scans measured the **full 1336** — at the anchor
and at the site — with exact extras (nether_bricks=629, warped_planks
=411, blackstone=368). No clipping at the volume/scan bounds: the
threshold >=668 therefore stands as derived (half the exact template
count), and the final harness measured 1336 again. AV skipped 26240,64
and 26368,-64 (both tops `minecraft:water@62`), 26496,128
(`minecraft:grass_block@103` / `minecraft:birch_leaves@112`),
26624,-128 / 26752,0 / 26880,64 (both tops `none`), 27008,-64
(chunk+7-top `minecraft:oak_leaves@82`) and 27136,128 (chunk+7-top
`minecraft:water@62`), then accepted 27264,-128 exact. AW skipped
26240,-128 (both tops water@62), 26368,0 (both tops
`minecraft:stone@85`), 26496,64 / 26624,-64 / 26752,128 / 26880,-128
(both tops `none`) and 27008,0 (both tops water@62), then accepted
27136,64 exact. Conclusion: the skips are terrain/start-check facts,
not a carry defect and not a pin assembler `None` — the identical
delivered bytes place exact at the low sites. No pool, processor or
template change was made.

**Harness defect found and fixed in the forceload phase (not the
package):** the first modded attempt (`slice18-modded-prefix.log`,
E2E EXIT:5) forceloaded the probe's full tile range (24128..28288) and
died in the sweep-13 forceload loop after the 24768 column with a jq
`Cannot iterate over null` error (the ctl reply carried no `chat`
field under load; the pin's per-call bound is 256 chunks at
`crates/horizon-gameplay/src/commands/forceload.rs:113-115`, above
these 189-chunk tiles, and there is no cumulative bound in the
command). Fix in `tools/e2e.sh` only: the sweep-13 forceload loads the
accepted-site columns only (24128/24448/27008/27328, 16 tiles — the
slices 14/15 precedent of e2e tiles narrower than the probe range);
the rerun then passed the same lengths. No package bytes changed.

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only — slices 1-17 precedent for the port-relative script
path; every probe/e2e leg ran through `build-slot.sh` with
`BUILD_LOCAL` unset in the local slot form of the `tools/e2e.sh`
header (`run --step e2e`, which does not forward — all legs completed
locally under a slot lease, stated honestly), and no launcher rebuild
was needed because the bytes are unchanged — the slice-6 launcher game
in `~/.cache/horizon-e2e/11cd443/mns/` is a build of these same 0.1.3
bytes): unit **6 passed**, clippy `-D warnings` clean, fmt clean,
package built twice byte-identical (**0.1.3, 3,932,046 B,
`e413bfe4...61a3`**), `check` exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH CHECK:PASS`, `VERIFY:PASS ...
processors={'horizon:pillar': 9, 'horizon:spawner_mobs': 11,
'minecraft:rule': 15} ...`
(`evidence/mns/repin-11cd443/sdk-test-slice18.log`, `CHECK_EXIT:0`).

In game (launcher build at 11cd443 with 0.1.3, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback for signature positions, polled `ctl
block` readbacks, centre-top AND chunk+7,+7 checks before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-17 legs green same run (shrine gold 0->10, sword gilded 0->79, arena stairs 0->190, 8 spawners, houses barrel, dragon/large trial+vaults, pillar depth-35, warped/copper/mega, giant/farm/train, grave/fungus/sandy, fungus2/warpfung/forge, warpfung2/pool/soul_fire, 2 wells + smoking_shrine, crimson_lava_well/warped_dome/large_blackstone_walls, circle_nether_brick/large_nether_brick/lava_pool, circle_blackstone/small_nether_brick/ruined_portal, bridge_1/leafy_rubble/medium_blackstone, bridge_2/bridge_3/large_blackstone_pillars, bridge_4/bridge_5/bridge_6); **AU**: large_house_1 site 24192,0 first candidate, centre-top `minecraft:grass_block@72`, chunk+7-top `minecraft:grass_block@71`, before polished_blackstone_bricks=**0**, after **1336** (exact template count = probe reachable count, no clipping), readback at `24188 82 0` = `minecraft:polished_blackstone_bricks`; **AV**: medium_house_2 site 27264,-128 first candidate, centre-top `minecraft:oak_leaves@73`, chunk+7-top `minecraft:grass_block@70`, before polished_blackstone_bricks=**0**, after **113**, readback at `27262 80 -130` = `minecraft:polished_blackstone_bricks`; **AW**: nether_tower site 27136,64 first candidate, centre-top `minecraft:short_grass@71`, chunk+7-top `minecraft:grass_block@73`, before polished_blackstone=**0**, after **1030**, readback at `27130 74 63` = `minecraft:polished_blackstone`; in-script unmodded control refuses large_house_1/medium_house_2/nether_tower with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from AT to AW (newest): `SELFTEST: the placed mns:nether_tower at anchor 27136 64 64 carries 1030 polished_blackstone (threshold 515, exact template 1030), and its signature position 27130 74 63 reads minecraft:polished_blackstone by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-13 sites east of x=24128 (AU at 24192,0 in
the first forceload column past the slice-17 tiles; AV/AW at
27264,-128 / 27136,64 — the probe covered 24128..28288, the e2e loads
the accepted-site columns 24128/24448/27008/27328 after the prefix
timeout above); probe/e2e legs ran in the local slot form
(`build-slot.sh run --step e2e`) with `BUILD_LOCAL` unset and
completed locally (no forwarded-to-remote failures this slice; the
`run --step e2e` form does not forward, stated honestly). Probe script
kept: `tools/probe-sweep13.sh` (`probe-sweep13-slice18.log`: all three
accepted with exact counts — AU 1336 reachable confirmed; water/high/
none/chunk+7 skips kept as the terrain diagnosis). No screenshot was
taken (headless legs; no visual claim). Placed-in-game coverage is
now **45 of 52** structures.




### Slice 19 — remaining-structure placement sweep 14 (0.1.4, pool fix)

**Expectations stated before playing** (from the templates, measured
with `tools/nbt.py`; `tools/e2e.sh` header, slice-19 section;
`evidence/mns/repin-11cd443/derivation-slice19.txt`): all seven are
single-template size-1 ruins (no jigsaw blocks, processors
`minecraft:empty`, `horizon:start_checks` liquid=top, piece_limited
highest_land/no_liquid, start_height absolute 0). AX
very_small_blackstone — `very_small_blackstone_1` (3x5x2) holds exactly
**3 polished_blackstone_bricks** (first [1,1,0]); assert 0 -> >=2.
AY very_small_blackstone_2 — `_2` (2x5x4) holds **4
polished_blackstone_brick_slab** (first [0,1,3]); >=2. AZ
very_small_blackstone_3 — `_3` (2x5x3) holds **3
cracked_polished_blackstone_bricks** (first [0,1,1]); >=2. BA
very_small_blackstone_4 — `_4` (2x4x1) holds 1 each of cracked /
polished bricks, wall and stairs; signature cracked x1 (first [1,1,0]);
>=1. BB very_small_nether_brick — after patch 5 (below) its template is
`very_small_nether_brick_1` (3x4x3) holding **3
cracked_nether_bricks** (first [1,1,0]); >=2. BC
very_small_nether_brick_2 — `_2` (2x4x2) holds **2 nether_bricks**
(first [1,1,1]); >=1. BD very_small_nether_brick_3 — `_3` (2x4x2) holds
**3 cracked_nether_bricks** (first [1,1,0]); >=2. Counts are 1–4 cells,
so each threshold is paired with **two distinct polled `ctl block`
readbacks** (signature cell + a second distinct template block:
slab/cracked/polished/wall per id) so a single-cell coincidence cannot
pass.

**Pool re-check verdict (before playing): upstream defect, not reuse.**
The jar's `very_small_nether_brick` structure declares
`start_pool: mns:very_small_blackstone_start_pool`; the jar's own
`very_small_nether_brick_start_pool` -> `very_small_nether_brick_1` is
referenced by no structure (recorded as defect 6 under
`## Upstream defects fixed`). Fixed by `tools/apply_patches.py` patch 5
(red `POOL CHECK:FAIL` exit 1 -> green), bumped 0.1.3 -> **0.1.4**
(3,932,044 B, `bcab5b6f…575a`).

**Decode bounds checked before playing (patch-4 lesson):** all seven
ship jigsaw `size` **1** (in the pin's 0..=20 depth bound), no
`max_distance_from_center` key (pin defaults 80/4064), single-element
start pools weight 1, no jigsaw blocks. No decode-bound defect applies.

**Terrain diagnosis (probe, before the final harness):**
(`tools/probe-sweep14.sh`, `probe-sweep14-slice19.log`, EXIT:0):
forceloaded fresh tiles east of x=28288 (x 28288..30848, z -256..256),
centre-column top **and** chunk +7,+7 column top measured before
placing at every candidate, both low required, before=0 loop. AX
skipped 28352,0 (both tops `minecraft:water@62`), accepted 28480,64
exact 3. AY accepted 28736,128 first candidate exact 4. AZ accepted
29120,64 first candidate exact 3. BA accepted 29632,0 first candidate
exact 1. BB accepted 29632,0 (BA's site; centre-top then
`minecraft:polished_blackstone_brick_wall@68` from BA, still low;
before cracked_nether_bricks=0) exact 3 — the fixed pool places the
nether_brick_1 template, proving patch 5 in game. BC accepted
30016,128 first candidate exact 2. BD accepted 30016,128 (BC's site;
centre-top `minecraft:nether_brick_wall@75` from BC, before=0) exact 3.
All seven accepted with both readbacks; the only skips are
water/none/high tops — terrain facts, not carry defects. (One probe
harness bug kept in the log's history: the first probe run word-split
AX's candidate list into single coordinates and accepted nothing for
AX; fixed to quoted pairs and re-run clean — the kept log is the clean
run.)

Ladder (`tools/check.sh`, one slot lease with `BUILD_LOCAL=1` scoped
to that lease only — slices 1–18 precedent; the launcher-game rebuild
also ran in one `BUILD_LOCAL=1`-scoped lease, slices 1–6 precedent,
after one remote-forward attempt failed exit 127 on the relative
script path; every probe/e2e leg ran through `build-slot.sh` with
`BUILD_LOCAL` unset in the local slot form of the `tools/e2e.sh`
header (`run --step e2e`, which does not forward — all legs completed
locally under a slot lease, stated honestly)): unit **6 passed**,
clippy `-D warnings` clean, fmt clean, package built twice
byte-identical (**0.1.4, 3,932,044 B, `bcab5b6f…575a`**), `check`
exit 0, `fits` -> `11cd443  made for`,
`CHAIN/SPAWNER/TRIAL/DEPTH/POOL CHECK:PASS`, `VERIFY:PASS ...`
(`evidence/mns/repin-11cd443/sdk-test-slice19.log`, `CHECK_EXIT:0`;
`launcher-build-slice19.log`, `native-11cd443-5993f56a930c`, mns 0.1.4).

In game (launcher build at 11cd443 with 0.1.4, seed 20261105,
headless, anchor-aware scans at anchor/+16/+32 via `scan_max3`, a
+/-64 `find_grid` fallback, two polled `ctl block` readbacks per id,
centre-top AND chunk+7,+7 checks before placing):

| leg | result |
|---|---|
| modded (`e2e-launcher.log`) | **PASS + `E2E EXIT:0`** — slices 1-18 legs green same run (shrine gold 0->10, sword gilded 0->79, arena stairs 0->190, 8 spawners, houses barrel, dragon/large trial+vaults, pillar depth-35, warped/copper/mega, giant/farm/train, grave/fungus/sandy, fungus2/warpfung/forge, warpfung2/pool/soul_fire, 2 wells + smoking_shrine, crimson_lava_well/warped_dome/large_blackstone_walls, circle_nether_brick/large_nether_brick/lava_pool, circle_blackstone/small_nether_brick/ruined_portal, bridge_1/leafy_rubble/medium_blackstone, bridge_2/bridge_3/large_blackstone_pillars, bridge_4/bridge_5/bridge_6, large_house_1 1336, medium_house_2 113, nether_tower 1030); **AX**: site 28480,64 (28352,0 skipped, both tops water@62), centre-top `minecraft:spruce_leaves@69`, chunk+7-top `minecraft:sand@62`, before=**0**, after **3**, readbacks `28480 64 64` = polished_blackstone_bricks + `28480 64 65` = polished_blackstone_brick_slab; **AY**: site 28736,128 first candidate, centre-top `minecraft:grass_block@66`, chunk+7-top `minecraft:spruce_leaves@72`, before=**0**, after **4**, readbacks `28735 67 129` = polished_blackstone_brick_slab + `28735 68 128` = cracked_polished_blackstone_bricks; **AZ**: site 29120,64 first candidate, centre-top `minecraft:dark_oak_leaves@74`, chunk+7-top `minecraft:dark_oak_leaves@78`, before=**0**, after **3**, readbacks `29120 69 64` = cracked_polished_blackstone_bricks + `29120 69 63` = polished_blackstone_bricks; **BA**: site 29632,0 first candidate, centre-top `minecraft:sand@67`, chunk+7-top `minecraft:red_tulip@68`, before=**0**, after **1**, readbacks `29632 68 -1` = cracked_polished_blackstone_bricks + `29632 69 -1` = polished_blackstone_bricks; **BB**: site 29632,0 (BA's site), centre-top `minecraft:polished_blackstone_brick_wall@68`, chunk+7-top `minecraft:red_tulip@68`, before cracked_nether_bricks=**0**, after **3**, readbacks `29631 68 0` = cracked_nether_bricks + `29632 68 1` = nether_brick_slab — the patch-5 pool places `very_small_nether_brick_1`, not the blackstone template the jar wiring produced; **BC**: site 30016,128 first candidate, centre-top `minecraft:grass_block@72`, chunk+7-top `minecraft:grass_block@75`, before=**0**, after **2**, readbacks `30016 73 128` = nether_bricks + `30015 73 128` = nether_brick_slab; **BD**: site 30016,128 (BC's site), centre-top `minecraft:nether_brick_wall@75`, chunk+7-top `minecraft:grass_block@75`, before=**0**, after **3**, readbacks `30016 73 127` = cracked_nether_bricks + `30015 73 127` = nether_brick_wall; in-script unmodded control refuses all seven very_small ids with counts 0 |
| control (`e2e-launcher-control.log`, GAME=control) | **FAIL + `E2E EXIT:1`** — `There is no structure with type "mns:shrine"` |
| selftest (`e2e-launcher-selftest.log`, `LEG=launcher-selftest SELFTEST=structure`) | **FAIL + `E2E EXIT:1`** — inversion moved from AW to BD (newest): `SELFTEST: the placed mns:very_small_nether_brick_3 at anchor 30016 64 128 carries 3 cracked_nether_bricks (threshold 2, exact template 3), its signature position 30016 73 127 reads minecraft:cracked_nether_bricks by ctl block and its second-block position 30015 73 127 reads minecraft:nether_brick_wall by ctl block, so the assertion is alive` |

Harness facts: fresh sweep-14 sites east of x=28288 (the e2e loads the
accepted-site columns 28288..29888 after the slice-18 prefix lesson);
probe/e2e legs ran in the local slot form (`build-slot.sh run --step
e2e`) with `BUILD_LOCAL` unset and completed locally (no
forwarded-to-remote failures this slice; the `run --step e2e` form
does not forward, stated honestly). Probe script kept:
`tools/probe-sweep14.sh` (`probe-sweep14-slice19.log`: all seven
accepted with exact counts and both readbacks). No screenshot was
taken (headless legs; no visual claim). Placed-in-game coverage is
now **52 of 52** structures — the placement sweep is complete. The
arena gap `blocked(piece_limited-assemble-returns-none)` stands at
this pin and was **not** re-probed (pin unchanged); the
`equip_armor_stand_processor` gap likewise stands.

## Next slice

**Family:** sweep complete — no carried structure family remains.
The next mns slice is a **re-verification at the next pin**, not new
placement work.
**Exact gap line:** coverage rows "equip_armor_stand ×1 |
**blocked(no-moogs-surface|moogs_structures:equip_armor_stand_processor)**"
and the arena `blocked(piece_limited-assemble-returns-none)` restated
in the slice-19 section above (not re-probed at this pin).
**Why it fits the tier:** `data` tier — re-verification is the same
`/place structure` harness on the same carried data; a pin delta is
often exactly the missing assembler/processor surface, and campaign
rules re-check `blocked(...)` rows at every new pin before other work.
**In-game assertion:** at the next pin, re-run the full ladder and
`tools/e2e.sh` (slices 1–19 legs green same run, coverage still
52/52), then probe the arena placement: `/place structure` at a fresh
low site with centre-top AND chunk+7 checks, asserting the parsed
`ctl find-block` count goes 0 -> >= its template-derived threshold
(re-derive from the arena templates with `tools/nbt.py` first) with a
polled `ctl block` readback — replacing the fallback and re-recording
the verdict either way. Publishing 0.1.4 (the patch-5 fix) is the
orchestrator's step on PR #1974, not part of a slice.
