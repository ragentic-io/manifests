---
title: "Test messages for any bus"
kind: "Stream"
categories: ["examples","iot"]
labels: {"audience":"data","category":"examples","domain":"messaging","kind":"stream","needs.connection":"true","origin":"ragentic","tested":"validated"}
---
# Test messages for any bus

Publishes a made-up sensor reading on a subject of any bus connection every few seconds, so the other bus items can be tried before a real producer exists. The connection, subject, rate and number of sensors are settings; the test published to an in-memory bus. Pause or delete it when real messages arrive.

Install: `ragentic install test-message-source` (version 1.0.0, publisher ragentic).

## Contents

- Stream `automation/test-message-source`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/test-message-source.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
