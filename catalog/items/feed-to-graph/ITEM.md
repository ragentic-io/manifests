---
title: "RSS or Atom feed to graph nodes"
kind: "Workflow"
categories: ["media","research"]
labels: {"audience":"general","category":"media","domain":"news","kind":"workflow","needs.service":"true","origin":"ragentic","tested":"validated"}
---
# RSS or Atom feed to graph nodes

Reads an RSS or Atom feed every hour and keeps each entry as a FeedItem node with its title, link, date and summary, keyed by its id, so a new post shows up once however often it is read. The feed address is a setting; the test ran it on a recorded RSS feed from NASA and a recorded Atom feed of GitHub releases.

Install: `ragentic install feed-to-graph` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/feed-to-graph`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/feed-to-graph.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
