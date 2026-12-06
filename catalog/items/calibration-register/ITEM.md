---
title: "Calibration register with due dates"
kind: "Bundle"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"quality-assurance","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"exercised"}
---
# Calibration register with due dates

A register of gauges and instruments with their last calibration and interval, a page that shows what is overdue and what falls due in the next 30 days, and a button to record a calibration done today. A workflow works out the days left again every morning.

Install: `ragentic install calibration-register` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `plant/calibration-save`
- Workflow `plant/calibration-done`
- Workflow `plant/calibration-refresh`
- Site `plant/calibration`
- Page `plant/calibration-due`
- Page `plant/calibration-register`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/calibration-register.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
