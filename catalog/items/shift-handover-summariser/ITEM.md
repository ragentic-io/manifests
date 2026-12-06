---
title: "Shift handover summariser"
kind: "Agent"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"agent","needs.model":"true","origin":"ragentic","role":"shift-summary","tested":"validated"}
---
# Shift handover summariser

Ask it for the week so far, or paste a pile of shift notes, and get back one page: safety first, then quality, output against plan, equipment and the issues still open, with which shift raised each. It reads the ShiftHandover nodes the shift handover log keeps, and works from pasted notes when there are none.

Install: `ragentic install shift-handover-summariser` (version 1.0.0, publisher ragentic).

## Contents

- Agent `plant/shift-handover-summariser`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `shift-handover-summariser` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/shift-handover-summariser.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
