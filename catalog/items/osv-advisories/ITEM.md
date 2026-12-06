---
title: "Dependency advisories"
kind: "Bundle"
categories: ["security","software-development"]
labels: {"audience":"developer","category":"security","domain":"security","kind":"bundle","needs.service":"true","origin":"ragentic","tested":"exercised","vendor":"osv"}
---
# Dependency advisories

Asks the OSV database every morning which published security advisories affect the package versions you list, and keeps each package and each advisory in the workspace graph. A page lists them with links to the full advisory. Run the workflow osv-advisories-check once after installing.

Install: `ragentic install osv-advisories` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `engineering/osv-advisories-check`
- Site `engineering/advisories`
- Page `engineering/advisories-list`

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/osv-advisories.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
