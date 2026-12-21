#!/usr/bin/env python3
"""Apply the hand patches the raw carry needs, idempotently.

    python3 tools/apply_patches.py [--check]

Patch 1: `minecraft:chain` -> `minecraft:iron_chain` inside the gzipped
structure templates. 26.3 renamed the block; the template reader turns an
unknown id into air, so every hanging chain in the jar's 147 affected
templates would silently vanish (the mvs/betterdungeons precedent). The patch
is a length-prefixed string substitution on the decompressed NBT, re-gzipped
with mtime=0: every other byte is the carry's.

Patch 2 (slice 2): after every `horizon:spawner_mobs` processor in the
carried processor lists, a `minecraft:rule` that merges
`id: minecraft:mob_spawner` back into the spawner block entity
(`horizon:edit` on `minecraft:spawner`). Measured in game at the pin: the
pin's `horizon:spawner_mobs` replaces the whole block-entity NBT with one
that has SpawnData/SpawnPotentials but no `id`
(`crates/horizon-world/src/worldgen/structure/processor.rs` `SpawnerMobs::nbt`),
and the live loader refuses a block entity without an `id`
(`crates/horizon-client/src/save.rs` `decode_block_entity_for_block`), so
placed spawners lost their block entity entirely (`data get block`:
"The target block is not a block entity") while a natural dungeon spawner
read back fine. The rule runs after the spawner processor in the same list
and merges only the id in; the mob pick, weights and fields stay the pin
processor's.

Patch 3 (slice 3): inline the trial-spawner configs in the carried
`minecraft:rule` + `horizon:edit` processors (`dragon_arena_pillars`,
`large_arena_pillars`). Measured in game at the pin: the processor does
run, but the live trial-spawner block entity drops a *string* config id
the pin's trial-config registry does not know
(`crates/horizon-client/src/mobs/trial_spawner.rs` slot decode,
:531-539: `registry(&id)?` -> `unwrap_or_default()`, and `save` then
omits the slot), and that registry is loaded only from the prepared
vanilla root (`world_rest.rs:164` `load_registry(root)`,
`trial_spawner.rs:174-214` walks `<root>/data/<ns>/trial_spawner`), never
from a mod package's data overlay — so `data get block ... normal_config`
read back the template placeholder (`spawn_data:{entity:{}}`, no config)
for every placed dragon_arena trial spawner, while the same merge with a
vanilla id (`minecraft:trial_chamber/breeze/normal`) persisted and an
inline compound persisted too (probe-trial-be-slice3.log). The inline
form (`TrialConfig::decode` on a compound, `trial_spawner.rs:540-543`)
keeps the exact carried config values, so the patch replaces each string
`normal_config`/`ominous_config` in rule edit data with the contents of
`data/mns/trial_spawner/<path>.json`. The saved block entity then carries
the config inline instead of by registry reference (the pin has no route
for a mod-namespaced reference); gameplay values are identical.

Patch 4 (slice 6): cap a carried structure's jigsaw `size` (depth) at 20.
Measured in game at the pin: `mns:mega_fortress` (jar `size` 128, widened by
the moogs library's own structure type) refused `/place structure` at every
one of 13 chunks (probe-mega2-slice6.log: `Failed to place structure`, 0
blocks placed). Root cause in the pin decode
(`crates/horizon-world/src/worldgen/structure/start.rs`
`jigsaw_reach_in_range`): a `minecraft:jigsaw` definition whose depth is
outside `0..=20` (vanilla `JigsawStructure`'s codec bound) decodes to
`StructureKind::Unsupported("minecraft:jigsaw")`, and `generate` returns
None for it before the piece-limited assembler ever runs — the carry mapped
the library type onto `minecraft:jigsaw` but kept the library's 128. The
patch caps any carried jigsaw depth above 20 at 20, the deepest layout the
pin can assemble (the betterfortresses precedent: jar 46 -> 20). Semantic
difference: the fortress is shallower than the jar's depth-128 layout; the
start piece, pools, processors and the 128-block max distance are unchanged.

Patch 5 (slice 19): rewire `mns:very_small_nether_brick` to its own start
pool. Measured in the jar (MoogsNetherStructures 3.1.1): the structure
declares `start_pool: mns:very_small_blackstone_start_pool`, so it places
the `very_small_blackstone_1` template, while the jar also ships
`mns:very_small_nether_brick_start_pool` -> `very_small_nether_brick_1`
(a coherent 3x4x3 nether-brick ruin) referenced by no structure. Every
sibling follows 1:1 naming (`very_small_blackstone` -> blackstone_1,
`very_small_nether_brick_2` -> nether_brick_2, ...), so the wiring is an
upstream copy-paste defect, not reuse, and the carry replicated it
faithfully (`derivation-slice19.txt`). The patch sets the structure's
`start_pool` to `mns:very_small_nether_brick_start_pool`; everything
else (size, checks, set membership) is unchanged.

Patch 6 (slice 20, re-cut to 7ec3f5b): cap a carried structure's
horizontal `max_distance_from_center` at 116 (128 - 12). Measured in
game hosted at 7ec3f5b (run 49805744550): `mns:small_arena` refused
`/place structure` -> "Failed to place structure" although the same
bytes placed at the retired pin 11cd443. Root cause in the pin decode
(`crates/horizon-world/src/worldgen/structure/start.rs` `jigsaw_in_range`
at 7ec3f5b, added since 11cd443): horizontal reach plus the terrain
adaptation's edge (12 unless `none`, vanilla `MAX_TOTAL_STRUCTURE_RANGE`)
must not exceed 128, and 43 of the 52 carried definitions declare
horizontal 128 with `beard_thin`/`beard_box` (9 are `terrain_adaptation:
none` and stay at 128). A definition outside the bound decodes to
`StructureKind::Unsupported` and places nothing. The patch writes
`{"horizontal": 116, "vertical": <unchanged>}` so exactly the constrained
value moves. Semantic difference: a layout may extend 116 blocks from its
centre instead of 128; the start piece, pools, processors, depth and
terrain adaptation are unchanged.
"""

