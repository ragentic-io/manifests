#!/usr/bin/env python3
"""Turn the install harness's lines into catalog/sources/install-report.json.

    python3 scripts/install-report.py REPORT.jsonl [--ragentic-commit SHA]

The harness is Ragentic's `test/ragentic/registry/catalog_install_test.exs`
(run with RAGENTIC_REGISTRY_CATALOG pointing at this catalog). Each line says
whether an item's plan applied in a fresh organization, whether every manifest
became Ready, and whether what it installed ran.

`tested` is what `mix catalog.import ragentic` writes into an item's labels:

  exercised  it applied, everything became Ready and what it installed ran;
             outside calls were answered with responses recorded from the service
  installed  it applied, but it was not run against its outside service: it
             needs your own key or connection, its fixture is a documentation
             sample, or it is waiting for something only you can supply

An item that did not apply, or that applied and then stayed not Ready for any
reason other than waiting for the person's own key, is left out, so it stays
`validated`, and is listed under `failed` with the reason.
"""
import json
import sys
from datetime import date
from pathlib import Path

CATALOG = Path(__file__).resolve().parents[1] / "catalog"


def needs_account(item_id):
    path = CATALOG / "items" / item_id / "item.json"
    if not path.exists():
        return False
    labels = json.loads(path.read_text())["item"].get("labels", {})
    return "needs.api-key" in labels or "needs.connection" in labels


def credential_wait(problem):
    """A problem that only says a credential must be bound, as a model provider reports it."""
    return "CredentialRequired" in problem or "bind a credential" in problem


def main():
    args = sys.argv[1:]
    commit = None
    if "--ragentic-commit" in args:
        i = args.index("--ragentic-commit")
        commit = args[i + 1]
        del args[i : i + 2]
    rows = {}
    for path in args:
        for line in Path(path).read_text().splitlines():
            if line.strip():
                row = json.loads(line)
                rows[row["id"]] = row
    items, failed = {}, {}
    for item_id, row in sorted(rows.items()):
        problems = row.get("problems", [])
        # applied but not Ready counts only when all it waits for is the person's own key
        waiting = not row.get("installed") and not all(credential_wait(p) for p in problems)
        if not row.get("applied") or waiting:
            failed[item_id] = problems
            continue
        live = row.get("exercised") and not row.get("sample") and not needs_account(item_id)
        items[item_id] = {
            "tested": "exercised" if live else "installed",
            "ready": bool(row.get("installed")),
            "ran": bool(row.get("exercised")),
            "steps": row.get("steps", []),
            "problems": row.get("problems", []),
        }
    out = {
        "_note": "Written by scripts/install-report.py from Ragentic's install harness. Do not edit by hand.",
        "date": date.today().isoformat(),
        "ragentic": {"repository": "ragentic-io/ragentic", "commit": commit},
        "items": items,
        "failed": failed,
    }
    (CATALOG / "sources" / "install-report.json").write_text(json.dumps(out, indent=2, ensure_ascii=False) + "\n")
    tested = [i["tested"] for i in items.values()]
    print(f"{len(items)} applied: {tested.count('exercised')} exercised, {tested.count('installed')} installed; {len(failed)} failed")


main()
