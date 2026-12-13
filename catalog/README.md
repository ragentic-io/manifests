# Ragentic manifest catalog

This directory contains reviewed source and deterministic JSON artifacts for the
public catalog. Propose additions and corrections through a pull request. CI
checks the source and generated files; maintainers review both before merging.
The [application directory](CATALOG.md) lists every application and its state.

## Layout and format

| Path | Role |
| --- | --- |
| `apps/<id>/manifest.json` | Application connector definition, operation graph, provenance, rights, and setup |
| `apps/<id>/MANIFEST.md` | Editable JSON front matter and generated human-readable listing |
| `items/<id>/item.json` | Reusable Ragentic manifest item, models, rights, and provenance |
| `items/<id>/ITEM.md` | Generated item listing |
| `sources/` | Reviewed importer configuration, Ragentic's own item sources (`sources/ragentic/`), the fixtures items are tried with (`sources/fixtures/`) and the install report |
| `categories.json` | Allowed category ids |
| `registry.json` | Registry identity |
| `index.json`, `bundles/` | Published application index and objects |
| `browse-index.json`, `browse-bundles/` | Draft application index and objects |
| `items-index.json`, `item-bundles/` | Item index and objects |
| `curated-platforms.json`, `curated-items.json` | Reviewed inventories for applications and installable manifest types |
| `CATALOG.md` | Generated directory of applications and installable items |

The three indexes are plain UTF-8 JSON objects with `kind` and `entries`.
Entries include id, version, and lowercase SHA-256 digest. A bundle is plain
UTF-8 JSON with `kind`, app or item id, and version. Its file name is the
SHA-256 of its exact bytes, including the terminal newline. `mix catalog.build`
writes the objects and indexes in deterministic order. Git commits bind them
with the reviewed sources. No key or network access is needed to build them.

The source contract for a consumer is this GitHub repository, a full
40-character commit SHA, and optional prefix `catalog`. Branches and tags are
not immutable source revisions. The server imports a commit and can backfill
older commits for version history.

## Applications

An application's `manifest.json` embeds its API definition under
`manifest.spec.base.specification`. Its graph records the operations and
schemas. Generate an OpenAPI graph with `mix catalog.graph <id>` after changing
the definition. Maintain GraphQL and AsyncAPI graphs with their definitions.
The listing front matter in `MANIFEST.md` has `title`, `catalog`, `categories`
and optional HTTPS `logo`. Use one to four category ids from `categories.json`.
The [logo inventory](sources/catalog-logos.json) records each branded listing.
An application logo belongs in the listing and its published or draft index.
Changing it leaves the application bundle and digest unchanged.

To scaffold an OpenAPI draft from the repository root:

```sh
mix deps.get
mix catalog.new acme-openapi \
  --openapi https://developer.acme.com/openapi.json \
  --title Acme --category finance
mix catalog.build
mix catalog.validate
```

Review the generated definition, version, source license, endpoint, credential
contract, and provenance. Never include a real key or token. A new entry stays
in `drafts` until its connection setup is reviewed. Drafts are discoverable and
can be previewed; they cannot be connected. To publish, set the listing
`catalog` and `manifest.spec.status` to `published`, provide readiness beyond
`discovered` or `preview_only`, credential and probe setup, source and brand
rights, and an `a2ui.messages` form. Include live connection evidence in the
PR. Building an entry does not promote it.

## Items

An item is a preconfigured Ragentic manifest or bundle of manifests. `item`
records the browsable kind, title, description, categories, publisher,
provides/requires, and install parameters. `models` suggests a tier that Ragentic maps to a provider during installation. For per-turn selection, set the Agent’s `spec.modelAffinity` and omit its tier entry. `provenance`
and `rights` record origin and reuse terms. Items cannot ship credentials or
other secrets. Item ids share a namespace with application ids.

An item says what it asks of the person installing it. `item.params` is its setup form: each parameter has a `label`, `kind`, `help`, a `default` or `required` with an `example`, and a `link` to where its value is obtained; a manifest uses it as `{{install.NAME}}`. A `secret` parameter names the kind of Credential Ragentic stores in the person's vault and must link to the page that issues it. `item.requires.services` and `item.requires.connectors` list the outside services and connections it depends on, each with a link. Validation checks the declarations and that every placeholder is declared and every parameter used (`Manifests.Items.Setup`).

