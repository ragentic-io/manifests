---
title: "Ragentic system health"
kind: "Team"
categories: ["operations","ai"]
labels: {"audience":"operations","category":"operations","domain":"system-health","kind":"team","needs.model":"true","origin":"ragentic","tested":"exercised"}
---
# Ragentic system health

Inspect task pickup, provider readiness and workflow runs with four read-only agents. The lead reports evidence and unanswered checks.

Install: `ragentic install ragentic-system-health` (version 1.0.2, publisher ragentic).

## Contents

- Agent `system-health/goal-health`
- Agent `system-health/provider-health`
- Agent `system-health/workflow-health`
- Agent `system-health/health-lead`
- Team `system-health/ragentic-health`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `goal-health` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `health-lead` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `provider-health` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `workflow-health` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/ragentic `examples/packs/ragentic-health.yaml` at `4c453adc05315b1e5d49654b3cce0348edd80093`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
