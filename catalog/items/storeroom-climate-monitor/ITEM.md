---
title: "Store room temperature and humidity with excursions"
kind: "Bundle"
categories: ["industrial","iot"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Store room temperature and humidity with excursions

A simulated temperature and humidity sensor for a store room, read every minute, and a page with the conditions now, the last hours as charts with the allowed range shaded, and a list of excursions: when the room left its range, for how long and how far. Replace the stream's input with a real sensor on a bus or a PLC when you have one.

Install: `ragentic install storeroom-climate-monitor` (version 1.0.0, publisher ragentic).

## Contents

- Stream `plant/storeroom-climate-sim`
- Site `plant/storeroom`
- Page `plant/storeroom-climate`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/storeroom-climate-monitor.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
