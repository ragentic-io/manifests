---
title: "Production schedule by day"
kind: "Bundle"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"exercised"}
---
# Production schedule by day

A form for production orders (order number, product, quantity, line, due date) and a page that lays the coming days out one card each, with the orders due that day and the quantity per day as a bar chart. Days that have passed leave the page on their own each night.

Install: `ragentic install production-schedule` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `plant/production-order-save`
- Workflow `plant/production-schedule-roll`
- Site `plant/schedule`
- Page `plant/production-schedule`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/production-schedule.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
