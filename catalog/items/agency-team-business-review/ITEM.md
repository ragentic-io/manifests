---
title: "Agency business review team"
kind: "Team"
categories: ["support","operations"]
labels: {"audience":"small-business","category":"support","domain":"business-operations","kind":"team","needs.model":"true","origin":"agency-agents","tested":"exercised"}
---
# Agency business review team

Puts together a regular business review: analysis of sales and customer data, budget and cash position, and support trends, condensed into a one-page summary for the people who decide.

Install: `ragentic install agency-team-business-review` (version 1.0.1, publisher agency-agents).

## Contents

- Agent `agency/support-analytics-reporter`
- Agent `agency/support-executive-summary-generator`
- Agent `agency/support-finance-tracker`
- Agent `agency/support-support-responder`
- Team `agency/business-review`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `support-analytics-reporter` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `support-executive-summary-generator` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `support-finance-tracker` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `support-support-responder` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `support` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
