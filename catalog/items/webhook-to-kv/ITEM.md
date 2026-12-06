---
title: "Latest value per key in a key-value store"
kind: "Workflow"
categories: ["cloud","iot"]
labels: {"audience":"data","category":"cloud","domain":"data","kind":"workflow","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Latest value per key in a key-value store

Takes JSON posted to a webhook and stores it under a key built from one of its fields, so the newest payload for each device, order or customer is one read away. The key-value connection is a setting: Redis, SQLite, S3 or the in-memory store; the test ran it against an in-memory SQLite database and the in-memory store. It waits for something to post to its webhook address.

Install: `ragentic install webhook-to-kv` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/webhook-to-kv`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/webhook-to-kv.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
