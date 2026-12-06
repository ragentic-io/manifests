---
title: "Workflow doctor"
kind: "Agent"
categories: ["operations","ai"]
labels: {"audience":"operations","category":"operations","domain":"observability","kind":"agent","needs.model":"true","origin":"ragentic","role":"workflow-health","tested":"validated"}
---
# Workflow doctor

Name a workflow or a failed run and it reads the run's nodes and log lines, finds the node that failed and explains why in plain words, with the change that would fix it. It reads runs and manifests and changes nothing.

Install: `ragentic install workflow-doctor` (version 1.0.0, publisher ragentic).

## Contents

- Agent `agents/workflow-doctor`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `workflow-doctor` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/workflow-doctor.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
