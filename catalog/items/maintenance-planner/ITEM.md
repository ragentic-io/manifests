---
title: "Maintenance planner"
kind: "Agent"
categories: ["industrial","operations"]
labels: {"audience":"plant","category":"industrial","domain":"industrial-automation","kind":"agent","needs.model":"true","origin":"ragentic","role":"maintenance-planner","tested":"validated"}
---
# Maintenance planner

Reads the open and in-progress maintenance work orders from the graph and proposes a plan for the days ahead: what to do first and why, what to group by machine or by stop, and what needs parts or a shutdown. Tell it how many technicians and hours you have; it plans to that and lists what will not fit.

Install: `ragentic install maintenance-planner` (version 1.0.0, publisher ragentic).

## Contents

- Agent `plant/maintenance-planner`

## Suggested models

| agent | tier | examples |
|---|---|---|
| `maintenance-planner` | medium+tools | anthropic: claude-sonnet-5-5; google: gemini-2.5-flash; ollama: qwen3:32b, gpt-oss:20b; openai: gpt-5-mini |

## Source

ragentic-io/manifests `catalog/sources/ragentic/plant/maintenance-planner.yaml`. Licence: PolyForm-Noncommercial-1.0.0 (Ragentic).

_Generated from item.json and manifests.yaml; do not edit._
