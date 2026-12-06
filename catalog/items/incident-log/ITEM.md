---
title: "Incident log"
kind: "Bundle"
categories: ["operations","software-development"]
labels: {"audience":"developer","category":"operations","domain":"incident-management","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Incident log

A small incident tracker on a page of its own: a form opens an incident, each incident has a timeline of status updates, and open and resolved incidents are listed apart. Everything is kept in the workspace graph as Incident and IncidentUpdate nodes, where agents can read it.

Install: `ragentic install incident-log` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `engineering/incident-record`
- Site `engineering/incidents`
- Page `engineering/incidents-list`
- Page `engineering/incidents-one`

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/incident-log.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
