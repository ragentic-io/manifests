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
| `sources/` | Reviewed importer configuration |
| `categories.json` | Allowed category ids |
| `registry.json` | Registry identity |
| `index.json`, `bundles/` | Published application index and objects |
| `browse-index.json`, `browse-bundles/` | Draft application index and objects |
| `items-index.json`, `item-bundles/` | Item index and objects |
| `CATALOG.md` | Generated application directory |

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

The first-party item is the system-health team. Edit its reviewed source under `items/ragentic-system-health/` and regenerate the catalog.

## Validation and publication

Run these from the repository root:

```sh
mix catalog.build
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

The reviewed inventory contains 50 platforms in nine categories and one system-health team. Update the inventory when replacing a platform, then run `python3 scripts/check-curation.py` and `mix catalog.build --check`. New integrations enter the discovery catalog until someone verifies setup with the provider. [Platform list](curated-platforms.json)
