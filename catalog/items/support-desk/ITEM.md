---
title: "Support desk"
kind: "Team"
categories: ["support","business"]
labels: {"audience":"support","category":"support","domain":"customer-support","kind":"team","needs.model":"true","origin":"ragentic","tested":"validated"}
---
# Support desk

A team of four agents that handles a customer question you paste in: one triages it, one finds the answer in your own documents, one checks whether it is a known issue, and the lead writes the reply for you to send. Nothing is sent for you.

Install: `ragentic install support-desk` (version 1.0.0, publisher ragentic).

## Contents

- Agent `agents/support-desk-lead`
- Agent `agents/support-triager`
- Agent `agents/support-answer-finder`
- Agent `agents/support-known-issues`
- Team `agents/support-desk`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `support-answer-finder` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `support-desk-lead` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `support-known-issues` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `support-triager` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/support-desk.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
