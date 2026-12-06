---
title: "Usage and cost reporter"
kind: "Agent"
categories: ["ai","analytics"]
labels: {"audience":"operations","category":"ai","domain":"model-serving","kind":"agent","needs.model":"true","origin":"ragentic","role":"usage-reporter","tested":"exercised"}
---
# Usage and cost reporter

Tells you what your agents spent on models today, this week or this month: who spent it, on which models and for what, what caching saved, and how it compares with the period before. It reads the usage records and changes nothing.

Install: `ragentic install usage-reporter` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/usage-reporter`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `usage-reporter` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/usage-reporter.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
