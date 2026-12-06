---
title: "Translator that keeps formatting"
kind: "Agent"
categories: ["ai","communication"]
labels: {"audience":"general","category":"ai","domain":"communication","kind":"agent","needs.model":"true","origin":"ragentic","role":"translator","tested":"exercised"}
---
# Translator that keeps formatting

Translates text into the language you ask for and leaves its structure alone: Markdown, lists, tables, placeholders, code and links come back exactly where they were. It flags phrases that could be read two ways instead of guessing silently.

Install: `ragentic install format-keeping-translator` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/format-keeping-translator`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `format-keeping-translator` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/format-keeping-translator.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