from __future__ import annotations

import gzip
import json
import sys
from pathlib import Path

PORT = Path(__file__).resolve().parent.parent
STRUCTURES = PORT / "data" / "mns" / "structure"
STRUCTURE_DEFS = PORT / "data" / "mns" / "worldgen" / "structure"
PROCESSORS = PORT / "data" / "mns" / "worldgen" / "processor_list"
# Vanilla `JigsawStructure`'s codec bound on depth (`size`), applied by the
# pin decode before the piece-limited assembler (`jigsaw_reach_in_range`).
MAX_JIGSAW_DEPTH = 20
# The pin's `MAX_TOTAL_STRUCTURE_RANGE` bound on horizontal reach: the
# structure's `max_distance_from_center.horizontal` plus the terrain
# adaptation's edge (12 unless `none`) must not exceed 128
# (`jigsaw_in_range` at 7ec3f5b, `crates/horizon-world/src/worldgen/
# structure/start.rs`; vanilla `JigsawStructure.verifyRange`).
MAX_TOTAL_STRUCTURE_RANGE = 128
TERRAIN_EDGE = 12
# Patch 5 (slice 19): structure stem -> the start pool it must declare.
# The jar wires `very_small_nether_brick` to the blackstone start pool and
# leaves its own pool/template dead (see derivation-slice19.txt).
EXPECTED_START_POOLS = {
    "very_small_nether_brick": "mns:very_small_nether_brick_start_pool",
}
CHAIN = b"\x00\x0fminecraft:chain"
IRON_CHAIN = b"\x00\x14minecraft:iron_chain"

SPAWNER_ID_RESTORE = {
    "processor_type": "minecraft:rule",
    "rules": [
        {
            "input_predicate": {
                "predicate_type": "minecraft:blockstate_match",
                "block_state": {"id": "minecraft:spawner"},
            },
            "location_predicate": {"predicate_type": "minecraft:always_true"},
            "output_state": {"id": "minecraft:spawner"},
            "block_entity_modifier": {
                "type": "horizon:edit",
                "remove": [],
                "data": {"id": "minecraft:mob_spawner"},
            },
        }
    ],
}


def uncapped_depths() -> list[tuple[Path, int]]:
    """(definition, jar depth) pairs above the pin's jigsaw depth bound."""
    bad = []
    for path in sorted(STRUCTURE_DEFS.glob("*.json")):
        doc = json.loads(path.read_text())
        size = doc.get("size")
        if isinstance(size, int) and size > MAX_JIGSAW_DEPTH:
            bad.append((path, size))
    return bad


def horizontal_reach(doc: dict) -> int:
    """The definition's `max_distance_from_center` horizontal value."""
    value = doc.get("max_distance_from_center", 128)
    if isinstance(value, dict):
        return int(value.get("horizontal", 0))
    return int(value)


def overreaching_structures() -> list[tuple[Path, int, str]]:
    """(definition, horizontal reach, terrain adaptation) triples the pin
    refuses: reach + the terrain edge (12 unless `none`) must be <= 128."""
    bad = []
    for path in sorted(STRUCTURE_DEFS.glob("*.json")):
        doc = json.loads(path.read_text())
        reach = horizontal_reach(doc)
        terrain = doc.get("terrain_adaptation", "none")
        edge = 0 if terrain == "none" else TERRAIN_EDGE
        if reach + edge > MAX_TOTAL_STRUCTURE_RANGE:
            bad.append((path, reach, terrain))
    return bad


