---
title: "OEE dashboard with simulated stations"
kind: "Bundle"
categories: ["industrial","analytics"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# OEE dashboard with simulated stations

Overall equipment effectiveness for four simulated stations through an eight-hour shift: availability, performance and quality per station, the plant figure, and a bar chart that shows which loss is biggest where. The simulator writes OeeStation nodes; feed the same fields from your machines (planned and run minutes, ideal cycle, total and good parts) to use it for real.

Install: `ragentic install oee-dashboard` (version 1.0.0, publisher ragentic).

## Contents

- Stream `plant/oee-sim`
- Site `plant/oee`
- Page `plant/oee-dashboard`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/oee-dashboard.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
