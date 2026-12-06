---
title: "Hacker News front page"
kind: "Bundle"
categories: ["media","software-development"]
labels: {"audience":"developer","category":"media","domain":"news","kind":"bundle","needs.service":"true","origin":"ragentic","tested":"exercised","vendor":"algolia"}
---
# Hacker News front page

Reads the stories on the Hacker News front page every hour through the Algolia search API and keeps them in the workspace graph with points and comment counts, so agents can query them and a page lists them. Run the workflow hacker-news-fetch once after installing.

Install: `ragentic install hacker-news-front-page` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `engineering/hacker-news-fetch`
- Site `engineering/hacker-news`
- Page `engineering/hacker-news-stories`

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/hacker-news-front-page.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
