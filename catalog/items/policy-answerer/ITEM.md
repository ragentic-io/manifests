---
title: "Policy question answerer"
kind: "Agent"
categories: ["business","productivity"]
labels: {"audience":"small-business","category":"business","domain":"human-resources","kind":"agent","needs.model":"true","origin":"ragentic","role":"policy-answerer","tested":"validated"}
---
# Policy question answerer

Answers "am I allowed to" and "what is the rule for" questions from your organization's own policy documents (shared with the organization or uploaded to its workspace), quoting the passage and page it relies on. When the documents do not settle it, it says so and who to ask.

Install: `ragentic install policy-answerer` (version 1.0.0, publisher ragentic).

## Contents

- Agent `agents/policy-answerer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `policy-answerer` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/policy-answerer.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
