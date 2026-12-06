# Catalog labels

The Git indexes include a flat map of reviewed string labels on every entry. Application labels live at `manifest.metadata.labels` in `manifest.json`. Installable manifest labels live at `item.labels` in `item.json`. Filter before downloading a bundle in the Ragentic client, public catalog or HTTP API. [Machine-readable taxonomy](taxonomy.json)

## Select entries

| Selector | Matches |
| --- | --- |
| `domain=source-control` | Source-control platforms |
| `kind=application,vendor=openai` | OpenAI’s API connector |
| `kind=model-provider,vendor=openai` | The installable OpenAI provider |
| `kind=model-provider,transport=relay` | CLI-backed providers |
| `domain=package-management,ecosystem in (rust,python)` | Rust and Python registries |
| `origin=agency-agents,role=code-reviewer` | The Agency code reviewer |
| `kind=agent,domain=system-health` | Individual health agents |
| `needs.nothing=true` | Items that run as installed |
| `audience=household,tested=exercised` | Household items that were installed and run in a test |

Commas combine requirements. Use `in (...)` to match any listed value. In the public API, send the expression as a URL-encoded `selector` on `/api/v1/manifests` for applications or `/api/v1/items` for installable items. For example, this returns system-health agents and the facet counts for the result.

```sh
curl -G https://manifests.ragentic.io/api/v1/items \
  --data-urlencode 'selector=kind=agent,domain=system-health'
```

## Choose labels

| Key | What to record |
| --- | --- |
| `kind` | `application` for a connector. For installable items use the manifest kind in lowercase kebab-case, such as `model-provider`, `agent` or `team`. |
| `domain`, `category` | The entry’s main purpose and primary catalog category. For example, individual health agents use `domain=system-health` and `category=operations`. |
| `origin`, `vendor` | Who authored the definition and which product it targets. An OpenCode provider template can have `origin=ragentic,vendor=opencode`. |
| `audience`, `role` | The primary users of the entry and an individual agent’s job. |
| `ecosystem` | A relevant language, format or platform, such as `python`, `oci` or `kubernetes`. |
| `protocol`, `transport` | The connector format or provider protocol, and the provider’s connection method. Examples include `protocol=openapi`, `protocol=openai` and `transport=relay`. |
| `provides`, `capability.<name>` | The job an application fulfills and operations it exposes. Each capability has the string value `"true"`. |
| `maturity`, `auth` | Application publication state (`published` or `draft`) and the authentication used for the described interface. |
| `needs.<what>` | What an installable item needs from the person, derived from its declarations: `needs.model`, `needs.api-key`, `needs.connection`, `needs.service`, or `needs.nothing` when it runs as installed. Each has the value `"true"`. The build refuses an item whose labels differ from what it declares. |
| `tested` | How far an installable item was tried, from the install report: `exercised`, `installed` or `validated`. Written by the importer, never by hand. |
| `region`, `compliance`, `pricing` | Optional, verified attributes of the API. Omit unknown values. |

Keys and values follow Kubernetes label conventions. The taxonomy lists the accepted vocabulary. Update it when introducing a new domain, transport or enumerated value. New manifest kinds, vendors, ecosystems and agent roles use slugs. [Taxonomy](taxonomy.json) · [Category IDs](../categories.json)

## Check a change

Run `mix catalog.build` followed by `python3 scripts/check-curation.py`. The check reads the committed source, validates every label and compares it to the corresponding index entry. `mix catalog.build --check` verifies exact object bytes and generated listings. Optional application label proposals can be generated with `python3 -I catalog/labels/label.py propose`, reviewed in `proposals.json`, then applied with `label.py apply`. [Contributor guide](../README.md)
