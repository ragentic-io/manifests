---
title: "Diagram designer"
kind: "Agent"
categories: ["diagrams","ai"]
labels: {"audience":"general","category":"diagrams","domain":"design","kind":"agent","needs.model":"true","origin":"ragentic","tested":"validated"}
---
# Diagram designer

An agent Blobly asks when a sentence on a diagram is more than he can read word for word. It answers with drawing operations the canvas applies, and needs no tools of its own.

Install: `ragentic install diagram-designer` (version 1.0.0, publisher ragentic).

## Contents

- Agent `ops/diagram-designer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `diagram-designer` | large+tools | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |

## Source

ragentic-io/ragentic `examples/diagram-designer.yaml` at `4c453adc05315b1e5d49654b3cce0348edd80093`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
