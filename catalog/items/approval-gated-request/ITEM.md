---
title: "Ask before calling an address"
kind: "Workflow"
categories: ["operations","security"]
labels: {"audience":"operations","category":"operations","domain":"business-operations","kind":"workflow","needs.service":"true","origin":"ragentic","tested":"validated"}
---
# Ask before calling an address

Holds each request for a person's approval and, once approved, sends the request's JSON in a POST to the address you set, such as a deploy hook or a refund endpoint. The address and the approvers are settings, and approvals are asked in Ragentic, by link, or in chat where your workspace routes them. The test started it and saw it hold at the approval.

Install: `ragentic install approval-gated-request` (version 1.0.0, publisher ragentic).

## Contents

- Workflow `automation/approval-gated-request`

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/approval-gated-request.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
