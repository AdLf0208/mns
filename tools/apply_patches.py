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
"""

from __future__ import annotations

import gzip
import json
import sys
from pathlib import Path

PORT = Path(__file__).resolve().parent.parent
STRUCTURES = PORT / "data" / "mns" / "structure"
PROCESSORS = PORT / "data" / "mns" / "worldgen" / "processor_list"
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
        return 1 if bad else 0
    patched += patch_spawner_lists()
    print(f"patched {patched} templates/lists")
    return 0


if __name__ == "__main__":
    sys.exit(main())
