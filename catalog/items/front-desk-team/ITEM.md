---
title: "Front desk team"
kind: "Team"
categories: ["support","business"]
labels: {"audience":"small-business","category":"support","domain":"customer-support","kind":"team","needs.model":"true","origin":"ragentic","role":"front-desk","tested":"exercised"}
---
# Front desk team

Four agents that look after customers together: a lead who reads what came in and hands it on, a reply drafter, a scheduler who proposes appointment times from the availability you give, and a follow-up writer for after a visit or a quote. Talk to the team and the lead routes the work.

Install: `ragentic install front-desk-team` (version 1.0.1, publisher ragentic).

## Contents

- Agent `office/front-desk-lead`
- Agent `office/front-desk-replies`
- Agent `office/front-desk-scheduler`
- Agent `office/front-desk-follow-ups`
- Team `office/front-desk`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `front-desk-follow-ups` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `front-desk-lead` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `front-desk-replies` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `front-desk-scheduler` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/business/front-desk-team.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
