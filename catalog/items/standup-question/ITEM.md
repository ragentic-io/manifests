---
title: "Daily stand-up question"
kind: "Bundle"
categories: ["productivity","engineering"]
labels: {"audience":"developer","category":"productivity","domain":"collaboration","kind":"bundle","needs.model":"true","origin":"ragentic","tested":"exercised"}
---
# Daily stand-up question

Every weekday at 07:30 UTC a stream asks a small agent for one question that gets a team talking at stand-up, such as what slowed you down yesterday, and keeps it in the workspace graph. A page shows today's question and the ones before; its Ask now button gets one at once.

Install: `ragentic install standup-question` (version 1.0.1, publisher ragentic).

## Contents

- Agent `engineering/standup-questioner`
- Stream `engineering/standup-question`
- Workflow `engineering/standup-question-now`
- Site `engineering/standup`
- Page `engineering/standup-today`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `standup-questioner` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/developer/standup-question.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
