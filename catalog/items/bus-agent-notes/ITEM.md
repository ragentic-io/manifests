---
title: "An agent reads each bus message"
kind: "Bundle"
categories: ["ai","analytics"]
labels: {"audience":"operations","category":"ai","domain":"messaging","kind":"bundle","needs.connection":"true","needs.model":"true","origin":"ragentic","tested":"validated"}
---
# An agent reads each bus message

Hands every message of a bus subject to an agent with an instruction you write, and keeps the agent's answer beside the message as a node in the graph. Install it in two workspaces with different instructions to get two views of the same feed, such as a plain summary and a check for anything unusual. It needs a model, and the test ran it against an in-memory bus.

Install: `ragentic install bus-agent-notes` (version 1.0.0, publisher ragentic).

## Contents

- Agent `automation/bus-message-reader`
- Stream `automation/bus-agent-notes`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `bus-message-reader` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/portable/bus-agent-notes.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
