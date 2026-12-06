---
title: "Uptime check"
kind: "Bundle"
categories: ["operations","software-development"]
labels: {"audience":"developer","category":"operations","domain":"observability","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"exercised"}
---
# Uptime check

Requests one address every five minutes and keeps whether it answered, and with which status, for the last 24 hours in the workspace graph. A status page shows how many checks passed, the latest answer and the recent failures. Run the workflow uptime-check once after installing to see the first result.

Install: `ragentic install uptime-check` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `engineering/uptime-check`
- Site `engineering/uptime`
- Page `engineering/uptime-status`

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/uptime-check.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
