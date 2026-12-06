---
title: "Graph analyst"
kind: "Agent"
categories: ["analytics","ai"]
labels: {"audience":"data","category":"analytics","domain":"data","kind":"agent","needs.model":"true","origin":"ragentic","role":"graph-analyst","tested":"validated"}
---
# Graph analyst

Ask a question about your organization's graph in plain words and get the answer with the read-only Cypher query it ran, so you can run it again yourself. It never writes to the graph.

Install: `ragentic install graph-analyst` (version 1.0.0, publisher ragentic).

## Contents

- Agent `agents/graph-analyst`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `graph-analyst` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/graph-analyst.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
