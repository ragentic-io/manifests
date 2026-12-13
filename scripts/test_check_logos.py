"""Small offline catalogs. Every mutation is confined to a temporary checkout."""
import hashlib
import json
import struct
import tempfile
import unittest
import zlib
from pathlib import Path
from unittest.mock import patch

import check_logos as logos


def sha(data):
    return hashlib.sha256(data).hexdigest()


def png(width=96, pixels=bytes(385 * 96)):
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))

    header = struct.pack(">IIBBBBB", width, 96, 8, 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
            + chunk(b"IDAT", zlib.compress(pixels)) + chunk(b"IEND", b""))


def write(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(json.dumps(obj).encode() + b"\n")


class LogoTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.catalog = self.root / "catalog"
        self.asset = self.root / "priv/static/assets/catalog-logos/app.png"
        self.asset.parent.mkdir(parents=True)
        self.asset.write_bytes(png())
        self.url = logos.HOST + "/assets/catalog-logos/app.png"
        self.row = {"url": self.url, "source": "https://vendor.org/icon?v=1",
                    "bytes": len(png()), "sha256": sha(png())}
        self.rows = {"app": self.row, "alias": dict(self.row, shared_asset_of="app")}
        self.inventory = self.catalog / "sources/catalog-logos.json"
        write(self.inventory, self.rows)
        self.front = self.catalog / "apps/app/MANIFEST.md"
        self.front.parent.mkdir(parents=True)
        self.front.write_bytes(f'---\ncatalog: "published"\nlogo: "{self.url}"\n---\n'.encode())
        self.index = self.catalog / "index.json"
        write(self.index, {"kind": "index", "entries": [{"id": "app", "logo": self.url}]})
        write(self.catalog / "browse-index.json", {"kind": "browse_index", "entries": []})
        self.source = self.catalog / "sources/ragentic/apps/alias.yaml"
        self.source.parent.mkdir(parents=True)
        self.source.write_text(f"id: alias\nlogo: {self.url}\n", encoding="utf-8")
        self.meta = {"id": "alias", "version": "1", "item": {"kind": "Connector", "logo": self.url},
                     "provenance": {"repository": "ragentic-io/manifests",
                                    "path": "catalog/sources/ragentic/apps/alias.yaml",
                                    "sha256": sha(self.source.read_bytes())}}
        self.item = self.catalog / "items/alias/item.json"
        write(self.item, self.meta)
        self.annotations = {logos.ANNOTATION: self.url}
        self.doc = {"kind": "Connector", "metadata": {"annotations": self.annotations}}
        self.bundle = dict(self.meta, kind="item", manifests=[self.doc])
        self.publish()

    def publish(self):
        data = json.dumps(self.bundle).encode() + b"\n"
        self.object = self.catalog / "item-bundles" / f"{sha(data)}.json"
        self.object.parent.mkdir(exist_ok=True)
        self.object.write_bytes(data)
        entry = dict(self.meta["item"], id="alias", version="1", digest=sha(data))
        write(self.catalog / "items-index.json", {"kind": "items_index", "entries": [entry]})

    def invalid(self, pattern):
        with self.assertRaisesRegex(ValueError, pattern):
            logos.verify(self.root)

    def test_shared_url_counts_once_and_logo_less_draft_is_valid(self):
        draft = self.catalog / "apps/draft/MANIFEST.md"
        draft.parent.mkdir(parents=True)
        draft.write_bytes(b'---\ncatalog: "drafts"\n---\n')
        write(self.catalog / "browse-index.json", {"kind": "browse_index", "entries": [{"id": "draft"}]})
        with patch.object(logos, "MAX_TOTAL", len(png())):
            self.assertIn("2 logo references", logos.verify(self.root))
        with patch.object(logos, "MAX_TOTAL", len(png()) - 1):
            self.invalid("exceed")

    def test_missing_or_linked_asset(self):
        self.asset.unlink()
        self.invalid("missing")
        outside = self.root / "other.png"
        outside.write_bytes(png())
        self.asset.symlink_to(outside)
        self.invalid("linked")

    def test_orphan(self):
        self.asset.with_name("extra.png").write_bytes(png())
        self.invalid("orphan")

    def test_png_corruption_and_limits_even_after_rehash(self):
        for data in (b"", b"x" * (logos.MAX_BYTES + 1), b"not png", png()[:-1], png() + b"x",
                     png()[:-1] + b"\0", png(97), png(pixels=b"\x05" * 36960),
                     png(pixels=bytes(10**6))):
            with self.subTest(size=len(data)), self.assertRaises(ValueError):
                self.asset.write_bytes(data)
                row = dict(self.row, sha256=sha(data), bytes=len(data))
                logos.check_assets(self.root, {"app": row})

    def test_figma_exception_cannot_authorize_new_svg_content(self):
        path = self.root / "priv/static" / logos.FIGMA
        path.parent.mkdir()
        url = logos.HOST + "/" + logos.FIGMA
        for data in ((logos.ROOT / "priv/static" / logos.FIGMA).read_bytes(), b"<svg/>"):
            path.write_bytes(data)
            self.rows["figma-files"] = dict(url=url, source=url, sha256=sha(data), bytes=len(data))
            if data == b"<svg/>":
                with self.assertRaisesRegex(ValueError, "unreviewed SVG"):
                    logos.check_assets(self.root, self.rows)
            else:
                logos.check_assets(self.root, self.rows)

    def test_provenance_and_exact_url(self):
        for source in ("", None, "http://a.org/i", "https://a.org@b.org/x", "https://a.org/b#x",
                       "https://a.org/%", "https://a.org/\n", self.url):
            with self.subTest(source=source), self.assertRaisesRegex(ValueError, "source"):
                logos.check_assets(self.root, {"app": dict(self.row, source=source)})
        for url in (self.url + "?v", self.url + "#x", self.url.replace("io/", "io.evil/"),
                    self.url.replace("app.png", "../app.png"), self.url.replace("app", "%61pp")):
            with self.subTest(url=url), self.assertRaisesRegex(ValueError, "expected https"):
                logos.check_assets(self.root, {"app": dict(self.row, url=url)})

    def test_inventory_keys_fields_hash_and_length(self):
        self.inventory.write_text('{"x": {}, "x": {}}', encoding="utf-8")
        self.invalid("duplicate key")
        for changes in ({"sha256": "a" * 64}, {"sha256": "A" * 64}, {"bytes": 10},
                        {"typo": 1}, {"bytes": True}, {"same_bytes_as": "app"}):
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                logos.check_assets(self.root, {"app": dict(self.row, **changes)})

    def test_reuse_must_be_explicit_and_consistent(self):
        for changes in ({"source": "https://other.org/x"}, {"shared_asset_of": "unknown"},
                        {"shared_asset_of": "alias"}, {"sha256": "a" * 64}):
            with self.subTest(changes=changes), self.assertRaisesRegex(ValueError, "shared_asset"):
                alias = dict(self.rows["alias"], **changes)
                logos.check_assets(self.root, {"app": self.row, "alias": alias})
        del self.rows["alias"]["shared_asset_of"]
        write(self.inventory, self.rows)
        self.invalid("alias: expected")

    def test_identical_files_need_a_separate_declaration(self):
        self.asset.with_name("two.png").write_bytes(png())
        self.rows["two"] = dict(self.row, url=self.url.replace("app.png", "two.png"))
        with self.assertRaisesRegex(ValueError, "duplicate bytes"):
            logos.check_assets(self.root, self.rows)
        self.rows["two"]["same_bytes_as"] = "app"
        self.assertEqual((2, 2 * len(png())), logos.check_assets(self.root, self.rows))

    def test_index_coverage_and_duplicates(self):
        for entries, reason in [
            ([], "unindexed"),
            ([{"id": "app"}], "logo differs"),
            ([{"id": "other", "logo": self.url}], "logo differs"),
            ([{"id": "app", "logo": self.url}] * 2, "repeated"),
        ]:
            with self.subTest(reason=reason):
                write(self.index, {"kind": "index", "entries": entries})
                self.invalid(reason)
        write(self.index, {"kind": "index", "entries": [{"id": "app", "logo": self.url}]})
        write(self.catalog / "browse-index.json",
              {"kind": "browse_index", "entries": [{"id": "app", "logo": self.url}]})
        self.invalid("repeated")

    def test_front_matter(self):
        data = self.front.read_bytes()
        for value, reason in [(data.replace(b"published", b"drafts"), "wrong index"),
                              (data.replace(b"app.png", b"other.png"), "logo differs"),
                              (data.replace(b"\n", b"\r\n"), "front matter"),
                              (data.replace(b"logo:", b'logo: ""\nlogo:'), "duplicate")]:
            self.front.write_bytes(value)
            self.invalid(reason)

    def test_stale_item_and_source(self):
        self.meta["item"]["logo"] = "https://other.org/x"
        write(self.item, self.meta)
        self.invalid("item.json")
        self.meta["item"]["logo"] = self.url
        write(self.item, self.meta)
        self.source.write_bytes(b"changed\n")
        self.invalid("re-import")

    def test_digest_includes_terminal_newline(self):
        self.object.write_bytes(self.object.read_bytes().rstrip())
        self.invalid("digest mismatch")

    def test_rebuilt_bundle_cannot_hide_stale_item_logo_or_wrong_kind(self):
        self.bundle["item"] = dict(self.meta["item"], logo="https://other.org/x")
        self.publish()
        self.invalid("bundle: logo differs")
        self.bundle["item"] = self.meta["item"]
        self.doc["kind"] = "Agent"
        self.publish()
        self.invalid("expected installed Connector")

    def test_annotation_without_listing_is_rejected(self):
        del self.rows["alias"]
        write(self.inventory, self.rows)
        del self.meta["item"]["logo"]
        write(self.item, self.meta)
        self.publish()
        self.invalid("ragentic.io/logo")
        self.annotations.clear()
        self.publish()
        self.assertIn("1 logo reference", logos.verify(self.root))

    def test_rebuilt_bundle_cannot_hide_missing_or_inconsistent_annotations(self):
        self.annotations.clear()
        self.publish()
        self.invalid("ragentic.io/logo")
        self.annotations[logos.ANNOTATION] = "https://other.org/x"
        self.publish()
        self.invalid("ragentic.io/logo")
        self.annotations[logos.ANNOTATION] = self.url
        self.bundle["manifests"].append({"kind": "Connector"})
        self.publish()
        self.invalid("manifest 1")
