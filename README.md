# Ragentic manifests

This repository contains the reviewed application and item catalog served at
[manifests.ragentic.io](https://manifests.ragentic.io/), the tools that build it,
and the Phoenix registry server. Applications contain connector definitions,
operation graphs, provenance, and setup information. Items contain reusable
Ragentic manifests.

The catalog contains 50 developer platforms, including GitHub, GitLab, Bitbucket, AWS, Azure, Google Cloud, Vercel, Stripe and PayPal. It also includes a Ragentic system-health team. [Curated inventory](catalog/curated-platforms.json)

Start with the [application directory](catalog/CATALOG.md) or the searchable
catalog. **Published** applications have reviewed connection setup. **Drafts**
are available for discovery and definition preview; they cannot be connected
until reviewed and promoted. Building or serving a draft does not change its
readiness.

## Git catalog format

A source is a Git repository, a full 40-character commit SHA, and an optional
catalog directory prefix. For this repository, use
`https://github.com/ragentic-io/manifests`, the SHA of a reviewed commit, and
`catalog`. A branch or tag name is not a source revision. Ragentic reads public GitHub sources over HTTPS and can read another host through an operator-configured local Git mirror. The commit binds all
indexes, source classes, and objects at one revision.

Under the prefix, `index.json`, `browse-index.json`, and `items-index.json` are
plain UTF-8 JSON objects with `kind` and `entries`. Every entry retains its id,
version, and lowercase SHA-256 `digest`. The matching files are
`bundles/<digest>.json`, `browse-bundles/<digest>.json`, and
`item-bundles/<digest>.json`. Each is a plain UTF-8 JSON payload with `kind`,
its application or item id, and version. The digest is SHA-256 of the **exact
file bytes**, including the terminal newline. The Git commit fixes both the
index and every referenced object; there is no signing key, trust root,
expiration, or checkpoint configuration.

The site and HTTP API serve this content from the imported Git revision. The
server can also import older Git commits to expose version history. Its image
contains a catalog snapshot for the site; that snapshot is associated with a
full commit SHA.

## Repository layout

| Path | Contents |
| --- | --- |
| [`catalog/apps/`](catalog/apps/) | Reviewed application source: `manifest.json` and listing front matter in `MANIFEST.md` |
| [`catalog/items/`](catalog/items/) | Reviewed item source: `item.json` and its listing |
| [`catalog/index.json`](catalog/index.json), [`catalog/bundles/`](catalog/bundles/) | Published application index and objects |
| [`catalog/browse-index.json`](catalog/browse-index.json), [`catalog/browse-bundles/`](catalog/browse-bundles/) | Draft application index and objects |
| [`catalog/items-index.json`](catalog/items-index.json), [`catalog/item-bundles/`](catalog/item-bundles/) | Item index and objects |
| [`catalog/CATALOG.md`](catalog/CATALOG.md) | Generated application directory |
| [`catalog/categories.json`](catalog/categories.json) | Allowed category ids |
| [`catalog/registry.json`](catalog/registry.json) | Registry identity |
| [`lib/mix/tasks/`](lib/mix/tasks/) | Catalog build, validation, import, graph, and documentation tasks |

See [catalog/README.md](catalog/README.md) for source structure and review rules.

## Use a catalog entry

In Ragentic, open **Manifest registries** (`/catalog/registries`) and add a
**Git repository** source. Enter this repository URL, a full reviewed commit
SHA, and the `catalog` prefix. Search for an application or item. **View
definition** works for drafts; **Set up connection** is available for published
applications. Supply credentials only in your Ragentic instance, never in a
catalog contribution.

The site also offers a [search API](https://manifests.ragentic.io/api/v1/manifests),
application details, version history, and plain bundle downloads. Bundle and
detail requests require `?version=latest`, an exact version, or
`?version=sha256:<digest>`; omitting it returns `version_required`.

## Add or change an application

Fork or clone this repository and work from current `main`. Install Git,
Elixir, Erlang/OTP, a C compiler, and Make. CI uses Elixir 1.20.4 / OTP 29.1.2.
Run catalog tasks from the repository root; `--root DIR` selects another catalog
copy. The tasks need no database.

1. Search for an existing entry. Choose a stable id matching
   `[a-z0-9][a-z0-9._-]{0,127}`.
2. Obtain an API definition whose license permits redistribution. Scaffold an
   OpenAPI draft with `mix catalog.new <id> --openapi <url> --title <title>
   --category <category> --endpoint <https-url>`. The provider URL can also be
   a local `file://` URL. See [the task](lib/mix/tasks/catalog.new.ex) for
   credential setup options.
3. Review `catalog/apps/<id>/manifest.json` for the definition, endpoint,
   version, rights, provenance, and setup. Never include real credentials.
4. Edit the JSON front matter of `MANIFEST.md`. Keep new applications in
   `"drafts"`. Use one to four ids from `catalog/categories.json`; an optional
   logo must use HTTPS.
5. After editing an OpenAPI definition, run `mix catalog.graph <id>`. Maintain
   GraphQL and AsyncAPI graphs with their definitions.
6. Run `mix catalog.build` and `mix catalog.validate`, inspect the generated
   diff, and open a PR for review. The same reviewed commit must contain the
   source and generated objects.

To promote a draft, set listing `catalog` and `manifest.spec.status` to
`"published"`. Provide readiness beyond `discovered` or `preview_only`, a
complete credential contract, a connection probe, source and brand rights, and
an `a2ui.messages` setup form. Explain how the connection was tested. Structural
validation does not substitute for a live review.

## Validate and publish

```sh
mix deps.get
mix compile --warnings-as-errors
mix catalog.build
mix catalog.build --check
mix catalog.validate
MIX_TEST_PARTITION=_manifests_readme_write mix precommit
```

`catalog.build` writes canonical JSON with a terminal newline, updates the
generated directory, and prunes unreferenced objects. Repeating it with the
same sources produces identical bytes. `catalog.build --check` and CI compare
the generated files to reviewed source without writing. `catalog.validate`
checks source structure, graphs, setup safety, payload sizes, exact object
digests, and generated documentation.

Maintainers review source and generated files in a PR. Once merged, CI can
build the registry image from that commit. Deployment is controlled separately;
see the [operator runbook](deploy/README.md). No key fetch, signing workflow,
or generated follow-up commit is needed.

Existing registry databases retain historical signature fields. Git imports use the commit and the SHA-256 of the stored bytes. Back up the database before upgrading if you need to roll back to a signed release.

The registry code is licensed under [PolyForm Noncommercial 1.0.0](LICENSE). Each application records the provenance and rights for its upstream definition.
