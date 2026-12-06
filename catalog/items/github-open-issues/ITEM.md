---
title: "Open issues of a GitHub repository"
kind: "Workflow"
categories: ["software-development","productivity"]
labels: {"audience":"developer","category":"software-development","domain":"source-control","kind":"workflow","needs.api-key":"true","needs.service":"true","origin":"ragentic","tested":"installed","vendor":"github"}
---
# Open issues of a GitHub repository

Reads the open issues of one GitHub repository every hour and keeps them in the workspace graph as Issue nodes with title, author, labels and dates, so agents and pages can query them. It works on public repositories with a token of no scopes, and on private ones with a token that can read issues.

Install: `ragentic install github-open-issues` (version 1.0.1, publisher ragentic).

## Contents

- Workflow `engineering/github-open-issues`

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/github-open-issues.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
