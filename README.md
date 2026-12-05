# Ragentic manifests

A Git-backed catalog of developer platforms, model providers, individual agents and teams. Find source control, cloud infrastructure, hosting, payments, package registries, CI and coding tools. Install an Agency Agents software team or use Ragentic’s health agents to inspect goals, providers and workflows. [Catalog directory](catalog/CATALOG.md) · [Public registry](https://manifests.ragentic.io/)

## Use the catalog

In Ragentic, open **Manifest registries** at `/catalog/registries` and add a **Git repository**. Set the repository to `https://github.com/ragentic-io/manifests`, the prefix to `catalog`, and the commit to the full 40-character SHA you reviewed. Ragentic checks each object’s SHA-256 against the index at that commit.

| Find | Label selector |
| --- | --- |
| Git forges and review tools | `domain=source-control` |
| Python package registries | `domain=package-management,ecosystem=python` |
| OpenAI-compatible model providers | `kind=model-provider,protocol=openai` |
| Individual Ragentic health agents | `kind=agent,domain=system-health` |
| The Agency Agents software team | `kind=team,origin=agency-agents` |

Published applications offer connection setup. Drafts offer a definition preview. For an installable item, review its manifests, model choices and plan before applying. An organization admin can install a provider template and bind a credential locally or connect an OpenCode relay. [Platform inventory](catalog/curated-platforms.json) · [Item inventory](catalog/curated-items.json) · [Provider setup and agent sources](catalog/sources/README.md)

## Contribute

Install Git, Elixir 1.20.4, Erlang/OTP 29.1.2, Python 3, Make and a C compiler. Add the reviewed source, provenance, rights and labels under `catalog/apps/` or `catalog/items/` and update its inventory. Run the checks and commit source and generated files together. [Contributor guide](catalog/README.md) · [Operator runbook](deploy/README.md)

```sh
mix deps.get
mix catalog.build
python3 scripts/check-curation.py
mix precommit
```

Ragentic’s code uses PolyForm Noncommercial 1.0.0. Upstream definitions retain their own licenses and notices. [License](LICENSE)
