# Moog's Nether Structures (mns) for Horizon

A port of **MoogsNetherStructures 3.1.1** (FinnSetchell/MoogsNetherStructures2, author FinnDog,
credits Phantax) to Horizon 26.3 as one flat SDK package (mod API `0.2`).

The jar is data-only: 52 Nether structures, 42 structure sets, 168 template pools, 12 processor
lists, 476 structure templates, 34 loot tables, 5 biome tags and 7 lang keys. They are carried to
26.3 by `horizon-port-pack`: the required `moogs_structures` library's Nether jigsaw type becomes
`minecraft:jigsaw` with `horizon:start_checks`, `horizon:piece_limited` and (where the jar sets it)
`horizon:enhanced_terrain_adaptation`; its `advanced_random_spread` becomes
`minecraft:random_spread` at 1.65x spacing; its versioned pool elements become
`minecraft:single_pool_element`; its spawner, pillar, trial-spawner and vault processors become
`horizon:spawner_mobs`, `horizon:pillar` and `minecraft:rule` + `horizon:edit`.

The structures are executed by the game's own jigsaw assembler from the carried data; the only
native code is the `/mns status` readout over the pure classification rules in the runtime.

The e2e harness (`tools/e2e.sh`) places every carried structure in a real game and rolls carried
container loot tables from placed containers (the houses, uncommon, treasure, small_arena, arena,
the eight mega_fortress tables named by its templates, the arenas' vault reward tables, opened
with their own trial keys, and the arenas' trial-spawner reward tables, ejected after a full wave
fight), asserting each roll is non-empty and wholly inside
the table's item union; the inverted `SELFTEST` leg proves the assertions can fail.

**Licence: LGPL-3.0-only** (the jar's `META-INF/neoforge.mods.toml` and the upstream `LICENSE`).
Local-only until the campaign owner approves publishing; see `LICENSE-NOTICE.md`.

## Layout

```text
mns.hmod                 # the delivered package (port root, never target/)
  horizon-mod.toml       # the only manifest: id/version/api/side/capabilities + [native] pin
  Cargo.toml             # horizon-mod-api from .horizon/sdk/ (fetched, never shipped)
  src/lib.rs             # the one #[mod_api::horizon_mod] impl Hooks: /mns, /mns status
  src/runtime.rs         # the pure classification routes, 1.65x spacing rule, vault union, status readout; 7 tests
  assets/mns/            # carried lang + icon
  data/mns/              # 796 carried files: structures, sets, pools, processors, templates,
                         #   loot tables, biome tags, trial-spawner/vault configs
  LICENSE, LICENSE-NOTICE.md
tools/                   # carry/verify tooling (inventory.py, nbt.py, apply_patches.py,
                         #   verify_content.py, check.sh, e2e.sh, probe scripts)
notes.md                 # behaviour, class/tier, licence, every slice's verification, gaps
```

The upstream jar is kept as evidence in `ports/_shared/licence-cache/`; the source-map row is
`ports/_shared/source-map/atm10-sources.csv`.
