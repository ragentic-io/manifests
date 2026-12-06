---
title: "Customer feedback sorted by praise, problem or question"
kind: "Bundle"
categories: ["support","business"]
labels: {"audience":"small-business","category":"support","domain":"customer-support","kind":"bundle","needs.model":"true","origin":"ragentic","tested":"exercised"}
---
# Customer feedback sorted by praise, problem or question

Collect customer feedback from a form on its page or from a webhook, and an agent labels each one as praise, a problem or a question with a one-line gist. The page shows problems and questions first so nothing waits, and praise beside them for your reviews and team meetings.

Install: `ragentic install feedback-triage` (version 1.0.1, publisher ragentic).

## Contents

- Agent `office/feedback-labeller`
- Workflow `office/feedback-intake`
- Workflow `office/feedback-done`
- Site `office/feedback`
- Page `office/feedback-board`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `feedback-labeller` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/business/feedback-triage.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
