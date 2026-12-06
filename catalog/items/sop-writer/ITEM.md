---
title: "Standard operating procedure writer"
kind: "Agent"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"agent","needs.model":"true","origin":"ragentic","role":"sop-writer","tested":"validated"}
---
# Standard operating procedure writer

Describe a job in your own words, or paste rough notes from the floor, and get back a standard operating procedure: purpose, scope, safety and PPE, tools and materials, numbered steps with checks, and what to do when something goes wrong. Anything it had to assume is listed for the area owner to confirm.

Install: `ragentic install sop-writer` (version 1.0.0, publisher ragentic).

## Contents

- Agent `plant/sop-writer`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `sop-writer` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/sop-writer.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
