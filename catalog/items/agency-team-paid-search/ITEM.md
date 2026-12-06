---
title: "Agency paid search team"
kind: "Team"
categories: ["marketing"]
labels: {"audience":"marketing","category":"marketing","domain":"marketing","kind":"team","needs.model":"true","origin":"agency-agents","tested":"exercised"}
---
# Agency paid search team

Plans and tunes paid search and shopping campaigns: account structure and bidding, search term cleanup, ad copy and conversion tracking, with a periodic audit of the whole account.

Install: `ragentic install agency-team-paid-search` (version 1.0.1, publisher agency-agents).

## Contents

- Agent `agency/paid-media-ppc-strategist`
- Agent `agency/paid-media-auditor`
- Agent `agency/paid-media-creative-strategist`
- Agent `agency/paid-media-search-query-analyst`
- Agent `agency/paid-media-tracking-specialist`
- Team `agency/paid-search`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `paid-media-auditor` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `paid-media-creative-strategist` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `paid-media-ppc-strategist` | large | anthropic: claude-opus-5-5; google: gemini-2.5-pro; ollama: qwen3:235b, deepseek-v3; openai: gpt-5 |
| `paid-media-search-query-analyst` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `paid-media-tracking-specialist` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

msitarzewski/agency-agents `paid-media` at `8ae6164602c95ca78828b148b9052460ee426885`. Licence: MIT (The Agency by msitarzewski and AgentLand Contributors).

_Generated from item.json and manifests.yaml; do not edit._
