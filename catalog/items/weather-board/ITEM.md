---
title: "Weather board"
kind: "Bundle"
categories: ["home","location"]
labels: {"audience":"household","category":"home","domain":"weather","kind":"bundle","needs.service":"true","origin":"ragentic","tested":"validated"}
---
# Weather board

A three-day forecast for your town on a page of its own. A workflow reads Open-Meteo every morning at six and keeps each day in the workspace graph; the page shows highs, lows, rain and wind. Run the workflow once after installing to fill the page.

Install: `ragentic install weather-board` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `home/weather-fetch`
- Site `home/weather`
- Page `home/weather-forecast`

## Source

ragentic-io/manifests `catalog/sources/ragentic/household/weather-board.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
