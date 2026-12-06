---
title: "Downtime log with a Pareto chart"
kind: "Bundle"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"exercised"}
---
# Downtime log with a Pareto chart

A form for logging each stop (station, reason, minutes lost, a note) and a page that ranks the reasons by minutes lost over the last 30 days, next to the latest stops. The ranking is worked out again with every stop logged and once a night, so old stops drop out on their own.

Install: `ragentic install downtime-log` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `plant/downtime-record`
- Workflow `plant/downtime-rank`
- Site `plant/downtime`
- Page `plant/downtime-log`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/downtime-log.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
