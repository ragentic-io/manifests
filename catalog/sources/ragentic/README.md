# Ragentic's own items

Each YAML file under this directory is one installable item. `mix catalog.import ragentic` turns it into `catalog/items/<id>/` (`Manifests.Items.RagenticSources`), and `mix catalog.build` puts it in the index. The folders group items by who they are for; a folder name has no meaning to the catalog.

## A source file

```yaml
id: weather-board                 # lowercase, digits and -, at most 40 characters, unique in the catalog
kind: Bundle                      # the kind of its manifests, or Bundle for a mix of kinds
title: Weather board              # what a person calls it, sentence case
description: >-                   # one to three plain sentences: what it does, what it leaves you with, what it waits for
  A three-day forecast for your town on a page of its own. …
categories: [home, location]      # one to four ids from catalog/categories.json, the main one first
audience: household               # one value of the audience label (catalog/labels/taxonomy.json)
domain: weather                   # one value of the domain label
keywords: [weather, forecast]     # three to six words a person would search for
workspace: home                   # where its manifests go unless the person chooses another
labels: {vendor: open-meteo}      # optional extra labels from the taxonomy
params: {…}                       # the setup form, below
requires: {…}                     # outside services and connections, below
models: {…}                       # one entry per Agent, below
manifests: […]                    # the manifests, as a YAML list
```

The importer adds each manifest's `apiVersion` and namespace (the item's workspace), the workspace parameter, the publisher, the licence, the provenance and the labels `kind`, `origin`, `category`, `audience`, `domain`, `needs.*` and `tested`.

## The setup form: `params`

A parameter is one field of the form Ragentic shows before it installs. Use it in a manifest as `{{install.NAME}}`. A string that is only the placeholder takes the value's type, so an integer field stays a number.

```yaml
params:
  place:
    label: Place                          # required: what the form calls it
    help: The name shown at the top of the page.   # required: one plain sentence
    kind: text                            # text (default), url, email, integer, boolean, enum or secret
    default: Wellington                   # or: required: true with an example
    order: 1                              # position in the form
    pattern: '^\w+$'                      # optional check, with help as its message
    options: [metric, imperial]           # for kind: enum
    link: {label: Find yours, url: "https://…"}   # optional: where the value is found
  api_key:
    label: Resend API key
    kind: secret
    required: true
    help: Create a key with sending access. It starts with re_.
    credential: {type: static_bearer}     # static_bearer, api_key_header (with header: X-Api-Key) or basic
    link: {label: Get one, url: "https://resend.com/api-keys"}   # required for a secret: the page that issues it
```

A secret never enters the catalog or an install plan. Ragentic stores what the person types as a Credential in their vault and substitutes the Credential's name, so a manifest uses a secret parameter only where a Credential name belongs: `credential: "{{install.api_key}}"` on a Connector or an `http` node. A parameter either has a default or is required with an `example` (the harness installs with the example). Every declared parameter is used, and every placeholder is declared, or validation fails.

Do not name a workflow node, a page variable or a data source `install`: `{{install.x}}` is replaced before the manifest is applied.

## What it needs besides answers: `requires`

```yaml
requires:
  services:                       # an outside service the manifests talk to
    - title: Open-Meteo
      url: https://open-meteo.com/en/docs       # where it is obtained or documented
      why: The forecast comes from its free API. It needs no key for non-commercial use.
  connectors:                     # a connection the person makes in Ragentic first
    - kind: slack
      title: A Slack connection
      why: The digest is posted to a channel through it.
      link: {label: Create a Slack app, url: "https://api.slack.com/apps"}
```

Every outside dependency is declared, each with the link to where the person gets it. An item that calls an outside API uses the provider's published definition or documented endpoint. An app (a Connector of type `app`) names the provider's OpenAPI or GraphQL definition by URL at a pinned commit, with `include` listing the operations it exposes, and never copies the definition into the catalog.

## Agents: `models`

An Agent carries no model. Name the size it needs and Ragentic maps it to one of the person's providers:

```yaml
models:
  meeting-notes-writer: {tier: medium, tools: false, why: "Reads a long transcript and writes a short, exact summary"}
```

`tier` is `large`, `medium` or `small`; `tools: true` when the agent calls tools; `vision: true` when it reads images.

## Trying an item

An item is listed as tried only when Ragentic's install harness says so. The harness (`test/ragentic/registry/catalog_install_test.exs` in ragentic) installs each item into a fresh organization with its defaults and examples, stores a stand-in Credential for each secret, waits for every manifest to become Ready, then runs what was installed: a Workflow to its end, a Stream with one message, a Page rendered, an Artifact opened, an Agent for one turn on a stand-in model.

Outside HTTP is answered only from the item's fixture, `catalog/sources/fixtures/<id>.json`:

```json
{
  "recorded": "2026-12-05 from api.open-meteo.com",
  "http": [{"host": "api.open-meteo.com", "path": "/v1/forecast", "json": {"daily": {"time": ["2026-12-06"]}}}],
  "input": {"rows": []},
  "inputs": {"a-workflow-name": {}},
  "streams": {"a-stream-name": [{"text": "hello"}]},
  "tools": {"a-tool-name": {"x": 1}},
  "params": {"repository": "octocat/Hello-World"},
  "before": [{"kind": "Connector", "metadata": {"name": "bus"}, "spec": {"type": "data", "driver": "memory"}}],
  "sample": false
}
```

`http` holds responses recorded from the real service (trim them to what the item reads; never a key, a token or personal data). Set `"sample": true` when a response is copied from the provider's documentation instead, because the service needs an account: the item is then listed as installed, not as run. `before` holds manifests that stand in for a connection the item needs. A request no fixture answers fails the trial and is named in the report.

`scripts/install-report.py` writes the harness's result to `catalog/sources/install-report.json`, and the importer reads each item's `tested` label from it: `exercised`, `installed`, or `validated` for an item nobody has installed.

## Words

Titles, descriptions, labels and help are written for the person installing the item. Say what it does and what it needs in plain words. No brand adjectives, no exclamation marks, and no promise the item does not keep: a description names what the item waits for when it does nothing on its own.