Ragentic's own items are written one YAML file each under `sources/ragentic/` and imported with `mix catalog.import ragentic`. [Source format, fixtures and how an item is tried](sources/ragentic/README.md)

Use `Agent` for a standalone role, `Team` for a group with declared members and `ModelProvider` for a provider template. The Agency Agents roles and team retain their MIT notice. Ragentic’s four health agents can be installed individually or together. The OpenAI and OpenCode templates use local credentials or a relay. The source guide lists the pinned inputs, refresh commands and per-provider setup. [Sources and setup](sources/README.md)

Every entry carries filter labels. For example, `kind=team,domain=system-health` selects the health team and `domain=package-management,ecosystem=rust` selects the Rust package registry. Edit application labels in `manifest.metadata.labels` and installable labels in `item.labels`. [Label vocabulary](labels/TAXONOMY.md)

## Reviewing logos

From a clean checkout, run `python3 -I scripts/check_logos.py`. This reads only
local files and uses the Python standard library. The inventory covers 77 apps
and 26 connector items today. Coverage follows the actual IDs across all three
indexes. Omit the logo everywhere for an unbranded listing. The UI keeps an
app monogram or item kind icon visible when an image is absent or fails.

1. Review the origin and usage rights. Record the original HTTPS `source`,
   including any version query. CI validates the URL syntax offline. A maintainer
   must review the artwork, source attribution and permission to use it.
2. Save a 96×96, non-interlaced RGBA8 PNG in
   `priv/static/assets/catalog-logos/<id>.png`. Strip extra metadata. The
   validator allows the existing orientation marker. Each file must be at most
   16 KiB and all files together at most 1 MiB, counting each path once.
   Set `url` to `https://manifests.ragentic.io/assets/catalog-logos/<id>.png`.
   Only the existing Figma drawing under `assets/figma/` can use its hosted
   URL as its source. Its exact SVG bytes are pinned separately in the validator.
3. Record `bytes` and lowercase `sha256` of the checked-in file, after conversion.
   Use `wc -c < "$file"` and `sha256sum "$file"`. Review any change before
   updating these values. CI never rewrites them or retrieves upstream artwork.
4. For a shared URL, set `shared_asset_of` to the owning ID and match all four
   fields. Azure Resource Manager shares Azure DevOps Git's image, and GitHub
   Packages shares the GitHub image. Separate files with identical bytes must
   declare `same_bytes_as`, as Twilio does for SendGrid. Keep each source URL.
5. For a Connector item, set the authored YAML `logo` and each installed
   Connector's `metadata.annotations["ragentic.io/logo"]` to the same URL.
   Run `mix catalog.import ragentic` after an authored change. Review the
   imported `item.json`, `manifests.yaml` and exact source hash. Run
   `mix catalog.build` after listing changes. The item logo and annotation
   are both part of the hashed item payload. Inventory checksums stay outside
   all bundles.

The logo check compares the inventory, app front matter, item metadata, indexes
and installed JSON objects. The build check compares those objects with the
parsed installation YAML. ExUnit also checks the authored YAML before import,
digest behavior and the browse and detail fallbacks.

## Validation and publication

Run these from the repository root:

```sh
mix catalog.import ragentic
python3 scripts/inventory.py
mix catalog.build
python3 scripts/check-curation.py
python3 -I -B -m unittest discover -s scripts -p 'test_check_logos.py'
python3 -I scripts/check_logos.py
mix catalog.build --check
mix catalog.validate
mix precommit
```

Validation checks source shape, graph consistency, categories, readiness,
unsafe credential-like values, payload sizes, generated docs, exact bundle
digests, and index references. `catalog.build --check` compares generated
bytes to source without changing files. A second build with unchanged source
must yield byte-identical files. Review source and generated files in the same
PR; the reviewed Git commit is the publication unit. Deployment remains an
operator decision, documented in [the runbook](../deploy/README.md).

## Catalog scope

Keep at least 50 developer platforms. Add entries when they cover a distinct developer task, and record each application or installable item in its reviewed inventory. Remove retired entries from both source and inventory. The build prunes their generated objects. Agency Agents and Ragentic example refreshes import only the selected upstream roles and examples. A fresh Git import updates public listings and facets. New application integrations start as drafts until setup has been verified with the provider. [Platform list](curated-platforms.json) · [Item list](curated-items.json)
