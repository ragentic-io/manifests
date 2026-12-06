---
title: "Web page change watcher"
kind: "Workflow"
categories: ["productivity","analytics"]
labels: {"audience":"general","category":"productivity","domain":"observability","kind":"workflow","needs.service":"true","origin":"ragentic","tested":"validated"}
---
# Web page change watcher

Fetches one address every hour, keeps a fingerprint of what it answered and records a change node when the fingerprint differs from the last one. The address is a setting, so the same workflow watches a status page, a price list or a terms page; the test ran it on two different pages. Pages that change on every load, such as ones with a clock, report a change every time.

Install: `ragentic install url-change-watcher` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/url-change-watcher`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/url-change-watcher.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
