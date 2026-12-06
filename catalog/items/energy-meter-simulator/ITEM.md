---
title: "Energy use by day with a simulated meter"
kind: "Bundle"
categories: ["industrial","analytics"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Energy use by day with a simulated meter

A simulated electricity meter for a workshop or a line, read every thirty seconds, and a page with the load now, today's energy and cost, the last hour's load and a bar chart of energy per day. Days are kept as EnergyDay nodes; replace the stream's input with your meter's readings over Modbus, MQTT or a PLC to use it for real.

Install: `ragentic install energy-meter-simulator` (version 1.0.0, publisher ragentic).

## Contents

- Stream `plant/energy-meter-sim`
- Site `plant/energy`
- Page `plant/energy-use`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/energy-meter-simulator.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
