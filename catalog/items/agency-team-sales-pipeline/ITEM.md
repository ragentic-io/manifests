---
title: "Agency sales pipeline team"
kind: "Team"
categories: ["business","operations"]
labels: {"audience":"small-business","category":"business","domain":"business-operations","kind":"team","needs.model":"true","origin":"agency-agents","tested":"validated"}
---
# Agency sales pipeline team

Runs consultative outreach and account follow-up, then turns sales spreadsheets into territory dashboards and sends each rep their report.

Install: `ragentic install agency-team-sales-pipeline` (version 1.0.0, publisher agency-agents).

## Contents

- Agent `agency/sales-outreach`
- Agent `agency/customer-success-manager`
- Agent `agency/data-consolidation-agent`
- Agent `agency/report-distribution-agent`
- Agent `agency/sales-data-extraction-agent`
- Team `agency/sales-pipeline`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `customer-success-manager` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `data-consolidation-agent` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `report-distribution-agent` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `sales-data-extraction-agent` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `sales-outreach` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |

## Source

msitarzewski/agency-agents `specialized` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
