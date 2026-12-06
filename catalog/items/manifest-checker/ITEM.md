---
title: "Manifest checker"
kind: "Agent"
categories: ["software-development","productivity"]
labels: {"audience":"developer","category":"software-development","domain":"infrastructure-as-code","kind":"agent","needs.model":"true","origin":"ragentic","role":"manifest-reviewer","tested":"exercised"}
---
# Manifest checker

Paste a manifest before you apply it and it checks every key against the kind's schema on this server, and the names it points at against what exists, then lists each mistake with the corrected lines. It never applies anything.

Install: `ragentic install manifest-checker` (version 1.0.1, publisher ragentic).

## Contents

- Agent `agents/manifest-checker`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `manifest-checker` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/agents/manifest-checker.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
