---
title: "Content studio"
kind: "Team"
categories: ["marketing","productivity"]
labels: {"audience":"marketing","category":"marketing","domain":"marketing","kind":"team","needs.model":"true","origin":"ragentic","tested":"exercised"}
---
# Content studio

A team of four agents for articles, newsletters and web copy: an editor plans the piece and has the final say, a drafter writes it from your brief and your own documents, a proofreader checks it against your style guide, and a headline writer offers titles.

Install: `ragentic install content-studio` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/studio-editor`
- Agent `agents/studio-drafter`
- Agent `agents/studio-proofreader`
- Agent `agents/studio-headline-writer`
- Team `agents/content-studio`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `studio-drafter` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `studio-editor` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |
| `studio-headline-writer` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |
| `studio-proofreader` | small+tools | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/content-studio.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
