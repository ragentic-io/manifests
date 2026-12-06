---
title: "JSON API list to graph nodes"
kind: "Workflow"
categories: ["open-data","analytics"]
labels: {"audience":"data","category":"open-data","domain":"data","kind":"workflow","needs.service":"true","origin":"ragentic","tested":"validated"}
---
# JSON API list to graph nodes

Fetches a JSON address on a schedule, picks the list at a path you give and keeps each item as a node, keyed by one of its fields, with nested fields flattened one level. The address, path, label and key are settings; the test ran the same workflow on the USGS earthquake feed and on GitHub's releases API from recorded answers. It suits APIs that need no key.

Install: `ragentic install json-api-poller` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/json-api-poller`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/json-api-poller.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
