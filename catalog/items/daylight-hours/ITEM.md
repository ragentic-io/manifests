---
title: "Sunrise, sunset and day length"
kind: "Bundle"
categories: ["home","location"]
labels: {"audience":"household","category":"home","domain":"weather","kind":"bundle","needs.service":"true","origin":"ragentic","tested":"validated","vendor":"open-meteo"}
---
# Sunrise, sunset and day length

Sunrise, sunset, hours of daylight and the strongest UV of each of the next seven days for your town, on a page of its own. A workflow reads Open-Meteo every morning and keeps the days in the workspace graph. Run the workflow once after installing to fill the page.

Install: `ragentic install daylight-hours` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `home/daylight-fetch`
- Site `home/daylight`
- Page `home/daylight-week`

## Source

ragentic-io/manifests `catalog/sources/ragentic/household/daylight-hours.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
