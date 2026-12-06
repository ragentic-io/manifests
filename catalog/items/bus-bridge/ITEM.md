---
title: "Filter and forward between buses"
kind: "Stream"
categories: ["cloud","iot"]
labels: {"audience":"operations","category":"cloud","domain":"messaging","kind":"stream","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Filter and forward between buses

Forwards the messages of one bus subject to another subject, on the same connection or a different one, and drops those that fail a condition you write in Lua. Use it to pass MQTT readings on to NATS or Kafka, or to split a noisy subject; the test ran it on an in-memory bus with one message kept and one dropped.

Install: `ragentic install bus-bridge` (version 1.0.0, publisher ragentic).

## Contents

- Stream `automation/bus-bridge`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/bus-bridge.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
