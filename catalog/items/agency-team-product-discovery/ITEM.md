---
title: "Agency product discovery team"
kind: "Team"
categories: ["product"]
labels: {"audience":"general","category":"product","domain":"product-management","kind":"team","needs.model":"true","origin":"agency-agents","tested":"exercised"}
---
# Agency product discovery team

Turns user feedback and market research into a prioritised roadmap and sprint plan, with requirements written down before anything is built.

Install: `ragentic install agency-team-product-discovery` (version 1.0.1, publisher agency-agents).

## Contents

- Agent `agency/product-manager`
- Agent `agency/product-feedback-synthesizer`
- Agent `agency/product-sprint-prioritizer`
- Agent `agency/product-trend-researcher`
- Team `agency/product-discovery`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `product-feedback-synthesizer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `product-manager` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `product-sprint-prioritizer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `product-trend-researcher` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `product` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
