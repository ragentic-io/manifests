---
title: "Runbook writer for a workflow"
kind: "Agent"
categories: ["operations"]
labels: {"audience":"operations","category":"operations","domain":"incident-management","kind":"agent","needs.model":"true","origin":"ragentic","role":"runbook-writer","tested":"exercised"}
---
# Runbook writer for a workflow

Writes an on-call runbook for one of your workflows or streams from what it really does: what it depends on, how it has failed before, what to check first and how to restart it safely. It reads the manifest and its past runs.

Install: `ragentic install workflow-runbook-writer` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/workflow-runbook-writer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `workflow-runbook-writer` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/workflow-runbook-writer.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
