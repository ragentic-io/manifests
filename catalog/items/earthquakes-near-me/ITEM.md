---
title: "Earthquakes near you"
kind: "Bundle"
categories: ["home","open-data"]
labels: {"audience":"household","category":"home","domain":"geospatial","kind":"bundle","needs.service":"true","origin":"ragentic","tested":"validated","vendor":"usgs"}
---
# Earthquakes near you

Earthquakes of magnitude 2.5 and over within a distance you choose of your home, with how far away each was, on a page of its own. A workflow reads the United States Geological Survey's worldwide feed every hour and keeps the last thirty days in the workspace graph. Run the workflow once after installing to start the list.

Install: `ragentic install earthquakes-near-me` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `home/earthquakes-fetch`
- Site `home/earthquakes`
- Page `home/earthquakes-near-home`

## Source

ragentic-io/manifests `catalog/sources/ragentic/household/earthquakes-near-me.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
