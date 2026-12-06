---
title: "Air quality for your town"
kind: "Bundle"
categories: ["home","location"]
labels: {"audience":"household","category":"home","domain":"weather","kind":"bundle","needs.service":"true","origin":"ragentic","tested":"exercised","vendor":"open-meteo"}
---
# Air quality for your town

The air quality index, fine particles, ozone and nitrogen dioxide for your town now, with the next two days hour by hour, on a page of its own. A workflow reads Open-Meteo every hour and keeps the readings in the workspace graph. Run the workflow once after installing to fill the page.

Install: `ragentic install air-quality-board` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `home/air-quality-fetch`
- Site `home/air-quality`
- Page `home/air-quality-now`

## Source

ragentic-io/manifests `catalog/sources/ragentic/household/air-quality-board.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
