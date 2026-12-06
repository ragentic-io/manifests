---
title: "Remove old nodes of a label"
kind: "Workflow"
categories: ["operations","analytics"]
labels: {"audience":"data","category":"operations","domain":"data","kind":"workflow","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Remove old nodes of a label

Once a day it deletes the nodes of one label in this workspace whose time field is older than the days you keep, with their edges, so feeds that write a node per message do not grow without end. The label, time field and days are settings; the test ran it over an empty graph. It deletes at most a thousand nodes a run.

Install: `ragentic install graph-retention` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/graph-retention`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/graph-retention.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
