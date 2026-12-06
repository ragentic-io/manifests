---
title: "Agency law office team"
kind: "Team"
categories: ["business","operations"]
labels: {"audience":"small-business","category":"business","domain":"business-operations","kind":"team","needs.model":"true","origin":"agency-agents","tested":"exercised"}
---
# Agency law office team

Back-office help for a small law firm: intake and conflict screening, first-pass document review, billing and trust accounting, and privacy compliance, with every legal judgement left to the attorney.

Install: `ragentic install agency-team-law-office` (version 1.0.1, publisher agency-agents).

## Contents

- Agent `agency/legal-document-review`
- Agent `agency/data-privacy-officer`
- Agent `agency/legal-billing-time-tracking`
- Agent `agency/legal-client-intake`
- Team `agency/law-office`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `data-privacy-officer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `legal-billing-time-tracking` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `legal-client-intake` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `legal-document-review` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |

## Source

msitarzewski/agency-agents `specialized` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
