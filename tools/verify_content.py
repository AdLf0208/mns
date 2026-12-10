#!/usr/bin/env python3
"""Static fidelity check: the carried package content against the jar inventory
and the prepared 26.3 tables.

    python3 tools/verify_content.py [--resources DIR]

Fails on the first difference that would change what generates: a structure
not on the vanilla jigsaw route, a spread the carry did not scale by 1.65, a
pool element naming a missing template, a template palette id 26.3 does not
have, a processor type the game does not read, a remaining minecraft:chain.
"""

from __future__ import annotations

import argparse
import collections
import gzip
import json
import sys
import zipfile
from pathlib import Path

PORT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(PORT / "tools"))

import nbt  # noqa: E402

DEFAULT_JAR = PORT.parent / "_shared/licence-cache/MoogsNetherStructures-universal-1.21-3.1.1.jar"
DEFAULT_RES = Path("/home/adlf/Desktop/horizon/.local/horizon-client/26.3")
CHAIN = b"\x00\x0fminecraft:chain"

# Processor types the 26.3 game reads in a structure's processor lists
# (horizon-world processor.rs at the pin), as the carry writes them.
KNOWN_PROCESSORS = {
    "minecraft:rule",
    "minecraft:block_ignore",
    "horizon:spawner_mobs",
    "horizon:pillar",
    "horizon:edit",
    "horizon:close_off_fluid_sources",
}


class Failure(Exception):
    pass


def need(condition: bool, message: str) -> None:
    if not condition:
        raise Failure(message)


def known_blocks(resources: Path) -> set[str]:
    facts = json.loads((resources / "facts.json").read_text(encoding="utf-8"))
    return {row[0] for row in facts["states"]}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--resources", type=Path, default=DEFAULT_RES)
    ap.add_argument("--jar", type=Path, default=DEFAULT_JAR)
    args = ap.parse_args()

    try:
        inventory = json.loads(
            (PORT.parent / "_shared/evidence/mns/inventory.json").read_text(encoding="utf-8")
        )
        jar = zipfile.ZipFile(args.jar)
        blocks = known_blocks(args.resources)
        data = PORT / "data" / "mns"

        structures = sorted((data / "worldgen/structure").glob("*.json"))
        need(len(structures) == len(inventory["structures"]), f"structures {len(structures)} != jar {len(inventory['structures'])}")
        for path in structures:
            doc = json.loads(path.read_text(encoding="utf-8"))
            need(doc.get("type") == "minecraft:jigsaw", f"{path.name}: type {doc.get('type')!r} is not the carried jigsaw route")

        jar_sets = {s["id"]: s for s in inventory["structure_sets"]}
        sets = sorted((data / "worldgen/structure_set").glob("*.json"))
        need(len(sets) == len(jar_sets), f"structure sets {len(sets)} != jar {len(jar_sets)}")
        for path in sets:
            doc = json.loads(path.read_text(encoding="utf-8"))
            placement = doc.get("placement", {})
            need(placement.get("type") == "minecraft:random_spread", f"{path.name}: placement {placement.get('type')!r}")
            jar_set = jar_sets["mns:" + path.name[:-5]]
            scale = lambda v: int(v * 1.65 + 0.5)  # carry rounds half up (148.5 -> 149)
            need(placement.get("spacing") == scale(jar_set["spacing"]), f"{path.name}: spacing {placement.get('spacing')} != 1.65x jar")
            need(placement.get("separation") == scale(jar_set["separation"]), f"{path.name}: separation {placement.get('separation')} != 1.65x jar")

        pools = sorted((data / "worldgen/template_pool").rglob("*.json"))
        need(len(pools) == inventory["pool_files"] if "pool_files" in inventory else len(pools) == 168, f"pools {len(pools)}")
        missing = []
        for path in pools:
            doc = json.loads(path.read_text(encoding="utf-8"))
            stack = [doc]
            while stack:
                value = stack.pop()
                if isinstance(value, dict):
                    if isinstance(value.get("location"), str) and value["location"].startswith("mns:"):
                        rel = value["location"][4:]
                        if not (data / "structure" / (rel + ".nbt")).exists():
                            missing.append(value["location"])
                    stack.extend(value.values())
                elif isinstance(value, list):
                    stack.extend(value)
        need(not missing, f"pool locations without templates: {missing[:5]}")

        processor_types = collections.Counter()
        for path in sorted((data / "worldgen/processor_list").glob("*.json")):
            doc = json.loads(path.read_text(encoding="utf-8"))
            for proc in doc.get("processors", []):
                processor_types[proc.get("processor_type")] += 1
        unknown = {t for t in processor_types if t not in KNOWN_PROCESSORS}
        need(not unknown, f"processor types the game does not read: {unknown}")
        need("moogs_structures:equip_armor_stand_processor" not in processor_types, "equip_armor_stand was not dropped")

        templates = sorted((data / "structure").rglob("*.nbt"))
        need(len(templates) == inventory["templates_total"], f"templates {len(templates)} != jar {inventory['templates_total']}")
        unknown_blocks = collections.Counter()
        for path in templates:
            body = gzip.decompress(path.read_bytes())
            need(CHAIN not in body, f"{path}: still names minecraft:chain")
            for block_id in nbt.structure_facts(str(path))["blocks"]:
                if block_id and block_id not in blocks:
                    unknown_blocks[block_id] += 1
        need(not unknown_blocks, f"palette blocks unknown to 26.3: {dict(unknown_blocks.most_common(5))}")

        loot = sorted((data / "loot_table").rglob("*.json"))
        need(len(loot) == len(inventory["loot_tables"]), f"loot tables {len(loot)} != jar {len(inventory['loot_tables'])}")

        # The jar hash the inventory recorded must still be the jar on disk.
        import hashlib

        need(hashlib.sha256(args.jar.read_bytes()).hexdigest() == inventory["jar_sha256"], "jar hash drifted from inventory")
    except Failure as exc:
        print(f"VERIFY:FAIL {exc}")
        return 1
    print(
        f"VERIFY:PASS structures={len(structures)} sets={len(sets)} pools={len(pools)} "
        f"processors={dict(processor_types)} templates={len(templates)} loot={len(loot)}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
