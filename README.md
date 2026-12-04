# Ragentic manifests

A Git-backed catalog of 50 developer platforms and a four-agent team for checking Ragentic system health. It covers source control, cloud infrastructure, hosting, payments, data and developer tools. The Phoenix registry serves a searchable directory and version history. [Browse the catalog](https://manifests.ragentic.io/) · [Platform inventory](catalog/curated-platforms.json) · [System health team](catalog/items/ragentic-system-health/ITEM.md)

## Use the catalog

In Ragentic, open **Manifest registries** at `/catalog/registries` and add a **Git repository** source.

| Setting | Value |
| --- | --- |
| Repository | `https://github.com/ragentic-io/manifests` |
| Commit | Full 40-character SHA of the revision you reviewed |
| Prefix | `catalog` |

Ragentic reads the indexes and objects from that commit and checks each object's SHA-256 against the index. It can also read a repository through an operator-configured local Git mirror.

Choose **Set up connection** for a published application and enter credentials in your Ragentic instance. Draft entries offer definition preview. The catalog contains 11 published applications and 39 drafts. [Application directory](catalog/CATALOG.md)

## Contribute

Install Git, Elixir 1.20.4, Erlang/OTP 29.1.2, Make and a C compiler. Edit an application under `catalog/apps/` or an item under `catalog/items/`. Include the upstream definition's provenance and redistribution rights. For OpenAPI changes, regenerate the operation graph with `mix catalog.graph <id>`.

```sh
mix deps.get
mix catalog.build
mix catalog.build --check
mix catalog.validate
mix precommit
```

Commit the source and generated files together. The contributor guide covers new drafts, connection probes, model selection and promotion. The operator runbook covers importing and deploying a reviewed revision. [Catalog guide](catalog/README.md) · [Operator runbook](deploy/README.md)

The registry code uses PolyForm Noncommercial 1.0.0. Each upstream definition retains its own rights and notices. [License](LICENSE)
