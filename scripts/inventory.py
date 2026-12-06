#!/usr/bin/env python3
"""Rewrite catalog/curated-items.json from the items on disk, grouped by kind.

The inventory is what `scripts/check-curation.py` compares the indexes with.
Run this after adding or removing an item, then review the diff: the file is
the reviewed list of what the catalog installs.
"""
import json
from pathlib import Path

CATALOG = Path(__file__).resolve().parents[1] / "catalog"
groups = {}
for path in sorted((CATALOG / "items").iterdir()):
    meta = path / "item.json"
    if meta.exists():
        kind = json.loads(meta.read_text())["item"]["kind"]
        groups.setdefault(kind, []).append(path.name)
out = {kind: sorted(ids) for kind, ids in sorted(groups.items())}
(CATALOG / "curated-items.json").write_text(json.dumps(out, indent=2) + "\n")
print(f"{sum(map(len, out.values()))} items in {len(out)} kinds")
