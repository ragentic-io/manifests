---
title: "Agency deal desk team"
kind: "Team"
categories: ["sales"]
labels: {"audience":"sales","category":"sales","domain":"sales","kind":"team","needs.model":"true","origin":"agency-agents","tested":"validated"}
---
# Agency deal desk team

Works complex B2B deals from first call to signature: qualifies the opportunity, prepares discovery, runs the technical evaluation, writes the proposal and keeps the forecast honest.

Install: `ragentic install agency-team-deal-desk` (version 1.0.0, publisher agency-agents).

## Contents

- Agent `agency/sales-deal-strategist`
- Agent `agency/sales-discovery-coach`
- Agent `agency/sales-engineer`
- Agent `agency/sales-pipeline-analyst`
- Agent `agency/sales-proposal-strategist`
- Team `agency/deal-desk`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `sales-deal-strategist` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `sales-discovery-coach` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `sales-engineer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `sales-pipeline-analyst` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `sales-proposal-strategist` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `sales` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
