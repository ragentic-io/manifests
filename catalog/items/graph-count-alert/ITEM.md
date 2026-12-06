---
title: "Email when a graph count passes a limit"
kind: "Workflow"
categories: ["operations","communication"]
labels: {"audience":"operations","category":"operations","domain":"observability","kind":"workflow","needs.nothing":"true","origin":"ragentic","tested":"validated"}
---
# Email when a graph count passes a limit

Every fifteen minutes it runs a Cypher query that counts something, such as open alerts or failed orders, and emails the people you name when the count reaches your limit. The query, limit and recipients are settings. Email goes through the server's mailer, which an administrator sets up with SMTP or Mailgun; the test ran it with sending switched to a dry run.

Install: `ragentic install graph-count-alert` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/graph-count-alert`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/graph-count-alert.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
