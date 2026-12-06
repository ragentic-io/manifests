---
title: "Bus messages to graph nodes"
kind: "Stream"
categories: ["analytics","iot"]
labels: {"audience":"data","category":"analytics","domain":"messaging","kind":"stream","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Bus messages to graph nodes

Reads one subject of a message bus connection and keeps each message as a node in the workspace graph, one node per key, with the subject and the time it arrived. The connection, subject, label and key are settings, so the same stream serves NATS, MQTT, Kafka, Redis or the in-memory bus; the test ran it against two in-memory buses under different names and labels.

Install: `ragentic install bus-to-graph` (version 1.0.0, publisher ragentic).

## Contents

- Stream `automation/bus-to-graph`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/bus-to-graph.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
