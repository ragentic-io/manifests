---
title: "Publish graph changes to a bus"
kind: "Workflow"
categories: ["cloud","analytics"]
labels: {"audience":"data","category":"cloud","domain":"messaging","kind":"workflow","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Publish graph changes to a bus

Whenever nodes of a label change in the graph, publishes them in one message on a bus subject, so systems outside Ragentic can follow what agents, streams and workflows write. The label, connection and subject are settings; run by hand it publishes the newest hundred. The test ran it against an in-memory bus.

Install: `ragentic install graph-to-bus` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/graph-to-bus`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/graph-to-bus.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
