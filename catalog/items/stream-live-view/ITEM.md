---
title: "Live view of any stream"
kind: "Bundle"
categories: ["analytics","operations"]
labels: {"audience":"operations","category":"analytics","domain":"observability","kind":"bundle","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Live view of any stream

A page that shows the newest messages of one stream as a table and a chart of one field, read again every ten seconds. The stream is a setting, so it works over any stream in the organization, including the bus items in this group; the test rendered it over two different stand-in streams.

Install: `ragentic install stream-live-view` (version 1.0.0, publisher ragentic).

## Contents

- Site `automation/stream-live`
- Page `automation/stream-live-messages`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/stream-live-view.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
