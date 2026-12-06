---
title: "Tank level gauge with a simulated tank"
kind: "Bundle"
categories: ["industrial","iot"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Tank level gauge with a simulated tank

A simulated storage tank that fills and draws down over about twenty minutes, and a page with its level on a dial, the high and low marks, a lamp for each and the last readings as a chart. Swap the stream's input for a level transmitter read from a PLC or a bus when you have one; the page stays as it is.

Install: `ragentic install tank-level-simulator` (version 1.0.0, publisher ragentic).

## Contents

- Stream `plant/tank-level-sim`
- Site `plant/tank-level`
- Page `plant/tank-level-gauge`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/tank-level-simulator.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
