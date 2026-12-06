---
title: "Agency product design team"
kind: "Team"
categories: ["design"]
labels: {"audience":"general","category":"design","domain":"design","kind":"team","needs.model":"true","origin":"agency-agents","tested":"exercised"}
---
# Agency product design team

Designs and checks a product interface: user research, layout and CSS foundations, a component system that fits the brand, and a final review before the screens ship.

Install: `ragentic install agency-team-product-design` (version 1.0.1, publisher agency-agents).

## Contents

- Agent `agency/design-ux-architect`
- Agent `agency/design-brand-guardian`
- Agent `agency/design-ui-designer`
- Agent `agency/design-ui-finish-gate-reviewer`
- Agent `agency/design-ux-researcher`
- Team `agency/product-design`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `design-brand-guardian` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `design-ui-designer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `design-ui-finish-gate-reviewer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `design-ux-architect` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `design-ux-researcher` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `design` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
