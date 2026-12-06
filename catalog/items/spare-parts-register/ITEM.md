---
title: "Spare parts register with minimum stock"
kind: "Bundle"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"supply-chain","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"exercised"}
---
# Spare parts register with minimum stock

A register of maintenance spares with where each is kept, how many are on hand and the minimum to hold, a form to add or correct a part, another to book parts out and in, and a page that puts the parts below their minimum first. A rule marks the page's manifest while any part is below minimum, so a workflow or an agent can act on it.

Install: `ragentic install spare-parts-register` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `plant/spare-part-add`
- Workflow `plant/spare-part-book`
- Site `plant/spares`
- Page `plant/spare-parts`
- Rule `plant/spare-parts-below-minimum`

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/spare-parts-register.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
