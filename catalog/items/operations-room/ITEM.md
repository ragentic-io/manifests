---
title: "Operations room"
kind: "Team"
categories: ["operations","ai"]
labels: {"audience":"operations","category":"operations","domain":"system-health","kind":"team","needs.model":"true","origin":"ragentic","tested":"validated"}
---
# Operations room

A team of four read-only agents that gives you the state of your organization on request: failing workflows and streams, manifests that are not Ready, and model spend against last week, gathered by three watchers and put into one short report by the lead. It changes nothing.

Install: `ragentic install operations-room` (version 1.0.0, publisher ragentic).

## Contents

- Agent `agents/ops-room-lead`
- Agent `agents/ops-run-watcher`
- Agent `agents/ops-readiness-watcher`
- Agent `agents/ops-spend-watcher`
- Team `agents/operations-room`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `ops-readiness-watcher` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `ops-room-lead` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `ops-run-watcher` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `ops-spend-watcher` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/operations-room.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
