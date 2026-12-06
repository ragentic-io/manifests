---
title: "Maintenance work orders"
kind: "Bundle"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"exercised"}
---
# Maintenance work orders

A request form and a board of maintenance work orders in three columns (open, in progress, done), with a button on each card to move it along. Orders are WorkOrder nodes in the graph, so a preventive maintenance schedule or an agent can raise them too.

Install: `ragentic install maintenance-work-orders` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `plant/work-order-open`
- Workflow `plant/work-order-move`
- Site `plant/work-orders`
- Page `plant/work-order-board`
- Page `plant/work-order-request`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/maintenance-work-orders.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
