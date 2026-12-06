---
title: "Stream watcher"
kind: "Agent"
categories: ["operations","analytics"]
labels: {"audience":"operations","category":"operations","domain":"observability","kind":"agent","needs.model":"true","origin":"ragentic","role":"stream-health","tested":"exercised"}
---
# Stream watcher

Tells you whether your streams are flowing: which are running or paused, where messages are dropped or erroring, and which processor to look at. It reads stream status and recent traffic and changes nothing.

Install: `ragentic install stream-watcher` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/stream-watcher`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `stream-watcher` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/stream-watcher.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
