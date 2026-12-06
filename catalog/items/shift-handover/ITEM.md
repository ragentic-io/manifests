---
title: "Shift handover log"
kind: "Bundle"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Shift handover log

A handover form for the end of each shift (safety, quality, output against plan, equipment and open issues) and a page with the latest handovers, so the next shift starts from what was written rather than what was remembered. Each handover is kept as a ShiftHandover node that agents and other pages can read.

Install: `ragentic install shift-handover` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `plant/shift-handover-record`
- Site `plant/handover`
- Page `plant/shift-handover-list`
- Page `plant/shift-handover-form`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/shift-handover.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
