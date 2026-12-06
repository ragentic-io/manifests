---
title: "Webhook JSON to graph nodes"
kind: "Workflow"
categories: ["cloud","productivity"]
labels: {"audience":"data","category":"cloud","domain":"data","kind":"workflow","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Webhook JSON to graph nodes

Gives you a webhook address that takes JSON from any system, one object or a list, and keeps each object as a node keyed by one of its fields. The label, key and the path to the list are settings, so one install takes form submissions and another takes order events; the test posted two sample payloads of different shapes. It waits for something to post to its address.

Install: `ragentic install webhook-to-graph` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/webhook-to-graph`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/webhook-to-graph.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
