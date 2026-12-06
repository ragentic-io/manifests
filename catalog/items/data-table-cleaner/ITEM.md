---
title: "Data table cleaner"
kind: "Agent"
categories: ["analytics"]
labels: {"audience":"data","category":"analytics","domain":"data","kind":"agent","needs.model":"true","origin":"ragentic","role":"data-cleaner","tested":"exercised"}
---
# Data table cleaner

Paste a messy table or CSV and get it back tidy: consistent dates, numbers and names, trimmed spaces, duplicate rows flagged, one header row. It does the changes in a small script so every row is treated the same, and lists what it changed.

Install: `ragentic install data-table-cleaner` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/data-table-cleaner`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `data-table-cleaner` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/data-table-cleaner.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
