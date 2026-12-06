---
title: "Simulated press PLC with an HMI page"
kind: "Bundle"
categories: ["industrial","devices"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Simulated press PLC with an HMI page

A mock S7-1200 running a small press cell program in Structured Text (start, stop, strokes, strokes a minute, oil temperature, an overheat fault), an s7 connector to it, a stream that reads its tags every two seconds into the graph, and an HMI page with Start and Stop buttons. To use it with real equipment, point the connector at the PLC's address, change the tag list, and decide who may write before you keep allowControl on.

Install: `ragentic install simulated-press-plc` (version 1.0.0, publisher ragentic).

## Contents

- PlcSimulator `plant/press-sim`
- Connector `plant/press-plc`
- Stream `plant/press-tags`
- Workflow `plant/press-start`
- Workflow `plant/press-stop`
- Site `plant/press-hmi`
- Page `plant/press-hmi`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/simulated-press-plc.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
