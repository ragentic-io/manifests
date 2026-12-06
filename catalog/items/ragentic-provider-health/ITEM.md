---
title: "Model provider health"
kind: "Agent"
categories: ["operations","ai"]
labels: {"audience":"operations","category":"operations","domain":"system-health","kind":"agent","needs.model":"true","origin":"ragentic","role":"provider-health","tested":"exercised"}
---
# Model provider health

Check model-provider status, relay availability, rate limits and available models using provider conditions.

Install: `ragentic install ragentic-provider-health` (version 1.0.1, publisher ragentic).

## Contents

- Agent `system-health/provider-health`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `provider-health` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/ragentic `examples/packs/ragentic-health.yaml` at `4c453adc05315b1e5d49654b3cce0348edd80093`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
