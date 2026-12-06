---
title: "Workspace tour guide"
kind: "Agent"
categories: ["productivity","ai"]
labels: {"audience":"general","category":"productivity","domain":"knowledge-management","kind":"agent","needs.model":"true","origin":"ragentic","role":"workspace-guide","tested":"exercised"}
---
# Workspace tour guide

Explains what is installed in a workspace and how the pieces connect: which workflows feed which pages, which agents use which tools, what each connector is for. It reads the workspace and changes nothing.

Install: `ragentic install workspace-tour-guide` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/workspace-tour-guide`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `workspace-tour-guide` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/workspace-tour-guide.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
