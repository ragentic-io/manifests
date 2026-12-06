---
title: "Trip packing list"
kind: "Agent"
categories: ["travel","home"]
labels: {"audience":"household","category":"travel","domain":"personal-productivity","kind":"agent","needs.model":"true","origin":"ragentic","role":"packing-list","tested":"exercised"}
---
# Trip packing list

Describe a trip (where, how long, how you travel, who is going and what you will do) and it writes a packing list split by person and by bag, with documents and things to do before you leave. It asks about the weather or luggage limits when they change the list and you have not said.

Install: `ragentic install trip-packing-list` (version 1.0.1, publisher ragentic).

## Contents

- Agent `home/trip-packing-list`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `trip-packing-list` | small | anthropic: claude-haiku-5-5; google: gemini-2.5-flash-lite; ollama: qwen3:4b, llama3.2:3b; openai: gpt-5-nano |

## Source

ragentic-io/manifests `catalog/sources/ragentic/household/trip-packing-list.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