def patch_reach() -> int:
    patched = 0
    for path, _reach, _terrain in overreaching_structures():
        doc = json.loads(path.read_text())
        value = doc.get("max_distance_from_center", 128)
        vertical = value.get("vertical", 128) if isinstance(value, dict) else value
        doc["max_distance_from_center"] = {
            "horizontal": MAX_TOTAL_STRUCTURE_RANGE - TERRAIN_EDGE,
            "vertical": vertical,
        }
        path.write_text(json.dumps(doc, indent=2) + "\n")
        patched += 1
    return patched


def miswired_start_pools() -> list[tuple[Path, object, str]]:
    """(definition, declared start_pool, expected pool) triples patch 5 fixes."""
    bad = []
    for stem, wanted in sorted(EXPECTED_START_POOLS.items()):
        path = STRUCTURE_DEFS / f"{stem}.json"
        doc = json.loads(path.read_text())
        if doc.get("start_pool") != wanted:
            bad.append((path, doc.get("start_pool"), wanted))
    return bad


def patch_start_pools() -> int:
    patched = 0
    for path, _declared, wanted in miswired_start_pools():
        doc = json.loads(path.read_text())
        doc["start_pool"] = wanted
        path.write_text(json.dumps(doc, indent=2) + "\n")
        patched += 1
    return patched


def patch_depths() -> int:
    patched = 0
    for path, _jar_depth in uncapped_depths():
        doc = json.loads(path.read_text())
        doc["size"] = MAX_JIGSAW_DEPTH
        path.write_text(json.dumps(doc, indent=2) + "\n")
        patched += 1
    return patched


def patch(path: Path) -> bool:
    raw = path.read_bytes()
    body = gzip.decompress(raw) if raw[:2] == b"\x1f\x8b" else raw
    if CHAIN not in body:
        return False
    body = body.replace(CHAIN, IRON_CHAIN)
    out = gzip.compress(body, compresslevel=9, mtime=0)
    path.write_bytes(out)
    return True


def spawner_lists_missing_restore() -> list[Path]:
    missing = []
    for path in sorted(PROCESSORS.glob("*.json")):
        processors = json.loads(path.read_text()).get("processors", [])
        for i, proc in enumerate(processors):
            if proc.get("processor_type") != "horizon:spawner_mobs":
                continue
            nxt = processors[i + 1] if i + 1 < len(processors) else None
            if nxt != SPAWNER_ID_RESTORE:
                missing.append(path)
                break
    return missing


TRIAL_CONFIG_KEYS = ("normal_config", "ominous_config")


def inline_trial_config(config_id: str):
    """The carried registry file for `mns:<path>`, as a dict, or None."""
    if ":" not in config_id:
        return None
    ns, path = config_id.split(":", 1)
    file = PORT / "data" / ns / "trial_spawner" / f"{path}.json"
    if not file.exists():
        return None
    return json.loads(file.read_text())


def trial_refs_not_inlined() -> list[tuple[Path, str]]:
    """(list, config id) pairs whose rule edit data still names a trial
    config by string id instead of carrying it inline (patch 3)."""
    bad = []
    for path in sorted(PROCESSORS.glob("*.json")):
        processors = json.loads(path.read_text()).get("processors", [])
        for proc in processors:
            if proc.get("processor_type") != "minecraft:rule":
                continue
            for rule in proc.get("rules", []):
                data = rule.get("block_entity_modifier", {}).get("data", {})
                for key in TRIAL_CONFIG_KEYS:
                    value = data.get(key)
                    if isinstance(value, str):
                        bad.append((path, value))
    return bad


def patch_trial_lists() -> int:
    patched = 0
    for path in sorted(PROCESSORS.glob("*.json")):
        doc = json.loads(path.read_text())
        changed = False
        for proc in doc.get("processors", []):
            if proc.get("processor_type") != "minecraft:rule":
                continue
            for rule in proc.get("rules", []):
                data = rule.get("block_entity_modifier", {}).get("data", {})
                for key in TRIAL_CONFIG_KEYS:
                    value = data.get(key)
                    if isinstance(value, str):
                        inline = inline_trial_config(value)
                        if inline is None:
                            raise SystemExit(f"no carried trial config for {value}")
                        data[key] = inline
                        changed = True
        if changed:
            path.write_text(json.dumps(doc, indent=2) + "\n")
            patched += 1
    return patched


