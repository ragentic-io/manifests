---
title: "PLC tag naming reviewer"
kind: "Agent"
categories: ["industrial","engineering"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"agent","needs.model":"true","origin":"ragentic","role":"plc-tag-reviewer","tested":"validated"}
---
# PLC tag naming reviewer

Paste a PLC tag list (a TIA Portal export, a CSV or a plain list) and your naming convention, and get back the tags that break it, with the rule each one breaks and a suggested name. Without a convention of yours it checks against common practice and says which rules it used.

Install: `ragentic install plc-tag-naming-reviewer` (version 1.0.0, publisher ragentic).

## Contents

- Agent `plant/plc-tag-naming-reviewer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `plc-tag-naming-reviewer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/plc-tag-naming-reviewer.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
