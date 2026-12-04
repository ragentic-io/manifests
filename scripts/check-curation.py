#!/usr/bin/env python3
"""Check the first-party catalog inventory against its reviewed platform list."""
import json
from pathlib import Path

catalog = Path(__file__).resolve().parents[1] / "catalog"
groups = json.loads((catalog / "curated-platforms.json").read_text())
platforms = [name for group in groups.values() for name in group]
if len(platforms) != 50 or len(set(platforms)) != 50:
    raise SystemExit("Expected 50 distinct platforms in curated-platforms.json")

expected = set(platforms)
actual = {path.name for path in (catalog / "apps").iterdir() if path.is_dir()}
if expected != actual:
    raise SystemExit(f"Missing {sorted(expected - actual)}. Unlisted {sorted(actual - expected)}.")

items = {path.name for path in (catalog / "items").iterdir() if path.is_dir()}
if items != {"ragentic-system-health"}:
    raise SystemExit(f"Expected the Ragentic system health pack. Found {sorted(items)}.")

print(f"Verified {len(platforms)} platforms in {len(groups)} groups and {len(items)} health pack.")
