---
title: "Alert when nodes stop updating"
kind: "Workflow"
categories: ["operations","iot"]
labels: {"audience":"operations","category":"operations","domain":"system-health","kind":"workflow","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Alert when nodes stop updating

Every five minutes it looks at the nodes of one label and records a StaleAlert node for each one whose time field is older than the minutes you allow, and marks the alert fresh again when the node updates. The label, time field and minutes are settings, so it watches what any stream or workflow keeps, such as the received_at of the bus items in this group. The test ran it over an empty graph.

Install: `ragentic install stale-node-alert` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/stale-node-alert`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/stale-node-alert.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
