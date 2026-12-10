#!/usr/bin/env python3
"""Apply the hand patches the raw carry needs, idempotently.

    python3 tools/apply_patches.py [--check]

The one patch: `minecraft:chain` -> `minecraft:iron_chain` inside the gzipped
structure templates. 26.3 renamed the block; the template reader turns an
unknown id into air, so every hanging chain in the jar's 147 affected
templates would silently vanish (the mvs/betterdungeons precedent). The patch
is a length-prefixed string substitution on the decompressed NBT, re-gzipped
with mtime=0: every other byte is the carry's.
"""

from __future__ import annotations

import gzip
import sys
from pathlib import Path

PORT = Path(__file__).resolve().parent.parent
STRUCTURES = PORT / "data" / "mns" / "structure"
CHAIN = b"\x00\x0fminecraft:chain"
IRON_CHAIN = b"\x00\x14minecraft:iron_chain"


def patch(path: Path) -> bool:
    raw = path.read_bytes()
    body = gzip.decompress(raw) if raw[:2] == b"\x1f\x8b" else raw
    if CHAIN not in body:
        return False
    body = body.replace(CHAIN, IRON_CHAIN)
    out = gzip.compress(body, compresslevel=9, mtime=0)
    path.write_bytes(out)
    return True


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
    if check:
        if remaining:
            print(f"CHAIN CHECK:FAIL {len(remaining)} templates still name minecraft:chain")
            for path in remaining[:5]:
                print(f"  {path.relative_to(PORT)}")
            return 1
        print("CHAIN CHECK:PASS no template names minecraft:chain")
        return 0
    print(f"patched {patched} templates")
    return 0


if __name__ == "__main__":
    sys.exit(main())
