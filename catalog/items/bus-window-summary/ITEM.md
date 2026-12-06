---
title: "Count and average a bus subject per window"
kind: "Stream"
categories: ["analytics","iot"]
labels: {"audience":"data","category":"analytics","domain":"observability","kind":"stream","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Count and average a bus subject per window

Collects the messages of a bus subject for a time window and keeps one summary node per window with how many arrived and the lowest, highest and average value of one numeric field. The connection, subject, field and window length are settings; the test ran it against an in-memory bus with a short window.

Install: `ragentic install bus-window-summary` (version 1.0.0, publisher ragentic).

## Contents

- Stream `automation/bus-window-summary`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/bus-window-summary.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
