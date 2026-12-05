#!/usr/bin/env python3
"""Validate the reviewed inventories, their filter labels and the published Git indexes."""
import json
import re
import sys
from pathlib import Path

CATALOG = Path(__file__).resolve().parents[1] / "catalog"
sys.path.insert(0, str(CATALOG / "labels"))
from label import check_labels, load_taxonomy


def read(path):
    return json.loads((CATALOG / path).read_text())


def inventory(filename, directory):
    groups = read(filename)
    names = [name for members in groups.values() for name in members]
    if any(not members for members in groups.values()) or len(names) != len(set(names)):
        raise SystemExit(f"{filename} contains an empty group or a duplicate ID")
    reviewed = set(names)
    actual = {path.name for path in (CATALOG / directory).iterdir() if path.is_dir()}
    if reviewed != actual:
        raise SystemExit(f"{directory}: missing {sorted(reviewed - actual)}, unlisted {sorted(actual - reviewed)}")
    return {name: group for group, members in groups.items() for name in members}


def verify_index(files, reviewed, item=False):
    seen = set()
    taxonomy = load_taxonomy(CATALOG / "labels/taxonomy.json")
    for filename in files:
        for entry in read(filename)["entries"]:
            name = entry["id"]
            if name in seen or name not in reviewed:
                raise SystemExit(f"{filename}: unexpected or repeated ID {name}")
            seen.add(name)
            if item:
                metadata = read(f"items/{name}/item.json")["item"]
                kind = re.sub(r"(?<=[a-z0-9])(?=[A-Z])", "-", metadata["kind"]).lower()
                if reviewed[name] != metadata["kind"]:
                    raise SystemExit(f"{name}: inventory kind differs from item.kind")
                required = {"audience", "category", "domain", "kind", "origin"}
            else:
                source = read(f"apps/{name}/manifest.json")
                metadata = source["manifest"]["metadata"]
                kind = "application"
                required = {"audience", "category", "domain", "kind", "origin", "vendor", "protocol", "maturity", "provides"}
                state = "published" if filename == "index.json" else "draft"
                if metadata.get("labels", {}).get("maturity") != state:
                    raise SystemExit(f"{name}: maturity differs from the publishing index")
            labels = metadata.get("labels", {})
            if not isinstance(labels, dict) or any(not isinstance(value, str) for value in labels.values()):
                raise SystemExit(f"{name}: expected a map of string labels")
            missing = required - labels.keys()
            if missing or labels.get("kind") != kind or labels != entry.get("labels"):
                raise SystemExit(f"{name}: check kind, index label parity and missing labels {sorted(missing)}")
            if errors := check_labels(labels, taxonomy):
                raise SystemExit(f"{name}: {', '.join(errors)}")
    if missing := reviewed.keys() - seen:
        raise SystemExit(f"IDs missing from Git indexes: {sorted(missing)}")


platforms = inventory("curated-platforms.json", "apps")
items = inventory("curated-items.json", "items")
if len(platforms) < 50:
    raise SystemExit("Review at least 50 distinct developer platforms")
if overlap := platforms.keys() & items.keys():
    raise SystemExit(f"Application and item IDs overlap: {sorted(overlap)}")
verify_index(("index.json", "browse-index.json"), platforms)
verify_index(("items-index.json",), items, item=True)
print(f"Verified {len(platforms)} developer platforms and {len(items)} installable items with matching labels.")
