---
title: "Research desk"
kind: "Team"
categories: ["research","ai"]
labels: {"audience":"general","category":"research","domain":"research","kind":"team","needs.model":"true","origin":"ragentic","tested":"exercised"}
---
# Research desk

A team of four agents that answers a research question from your organization's own documents and graph: one finds sources, one writes the brief, one checks every claim against its source, and the lead hands you a brief with citations.

Install: `ragentic install research-desk` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/research-desk-lead`
- Agent `agents/research-source-finder`
- Agent `agents/research-brief-writer`
- Agent `agents/research-fact-checker`
- Team `agents/research-desk`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `research-brief-writer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `research-desk-lead` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `research-fact-checker` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `research-source-finder` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/research-desk.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
