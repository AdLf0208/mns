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
| pins | Horizon `11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` + horizon-mixins `e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, `api = "0.2"`, `package_format` 6, version `0.1.3` (slice 6) |
| package | `mns.hmod` — 803 entries, 3,932,046 B, SHA-256 `e413bfe4a80dd8587093373776314706454a9442ff270a900fc9df9b116061a3` (built twice in one lease, byte-identical). Slice 3–5's 0.1.2 was `cf96c3a9…e6b2` (3,932,042 B); slice 2's 0.1.1 was `defe074e…e80` (3,929,572 B); slice 1's 0.1.0 was `e711862a…e97f` (3,928,285 B) |
| in-game | **PASS** at `11cd443`: shrine/sword/small_arena placed with exact template signature counts; unmodded control refuses; `SELFTEST=structure` fails as required. Slice 2 adds: all 8 placed small_arena spawners name a mob from the carried `small_arena_spawners` union in `SpawnData`, and the `mns:medium_house` houses barrel rolls items wholly inside the carried `mns:chests/houses` union. Slice 3 adds: placed `mns:dragon_arena` trial spawners carry the inline dragon configs (fingerprinted below) and its vaults read back `config.loot_table` `mns:vaults/dragon_arena/main` ×2 / `main_ominous` ×1. Slice 4 adds: placed `mns:large_arena` trial spawners carry the inline large configs (normal ×4 fingerprinted below; the carried `simultaneous_mobs: 2.0` is the pin default and its encoder omits it) and its vaults read back `config.loot_table` `mns:vaults/large_arena/main` ×4  Slice 5 adds: at the buried 768 site the large_arena pillar triggers are all replaced (orange count 0 after placement) and a depth-35 randomizer column (13 deepslate cells) grows below a placed chiseled_deepslate sheet base in a disclosed carved shaft (y34..y0, terminator land at y-1). Slice 6 adds: placed `mns:warped_house` (78/78 warped_planks), `mns:copper_tower` (111/111 mud_bricks) and `mns:mega_fortress` (4,885 red_nether_bricks in radius, red triggers 0, derived-square spawner naming skeleton; 9 of 52 structures now placed in game) |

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

## The port (files)

| file | role |
|---|---|
| `horizon-mod.toml`, `Cargo.toml` | flat native package, pin `11cd443`, version 0.1.3 |
| `src/runtime.rs` | pure classification routes, 1.65× spacing rule, status readout; 6 unit tests |
| `src/lib.rs` | the one `impl Hooks`: `/mns`, `/mns status` |
| `data/mns/…`, `assets/mns/…` | the carry (796 files) + chain patch |
| `LICENSE`, `LICENSE-NOTICE.md` | LGPL-3.0-only attribution (package carries both) |
| `tools/inventory.py` | jar census → evidence `inventory.json` |
| `tools/apply_patches.py --check` | chain rename + spawner id-restore rule + trial-config inlining + jigsaw depth cap 20 (each red→green above) |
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
| warped_house, copper_tower, mega_fortress structures | tested | in-game legs K/L/M (slice-6 section): warped_planks 0→**78** (exact), mud_bricks 0→**111** (exact), red_nether_bricks 0→**4,885** with red triggers 0 and derived-square spawner in the pillars_armored union; 9 of 52 structures placed in game |
| other 43 structures | carried (data-route) | carry `unsupported: {}` + `verify_content.py` type census; per-structure placement continues in the next slice |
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

## Next slice

**Family:** remaining-structure placement sweep, continued — prove
three more carried structures place in game with their template
signatures.
**Exact gap line:** coverage row "other 43 structures | carried
(data-route) | carry `unsupported: {}` + `verify_content.py` type
census; per-structure placement continues in the next slice".
**Why it fits the tier:** `data` tier — the structures are already
carried data on the vanilla jigsaw route proven by slices 1-6; the
assertion places them through the same `/place structure` harness,
no new code surface. Pick single-template size-1 structures first
(deterministic exact counts): measured candidates from the slice-6
template census are `mns:giant_skull` (1_21_9 template holds 70
nether_wart_block; assert 0 -> >=35 at a fresh east site),
`mns:nether_wart_farm` (63 nether_wart, 64 soul_sand, single template;
assert nether_wart 0 -> >=31) and `mns:train` (102
gilded_blackstone, single template; assert 0 -> >=51 at a site far
from the slice-1 sword site so before=0 holds).
**In-game assertion:** place each of the three at an anchor-aware
land site (before=0 for its signature block, searches scan
anchor/+16/+32 and a +/-64 grid), assert the parsed `ctl find-block`
count goes 0 -> >= the template-derived threshold and a signature
block read back by polled `ctl block`; the unmodded control refuses
each id with count 0, slices 1-6 legs green same run, and a
`SELFTEST=structure` inverted leg fails on the newest placement.
