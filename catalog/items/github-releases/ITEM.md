---
title: "Release notes of a GitHub repository"
kind: "Bundle"
categories: ["software-development","productivity"]
labels: {"audience":"developer","category":"software-development","domain":"continuous-delivery","kind":"bundle","needs.service":"true","origin":"ragentic","tested":"validated","vendor":"github"}
---
# Release notes of a GitHub repository

Reads the ten newest releases of one public GitHub repository every six hours and keeps each with its notes in the workspace graph, so a page shows what changed in each version. It needs no token; GitHub allows 60 such requests an hour from one address. Run the workflow github-releases-fetch once after installing.

Install: `ragentic install github-releases` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `engineering/github-releases-fetch`
- Site `engineering/releases`
- Page `engineering/releases-changes`

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/github-releases.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
