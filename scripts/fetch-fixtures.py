#!/usr/bin/env python3
"""Fetch what the install harness serves offline and the catalog does not carry.

    python3 scripts/fetch-fixtures.py

Two kinds of file are kept out of Git (see .gitignore) because they are other
people's and large:

  catalog/sources/fixtures/specs/<sha256 of the URL>
      the API definition each app item names by URL at a pinned commit
      (`specification.url` in a Connector of `catalog/sources/ragentic/`)
  catalog/sources/fixtures/tarballs/<owner>-<repo>-<commit>.tar.gz
      the archive of each Git repository a TeamSource item reads at a pinned commit

Ragentic's harness (`test/ragentic/registry/catalog_install_test.exs`, with
RAGENTIC_REGISTRY_FIXTURES pointing at catalog/sources/fixtures) answers an
item's request for one of these from the file, so an item is tried against the
provider's real definition without the network. A file already present is kept.
"""
import hashlib
import re
import sys
import urllib.request
from pathlib import Path

CATALOG = Path(__file__).resolve().parents[1] / "catalog"
SOURCES = CATALOG / "sources" / "ragentic"
FIXTURES = CATALOG / "sources" / "fixtures"
SPEC = re.compile(r"""url:\s*['"]?(https://[^\s'"]+)""")
GIT = re.compile(r"""url:\s*['"]?https://github\.com/([\w.-]+)/([\w.-]+?)(?:\.git)?['"]?\s*$""", re.M)
REF = re.compile(r"""ref:\s*['"]?([0-9a-f]{40})""")


def fetch(url, path):
    if path.exists():
        return False
    path.parent.mkdir(parents=True, exist_ok=True)
    request = urllib.request.Request(url, headers={"User-Agent": "ragentic-manifests-fixtures"})
    with urllib.request.urlopen(request, timeout=120) as response:
        path.write_bytes(response.read())
    return True


def main():
    fetched = kept = 0
    for source in sorted(SOURCES.glob("**/*.yaml")):
        text = source.read_text()
        if "specification:" in text:
            # the URL that follows a specification's type, not a link or a docs page
            for block in text.split("specification:")[1:]:
                match = SPEC.search(block[:600])
                if match:
                    url = match.group(1)
                    name = hashlib.sha256(url.encode()).hexdigest()
                    if fetch(url, FIXTURES / "specs" / name):
                        fetched += 1
                        print(f"spec     {source.stem}: {url}")
                    else:
                        kept += 1
        if "kind: TeamSource" in text:
            repo, ref = GIT.search(text), REF.search(text)
            if repo and ref:
                owner, name, commit = repo.group(1), repo.group(2), ref.group(1)
                url = f"https://codeload.github.com/{owner}/{name}/tar.gz/{commit}"
                if fetch(url, FIXTURES / "tarballs" / f"{owner}-{name}-{commit}.tar.gz"):
                    fetched += 1
                    print(f"archive  {source.stem}: {owner}/{name}@{commit[:12]}")
                else:
                    kept += 1
    print(f"{fetched} fetched, {kept} already here")


if __name__ == "__main__":
    sys.exit(main())
