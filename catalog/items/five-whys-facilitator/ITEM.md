---
title: "Five whys root cause facilitator"
kind: "Agent"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"quality-assurance","kind":"agent","needs.model":"true","origin":"ragentic","role":"root-cause","tested":"validated"}
---
# Five whys root cause facilitator

Walks a team through a five whys analysis of a problem one question at a time, keeping each answer tied to what was observed, then writes up the chain, the root cause, the countermeasures and how to check they worked. It asks rather than guesses when the facts run out.

Install: `ragentic install five-whys-facilitator` (version 1.0.0, publisher ragentic).

## Contents

- Agent `plant/five-whys-facilitator`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `five-whys-facilitator` | medium | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/five-whys-facilitator.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
