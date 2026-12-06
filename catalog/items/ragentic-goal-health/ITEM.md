---
title: "Goal and task health"
kind: "Agent"
categories: ["operations","ai"]
labels: {"audience":"operations","category":"operations","domain":"system-health","kind":"agent","needs.model":"true","origin":"ragentic","role":"goal-health","tested":"exercised"}
---
# Goal and task health

Check goal progress, task-worker pickup, relay admission and retry deadlines using current goal records.

Install: `ragentic install ragentic-goal-health` (version 1.0.1, publisher ragentic).

## Contents

- Agent `system-health/goal-health`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `goal-health` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/ragentic `examples/packs/ragentic-health.yaml` at `4c453adc05315b1e5d49654b3cce0348edd80093`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
