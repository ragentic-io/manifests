#!/usr/bin/env python3
"""Read-only logo checks for a checkout. No downloads or third-party packages."""
import hashlib
import json
import re
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HOST = "https://manifests.ragentic.io"
PNG_DIR = "assets/catalog-logos"
FIGMA = "assets/figma/figma-icon-full-color-9798b710.svg"
# This reviewed, self-contained drawing is the only SVG. Never trust arbitrary
# active content just because someone also refreshed the inventory checksum.
FIGMA_SHA = "9798b710e015c7f3fa6101779e323568d6a5a022651d427021262ce850467b07"
MAX_BYTES = 16 * 1024
MAX_TOTAL = 1024 * 1024
ID = re.compile(r"[a-z0-9][a-z0-9._-]{0,127}")
SHA = re.compile(r"[a-f0-9]{64}")
LABEL = r"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?"
SOURCE = re.compile(
    rf"https://(?:{LABEL}\.)+[a-z]{{2,63}}/"
    r"(?:[a-zA-Z0-9._~!$&'()*+,;=:@/?-]|%[0-9a-fA-F]{2})+"
)
ANNOTATION = "ragentic.io/logo"


def require(ok, message):
    if not ok:
        raise ValueError(message)


def unique(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result, f"duplicate key {key!r}")
        result[key] = value
    return result


def read_json(path, data=None):
    try:
        obj = json.loads(data if data is not None else path.read_bytes(), object_pairs_hook=unique)
    except ValueError as error:
        raise ValueError(f"{path}: {error}") from error
    require(isinstance(obj, dict), f"{path}: expected an object")
    return obj


def check_png(data, name):
    """Accept the catalog's 96x96 RGBA export profile, including optional orientation."""
    require(data.startswith(b"\x89PNG\r\n\x1a\n"), f"{name}: invalid PNG signature")
    offset, chunks = 8, []
    while offset < len(data):
        require(offset + 12 <= len(data), f"{name}: truncated PNG chunk")
        size, tag = struct.unpack_from(">I4s", data, offset)
        end = offset + 8 + size
        require(end + 4 <= len(data), f"{name}: truncated {tag!r}")
        crc = struct.unpack_from(">I", data, end)[0]
        require(zlib.crc32(data[offset + 4:end]) == crc, f"{name}: bad {tag!r} CRC")
        chunks.append((tag, data[offset + 8:end]))
        offset = end + 4

    header = struct.pack(">IIBBBBB", 96, 96, 8, 6, 0, 0, 0)
    require(chunks and chunks[0] == (b"IHDR", header), f"{name}: expected 96x96 RGBA8 PNG")
    require(chunks[-1] == (b"IEND", b""), f"{name}: missing PNG end")
    body = chunks[1:-1]
    if body and body[0] == (b"orNT", b"\x01"):
        body = body[1:]
    require(body and all(tag == b"IDAT" for tag, _ in body), f"{name}: unexpected PNG chunks")
    stride = 1 + 96 * 4
    limit = stride * 96
    decoder = zlib.decompressobj()
    try:
        rows = decoder.decompress(b"".join(part for _, part in body), limit + 1)
    except zlib.error as error:
        raise ValueError(f"{name}: corrupt PNG data") from error
    require(decoder.eof and not decoder.unused_data and len(rows) == limit
            and max(rows[::stride]) <= 4, f"{name}: invalid PNG scanlines")


def asset(root, rel):
    # rel is constructed from a validated ID or the literal Figma path, never a URL.
    path = root / "priv/static" / rel
    require(path.resolve() == path and path.is_file(), f"{rel}: missing or linked asset")
    with path.open("rb") as stream:
        data = stream.read(MAX_BYTES + 1)
    require(0 < len(data) <= MAX_BYTES, f"{rel}: expected 1..{MAX_BYTES} bytes")
    digest = hashlib.sha256(data).hexdigest()
    if rel == FIGMA:
        require(digest == FIGMA_SHA, f"{rel}: unreviewed SVG")
    else:
        check_png(data, rel)
    return digest, len(data)


def check_assets(root, logos):
    require(logos, "empty catalog-logos.json")
    fields = {"source", "url", "sha256", "bytes"}
    files, originals = {}, {}
    for name, row in sorted(logos.items()):
        require(ID.fullmatch(name) and isinstance(row, dict), f"invalid logo record {name!r}")
        require(set(row) in (fields, fields | {"shared_asset_of"}, fields | {"same_bytes_as"}),
                f"{name}: check logo fields")
        source = row["source"]
        require(isinstance(source, str) and SOURCE.fullmatch(source),
                f"{name}: expected HTTPS source with a hostname and path")
        require(isinstance(row["sha256"], str) and SHA.fullmatch(row["sha256"])
                and type(row["bytes"]) is int, f"{name}: invalid sha256 or bytes")

        owner = row.get("shared_asset_of", name)
        if "shared_asset_of" in row:
            require(isinstance(owner, str) and ID.fullmatch(owner) and owner in logos and owner != name
                    and logos[owner] == {k: row[k] for k in fields},
                    f"{name}: shared_asset_of must match the owner's URL, source, bytes and sha256")
        rel = FIGMA if owner == "figma-files" else f"{PNG_DIR}/{owner}.png"
        require(row["url"] == f"{HOST}/{rel}", f"{name}: expected {HOST}/{rel}")
        require((source == row["url"]) if rel == FIGMA else not source.startswith(HOST + "/"),
                f"{name}: incorrect hosted source attribution")
        if rel not in files:
            files[rel] = asset(root, rel)
        digest, size = files[rel]
        require(size == row["bytes"], f"{name}: byte count mismatch, measured {size}")
        require(digest == row["sha256"], f"{name}: sha256 mismatch, measured {digest}")
        if "shared_asset_of" not in row and "same_bytes_as" not in row:
            require(digest not in originals,
                    f"{name}: undeclared duplicate bytes of {originals.get(digest)}")
            originals[digest] = name

    for name, row in sorted(logos.items()):
        if "same_bytes_as" in row:
            require(row["sha256"] in originals and originals[row["sha256"]] == row["same_bytes_as"],
                    f"{name}: stale or invalid same_bytes_as")
    total = sum(size for _, size in files.values())
    require(total <= MAX_TOTAL, f"logo assets exceed {MAX_TOTAL} bytes")
    static = root / "priv/static"
    for path in sorted((static / PNG_DIR).iterdir()):
        require(path.relative_to(static).as_posix() in files, f"orphan logo: {path.name}")
    require(not (static / FIGMA).exists() or FIGMA in files, "orphan Figma logo")
    return len(files), total