def patch_spawner_lists() -> int:
    patched = 0
    for path in spawner_lists_missing_restore():
        doc = json.loads(path.read_text())
        processors = doc["processors"]
        out = []
        for i, proc in enumerate(processors):
            out.append(proc)
            if proc.get("processor_type") == "horizon:spawner_mobs":
                nxt = processors[i + 1] if i + 1 < len(processors) else None
                if nxt != SPAWNER_ID_RESTORE:
                    out.append(json.loads(json.dumps(SPAWNER_ID_RESTORE)))
        doc["processors"] = out
        path.write_text(json.dumps(doc, indent=2) + "\n")
        patched += 1
    return patched


def main() -> int:
    check = "--check" in sys.argv
    patched = 0
    remaining = []
    for path in sorted(STRUCTURES.rglob("*.nbt")):
        raw = path.read_bytes()
        body = gzip.decompress(raw) if raw[:2] == b"\x1f\x8b" else raw
        if CHAIN in body:
            remaining.append(path)
            if not check and patch(path):
                patched += 1
    missing = spawner_lists_missing_restore()
    trial_bad = trial_refs_not_inlined()
    depth_bad = uncapped_depths()
    pool_bad = miswired_start_pools()
    reach_bad = overreaching_structures()
    if check:
        bad = False
        if remaining:
            print(
                f"CHAIN CHECK:FAIL {len(remaining)} templates still name minecraft:chain"
            )
            for path in remaining[:5]:
                print(f"  {path.relative_to(PORT)}")
            bad = True
        else:
            print("CHAIN CHECK:PASS no template names minecraft:chain")
        if missing:
            print(
                f"SPAWNER CHECK:FAIL {len(missing)} processor lists carry "
                "horizon:spawner_mobs without the mob_spawner id-restore rule"
            )
            for path in missing:
                print(f"  {path.relative_to(PORT)}")
            bad = True
        else:
            print(
                "SPAWNER CHECK:PASS every horizon:spawner_mobs is followed "
                "by the mob_spawner id-restore rule"
            )
        if trial_bad:
            print(
                f"TRIAL CHECK:FAIL {len(trial_bad)} trial config references "
                "still name a config by string id (the pin drops mod-id "
                "references at block-entity load)"
            )
            for path, cid in trial_bad[:5]:
                print(f"  {path.relative_to(PORT)} {cid}")
            bad = True
        else:
            print(
                "TRIAL CHECK:PASS every trial config in rule edit data is "
                "inlined from its carried registry file"
            )
        if depth_bad:
            print(
                f"DEPTH CHECK:FAIL {len(depth_bad)} structure(s) carry a "
                f"jigsaw depth above {MAX_JIGSAW_DEPTH} (the pin decodes "
                "depth outside 0..=20 to Unsupported and places nothing)"
            )
            for path, jar_depth in depth_bad:
                print(f"  {path.relative_to(PORT)} size={jar_depth}")
            bad = True
        else:
            print(
                f"DEPTH CHECK:PASS every carried jigsaw depth is <= "
                f"{MAX_JIGSAW_DEPTH}"
            )
        if pool_bad:
            print(
                f"POOL CHECK:FAIL {len(pool_bad)} structure(s) declare a "
                "start pool that is not their own (patch 5: the jar wires "
                "very_small_nether_brick to the blackstone start pool and "
                "leaves its own pool/template dead)"
            )
            for path, declared, wanted in pool_bad:
                print(
                    f"  {path.relative_to(PORT)} start_pool={declared} "
                    f"(expected {wanted})"
                )
            bad = True
        else:
            print(
                "POOL CHECK:PASS every patch-5 structure declares its own "
                "start pool"
            )
        if reach_bad:
            print(
                f"RANGE CHECK:FAIL {len(reach_bad)} structure(s) declare a "
                f"horizontal reach beyond the pin's {MAX_TOTAL_STRUCTURE_RANGE} "
                f"- {TERRAIN_EDGE} terrain edge (the pin decodes them to "
                "Unsupported and places nothing)"
            )
            for path, reach, terrain in reach_bad[:5]:
                print(
                    f"  {path.relative_to(PORT)} horizontal={reach} "
                    f"terrain_adaptation={terrain}"
                )
            bad = True
        else:
            print(
                "RANGE CHECK:PASS every carried horizontal reach fits the "
                "pin's 128 - terrain edge bound"
            )
        return 1 if bad else 0
    patched += patch_spawner_lists()
    patched += patch_trial_lists()
    patched += patch_depths()
    patched += patch_start_pools()
    patched += patch_reach()
    print(f"patched {patched} templates/lists")
    return 0


if __name__ == "__main__":
    sys.exit(main())
