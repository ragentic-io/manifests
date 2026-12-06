---
title: "Daily exchange rates for invoicing"
kind: "Bundle"
categories: ["finance","open-data"]
labels: {"audience":"small-business","category":"finance","domain":"finance","kind":"bundle","needs.service":"true","origin":"ragentic","tested":"exercised","vendor":"frankfurter"}
---
# Daily exchange rates for invoicing

Keeps the day's reference exchange rates from your home currency to the currencies you invoice or buy in, read every weekday morning from the free Frankfurter API. A page shows today's rates, how much one unit of each foreign currency costs you, and how one rate moved. Run the workflow once after installing to fill the page.

Install: `ragentic install exchange-rates` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `office/exchange-rates-fetch`
- Site `office/rates`
- Page `office/rates-today`

## Source

ragentic-io/manifests `catalog/sources/ragentic/business/exchange-rates.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