def app_listing(path):
    # MANIFEST.md is a sequence of "key: <JSON>" lines, not general YAML.
    try:
        lines = path.read_bytes().decode("utf-8").split("\n")
        require(lines[0] == "---", "missing front matter")
        pairs = [line.split(":", 1) for line in lines[1:lines.index("---", 1)]]
        return unique((key.strip(), json.loads(value)) for key, value in pairs)
    except ValueError as error:
        raise ValueError(f"{path}: {error}") from error


def check_logo(obj, expected, location, key="logo"):
    require(isinstance(obj, dict) and
            (key not in obj if expected is None else obj.get(key) == expected),
            f"{location}: {key} differs from catalog-logos.json")


def check_item(catalog, entry, expected):
    name = entry["id"]
    meta = read_json(catalog / "items" / name / "item.json")
    check_logo(meta.get("item"), expected, f"{name}/item.json")
    digest = entry.get("digest")
    require(isinstance(digest, str) and SHA.fullmatch(digest), f"{name}: invalid item digest")
    path = catalog / "item-bundles" / f"{digest}.json"
    data = path.read_bytes()
    require(hashlib.sha256(data).hexdigest() == digest, f"{name}: item bundle digest mismatch")
    bundle = read_json(path, data)
    check_logo(bundle.get("item"), expected, f"{name} bundle")
    require(bundle.get("kind") == "item" and bundle.get("id") == meta.get("id") == name
            and bundle.get("version") == meta.get("version") == entry["version"]
            and bundle["item"].get("kind") == meta["item"].get("kind") == entry["kind"],
            f"{name}: inconsistent item identity")

    docs = bundle.get("manifests")
    require(isinstance(docs, list) and all(isinstance(doc, dict) for doc in docs),
            f"{name}: invalid item manifests")
    annotation = expected if entry["kind"] == "Connector" else None
    if annotation is not None:
        require(docs and all(doc.get("kind") == "Connector" for doc in docs),
                f"{name}: expected installed Connector manifests")
        provenance = meta.get("provenance")
        require(isinstance(provenance, dict) and provenance == bundle.get("provenance")
                and provenance.get("repository") == "ragentic-io/manifests",
                f"{name}: inconsistent connector provenance")
        source = provenance.get("path")
        require(isinstance(source, str) and re.fullmatch(
            r"catalog/sources/ragentic/(?:[a-z0-9_-]+/)*" + re.escape(name) + r"\.yaml", source
        ), f"{name}: invalid connector source path")
        path = catalog.parent / source
        require(path.resolve() == path and path.is_file(), f"{name}: missing or linked {source}")
        require(hashlib.sha256(path.read_bytes()).hexdigest() == provenance.get("sha256"),
                f"{name}: check {source} provenance and re-import")
    for i, doc in enumerate(docs):
        metadata = doc.get("metadata", {})
        require(isinstance(metadata, dict), f"{name}: invalid manifest metadata")
        check_logo(metadata.get("annotations", {}), annotation, f"{name} manifest {i}", ANNOTATION)


def verify(root):
    root = root.resolve()
    catalog = root / "catalog"
    logos = read_json(catalog / "sources/catalog-logos.json")
    count, total = check_assets(root, logos)
    seen = set()
    for filename, kind, state in [
        ("index.json", "index", "published"),
        ("browse-index.json", "browse_index", "drafts"),
        ("items-index.json", "items_index", None),
    ]:
        index = read_json(catalog / filename)
        require(index.get("kind") == kind and isinstance(index.get("entries"), list),
                f"{filename}: invalid index")
        for entry in index["entries"]:
            name = entry.get("id") if isinstance(entry, dict) else None
            require(isinstance(name, str) and ID.fullmatch(name) and name not in seen,
                    f"{filename}: invalid or repeated ID {name!r}")
            seen.add(name)
            expected = logos[name]["url"] if name in logos else None
            check_logo(entry, expected, f"{filename} {name}")
            if state:
                listing = app_listing(catalog / "apps" / name / "MANIFEST.md")
                require(listing.get("catalog") == state, f"{name}: wrong index {filename}")
                check_logo(listing, expected, f"{name}/MANIFEST.md")
            else:
                check_item(catalog, entry, expected)
    missing = sorted(logos.keys() - seen)
    require(not missing, f"unindexed logo IDs: {missing}")
    return f"Verified {len(logos)} logo references, {count} files, {total} bytes."


if __name__ == "__main__":
    try:
        print(verify(ROOT))
    except (OSError, ValueError, KeyError, RuntimeError) as error:
        sys.exit(f"catalog logos: {error}")
