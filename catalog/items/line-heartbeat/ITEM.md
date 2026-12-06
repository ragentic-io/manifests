---
title: "Simulated line heartbeat"
kind: "Stream"
categories: ["industrial","examples"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"stream","needs.nothing":"true","origin":"ragentic","tested":"exercised"}
---
# Simulated line heartbeat

A stand-in production line for trying dashboards and rules before real machines are connected. Every five seconds it makes one reading per station (state, cycle time, parts made) and keeps the latest in the workspace graph as Station nodes. Replace its input with a PLC or message bus when you have one.

Install: `ragentic install line-heartbeat` (version 1.0.1, publisher ragentic).

## Contents

- Stream `plant/line-heartbeat`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/line-heartbeat.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
