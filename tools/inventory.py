#!/usr/bin/env python3
"""Jar inventory for MoogsNetherStructures 3.1.1 (the ATM10 jar).

Reads the jar only (no Java, no decompiling) and writes
ports/_shared/evidence/mns/inventory.json: every structure definition with its
type/biomes/start pool, structure sets, pool element types, processor types,
loot tables, biome tags, template counts per version folder, and the palette
signature counts of the templates the e2e will place (used to derive the
in-game thresholds).

    python3 tools/inventory.py [--jar PATH] [--out PATH]
"""

from __future__ import annotations

import argparse
import collections
import hashlib
import json
import sys
import zipfile
from pathlib import Path

PORT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(PORT / "tools"))

import nbt  # noqa: E402

DEFAULT_JAR = PORT.parent / "_shared/licence-cache/MoogsNetherStructures-universal-1.21-3.1.1.jar"

# Templates whose palettes the e2e thresholds derive from. The e2e places
# mns:shrine (size 1, single start template) and mns:sword, so their start-pool
# templates' signature blocks are counted here.
SIGNATURE_TEMPLATES = [
    "data/mns/structure/1_21_0/shrine.nbt",
    "data/mns/structure/1_21_0/sword.nbt",
]


def load(archive: zipfile.ZipFile, name: str):
    return json.loads(archive.read(name))


def template_facts(archive: zipfile.ZipFile, name: str) -> dict:
    import io

    raw = archive.read(name)
    if raw[:2] == b"\x1f\x8b":
        import gzip

        raw = gzip.decompress(raw)
    reader = nbt.Reader(raw)
    tag = reader.u8()
    if tag != nbt.TAG_COMPOUND:
        raise ValueError(f"{name}: root tag {tag} is not a compound")
    reader.string()
    root = nbt._payload(reader, nbt.TAG_COMPOUND)
    palette = [entry.get("Name", "?") for entry in root.get("palette", [])]
    counts = collections.Counter()
    for block in root.get("blocks", []):
        state = block.get("state", 0)
        if 0 <= state < len(palette):
            counts[palette[state]] += 1
    return {
        "size": root.get("size"),
        "palette": sorted(set(palette)),
        "block_counts": dict(counts.most_common()),
        "entities": len(root.get("entities", [])),
        "has_minecraft_chain": "minecraft:chain" in palette,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--jar", type=Path, default=DEFAULT_JAR)
    ap.add_argument("--out", type=Path, default=PORT.parent / "_shared/evidence/mns/inventory.json")
    args = ap.parse_args()

    archive = zipfile.ZipFile(args.jar)
    names = archive.namelist()
    structures = []
    for name in sorted(n for n in names if "/worldgen/structure/" in n and n.endswith(".json") and "data/mns/" in n):
        doc = load(archive, name)
        structures.append(
            {
                "id": "mns:" + name.rsplit("/", 1)[1][:-5],
                "type": doc.get("type"),
                "start_pool": doc.get("start_pool"),
                "biomes": doc.get("biomes"),
                "size": doc.get("size"),
                "land_search_direction": doc.get("land_search_direction"),
                "start_height": doc.get("start_height"),
                "step": doc.get("step"),
                "terrain_adaptation": doc.get("terrain_adaptation"),
                "spawn_overrides_nonempty": bool(doc.get("spawn_overrides")),
                "extra_fields": sorted(set(doc) - {
                    "type", "start_pool", "biomes", "size", "land_search_direction",
                    "start_height", "step", "terrain_adaptation", "spawn_overrides",
                    "cannot_spawn_in_liquid",
                }),
            }
        )

    sets = []
    for name in sorted(n for n in names if "worldgen/structure_set/" in n and n.endswith(".json")):
        doc = load(archive, name)
        sets.append(
            {
                "id": "mns:" + name.rsplit("/", 1)[1][:-5],
                "structures": [entry["structure"] for entry in doc.get("structures", [])],
                "placement_type": doc.get("placement", {}).get("type"),
                "when_replacing": "when_replacing" in doc.get("placement", {}),
                "spacing": doc.get("placement", {}).get("spacing"),
                "separation": doc.get("placement", {}).get("separation"),
            }
        )

    element_types: collections.Counter = collections.Counter()

    def walk(value):
        if isinstance(value, dict):
            for key in ("element_type", "type"):
                item = value.get(key)
                if isinstance(item, str) and "element" in item:
                    element_types[item] += 1
            for item in value.values():
                walk(item)
        elif isinstance(value, list):
            for item in value:
                walk(item)

    pools = sorted(n for n in names if "worldgen/template_pool/" in n and n.endswith(".json"))
    for name in pools:
        walk(load(archive, name))

    processor_types: collections.Counter = collections.Counter()
    processor_lists = {}
    for name in sorted(n for n in names if "worldgen/processor_list/" in n and n.endswith(".json")):
        types = [p.get("processor_type") for p in load(archive, name).get("processors", [])]
        processor_lists[name] = types
        processor_types.update(types)

    templates = sorted(n for n in names if "/structure/" in n and n.endswith(".nbt"))
    by_version = dict(collections.Counter(n.split("/structure/")[1].split("/")[0] for n in templates))
    chain_templates = []
    for name in templates:
        facts = template_facts(archive, name)
        if facts["has_minecraft_chain"]:
            chain_templates.append(name)

    inventory = {
        "jar": str(args.jar),
        "jar_bytes": args.jar.stat().st_size,
        "jar_sha256": hashlib.sha256(args.jar.read_bytes()).hexdigest(),
        "jar_entries": len(names),
        "class_files": sum(n.endswith(".class") for n in names),
        "license_files_in_jar": [n for n in names if "licen" in n.lower() or "copying" in n.lower()],
        "mods_toml_license": "GNU Lesser General Public License v3.0 (META-INF/neoforge.mods.toml)",
        "dependency": "moogs_structures [3.3.0,) mandatory (META-INF/neoforge.mods.toml)",
        "structures": structures,
        "structure_sets": sets,
        "pool_files": len(pools),
        "pool_element_types": dict(element_types),
        "processor_lists": processor_lists,
        "processor_types": dict(processor_types),
        "loot_tables": sorted(n for n in names if "loot_table/" in n and n.endswith(".json")),
        "biome_tags": sorted(n for n in names if "tags/worldgen/biome" in n and n.endswith(".json")),
        "templates_total": len(templates),
        "templates_by_version_folder": by_version,
        "templates_with_minecraft_chain": chain_templates,
        "signature_templates": {
            name: template_facts(archive, name) for name in SIGNATURE_TEMPLATES if name in names
        },
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(inventory, indent=1) + "\n", encoding="utf-8")
    print(f"structures={len(structures)} sets={len(sets)} pools={len(pools)} "
          f"processors={dict(processor_types)} templates={len(templates)} by_version={by_version}")
    print(f"loot={len(inventory['loot_tables'])} biome_tags={len(inventory['biome_tags'])} "
          f"chain_templates={len(chain_templates)} classes={inventory['class_files']}")
    for name, facts in inventory["signature_templates"].items():
        top = dict(list(sorted(facts["block_counts"].items(), key=lambda kv: -kv[1]))[:8])
        print(f"signature {name} size={facts['size']} top={top}")
    print(f"wrote {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
