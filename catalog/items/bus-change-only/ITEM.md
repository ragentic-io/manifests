---
title: "Keep only real changes from a bus"
kind: "Stream"
categories: ["iot","analytics"]
labels: {"audience":"operations","category":"iot","domain":"industrial-automation","kind":"stream","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Keep only real changes from a bus

Reads readings from a bus subject and keeps one only when its value moved by more than a deadband since the value kept for the same key, so a sensor that reports every second leaves a node that changes only when something happens. The connection, subject, key, value field and deadband are settings; the test ran it against an in-memory bus.

Install: `ragentic install bus-change-only` (version 1.0.0, publisher ragentic).

## Contents

- Stream `automation/bus-change-only`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/bus-change-only.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
